-- =========================================================
-- PROYECTO: PALCOBAJÍO
-- ARCHIVO: 02_datos.sql
-- OBJETIVO: Insertar los datos de prueba
-- MOTOR: ORACLE DATABASE
-- =========================================================

SET DEFINE OFF;
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI:SS';
 
-- CATEGORIAS 
INSERT INTO CATEGORIA (id_categoria, nombre) 
  VALUES (1, 'Concierto');
INSERT INTO CATEGORIA (id_categoria, nombre) 
  VALUES (2, 'Teatro');
INSERT INTO CATEGORIA (id_categoria, nombre) 
  VALUES (3, 'Comedia');
INSERT INTO CATEGORIA (id_categoria, nombre) 
  VALUES (4, 'Infantil');
INSERT INTO CATEGORIA (id_categoria, nombre) 
  VALUES (5, 'Deportivo');
 
-- EVENTOS 
INSERT INTO EVENTO (id_evento, nombre, descripcion, clasificacion_edad, id_categoria) 
  VALUES (1, 'Noche de Faroles', 'Gran concierto acústico y bohemio con artistas locales', 'A', 1);
INSERT INTO EVENTO (id_evento, nombre, descripcion, clasificacion_edad, id_categoria) 
  VALUES (2, 'La casa de los espejos', 'Obra de teatro de drama psicológico y suspenso', 'B', 2);
INSERT INTO EVENTO (id_evento, nombre, descripcion, clasificacion_edad, id_categoria) 
  VALUES (3, 'Risas sin filtro', 'Espectáculo de comedia y monólogos en vivo', 'B15', 3);
INSERT INTO EVENTO (id_evento, nombre, descripcion, clasificacion_edad, id_categoria) 
  VALUES (4, 'El Reino Encantado', 'Musical infantil interactivo de fantasía', 'A', 4);
INSERT INTO EVENTO (id_evento, nombre, descripcion, clasificacion_edad, id_categoria) 
  VALUES (5, 'Noche de Knockout', 'Función de campeonato regional de boxeo profesional', 'C', 5);
INSERT INTO EVENTO (id_evento, nombre, descripcion, clasificacion_edad, id_categoria) 
  VALUES (6, 'Sinfonía del Bajío', 'Concierto de música clásica y orquesta de cámara', 'A', 1);
INSERT INTO EVENTO (id_evento, nombre, descripcion, clasificacion_edad, id_categoria) 
  VALUES (7, 'Crónicas del Misterio', 'Puesta en escena interactiva de crimen y misterio', 'B15', 2);
 
-- RECINTOS 
INSERT INTO RECINTO (id_recinto, nombre, telefono_contacto, calle, numero, colonia, codigo_postal, ciudad) 
  VALUES (1, 'Teatro Candiles', '477-712-3400', 'Blvd. Candiles', '1520', 'Centro', '37000', 'León');
INSERT INTO RECINTO (id_recinto, nombre, telefono_contacto, calle, numero, colonia, codigo_postal, ciudad) 
  VALUES (2, 'Foro Las Cumbres', '477-770-5500', 'Av. Las Torres', '3300', 'Las Cumbres', '37150', 'León');
INSERT INTO RECINTO (id_recinto, nombre, telefono_contacto, calle, numero, colonia, codigo_postal, ciudad) 
  VALUES (3, 'Auditorio Arboledas', '477-718-9000', 'Blvd. Arboledas', '2100', 'Jardines del Moral', '37160', 'León');
 
-- ZONAS 
INSERT INTO ZONA (id_zona, id_recinto, nombre, tipo_zona, capacidad) 
  VALUES (1, 1, 'Luneta', 'NUMERADA', 40);
INSERT INTO ZONA (id_zona, id_recinto, nombre, tipo_zona, capacidad) 
  VALUES (2, 1, 'Balcón', 'NUMERADA', 30);
INSERT INTO ZONA (id_zona, id_recinto, nombre, tipo_zona, capacidad) 
  VALUES (3, 2, 'VIP', 'NUMERADA', 30);
INSERT INTO ZONA (id_zona, id_recinto, nombre, tipo_zona, capacidad) 
  VALUES (4, 2, 'General', 'GENERAL', 200);
INSERT INTO ZONA (id_zona, id_recinto, nombre, tipo_zona, capacidad) 
  VALUES (5, 3, 'Platea', 'NUMERADA', 60);
INSERT INTO ZONA (id_zona, id_recinto, nombre, tipo_zona, capacidad) 
  VALUES (6, 3, 'General', 'GENERAL', 150);
 
-- ASIENTOS 
DECLARE
    v_id_asiento NUMBER := 1;
    TYPE t_zona_conf IS RECORD (
        id_zona      NUMBER,
        filas        VARCHAR2(30),
        num_por_fila NUMBER
    );
    TYPE t_zonas IS TABLE OF t_zona_conf;
    v_zonas t_zonas := t_zonas(
        t_zona_conf(1, 'A,B,C,D', 10),      
        t_zona_conf(2, 'E,F,G', 10),        
        t_zona_conf(3, 'A,B,C', 10),        
        t_zona_conf(5, 'A,B,C,D,E,F', 10)   
    );
    v_filas DBMS_UTILITY.LNAME_ARRAY;
    v_count BINARY_INTEGER;
    v_fila  VARCHAR2(5);
    v_silla CHAR(1);
BEGIN
    FOR i IN 1..v_zonas.COUNT LOOP
        DBMS_UTILITY.COMMA_TO_TABLE(v_zonas(i).filas, v_count, v_filas);
        FOR f IN 1..v_count LOOP
            v_fila := TRIM(v_filas(f));
            FOR n IN 1..v_zonas(i).num_por_fila LOOP
                IF v_zonas(i).id_zona = 1 THEN
                    v_id_asiento := 100 + (f-1)*10 + n;
                ELSIF v_zonas(i).id_zona = 2 THEN
                    v_id_asiento := 200 + (f-1)*10 + n;
                ELSIF v_zonas(i).id_zona = 3 THEN
                    v_id_asiento := 300 + (f-1)*10 + n;
                ELSIF v_zonas(i).id_zona = 5 THEN
                    v_id_asiento := 500 + (f-1)*10 + n;
                END IF;
 
                IF f = 1 AND n IN (1, 2) THEN
                    v_silla := 'S';
                ELSE
                    v_silla := 'N';
                END IF;
 
                INSERT INTO ASIENTO (id_asiento, id_zona, fila, numero, es_adaptado_silla)
                VALUES (v_id_asiento, v_zonas(i).id_zona, v_fila, n, v_silla);
            END LOOP;
        END LOOP;
    END LOOP;
END;
/
 
-- REPRESENTANTES 
INSERT INTO REPRESENTANTE (id_representante, nombre, telefono, correo) 
  VALUES (1, 'Julia Moncada', '477-111-2233', 'julia.moncada@artistas.com');
INSERT INTO REPRESENTANTE (id_representante, nombre, telefono, correo) 
  VALUES (2, 'Óscar Pineda', '477-444-5566', 'oscar.pineda@telon.com');
INSERT INTO REPRESENTANTE (id_representante, nombre, telefono, correo) 
  VALUES (3, 'Marcela Torres', '477-777-8899', 'marcela.torres@talentobajio.com');
 
-- ARTISTAS
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (1, 'Los Faroles del Bajío', 'México', 1);
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (2, 'Ana Rivas', 'México', 1);
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (3, 'Compañía Telón Rojo', 'México', 2);
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (4, 'Memo Saldaña', 'México', 2); 
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (5, 'Los Peques Felices', 'México', 3);
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (6, 'Carlos "El Toro" Morales', 'México', 3); 
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (7, 'Orquesta Filarmónica del Bajío', 'México', 3); 
INSERT INTO ARTISTA (id_artista, nombre_artistico, pais_origen, id_representante)
VALUES (8, 'Elena Robles', 'España', 1);
 
-- GENEROS
INSERT INTO GENERO (id_genero, nombre)
VALUES (1, 'Folk');
INSERT INTO GENERO (id_genero, nombre)
VALUES (2, 'Regional');
INSERT INTO GENERO (id_genero, nombre)
VALUES (3, 'Pop');
INSERT INTO GENERO (id_genero, nombre)
VALUES (4, 'Balada');
INSERT INTO GENERO (id_genero, nombre)
VALUES (5, 'Drama');
INSERT INTO GENERO (id_genero, nombre)
VALUES (6, 'Comedia Teatral');
INSERT INTO GENERO (id_genero, nombre)
VALUES (7, 'Stand Up');
INSERT INTO GENERO (id_genero, nombre)
VALUES (8, 'Comedia');
INSERT INTO GENERO (id_genero, nombre)
VALUES (9, 'Infantil');
INSERT INTO GENERO (id_genero, nombre)
VALUES (10, 'Música Familiar');
INSERT INTO GENERO (id_genero, nombre)
VALUES (11, 'Deportivo');
INSERT INTO GENERO (id_genero, nombre)
VALUES (12, 'Boxeo');
INSERT INTO GENERO (id_genero, nombre)
VALUES (13, 'Clásica');
INSERT INTO GENERO (id_genero, nombre)
VALUES (14, 'Sinfónica');
INSERT INTO GENERO (id_genero, nombre)
VALUES (15, 'Teatro');
INSERT INTO GENERO (id_genero, nombre)
VALUES (16, 'Monólogo');

-- ARTISTA_GENERO
INSERT INTO ARTISTA_GENERO 
  VALUES (1, 1);
INSERT INTO ARTISTA_GENERO 
  VALUES (1, 2);
INSERT INTO ARTISTA_GENERO 
  VALUES (2, 3);
INSERT INTO ARTISTA_GENERO 
  VALUES (2, 4);
INSERT INTO ARTISTA_GENERO 
  VALUES (3, 5);
INSERT INTO ARTISTA_GENERO 
  VALUES (3, 6);
INSERT INTO ARTISTA_GENERO 
  VALUES (4, 7);
INSERT INTO ARTISTA_GENERO 
  VALUES (4, 8);
INSERT INTO ARTISTA_GENERO 
  VALUES (5, 9);
INSERT INTO ARTISTA_GENERO 
  VALUES (5, 10);
INSERT INTO ARTISTA_GENERO 
  VALUES (6, 11);
INSERT INTO ARTISTA_GENERO 
  VALUES (6, 12);
INSERT INTO ARTISTA_GENERO 
  VALUES (7, 13);
INSERT INTO ARTISTA_GENERO 
  VALUES (7, 14);
INSERT INTO ARTISTA_GENERO 
  VALUES (8, 15);
INSERT INTO ARTISTA_GENERO 
  VALUES (8, 16);

-- FUNCIONES 
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (1, 1, 2, TO_DATE('2026-11-14 21:00:00', 'YYYY-MM-DD HH24:MI:SS'), 150, 'REALIZADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (2, 2, 1, TO_DATE('2026-11-20 19:00:00', 'YYYY-MM-DD HH24:MI:SS'), 120, 'REALIZADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (3, 2, 1, TO_DATE('2026-11-21 18:00:00', 'YYYY-MM-DD HH24:MI:SS'), 120, 'PROGRAMADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (4, 3, 3, TO_DATE('2026-11-22 20:30:00', 'YYYY-MM-DD HH24:MI:SS'), 90, 'PROGRAMADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (5, 1, 1, TO_DATE('2026-11-28 20:00:00', 'YYYY-MM-DD HH24:MI:SS'), 150, 'PROGRAMADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (6, 5, 2, TO_DATE('2026-11-29 21:00:00', 'YYYY-MM-DD HH24:MI:SS'), 180, 'PROGRAMADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (7, 3, 1, TO_DATE('2026-12-05 20:00:00', 'YYYY-MM-DD HH24:MI:SS'), 90, 'PROGRAMADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (8, 6, 3, TO_DATE('2026-12-06 18:00:00', 'YYYY-MM-DD HH24:MI:SS'), 120, 'PROGRAMADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (9, 7, 1, TO_DATE('2026-12-12 19:00:00', 'YYYY-MM-DD HH24:MI:SS'), 110, 'CANCELADA');
INSERT INTO FUNCION (id_funcion, id_evento, id_recinto, fecha_hora_inicio, duracion_minutos, estado) 
  VALUES (10, 4, 3, TO_DATE('2026-12-15 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), 80, 'PROGRAMADA');
 
-- FUNCION_ARTISTA 
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (1, 1, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (1, 2, 'INVITADO', 2);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (2, 3, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (3, 3, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (4, 4, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (5, 1, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (5, 8, 'INVITADO', 2);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (6, 6, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (7, 4, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (8, 7, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (9, 3, 'PRINCIPAL', 1);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (9, 8, 'INVITADO', 2);
INSERT INTO FUNCION_ARTISTA (id_funcion, id_artista, tipo_participacion, orden_aparicion) 
  VALUES (10, 5, 'PRINCIPAL', 1);
 
-- PRECIO_ZONA_FUNCION 
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (1, 3, 1200.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (1, 4, 450.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (2, 1, 380.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (2, 2, 250.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (3, 1, 420.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (3, 2, 280.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (4, 5, 350.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (4, 6, 200.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (5, 1, 500.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (5, 2, 320.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (6, 3, 950.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (6, 4, 350.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (7, 1, 400.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (7, 2, 250.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (8, 5, 600.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (8, 6, 250.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (9, 1, 450.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (9, 2, 300.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (10, 5, 300.00);
INSERT INTO PRECIO_ZONA_FUNCION (id_funcion, id_zona, precio) 
  VALUES (10, 6, 180.00);
 
-- HISTORIAL_PRECIO 
INSERT INTO HISTORIAL_PRECIO (id_historial, id_funcion, id_zona, precio_anterior, precio_nuevo, fecha_cambio, modificado_por) 
  VALUES (1, 3, 1, 400.00, 420.00, TO_DATE('2026-10-01 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'ADMIN_TAQUILLA');
INSERT INTO HISTORIAL_PRECIO (id_historial, id_funcion, id_zona, precio_anterior, precio_nuevo, fecha_cambio, modificado_por) 
  VALUES (2, 4, 5, 380.00, 350.00, TO_DATE('2026-10-02 12:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'GERENCIA_COMERCIAL');
 
-- CLIENTES 
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (1, 'Sofía', 'Martínez Ruiz', 'sofia.mtz@correo.mx', DATE '1990-04-15', DATE '2026-01-01', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (2, 'Diego', 'Hernández Lara', 'diego.h@correo.mx', DATE '1985-08-22', DATE '2026-01-05', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (3, 'Valeria', 'Cruz Soto', 'vale.cruz@correo.mx', DATE '1995-11-10', DATE '2026-01-10', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (4, 'Carlos', 'Estrada Mendiola', 'carlos.estrada@correo.mx', DATE '1988-03-05', DATE '2026-01-15', 1);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (5, 'Mariana', 'Torres Alcocer', 'mariana.t@correo.mx', DATE '1992-07-12', DATE '2026-01-20', 1);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (6, 'Jorge', 'Morales Rivas', 'jorge.morales@correo.mx', DATE '1984-09-30', DATE '2026-01-25', 2);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (7, 'Andrea', 'Vargas Leal', 'andrea.v@correo.mx', DATE '1998-02-18', DATE '2026-02-01', 3);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (8, 'Luis Pablo', 'Navarro Ruiz', 'luis.pablo@correo.mx', DATE '1991-06-25', DATE '2026-02-05', 4);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (9, 'Carmen', 'Delgadillo Soto', 'carmen.d@correo.mx', DATE '1987-12-14', DATE '2026-02-10', 2);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (10, 'Héctor', 'Guerrero Silva', 'hector.g@correo.mx', DATE '1982-01-19', DATE '2026-02-15', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (11, 'Lucía', 'Méndez Carrillo', 'lucia.m@correo.mx', DATE '1993-05-24', DATE '2026-02-18', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (12, 'Roberto', 'Villalobos Paz', 'roberto.v@correo.mx', DATE '1980-11-03', DATE '2026-02-20', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (13, 'Paulina', 'Gómez Farías', 'paulina.g@correo.mx', DATE '1996-08-14', DATE '2026-02-22', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (14, 'Esteban', 'Pérez Rocha', 'esteban.p@correo.mx', DATE '1989-10-27', DATE '2026-02-25', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (15, 'Mónica', 'Salazar Duarte', 'monica.s@correo.mx', DATE '1994-03-11', DATE '2026-02-28', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (16, 'Alejandro', 'Ríos Domínguez', 'alejandro.r@correo.mx', DATE '1986-07-08', DATE '2026-03-01', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (17, 'Daniela', 'Flores Campos', 'daniela.f@correo.mx', DATE '1997-09-17', DATE '2026-03-02', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (18, 'Javier', 'Luna Barajas', 'javier.l@correo.mx', DATE '1983-04-02', DATE '2026-03-03', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (19, 'Renata', 'Camacho Vaca', 'renata.c@correo.mx', DATE '1999-01-30', DATE '2026-03-04', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (20, 'Mauricio', 'Orozco Mares', 'mauricio.o@correo.mx', DATE '1979-12-05', DATE '2026-03-05', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (21, 'Gabriela', 'Aguirre Peña', 'gabriela.a@correo.mx', DATE '1991-10-10', DATE '2026-03-06', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (22, 'Raúl', 'Montes Cisneros', 'raul.m@correo.mx', DATE '1985-06-18', DATE '2026-03-07', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (23, 'Silvia', 'Zúñiga Téllez', 'silvia.z@correo.mx', DATE '1990-02-23', DATE '2026-03-08', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (24, 'Mateo', 'Silva Becerra', 'mateo.s@correo.mx', DATE '2012-08-10', DATE '2026-03-10', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (25, 'Valentina', 'Morales Tapia', 'valen.m@correo.mx', DATE '2009-04-05', DATE '2026-03-12', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (26, 'Gabriel', 'Ortiz Santos', 'gabriel.o@correo.mx', DATE '1988-05-15', DATE '2026-03-15', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (27, 'Patricia', 'Ramos Luna', 'patricia.r@correo.mx', DATE '1993-09-20', DATE '2026-03-18', NULL);
INSERT INTO CLIENTE (id_cliente, nombre, apellidos, correo, fecha_nacimiento, fecha_registro, id_cliente_invito) 
  VALUES (28, 'Fernando', 'Castro Vega', 'fernando.c@correo.mx', DATE '1981-11-25', DATE '2026-03-20', NULL);
 
-- CLIENTE_TELEFONO 
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (1, '477 123 4567');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (1, '477 765 4321');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (2, '477 222 3344');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (3, '477 555 1212');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (4, '477 333 4455');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (5, '477 444 8899');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (6, '477 555 6677');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (7, '477 666 7788');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (8, '477 777 9900');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (9, '477 888 1122');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (10, '477 999 2233');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (11, '477 101 3344');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (12, '477 202 4455');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (13, '477 303 5566');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (14, '477 404 6677');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (15, '477 505 7788');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (16, '477 606 8899');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (17, '477 707 9900');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (18, '477 808 1122');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (19, '477 909 2233');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (20, '477 111 4455');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (21, '477 222 5566');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (22, '477 333 6677');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (23, '477 444 7788');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (24, '477 555 8899');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (25, '477 666 9900');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (26, '477 777 0011');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (27, '477 888 2233');
INSERT INTO CLIENTE_TELEFONO (id_cliente, telefono) 
  VALUES (28, '477 999 3344');
 
-- EMPLEADOS 
INSERT INTO EMPLEADO (id_empleado, nombre, puesto, id_recinto, id_supervisor) 
  VALUES (1, 'Ricardo Neri', 'SUPERVISOR', 1, NULL);
INSERT INTO EMPLEADO (id_empleado, nombre, puesto, id_recinto, id_supervisor) 
  VALUES (2, 'Claudia Navarro', 'SUPERVISOR', 2, NULL);
INSERT INTO EMPLEADO (id_empleado, nombre, puesto, id_recinto, id_supervisor) 
  VALUES (3, 'Laura Gómez', 'TAQUILLERO', 1, 1);
INSERT INTO EMPLEADO (id_empleado, nombre, puesto, id_recinto, id_supervisor) 
  VALUES (4, 'Pedro Salas', 'TAQUILLERO', 1, 1);
INSERT INTO EMPLEADO (id_empleado, nombre, puesto, id_recinto, id_supervisor) 
  VALUES (5, 'Andrés Vega', 'TAQUILLERO', 2, 2);
INSERT INTO EMPLEADO (id_empleado, nombre, puesto, id_recinto, id_supervisor) 
  VALUES (6, 'Beatriz Lozano', 'TAQUILLERO', 3, 1);
 
-- CUPONES
INSERT INTO CUPON (id_cupon, codigo, descripcion, porcentaje_descuento, fecha_inicio, fecha_fin, usos_maximos, usos_actuales, id_evento) 
  VALUES (1, 'PALCO10', '10% de descuento en compra general', 10.00, DATE '2026-09-01', DATE '2026-12-31', 100, 2, NULL);
INSERT INTO CUPON (id_cupon, codigo, descripcion, porcentaje_descuento, fecha_inicio, fecha_fin, usos_maximos, usos_actuales, id_evento) 
  VALUES (2, 'AMIGO15', '15% de descuento por recomendación', 15.00, DATE '2026-09-01', DATE '2026-12-31', 50, 1, NULL);
INSERT INTO CUPON (id_cupon, codigo, descripcion, porcentaje_descuento, fecha_inicio, fecha_fin, usos_maximos, usos_actuales, id_evento) 
  VALUES (3, 'FAROLES20', '20% especial para Noche de Faroles', 20.00, DATE '2026-10-01', DATE '2026-11-30', 30, 2, 1);
INSERT INTO CUPON (id_cupon, codigo, descripcion, porcentaje_descuento, fecha_inicio, fecha_fin, usos_maximos, usos_actuales, id_evento) 
  VALUES (4, 'VERANO2026', '25% promoción de verano anticipada', 25.00, DATE '2026-06-01', DATE '2026-08-31', 20, 0, NULL);
INSERT INTO CUPON (id_cupon, codigo, descripcion, porcentaje_descuento, fecha_inicio, fecha_fin, usos_maximos, usos_actuales, id_evento) 
  VALUES (5, 'PROMOVIP', '30% descuento exclusivo clientes VIP', 30.00, DATE '2026-11-01', DATE '2026-12-31', 15, 0, NULL);
 

-- COMPRAS 
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (1, 'F-1001', 1, 1, TO_DATE('2026-10-02 11:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, 1, 2160.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (2, 'F-1002', 2, 1, TO_DATE('2026-10-03 16:40:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 3, NULL, 1800.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (3, 'F-1003', 3, 2, TO_DATE('2026-10-05 12:20:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 4, 2, 969.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (4, 'F-1004', 1, 3, TO_DATE('2026-10-05 18:05:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 840.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (5, 'F-1005', 2, 4, TO_DATE('2026-10-06 10:50:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TRANSFERENCIA', 3, 1, 315.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (6, 'F-1006', 3, 1, TO_DATE('2026-10-07 14:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 900.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (7, 'F-1007', 4, 3, TO_DATE('2026-10-08 09:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 3, NULL, 1400.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (8, 'F-1008', 5, 1, TO_DATE('2026-10-09 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, 3, 960.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (9, 'F-1009', 6, 1, TO_DATE('2026-10-10 12:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 5, NULL, 900.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (10, 'F-1010', 7, 2, TO_DATE('2026-10-11 15:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 760.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (11, 'F-1011', 8, 2, TO_DATE('2026-10-12 17:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TRANSFERENCIA', 4, NULL, 500.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (12, 'F-1012', 9, 3, TO_DATE('2026-10-13 10:10:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 840.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (13, 'F-1013', 10, 4, TO_DATE('2026-10-14 13:20:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 6, NULL, 600.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (14, 'F-1014', 11, 4, TO_DATE('2026-10-15 16:50:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 700.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (15, 'F-1015', 12, 5, TO_DATE('2026-10-16 11:35:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 3, NULL, 1000.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (16, 'F-1016', 13, 5, TO_DATE('2026-10-17 18:10:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, 3, 800.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (17, 'F-1017', 14, 5, TO_DATE('2026-10-18 14:40:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 4, NULL, 640.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (18, 'F-1018', 15, 6, TO_DATE('2026-10-19 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 950.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (19, 'F-1019', 16, 6, TO_DATE('2026-10-20 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 5, NULL, 700.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (20, 'F-1020', 17, 7, TO_DATE('2026-10-21 16:25:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 800.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (21, 'F-1021', 18, 7, TO_DATE('2026-10-22 17:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 3, NULL, 500.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (22, 'F-1022', 19, 8, TO_DATE('2026-10-23 10:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 1200.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (23, 'F-1023', 20, 8, TO_DATE('2026-10-24 11:50:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TRANSFERENCIA', 6, NULL, 500.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (24, 'F-1024', 21, 1, TO_DATE('2026-10-25 14:10:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 1350.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (25, 'F-1025', 22, 2, TO_DATE('2026-10-26 16:35:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 4, NULL, 760.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (26, 'F-1026', 23, 3, TO_DATE('2026-10-27 18:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 840.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (27, 'F-1027', 1, 4, TO_DATE('2026-10-28 09:20:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 6, NULL, 700.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (28, 'F-1028', 2, 5, TO_DATE('2026-10-29 11:40:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 1000.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (29, 'F-1029', 3, 6, TO_DATE('2026-10-30 13:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 5, NULL, 1050.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (30, 'F-1030', 4, 7, TO_DATE('2026-10-31 15:50:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 800.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (31, 'F-1031', 5, 8, TO_DATE('2026-11-01 17:05:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 6, NULL, 1200.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (32, 'F-1032', 6, 1, TO_DATE('2026-11-02 10:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 1200.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (33, 'F-1033', 7, 2, TO_DATE('2026-11-03 12:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TRANSFERENCIA', 3, NULL, 380.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (34, 'F-1034', 8, 3, TO_DATE('2026-11-04 14:10:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 840.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (35, 'F-1035', 9, 4, TO_DATE('2026-11-05 16:20:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 6, NULL, 700.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (36, 'F-1036', 10, 5, TO_DATE('2026-11-06 18:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 1000.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (37, 'F-1037', 11, 6, TO_DATE('2026-11-07 11:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 5, NULL, 700.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (38, 'F-1038', 12, 7, TO_DATE('2026-10-20 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 400.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (39, 'F-1039', 13, 6, TO_DATE('2026-11-15 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'EFECTIVO', 5, NULL, 950.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (40, 'F-1040', 14, 9, TO_DATE('2026-11-10 16:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 450.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (41, 'F-1041', 15, 7, TO_DATE('2026-11-12 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'TAQUILLA', 'TARJETA', 3, NULL, 750.00);
INSERT INTO COMPRA (id_compra, folio, id_cliente, id_funcion, fecha_hora_compra, canal, metodo_pago, id_empleado, id_cupon, total) 
  VALUES (42, 'F-1042', 16, 8, TO_DATE('2026-11-14 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'EN LINEA', 'TARJETA', NULL, NULL, 750.00);
 
-- BOLETOS
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (1, 'BOL-1001-1', 1, 3, 305, 1200.00, 'USADO', TO_DATE('2026-11-14 20:30:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (2, 'BOL-1001-2', 1, 3, 306, 1200.00, 'USADO', TO_DATE('2026-11-14 20:30:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (3, 'BOL-1002-1', 2, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:45:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (4, 'BOL-1002-2', 2, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:45:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (5, 'BOL-1002-3', 2, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:45:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (6, 'BOL-1002-4', 2, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:45:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (7, 'BOL-1003-1', 3, 1, 123, 380.00, 'USADO', TO_DATE('2026-11-20 18:30:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (8, 'BOL-1003-2', 3, 1, 124, 380.00, 'USADO', TO_DATE('2026-11-20 18:30:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (9, 'BOL-1003-3', 3, 1, 125, 380.00, 'USADO', TO_DATE('2026-11-20 18:30:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (10, 'BOL-1004-1', 4, 1, 131, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (11, 'BOL-1004-2', 4, 1, 132, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (12, 'BOL-1005-1', 5, 5, 560, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (13, 'BOL-1006-1', 6, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:50:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (14, 'BOL-1006-2', 6, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:50:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (15, 'BOL-1007-1', 7, 1, 103, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (16, 'BOL-1007-2', 7, 1, 104, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (17, 'BOL-1007-3', 7, 2, 203, 280.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (18, 'BOL-1007-4', 7, 2, 204, 280.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (19, 'BOL-1008-1', 8, 3, 307, 1200.00, 'USADO', TO_DATE('2026-11-14 20:35:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (20, 'BOL-1009-1', 9, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:40:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (21, 'BOL-1009-2', 9, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:40:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (22, 'BOL-1010-1', 10, 1, 121, 380.00, 'USADO', TO_DATE('2026-11-20 18:40:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (23, 'BOL-1010-2', 10, 1, 122, 380.00, 'USADO', TO_DATE('2026-11-20 18:40:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (24, 'BOL-1011-1', 11, 2, 201, 250.00, 'USADO', TO_DATE('2026-11-20 18:45:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (25, 'BOL-1011-2', 11, 2, 202, 250.00, 'USADO', TO_DATE('2026-11-20 18:45:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (26, 'BOL-1012-1', 12, 2, 205, 280.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (27, 'BOL-1012-2', 12, 2, 206, 280.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (28, 'BOL-1012-3', 12, 2, 207, 280.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (29, 'BOL-1013-1', 13, 6, NULL, 200.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (30, 'BOL-1013-2', 13, 6, NULL, 200.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (31, 'BOL-1013-3', 13, 6, NULL, 200.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (32, 'BOL-1014-1', 14, 5, 501, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (33, 'BOL-1014-2', 14, 5, 502, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (34, 'BOL-1015-1', 15, 1, 105, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (35, 'BOL-1015-2', 15, 1, 106, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (36, 'BOL-1016-1', 16, 1, 107, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (37, 'BOL-1016-2', 16, 1, 108, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (38, 'BOL-1017-1', 17, 2, 208, 320.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (39, 'BOL-1017-2', 17, 2, 209, 320.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (40, 'BOL-1018-1', 18, 3, 301, 950.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (41, 'BOL-1019-1', 19, 4, NULL, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (42, 'BOL-1019-2', 19, 4, NULL, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (43, 'BOL-1020-1', 20, 1, 109, 400.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (44, 'BOL-1020-2', 20, 1, 110, 400.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (45, 'BOL-1021-1', 21, 2, 210, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (46, 'BOL-1021-2', 21, 2, 214, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (47, 'BOL-1022-1', 22, 5, 503, 600.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (48, 'BOL-1022-2', 22, 5, 504, 600.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (49, 'BOL-1023-1', 23, 6, NULL, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (50, 'BOL-1023-2', 23, 6, NULL, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (51, 'BOL-1024-1', 24, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:42:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (52, 'BOL-1024-2', 24, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:42:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (53, 'BOL-1024-3', 24, 4, NULL, 450.00, 'USADO', TO_DATE('2026-11-14 20:42:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (54, 'BOL-1025-1', 25, 1, 126, 380.00, 'USADO', TO_DATE('2026-11-20 18:50:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (55, 'BOL-1025-2', 25, 1, 127, 380.00, 'USADO', TO_DATE('2026-11-20 18:50:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (56, 'BOL-1026-1', 26, 1, 133, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (57, 'BOL-1026-2', 26, 1, 134, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (58, 'BOL-1027-1', 27, 5, 505, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (59, 'BOL-1027-2', 27, 5, 506, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (60, 'BOL-1028-1', 28, 1, 111, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (61, 'BOL-1028-2', 28, 1, 112, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (62, 'BOL-1029-1', 29, 4, NULL, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (63, 'BOL-1029-2', 29, 4, NULL, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (64, 'BOL-1029-3', 29, 4, NULL, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (65, 'BOL-1030-1', 30, 1, 113, 400.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (66, 'BOL-1030-2', 30, 1, 114, 400.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (67, 'BOL-1031-1', 31, 5, 507, 600.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (68, 'BOL-1031-2', 31, 5, 508, 600.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (69, 'BOL-1032-1', 32, 3, 308, 1200.00, 'USADO', TO_DATE('2026-11-14 20:38:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (70, 'BOL-1033-1', 33, 1, 128, 380.00, 'USADO', TO_DATE('2026-11-20 18:52:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (71, 'BOL-1034-1', 34, 1, 135, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (72, 'BOL-1034-2', 34, 1, 136, 420.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (73, 'BOL-1035-1', 35, 5, 509, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (74, 'BOL-1035-2', 35, 5, 510, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (75, 'BOL-1036-1', 36, 1, 118, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (76, 'BOL-1036-2', 36, 1, 119, 500.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (77, 'BOL-1037-1', 37, 4, NULL, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (78, 'BOL-1037-2', 37, 4, NULL, 350.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (79, 'BOL-1038-1', 38, 1, 116, 400.00, 'CANCELADO', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (80, 'BOL-1039-1', 39, 3, 302, 950.00, 'CANCELADO', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (81, 'BOL-1040-1', 40, 1, 117, 450.00, 'CANCELADO', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (82, 'BOL-1041-1', 41, 2, 211, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (83, 'BOL-1041-2', 41, 2, 212, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (84, 'BOL-1041-3', 41, 2, 213, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (85, 'BOL-1042-1', 42, 6, NULL, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (86, 'BOL-1042-2', 42, 6, NULL, 250.00, 'VIGENTE', NULL);
INSERT INTO BOLETO (id_boleto, codigo_boleto, id_compra, id_zona, id_asiento, precio_unitario, estado, fecha_hora_acceso) 
  VALUES (87, 'BOL-1042-3', 42, 6, NULL, 250.00, 'VIGENTE', NULL);
 
-- REEMBOLSOS 
INSERT INTO REEMBOLSO (id_reembolso, id_compra, fecha_reembolso, porcentaje_reembolso, monto_reembolsado, motivo) 
  VALUES (1, 38, TO_DATE('2026-10-22 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), 100.00, 400.00, 'Cancelación voluntaria por el cliente con más de 7 días de anticipación (reembolso 100%)');
INSERT INTO REEMBOLSO (id_reembolso, id_compra, fecha_reembolso, porcentaje_reembolso, monto_reembolsado, motivo) 
  VALUES (2, 39, TO_DATE('2026-11-25 11:30:00', 'YYYY-MM-DD HH24:MI:SS'), 50.00, 475.00, 'Cancelación solicitada con 4 días de anticipación a la función (reembolso 50%)');
INSERT INTO REEMBOLSO (id_reembolso, id_compra, fecha_reembolso, porcentaje_reembolso, monto_reembolsado, motivo)
  VALUES (3, 40, TO_DATE('2026-12-01 10:15:00', 'YYYY-MM-DD HH24:MI:SS'), 100.00, 450.00, 'Función cancelada oficialmente por decisión del promotor (reembolso 100%)');
 
COMMIT;
 
