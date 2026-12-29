-- ---------------------------------------------------------------------------
-- F-05b: Registrierung im Client - E-Mail eindeutig, Bestaetigungs-Tabellen
-- Stand: 26.12.2026 (Branch ki), siehe Documents/TODO.md [F-05b]/[W-01],
-- Documents/db.md Abschnitt 4a (Vertrag Server <-> Website/Mailer),
-- Documents/STRUKTUR.md Kap. 4.15
--
-- Was das Skript aendert (Datenbank `account`):
--   1. account.email: varchar(64) NOT NULL DEFAULT ''  ->  varchar(64) NULL DEFAULT NULL
--      (Zeichensatz ascii, Sortierung ascii_general_ci = Gross-/Kleinschreibung egal)
--      und eindeutiger Index `email`. NULL = keine Adresse (alte Konten).
--      Vorher werden bestehende Werte bereinigt, damit der Index angelegt werden kann:
--        a) leere Werte ('' oder nur Leerzeichen)  -> NULL
--        b) Leerzeichen am Rand entfernt, Kleinschreibung (Server und Website
--           speichern Adressen klein)
--        c) doppelte Adressen (ohne Ruecksicht auf Gross-/Kleinschreibung): das
--           Konto mit der kleinsten id behaelt die Adresse, bei allen anderen
--           wird sie NULL
--      Jeder unter b) und c) geaenderte Wert wird vorher in der neuen Tabelle
--      `account_email_f05b_backup` gesichert (id, login, alter Wert, Grund) - nichts
--      geht verloren. Leere Werte (a) werden nicht gesichert.
--   2. Neue Tabelle `account_mail_queue`   (Server schreibt: "Bestaetigungsmail senden")
--   3. Neue Tabelle `account_verification` (Website/Mailer schreibt: gehashte Tokens)
--   Spalte `status` bleibt varchar(8); neuer Wert 'UNCONF' = registriert, E-Mail noch
--   nicht bestaetigt (Login wird mit "UNCONF" abgelehnt). Bestehende Konten behalten
--   ihren Status ('OK' usw.) - niemand wird ausgesperrt.
--
-- Mehrfach ausfuehrbar (idempotent): MODIFY setzt denselben Endzustand, Bereinigung
-- findet beim zweiten Lauf nichts mehr, Index/Tabellen mit IF NOT EXISTS.
--
-- REIHENFOLGE:
--   1. Backup, z. B.:
--        mariadb-dump --single-transaction --databases account > backup_account_vor_f05b.sql
--   2. Voraussetzung: f05a_account_password_argon2id.sql wurde ausgefuehrt.
--   3. Dieses Skript ausfuehren (Auth vorher beenden empfohlen):
--        mariadb -u <admin-benutzer> -p < f05b_account_registration.sql
--   4. Kontrolle (am Ende des Skripts ausgegeben): Anzahl Adressen, NULL-Werte,
--      gesicherte Werte je Grund. Gesicherte Werte ansehen (nur Admin):
--        SELECT * FROM account.account_email_f05b_backup;
--   5. Neue Server-Programme (game ab [F-05b]) einspielen und starten.
-- Dauer: Sekunden. Datenverlust: keiner (geaenderte Adressen stehen in der Sicherung).
--
-- Erprobt: MariaDB 10.11 auf der Testdatenbank (DONE [F-05b]); benoetigt MariaDB
-- >= 10.0 (ADD UNIQUE KEY IF NOT EXISTS), Zielversion 12.3 LTS.
-- ---------------------------------------------------------------------------

USE `account`;

-- Sicherung geaenderter Adressen (bleibt nach der Migration stehen; darf geloescht
-- werden, wenn niemand die alten Werte mehr braucht)
CREATE TABLE IF NOT EXISTS `account_email_f05b_backup` (
  `id` int(11) NOT NULL,
  `login` varchar(30) NOT NULL,
  `old_email` varchar(64) NOT NULL,
  `reason` varchar(16) NOT NULL,
  `saved_at` datetime NOT NULL DEFAULT current_timestamp(),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=ascii COLLATE=ascii_general_ci;

-- 1. Spalte darf NULL sein
ALTER TABLE `account`
  MODIFY `email` varchar(64) CHARACTER SET ascii COLLATE ascii_general_ci NULL DEFAULT NULL;

-- 1a. leer -> NULL
UPDATE `account` SET `email` = NULL WHERE `email` IS NOT NULL AND TRIM(`email`) = '';

-- 1b. Rand-Leerzeichen / Grossbuchstaben (BINARY: exakter Vergleich trotz _ci)
INSERT INTO `account_email_f05b_backup` (`id`, `login`, `old_email`, `reason`)
  SELECT `id`, `login`, `email`, 'normalized' FROM `account`
  WHERE `email` IS NOT NULL AND BINARY `email` <> BINARY LOWER(TRIM(`email`));
UPDATE `account` SET `email` = LOWER(TRIM(`email`))
  WHERE `email` IS NOT NULL AND BINARY `email` <> BINARY LOWER(TRIM(`email`));

-- 1c. Doppelte: kleinste id behaelt die Adresse
INSERT INTO `account_email_f05b_backup` (`id`, `login`, `old_email`, `reason`)
  SELECT a.`id`, a.`login`, a.`email`, 'duplicate' FROM `account` a
  WHERE a.`email` IS NOT NULL
    AND EXISTS (SELECT 1 FROM `account` b WHERE b.`email` = a.`email` AND b.`id` < a.`id`);
UPDATE `account` a
  JOIN `account` b ON b.`email` = a.`email` AND b.`id` < a.`id`
  SET a.`email` = NULL;

-- 1d. eindeutiger Index (Gross-/Kleinschreibung egal durch ascii_general_ci)
ALTER TABLE `account` ADD UNIQUE KEY IF NOT EXISTS `email` (`email`);

-- 2. Mail-Warteschlange: der Server legt je Registrierung eine Zeile type='verify'
--    an; der Mailer der Website (Schritt [W-01]) verschickt sie. Kein Token hier.
CREATE TABLE IF NOT EXISTS `account_mail_queue` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_id` int(11) NOT NULL,
  `type` varchar(16) NOT NULL DEFAULT 'verify',
  `email` varchar(64) NOT NULL,
  `language` varchar(7) NOT NULL DEFAULT 'en',
  `status` enum('pending','sending','sent','failed','cancelled') NOT NULL DEFAULT 'pending',
  `attempts` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `locked_at` datetime DEFAULT NULL,
  `sent_at` datetime DEFAULT NULL,
  `last_error` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status_id` (`status`, `id`),
  KEY `account_id` (`account_id`),
  CONSTRAINT `fk_mail_queue_account` FOREIGN KEY (`account_id`) REFERENCES `account` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=ascii COLLATE=ascii_general_ci;

-- 3. Bestaetigungs-Tokens: nur der SHA-256-Hash (64 Hex, klein) des Tokens; der
--    Klartext-Token steht ausschliesslich in der Mail (Link).
CREATE TABLE IF NOT EXISTS `account_verification` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_id` int(11) NOT NULL,
  `purpose` varchar(16) NOT NULL DEFAULT 'register',
  `token_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `token_hash` (`token_hash`),
  KEY `account_id` (`account_id`),
  CONSTRAINT `fk_verification_account` FOREIGN KEY (`account_id`) REFERENCES `account` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=ascii COLLATE=ascii_general_ci;

-- [R2-07] Eintrag als eingespielt (account.schema_migration); die Auth startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `account`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `account`.`schema_migration` (`name`) VALUES ('f05b_account_registration');

-- Kontrolle (nur Anzahlen)
SELECT COUNT(*) AS konten, COUNT(`email`) AS mit_email, SUM(`email` IS NULL) AS ohne_email,
       SUM(`status` = 'UNCONF') AS unbestaetigt FROM `account`;
SELECT `reason`, COUNT(*) AS gesichert FROM `account_email_f05b_backup` GROUP BY `reason`;
