CREATE DATABASE ShardA;
CREATE DATABASE ShardB;
GO


USE ShardA;
CREATE TABLE Usuarios (
    UsuarioId INT PRIMARY KEY,
    Nombre VARCHAR(100)
);

USE ShardB;
CREATE TABLE Usuarios (
    UsuarioId INT PRIMARY KEY,
    Nombre VARCHAR(100)
);



DECLARE @i INT = 1;

WHILE @i <= 100000
BEGIN
    IF (@i % 2 = 0)
        INSERT INTO ShardA.dbo.Usuarios VALUES (@i, CONCAT('Usuario ', @i));
    ELSE
        INSERT INTO ShardB.dbo.Usuarios VALUES (@i, CONCAT('Usuario ', @i));

    SET @i += 1;
END



SELECT TOP 10 * FROM ShardA.dbo.Usuarios;

SELECT TOP 10 * FROM ShardB.dbo.Usuarios;

SELECT COUNT(*) AS TotalShardA FROM ShardA.dbo.Usuarios;
SELECT COUNT(*) AS TotalShardB FROM ShardB.dbo.Usuarios;


