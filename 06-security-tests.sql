-- ============================================================================
-- SCRIPT DE PRUEBAS DE PERMISOS DE USUARIOS 
-- ============================================================================

-- Cambiar a la sesión de Raquel para la prueba
SET ROLE raquel_reservas;

-- PERMITIDO
INSERT INTO reservas (id_reserva, fecha_reserva, estado) VALUES (101, '2026-07-20', 'confirmada');
INSERT INTO pagos (id_pago, id_reserva, importe) VALUES (501, 101, 150.00);
UPDATE reservas SET estado = 'cancelada' WHERE id = 101;

-- DENEGADAS
DELETE FROM reservas WHERE id = 101;
UPDATE pagos SET importe_total = 200.00 WHERE id = 501;

-- Limpiar sesión de prueba
RESET ROLE;

-- Cambiar rol 
SET ROLE pablo_programacion;

-- PERMITIDO
INSERT INTO jornadas (id_jornada, fecha_hora) VALUES (1, '2026-07-21');
UPDATE jornadas SET titulo = 'Titard' WHERE id = 1;

-- DENEGADAS
INSERT INTO pagos (id_pago, id_reserva, importe) VALUES (502, 101, 100.00);
UPDATE reservas SET estado = 'confirmada' WHERE id = 101;

RESET ROLE;

-- Cambiar rol
SET ROLE nuria_atencion;

-- PERMITIDO
INSERT INTO visitantes (id_visitante, nombre, telefono) VALUES (1, 'Ana', '600112233');
INSERT INTO valoraciones (id_valoracion, puntuacion) VALUES (1, 5);
UPDATE visitantes SET telefono = '600445566' WHERE id = 1;

-- DENEGADAS
SELECT * FROM pagos;
UPDATE jornadas SET titulo = 'Titard' WHERE id = 1;

RESET ROLE;

-- Cambiar rol
SET ROLE sergi_incidencias;

-- PERMITIDO
INSERT INTO incidencias (id_incidencia, descripcion, estado) VALUES (1, 'Fallo de luz', 'abierta');
UPDATE incidencias SET estado = 'en_revision' WHERE id = 1;

-- DENEGADAS
SELECT * FROM pagos;
UPDATE jornadas SET precio_entrada = 25.00 WHERE id = 1; -- Suponiendo que exista esa columna

RESET ROLE;

-- Cambiar a la sesión de Raquel para la prueba
SET ROLE raquel_reservas;

-- PERMITIDO
INSERT INTO reservas (id_reserva, fecha, estado) VALUES (101, '2026-07-20', 'confirmada');
INSERT INTO pagos (id_pago, id_reserva, importe) VALUES (501, 101, 150.00);
UPDATE reservas SET estado = 'cancelada' WHERE id = 101;

-- DENEGADAS
DELETE FROM reservas WHERE id = 101;
UPDATE pagos SET importe = 200.00 WHERE id = 501;

-- Limpiar sesión de prueba
RESET ROLE;

-- Cambiar rol 
SET ROLE pablo_programacion;

-- PERMITIDO
INSERT INTO jornadas (id_jornada, fecha_hora) VALUES (1, '2026-07-21');
UPDATE jornadas SET titulo = 'Titard' WHERE id = 1;

-- DENEGADAS
INSERT INTO pagos (id_pago, id_reserva, importe) VALUES (502, 101, 100.00);
UPDATE reservas SET estado = 'confirmada' WHERE id = 101;

RESET ROLE;

-- Cambiar rol
SET ROLE nuria_atencion;

-- PERMITIDO
INSERT INTO visitantes (id_visitante, nombre, telefono) VALUES (1, 'Ana', '600112233');
INSERT INTO valoraciones (id_valoracion, puntuacion) VALUES (1, 5);
UPDATE visitantes SET telefono = '600445566' WHERE id = 1;

-- DENEGADAS
SELECT * FROM pagos;
UPDATE jornadas SET titulo = 'Titard' WHERE id = 1;

RESET ROLE;

-- Cambiar rol
SET ROLE sergi_incidencias;

-- PERMITIDO
INSERT INTO incidencias (id_incidencia, descripcion, estado) VALUES (1, 'Fallo de luz', 'abierta');
UPDATE incidencias SET estado = 'en_revision' WHERE id = 1;

-- DENEGADAS
SELECT * FROM pagos;
UPDATE jornadas SET precio_entrada = 25.00 WHERE id = 1; -- Suponiendo que exista esa columna

RESET ROLE;

--Cambiar rol
SET ROLE elena_auditoria;

-- PERMITIDO
SELECT * FROM reservas; -- Tabla operativa
SELECT * FROM audit.eventos_seguridad;

-- DENEGADAS
INSERT INTO incidencias (id_incidencia, descripcion) VALUES (2, 'Fuga de agua');
UPDATE platos SET precio = 12.50 WHERE id = 1;

RESET ROLE;


-- Cambiar sesión a API
SET ROLE api_chicote;

-- ANTES DE ACTIVAR EL ROL
-- DENEGADA
SELECT * FROM jornadas; 


-- ACTIVACIÓN DEL ROL DE GRUPO
SET ROLE sl_app;

-- PERMITIDO
SELECT * FROM jornadas;
INSERT INTO reservas (id_reserva , fecha, estado) VALUES (102, '2026-07-22', 'pendiente');


-- DENEGADAS
UPDATE reservas SET estado = 'confirmada' WHERE id = 102; -- sl_app solo tiene INSERT, no UPDATE
SELECT * FROM audit.eventos_seguridad;

--reset rol
RESET ROLE;


-- Revocar temporalmente sl_reservas a raquel_reservas y demostrar qué operaciones dejan de funcionar. 
REVOKE sl_reservas FROM raquel_reservas;
SET ROLE raquel_reservas;
SELECT * FROM reservas;		--Denegado
RESET ROLE;
GRANT sl_reservas TO raquel_reservas; --Volvemos a darselo para que el sistema siga operativo.

-- Prueba de seguridad de columna 
SET ROLE sl_incidencias;

UPDATE incidencias 
SET notas_internas = 'El cliente está molesto con el retraso.' 
WHERE id_incidencia = 1;	--Denegada

RESET ROLE;


