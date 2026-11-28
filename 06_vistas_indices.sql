-- ============================================================================
-- PROYECTO: PALCOBAJÍO
-- ARCHIVO: 06_vistas_indices.sql
-- OBJETIVO: Vistas, índices y optimización (Fase 9 - P1, P2, P3 y P4)
-- MOTOR: ORACLE DATABASE
-- ============================================================================


-- 1. VERIFICACIÓN DE ÍNDICES EXISTENTES (evitar duplicar índices automáticos)

SELECT index_name, table_name, uniqueness, index_type
FROM user_indexes
WHERE table_name IN (
    'CLIENTE', 'COMPRA', 'BOLETO', 'FUNCION', 'EVENTO',
    'ZONA', 'PRECIO_ZONA_FUNCION', 'REEMBOLSO'
)
ORDER BY table_name, index_name;


-- 2. VISTAS (P1 y P2)


-- P1: Cartelera pública de funciones programadas sin exponer datos de clientes
CREATE OR REPLACE VIEW VW_CARTELERA_PUBLICA AS
SELECT
    fu.id_funcion,
    ev.nombre               AS evento,
    ca.nombre               AS categoria,
    ev.clasificacion_edad,
    re.nombre               AS recinto,
    re.ciudad,
    fu.fecha_hora_inicio,
    fu.duracion_minutos,
    fu.estado               AS estado_funcion,
    MIN(pzf.precio)         AS precio_minimo,
    MAX(pzf.precio)         AS precio_maximo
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

-- P2: Resumen diario de ventas para dirección (excluyendo compras reembolsadas)
CREATE OR REPLACE VIEW VW_RESUMEN_VENTAS_DIARIO AS
SELECT
    TRUNC(co.fecha_hora_compra) AS fecha_venta,
    ev.nombre                     AS evento,
    re.nombre                     AS recinto,
    co.canal,
    COUNT(DISTINCT co.id_compra)  AS total_compras,
    COUNT(bo.id_boleto)           AS boletos_vendidos,
    SUM(co.total)                 AS ingreso_total
FROM COMPRA co
JOIN FUNCION fu
  ON fu.id_funcion = co.id_funcion
JOIN EVENTO ev
  ON ev.id_evento = fu.id_evento
JOIN RECINTO re
  ON re.id_recinto = fu.id_recinto
LEFT JOIN BOLETO bo
  ON bo.id_compra = co.id_compra
 AND bo.estado <> 'CANCELADO'
WHERE NOT EXISTS (
    SELECT 1
    FROM REEMBOLSO rm
    WHERE rm.id_compra = co.id_compra
)
GROUP BY
    TRUNC(co.fecha_hora_compra),
    ev.nombre,
    re.nombre,
    co.canal;

-- Consulta de verificación de vistas
SELECT * FROM VW_CARTELERA_PUBLICA ORDER BY fecha_hora_inicio;
SELECT * FROM VW_RESUMEN_VENTAS_DIARIO ORDER BY fecha_venta DESC, evento;

-- ----------------------------------------------------------------------------
-- 3. PLAN DE EJECUCIÓN ANTES DE CREAR ÍNDICE (P3)
-- ----------------------------------------------------------------------------
EXPLAIN PLAN FOR
SELECT bo.id_boleto, bo.codigo_boleto, bo.id_zona, bo.id_asiento, bo.estado
FROM BOLETO bo
WHERE bo.id_zona = 1
  AND bo.estado = 'VIGENTE';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(format => 'BASIC +COST +BYTES +PREDICATE'));


-- 4. ÍNDICES JUSTIFICADOS (P2, P3, P4)

-- Nota: No se crea índice adicional en CLIENTE(correo) porque la restricción
-- UQ_CLIENTE_CORREO ya crea un índice único automático en Oracle.

CREATE INDEX IDX_BOLETO_ZONA_ESTADO
    ON BOLETO (id_zona, estado);

CREATE INDEX IDX_COMPRA_FECHA_COMPRA
    ON COMPRA (fecha_hora_compra);


-- 5. PLAN DE EJECUCIÓN DESPUÉS DE CREAR ÍNDICE (P3)

EXPLAIN PLAN FOR
SELECT bo.id_boleto, bo.codigo_boleto, bo.id_zona, bo.id_asiento, bo.estado
FROM BOLETO bo
WHERE bo.id_zona = 1
  AND bo.estado = 'VIGENTE';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(format => 'BASIC +COST +BYTES +PREDICATE'));
