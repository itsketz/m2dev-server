-- ---------------------------------------------------------------------------
-- [R2-07]/[G-12]: bereits eingespielte Migrationen erkennen und eintragen
-- Stand: 31.12.2026 (Branch ki, + b5, + g11c), Uebersicht: README.md in diesem Ordner
--
-- Seit [R2-07] starten db bzw. Auth nur, wenn jede Pflicht-Migration in
-- player.schema_migration bzw. account.schema_migration eingetragen ist. Wer eine
-- Migration vorher eingespielt hat (oder ein neueres sql/*.sql importiert hat),
-- hat noch keinen Eintrag. Dieses Skript prueft ueber information_schema, ob das
-- ERGEBNIS einer Migration in der Datenbank vorhanden ist, und traegt nur dann
-- ihren Namen ein. Es aendert sonst nichts an Tabellen oder Daten.
--
-- Ausnahme f16_inventory_4pages: verschiebt nur Daten und ist am Schema nicht
-- erkennbar. Dieses Skript traegt f16 NIE ein - das macht nur
-- f16_inventory_4pages.sql selbst (bzw. player.sql bei Neuinstallationen).
--
-- Voraussetzung: die Datenbanken player und account. Admin-Benutzer verwenden
-- (information_schema zeigt nur Objekte, auf die der Benutzer Rechte hat).
-- Mehrfach ausfuehrbar. Ausfuehren:
--   mariadb -u <admin-benutzer> -p < register_existing.sql
-- Die Ausgabe zeigt je Pflicht-Migration "eingetragen" oder "FEHLT".
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `player`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE IF NOT EXISTS `account`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- ===== Datenbank account ====================================================

-- f05a: account.password fasst Argon2id-Strings (>= 127 Zeichen)
INSERT IGNORE INTO `account`.`schema_migration` (`name`)
SELECT 'f05a_account_password_argon2id' FROM DUAL WHERE EXISTS (
  SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'account' AND TABLE_NAME = 'account'
     AND COLUMN_NAME = 'password' AND CHARACTER_MAXIMUM_LENGTH >= 127);

-- f05b: E-Mail NULL-faehig und eindeutig, beide neuen Tabellen vorhanden
INSERT IGNORE INTO `account`.`schema_migration` (`name`)
SELECT 'f05b_account_registration' FROM DUAL WHERE
  (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'account'
      AND TABLE_NAME IN ('account_mail_queue', 'account_verification')) = 2
  AND EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'account'
      AND TABLE_NAME = 'account' AND COLUMN_NAME = 'email' AND IS_NULLABLE = 'YES')
  AND EXISTS (SELECT 1 FROM information_schema.STATISTICS s WHERE s.TABLE_SCHEMA = 'account'
      AND s.TABLE_NAME = 'account' AND s.COLUMN_NAME = 'email' AND s.NON_UNIQUE = 0 AND s.SEQ_IN_INDEX = 1
      AND (SELECT COUNT(*) FROM information_schema.STATISTICS t WHERE t.TABLE_SCHEMA = s.TABLE_SCHEMA
           AND t.TABLE_NAME = s.TABLE_NAME AND t.INDEX_NAME = s.INDEX_NAME) = 1);

-- g11c: Spalte account.delete_code_hash fasst Hashes (>= 110 Zeichen)
INSERT IGNORE INTO `account`.`schema_migration` (`name`)
SELECT 'g11c_delete_code_hash' FROM DUAL WHERE
  EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'account' AND TABLE_NAME = 'account'
      AND COLUMN_NAME = 'delete_code_hash' AND CHARACTER_MAXIMUM_LENGTH >= 110);

-- ===== Datenbank player =====================================================

-- 2b16: Tabelle highscore mit Schluessel (board, pid)
INSERT IGNORE INTO `player`.`schema_migration` (`name`)
SELECT '2b16_highscore' FROM DUAL WHERE
  (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = 'player'
      AND TABLE_NAME = 'highscore' AND INDEX_NAME = 'PRIMARY' AND COLUMN_NAME IN ('board', 'pid')) = 2;

-- f07b: player.exp (und, falls vorhanden, player_deleted.exp) vorzeichenlos
INSERT IGNORE INTO `player`.`schema_migration` (`name`)
SELECT 'f07b_player_exp_unsigned' FROM DUAL WHERE
  EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'player' AND TABLE_NAME = 'player'
      AND COLUMN_NAME = 'exp' AND COLUMN_TYPE LIKE '%unsigned%')
  AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'player'
      AND TABLE_NAME = 'player_deleted' AND COLUMN_NAME = 'exp' AND COLUMN_TYPE NOT LIKE '%unsigned%');

-- f12a: alle vier Namensspalten der Proto-Spiegel mit mindestens 64 Zeichen
INSERT IGNORE INTO `player`.`schema_migration` (`name`)
SELECT 'f12a_proto_namen_64' FROM DUAL WHERE
  (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'player'
      AND TABLE_NAME IN ('item_proto', 'mob_proto') AND COLUMN_NAME IN ('name', 'locale_name')
      AND CHARACTER_MAXIMUM_LENGTH >= 64) = 4;

-- f15: player.won (und, falls vorhanden, player_deleted.won)
INSERT IGNORE INTO `player`.`schema_migration` (`name`)
SELECT 'f15_won' FROM DUAL WHERE
  EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'player' AND TABLE_NAME = 'player'
      AND COLUMN_NAME = 'won')
  AND (NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'player'
          AND TABLE_NAME = 'player_deleted')
       OR EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'player'
          AND TABLE_NAME = 'player_deleted' AND COLUMN_NAME = 'won'));

-- g16: player_deleted vorhanden, ohne PRIMARY KEY, mit allen Spalten von player
INSERT IGNORE INTO `player`.`schema_migration` (`name`)
SELECT 'g16_player_deleted' FROM DUAL WHERE
  EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'player' AND TABLE_NAME = 'player_deleted')
  AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = 'player'
      AND TABLE_NAME = 'player_deleted' AND INDEX_NAME = 'PRIMARY')
  AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS p WHERE p.TABLE_SCHEMA = 'player'
      AND p.TABLE_NAME = 'player' AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS d
          WHERE d.TABLE_SCHEMA = 'player' AND d.TABLE_NAME = 'player_deleted' AND d.COLUMN_NAME = p.COLUMN_NAME));

-- b5: safebox.password fasst Hashes (>= 110 Zeichen), Tabelle secret_lock vorhanden
INSERT IGNORE INTO `player`.`schema_migration` (`name`)
SELECT 'b5_safebox_password_hash' FROM DUAL WHERE
  EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'player' AND TABLE_NAME = 'safebox'
      AND COLUMN_NAME = 'password' AND CHARACTER_MAXIMUM_LENGTH >= 110)
  AND EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = 'player' AND TABLE_NAME = 'secret_lock');

-- ===== Ergebnis =============================================================

SELECT m.`datenbank`, m.`migration`,
       IF(s.`name` IS NULL, CONCAT('FEHLT -> ', m.`migration`, '.sql ausfuehren'), 'eingetragen') AS `stand`
  FROM (SELECT 'account' AS `datenbank`, 'f05a_account_password_argon2id' AS `migration`
        UNION ALL SELECT 'account', 'f05b_account_registration'
        UNION ALL SELECT 'account', 'g11c_delete_code_hash'
        UNION ALL SELECT 'player', '2b16_highscore'
        UNION ALL SELECT 'player', 'f07b_player_exp_unsigned'
        UNION ALL SELECT 'player', 'f12a_proto_namen_64'
        UNION ALL SELECT 'player', 'g16_player_deleted'
        UNION ALL SELECT 'player', 'f15_won'
        UNION ALL SELECT 'player', 'f16_inventory_4pages'
        UNION ALL SELECT 'player', 'b5_safebox_password_hash') m
  LEFT JOIN (SELECT 'account' AS `datenbank`, `name` COLLATE latin1_swedish_ci AS `name` FROM `account`.`schema_migration`
             UNION ALL SELECT 'player', `name` FROM `player`.`schema_migration`) s
    ON s.`datenbank` = m.`datenbank` AND s.`name` = m.`migration`;
