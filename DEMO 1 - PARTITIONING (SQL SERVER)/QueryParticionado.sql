CREATE DATABASE DemoEscalabilidad;
GO

USE DemoEscalabilidad;
GO

CREATE TABLE Transacciones (
    IdTransaccion INT PRIMARY KEY,
    UsuarioId INT,
    Fecha DATE,
    Monto DECIMAL(10,2)
);

DECLARE @i INT = 1;

WHILE @i <= 50000
BEGIN
    INSERT INTO Transacciones VALUES (
        @i,
        (ABS(CHECKSUM(NEWID())) % 100000) + 1, -- UsuarioId random
        DATEADD(DAY, -(@i % 365), GETDATE()),  -- Fechas distribuidas por 1 año
        RAND() * 100                           -- Monto aleatorio
    );

    SET @i += 1;
END


SELECT COUNT(*)
FROM Transacciones
WHERE Fecha BETWEEN '2024-01-01' AND '2024-03-31';


CREATE PARTITION FUNCTION pfTransacciones (DATE)
AS RANGE RIGHT FOR VALUES (
    ('2023-01-01'),
    ('2024-01-01'),
    ('2025-01-01')
);

CREATE PARTITION SCHEME psTransacciones
AS PARTITION pfTransacciones
TO ([PRIMARY], [PRIMARY], [PRIMARY], [PRIMARY]);


CREATE TABLE Transacciones_Particionadas (
    IdTransaccion INT PRIMARY KEY,
    UsuarioId INT,
    Fecha DATE,
    Monto DECIMAL(10,2)
)
ON psTransacciones(Fecha);


DROP TABLE IF EXISTS Transacciones_Particionadas;

CREATE TABLE Transacciones_Particionadas (
    IdTransaccion INT,
    UsuarioId INT,
    Fecha DATE,
    Monto DECIMAL(10,2),
    PRIMARY KEY (Fecha, IdTransaccion)   -- 🔥 FIX IMPORTANTE
)
ON psTransacciones(Fecha);

INSERT INTO Transacciones_Particionadas
SELECT * FROM Transacciones;

SELECT MIN(Fecha) AS FechaMin, MAX(Fecha) AS FechaMax
FROM Transacciones_Particionadas;
    


SELECT COUNT(*)
FROM Transacciones_Particionadas
WHERE Fecha BETWEEN '2025-01-01' AND '2025-06-30';


SELECT COUNT(*)
FROM Transacciones_Particionadas
WHERE Fecha BETWEEN '2025-01-01' AND '2025-06-30';


SELECT COUNT(*)
FROM Transacciones
WHERE Fecha BETWEEN '2025-01-01' AND '2025-06-30';


