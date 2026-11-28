-- =========================================================
-- PROYECTO: PALCOBAJÍO
-- ARCHIVO: 06_vistas_indices.sql
-- OBJETIVO: Vistas, índices y optimización
-- MOTOR: ORACLE DATABASE
-- =========================================================

-- 1. CREACIÓN DE VISTAS
-- CREATE VIEW
CREATE OR REPLACE VIEW VW_CARTELERA_PUBLICA AS
SELECT
    fu.id_funcion,
    ev.nombre AS evento,
    ca.nombre AS categoria,
    ev.clasificacion_edad,
    re.nombre AS recinto,
    re.ciudad,
    fu.fecha_hora_inicio,
    fu.duracion_minutos,
    fu.estado AS estado_funcion,
    MIN(pzf.precio) AS precio_minimo,
    MAX(pzf.precio) AS precio_maximo
FROM FUNCION fu
JOIN EVENTO ev
    ON ev.id_evento = fu.id_evento
JOIN CATEGORIA ca
    ON ca.id_categoria = ev.id_categoria
JOIN RECINTO re
    ON re.id_recinto = fu.id_recinto
LEFT JOIN PRECIO_ZONA_FUNCION pzf
    ON pzf.id_funcion = fu.id_funcion
WHERE fu.estado = 'PROGRAMADA'
GROUP BY
    fu.id_funcion,
    ev.nombre,
    ca.nombre,
    ev.clasificacion_edad,
    re.nombre,
    re.ciudad,
    fu.fecha_hora_inicio,
    fu.duracion_minutos,
    fu.estado;



CREATE OR REPLACE VIEW VW_RESUMEN_VENTAS_DIARIO AS
WITH BOLETOS_POR_COMPRA AS (
    SELECT
        id_compra,
        COUNT(
            CASE
                WHEN estado <> 'CANCELADO' THEN 1
            END
        ) AS boletos_vendidos
    FROM BOLETO
    GROUP BY id_compra
),
REEMBOLSOS_POR_COMPRA AS (
    SELECT
        id_compra,
        SUM(monto_reembolsado) AS total_reembolsado
    FROM REEMBOLSO
    GROUP BY id_compra
)
SELECT
    TRUNC(co.fecha_hora_compra) AS fecha_venta,
    ev.nombre AS evento,
    re.nombre AS recinto,
    co.canal,
    COUNT(*) AS total_compras,
    SUM(NVL(bpc.boletos_vendidos, 0)) AS boletos_vendidos,
    SUM(
        co.total - NVL(rpc.total_reembolsado, 0)
    ) AS ingreso_neto
FROM COMPRA co
JOIN FUNCION fu
    ON fu.id_funcion = co.id_funcion
JOIN EVENTO ev
    ON ev.id_evento = fu.id_evento
JOIN RECINTO re
    ON re.id_recinto = fu.id_recinto
LEFT JOIN BOLETOS_POR_COMPRA bpc
    ON bpc.id_compra = co.id_compra
LEFT JOIN REEMBOLSOS_POR_COMPRA rpc
    ON rpc.id_compra = co.id_compra
GROUP BY
    TRUNC(co.fecha_hora_compra),
    ev.nombre,
    re.nombre,
    co.canal;




-- 2. CREACIÓN DE ÍNDICES
-- CREATE INDEX
-- Optimización de búsquedas y consultas.


CREATE INDEX IDX_BOLETO_ZONA_ESTADO
ON BOLETO (ID_ZONA, ESTADO);


-- 3. EVALUACIÓN DE CONSULTAS
-- Comparación del comportamiento de las consultas
EXPLAIN PLAN FOR
SELECT *
FROM BOLETO
WHERE ID_ZONA = 5
  AND ESTADO = 'VIGENTE';

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY);


-- 4. VALIDACIÓN
-- Comprobación del funcionamiento de vistas e índices.

-- 4.1 VALIDACIÓN DE LA VISTA DE CARTELERA PÚBLICA

SELECT *
FROM VW_CARTELERA_PUBLICA
ORDER BY FECHA_HORA_INICIO;


-- 4.2 VALIDACIÓN DE LA VISTA DE RESUMEN DE VENTAS

SELECT *
FROM VW_RESUMEN_VENTAS_DIARIO
ORDER BY FECHA_VENTA, EVENTO, CANAL;


-- 4.3 VALIDACIÓN DE LOS TOTALES GENERALES

SELECT
    SUM(INGRESO_NETO) AS INGRESO_NETO_GENERAL,
    SUM(TOTAL_COMPRAS) AS TOTAL_COMPRAS,
    SUM(BOLETOS_VENDIDOS) AS BOLETOS_VENDIDOS
FROM VW_RESUMEN_VENTAS_DIARIO;


-- 4.4 VALIDACIÓN DE LOS ÍNDICES EXISTENTES

SELECT
    INDEX_NAME,
    TABLE_NAME,
    UNIQUENESS,
    STATUS
FROM USER_INDEXES
WHERE TABLE_NAME IN ('CLIENTE', 'BOLETO')
ORDER BY TABLE_NAME, INDEX_NAME;


-- 4.5 VALIDACIÓN DE LAS COLUMNAS DE LOS ÍNDICES

SELECT
    INDEX_NAME,
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_POSITION
FROM USER_IND_COLUMNS
WHERE TABLE_NAME IN ('CLIENTE', 'BOLETO')
ORDER BY TABLE_NAME, INDEX_NAME, COLUMN_POSITION;


-- 4.6 EVALUACIÓN DEL ÍNDICE NO CREADO

SELECT
    COUNT(*) AS TOTAL_BOLETOS,
    COUNT(FECHA_HORA_ACCESO) AS BOLETOS_CON_ACCESO
FROM BOLETO;

-- =========================================================
-- FIN DEL SCRIPT 06
-- =========================================================
