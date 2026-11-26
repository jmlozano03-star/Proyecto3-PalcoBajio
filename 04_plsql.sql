-- =========================================================
-- PROYECTO: PALCOBAJÍO
-- ARCHIVO: 04_plsql.sql
-- OBJETIVO: Programación mediante PL/SQL
-- MOTOR: ORACLE DATABASE
-- =========================================================

-- 1. PROCEDIMIENTOS ALMACENADOS
-- CREATE PROCEDURE
-- Operaciones relacionadas con las reglas del negocio.


SET SERVEROUTPUT ON;
-- O1. PROCEDIMIENTO: REGISTRAR UNA COMPRA

CREATE OR REPLACE PROCEDURE SP_REGISTRAR_COMPRA (
    p_id_cliente       IN NUMBER,
    p_id_funcion       IN NUMBER,
    p_id_zona          IN NUMBER,
    p_lista_asientos   IN VARCHAR2,
    p_cantidad         IN NUMBER,
    p_id_cupon         IN NUMBER DEFAULT NULL
)
AS
    v_id_compra       NUMBER;
    v_id_boleto       NUMBER;
    v_id_evento       NUMBER;
    v_id_recinto      NUMBER;
    v_fecha_funcion   DATE;
    v_estado          VARCHAR2(15);
    v_clasificacion   VARCHAR2(3);
    v_fecha_nac       DATE;
    v_tipo_zona       VARCHAR2(15);
    v_capacidad       NUMBER;
    v_precio          NUMBER(10,2);
    v_total           NUMBER(10,2);
    v_descuento       NUMBER := 0;
    v_porcentaje      NUMBER := 0;
    v_id_asiento      NUMBER;
    v_asientos        NUMBER;
    v_vendidos        NUMBER;
    v_usos_actuales   NUMBER;
    v_usos_maximos    NUMBER;
    v_fecha_inicio    DATE;
    v_fecha_fin       DATE;
    v_evento_cupon    NUMBER;
    v_texto_asientos  VARCHAR2(4000);
    v_posicion        NUMBER := 1;
    v_token           VARCHAR2(100);
BEGIN
    SAVEPOINT SP_COMPRA_INICIO;

    IF p_cantidad < 1 OR p_cantidad > 8 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'La compra debe contener entre 1 y 8 boletos.'
        );
    END IF;

    SELECT f.id_evento,
           f.id_recinto,
           f.fecha_hora_inicio,
           f.estado,
           e.clasificacion_edad
    INTO   v_id_evento,
           v_id_recinto,
           v_fecha_funcion,
           v_estado,
           v_clasificacion
    FROM FUNCION f
    JOIN EVENTO e ON e.id_evento = f.id_evento
    WHERE f.id_funcion = p_id_funcion;

    IF v_estado <> 'PROGRAMADA' THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'No se puede vender: la función no está programada.'
        );
    END IF;

    IF v_fecha_funcion <= SYSDATE THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'La función ya inició; no se pueden vender boletos.'
        );
    END IF;

    SELECT fecha_nacimiento
    INTO v_fecha_nac
    FROM CLIENTE
    WHERE id_cliente = p_id_cliente;

    IF v_clasificacion = 'B15'
       AND MONTHS_BETWEEN(SYSDATE, v_fecha_nac) / 12 < 15 THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'El evento requiere una edad mínima de 15 años.'
        );
    END IF;

    IF v_clasificacion = 'C'
       AND MONTHS_BETWEEN(SYSDATE, v_fecha_nac) / 12 < 18 THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'El evento requiere una edad mínima de 18 años.'
        );
    END IF;

    SELECT z.tipo_zona, z.capacidad
    INTO v_tipo_zona, v_capacidad
    FROM ZONA z
    WHERE z.id_zona = p_id_zona
      AND z.id_recinto = v_id_recinto;

    SELECT precio
    INTO v_precio
    FROM PRECIO_ZONA_FUNCION
    WHERE id_funcion = p_id_funcion
      AND id_zona = p_id_zona;

    IF v_tipo_zona = 'NUMERADA' THEN

        IF p_lista_asientos IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20006,
                'La zona numerada requiere indicar los asientos.'
            );
        END IF;

        v_asientos := REGEXP_COUNT(p_lista_asientos, ',') + 1;

        IF v_asientos <> p_cantidad THEN
            RAISE_APPLICATION_ERROR(
                -20007,
                'La cantidad indicada no coincide con los asientos.'
            );
        END IF;

        v_texto_asientos := p_lista_asientos;

        FOR i IN 1 .. p_cantidad LOOP
            v_token := TRIM(REGEXP_SUBSTR(
                v_texto_asientos,
                '[^,]+',
                1,
                i
            ));

            IF v_token IS NULL OR NOT REGEXP_LIKE(v_token, '^[0-9]+$') THEN
                RAISE_APPLICATION_ERROR(
                    -20008,
                    'La lista contiene un identificador de asiento inválido.'
                );
            END IF;

            v_id_asiento := TO_NUMBER(v_token);

            SELECT COUNT(*)
            INTO v_vendidos
            FROM ASIENTO
            WHERE id_asiento = v_id_asiento
              AND id_zona = p_id_zona;

            IF v_vendidos = 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20009,
                    'Uno de los asientos no pertenece a la zona seleccionada.'
                );
            END IF;

            SELECT COUNT(*)
            INTO v_vendidos
            FROM BOLETO b
            JOIN COMPRA c ON c.id_compra = b.id_compra
            WHERE c.id_funcion = p_id_funcion
              AND b.id_asiento = v_id_asiento
              AND b.estado <> 'CANCELADO';

            IF v_vendidos > 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20010,
                    'El asiento ' || v_id_asiento || ' ya está vendido.'
                );
            END IF;
        END LOOP;

    ELSE
        IF p_lista_asientos IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(
                -20011,
                'Una zona general no debe llevar asientos.'
            );
        END IF;

        SELECT COUNT(*)
        INTO v_vendidos
        FROM BOLETO b
        JOIN COMPRA c ON c.id_compra = b.id_compra
        WHERE c.id_funcion = p_id_funcion
          AND b.id_zona = p_id_zona
          AND b.estado <> 'CANCELADO';

        IF v_vendidos + p_cantidad > v_capacidad THEN
            RAISE_APPLICATION_ERROR(
                -20012,
                'No hay capacidad suficiente en la zona general.'
            );
        END IF;
    END IF;

    IF p_id_cupon IS NOT NULL THEN
        SELECT porcentaje_descuento,
               usos_actuales,
               usos_maximos,
               fecha_inicio,
               fecha_fin,
               id_evento
        INTO v_porcentaje,
             v_usos_actuales,
             v_usos_maximos,
             v_fecha_inicio,
             v_fecha_fin,
             v_evento_cupon
        FROM CUPON
        WHERE id_cupon = p_id_cupon
        FOR UPDATE;

        IF SYSDATE NOT BETWEEN v_fecha_inicio AND v_fecha_fin THEN
            RAISE_APPLICATION_ERROR(
                -20013,
                'El cupón no está vigente.'
            );
        END IF;

        IF v_usos_actuales >= v_usos_maximos THEN
            RAISE_APPLICATION_ERROR(
                -20014,
                'El cupón ya alcanzó su límite de usos.'
            );
        END IF;

        IF v_evento_cupon IS NOT NULL
           AND v_evento_cupon <> v_id_evento THEN
            RAISE_APPLICATION_ERROR(
                -20015,
                'El cupón no corresponde a este evento.'
            );
        END IF;
    END IF;

    v_total := v_precio * p_cantidad;

    IF p_id_cupon IS NOT NULL THEN
        v_descuento := v_total * (v_porcentaje / 100);
        v_total := v_total - v_descuento;
    END IF;

    v_id_compra := SEQ_COMPRA.NEXTVAL;

    INSERT INTO COMPRA (
        id_compra,
        folio,
        id_cliente,
        id_funcion,
        fecha_hora_compra,
        canal,
        metodo_pago,
        id_empleado,
        id_cupon,
        total
    )
    VALUES (
        v_id_compra,
        'PB-' || v_id_compra,
        p_id_cliente,
        p_id_funcion,
        SYSDATE,
        'EN LINEA',
        'TARJETA',
        NULL,
        p_id_cupon,
        v_total
    );

    FOR i IN 1 .. p_cantidad LOOP

        v_id_boleto := SEQ_BOLETO.NEXTVAL;

        IF v_tipo_zona = 'NUMERADA' THEN
            v_token := TRIM(REGEXP_SUBSTR(
                p_lista_asientos,
                '[^,]+',
                1,
                i
            ));

            v_id_asiento := TO_NUMBER(v_token);
        ELSE
            v_id_asiento := NULL;
        END IF;

        INSERT INTO BOLETO (
            id_boleto,
            codigo_boleto,
            id_compra,
            id_zona,
            id_asiento,
            precio_unitario,
            estado
        )
        VALUES (
            v_id_boleto,
            'BOL-' || v_id_boleto,
            v_id_compra,
            p_id_zona,
            v_id_asiento,
            v_precio,
            'VIGENTE'
        );
    END LOOP;

    -- Actualizar usos del cupón
    IF p_id_cupon IS NOT NULL THEN
        UPDATE CUPON
        SET usos_actuales = usos_actuales + 1
        WHERE id_cupon = p_id_cupon;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Compra registrada correctamente.');
    DBMS_OUTPUT.PUT_LINE('Folio: PB-' || v_id_compra);
    DBMS_OUTPUT.PUT_LINE('Boletos: ' || p_cantidad);
    DBMS_OUTPUT.PUT_LINE('Total: $' || TO_CHAR(v_total, 'FM9999990.00'));

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO SP_COMPRA_INICIO;
        RAISE_APPLICATION_ERROR(
            -20016,
            'No se encontró el cliente, la función, la zona o el precio solicitado.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO SP_COMPRA_INICIO;
        RAISE;
END;
/

-- 2. FUNCIONES
-- CREATE FUNCTION
-- Operaciones que devuelvan un resultado.

-- Cancelar una compra y calcular el reembolso
  
CREATE OR REPLACE PROCEDURE SP_CANCELAR_COMPRA (
    p_id_compra IN NUMBER
)
AS
    v_id_funcion NUMBER;
    v_fecha      DATE;
    v_total      NUMBER(10,2);
    v_dias       NUMBER;
    v_porcentaje NUMBER;
    v_monto      NUMBER(10,2);
    v_estado     VARCHAR2(15);
    v_existe     NUMBER;
BEGIN
    SAVEPOINT SP_CANCELACION_INICIO;

    SELECT c.id_funcion,
           c.total,
           f.fecha_hora_inicio,
           f.estado
    INTO v_id_funcion,
         v_total,
         v_fecha,
         v_estado
    FROM COMPRA c
    JOIN FUNCION f ON f.id_funcion = c.id_funcion
    WHERE c.id_compra = p_id_compra
    FOR UPDATE OF c.total;

    SELECT COUNT(*)
    INTO v_existe
    FROM BOLETO
    WHERE id_compra = p_id_compra
      AND estado <> 'CANCELADO';

    IF v_existe = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20020,
            'La compra ya no tiene boletos vigentes.'
        );
    END IF;

    IF v_estado = 'REALIZADA' THEN
        RAISE_APPLICATION_ERROR(
            -20021,
            'No se puede cancelar una compra de una función realizada.'
        );
    END IF;

    v_dias := TRUNC(v_fecha) - TRUNC(SYSDATE);

    IF v_dias >= 7 THEN
        v_porcentaje := 100;
    ELSIF v_dias >= 2 THEN
        v_porcentaje := 50;
    ELSE
        v_porcentaje := 0;
    END IF;

    v_monto := v_total * (v_porcentaje / 100);

    UPDATE BOLETO
    SET estado = 'CANCELADO'
    WHERE id_compra = p_id_compra
      AND estado = 'VIGENTE';

    IF v_porcentaje > 0 THEN
        INSERT INTO REEMBOLSO (
            id_reembolso,
            id_compra,
            fecha_reembolso,
            porcentaje_reembolso,
            monto_reembolsado,
            motivo
        )
        VALUES (
            SEQ_REEMBOLSO.NEXTVAL,
            p_id_compra,
            SYSDATE,
            v_porcentaje,
            v_monto,
            'Cancelación solicitada por el cliente'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('Compra cancelada correctamente.');
    DBMS_OUTPUT.PUT_LINE('Porcentaje de reembolso: ' || v_porcentaje || '%');
    DBMS_OUTPUT.PUT_LINE('Monto a reembolsar: $' || TO_CHAR(v_monto, 'FM9999990.00'));

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO SP_CANCELACION_INICIO;
        RAISE_APPLICATION_ERROR(-20022, 'La compra no existe.');

    WHEN OTHERS THEN
        ROLLBACK TO SP_CANCELACION_INICIO;
        RAISE;
END;
/

--Cancelar una función y reembolsar sus compras
  
CREATE OR REPLACE PROCEDURE SP_CANCELAR_FUNCION (
    p_id_funcion IN NUMBER
)
AS
    v_estado VARCHAR2(15);
    v_total  NUMBER(10,2);
BEGIN
    SAVEPOINT SP_FUNCION_INICIO;

    SELECT estado
    INTO v_estado
    FROM FUNCION
    WHERE id_funcion = p_id_funcion
    FOR UPDATE;

    IF v_estado = 'REALIZADA' THEN
        RAISE_APPLICATION_ERROR(
            -20030,
            'No se puede cancelar una función que ya se realizó.'
        );
    END IF;

    IF v_estado = 'CANCELADA' THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'La función ya está cancelada.'
        );
    END IF;

    UPDATE FUNCION
    SET estado = 'CANCELADA'
    WHERE id_funcion = p_id_funcion;

    FOR r IN (
        SELECT c.id_compra, c.total
        FROM COMPRA c
        WHERE c.id_funcion = p_id_funcion
          AND EXISTS (
              SELECT 1
              FROM BOLETO b
              WHERE b.id_compra = c.id_compra
                AND b.estado = 'VIGENTE'
          )
    )
    LOOP
        v_total := r.total;

        UPDATE BOLETO
        SET estado = 'CANCELADO'
        WHERE id_compra = r.id_compra
          AND estado = 'VIGENTE';

        INSERT INTO REEMBOLSO (
            id_reembolso,
            id_compra,
            fecha_reembolso,
            porcentaje_reembolso,
            monto_reembolsado,
            motivo
        )
        VALUES (
            SEQ_REEMBOLSO.NEXTVAL,
            r.id_compra,
            SYSDATE,
            100,
            v_total,
            'Cancelación de función por decisión del promotor'
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(
        'Función cancelada y compras vigentes reembolsadas al 100 %.'
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO SP_FUNCION_INICIO;
        RAISE_APPLICATION_ERROR(-20032, 'La función no existe.');

    WHEN OTHERS THEN
        ROLLBACK TO SP_FUNCION_INICIO;
        RAISE;
END;
/

--Registrar el acceso de un boleto
CREATE OR REPLACE PROCEDURE SP_REGISTRAR_ACCESO (
    p_id_boleto IN NUMBER
)
AS
    v_estado       VARCHAR2(15);
    v_estado_func  VARCHAR2(15);
BEGIN
    SAVEPOINT SP_ACCESO_INICIO;

    SELECT b.estado, f.estado
    INTO v_estado, v_estado_func
    FROM BOLETO b
    JOIN COMPRA c ON c.id_compra = b.id_compra
    JOIN FUNCION f ON f.id_funcion = c.id_funcion
    WHERE b.id_boleto = p_id_boleto
    FOR UPDATE OF b.estado;

    IF v_estado <> 'VIGENTE' THEN
        RAISE_APPLICATION_ERROR(
            -20040,
            'El boleto no está vigente o ya fue utilizado.'
        );
    END IF;

    IF v_estado_func = 'CANCELADA' THEN
        RAISE_APPLICATION_ERROR(
            -20041,
            'No se permite el acceso a una función cancelada.'
        );
    END IF;

    UPDATE BOLETO
    SET estado = 'USADO',
        fecha_hora_acceso = SYSDATE
    WHERE id_boleto = p_id_boleto;

    DBMS_OUTPUT.PUT_LINE('Acceso registrado correctamente.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO SP_ACCESO_INICIO;
        RAISE_APPLICATION_ERROR(-20042, 'El boleto no existe.');

    WHEN OTHERS THEN
        ROLLBACK TO SP_ACCESO_INICIO;
        RAISE;
END;
/

--Función para calcular el total de una compra
CREATE OR REPLACE FUNCTION FN_TOTAL_COMPRA (
    p_id_compra IN NUMBER
)
RETURN NUMBER
AS
    v_subtotal NUMBER(10,2);
    v_descuento NUMBER := 0;
    v_porcentaje NUMBER := 0;
    v_id_cupon NUMBER;
BEGIN
    SELECT NVL(SUM(b.precio_unitario), 0),
           c.id_cupon
    INTO v_subtotal,
         v_id_cupon
    FROM COMPRA c
    LEFT JOIN BOLETO b
        ON b.id_compra = c.id_compra
       AND b.estado <> 'CANCELADO'
    WHERE c.id_compra = p_id_compra
    GROUP BY c.id_cupon;

    IF v_id_cupon IS NOT NULL THEN
        SELECT porcentaje_descuento
        INTO v_porcentaje
        FROM CUPON
        WHERE id_cupon = v_id_cupon;

        v_descuento := v_subtotal * (v_porcentaje / 100);
    END IF;

    RETURN v_subtotal - v_descuento;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20050,
            'No se encontró la compra o el cupón.'
        );
END;
/

--Función para calcular la ocupación de una función
CREATE OR REPLACE FUNCTION FN_OCUPACION_FUNCION (
    p_id_funcion IN NUMBER
)
RETURN NUMBER
AS
    v_vendidos NUMBER;
    v_capacidad NUMBER;
BEGIN
    SELECT NVL(SUM(z.capacidad), 0)
    INTO v_capacidad
    FROM PRECIO_ZONA_FUNCION p
    JOIN ZONA z ON z.id_zona = p.id_zona
    WHERE p.id_funcion = p_id_funcion;

    SELECT COUNT(*)
    INTO v_vendidos
    FROM BOLETO b
    JOIN COMPRA c ON c.id_compra = b.id_compra
    WHERE c.id_funcion = p_id_funcion
      AND b.estado <> 'CANCELADO';

    IF v_capacidad = 0 THEN
        RETURN 0;
    END IF;

    RETURN ROUND((v_vendidos / v_capacidad) * 100, 2);
END;
/




-- 3. TRIGGERS
-- CREATE TRIGGER
-- Automatización de acciones ante determinados eventos.

CREATE OR REPLACE TRIGGER TRG_VALIDAR_BOLETO
BEFORE INSERT OR UPDATE OF id_compra, id_zona, id_asiento
ON BOLETO
FOR EACH ROW
DECLARE
    v_recinto_funcion NUMBER;
    v_recinto_zona NUMBER;
    v_tipo_zona VARCHAR2(15);
    v_zona_asiento NUMBER;
BEGIN
    SELECT f.id_recinto
    INTO v_recinto_funcion
    FROM COMPRA c
    JOIN FUNCION f ON f.id_funcion = c.id_funcion
    WHERE c.id_compra = :NEW.id_compra;

    SELECT id_recinto, tipo_zona
    INTO v_recinto_zona, v_tipo_zona
    FROM ZONA
    WHERE id_zona = :NEW.id_zona;

    IF v_recinto_funcion <> v_recinto_zona THEN
        RAISE_APPLICATION_ERROR(
            -20060,
            'La zona no pertenece al recinto de la función.'
        );
    END IF;

    IF v_tipo_zona = 'NUMERADA' AND :NEW.id_asiento IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20061,
            'Una zona numerada requiere un asiento.'
        );
    END IF;

    IF v_tipo_zona = 'GENERAL' AND :NEW.id_asiento IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(
            -20062,
            'Una zona general no debe tener asiento asignado.'
        );
    END IF;

    IF :NEW.id_asiento IS NOT NULL THEN
        SELECT id_zona
        INTO v_zona_asiento
        FROM ASIENTO
        WHERE id_asiento = :NEW.id_asiento;

        IF v_zona_asiento <> :NEW.id_zona THEN
            RAISE_APPLICATION_ERROR(
                -20063,
                'El asiento no pertenece a la zona indicada.'
            );
        END IF;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_ESTADO_BOLETO
BEFORE UPDATE OF estado
ON BOLETO
FOR EACH ROW
BEGIN
    IF :OLD.estado IN ('USADO', 'CANCELADO')
       AND :NEW.estado <> :OLD.estado THEN

        RAISE_APPLICATION_ERROR(
            -20070,
            'Un boleto usado o cancelado no puede volver a activarse.'
        );
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_HISTORIAL_PRECIO
AFTER UPDATE OF precio
ON PRECIO_ZONA_FUNCION
FOR EACH ROW
BEGIN
    IF :OLD.precio <> :NEW.precio THEN
        INSERT INTO HISTORIAL_PRECIO (
            id_historial,
            id_funcion,
            id_zona,
            precio_anterior,
            precio_nuevo,
            fecha_cambio,
            modificado_por
        )
        VALUES (
            SEQ_HISTORIAL.NEXTVAL,
            :NEW.id_funcion,
            :NEW.id_zona,
            :OLD.precio,
            :NEW.precio,
            SYSDATE,
            USER
        );
    END IF;
END;
/


  --validar que el precio corresponda al recinto de la función
CREATE OR REPLACE TRIGGER TRG_VALIDAR_PRECIO_ZONA
BEFORE INSERT OR UPDATE OF id_funcion, id_zona
ON PRECIO_ZONA_FUNCION
FOR EACH ROW
DECLARE
    v_recinto_funcion NUMBER;
    v_recinto_zona NUMBER;
BEGIN
    SELECT id_recinto
    INTO v_recinto_funcion
    FROM FUNCION
    WHERE id_funcion = :NEW.id_funcion;

    SELECT id_recinto
    INTO v_recinto_zona
    FROM ZONA
    WHERE id_zona = :NEW.id_zona;

    IF v_recinto_funcion <> v_recinto_zona THEN
        RAISE_APPLICATION_ERROR(
            -20080,
            'No se puede asignar un precio a una zona de otro recinto.'
        );
    END IF;
END;
/


-- 5. VALIDACIÓN
-- Ejecución y comprobación de los objetos PL/SQL.
SELECT
    object_name,
    object_type,
    status
FROM user_objects
WHERE object_name IN (
    'SP_REGISTRAR_COMPRA',
    'SP_CANCELAR_COMPRA',
    'SP_CANCELAR_FUNCION',
    'SP_REGISTRAR_ACCESO',
    'FN_TOTAL_COMPRA',
    'FN_OCUPACION_FUNCION',
    'TRG_VALIDAR_BOLETO',
    'TRG_ESTADO_BOLETO',
    'TRG_HISTORIAL_PRECIO',
    'TRG_VALIDAR_PRECIO_ZONA'
)
ORDER BY object_type, object_name;

SELECT
    name,
    type,
    line,
    position,
    text
FROM user_errors
ORDER BY name, sequence;

-- Pruebas de los procedimientos

SELECT id_cliente, nombre, apellidos
FROM CLIENTE
ORDER BY id_cliente;

SELECT id_funcion, id_evento, fecha_hora_inicio, estado
FROM FUNCION
ORDER BY id_funcion;

SELECT id_zona, id_recinto, nombre, tipo_zona, capacidad
FROM ZONA
ORDER BY id_zona;

SELECT id_asiento, id_zona, fila, numero
FROM ASIENTO
ORDER BY id_zona, fila, numero;

SELECT id_funcion, id_zona, precio
FROM PRECIO_ZONA_FUNCION
ORDER BY id_funcion, id_zona;


--Prueba O1: registrar una compra válida
BEGIN
    SP_REGISTRAR_COMPRA(
        p_id_cliente     => 1,
        p_id_funcion     => 1,
        p_id_zona        => 1,
        p_lista_asientos => '10,11',
        p_cantidad       => 2,
        p_id_cupon        => NULL
    );
END;
/


--Prueba O1: intentar vender un asiento ya vendido
BEGIN
    SP_REGISTRAR_COMPRA(
        p_id_cliente     => 1,
        p_id_funcion     => 1,
        p_id_zona        => 1,
        p_lista_asientos => '10,11',
        p_cantidad       => 2,
        p_id_cupon        => NULL
    );
END;
/

--Prueba O2: cancelar una compra
SELECT
    c.id_compra,
    c.total,
    f.fecha_hora_inicio,
    COUNT(b.id_boleto) AS boletos_vigentes
FROM COMPRA c
JOIN FUNCION f ON f.id_funcion = c.id_funcion
JOIN BOLETO b ON b.id_compra = c.id_compra
WHERE b.estado = 'VIGENTE'
  AND NOT EXISTS (
      SELECT 1
      FROM REEMBOLSO r
      WHERE r.id_compra = c.id_compra
  )
GROUP BY c.id_compra, c.total, f.fecha_hora_inicio
ORDER BY f.fecha_hora_inicio;

BEGIN
    SP_CANCELAR_COMPRA(
        p_id_compra => 1
    );
END;
/

--Prueba O2: compra inexistente
BEGIN
    SP_CANCELAR_COMPRA(
        p_id_compra => 999999
    );
END;
/

-- Prueba O3: cancelar una función
SELECT id_funcion, fecha_hora_inicio, estado
FROM FUNCION
WHERE estado = 'PROGRAMADA'
  AND fecha_hora_inicio > SYSDATE;

BEGIN
    SP_CANCELAR_FUNCION(
        p_id_funcion => 1
    );
END;
/

SELECT id_funcion, estado
FROM FUNCION
WHERE id_funcion = 1;

SELECT
    c.id_compra,
    r.porcentaje_reembolso,
    r.monto_reembolsado,
    r.motivo
FROM COMPRA c
JOIN REEMBOLSO r ON r.id_compra = c.id_compra
WHERE c.id_funcion = 1;


-- Prueba O3: función inexistente
BEGIN
    SP_CANCELAR_FUNCION(
        p_id_funcion => 999999
    );
END;
/

 -- Prueba O4: registrar acceso 
SELECT id_boleto, id_compra, estado
FROM BOLETO
WHERE estado = 'VIGENTE';

BEGIN
    SP_REGISTRAR_ACCESO(
        p_id_boleto => 1
    );
END;
/

SELECT id_boleto, estado, fecha_hora_acceso
FROM BOLETO
WHERE id_boleto = 1;

-- Prueba O4: intentar registrar el mismo acceso por segunda vez
BEGIN
    SP_REGISTRAR_ACCESO(
        p_id_boleto => 1
    );
END;
/

-- Prueba O5: calcular el total de una compra
SELECT
    id_compra,
    total AS TOTAL_GUARDADO,
    FN_TOTAL_COMPRA(id_compra) AS TOTAL_CALCULADO
FROM COMPRA
ORDER BY id_compra;

-- Prueba O5: calcular la ocupación
SELECT
    f.id_funcion,
    f.id_evento,
    FN_OCUPACION_FUNCION(f.id_funcion) AS PORCENTAJE_OCUPACION
FROM FUNCION f
ORDER BY f.id_funcion;

-- Prueba O5: identificador de compra inexistente
SELECT FN_TOTAL_COMPRA(999999)
FROM DUAL;

--Prueba O6: modificar un precio y comprobar el historial
SELECT *
FROM PRECIO_ZONA_FUNCION
ORDER BY id_funcion, id_zona;

UPDATE PRECIO_ZONA_FUNCION
SET precio = precio + 10
WHERE id_funcion = 1
  AND id_zona = 1;

SELECT *
FROM HISTORIAL_PRECIO
ORDER BY id_historial DESC;




