-- =========================================================
-- PROYECTO: PALCOBAJÍO
-- ARCHIVO: 03_consultas.sql
-- OBJETIVO: Consultas y reportes de información
-- MOTOR: ORACLE DATABASE
-- =========================================================

-- R1: Detalle completo de compras con cliente, evento, recinto y cupón
-- Pregunta: ¿Qué cliente realizó cada compra, para qué evento/recinto y qué cupón aplicó?
SELECT 
    co.folio,
    cl.nombre || ' ' || cl.apellidos AS cliente,
    ev.nombre AS evento,
    re.nombre AS recinto,
    fu.fecha_hora_inicio AS fecha_funcion,
    co.canal,
    co.metodo_pago,
    NVL(cu.codigo, 'SIN CUPÓN') AS cupon_aplicado,
    co.total
FROM COMPRA co
INNER JOIN CLIENTE cl ON co.id_cliente = cl.id_cliente
INNER JOIN FUNCION fu ON co.id_funcion = fu.id_funcion
INNER JOIN EVENTO ev ON fu.id_evento = ev.id_evento
INNER JOIN RECINTO re ON fu.id_recinto = re.id_recinto
LEFT OUTER JOIN CUPON cu ON co.id_cupon = cu.id_cupon
ORDER BY co.id_compra;

-- R2: Cartelera de funciones con artistas participantes y sus representantes
-- Pregunta: ¿Qué artistas participan en cada función, cuál es su rol y quién los representa?

SELECT 
    fu.id_funcion,
    ev.nombre AS evento,
    cat.nombre AS categoria,
    re.nombre AS recinto,
    fu.fecha_hora_inicio,
    ar.nombre_artistico AS artista,
    fa.tipo_participacion,
    rep.nombre AS representante
FROM FUNCION fu
INNER JOIN EVENTO ev ON fu.id_evento = ev.id_evento
INNER JOIN CATEGORIA cat ON ev.id_categoria = cat.id_categoria
INNER JOIN RECINTO re ON fu.id_recinto = re.id_recinto
INNER JOIN FUNCION_ARTISTA fa ON fu.id_funcion = fa.id_funcion
INNER JOIN ARTISTA ar ON fa.id_artista = ar.id_artista
INNER JOIN REPRESENTANTE rep ON ar.id_representante = rep.id_representante
ORDER BY fu.id_funcion, fa.orden_aparicion;

-- R3: Desglose de boletos vendidos por zona y asiento
-- Pregunta: ¿Qué boletos se emitieron por compra, en qué zona, asiento y estado se encuentran?
SELECT 
    co.folio,
    bo.codigo_boleto,
    ev.nombre AS evento,
    zo.nombre AS zona,
    zo.tipo_zona,
    NVL(asi.fila || '-' || asi.numero, 'N/A (General)') AS asiento,
    bo.precio_unitario,
    bo.estado
FROM BOLETO bo
INNER JOIN COMPRA co ON bo.id_compra = co.id_compra
INNER JOIN FUNCION fu ON co.id_funcion = fu.id_funcion
INNER JOIN EVENTO ev ON fu.id_evento = ev.id_evento
INNER JOIN ZONA zo ON bo.id_zona = zo.id_zona
LEFT OUTER JOIN ASIENTO asi ON bo.id_asiento = asi.id_asiento
ORDER BY bo.id_boleto;

-- R4: Rendimiento de ventas por empleado en taquilla (incluyendo supervisores sin ventas)
-- Pregunta: ¿Cuántas ventas y qué monto total ha gestionado cada empleado?
SELECT 
    em.id_empleado,
    em.nombre AS empleado,
    em.puesto,
    re.nombre AS recinto_asignado,
    COUNT(co.id_compra) AS total_ventas,
    NVL(SUM(co.total), 0) AS monto_recaudado,
FROM EMPLEADO em
INNER JOIN RECINTO re ON em.id_recinto = re.id_recinto
LEFT OUTER JOIN COMPRA co ON em.id_empleado = co.id_empleado
GROUP BY em.id_empleado, em.nombre, em.puesto, re.nombre
ORDER BY monto_recaudado DESC;

-- R5: Eventos con ingresos superiores a $2,500 MXN
-- Pregunta: ¿Qué eventos han generado más de $2,500 en ventas totales?
SELECT 
    ev.id_evento,
    ev.nombre AS evento,
    COUNT(DISTINCT co.id_compra) AS total_compras,
    SUM(co.total) AS ingresos_totales,
FROM EVENTO ev
INNER JOIN FUNCION fu ON ev.id_evento = fu.id_evento
INNER JOIN COMPRA co ON fu.id_funcion = co.id_funcion
GROUP BY ev.id_evento, ev.nombre
HAVING SUM(co.total) > 2500
ORDER BY ingresos_totales DESC;

-- R6: Clientes frecuentes (con 2 o más compras registradas)
-- Pregunta: ¿Qué clientes han realizado más de una compra y cuánto han gastado en total?
SELECT 
    cl.id_cliente,
    cl.nombre || ' ' || cl.apellidos AS cliente,
    cl.correo,
    COUNT(co.id_compra) AS cantidad_compras,
    SUM(co.total) AS gasto_total
FROM CLIENTE cl
INNER JOIN COMPRA co ON cl.id_cliente = co.id_cliente
GROUP BY cl.id_cliente, cl.nombre, cl.apellidos, cl.correo
HAVING COUNT(co.id_compra) >= 2
ORDER BY cantidad_compras DESC, gasto_total DESC;

-- R7: Jerarquía de empleados (Taquilleros y su Supervisor)
-- Pregunta: ¿Quién supervisa a cada empleado de taquilla y en qué recinto trabajan?
SELECT 
    emp.id_empleado,
    emp.nombre AS empleado,
    emp.puesto,
    rec.nombre AS recinto,
    NVL(sup.nombre, 'SIN SUPERVISOR (Nivel Directivo)') AS supervisor
FROM EMPLEADO emp
INNER JOIN RECINTO rec ON emp.id_recinto = rec.id_recinto
LEFT OUTER JOIN EMPLEADO sup ON emp.id_supervisor = sup.id_empleado
ORDER BY emp.id_empleado;

-- R8: Red de recomendaciones entre clientes
-- Pregunta: ¿Qué clientes fueron invitados por otros clientes registrados?
SELECT 
    invitado.id_cliente AS id_invitado,
    invitado.nombre || ' ' || invitado.apellidos AS cliente_invitado,
    invitado.fecha_registro,
    anfitrion.id_cliente AS id_quien_invito,
    anfitrion.nombre || ' ' || anfitrion.apellidos AS invitado_por
FROM CLIENTE invitado
INNER JOIN CLIENTE anfitrion ON invitado.id_cliente_invito = anfitrion.id_cliente
ORDER BY anfitrion.id_cliente, invitado.id_cliente;


-- R9: Compras cuyo monto supera el promedio general de ventas
-- Pregunta: ¿Qué compras tienen un total mayor al ticket promedio de PalcoBajío?
SELECT 
    co.folio,
    cl.nombre || ' ' || cl.apellidos AS cliente,
    ev.nombre AS evento,
    co.total,
    (SELECT ROUND(AVG(total), 2) FROM COMPRA) AS promedio_general
FROM COMPRA co
INNER JOIN CLIENTE cl ON co.id_cliente = cl.id_cliente
INNER JOIN FUNCION fu ON co.id_funcion = fu.id_funcion
INNER JOIN EVENTO ev ON fu.id_evento = ev.id_evento
WHERE co.total > (SELECT AVG(total) FROM COMPRA)
ORDER BY co.total DESC;

-- R10: Clientes que han comprado boletos para eventos de categoría 'Concierto'
-- Pregunta: ¿Qué clientes han adquirido entradas para eventos musicales de tipo Concierto?
SELECT 
    id_cliente,
    nombre || ' ' || apellidos AS cliente,
    correo
FROM CLIENTE
WHERE id_cliente IN (
    SELECT co.id_cliente
    FROM COMPRA co
    INNER JOIN FUNCION fu ON co.id_funcion = fu.id_funcion
    INNER JOIN EVENTO ev ON fu.id_evento = ev.id_evento
    INNER JOIN CATEGORIA cat ON ev.id_categoria = cat.id_categoria
    WHERE cat.nombre = 'Concierto'
)
ORDER BY id_cliente;

-- R11: Clientes registrados que aún NO han realizado ninguna compra
-- Pregunta: ¿Qué clientes tienen cuenta en el sistema pero cero compras registradas?
SELECT 
    cl.id_cliente,
    cl.nombre || ' ' || cl.apellidos AS cliente,
    cl.correo,
    cl.fecha_registro
FROM CLIENTE cl
WHERE NOT EXISTS (
    SELECT 1 
    FROM COMPRA co 
    WHERE co.id_cliente = cl.id_cliente
)
ORDER BY cl.id_cliente;


-- R12: Compras que tienen un reembolso aprobado
-- Pregunta: ¿Qué compras fueron canceladas/reembolsadas y cuál fue el motivo y monto?
SELECT 
    co.folio,
    cl.nombre || ' ' || cl.apellidos AS cliente,
    co.total AS total_pagado,
    rem.porcentaje_reembolso,
    rem.monto_reembolsado,
    rem.motivo
FROM COMPRA co
INNER JOIN CLIENTE cl ON co.id_cliente = cl.id_cliente
INNER JOIN REEMBOLSO rem ON co.id_compra = rem.id_compra
WHERE EXISTS (
    SELECT 1 
    FROM REEMBOLSO r 
    WHERE r.id_compra = co.id_compra
)
ORDER BY co.id_compra;




