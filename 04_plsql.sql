-- =========================================================
-- PROYECTO: PALCOBAJÍO
-- ARCHIVO: 04_plsql.sql
-- OBJETIVO: Programación mediante PL/SQL (Fase 7)
-- MOTOR: ORACLE DATABASE
--
-- CONTENIDO
--   0. Secuencias (se crean solo si faltan)
--   1. Procedimientos almacenados (O1 a O4)
--   2. Funciones (O5)
--   3. Triggers (O6 y reglas de integridad)
--   4. Validación de los objetos creados
--   5. Casos de prueba (todos se revierten con ROLLBACK al final)
-- =========================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    PROCEDURE crear_si_falta(p_seq VARCHAR2, p_tabla VARCHAR2, p_col VARCHAR2) IS
        v_existe NUMBER;
        v_inicio NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_existe
        FROM user_sequences
        WHERE sequence_name = p_seq;

        IF v_existe = 0 THEN
            EXECUTE IMMEDIATE
                'SELECT NVL(MAX(' || p_col || '), 0) + 1 FROM ' || p_tabla
                INTO v_inicio;
            EXECUTE IMMEDIATE
                'CREATE SEQUENCE ' || p_seq ||
                ' START WITH ' || v_inicio || ' INCREMENT BY 1 NOCACHE';
            DBMS_OUTPUT.PUT_LINE('Secuencia ' || p_seq || ' creada desde ' || v_inicio);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Secuencia ' || p_seq || ' ya existe (se conserva).');
        END IF;
    END;
BEGIN
    crear_si_falta('SEQ_COMPRA',    'COMPRA',           'id_compra');
    crear_si_falta('SEQ_BOLETO',    'BOLETO',           'id_boleto');
    crear_si_falta('SEQ_REEMBOLSO', 'REEMBOLSO',        'id_reembolso');
    crear_si_falta('SEQ_HISTORIAL', 'HISTORIAL_PRECIO', 'id_historial');
END;
/

-- =========================================================
-- 1. PROCEDIMIENTOS ALMACENADOS
-- =========================================================

-- ---------------------------------------------------------
-- O1. REGISTRAR UNA COMPRA
-- ---------------------------------------------------------
CREATE OR REPLACE PROCEDURE SP_REGISTRAR_COMPRA (
    p_id_cliente     IN NUMBER,
    p_id_funcion     IN NUMBER,
    p_id_zona        IN NUMBER,
    p_lista_asientos IN VARCHAR2,
    p_cantidad       IN NUMBER,
    p_id_cupon       IN NUMBER DEFAULT NULL
)
AS
    TYPE t_lista  IS TABLE OF NUMBER  INDEX BY PLS_INTEGER;
    TYPE t_vistos IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;

    v_ids            t_lista;
    v_vistos         t_vistos;

    v_id_compra      NUMBER;
    v_id_boleto      NUMBER;
    v_id_evento      NUMBER;
    v_id_recinto     NUMBER;
    v_fecha_funcion  DATE;
    v_estado         VARCHAR2(30);
    v_clasificacion  VARCHAR2(30);
    v_fecha_nac      DATE;
    v_edad           NUMBER;
    v_tipo_zona      VARCHAR2(30);
    v_capacidad      NUMBER;
    v_precio         NUMBER(10,2);
    v_total          NUMBER(10,2);
    v_porcentaje     NUMBER := 0;
    v_id_asiento     NUMBER;
    v_existe         NUMBER;
    v_vendidos       NUMBER;
    v_usos_actuales  NUMBER;
    v_usos_maximos   NUMBER;
    v_fecha_inicio   DATE;
    v_fecha_fin      DATE;
    v_evento_cupon   NUMBER;
    v_token          VARCHAR2(100);
    v_paso           VARCHAR2(80);
BEGIN
    SAVEPOINT SP_COMPRA_INICIO;

    IF p_cantidad IS NULL OR p_cantidad < 1 OR p_cantidad > 8 THEN
        RAISE_APPLICATION_ERROR(-20001,
            'La compra debe contener entre 1 y 8 boletos.');
    END IF;

    -- Función: se bloquea la fila para que dos compras simultáneas
    -- no puedan vender el mismo asiento.
    v_paso := 'la función';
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
    WHERE f.id_funcion = p_id_funcion
    FOR UPDATE OF f.estado;

    IF v_estado <> 'PROGRAMADA' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'No se puede vender: la función no está programada.');
    END IF;

    IF v_fecha_funcion <= SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20003,
            'La función ya inició; no se pueden vender boletos.');
    END IF;

    v_paso := 'el cliente';
    SELECT fecha_nacimiento
    INTO v_fecha_nac
    FROM CLIENTE
    WHERE id_cliente = p_id_cliente;

    v_edad := TRUNC(MONTHS_BETWEEN(SYSDATE, v_fecha_nac) / 12);

    IF v_clasificacion = 'B15' AND v_edad < 15 THEN
        RAISE_APPLICATION_ERROR(-20004,
            'El evento requiere una edad mínima de 15 años.');
    END IF;

    IF v_clasificacion = 'C' AND v_edad < 18 THEN
        RAISE_APPLICATION_ERROR(-20005,
            'El evento requiere una edad mínima de 18 años.');
    END IF;

    v_paso := 'la zona en el recinto de la función';
    SELECT z.tipo_zona, z.capacidad
    INTO v_tipo_zona, v_capacidad
    FROM ZONA z
    WHERE z.id_zona = p_id_zona
      AND z.id_recinto = v_id_recinto;

    v_paso := 'el precio de la zona para esta función';
    SELECT precio
    INTO v_precio
    FROM PRECIO_ZONA_FUNCION
    WHERE id_funcion = p_id_funcion
      AND id_zona = p_id_zona;

    IF v_tipo_zona = 'NUMERADA' THEN

        IF p_lista_asientos IS NULL THEN
            RAISE_APPLICATION_ERROR(-20006,
                'La zona numerada requiere indicar los asientos.');
        END IF;

        IF REGEXP_COUNT(p_lista_asientos, ',') + 1 <> p_cantidad THEN
            RAISE_APPLICATION_ERROR(-20007,
                'La cantidad indicada no coincide con los asientos.');
        END IF;

        FOR i IN 1 .. p_cantidad LOOP
            v_token := TRIM(REGEXP_SUBSTR(p_lista_asientos, '[^,]+', 1, i));

            IF v_token IS NULL OR NOT REGEXP_LIKE(v_token, '^[0-9]+$') THEN
                RAISE_APPLICATION_ERROR(-20008,
                    'La lista contiene un identificador de asiento inválido.');
            END IF;

            v_id_asiento := TO_NUMBER(v_token);

            IF v_vistos.EXISTS(v_id_asiento) THEN
                RAISE_APPLICATION_ERROR(-20017,
                    'El asiento ' || v_id_asiento ||
                    ' está repetido en la lista.');
            END IF;
            v_vistos(v_id_asiento) := TRUE;
            v_ids(i) := v_id_asiento;

            SELECT COUNT(*)
            INTO v_existe
            FROM ASIENTO
            WHERE id_asiento = v_id_asiento
              AND id_zona = p_id_zona;

            IF v_existe = 0 THEN
                RAISE_APPLICATION_ERROR(-20009,
                    'El asiento ' || v_id_asiento ||
                    ' no pertenece a la zona seleccionada.');
            END IF;

            SELECT COUNT(*)
            INTO v_vendidos
            FROM BOLETO b
            JOIN COMPRA c ON c.id_compra = b.id_compra
            WHERE c.id_funcion = p_id_funcion
              AND b.id_asiento = v_id_asiento
              AND b.estado <> 'CANCELADO';

            IF v_vendidos > 0 THEN
                RAISE_APPLICATION_ERROR(-20010,
                    'El asiento ' || v_id_asiento || ' ya está vendido.');
            END IF;
        END LOOP;

    ELSE
        IF p_lista_asientos IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(-20011,
                'Una zona general no debe llevar asientos.');
        END IF;

        SELECT COUNT(*)
        INTO v_vendidos
        FROM BOLETO b
        JOIN COMPRA c ON c.id_compra = b.id_compra
        WHERE c.id_funcion = p_id_funcion
          AND b.id_zona = p_id_zona
          AND b.estado <> 'CANCELADO';

        IF v_vendidos + p_cantidad > v_capacidad THEN
            RAISE_APPLICATION_ERROR(-20012,
                'No hay capacidad suficiente en la zona general.');
        END IF;
    END IF;

    IF p_id_cupon IS NOT NULL THEN
        v_paso := 'el cupón';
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

        -- Vigencia por día: el cupón sirve hasta el último día completo.
        IF TRUNC(SYSDATE) NOT BETWEEN TRUNC(v_fecha_inicio)
                                  AND TRUNC(v_fecha_fin) THEN
            RAISE_APPLICATION_ERROR(-20013, 'El cupón no está vigente.');
        END IF;

        IF v_usos_actuales >= v_usos_maximos THEN
            RAISE_APPLICATION_ERROR(-20014,
                'El cupón ya alcanzó su límite de usos.');
        END IF;

        IF v_evento_cupon IS NOT NULL AND v_evento_cupon <> v_id_evento THEN
            RAISE_APPLICATION_ERROR(-20015,
                'El cupón no corresponde a este evento.');
        END IF;
    END IF;

    v_total := ROUND(v_precio * p_cantidad * (1 - v_porcentaje / 100), 2);

    v_id_compra := SEQ_COMPRA.NEXTVAL;

    INSERT INTO COMPRA (
        id_compra, folio, id_cliente, id_funcion, fecha_hora_compra,
        canal, metodo_pago, id_empleado, id_cupon, total
    )
    VALUES (
        v_id_compra, 'PB-' || v_id_compra, p_id_cliente, p_id_funcion,
        SYSDATE, 'EN LINEA', 'TARJETA', NULL, p_id_cupon, v_total
    );

    FOR i IN 1 .. p_cantidad LOOP
        v_id_boleto := SEQ_BOLETO.NEXTVAL;

        IF v_tipo_zona = 'NUMERADA' THEN
            v_id_asiento := v_ids(i);
        ELSE
            v_id_asiento := NULL;
        END IF;

        INSERT INTO BOLETO (
            id_boleto, codigo_boleto, id_compra, id_zona,
            id_asiento, precio_unitario, estado
        )
        VALUES (
            v_id_boleto, 'BOL-' || v_id_boleto, v_id_compra, p_id_zona,
            v_id_asiento, v_precio, 'VIGENTE'
        );
    END LOOP;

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
        RAISE_APPLICATION_ERROR(-20016, 'No se encontró ' || v_paso || '.');

    WHEN OTHERS THEN
        ROLLBACK TO SP_COMPRA_INICIO;
        RAISE;
END;
/

-- ---------------------------------------------------------
-- O2. CANCELAR UNA COMPRA Y CALCULAR EL REEMBOLSO
--     7 días o más: 100 %  |  2 a 6 días: 50 %  |  menos de 2: 0 %
-- ---------------------------------------------------------
CREATE OR REPLACE PROCEDURE SP_CANCELAR_COMPRA (
    p_id_compra IN NUMBER
)
AS
    v_total      NUMBER(10,2);
    v_fecha      DATE;
    v_estado     VARCHAR2(30);
    v_dias       NUMBER;
    v_porcentaje NUMBER;
    v_monto      NUMBER(10,2);
    v_existe     NUMBER;
BEGIN
    SAVEPOINT SP_CANCELACION_INICIO;

    SELECT c.total,
           f.fecha_hora_inicio,
           f.estado
    INTO v_total,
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
      AND estado = 'VIGENTE';

    IF v_existe = 0 THEN
        RAISE_APPLICATION_ERROR(-20020,
            'La compra ya no tiene boletos vigentes.');
    END IF;

    IF v_estado = 'REALIZADA' THEN
        RAISE_APPLICATION_ERROR(-20021,
            'No se puede cancelar una compra de una función realizada.');
    END IF;

    IF v_fecha <= SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20023,
            'La función ya inició; no se puede cancelar la compra.');
    END IF;

    v_dias := TRUNC(v_fecha) - TRUNC(SYSDATE);

    IF v_dias >= 7 THEN
        v_porcentaje := 100;
    ELSIF v_dias >= 2 THEN
        v_porcentaje := 50;
    ELSE
        v_porcentaje := 0;
    END IF;

    v_monto := ROUND(v_total * (v_porcentaje / 100), 2);

    UPDATE BOLETO
    SET estado = 'CANCELADO'
    WHERE id_compra = p_id_compra
      AND estado = 'VIGENTE';

    IF v_porcentaje > 0 THEN
        INSERT INTO REEMBOLSO (
            id_reembolso, id_compra, fecha_reembolso,
            porcentaje_reembolso, monto_reembolsado, motivo
        )
        VALUES (
            SEQ_REEMBOLSO.NEXTVAL, p_id_compra, SYSDATE,
            v_porcentaje, v_monto, 'Cancelación solicitada por el cliente'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('Compra cancelada correctamente.');
    DBMS_OUTPUT.PUT_LINE('Porcentaje de reembolso: ' || v_porcentaje || '%');
    DBMS_OUTPUT.PUT_LINE('Monto a reembolsar: $' ||
                         TO_CHAR(v_monto, 'FM9999990.00'));

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO SP_CANCELACION_INICIO;
        RAISE_APPLICATION_ERROR(-20022, 'La compra no existe.');

    WHEN OTHERS THEN
        ROLLBACK TO SP_CANCELACION_INICIO;
        RAISE;
END;
/

-- ---------------------------------------------------------
-- O3. CANCELAR UNA FUNCIÓN Y REEMBOLSAR SUS COMPRAS AL 100 %
-- ---------------------------------------------------------
CREATE OR REPLACE PROCEDURE SP_CANCELAR_FUNCION (
    p_id_funcion IN NUMBER
)
AS
    v_estado      VARCHAR2(30);
    v_reembolsos  NUMBER := 0;
BEGIN
    SAVEPOINT SP_FUNCION_INICIO;

    SELECT estado
    INTO v_estado
    FROM FUNCION
    WHERE id_funcion = p_id_funcion
    FOR UPDATE;

    IF v_estado = 'REALIZADA' THEN
        RAISE_APPLICATION_ERROR(-20030,
            'No se puede cancelar una función que ya se realizó.');
    END IF;

    IF v_estado = 'CANCELADA' THEN
        RAISE_APPLICATION_ERROR(-20031, 'La función ya está cancelada.');
    END IF;

    UPDATE FUNCION
    SET estado = 'CANCELADA'
    WHERE id_funcion = p_id_funcion;

    FOR r IN (
        SELECT c.id_compra, c.total
        FROM COMPRA c
        WHERE c.id_funcion = p_id_funcion
          AND EXISTS (SELECT 1
                      FROM BOLETO b
                      WHERE b.id_compra = c.id_compra
                        AND b.estado = 'VIGENTE')
    )
    LOOP
        UPDATE BOLETO
        SET estado = 'CANCELADO'
        WHERE id_compra = r.id_compra
          AND estado = 'VIGENTE';

        INSERT INTO REEMBOLSO (
            id_reembolso, id_compra, fecha_reembolso,
            porcentaje_reembolso, monto_reembolsado, motivo
        )
        VALUES (
            SEQ_REEMBOLSO.NEXTVAL, r.id_compra, SYSDATE,
            100, r.total, 'Cancelación de función por decisión del promotor'
        );

        v_reembolsos := v_reembolsos + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Función cancelada. Compras reembolsadas al 100 %: '
                         || v_reembolsos);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO SP_FUNCION_INICIO;
        RAISE_APPLICATION_ERROR(-20032, 'La función no existe.');

    WHEN OTHERS THEN
        ROLLBACK TO SP_FUNCION_INICIO;
        RAISE;
END;
/

-- ---------------------------------------------------------
-- O4. REGISTRAR EL ACCESO DE UN BOLETO
-- ---------------------------------------------------------
CREATE OR REPLACE PROCEDURE SP_REGISTRAR_ACCESO (
    p_id_boleto IN NUMBER
)
AS
    v_estado      VARCHAR2(30);
    v_estado_func VARCHAR2(30);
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
        RAISE_APPLICATION_ERROR(-20040,
            'El boleto no está vigente o ya fue utilizado.');
    END IF;

    IF v_estado_func = 'CANCELADA' THEN
        RAISE_APPLICATION_ERROR(-20041,
            'No se permite el acceso a una función cancelada.');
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

-- =========================================================
-- 2. FUNCIONES
-- =========================================================

CREATE OR REPLACE FUNCTION FN_TOTAL_COMPRA (
    p_id_compra IN NUMBER
)
RETURN NUMBER
AS
    v_subtotal   NUMBER(10,2);
    v_porcentaje NUMBER := 0;
    v_id_cupon   NUMBER;
BEGIN
    SELECT NVL(SUM(b.precio_unitario), 0),
           c.id_cupon
    INTO v_subtotal,
         v_id_cupon
    FROM COMPRA c
    LEFT JOIN BOLETO b ON b.id_compra = c.id_compra
    WHERE c.id_compra = p_id_compra
    GROUP BY c.id_cupon;

    IF v_id_cupon IS NOT NULL THEN
        SELECT porcentaje_descuento
        INTO v_porcentaje
        FROM CUPON
        WHERE id_cupon = v_id_cupon;
    END IF;

    RETURN ROUND(v_subtotal * (1 - v_porcentaje / 100), 2);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20050,
            'No se encontró la compra o el cupón.');
END;
/

-- ---------------------------------------------------------
-- O5b. PORCENTAJE DE OCUPACIÓN DE UNA FUNCIÓN
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION FN_OCUPACION_FUNCION (
    p_id_funcion IN NUMBER
)
RETURN NUMBER
AS
    v_existe    NUMBER;
    v_vendidos  NUMBER;
    v_capacidad NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_existe
    FROM FUNCION
    WHERE id_funcion = p_id_funcion;

    IF v_existe = 0 THEN
        RAISE_APPLICATION_ERROR(-20051, 'La función no existe.');
    END IF;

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

-- =========================================================
-- 3. TRIGGERS
-- =========================================================

CREATE OR REPLACE TRIGGER TRG_VALIDAR_BOLETO
BEFORE INSERT OR UPDATE OF id_compra, id_zona, id_asiento
ON BOLETO
FOR EACH ROW
DECLARE
    v_recinto_funcion NUMBER;
    v_recinto_zona    NUMBER;
    v_tipo_zona       VARCHAR2(30);
    v_zona_asiento    NUMBER;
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
        RAISE_APPLICATION_ERROR(-20060,
            'La zona no pertenece al recinto de la función.');
    END IF;

    IF v_tipo_zona = 'NUMERADA' AND :NEW.id_asiento IS NULL THEN
        RAISE_APPLICATION_ERROR(-20061,
            'Una zona numerada requiere un asiento.');
    END IF;

    IF v_tipo_zona = 'GENERAL' AND :NEW.id_asiento IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20062,
            'Una zona general no debe tener asiento asignado.');
    END IF;

    IF :NEW.id_asiento IS NOT NULL THEN
        SELECT id_zona
        INTO v_zona_asiento
        FROM ASIENTO
        WHERE id_asiento = :NEW.id_asiento;

        IF v_zona_asiento <> :NEW.id_zona THEN
            RAISE_APPLICATION_ERROR(-20063,
                'El asiento no pertenece a la zona indicada.');
        END IF;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20064,
            'La compra, la zona o el asiento indicado no existe.');
END;
/

-- ---------------------------------------------------------
-- Un boleto usado o cancelado no puede reactivarse
-- ---------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_ESTADO_BOLETO
BEFORE UPDATE OF estado
ON BOLETO
FOR EACH ROW
BEGIN
    IF :OLD.estado IN ('USADO', 'CANCELADO')
       AND :NEW.estado <> :OLD.estado THEN
        RAISE_APPLICATION_ERROR(-20070,
            'Un boleto usado o cancelado no puede volver a activarse.');
    END IF;
END;
/

-- ---------------------------------------------------------
-- Historial de cambios de precio (O6)
-- ---------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_HISTORIAL_PRECIO
AFTER UPDATE OF precio
ON PRECIO_ZONA_FUNCION
FOR EACH ROW
BEGIN
    IF :OLD.precio <> :NEW.precio THEN
        INSERT INTO HISTORIAL_PRECIO (
            id_historial, id_funcion, id_zona,
            precio_anterior, precio_nuevo, fecha_cambio, modificado_por
        )
        VALUES (
            SEQ_HISTORIAL.NEXTVAL, :NEW.id_funcion, :NEW.id_zona,
            :OLD.precio, :NEW.precio, SYSDATE, USER
        );
    END IF;
END;
/

-- ---------------------------------------------------------
-- El precio debe corresponder a una zona del recinto de la función
-- ---------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_VALIDAR_PRECIO_ZONA
BEFORE INSERT OR UPDATE OF id_funcion, id_zona
ON PRECIO_ZONA_FUNCION
FOR EACH ROW
DECLARE
    v_recinto_funcion NUMBER;
    v_recinto_zona    NUMBER;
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
        RAISE_APPLICATION_ERROR(-20080,
            'No se puede asignar un precio a una zona de otro recinto.');
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20081,
            'La función o la zona indicada no existe.');
END;
/

-- =========================================================
-- 4. VALIDACIÓN DE LOS OBJETOS CREADOS
-- =========================================================
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
    'SP_REGISTRAR_COMPRA', 'SP_CANCELAR_COMPRA', 'SP_CANCELAR_FUNCION',
    'SP_REGISTRAR_ACCESO', 'FN_TOTAL_COMPRA', 'FN_OCUPACION_FUNCION',
    'TRG_VALIDAR_BOLETO', 'TRG_ESTADO_BOLETO', 'TRG_HISTORIAL_PRECIO',
    'TRG_VALIDAR_PRECIO_ZONA'
)
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, sequence;


-- =========================================================
-- PRUEBA DE FN_TOTAL_COMPRA y FN_OCUPACION_FUNCION
-- =========================================================

SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE('--- PRUEBA FN_TOTAL_COMPRA ---');
    DBMS_OUTPUT.PUT_LINE(
        'Compra 1000: ' || FN_TOTAL_COMPRA(1000)
    );
    DBMS_OUTPUT.PUT_LINE(
        'Compra 1001: ' || FN_TOTAL_COMPRA(1001)
    );
    DBMS_OUTPUT.PUT_LINE(
        'Compra 1002: ' || FN_TOTAL_COMPRA(1002)
    );
    DBMS_OUTPUT.PUT_LINE('--- PRUEBA FN_OCUPACION_FUNCION ---');
    DBMS_OUTPUT.PUT_LINE(
        'Funcion 5: ' || FN_OCUPACION_FUNCION(5) || '%'
    );
    DBMS_OUTPUT.PUT_LINE(
        'Funcion 8: ' || FN_OCUPACION_FUNCION(8) || '%'
    );
    DBMS_OUTPUT.PUT_LINE(
        'Funcion 10: ' || FN_OCUPACION_FUNCION(10) || '%'
    );
END;
/


-- =========================================================
-- 1.2 Prueba rechazada: compra inexistente 
-- =========================================================
SET SERVEROUTPUT ON;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- PRUEBA COMPRA INEXISTENTE ---');
    DBMS_OUTPUT.PUT_LINE(
        'Resultado: ' || FN_TOTAL_COMPRA(999999)
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'RECHAZO ESPERADO: ' || SQLERRM);
END;
/

-- =========================================================
-- 1.3 Prueba rechazada: función inexistente 
-- =========================================================

SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE('--- PRUEBA FUNCION INEXISTENTE ---');
    DBMS_OUTPUT.PUT_LINE(
        'Resultado: ' || FN_OCUPACION_FUNCION(999999)
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'RECHAZO ESPERADO: ' || SQLERRM);
END;
/

-- =========================================================
-- 2 Prueba de TGR_VALIDAR_PRECIO_ZONA
-- =========================================================


-- =========================================================
--2.1 Prueba rechazada: zona de otro rencinto
-- =========================================================

SAVEPOINT PRUEBA_PRECIO_INVALIDO;

SET SERVEROUTPUT ON;

BEGIN
    INSERT INTO precio_zona_funcion (
        id_funcion,
        id_zona,
        precio
    )
    VALUES (10, 1, 999);

    DBMS_OUTPUT.PUT_LINE(
        'ERROR: Se permitió una zona de otro recinto.'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'RESULTADO: ' || SQLERRM
        );
END;
/

ROLLBACK TO PRUEBA_PRECIO_INVALIDO;

SELECT COUNT(*) AS registros_invalidos
FROM precio_zona_funcion
WHERE id_funcion = 10
  AND id_zona = 1;


-- =========================================================
-- 3. Pruebas de TRG_HISTORIAL_PRECIO
-- =========================================================


-- =========================================================
-- 3.1. Prueba válida: cambio de precio
-- =========================================================

SAVEPOINT PRUEBA_HISTORIAL;

UPDATE precio_zona_funcion
SET precio = 301
WHERE id_funcion = 10
  AND id_zona = 5;

SELECT
    id_funcion,
    id_zona,
    precio_anterior,
    precio_nuevo,
    fecha_cambio,
    modificado_por
FROM historial_precio
WHERE id_funcion = 10
  AND id_zona = 5
ORDER BY id_historial DESC;

ROLLBACK TO PRUEBA_HISTORIAL;

-- =========================================================
-- 3.2. Prueba de actualización sin cambio de precio
-- =========================================================

SAVEPOINT PRUEBA_SIN_CAMBIO_PRECIO;

UPDATE precio_zona_funcion
SET precio = 300
WHERE id_funcion = 10
  AND id_zona = 5;

SELECT
    id_funcion,
    id_zona,
    precio_anterior,
    precio_nuevo
FROM historial_precio
WHERE id_funcion = 10
  AND id_zona = 5;

SELECT COUNT(*) AS registros_historial
FROM historial_precio
WHERE id_funcion = 10
  AND id_zona = 5;

ROLLBACK TO PRUEBA_SIN_CAMBIO_PRECIO;

-- =========================================================
-- 4. Pruebas de TRG_VALIDAR_BOLETO
-- =========================================================



-- =========================================================
-- 4.1. Prueba rechazada: asiento de otra zona
-- =========================================================
SAVEPOINT PRUEBA_ASIENTO_OTRA_ZONA;

SET SERVEROUTPUT ON;

BEGIN
    UPDATE boleto
    SET id_asiento = 101
    WHERE id_boleto = 1002;

    DBMS_OUTPUT.PUT_LINE(
        'ERROR: Se permitió un asiento de otra zona.'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'RESULTADO: ' || SQLERRM
        );
END;
/

ROLLBACK TO PRUEBA_ASIENTO_OTRA_ZONA;

-- =========================================================
-- 5. Pruebas de TRG_ESTADO_BOLETO
-- =========================================================



-- =========================================================
-- 5.1. Prueba rechazada: reactivar un boleto cancelado
-- =========================================================

SAVEPOINT PRUEBA_REACTIVAR_BOLETO;

SET SERVEROUTPUT ON;

BEGIN
    UPDATE boleto
    SET estado = 'VIGENTE'
    WHERE id_boleto = 1002;

    DBMS_OUTPUT.PUT_LINE(
        'ERROR: Se permitió reactivar un boleto cancelado.'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'RESULTADO: ' || SQLERRM
        );
END;
/

ROLLBACK TO PRUEBA_REACTIVAR_BOLETO;

SELECT
    id_boleto,
    estado
FROM boleto
WHERE id_boleto = 1002;




-- =========================================================
-- 6. Pruebas de procedimientos almacenados
-- =========================================================



-- =========================================================
-- 6.1. SP_REGISTRAR_COMPRA
-- =========================================================
SET SERVEROUTPUT ON;

BEGIN
    SP_REGISTRAR_COMPRA(
        p_id_cliente => 1,
        p_id_funcion => 5,
        p_id_zona    => 1,
        p_id_asiento => 101
    );
END;
/

-- =========================================================
-- 6.2. SP_CANCELAR_COMPRA
-- =========================================================

SET SERVEROUTPUT ON;

BEGIN
    SP_CANCELAR_COMPRA(
        p_id_compra => 99999
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR ESPERADO: ' || SQLERRM
        );
END;
/


-- =========================================================
-- 6.3. SP_CANCELAR_FUNCION
-- =========================================================
SET SERVEROUTPUT ON;

BEGIN
    SP_CANCELAR_FUNCION(
        p_id_funcion => 8
    );
END;
/


SET SERVEROUTPUT ON;

BEGIN
    SP_CANCELAR_FUNCION(
        p_id_funcion => 8
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR ESPERADO: ' || SQLERRM
        );
END;
/


-- =========================================================
-- 6.4. SP_REGISTRAR_ACCESO
-- =========================================================
SELECT
    id_boleto,
    codigo_boleto,
    estado,
    fecha_hora_acceso
FROM boleto
WHERE id_boleto = 1001;






