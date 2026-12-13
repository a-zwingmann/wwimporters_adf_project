USE [master]
GO
CREATE LOGIN [adf_wwi_reader] WITH PASSWORD=N'SecretPassword', DEFAULT_DATABASE=[WideWorldImporters], CHECK_EXPIRATION=OFF, CHECK_POLICY=ON
GO

USE [WideWorldImporters]
GO
CREATE USER [adf_wwi_reader] FOR LOGIN [adf_wwi_reader]
GO
USE [WideWorldImporters]
GO
ALTER AUTHORIZATION ON SCHEMA::[db_datareader] TO [adf_wwi_reader]
GO