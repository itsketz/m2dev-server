-- ---------------------------------------------------------------------------
-- [G-11] Teil 3: Charakter-Loeschcode gehasht (account.delete_code_hash)
-- Stand: 31.12.2026 (Branch ki), siehe Documents/DONE.md "[G-11] Teil 3", db.md Abschnitt 4b
--
-- Neue Spalte account.delete_code_hash varchar(128) ascii_bin NULL:
--   "dc1$<Schluessel-ID>$<Salz>$<MAC>" (HMAC-SHA-256 mit DELETE_CODE_PEPPER, 110 Zeichen).
-- Registrierung (Client/Auth, Website), pwhash --sql/--reset-delete-code und das
-- Zuruecksetzen auf der Website schreiben NUR noch diese Spalte (social_id = '').
--
-- Altbestand: vorhandene Klartext-Codes in social_id (letzte 7 Ziffern) gelten
-- weiter. db ersetzt sie beim ersten richtigen Loeschen durch den Hash und leert
-- social_id ("lazy upgrade"). Eine Umstellung in SQL ist NICHT moeglich: der
-- Schluessel DELETE_CODE_PEPPER steht nur in db.txt / game.txt / Website-Konfiguration,
-- nie in der Datenbank. Wer nie loescht, behaelt den Klartext - Stand ohne Werte:
--   SELECT COUNT(*) FROM account.account WHERE delete_code_hash IS NULL AND LENGTH(social_id) >= 7;
-- Spieler mit Klartext-Code koennen ihn auf der Website zuruecksetzen (danach nur Hash).
--
-- Nur fuer BESTEHENDE Datenbanken (neue Installationen: sql/account.sql).
-- Mehrfach ausfuehrbar. Server vorher stoppen; danach neue db, game (alle Kerne + Auth)
-- und pwhash zusammen einspielen. Vorher Backup, z. B.:
--   mariadb-dump --single-transaction --databases account > backup_account_vor_g11c.sql
-- Ausfuehren: mariadb -u <admin-benutzer> -p < g11c_delete_code_hash.sql
--
-- Zurueck zu alten Programmen: alte Programme kennen die Spalte nicht und vergleichen
-- social_id - umgestellte Konten (social_id leer) koennten dann keine Charaktere mehr
-- loeschen. Die Spalte selbst stoert alte Programme nicht.
-- ---------------------------------------------------------------------------

ALTER TABLE `account`.`account`
  ADD COLUMN IF NOT EXISTS `delete_code_hash` varchar(128) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL AFTER `social_id`;

-- [R2-07] Eintrag als eingespielt (account.schema_migration); die Auth startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `account`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `account`.`schema_migration` (`name`) VALUES ('g11c_delete_code_hash');
