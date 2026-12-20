# Parameters and variables in Azure Data Factory

## Overview

| Kind | Syntax | Scope | Changeable during the run |
| --- | --- | --- | --- |
| Pipeline parameter | `@pipeline().parameters.Name` | One pipeline run | No |
| Pipeline variable | `@variables('Name')` | One pipeline run | Yes, with Set variable / Append variable |
| Dataset parameter | `@dataset().Name` | Inside the dataset only | No |
| Linked service parameter | `@linkedService().Name` | Inside the linked service only | No |
| ForEach item | `@item().Column` | Inside a ForEach only | No |
| Activity output | `@activity('name').output…` | Same pipeline, after the activity ran | No |
| System variable | `@pipeline().TriggerTime`, `@pipeline().RunId` | One pipeline run | No |

## Rules

- **Nothing is inherited.** Every level only sees its own values. A child pipeline cannot read the parent's parameters or variables, a dataset cannot read pipeline parameters. Every value has to be passed on explicitly, level by level.
- **Dataset parameters are filled in the activity.** They appear under *Dataset properties* in the Source or Sink tab, but only if the dataset defines parameters.
- **Expressions go through *Add dynamic content*.** Only then ADF stores them as expressions (`"type": "Expression"`). Typed directly into a field, `@concat(…)` is stored as plain text and sent as is. A literal text that starts with `@` is written as `@@`.
- **Names are case-sensitive.** `@pipeline().parameters.tablename` does not find `TableName`. Such errors often show up only as an empty `BadRequest` when starting a debug run.
- **Parameters for input, variables for values computed once.** Parameters are fixed for the whole run. A value that is calculated during the run and used several times belongs in a variable, so it is calculated exactly once.
- **Pass computed values to child pipelines instead of recomputing them.** Each pipeline has its own `TriggerTime`; a child pipeline started a few seconds later would calculate a different timestamp. The file name is therefore computed once in `pl_copy_table` and passed to `pl_stage_and_load`.
- **Outputs of activities inside If Condition or ForEach are not visible outside.** Activities after the container cannot reference them.
- **No Set variable inside a parallel ForEach.** Variables belong to the whole pipeline run; parallel iterations overwrite each other. Inside a ForEach, use `@item()` or move the logic into a child pipeline, which has its own variables per run.
- **Quotes in expressions are doubled.** `'] > '''` produces `] > '`.
- **Values from a Lookup keep their SQL type in JSON**, but pipeline parameters in this project are all strings. Where a number or date is needed, the receiving side converts it (e.g. the stored procedure parameter).

## Flow of values in this project

| Step | From | To | Expression |
| --- | --- | --- | --- |
| 1 | Control table | Lookup `lookup_active_tables` | SQL query |
| 2 | Lookup output | ForEach `foreach_table` | `@activity('lookup_active_tables').output.value` |
| 3 | Current row | Execute Pipeline → parameters of `pl_copy_table` | `@item().SourceTableName` etc. |
| 4 | Parameters of `pl_copy_table` | Variable `RawFileName` | `@concat(toLower(pipeline().parameters.SchemaName), '_', …)` |
| 5 | Parameters and variable | Dataset properties of source and sink | `@pipeline().parameters.SchemaName`, `@variables('RawFileName')` |
| 6 | Dataset properties | Fields inside the dataset | `@dataset().TableName` |
| 7 | Parameters and variable of `pl_copy_table` | Execute Pipeline → parameters of `pl_stage_and_load` | `@variables('RawFileName')`, `@pipeline().parameters.StageTableName` |
| 8 | Lookup output inside the incremental branch | Stored procedure `control.SetWatermark` | `@activity('lookup_new_watermark').output.firstRow.NewWatermarkValue` |

## Checklist for a new parameter

1. Define it where it is used (pipeline, dataset or linked service).
2. Fill it at every level above, up to where the value comes from.
3. Enter every expression through *Add dynamic content*.
4. Debug and check the *Input* of the activities in the output pane: the actual values are visible there.