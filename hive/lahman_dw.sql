-- =====================================================================
-- Fase 5 · Modelo de datos en Hive: esquema lahman_dw
-- Obligatorio Herramientas de Software para Big Data - Lahman Baseball Database
--
-- Crea el esquema lahman_dw y una tabla EXTERNA por cada tabla del modelo,
-- apuntando a los archivos Parquet que escribió Spark en la zona mdl.
-- Al ser externas, DROP TABLE elimina solo la definición, no los datos:
-- el script se puede volver a ejecutar sin perder nada.
--
-- Ejecutar en Hue (editor de Hive), en orden.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS lahman_dw
COMMENT 'Modelo en diagrama estrella de la Lahman Baseball Database';

USE lahman_dw;

-- ---------------------------------------------------------------------
-- Dimensión: jugadores con al menos una aparición en Grandes Ligas (un registro por jugador)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.dim_player;

CREATE EXTERNAL TABLE lahman_dw.dim_player (
  playerid        STRING,
  namefirst       STRING,
  namelast        STRING,
  birthyear       INT,
  birthcountry    STRING,
  bats            STRING,
  throws          STRING,
  height          INT,
  weight          INT,
  debut           DATE,
  finalgame       DATE,
  first_season    INT,
  last_season     INT,
  seasons_played  INT,
  career_years    INT,
  debut_decade    INT,
  is_pitcher      BOOLEAN,
  is_retired      BOOLEAN
)
COMMENT 'Dimension: jugadores con al menos una aparicion en Grandes Ligas (un registro por jugador)'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/dim_player';

-- ---------------------------------------------------------------------
-- Dimensión: equipos de Grandes Ligas por temporada (un registro por equipo y temporada)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.dim_team;

CREATE EXTERNAL TABLE lahman_dw.dim_team (
  yearid    INT,
  teamid    STRING,
  lgid      STRING,
  franchid  STRING,
  divid     STRING,
  name      STRING,
  park      STRING,
  teamidbr  STRING
)
COMMENT 'Dimension: equipos de Grandes Ligas por temporada (un registro por equipo y temporada)'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/dim_team';

-- ---------------------------------------------------------------------
-- Dimensión: estadios (un registro por estadio)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.dim_park;

CREATE EXTERNAL TABLE lahman_dw.dim_park (
  parkkey    STRING,
  parkname   STRING,
  parkalias  STRING,
  city       STRING,
  state      STRING,
  country    STRING
)
COMMENT 'Dimension: estadios (un registro por estadio)'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/dim_park';

-- ---------------------------------------------------------------------
-- Hecho: resultados de cada equipo por temporada
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_team_season;

CREATE EXTERNAL TABLE lahman_dw.fact_team_season (
  yearid      INT,
  teamid      STRING,
  g           INT,
  ghome       INT,
  w           INT,
  l           INT,
  win_pct     DOUBLE,
  rank        INT,
  divwin      BOOLEAN,
  wcwin       BOOLEAN,
  lgwin       BOOLEAN,
  wswin       BOOLEAN,
  r           INT,
  ra          INT,
  era         DOUBLE,
  attendance  INT
)
COMMENT 'Hecho: resultados de cada equipo por temporada'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_team_season';

-- ---------------------------------------------------------------------
-- Hecho: partidos de local y asistencia por equipo, temporada y estadio
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_home_game;

CREATE EXTERNAL TABLE lahman_dw.fact_home_game (
  yearid               INT,
  teamid               STRING,
  parkkey              STRING,
  spanfirst            DATE,
  spanlast             DATE,
  games                INT,
  openings             INT,
  attendance           INT,
  attendance_per_game  DOUBLE
)
COMMENT 'Hecho: partidos de local y asistencia por equipo, temporada y estadio'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_home_game';

-- ---------------------------------------------------------------------
-- Hecho: salario anual por jugador, temporada y equipo
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_salary;

CREATE EXTERNAL TABLE lahman_dw.fact_salary (
  yearid    INT,
  teamid    STRING,
  playerid  STRING,
  salary    INT
)
COMMENT 'Hecho: salario anual por jugador, temporada y equipo'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_salary';

-- ---------------------------------------------------------------------
-- Hecho: partidos jugados por posición, por jugador, temporada y equipo
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_appearance;

CREATE EXTERNAL TABLE lahman_dw.fact_appearance (
  yearid     INT,
  teamid     STRING,
  playerid   STRING,
  g_all      INT,
  gs         INT,
  g_batting  INT,
  g_defense  INT,
  g_p        INT,
  g_c        INT,
  g_1b       INT,
  g_2b       INT,
  g_3b       INT,
  g_ss       INT,
  g_lf       INT,
  g_cf       INT,
  g_rf       INT,
  g_of       INT,
  g_dh       INT,
  g_ph       INT,
  g_pr       INT
)
COMMENT 'Hecho: partidos jugados por posicion, por jugador, temporada y equipo'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_appearance';

-- ---------------------------------------------------------------------
-- Hecho: estadísticas de bateo por jugador, temporada y etapa
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_batting;

CREATE EXTERNAL TABLE lahman_dw.fact_batting (
  playerid  STRING,
  yearid    INT,
  stint     INT,
  teamid    STRING,
  g         INT,
  ab        INT,
  r         INT,
  h         INT,
  doubles   INT,
  triples   INT,
  hr        INT,
  rbi       INT,
  sb        INT,
  cs        INT,
  bb        INT,
  so        INT,
  ibb       INT,
  hbp       INT,
  sh        INT,
  sf        INT,
  gidp      INT
)
COMMENT 'Hecho: estadisticas de bateo por jugador, temporada y etapa'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_batting';

-- ---------------------------------------------------------------------
-- Hecho: estadísticas de pitcheo por jugador, temporada y etapa
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_pitching;

CREATE EXTERNAL TABLE lahman_dw.fact_pitching (
  playerid  STRING,
  yearid    INT,
  stint     INT,
  teamid    STRING,
  w         INT,
  l         INT,
  g         INT,
  gs        INT,
  cg        INT,
  sho       INT,
  sv        INT,
  ipouts    INT,
  h         INT,
  er        INT,
  hr        INT,
  bb        INT,
  so        INT,
  baopp     DOUBLE,
  era       DOUBLE,
  ibb       INT,
  wp        INT,
  hbp       INT,
  bk        INT,
  bfp       INT,
  gf        INT,
  r         INT,
  sh        INT,
  sf        INT,
  gidp      INT,
  ip        DOUBLE
)
COMMENT 'Hecho: estadisticas de pitcheo por jugador, temporada y etapa'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_pitching';

-- ---------------------------------------------------------------------
-- Hecho: premios por jugador, premio, temporada, liga y nota
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_award;

CREATE EXTERNAL TABLE lahman_dw.fact_award (
  playerid        STRING,
  awardid         STRING,
  yearid          INT,
  lgid            STRING,
  tie             BOOLEAN,
  notes           STRING,
  is_major_award  BOOLEAN
)
COMMENT 'Hecho: premios por jugador, premio, temporada, liga y nota'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_award';

-- ---------------------------------------------------------------------
-- Hecho: selecciones al Juego de las Estrellas por jugador, temporada y partido
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_allstar;

CREATE EXTERNAL TABLE lahman_dw.fact_allstar (
  playerid     STRING,
  yearid       INT,
  gamenum      INT,
  gameid       STRING,
  teamid       STRING,
  lgid         STRING,
  gp           INT,
  startingpos  STRING
)
COMMENT 'Hecho: selecciones al Juego de las Estrellas por jugador, temporada y partido'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_allstar';

-- ---------------------------------------------------------------------
-- Hecho: votaciones al Salón de la Fama (solo jugadores) por jugador, año y comité
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lahman_dw.fact_hall_of_fame;

CREATE EXTERNAL TABLE lahman_dw.fact_hall_of_fame (
  playerid  STRING,
  yearid    INT,
  votedby   STRING,
  ballots   INT,
  needed    INT,
  votes     INT,
  vote_pct  DOUBLE,
  inducted  BOOLEAN
)
COMMENT 'Hecho: votaciones al Salon de la Fama (solo jugadores) por jugador, ano y comite'
STORED AS PARQUET
LOCATION '/datalake/mdl/lahman/fact_hall_of_fame';

-- =====================================================================
-- Verificación
-- =====================================================================

SHOW TABLES IN lahman_dw;

-- Cantidad de filas por tabla, en una sola consulta. Valores esperados:
--   dim_player            21.227
--   dim_team               3.105
--   dim_park                 345
--   fact_team_season       3.105
--   fact_home_game         3.303
--   fact_salary           26.428
--   fact_appearance      117.055
--   fact_batting         117.141
--   fact_pitching         53.359
--   fact_award            12.666
--   fact_allstar           5.736
--   fact_hall_of_fame      5.769
SELECT tabla, filas FROM (
  SELECT 'dim_player' AS tabla, COUNT(*) AS filas FROM lahman_dw.dim_player
  UNION ALL SELECT 'dim_team' AS tabla, COUNT(*) AS filas FROM lahman_dw.dim_team
  UNION ALL SELECT 'dim_park' AS tabla, COUNT(*) AS filas FROM lahman_dw.dim_park
  UNION ALL SELECT 'fact_team_season' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_team_season
  UNION ALL SELECT 'fact_home_game' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_home_game
  UNION ALL SELECT 'fact_salary' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_salary
  UNION ALL SELECT 'fact_appearance' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_appearance
  UNION ALL SELECT 'fact_batting' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_batting
  UNION ALL SELECT 'fact_pitching' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_pitching
  UNION ALL SELECT 'fact_award' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_award
  UNION ALL SELECT 'fact_allstar' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_allstar
  UNION ALL SELECT 'fact_hall_of_fame' AS tabla, COUNT(*) AS filas FROM lahman_dw.fact_hall_of_fame
) conteos;

-- Tipo de tabla y ubicación (debe decir EXTERNAL_TABLE y la ruta de mdl)
DESCRIBE FORMATTED lahman_dw.dim_player;

-- Prueba del diagrama estrella: los 10 salarios más altos, con jugador y equipo
SELECT p.namefirst, p.namelast, s.yearid, t.name AS equipo, s.salary
FROM lahman_dw.fact_salary s
JOIN lahman_dw.dim_player p ON s.playerid = p.playerid
JOIN lahman_dw.dim_team t ON s.yearid = t.yearid AND s.teamid = t.teamid
ORDER BY s.salary DESC
LIMIT 10;
