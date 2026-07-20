# 🎪 Sistema de Gestión de Base de Datos - chicote-festival

Este repositorio contiene el diseño lógico, físico y los scripts de explotación de datos para un sistema de gestión de un festival gastronómico multisede. El proyecto demuestra habilidades sólidas en el diseño de bases de datos relacionales utilizando **PostgreSQL**, optimización de consultas complejas y la implementación de flujos transaccionales seguros bajo estándares de producción.

## 🚀 Tecnologías y Habilidades Demostradas
*   **Motor:** PostgreSQL.
*   **Modelado Relacional:** Integridad referencial estricta, restricciones compuestas (`UNIQUE`), y validación de dominios de negocio (`CHECK`).
*   **Transaccionalidad (ACID):** Control explícito de transacciones mediante bloques `BEGIN` y `COMMIT` con técnicas de mitigación de pérdida de datos.
*   **Optimización de Consultas:** Uso eficiente de `LEFT JOIN`, agregaciones avanzadas, subconsultas no correlacionadas y reducción de productos cartesianos con `DISTINCT`.
*   **Seguridad Avanzada (RBAC):** Implementación de un Modelo de Control de Acceso Basado en Roles para la segregación estricta de funciones del personal y aislamiento de aplicaciones externas.

---

## 📁 Estructura del Repositorio

Para replicar un entorno real de despliegue y desarrollo (CI/CD), los scripts están organizados y numerados de forma secuencial según su orden de ejecución obligatorio:

### 1. `01-schema.sql` (Esquema de Base de Datos)
Contiene la arquitectura física del sistema (DDL). Incluye la declaración de 11 entidades interconectadas (Restaurantes, Cocineros, Espacios, Platos, Categorías, Visitantes, Jornadas, Reservas, Pagos, Valoraciones e Incidencias).
*   **Buenas Prácticas Aplicadas:** Uso de `GENERATED ALWAYS AS IDENTITY` para PKs, blindaje de aforos mediante restricciones `CHECK` y prevención de dobles reservas para un mismo usuario en la misma jornada a través de restricciones de unicidad compuesta (`UNIQUE`).

### 2. `02-security.sql` (Roles, Privilegios y Vistas Seguras)
Configura la matriz de seguridad del sistema mediante políticas de Control de Acceso Basado en Roles (RBAC).
*   **Buenas Prácticas Aplicadas:** Creación de roles grupales operativos (`NOLOGIN`), asignación de cuentas individuales de empleados con login protegido, uso de `NOINHERIT` para blindaje de sesiones de API, definición de vistas para ocultar esquemas base a invitados y automatización de permisos mediante `ALTER DEFAULT PRIVILEGES`.

### 3. `03-seed-data.sql` (Dataset de Prueba)
Un set de datos (Semillas) realista estructurado para simular la operación del festival. Contiene registros válidos para todas las entidades, configurando escenarios ideales para probar flujos comerciales exitosos, cancelaciones de última hora e incidencias logísticas.

### 4. `04-procedures-and-maintenance.sql` (Transacciones de Mantenimiento)
Script transaccional avanzado que simula operaciones en caliente sobre la base de datos de producción.
*   **Buenas Prácticas Aplicadas:** Envoltura en bloque `BEGIN ... COMMIT` para garantizar atomicidad ("todo o nada"). Inserciones dinámicas basadas en subconsultas en línea (evitando el uso de IDs fijos/hardcoded) y purga segura de datos mediante validación previa (`DELETE ... WHERE ... IN (SELECT...)`) para asegurar cero pérdida de información histórica.

### 5. `05-business-queries.sql` (Reportes y KPIs de Negocio)
Catálogo de consultas `SELECT` optimizadas para la extracción de métricas críticas de negocio necesarias para la toma de decisiones.
*   **Reportes Clave Incluidos:** Cálculo de ingresos reales por restaurante basándose en el plato destacado, monitorización de incidencias críticas/altas activas y reporte analítico diario de asistencia.
*   **Técnicas SQL Utilizadas:** Moldeo de tipos explícito (`::NUMERIC`), redondeo de precisión decimal, cláusulas `HAVING` para filtrado post-agregación y control semántico de nulos.

### 6. `06-security-tests.sql` (Batería de Pruebas de Permisos)
Script automatizado de aserciones de seguridad para validar la robustez de los accesos concedidos.
*   **Buenas Prácticas Aplicadas:** Simulación en caliente de perfiles de negocio (Raquel, Pablo, Nuria, Sergi, Elena e Invitado) forzando el uso de `SET ROLE` para contrastar ejecuciones exitosas contra bloqueos controlados de operaciones no autorizadas (`Permission Denied`).

---

## 🛠️ Instrucciones de Despliegue

Para desplegar este entorno en tu servidor local de PostgreSQL o herramientas como pgAdmin, ejecuta los archivos en el siguiente orden estricto:

```bash
psql -U tu_usuario -d tu_base_datos -f 01-schema.sql
psql -U tu_usuario -d tu_base_datos -f 02-security.sql
psql -U tu_usuario -d tu_base_datos -f 03-seed-data.sql
psql -U tu_usuario -d tu_base_datos -f 04-procedures-and-maintenance.sql
psql -U tu_usuario -d tu_base_datos -f 05-business-queries.sql
psql -U tu_usuario -d tu_base_datos -f 06-security-tests.sql
```

---

## 🧠 Destacados Técnicos de Arquitectura

Si eres un DBA o Desarrollador Senior evaluando este repositorio, te sugiero revisar las siguientes soluciones de diseño implementadas:

*   **Evitar IDs Estáticos:** En el script `04-procedures-and-maintenance.sql`, la creación del plato *Canelón de temporada* y su respectiva jornada calcula sus claves foráneas cruzando los datos por nombre en la misma línea de inserción. Esto previene fallos comunes de inconsistencia si los contadores de secuencia cambian en producción.
*   **Validación de Cortocircuito (Short-Circuit):** El incremento del 5% en los costes de espacios cubiertos implementa una subconsulta `EXISTS`. Esto asegura que el motor valide la existencia de datos válidos antes de realizar operaciones de bloqueo de tablas (`Table Locks`) o escrituras innecesarias en el disco.
*   **Precisión Monetaria:** El uso exclusivo de tipos de datos `NUMERIC` en lugar de flotantes genéricos en los precios de las entradas y costes de operación, garantizando que el festival no sufra de errores de redondeo acumulativos.
*   **Seguridad Granular a Nivel de Columna:** Restricción quirúrgica de permisos en la tabla `incidencias`. El rol operativo de mantenimiento posee privilegios para modificar datos logísticos como la `descripcion` o la `severidad`, pero carece por completo de acceso de escritura sobre columnas confidenciales de la gerencia como `notas_internas`.
*   **Inmutabilidad de Registros Financieros:** El rol operativo de atención de reservas posee permisos estrictos de tipo `INSERT` sobre cobros, impidiendo por diseño arquitectónico cualquier alteración (`UPDATE`) o eliminación (`DELETE`) posterior de importes monetarios procesados para evitar fraude interno.
