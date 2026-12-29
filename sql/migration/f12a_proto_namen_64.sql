-- ---------------------------------------------------------------------------
-- F-12a Nachtrag [2b-12]: Namensspalten der Proto-Spiegel auf 64 Zeichen
-- Stand: 22.12.2026 (Branch ki), siehe Documents/TODO.md [2b-12], [3d-08]
--
-- Hintergrund: db spiegelt beim Start item_proto.txt/mob_proto.txt in die
-- Tabellen player.item_proto/player.mob_proto (nur fuer externe Werkzeuge,
-- das Spiel liest diese Tabellen nicht). Die Namen in den Protos duerfen
-- 64 Zeichen lang sein (CHARACTER_NAME_MAX_LEN / ITEM_NAME_MAX_LEN), die
-- Spalten hatten nur 24. Mit sql_mode=NO_ENGINE_SUBSTITUTION wurden 14 Namen
-- still abgeschnitten, im Strict-Modus wurde die ganze Zeile verworfen.
-- Neue Installationen brauchen dieses Skript nicht: sql/player.sql legt die
-- Spalten bereits mit 64 an.
--
-- REIHENFOLGE:
--   1. Server beenden (alle Kerne, Auth, db).
--   2. Backup, z. B.:
--        mariadb-dump --single-transaction --databases player > backup_player_vor_f12a.sql
--   3. Dieses Skript ausfuehren:
--        mariadb -u <admin-benutzer> -p < f12a_proto_namen_64.sql
--   4. Server starten - db schreibt beim Start alle Proto-Zeilen neu.
-- Dauer: Sekunden (rund 1.400 bzw. 5.900 Zeilen). Datenverlust: keiner
-- (nur Verlaengerung; Zeichensatz und Vorgabewerte bleiben gleich).
--
-- Erprobt: MariaDB 10.11 - auf einer Kopie der Testdatenbank, danach db im
-- Strict-Modus und mit NO_ENGINE_SUBSTITUTION ohne Fehler (DONE Nachtrag F-12a).
-- ---------------------------------------------------------------------------

ALTER TABLE `player`.`mob_proto`
  MODIFY `name` varchar(64) NOT NULL DEFAULT 'Noname',
  MODIFY `locale_name` varbinary(64) NOT NULL DEFAULT 'Noname                  ';

ALTER TABLE `player`.`item_proto`
  MODIFY `name` varbinary(64) NOT NULL DEFAULT 'Noname',
  MODIFY `locale_name` varbinary(64) NOT NULL DEFAULT 'Noname';

-- [R2-07] Eintrag als eingespielt (player.schema_migration); die db startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `player`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `player`.`schema_migration` (`name`) VALUES ('f12a_proto_namen_64');
