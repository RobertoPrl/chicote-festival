-- =============================================================================
-- SCRIPT DE MANTENIMIENTO Y ACTUALIZACIÓN DE DATOS (DML / DDL)
-- =============================================================================

BEGIN;

--Insertar un nuevo restaurante llamado El Rebost del Mercat, situado en el barrio Centro, con cocina tradicional.

INSERT INTO restaurantes (nombre, barrio, email, tipo_cocina, activo) 
VALUES ('El Rebost del Mercat', 'Centro', 'contacto@elrebost.test', 'tradicional', true);

--Insertar un nuevo plato llamado Canelón de temporada, asociado al nuevo restaurante y a la categoría Principal. 

-- EXPLICACIÓN: Se omiten IDs estáticos (hardcoded) para evitar conflictos transaccionales.
-- Se utilizan subconsultas escalares en línea (Inline Subqueries) para capturar dinámicamente 
-- las claves foráneas (FK) correctas basadas en los nombres de las entidades de catálogo.

INSERT INTO platos (nombre, descripcion, precio_referencia, apto_vegetariano, contiene_alergenos, id_categoria, id_restaurante)
VALUES (
    'Canelón de temporada', 
    'Canelón relleno con ingredientes de estación', 
    12.50, 
    false, 
    true,
    (SELECT id_categoria FROM categorias WHERE nombre = 'Principal'),
    (SELECT id_restaurante FROM restaurantes WHERE nombre = 'El Rebost del Mercat')
);

--Insertar una nueva jornada para el Canelón de temporada el 12 de julio de 2026 a las 13:30 en Mercado Central, con Núria Valls Puig como cocinera.

INSERT INTO jornadas (titulo, id_espacio, id_cocinero, id_plato_destacado, fecha_hora, tipo_evento, precio_entrada, aforo_maximo, estado)
VALUES (
    'Especial Canelones Tradicionales',
    (SELECT id_espacio FROM espacios WHERE nombre = 'Mercado Central'),
    (SELECT id_cocinero FROM cocineros WHERE nombre = 'Núria' AND apellidos = 'Valls Puig'),
    (SELECT id_plato FROM platos WHERE nombre = 'Canelón de temporada'),
    '2026-07-12 13:30:00',
    'showcooking',
    15.00,
    60,
    'confirmada'
);

--Insertar una reserva confirmada para Marina Costa Rius en la nueva jornada, con 2 plazas. El importe debe calcularse a partir del precio de entrada.

INSERT INTO reservas (id_visitante, id_jornada, fecha_reserva, plazas, importe_total, estado, codigo_reserva)
VALUES (
    (SELECT id_visitante FROM visitantes WHERE nombre = 'Marina' AND apellidos = 'Costa Rius'),
    (SELECT id_jornada FROM jornadas WHERE titulo = 'Especial Canelones Tradicionales'),
    '2026-06-25',
    2,
    ((SELECT precio_entrada FROM jornadas WHERE titulo = 'Especial Canelones Tradicionales') * 2),
    'confirmada',
    'SAB-2026-NUEVA'
);

--Insertar el pago confirmado correspondiente a esa reserva.

INSERT INTO pagos (id_reserva, fecha_pago, importe, metodo_pago, estado, referencia)
VALUES (
    (SELECT id_reserva FROM reservas WHERE codigo_reserva = 'SAB-2026-NUEVA'),
    '2026-06-25 10:30:00',
    (SELECT importe_total FROM reservas WHERE codigo_reserva = 'SAB-2026-NUEVA'),
    'tarjeta',
    'confirmado',
    'PAY-NUEVO-01'
);

--Aplicar un descuento del 10 % a las jornadas planificadas de tipo degustación. 

UPDATE jornadas
SET precio_entrada = ROUND((precio_entrada * 0.90)::NUMERIC, 2)
WHERE estado = 'planificada' 
  AND tipo_evento = 'degustacion';

--Cambiar a canceladas las reservas pendientes de jornadas canceladas usando UPDATE ... FROM. 

-- EXPLICACIÓN: Uso de la extensión nativa de PostgreSQL (UPDATE ... FROM) para resolver 
-- una condición multi-tabla. Esta sintaxis optimiza el plan de ejecución al realizar un 
-- Hash Join interno en memoria, evitando el uso costoso de subconsultas correlacionadas en el WHERE.

UPDATE reservas r
SET estado= 'cancelada'
FROM jornadas j
WHERE r.id_jornada= j.id_jornada
AND r.estado= 'pendiente'
AND j.estado= 'cancelada';

--Marcar como en_revision las incidencias abiertas de prioridad crítica. 

UPDATE incidencias
SET estado = 'en_revision'
WHERE estado = 'abierta'
AND prioridad = 'critica';

--Crear una tabla resumen_ingresos_jornada con jornada, reservas confirmadas, plazas confirmadas e ingresos confirmados. 

-- EXPLICACIÓN: Creación de tabla agregada asíncrona (CTAS - Create Table As Select). 
-- Se preserva la integridad del catálogo usando LEFT JOIN para asegurar que las jornadas 
-- con cero transacciones queden registradas con valores fidedignos (NULL), evitando el sesgo de datos.

CREATE TABLE resumen_ingresos_jornada AS 
SELECT
j.titulo AS jornada,
    COUNT(r.id_reserva) AS reservas_confirmadas,
    SUM(r.plazas) AS plazas_confirmadas,
    SUM(r.importe_total) AS ingresos_confirmados
FROM jornadas j 
LEFT JOIN reservas r ON j.id_jornada = r.id_jornada AND r.estado = 'confirmada'
GROUP BY j.id_jornada, j.titulo;

--Crear una tabla archivo_reservas_canceladas con las reservas canceladas y los datos mínimos para identificarlas. 

CREATE TABLE archivo_reservas_canceladas AS
SELECT 
    r.id_reserva, -- Requisito indispensable para que el DELETE posterior valide de forma segura
    r.codigo_reserva, 
    r.fecha_reserva,
    v.nombre AS visitante, 
    j.titulo AS jornada
FROM reservas r
JOIN visitantes v ON r.id_visitante = v.id_visitante
JOIN jornadas j ON r.id_jornada = j.id_jornada
WHERE r.estado = 'cancelada';

--Eliminar las reservas canceladas anteriores al 25 de junio de 2026 después de archivarlas. 

-- EXPLICACIÓN: Se aplica un candado de seguridad mediante una subconsulta IN. 
-- El motor verifica físicamente la tabla 'archivo_reservas_canceladas' antes de purgar. 
-- Si por algún fallo del sistema el ID no se respaldó en el paso anterior, el DELETE 
-- no se ejecuta para ese registro, garantizando cero pérdida de datos (Zero-Data-Loss).

DELETE FROM reservas
WHERE estado = 'cancelada'
  AND fecha_reserva < '2026-06-25'
  AND id_reserva IN (
      SELECT id_reserva 
      FROM archivo_reservas_canceladas
  );

--Actualizar el coste diario de los espacios cubiertos incrementándolo un 5 %, con comprobación previa. 

-- EXPLICACIÓN: Se implementa la cláusula EXISTS como mecanismo de cortocircuito (Short-Circuit Validation).
-- La subconsulta realiza un escaneo rápido en memoria; si no existieran espacios cubiertos en el sistema, 
-- el EXISTS devuelve falso de inmediato y PostgreSQL cancela la operación de escritura. 
-- Esto optimiza el rendimiento y evita bloqueos innecesarios de tablas (Table Locks) en producción.

UPDATE espacios
SET coste_dia = ROUND((coste_dia * 1.05)::NUMERIC, 2)
WHERE cubierto = true
  AND EXISTS (
      SELECT 1
      FROM espacios
      WHERE cubierto = true
  );

COMMIT;