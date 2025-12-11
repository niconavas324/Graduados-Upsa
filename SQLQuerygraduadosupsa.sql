CREATE DATABASE GraduadosUPSA;
GO

USE GraduadosUPSA;
GO

SELECT *
FROM dbo.graduados_upsa_final;

USE GraduadosUPSA;
GO

/* ============================================================
   1. GRADUADOS POR FACULTAD
   ============================================================ */
SELECT 
    Facultad,
    COUNT(*) AS CantidadGraduados
FROM dbo.graduados_upsa_final
GROUP BY Facultad
ORDER BY CantidadGraduados DESC;



/* ============================================================
   2. GRADUADOS POR AÑO Y FACULTAD
   ============================================================ */
SELECT 
    Anio,
    Facultad,
    COUNT(*) AS CantidadGraduados
FROM dbo.graduados_upsa_final
GROUP BY Anio, Facultad
ORDER BY Anio DESC, CantidadGraduados DESC;



/* ============================================================
   3. GRADUADOS POR AÑO Y CARRERA
   ============================================================ */
SELECT 
    Anio,
    Carrera,
    COUNT(*) AS CantidadGraduados
FROM dbo.graduados_upsa_final
GROUP BY Anio, Carrera
ORDER BY Anio DESC, CantidadGraduados DESC;



/* ============================================================
   4. GRADUADOS POR FACULTAD, CARRERA Y AÑO
   ============================================================ */
SELECT 
    Facultad,
    Carrera,
    Anio,
    COUNT(*) AS CantidadGraduados
FROM dbo.graduados_upsa_final
GROUP BY Facultad, Carrera, Anio
ORDER BY Facultad, Carrera, Anio;



/* ============================================================
   5. TOTAL DE GRADUADOS POR CARRERA
   ============================================================ */
SELECT 
    Carrera,
    COUNT(*) AS TotalGraduados
FROM dbo.graduados_upsa_final
GROUP BY Carrera
ORDER BY TotalGraduados DESC;



/* ============================================================
   6. MEDIA DE GRADUADOS POR CARRERA
   ============================================================ */
SELECT 
    AVG(Conteo) AS MediaGraduadosPorCarrera
FROM (
    SELECT COUNT(*) AS Conteo
    FROM dbo.graduados_upsa_final
    GROUP BY Carrera
) AS t;



/* ============================================================
   7. MEDIANA DE GRADUADOS POR CARRERA
   ============================================================ */
WITH Conteos AS (
    SELECT 
        Carrera,
        COUNT(*) AS total
    FROM dbo.graduados_upsa_final
    GROUP BY Carrera
),
Ordenados AS (
    SELECT 
        total,
        ROW_NUMBER() OVER (ORDER BY total) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM Conteos
)
SELECT AVG(total * 1.0) AS MedianaGraduadosPorCarrera
FROM Ordenados
WHERE rn IN ((total_rows+1)/2, (total_rows+2)/2);



/* ============================================================
   8. CARRERA CON MÁS GRADUADOS
   ============================================================ */
SELECT TOP 1
    Carrera,
    COUNT(*) AS TotalGraduados
FROM dbo.graduados_upsa_final
GROUP BY Carrera
ORDER BY TotalGraduados DESC;



/* ============================================================
   9. MEDIA DE GRADUADOS POR AÑO
   ============================================================ */
SELECT 
    AVG(ConteoPorAnio) AS MediaGraduadosPorAnio
FROM (
    SELECT 
        Anio,
        COUNT(*) AS ConteoPorAnio
    FROM dbo.graduados_upsa_final
    GROUP BY Anio
) AS t;



/* ============================================================
   10. MEDIANA DE GRADUADOS POR CARRERA (VERSIÓN FINAL)
   ============================================================ */
WITH Conteos AS (
    SELECT 
        Carrera,
        COUNT(*) AS total
    FROM dbo.graduados_upsa_final
    GROUP BY Carrera
),
Ordenados AS (
    SELECT 
        total,
        ROW_NUMBER() OVER (ORDER BY total) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM Conteos
)
SELECT 
    AVG(total * 1.0) AS MedianaGraduadosPorCarrera
FROM Ordenados
WHERE rn IN ((total_rows + 1) / 2, (total_rows + 2) / 2);



/* ============================================================
   11. CARRERA CON MAYOR CANTIDAD DE GRADUADOS (LIMPIO)
   ============================================================ */
SELECT TOP 1
    Carrera,
    COUNT(*) AS TotalGraduados
FROM dbo.graduados_upsa_final
GROUP BY Carrera
ORDER BY TotalGraduados DESC;




USE GraduadosUPSA;
GO

/* ===========================================================
   VISTA PRINCIPAL (FACT TABLE)
   =========================================================== */
IF OBJECT_ID('dbo.vw_Fact_Graduados', 'V') IS NOT NULL
    DROP VIEW dbo.vw_Fact_Graduados;
GO

CREATE VIEW dbo.vw_Fact_Graduados AS
SELECT
    NombreCompleto,
    Carrera,
    FechaDefensa,
    Anio,
    Facultad
FROM dbo.graduados_upsa_final;
GO


/* ===========================================================
   VISTA: GRADUADOS POR AÑO
   =========================================================== */
IF OBJECT_ID('dbo.vw_Graduados_Por_Anio', 'V') IS NOT NULL
    DROP VIEW dbo.vw_Graduados_Por_Anio;
GO

CREATE VIEW dbo.vw_Graduados_Por_Anio AS
SELECT
    Anio,
    COUNT(*) AS TotalGraduados
FROM dbo.graduados_upsa_final
GROUP BY Anio;
GO


/* ===========================================================
   VISTA: GRADUADOS POR FACULTAD Y AÑO
   =========================================================== */
IF OBJECT_ID('dbo.vw_Graduados_Por_Facultad_Anio', 'V') IS NOT NULL
    DROP VIEW dbo.vw_Graduados_Por_Facultad_Anio;
GO

CREATE VIEW dbo.vw_Graduados_Por_Facultad_Anio AS
SELECT
    Facultad,
    Anio,
    COUNT(*) AS TotalGraduados
FROM dbo.graduados_upsa_final
GROUP BY Facultad, Anio;
GO


/* ===========================================================
   VISTA: GRADUADOS POR CARRERA Y AÑO
   =========================================================== */
IF OBJECT_ID('dbo.vw_Graduados_Por_Carrera_Anio', 'V') IS NOT NULL
    DROP VIEW dbo.vw_Graduados_Por_Carrera_Anio;
GO

CREATE VIEW dbo.vw_Graduados_Por_Carrera_Anio AS
SELECT
    Carrera,
    Anio,
    COUNT(*) AS TotalGraduados
FROM dbo.graduados_upsa_final
GROUP BY Carrera, Anio;
GO




Select distinct Carrera
From dbo.graduados_upsa_final
where Carrera like '%Ingeniería De Sistemas%'
GO
Select distinct Facultad
From dbo.graduados_upsa_final
where Facultad like '%OTRA%'
SELECT DISTINCT Carrera
FROM dbo.graduados_upsa_final
WHERE Facultad LIKE '%OTRA%';

Select distinct *
From dbo.graduados_upsa_final
where NombreCompleto like '%Navas%'

UPDATE dbo.graduados_upsa_final
SET Facultad = 'HUMANIDADES, COMUNICACION Y ARTES'
WHERE 
    Carrera LIKE '%PSICO%'   -- coincide con PSICOLOGÍA
    AND Facultad LIKE '%HUMANIDADES, COMUNICACIÓN Y ARTES%';



Update dbo.graduados_upsa_final
set Carrera = 'Ingenieria De Sistemas'
Where Carrera like '%Ingeniería De Sistemas%'
GO