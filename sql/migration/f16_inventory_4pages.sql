-- ---------------------------------------------------------------------------
-- F-16: Inventar mit 4 Seiten (180 statt 90 Felder)
-- Stand: 27.12.2026 (Branch ki), siehe Documents/TODO.md [F-16], DONE [F-16]
--
-- Hintergrund: INVENTORY_MAX_NUM 90 -> 180 (4 Seiten x 45). Die Feldnummern hinter
-- dem Inventar leiten sich davon ab (src/common/length.h, Client GameType.h):
--
--   Feld            vorher      jetzt
--   Inventar        0..89       0..179
--   Ausruestung     90..121     180..211   (DB: window EQUIPMENT, pos = WEAR-Index -> unveraendert)
--   Drachenstein    122..133    212..223   (DB: window EQUIPMENT, pos = WEAR-Index -> unveraendert)
--   Reserve DS      134..151    entfaellt  (nie benutzt; alle Felder bleiben < 255)
--   Guertel         152..167    224..239   (DB: window INVENTORY, pos = Feld -> wird verschoben)
--
-- Diese Migration verschiebt deshalb nur
--   1. Gegenstaende im Guertel-Inventar: item.window='INVENTORY', pos 152..167 -> pos + 72,
--   2. Schnellleisten-Eintraege, die auf ein Guertelfeld zeigen (player.quickslot, 36 x
--      {type, pos}; type 1 = Gegenstand): pos 152..167 -> pos + 72,
-- und traegt sich in die neue Tabelle schema_migration ein. Die neue db startet nur,
-- wenn dieser Eintrag vorhanden ist (CClientManager::CheckSchemaMigrations).
-- Inventar (0..89) und angelegte Gegenstaende bleiben, wo sie sind; Seiten 3 und 4 sind leer.
-- Geloeschte Charaktere (player_deleted, [G-16]) haben keine Gegenstaende mehr in item.
--
-- Nur fuer BESTEHENDE Datenbanken (neue Installationen: sql/player.sql enthaelt
-- die Tabelle samt Eintrag und die Beispiel-Gegenstaende schon an den neuen Feldern).
-- Mehrfach ausfuehrbar: ist der Eintrag in schema_migration schon da, aendert sie nichts.
--
-- WICHTIG - Reihenfolge:
--   1. Spielserver (alle Kerne, auth, db) mit den ALTEN Programmen beenden.
--   2. Backup, z. B.:
--        mariadb-dump --single-transaction --databases player > backup_player_vor_f16.sql
--   3. Ausfuehren: mariadb -u <admin-benutzer> -p < f16_inventory_4pages.sql
--   4. Erst danach die NEUEN Programme db + game (zusammen) starten; Client (Metin2.exe
--      und Packs) nur zusammen mit dem neuen Server verteilen.
-- NICHT ausfuehren, nachdem neue Programme schon ohne Migration gelaufen sind (sie starten
-- ohne den Eintrag gar nicht - die Sperre in der db verhindert genau diesen Fall).
--
-- Erprobt: MariaDB 10.11 auf einer Kopie und auf der Testdatenbank (DONE [F-16]).
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `player`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Vorher: was wird verschoben? (nur Anzeige)
SELECT 'vorher' AS f16, COUNT(*) AS guertel_items FROM `player`.`item`
  WHERE `window` = 'INVENTORY' AND `pos` BETWEEN 152 AND 167;
-- Muss 0 sein (Reserve-Felder und alte Ausruestungsfelder als INVENTORY gibt es nicht);
-- sonst landen sie nach der Umstellung auf Inventarseite 3/4 (Feld 90..151) - kein Verlust.
SELECT 'hinweis' AS f16, COUNT(*) AS inventory_pos_90_151 FROM `player`.`item`
  WHERE `window` = 'INVENTORY' AND `pos` BETWEEN 90 AND 151;

START TRANSACTION;

SET @f16_done := (SELECT COUNT(*) FROM `player`.`schema_migration` WHERE `name` = 'f16_inventory_4pages');

-- 1. Guertel-Inventar 152..167 -> 224..239
UPDATE `player`.`item` SET `pos` = `pos` + 72
  WHERE @f16_done = 0 AND `window` = 'INVENTORY' AND `pos` BETWEEN 152 AND 167;

-- 2. Schnellleiste: Eintraege {type 1, pos 152..167} -> pos + 72 (72 Byte = 36 Eintraege)
UPDATE `player`.`player` SET `quickslot` =
  CONCAT(
      SUBSTRING(`quickslot`,1,1), IF(ORD(SUBSTRING(`quickslot`,1,1)) = 1 AND ORD(SUBSTRING(`quickslot`,2,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,2,1)) + 72), SUBSTRING(`quickslot`,2,1)),
      SUBSTRING(`quickslot`,3,1), IF(ORD(SUBSTRING(`quickslot`,3,1)) = 1 AND ORD(SUBSTRING(`quickslot`,4,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,4,1)) + 72), SUBSTRING(`quickslot`,4,1)),
      SUBSTRING(`quickslot`,5,1), IF(ORD(SUBSTRING(`quickslot`,5,1)) = 1 AND ORD(SUBSTRING(`quickslot`,6,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,6,1)) + 72), SUBSTRING(`quickslot`,6,1)),
      SUBSTRING(`quickslot`,7,1), IF(ORD(SUBSTRING(`quickslot`,7,1)) = 1 AND ORD(SUBSTRING(`quickslot`,8,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,8,1)) + 72), SUBSTRING(`quickslot`,8,1)),
      SUBSTRING(`quickslot`,9,1), IF(ORD(SUBSTRING(`quickslot`,9,1)) = 1 AND ORD(SUBSTRING(`quickslot`,10,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,10,1)) + 72), SUBSTRING(`quickslot`,10,1)),
      SUBSTRING(`quickslot`,11,1), IF(ORD(SUBSTRING(`quickslot`,11,1)) = 1 AND ORD(SUBSTRING(`quickslot`,12,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,12,1)) + 72), SUBSTRING(`quickslot`,12,1)),
      SUBSTRING(`quickslot`,13,1), IF(ORD(SUBSTRING(`quickslot`,13,1)) = 1 AND ORD(SUBSTRING(`quickslot`,14,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,14,1)) + 72), SUBSTRING(`quickslot`,14,1)),
      SUBSTRING(`quickslot`,15,1), IF(ORD(SUBSTRING(`quickslot`,15,1)) = 1 AND ORD(SUBSTRING(`quickslot`,16,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,16,1)) + 72), SUBSTRING(`quickslot`,16,1)),
      SUBSTRING(`quickslot`,17,1), IF(ORD(SUBSTRING(`quickslot`,17,1)) = 1 AND ORD(SUBSTRING(`quickslot`,18,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,18,1)) + 72), SUBSTRING(`quickslot`,18,1)),
      SUBSTRING(`quickslot`,19,1), IF(ORD(SUBSTRING(`quickslot`,19,1)) = 1 AND ORD(SUBSTRING(`quickslot`,20,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,20,1)) + 72), SUBSTRING(`quickslot`,20,1)),
      SUBSTRING(`quickslot`,21,1), IF(ORD(SUBSTRING(`quickslot`,21,1)) = 1 AND ORD(SUBSTRING(`quickslot`,22,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,22,1)) + 72), SUBSTRING(`quickslot`,22,1)),
      SUBSTRING(`quickslot`,23,1), IF(ORD(SUBSTRING(`quickslot`,23,1)) = 1 AND ORD(SUBSTRING(`quickslot`,24,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,24,1)) + 72), SUBSTRING(`quickslot`,24,1)),
      SUBSTRING(`quickslot`,25,1), IF(ORD(SUBSTRING(`quickslot`,25,1)) = 1 AND ORD(SUBSTRING(`quickslot`,26,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,26,1)) + 72), SUBSTRING(`quickslot`,26,1)),
      SUBSTRING(`quickslot`,27,1), IF(ORD(SUBSTRING(`quickslot`,27,1)) = 1 AND ORD(SUBSTRING(`quickslot`,28,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,28,1)) + 72), SUBSTRING(`quickslot`,28,1)),
      SUBSTRING(`quickslot`,29,1), IF(ORD(SUBSTRING(`quickslot`,29,1)) = 1 AND ORD(SUBSTRING(`quickslot`,30,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,30,1)) + 72), SUBSTRING(`quickslot`,30,1)),
      SUBSTRING(`quickslot`,31,1), IF(ORD(SUBSTRING(`quickslot`,31,1)) = 1 AND ORD(SUBSTRING(`quickslot`,32,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,32,1)) + 72), SUBSTRING(`quickslot`,32,1)),
      SUBSTRING(`quickslot`,33,1), IF(ORD(SUBSTRING(`quickslot`,33,1)) = 1 AND ORD(SUBSTRING(`quickslot`,34,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,34,1)) + 72), SUBSTRING(`quickslot`,34,1)),
      SUBSTRING(`quickslot`,35,1), IF(ORD(SUBSTRING(`quickslot`,35,1)) = 1 AND ORD(SUBSTRING(`quickslot`,36,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,36,1)) + 72), SUBSTRING(`quickslot`,36,1)),
      SUBSTRING(`quickslot`,37,1), IF(ORD(SUBSTRING(`quickslot`,37,1)) = 1 AND ORD(SUBSTRING(`quickslot`,38,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,38,1)) + 72), SUBSTRING(`quickslot`,38,1)),
      SUBSTRING(`quickslot`,39,1), IF(ORD(SUBSTRING(`quickslot`,39,1)) = 1 AND ORD(SUBSTRING(`quickslot`,40,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,40,1)) + 72), SUBSTRING(`quickslot`,40,1)),
      SUBSTRING(`quickslot`,41,1), IF(ORD(SUBSTRING(`quickslot`,41,1)) = 1 AND ORD(SUBSTRING(`quickslot`,42,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,42,1)) + 72), SUBSTRING(`quickslot`,42,1)),
      SUBSTRING(`quickslot`,43,1), IF(ORD(SUBSTRING(`quickslot`,43,1)) = 1 AND ORD(SUBSTRING(`quickslot`,44,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,44,1)) + 72), SUBSTRING(`quickslot`,44,1)),
      SUBSTRING(`quickslot`,45,1), IF(ORD(SUBSTRING(`quickslot`,45,1)) = 1 AND ORD(SUBSTRING(`quickslot`,46,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,46,1)) + 72), SUBSTRING(`quickslot`,46,1)),
      SUBSTRING(`quickslot`,47,1), IF(ORD(SUBSTRING(`quickslot`,47,1)) = 1 AND ORD(SUBSTRING(`quickslot`,48,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,48,1)) + 72), SUBSTRING(`quickslot`,48,1)),
      SUBSTRING(`quickslot`,49,1), IF(ORD(SUBSTRING(`quickslot`,49,1)) = 1 AND ORD(SUBSTRING(`quickslot`,50,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,50,1)) + 72), SUBSTRING(`quickslot`,50,1)),
      SUBSTRING(`quickslot`,51,1), IF(ORD(SUBSTRING(`quickslot`,51,1)) = 1 AND ORD(SUBSTRING(`quickslot`,52,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,52,1)) + 72), SUBSTRING(`quickslot`,52,1)),
      SUBSTRING(`quickslot`,53,1), IF(ORD(SUBSTRING(`quickslot`,53,1)) = 1 AND ORD(SUBSTRING(`quickslot`,54,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,54,1)) + 72), SUBSTRING(`quickslot`,54,1)),
      SUBSTRING(`quickslot`,55,1), IF(ORD(SUBSTRING(`quickslot`,55,1)) = 1 AND ORD(SUBSTRING(`quickslot`,56,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,56,1)) + 72), SUBSTRING(`quickslot`,56,1)),
      SUBSTRING(`quickslot`,57,1), IF(ORD(SUBSTRING(`quickslot`,57,1)) = 1 AND ORD(SUBSTRING(`quickslot`,58,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,58,1)) + 72), SUBSTRING(`quickslot`,58,1)),
      SUBSTRING(`quickslot`,59,1), IF(ORD(SUBSTRING(`quickslot`,59,1)) = 1 AND ORD(SUBSTRING(`quickslot`,60,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,60,1)) + 72), SUBSTRING(`quickslot`,60,1)),
      SUBSTRING(`quickslot`,61,1), IF(ORD(SUBSTRING(`quickslot`,61,1)) = 1 AND ORD(SUBSTRING(`quickslot`,62,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,62,1)) + 72), SUBSTRING(`quickslot`,62,1)),
      SUBSTRING(`quickslot`,63,1), IF(ORD(SUBSTRING(`quickslot`,63,1)) = 1 AND ORD(SUBSTRING(`quickslot`,64,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,64,1)) + 72), SUBSTRING(`quickslot`,64,1)),
      SUBSTRING(`quickslot`,65,1), IF(ORD(SUBSTRING(`quickslot`,65,1)) = 1 AND ORD(SUBSTRING(`quickslot`,66,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,66,1)) + 72), SUBSTRING(`quickslot`,66,1)),
      SUBSTRING(`quickslot`,67,1), IF(ORD(SUBSTRING(`quickslot`,67,1)) = 1 AND ORD(SUBSTRING(`quickslot`,68,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,68,1)) + 72), SUBSTRING(`quickslot`,68,1)),
      SUBSTRING(`quickslot`,69,1), IF(ORD(SUBSTRING(`quickslot`,69,1)) = 1 AND ORD(SUBSTRING(`quickslot`,70,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,70,1)) + 72), SUBSTRING(`quickslot`,70,1)),
      SUBSTRING(`quickslot`,71,1), IF(ORD(SUBSTRING(`quickslot`,71,1)) = 1 AND ORD(SUBSTRING(`quickslot`,72,1)) BETWEEN 152 AND 167, CHAR(ORD(SUBSTRING(`quickslot`,72,1)) + 72), SUBSTRING(`quickslot`,72,1)))
  WHERE @f16_done = 0 AND `quickslot` IS NOT NULL AND LENGTH(`quickslot`) = 72;

INSERT IGNORE INTO `player`.`schema_migration` (`name`) VALUES ('f16_inventory_4pages');

COMMIT;

-- Kontrolle (direkt nach der ersten Ausfuehrung): guertel_alt = 0, schema_migration zeigt den Eintrag.
-- Spaeter darf guertel_alt > 0 sein: 152..167 sind jetzt normale Felder auf Inventarseite 4.
SELECT 'nachher' AS f16,
  (SELECT COUNT(*) FROM `player`.`item` WHERE `window` = 'INVENTORY' AND `pos` BETWEEN 224 AND 239) AS guertel_neu,
  (SELECT COUNT(*) FROM `player`.`item` WHERE `window` = 'INVENTORY' AND `pos` BETWEEN 152 AND 167) AS guertel_alt;
SELECT * FROM `player`.`schema_migration` WHERE `name` = 'f16_inventory_4pages';
