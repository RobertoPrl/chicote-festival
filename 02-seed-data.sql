-- =============================================================================
-- INSERTS DE PRUEBA
-- =============================================================================
-- 1. INSERTAR CATEGORIAS
INSERT INTO categorias (nombre, descripcion) VALUES
('Alta Cocina Vasca', 'Platos tradicionales del norte con técnicas de vanguardia.'),
('Street Food Asiática', 'Comida rápida inspirada en los mercados de Bangkok y Tokio.'),
('Fusión Latinoamericana', 'Mezcla de sabores tradicionales andinos y caribeños.');

-- 2. INSERTAR RESTAURANTES
INSERT INTO restaurantes (nombre, barrio, telefono, email, tipo_cocina, activo) VALUES
('Arzak Innovación', 'Chamberí', '+34 911223344', 'contacto@arzakinn.com', 'Moderna', true),
('Sabor y Sazón', 'Malasaña', '+34 915556677', 'info@saborysazon.com', 'Fusión', true),
('Wok & Roll', 'Chueca', NULL, 'pedidos@wokandroll.com', 'Asiática', true);

-- 3. INSERTAR COCINEROS
INSERT INTO cocineros (nombre, apellidos, email, especialidad, experiencia_anios, activo) VALUES
('Elena', 'Martínez Arzak', 'elena@arzakinn.com', 'Espumas y Nitrógeno', 15, true),
('Carlos', 'Mendoza Soler', 'carlos.m@saborysazon.com', 'Brasas y Ahumados', 8, true),
('Kenji', 'Sato Sato', 'kenji@wokandroll.com', 'Técnicas de Wok', 12, true);

-- 4. INSERTAR ESPACIOS
INSERT INTO espacios (nombre, direccion, zona, capacidad, cubierto, coste_dia) VALUES
('Pabellón de Cristal', 'Av. de las Ciencias 12', 'Norte', 150, true, 1200.00),
('Terraza El Olivar', 'Calle del Sol 45', 'Centro', 80, false, 850.00),
('Sala Ágora', 'Plaza Mayor 3', 'Sur', 50, true, 500.00);

-- 5. INSERTAR PLATOS
INSERT INTO platos (nombre, descripcion, precio_referencia, apto_vegetariano, contiene_alergenos, id_categoria, id_restaurante) VALUES
('Kokotxas de Bacalao en Bambú', 'Kokotxas confitadas al pil-pil con un toque ahumado.', 24.50, false, true, 1, 1),
('Tacos de Setas al Pastor', 'Setas marinadas en achiote sobre tortilla de maíz azul.', 12.00, true, false, 3, 2),
('Pad Thai de Langostinos', 'Tallarines de arroz salteados con tamarindo y brotes.', 15.50, false, true, 2, 3),
('Ceviche de Mango y Aguacate', 'Ceviche refrescante ideal para verano.', 11.00, true, false, 3, 2);

-- 6. INSERTAR JORNADAS (Fechas simuladas para el festival)
INSERT INTO jornadas (titulo, id_espacio, id_cocinero, id_plato_destacado, fecha_hora, tipo_evento, precio_entrada, aforo_maximo, estado) VALUES
('Vanguardia del Cantábrico', 1, 1, 1, '2026-10-15 14:00:00', 'showcooking', 45.00, 100, 'confirmada'),
('Noche de Tacos y Mezcal', 2, 2, 2, '2026-10-15 21:00:00', 'degustacion', 30.00, 80, 'confirmada'),
('Masterclass del Wok', 3, 3, 3, '2026-10-16 11:00:00', 'taller', 55.00, 40, 'planificada');

-- 7. INSERTAR VISITANTES
INSERT INTO visitantes (nombre, apellidos, email, telefono, fecha_registro, acepta_comunicaciones) VALUES
('Alejandro', 'Gómez Ruiz', 'alejandro.gomez@email.com', '+34 600111222', '2026-09-01', true),
('Sofia', 'Fernández Castro', 'sofia.fer@email.com', NULL, '2026-09-05', false),
('Lucía', 'Marín Sanz', 'lucia.marin@email.com', '+34 655443322', '2026-09-10', true);

-- 8. INSERTAR RESERVAS
-- Nota: Importe total calculado como (precio_entrada de la jornada * plazas)
INSERT INTO reservas (id_visitante, id_jornada, fecha_reserva, plazas, importe_total, estado, codigo_reserva) VALUES
(1, 1, '2026-09-15', 2, 90.00, 'confirmada', 'RES-2026-001'), -- Alejandro va al Showcooking (2 plazas)
(2, 1, '2026-09-16', 1, 45.00, 'pendiente', 'RES-2026-002'),   -- Sofía va al Showcooking (1 plaza, espera pago)
(3, 2, '2026-09-18', 3, 90.00, 'confirmada', 'RES-2026-003'), -- Lucía va a la Noche de Tacos (3 plazas)
(1, 2, '2026-09-20', 1, 30.00, 'cancelada', 'RES-2026-004');  -- Alejandro canceló su segunda reserva de tacos

-- 9. INSERTAR PAGOS
INSERT INTO pagos (id_reserva, fecha_pago, importe, metodo_pago, estado, referencia) VALUES
(1, '2026-09-15 18:30:00', 90.00, 'tarjeta', 'confirmado', 'REF-TRJ-99881'),
(2, '2026-09-16 10:15:00', 45.00, 'transferencia', 'pendiente', 'REF-TRF-00124'),
(3, '2026-09-18 22:00:00', 90.00, 'tarjeta', 'confirmado', 'REF-TRJ-99882'),
(4, '2026-09-20 11:00:00', 30.00, 'tarjeta', 'devuelto', 'REF-TRJ-99883'); -- Devolución por cancelación

-- 10. INSERTAR VALORACIONES
-- (Solo para las jornadas que ya tienen reservas confirmadas)
INSERT INTO valoraciones (id_jornada, id_visitante, puntuacion, comentario, fecha_valoracion) VALUES
(1, 1, 5, 'El pil-pil en bambú fue una experiencia religiosa. Excelente Elena.', '2026-10-15'),
(2, 3, 4, 'Los tacos estaban increíbles, pero el espacio al aire libre tenía algo de viento.', '2026-10-15');

-- 11. INSERTAR INCIDENCIAS
INSERT INTO incidencias (id_jornada, tipo, prioridad, descripcion, fecha_apertura, estado) VALUES
(1, 'alergeno', 'alta', 'Un asistente notificó trazas de frutos secos no especificadas en la carta.', '2026-10-15', 'resuelta'),
(2, 'logistica', 'media', 'Problema con las estufas de exterior en la terraza.', '2026-10-15', 'en_revision');
