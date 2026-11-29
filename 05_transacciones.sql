-- =========================================================
-- PROYECTO: PALCOBAJÍO
-- ARCHIVO: 05_transacciones.sql
-- OBJETIVO: Manejo de transacciones y concurrencia
-- MOTOR: ORACLE DATABASE
-- =========================================================

-- /

-- T3.4. SESIÓN 1: cuando la sesión 2 esté esperando, ejecutar:
COMMIT;

-- T3.5. Resultado observado en sesión 2 después del COMMIT:
-- ORA-20010: El asiento 103 ya está vendido.
-- La segunda compra fue rechazada por la validación del procedimiento.

-- T3.6. Verificar que solo existe un boleto para ese asiento y función.
SELECT
    c.ID_FUNCION,
    b.ID_ASIENTO,
    COUNT(*) AS BOLETOS_REGISTRADOS,
    SUM(
        CASE WHEN b.ESTADO = 'VIGENTE' THEN 1 ELSE 0 END
    ) AS BOLETOS_VIGENTES
FROM COMPRA c
JOIN BOLETO b ON b.ID_COMPRA = c.ID_COMPRA
WHERE c.ID_FUNCION = 7
  AND b.ID_ASIENTO = 103
GROUP BY c.ID_FUNCION, b.ID_ASIENTO;

-- Resultado observado:
-- ID_FUNCION = 7; ID_ASIENTO = 103; BOLETOS_REGISTRADOS = 1;
-- BOLETOS_VIGENTES = 1.


/* ============================================================================
   4. PRUEBA COMPLEMENTARIA: BLOQUEO MANUAL CON SELECT FOR UPDATE

   - Una sesión bloqueó ASIENTO.ID_ASIENTO = 103.
   - La otra sesión intentó FOR UPDATE WAIT 10 y recibió ORA-00054 al agotarse
     el tiempo de espera.
   - Al liberar el bloqueo con COMMIT, la segunda sesión pudo obtenerlo.
   - Finalmente se ejecutó ROLLBACK para liberar el bloqueo de prueba.
   ============================================================================ */

-- SESIÓN 1: bloquear la fila del asiento.
-- SELECT *
-- FROM ASIENTO
-- WHERE ID_ASIENTO = 103
-- FOR UPDATE;

-- SESIÓN 2: intentar obtener el bloqueo durante un máximo de 10 segundos.
-- SELECT *
-- FROM ASIENTO
-- WHERE ID_ASIENTO = 103
-- FOR UPDATE WAIT 10;

-- SESIÓN 1: liberar el bloqueo.
-- COMMIT;

-- SESIÓN 2: después de liberarse el bloqueo, volver a intentar.
-- SELECT *
-- FROM ASIENTO
-- WHERE ID_ASIENTO = 103
-- FOR UPDATE WAIT 10;

-- SESIÓN 2: liberar el bloqueo de prueba.
-- ROLLBACK;


/* ============================================================================
   5. VALIDACIONES FINALES
   Consultas de solo lectura para revisar las compras que se generaron.
   ============================================================================ */

-- Compra parcial PB-1004: se registraron los asientos 101 y 102.
SELECT
    c.ID_COMPRA,
    c.FOLIO,
    c.ID_FUNCION,
    c.TOTAL,
    b.ID_ASIENTO,
    b.ESTADO
FROM COMPRA c
JOIN BOLETO b ON b.ID_COMPRA = c.ID_COMPRA
WHERE c.ID_COMPRA = 1004
ORDER BY b.ID_ASIENTO;

-- Compra del asiento 103 en función 7: un boleto vigente.
SELECT
    c.ID_FUNCION,
    b.ID_ASIENTO,
    COUNT(*) AS BOLETOS_REGISTRADOS,
    SUM(CASE WHEN b.ESTADO = 'VIGENTE' THEN 1 ELSE 0 END) AS BOLETOS_VIGENTES
FROM COMPRA c
JOIN BOLETO b ON b.ID_COMPRA = c.ID_COMPRA
WHERE c.ID_FUNCION = 7
  AND b.ID_ASIENTO = 103
GROUP BY c.ID_FUNCION, b.ID_ASIENTO;


/* ============================================================================
   FIN DEL ARCHIVO 05_transacciones.sql

   RESUMEN:
   T1: error intencional ORA-20999 y ausencia de registros parciales.
   T2: 101 y 102 registrados; 109 omitido por estar ocupado.
   T3: la segunda sesión espera y luego recibe ORA-20010; queda un solo boleto
       vigente para el asiento 103 de la función 7.
===============================================================================
*/

