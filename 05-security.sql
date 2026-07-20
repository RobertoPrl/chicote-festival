-- ============================================================================
-- CONFIGURACIÓN DE SEGURIDAD (RBAC) Y ROLES DE PRODUCCIÓN
-- ============================================================================
-- 1. Roles de Grupo (Sin login, actúan como plantillas de permisos)
CREATE ROLE sl_owner WITH NOLOGIN;

-- Rol: Gestión de Reservas
CREATE ROLE sl_reservas WITH NOLOGIN;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO sl_reservas;
GRANT INSERT, UPDATE, DELETE ON TABLE reservas TO sl_reservas;
GRANT INSERT ON TABLE pagos TO sl_reservas;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO sl_reservas;

-- Rol: Programación
CREATE ROLE sl_programacion WITH NOLOGIN;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE restaurantes, cocineros, espacios, categorias, platos, jornadas TO sl_programacion;
GRANT SELECT ON TABLE reservas TO sl_programacion;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO sl_programacion;

-- Rol: Soporte al Cliente, Gestión de Visitantes y Feedback
CREATE ROLE sl_atencion WITH NOLOGIN;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE visitantes, valoraciones TO sl_atencion;
GRANT SELECT ON TABLE jornadas, platos, reservas TO sl_atencion;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO sl_atencion;

-- Rol: Mantenimiento Técnico y Seguridad Física
CREATE ROLE sl_incidencias WITH NOLOGIN;
GRANT SELECT, INSERT, UPDATE ON TABLE incidencias TO sl_incidencias;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO sl_incidencias;

-- Creación preventiva del esquema de auditoría para evitar fallos de referencia
CREATE SCHEMA IF NOT EXISTS audit;

-- Rol: Auditoría Externa y Cumplimiento
CREATE ROLE sl_auditoria WITH NOLOGIN;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO sl_auditoria;
GRANT SELECT ON ALL TABLES IN SCHEMA audit TO sl_auditoria;
GRANT USAGE ON SCHEMA audit TO sl_auditoria;

-- Rol: Aplicación/API Pública (Consumo del sistema)
CREATE ROLE sl_app WITH NOLOGIN;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO sl_app;
GRANT INSERT ON TABLE reservas, pagos TO sl_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO sl_app;

CREATE ROLE raquel_reservas WITH LOGIN PASSWORD 'contraseña';
GRANT sl_reservas TO raquel_reservas;

-- 2. Usuarios del Personal (Login habilitado + Asignación de Roles)
CREATE ROLE pablo_programacion WITH LOGIN PASSWORD 'contraseña';
GRANT sl_programacion TO pablo_programacion;

CREATE ROLE nuria_atencion WITH LOGIN PASSWORD 'contraseña';
GRANT sl_atencion TO nuria_atencion;

CREATE ROLE sergi_incidencias WITH LOGIN PASSWORD 'contraseña';
GRANT sl_incidencias TO sergi_incidencias;

CREATE ROLE elena_auditoria WITH LOGIN PASSWORD 'contraseña';
GRANT sl_auditoria TO elena_auditoria;

CREATE ROLE api_chicote WITH LOGIN NOINHERIT PASSWORD 'contraseña_api';
GRANT sl_app TO api_chicote;
SET ROLE sl_app;

-- ============================================================================
-- VISTAS DE SEGURIDAD Y PERMISOS AVANZADOS
-- ============================================================================

--Crear una vista v_catalogo_jornadas_publico con información de jornadas, espacios, platos y restaurantes. Conceder SELECT sobre ella a un usuario invitado_chicote. 

CREATE OR REPLACE VIEW v_catalogo_jornadas_publico AS
SELECT 
    j.id_jornada,
    j.titulo AS jornada_titulo,
    j.fecha_hora AS jornada_fecha,
    j.tipo_evento,
    j.precio_entrada,
    e.nombre AS espacio_nombre,
    e.zona AS espacio_zona,
    p.nombre AS plato_nombre,
    p.precio_referencia AS plato_precio,
    r.nombre AS restaurante_nombre,
    r.tipo_cocina AS restaurante_cocina
FROM jornadas j
JOIN espacios e ON j.id_espacio = e.id_espacio
JOIN platos p ON j.id_plato_destacado = p.id_plato
JOIN restaurantes r ON p.id_restaurante = r.id_restaurante;


CREATE ROLE invitado_chicote WITH LOGIN PASSWORD 'contraseña';
GRANT SELECT ON v_catalogo_jornadas_publico  TO invitado_chicote;


--Configura privilegios por defecto para que sl_auditoria pueda consultar futuras tablas creadas por sl_owner. 

ALTER DEFAULT PRIVILEGES FOR ROLE sl_owner IN SCHEMA public 
GRANT SELECT ON TABLES TO sl_auditoria;


ALTER DEFAULT PRIVILEGES FOR ROLE sl_owner IN SCHEMA audit 
GRANT SELECT ON TABLES TO sl_auditoria;

--Añade una columna notas_internas a incidencias y demuestra que sl_incidencias no puede modificarla si solo tiene UPDATE sobre estado, prioridad y descripcion. 
ALTER TABLE incidencias ADD COLUMN notas_internas TEXT;
REVOKE UPDATE ON TABLE incidencias FROM sl_incidencias; -- Quitamos permiso update general
GRANT UPDATE (estado, prioridad, descripcion) ON TABLE incidencias TO sl_incidencias;
 
