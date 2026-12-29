-- ---------------------------------------------------------------------------
-- F-15: Won als zweite Geldboerse je Charakter (Spalte player.won)
-- Stand: 27.12.2026 (Branch ki), siehe Documents/TODO.md [F-15], DONE [F-15]
--
-- Hintergrund: Won ist eine eigene Geldboerse neben Yang (kein Gegenstand).
-- Umtausch beim Lagerverwalter: 100.000.000 Yang <-> 1 Won (beide Richtungen),
-- Won-Preise im Privatladen und Won im Handelsfenster. Bestand 0 .. 999.999
-- (WON_MAX in src/common/length.h); die Spalte ist vorzeichenlos.
-- Die Archivtabelle player_deleted ([G-16]) bekommt dieselbe Spalte, db
-- kopiert sie beim Loeschen mit (c_szPlayerArchiveColumns).
--
-- Nur fuer BESTEHENDE Datenbanken (neue Installationen: sql/player.sql).
-- Mehrfach ausfuehrbar. VOR dem Start der neuen db/game-Programme ausfuehren:
-- die neue db liest und schreibt player.won; ohne die Spalte schlagen Laden
-- und Speichern jedes Charakters fehl. Die alten Programme stoert die Spalte
-- nicht (Standardwert 0).
-- Vorher Backup, z. B.:
--   mariadb-dump --single-transaction --databases player > backup_player_vor_f15.sql
-- Ausfuehren: mariadb -u <admin-benutzer> -p < f15_won.sql
--
-- Erprobt: MariaDB 10.11 auf der Testdatenbank (DONE [F-15]).
-- ---------------------------------------------------------------------------

ALTER TABLE `player`.`player`
  ADD COLUMN IF NOT EXISTS `won` int(10) unsigned NOT NULL DEFAULT 0;

-- Archivtabelle ([G-16], migration/g16_player_deleted.sql) - nur falls vorhanden.
-- (Fehlt sie, zuerst g16_player_deleted.sql ausfuehren: CREATE ... LIKE player
-- uebernimmt dann won bereits; diese Anweisung ist danach ohne Wirkung.)
SET @f15_has_deleted := (SELECT COUNT(*) FROM information_schema.TABLES
  WHERE TABLE_SCHEMA = 'player' AND TABLE_NAME = 'player_deleted');
SET @f15_sql := IF(@f15_has_deleted > 0,
  'ALTER TABLE `player`.`player_deleted` ADD COLUMN IF NOT EXISTS `won` int(10) unsigned NOT NULL DEFAULT 0',
  'DO 0');
PREPARE f15_stmt FROM @f15_sql;
EXECUTE f15_stmt;
DEALLOCATE PREPARE f15_stmt;

-- Kontrolle: beide Zeilen muessen "won" zeigen (player_deleted nur, wenn vorhanden)
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, COLUMN_DEFAULT FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = 'player' AND TABLE_NAME IN ('player', 'player_deleted') AND COLUMN_NAME = 'won';

-- [R2-07] Eintrag als eingespielt (player.schema_migration); die db startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `player`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `player`.`schema_migration` (`name`) VALUES ('f15_won');
