-- Daily order value in USD and EUR
-- Target: Azure SQL Database wwimporters
-- Amounts in WideWorldImporters are in USD. The ECB rate is USD per 1 EUR, so EUR = USD / rate.
-- Weekends and holidays have no ECB rate: the last rate on or before the order date is used.
CREATE OR ALTER VIEW target.vDailyOrderValueEur
AS
WITH   cte_daily_order_value
AS     (SELECT   a.OrderDate,
                 COUNT(DISTINCT a.OrderID) AS OrderCount,
                 SUM(b.Quantity * b.UnitPrice) AS OrderValueUsd
        FROM     target.SalesOrders AS a
                 INNER JOIN
                 target.SalesOrderLines AS b
                 ON b.OrderID = a.OrderID
        WHERE    b.UnitPrice IS NOT NULL
        GROUP BY a.OrderDate),
       cte_exchange_rate_period
AS     (SELECT RateDate AS ValidFrom,
               LEAD(RateDate, 1, CAST ('9999-12-31' AS DATE)) OVER (ORDER BY RateDate) AS ValidTo,
               Rate
        FROM   target.ExchangeRate
        WHERE  CurrencyCode = 'USD'
               AND BaseCurrencyCode = 'EUR')
SELECT a.OrderDate,
       a.OrderCount,
       a.OrderValueUsd,
       b.ValidFrom AS ExchangeRateDate,
       b.Rate AS UsdPerEur,
       CAST (a.OrderValueUsd / b.Rate AS DECIMAL (18, 2)) AS OrderValueEur
FROM   cte_daily_order_value AS a
       LEFT OUTER JOIN
       cte_exchange_rate_period AS b
       ON a.OrderDate >= b.ValidFrom
          AND a.OrderDate < b.ValidTo;