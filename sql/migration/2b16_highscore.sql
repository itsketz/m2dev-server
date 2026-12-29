-- ---------------------------------------------------------------------------
-- [2b-16]: Tabelle player.highscore anlegen (fehlte in sql/player.sql)
-- Stand: 24.12.2026 (Branch ki), siehe Documents/TODO.md [2b-16]
--
-- Hintergrund: highscore.register/highscore.show (Quest-Funktionen) und die
-- Angel-Event-Bestenliste (fishing.cpp -> db QUERY_HIGHSCORE_REGISTER, nur
-- bei Ereignis-Flag "fishevent" > 0) lesen und schreiben player.highscore.
-- Die Tabelle fehlte; jede dieser Abfragen endete mit
-- "Table 'player.highscore' doesn't exist" (syserr).
-- Spalten laut Code: board = Tafelname (TPacketGDHighscore.szBoard[21],
-- also max. 20 Zeichen), pid = player.id, value = Wert (int, mit %d
-- geschrieben). REPLACE INTO highscore VALUES(board, pid, value) ersetzt
-- nur mit dem Schluessel (board, pid) - daher PRIMARY KEY (board, pid).
-- Neue Installationen brauchen dieses Skript nicht: sql/player.sql legt die
-- Tabelle bereits an.
--
-- Das Skript aendert keine vorhandenen Daten (CREATE TABLE IF NOT EXISTS)
-- und darf bei laufendem Server ausgefuehrt werden; mehrfaches Ausfuehren
-- schadet nicht.
--   mariadb -u <admin-benutzer> -p < 2b16_highscore.sql
--
-- Erprobt (24.12.2026): MariaDB 10.11 - Test-DB ohne Tabelle, Skript
-- bei laufendem Server zweimal ausgefuehrt, danach highscore.register/show per
-- Test-Quest und der db-Pfad der Angel-Event-Bestenliste: Zeilen geschrieben,
-- Bestwert-Regel (hoeher/niedriger) eingehalten, kein Eintrag in syserr.
-- ---------------------------------------------------------------------------

USE player;

CREATE TABLE IF NOT EXISTS `highscore` (
  `board` varchar(20) NOT NULL DEFAULT '',
  `pid` int(10) unsigned NOT NULL DEFAULT 0,
  `value` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`board`,`pid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- [R2-07] Eintrag als eingespielt (player.schema_migration); die db startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `player`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `player`.`schema_migration` (`name`) VALUES ('2b16_highscore');
