-- =============================================================================
-- MODELO DE BASE DE DATOS CHICOTE-FESTIVAL
-- =============================================================================

CREATE TABLE restaurantes (
    id_restaurante INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre VARCHAR(120) NOT NULL UNIQUE,
	barrio VARCHAR(120) NOT NULL,
	telefono VARCHAR(30),
	email VARCHAR(160) NOT NULL UNIQUE,
	tipo_cocina VARCHAR(80) NOT NULL,
	activo BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE cocineros (
    id_cocinero INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre VARCHAR(80) NOT NULL,
	apellidos VARCHAR(120) NOT NULL,
	email VARCHAR(160) NOT NULL UNIQUE,
	especialidad VARCHAR(100) NOT NULL,
	experiencia_anios INTEGER NOT NULL CHECK (experiencia_anios>=0),
	activo BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE espacios (
    id_espacio INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre VARCHAR(120) NOT NULL UNIQUE,
	direccion VARCHAR(200) NOT NULL,
	zona VARCHAR(80) NOT NULL,
	capacidad INTEGER NOT NULL CHECK (capacidad>=0),
	cubierto BOOLEAN NOT NULL,
	coste_dia NUMERIC(9,2) NOT NULL CHECK (coste_dia>=0)
);

CREATE TABLE categorias (
    id_categoria INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre VARCHAR(80) NOT NULL UNIQUE,
	descripcion TEXT
);

CREATE TABLE platos (
    id_plato INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre VARCHAR(140) NOT NULL,
	descripcion TEXT,
	precio_referencia NUMERIC(8,2) NOT NULL CHECK (precio_referencia>=0),
	apto_vegetariano BOOLEAN NOT NULL DEFAULT false,
	contiene_alergenos BOOLEAN NOT NULL DEFAULT false,
	id_categoria INT REFERENCES categorias(id_categoria),
    id_restaurante INT REFERENCES restaurantes(id_restaurante),
	CONSTRAINT uq_plato_restaurante UNIQUE(nombre, id_restaurante)
);

CREATE TABLE visitantes (
    id_visitante INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre VARCHAR(80) NOT NULL,
	apellidos VARCHAR(120) NOT NULL,
	email VARCHAR(160) NOT NULL UNIQUE,
	telefono VARCHAR(30),
	fecha_registro DATE NOT NULL DEFAULT CURRENT_DATE,
	acepta_comunicaciones BOOLEAN NOT NULL DEFAULT false
);

CREATE TABLE jornadas (
    id_jornada INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo VARCHAR(160) NOT NULL,
	id_espacio INT REFERENCES espacios(id_espacio),
    id_cocinero INT REFERENCES cocineros(id_cocinero),
    id_plato_destacado INT REFERENCES platos(id_plato),
	fecha_hora TIMESTAMP NOT NULL,
	tipo_evento VARCHAR(40) NOT NULL CHECK(tipo_evento IN ('degustacion', 'taller', 'cata', 'showcooking')),
	precio_entrada NUMERIC(8,2) NOT NULL CHECK(precio_entrada>=0),
	aforo_maximo INTEGER NOT NULL CHECK(aforo_maximo>=0),
	estado VARCHAR(20) CHECK(estado IN ('planificada', 'confirmada', 'cancelada', 'finalizada')),
	-- No puede haber dos jornadas en el mismo espacio a la misma hora
	CONSTRAINT uq_jornada_espacio_hora UNIQUE (fecha_hora, id_espacio)
);

-- TABLAS DEL SISTEMA

CREATE TABLE reservas (
    id_reserva INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_visitante INT REFERENCES visitantes(id_visitante),
    id_jornada INT REFERENCES jornadas(id_jornada),
	fecha_reserva DATE NOT NULL DEFAULT CURRENT_DATE,
	plazas INTEGER NOT NULL CHECK (plazas BETWEEN 1 AND 4),
	importe_total NUMERIC(8,2) NOT NULL CHECK(importe_total>=0),
	estado VARCHAR(20) NOT NULL CHECK(estado IN ('pendiente', 'confirmada', 'cancelada')),
	codigo_reserva VARCHAR(40) NOT NULL UNIQUE,
	CONSTRAINT uq_visitante_reserva_jornada UNIQUE (id_jornada, id_visitante)
);

CREATE TABLE pagos (
    id_pago INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_reserva INT REFERENCES reservas(id_reserva),
	fecha_pago TIMESTAMP NOT NULL DEFAULT now(),
	importe NUMERIC(8,2) NOT NULL CHECK (importe>=0),
	metodo_pago VARCHAR(30) NOT NULL CHECK (metodo_pago IN ('tarjeta', 'transferencia', 'efectivo', 'bono')),
	estado VARCHAR(20) NOT NULL CHECK (estado IN ('pendiente', 'confirmado', 'rechazado', 'devuelto')),
	referencia VARCHAR(80) UNIQUE
);

CREATE TABLE valoraciones (
    id_valoracion INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_jornada INT REFERENCES jornadas(id_jornada),
    id_visitante INT REFERENCES visitantes(id_visitante),
	puntuacion INTEGER NOT NULL CHECK (puntuacion BETWEEN 1 AND 5),
	comentario TEXT, 
	fecha_valoracion DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE incidencias (
    id_incidencia INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_jornada INT REFERENCES jornadas(id_jornada),
	tipo VARCHAR(40) NOT NULL CHECK (tipo IN ('logistica', 'pago', 'aforo', 'alergeno', 'otros')),
	prioridad VARCHAR(20) NOT NULL CHECK (prioridad IN ('baja', 'media', 'alta', 'critica')),
	descripcion TEXT NOT NULL,
	fecha_apertura DATE NOT NULL DEFAULT CURRENT_DATE,
	estado VARCHAR(20) NOT NULL CHECK (estado IN ('abierta', 'en_revision', 'resuelta', 'cerrada'))
);
