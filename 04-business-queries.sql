-- =============================================================================
-- SCRIPT DE CONSULTAS Y REPORTES DE NEGOCIO (KPIs)
-- =============================================================================

--Mostrar todos los restaurantes activos ordenados por barrio y nombre.

SELECT r.nombre 
FROM restaurantes r
WHERE r.activo = true
ORDER BY r.barrio ASC, r.nombre ASC;

--Listar las jornadas confirmadas entre el 3 y el 8 de julio de 2026, mostrando jornada, espacio, cocinero y tipo de evento.

SELECT 
    j.titulo AS jornada,
    e.nombre AS espacio,
    c.nombre || ' ' || c.apellidos AS cocinero,
    j.tipo_evento
FROM jornadas j
JOIN espacios e ON j.id_espacio = e.id_espacio
JOIN cocineros c ON j.id_cocinero = c.id_cocinero
WHERE j.estado = 'confirmada'
  AND j.fecha_hora BETWEEN '2026-07-03 00:00:00' AND '2026-07-08 23:59:59'

--Mostrar los espacios cubiertos con capacidad igual o superior a 35 personas. 

SELECT e.nombre
FROM espacios e
WHERE e.capacidad >= 35;
--Obtener los platos vegetarianos que no contienen alérgenos. 
SELECT p.nombre
FROM platos p
WHERE contiene_alergenos = false;

--Mostrar las reservas confirmadas con visitante, jornada, fecha, plazas e importe. 

SELECT v.nombre AS visitante, j.titulo AS jornada, r.fecha_reserva, r.plazas, r.importe_total 
FROM reservas r
JOIN visitantes v ON r.id_visitante= v.id_visitante
JOIN jornadas j ON r.id_jornada= j.id_jornada
WHERE r.estado= 'confirmada';

--Calcular los ingresos confirmados por jornada. 

SELECT 
    j.titulo AS jornada,
    SUM(r.importe_total) AS ingresos_confirmados
FROM jornadas j
JOIN reservas r ON j.id_jornada = r.id_jornada
WHERE r.estado = 'confirmada'
GROUP BY j.id_jornada, j.titulo;

--Calcular ingresos confirmados por restaurante a partir del plato destacado de la jornada. 

SELECT 
    res.nombre AS restaurante,
    SUM(r.importe_total) AS ingresos_totales
FROM reservas r
JOIN jornadas j ON r.id_jornada = j.id_jornada
JOIN platos p ON j.id_plato_destacado = p.id_plato
JOIN restaurantes res ON p.id_restaurante = res.id_restaurante
WHERE r.estado = 'confirmada'
GROUP BY res.id_restaurante, res.nombre
ORDER BY ingresos_totales DESC;

--Mostrar jornadas con plazas disponibles, restando las plazas confirmadas al aforo máximo. 

SELECT j.titulo 
FROM jornadas j 
JOIN reservas r ON j.id_jornada = r.id_jornada
GROUP BY r.id_jornada, j.titulo
HAVING SUM(r.plazas)>0;
--Mostrar visitantes sin ninguna reserva confirmada.
SELECT v.nombre
FROM visitantes v
WHERE v.id_visitante NOT IN (
    SELECT r.id_visitante 
    FROM reservas r 
    WHERE r.estado = 'confirmada'
);

--Mostrar jornadas cuyo precio de entrada sea superior al precio medio de todas las jornadas. 

SELECT j.titulo, j.precio_entrada
FROM jornadas j 
WHERE j.precio_entrada > (
    SELECT AVG(precio_entrada) 
    FROM jornadas
);

--Calcular la puntuación media de cada jornada, incluyendo las jornadas sin valoraciones. 

SELECT 
    j.titulo AS jornada,
    ROUND(COALESCE(AVG(v.puntuacion), 0)::NUMERIC, 2) AS puntuacion_media
FROM jornadas j
LEFT JOIN valoraciones v ON j.id_jornada = v.id_jornada
GROUP BY j.id_jornada, j.titulo;
--Mostrar los cocineros que tengan dos o más jornadas asignadas. 
SELECT c.nombre
FROM cocineros c
JOIN jornadas j ON c.id_cocinero = j.id_cocinero
GROUP BY c.id_cocinero, c.nombre, c.apellidos
HAVING COUNT(j.id_jornada) >= 2;

--Mostrar las jornadas con incidencias abiertas o en revisión de prioridad alta o crítica. 

SELECT j.titulo
FROM jornadas j 
JOIN incidencias i ON j.id_jornada= i.id_jornada
WHERE i.estado IN ('abierta', 'en_revision')
AND i.prioridad IN ('alta', 'critica')

--Obtener un resumen por día: fecha, número de jornadas, aforo total y precio medio. 

SELECT 
    j.fecha_hora::DATE AS fecha,
    COUNT(j.id_jornada) AS numero_jornadas,
    SUM(j.aforo_maximo) AS aforo_total,
    ROUND(AVG(j.precio_entrada), 2) AS precio_medio
FROM jornadas j
GROUP BY j.fecha_hora::DATE;

--Mostrar el plato o platos con mayor precio de referencia. 

SELECT nombre, precio_referencia
FROM platos
WHERE precio_referencia = (
    SELECT MAX(precio_referencia) 
    FROM platos
);

--Mostrar las reservas cuyo pago no esté confirmado o que no tengan pago registrado.

SELECT  
    r.codigo_reserva, 
    r.estado AS estado_reserva, 
    p.estado AS estado_pago
FROM reservas r
LEFT JOIN pagos p ON r.id_reserva = p.id_reserva
WHERE p.estado != 'confirmado' 
   OR p.id_pago IS NULL;

--Calcular para cada espacio cuántas jornadas tiene y cuántas reservas confirmadas acumula. 

SELECT 
    e.nombre AS espacio,
    COUNT(DISTINCT j.id_jornada) AS total_jornadas,
    COUNT(DISTINCT r.id_reserva) AS total_reservas_confirmadas
FROM espacios e
LEFT JOIN jornadas j ON e.id_espacio = j.id_espacio
LEFT JOIN reservas r ON j.id_jornada = r.id_jornada AND r.estado = 'confirmada'
GROUP BY e.id_espacio, e.nombre
ORDER BY total_reservas_confirmadas DESC;

--Mostrar el ranking de categorías según el número de platos registrados. 

SELECT 
    c.nombre AS categoria,
    COUNT(p.id_plato) AS numero_platos
FROM categorias c
JOIN platos p ON c.id_categoria = p.id_categoria
GROUP BY c.id_categoria, c.nombre
ORDER BY numero_platos DESC;