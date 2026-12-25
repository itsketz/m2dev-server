-- ---------------------------------------------------------------------------
-- F-07b: Spalte player.exp vorzeichenlos (int unsigned, 0 .. 4.294.967.295)
-- Stand: 25.12.2026 (Branch ki), siehe Documents/TODO.md [F-07b], DONE [F-07b]
--
-- Hintergrund: Die EXP-Tabelle (src/game/constants.cpp exp_table_common) braucht
-- ab Stufe 99 bis zu 2.500.000.000 EXP je Stufe. Der Server fuehrt die EXP als
-- uint32 (TPlayerTable.exp) und speichert sie mit "exp = %u". Die Spalte war
-- int(11) (max. 2.147.483.647):
--   - sql_mode=NO_ENGINE_SUBSTITUTION (Standard hier): Wert wird still auf
--     2.147.483.647 gekappt -> nach dem Neu-Einloggen fehlen EXP.
--   - Strict-Modus: ganzes UPDATE abgelehnt -> der Spieler wird gar nicht mehr
--     gespeichert (Stufe, Gegenstaende-Zustand, Position, Yang ...).
-- Betroffen erst ab Stufe 99 mit mehr als 2.147.483.647 EXP auf der Stufe;
-- vorhandene Werte (alle <= 2.147.483.647, nie negativ) bleiben unveraendert.
-- int unsigned genuegt: der Code begrenzt die EXP-Werte auf uint32 (groessere
-- Tabellenwerte brechen den Build ab).
-- Neue Installationen brauchen dieses Skript nicht: sql/player.sql legt die
-- Spalte bereits so an.
--
-- REIHENFOLGE:
--   1. Server beenden (alle Kerne, Auth, db) - db schreibt beim Beenden den Cache.
--   2. Backup, z. B.:
--        mariadb-dump --single-transaction --databases player > backup_player_vor_f07b.sql
--   3. Vorpruefung (muss 0 ergeben, sonst erst klaeren):
--        SELECT COUNT(*) FROM player.player WHERE exp < 0;
--   4. Dieses Skript ausfuehren:
--        mariadb -u <admin-benutzer> -p < f07b_player_exp_unsigned.sql
--   5. Neue Server-Programme (game/db ab [F-07b]) einspielen und starten.
-- Dauer: Sekunden (Tabelle wird neu geschrieben). Datenverlust: keiner.
--
-- Erprobt: MariaDB 10.11 auf der Testdatenbank (DONE [F-07b]).
-- ---------------------------------------------------------------------------

ALTER TABLE `player`.`player`
  MODIFY `exp` int(10) unsigned NOT NULL DEFAULT 0;

-- Altinstallationen, die die Tabelle player_deleted noch haben ([1e-01] hat sie
-- aus dem Schema entfernt): gleiche Spalte gleich anpassen, sonst scheitert das
-- Kopieren beim Loeschen eines Charakters mit mehr als 2.147.483.647 EXP.
ALTER TABLE IF EXISTS `player`.`player_deleted`
  MODIFY `exp` int(10) unsigned NOT NULL DEFAULT 0;
