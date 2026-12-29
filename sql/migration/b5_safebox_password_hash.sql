-- ---------------------------------------------------------------------------
-- B5 ([G-11] Teil 2, [R2-02]): Lager-Passwort gehasht, Fehlversuchssperre ueber alle Kerne
-- Stand: 30.12.2026 (Branch ki), siehe Documents/DONE.md "[R2-02]/[G-11]", db.md Abschnitt 4
--
-- 1. player.safebox.password von varchar(6) auf varchar(128): db speichert das
--    Lager-/Item-Mall-Passwort als HMAC-SHA-256 ("sb1$...", 110 Zeichen) statt im
--    Klartext. Vorhandene Klartext-Passwoerter bleiben zunaechst stehen und werden
--    von db beim naechsten richtigen Eingeben (Oeffnen, Item-Mall, Aendern) durch den
--    Hash ersetzt ("lazy upgrade"; SQL allein kann nicht hashen, der Schluessel
--    SAFEBOX_PASSWORD_PEPPER steht nur in db.txt). Leer = Standardpasswort 000000
--    (unveraendert).
-- 2. Neue Tabelle player.secret_lock: laufende Sperren (Lager-Passwort, Loeschcode)
--    ueberstehen einen Neustart von db.
--
-- Nur fuer BESTEHENDE Datenbanken (neue Installationen: sql/player.sql).
-- Mehrfach ausfuehrbar. Server vorher stoppen (empfohlen; die Aenderung der Spalte
-- ist klein, die neuen Programme db UND game gehoeren zusammen eingespielt).
-- Vorher Backup, z. B.:
--   mariadb-dump --single-transaction --databases player > backup_player_vor_b5.sql
-- Ausfuehren: mariadb -u <admin-benutzer> -p < b5_safebox_password_hash.sql
--
-- Zurueck zu alten Programmen: alte Programme vergleichen den Hash als Klartext -
-- jedes schon umgestellte Lager waere nicht mehr zu oeffnen. Dann vorher
--   UPDATE player.safebox SET password='' WHERE LENGTH(password) > 6;
-- (Passwort zurueck auf 000000) und den Spielern Bescheid geben.
--
-- Wie viele Klartext-Passwoerter noch da sind (ohne sie anzuzeigen):
--   SELECT COUNT(*) FROM player.safebox WHERE password <> '' AND LENGTH(password) <= 6;
--
-- Erprobt: MariaDB 10.11 auf der Testdatenbank (tests/suites/secret, DONE B5).
-- ---------------------------------------------------------------------------

ALTER TABLE `player`.`safebox`
  MODIFY `password` varchar(128) NOT NULL DEFAULT '';

CREATE TABLE IF NOT EXISTS `player`.`secret_lock` (
  `account_id` int(10) unsigned NOT NULL,
  `secret` tinyint(3) unsigned NOT NULL COMMENT '0 = Lager-/Mall-Passwort, 1 = Loeschcode',
  `locked_until` datetime NOT NULL,
  PRIMARY KEY (`account_id`, `secret`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- [R2-07] Eintrag als eingespielt (player.schema_migration); die db startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `player`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `player`.`schema_migration` (`name`) VALUES ('b5_safebox_password_hash');
