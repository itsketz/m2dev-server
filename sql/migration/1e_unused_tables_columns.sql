-- ---------------------------------------------------------------------------
-- Migration 1e: ungenutzte Tabellen und Spalten entfernen
-- Stand: 12.12.2026 (Branch ki), siehe Documents/TODO.md [1e-01]/[1e-02]
--
-- Nur fuer BESTEHENDE Datenbanken. Neue Installationen nutzen die bereits
-- bereinigten Dateien account.sql, common.sql, log.sql, player.sql.
--
-- VOR DEM AUSFUEHREN EIN VOLLSTAENDIGES BACKUP ANLEGEN, z. B.:
--   mysqldump --single-transaction --routines --databases account common log player > backup_vor_1e.sql
-- Die entfernten Tabellen/Spalten werden vom Server (db/game) und den Quests
-- nicht gelesen oder geschrieben. Externe Werkzeuge (Homepage, Adminpanel,
-- eigene Skripte) koennen sie trotzdem nutzen - das vorher pruefen.
--
-- Voraussetzung: MariaDB 10.0+ (DROP COLUMN IF EXISTS).
-- Ausfuehren: mariadb -u <benutzer> -p < 1e_unused_tables_columns.sql
-- ---------------------------------------------------------------------------

-- log: Protokolltabellen ohne Schreiber im Code
DROP TABLE IF EXISTS `log`.`hack_crc_log`;
DROP TABLE IF EXISTS `log`.`hackshield_log`;
DROP TABLE IF EXISTS `log`.`pcbang_loginlog`;
DROP TABLE IF EXISTS `log`.`playercount`;

-- player: Tabellen ohne Zugriff im Code
DROP TABLE IF EXISTS `player`.`guild_war`;              -- Gildenkriege laufen ueber guild_war_reservation/guild_war_bet
DROP TABLE IF EXISTS `player`.`monarch`;
DROP TABLE IF EXISTS `player`.`monarch_candidacy`;
DROP TABLE IF EXISTS `player`.`monarch_election`;
DROP TABLE IF EXISTS `player`.`object_proto_original`;  -- Kopie von object_proto, nie geladen
DROP TABLE IF EXISTS `player`.`pcbang_ip`;
-- player.player_deleted wird NICHT entfernt: db archiviert dort geloeschte Charaktere ([G-16],
-- g16_player_deleted.sql); ohne die Tabelle laesst sich kein Charakter loeschen.
DROP TABLE IF EXISTS `player`.`sms_pool`;

-- player: Spalten jenseits von ITEM_SOCKET_MAX_NUM (= 3) bzw. ohne Lese-/Schreibzugriff
ALTER TABLE `player`.`item`
  DROP COLUMN IF EXISTS `socket3`,
  DROP COLUMN IF EXISTS `socket4`,
  DROP COLUMN IF EXISTS `socket5`;

ALTER TABLE `player`.`item_proto`
  DROP COLUMN IF EXISTS `refine_set2`,
  DROP COLUMN IF EXISTS `socket3`,
  DROP COLUMN IF EXISTS `socket4`,
  DROP COLUMN IF EXISTS `socket5`;

ALTER TABLE `player`.`mob_proto`
  DROP COLUMN IF EXISTS `mount_capacity`;

ALTER TABLE `player`.`skill_proto`
  DROP COLUMN IF EXISTS `szAttackGradePoly`;

-- ---------------------------------------------------------------------------
-- OPTIONAL (bewusst auskommentiert): altes Bezahlmodell nach Spielzeit.
-- Der Server nutzt diese Tabellen nicht. Nur entfernen, wenn sicher ist, dass
-- keine Homepage/kein Adminpanel sie liest (Spielzeit steht in player.playtime,
-- letzte Anmeldung in player.last_play).
-- ---------------------------------------------------------------------------
-- DROP TABLE IF EXISTS `account`.`gametime`;
-- DROP TABLE IF EXISTS `account`.`gametimeip`;
-- DROP TABLE IF EXISTS `account`.`gametimelog`;
