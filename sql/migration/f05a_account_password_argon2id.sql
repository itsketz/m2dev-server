-- ---------------------------------------------------------------------------
-- F-05a: Spalte account.password fuer Argon2id-Hashes verbreitern
-- Stand: 25.12.2026 (Branch ki), siehe Documents/TODO.md [F-05], DONE [F-05a],
-- Documents/db.md Abschnitt 4
--
-- Hintergrund: Die Auth (game ab [F-05a]) prueft Passwoerter selbst (libsodium,
-- Argon2id) statt ueber MySQL-PASSWORD() und stellt alte Hashes ("*" + 40 Hex)
-- beim ersten erfolgreichen Login auf Argon2id um. Ein Argon2id-String ist mit
-- den Standardwerten 97 Zeichen lang, libsodium erlaubt bis 127; die Spalte war
-- varchar(45). Neu: varchar(255), Zeichensatz ascii (wie bisher die Tabelle),
-- Sortierung ascii_bin (Hash-Vergleich in "WHERE password=..." beim Umstellen
-- unterscheidet Gross-/Kleinschreibung - Base64 im Argon2id-String).
-- Bestehende Werte bleiben unveraendert gueltig (alte Hashes, leere Felder).
--
-- Ohne dieses Skript laufen Logins mit den neuen Programmen weiter, aber kein
-- Hash wird umgestellt (die Auth prueft die Spaltenbreite beim Start und meldet
-- "AUTH_PASSWORD: account.password is too narrow ..." in syserr).
-- Neue Installationen brauchen das Skript nicht: sql/account.sql legt die
-- Spalte bereits so an.
--
-- Mehrfach ausfuehrbar (idempotent): MODIFY setzt immer denselben Endzustand.
--
-- REIHENFOLGE:
--   1. Backup, z. B.:
--        mariadb-dump --single-transaction --databases account > backup_account_vor_f05a.sql
--   2. Dieses Skript ausfuehren (bei laufendem Server moeglich, die Tabelle ist klein;
--      sicherer bei beendeter Auth):
--        mariadb -u <admin-benutzer> -p < f05a_account_password_argon2id.sql
--   3. Neue Server-Programme (game ab [F-05a]) einspielen und starten.
--   4. Kontrolle nach den ersten Logins (zeigt nur Anzahlen, keine Hashes):
--        SELECT LEFT(password, 10) AS format, COUNT(*) FROM account.account GROUP BY 1;
--      "$argon2id$" = umgestellt, "*..." = Altformat (Konto noch nicht eingeloggt).
-- Dauer: Sekunden. Datenverlust: keiner.
--
-- Erprobt: MariaDB 10.11 auf der Testdatenbank (DONE [F-05a]).
-- ---------------------------------------------------------------------------

ALTER TABLE `account`.`account`
  MODIFY `password` varchar(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '';

-- [R2-07] Eintrag als eingespielt (account.schema_migration); die Auth startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `account`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `account`.`schema_migration` (`name`) VALUES ('f05a_account_password_argon2id');
