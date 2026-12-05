-- =====================================================================
-- Fase 6 · Tablas de resultados en Hive: esquema lahman_anl
-- Obligatorio Herramientas de Software para Big Data - Lahman Baseball Database
--
-- Crea el esquema lahman_anl y una tabla EXTERNA por cada resultado de las
-- preguntas 3 y 4, apuntando a los Parquet que escribió Spark en la zona anl.
-- Superset se conecta a estas tablas. DROP TABLE elimina solo la definición.
--
-- =====================================================================

CREATE DATABASE IF NOT EXISTS lahman_anl
COMMENT 'Resultados analiticos de las preguntas 3 y 4 (Superset)';

USE lahman_anl;

-- ---------------------------------------------------------------------
-- Pregunta 3: asistencia y porcentaje de victorias por equipo, temporada y estadio (1950-2025, sin 2020)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_anl.q3_park_season;

CREATE EXTERNAL TABLE lahman_anl.q3_park_season (
  yearid                  INT,
  teamid                  STRING,
  equipo                  STRING,
  liga                    STRING,
  parkkey                 STRING,
  estadio                 STRING,
  ciudad                  STRING,
  partidos                INT,
  asistencia              INT,
  asistencia_por_partido  DOUBLE,
  indice_asistencia       DOUBLE,
  porcentaje_victorias    DOUBLE
)
COMMENT 'Pregunta 3: asistencia y porcentaje de victorias por equipo, temporada y estadio (1950-2025, sin 2020)'
STORED AS PARQUET
LOCATION '/datalake/anl/lahman/q3_park_season';

-- ---------------------------------------------------------------------
-- Pregunta 3: resumen por estadio con la correlacion entre indice de asistencia y porcentaje de victorias
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_anl.q3_park_summary;

CREATE EXTERNAL TABLE lahman_anl.q3_park_summary (
  parkkey                        STRING,
  estadio                        STRING,
  ciudad                         STRING,
  temporadas                     BIGINT,
  primera_temporada              INT,
  ultima_temporada               INT,
  indice_asistencia_promedio     DOUBLE,
  porcentaje_victorias_promedio  DOUBLE,
  correlacion                    DOUBLE
)
COMMENT 'Pregunta 3: resumen por estadio con la correlacion entre indice de asistencia y porcentaje de victorias'
STORED AS PARQUET
LOCATION '/datalake/anl/lahman/q3_park_summary';

-- ---------------------------------------------------------------------
-- Pregunta 4: masa salarial, indice de gasto y porcentaje de victorias por equipo y temporada (1985-2016)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_anl.q4_team_payroll;

CREATE EXTERNAL TABLE lahman_anl.q4_team_payroll (
  yearid                 INT,
  teamid                 STRING,
  equipo                 STRING,
  liga                   STRING,
  masa_salarial          BIGINT,
  jugadores_con_salario  BIGINT,
  indice_gasto           DOUBLE,
  cuartil_gasto          INT,
  victorias              INT,
  derrotas               INT,
  porcentaje_victorias   DOUBLE,
  gano_division          BOOLEAN,
  gano_serie_mundial     BOOLEAN
)
COMMENT 'Pregunta 4: masa salarial, indice de gasto y porcentaje de victorias por equipo y temporada (1985-2016)'
STORED AS PARQUET
LOCATION '/datalake/anl/lahman/q4_team_payroll';

-- ---------------------------------------------------------------------
-- Pregunta 4: porcentaje de victorias y titulos por cuartil de gasto
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_anl.q4_payroll_summary;

CREATE EXTERNAL TABLE lahman_anl.q4_payroll_summary (
  cuartil_gasto                  INT,
  equipos_temporada              BIGINT,
  indice_gasto_promedio          DOUBLE,
  porcentaje_victorias_promedio  DOUBLE,
  victorias_promedio             DOUBLE,
  titulos_division               BIGINT,
  series_mundiales               BIGINT
)
COMMENT 'Pregunta 4: porcentaje de victorias y titulos por cuartil de gasto'
STORED AS PARQUET
LOCATION '/datalake/anl/lahman/q4_payroll_summary';

-- ---------------------------------------------------------------------
-- Pregunta 4: correlacion entre indice de gasto y porcentaje de victorias por temporada
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_anl.q4_corr_by_year;

CREATE EXTERNAL TABLE lahman_anl.q4_corr_by_year (
  yearid       INT,
  correlacion  DOUBLE
)
COMMENT 'Pregunta 4: correlacion entre indice de gasto y porcentaje de victorias por temporada'
STORED AS PARQUET
LOCATION '/datalake/anl/lahman/q4_corr_by_year';

-- =====================================================================
-- Verificación
-- =====================================================================

SHOW TABLES IN lahman_anl;

-- Cantidad de filas por tabla. Valores esperados:
--   q3_park_season        1.900
--   q3_park_summary          60
--   q4_team_payroll         918
--   q4_payroll_summary        4
--   q4_corr_by_year          32
SELECT tabla, filas FROM (
  SELECT 'q3_park_season' AS tabla, COUNT(*) AS filas FROM lahman_anl.q3_park_season
  UNION ALL SELECT 'q3_park_summary' AS tabla, COUNT(*) AS filas FROM lahman_anl.q3_park_summary
  UNION ALL SELECT 'q4_team_payroll' AS tabla, COUNT(*) AS filas FROM lahman_anl.q4_team_payroll
  UNION ALL SELECT 'q4_payroll_summary' AS tabla, COUNT(*) AS filas FROM lahman_anl.q4_payroll_summary
  UNION ALL SELECT 'q4_corr_by_year' AS tabla, COUNT(*) AS filas FROM lahman_anl.q4_corr_by_year
) conteos;

-- Vista previa de cada resultado
SELECT * FROM lahman_anl.q3_park_summary ORDER BY correlacion DESC LIMIT 10;

SELECT * FROM lahman_anl.q4_payroll_summary ORDER BY cuartil_gasto;
