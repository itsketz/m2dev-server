-- ---------------------------------------------------------------------------
-- G-16: Archivtabelle player.player_deleted wieder anlegen
-- Stand: 27.12.2026 (Branch ki), siehe Documents/TODO.md [G-16], DONE [G-16]
--
-- Hintergrund: [1e-01] hat die Tabelle entfernt, db kopiert aber jeden
-- Charakter vor dem Loeschen dorthin. Ohne die Tabelle schlaegt JEDES Loeschen
-- eines Charakters fehl. Geloeschte Charaktere bleiben hier archiviert
-- (Entscheidung Projektinhaber 27.12.2026, Variante A). Archiviert wird nur die
-- Zeile aus player.player; Gegenstaende (ausser Lager/Itemshop-Lager),
-- Quest-Flags, Affekte, Gildenmitgliedschaft usw. werden geloescht.
--
-- Nur fuer BESTEHENDE Datenbanken (neue Installationen: sql/player.sql).
-- Mehrfach ausfuehrbar. Kann im laufenden Betrieb ausgefuehrt werden.
-- Vorher Backup, z. B.:
--   mariadb-dump --single-transaction --databases player > backup_player_vor_g16.sql
-- Ausfuehren: mariadb -u <admin-benutzer> -p < g16_player_deleted.sql
--
-- Aenderungen an player.player: Spalte auch in player_deleted anlegen und in
-- c_szPlayerArchiveColumns (src/db/ClientManagerPlayer.cpp) eintragen, sonst
-- wird sie nicht mit archiviert.
--
-- Erprobt: MariaDB 10.11 auf der Testdatenbank (DONE [G-16]).
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `player`.`player_deleted` LIKE `player`.`player`;

-- Kein eindeutiger Schluessel auf id: ein schon archivierter Charakter (z. B.
-- Abbruch nach dem Kopieren, neu eingespielte player-Tabelle) darf das Loeschen
-- nicht blockieren und keinen aelteren Archiveintrag ueberschreiben.
ALTER TABLE `player`.`player_deleted`
  MODIFY `id` int(11) NOT NULL DEFAULT 0,
  DROP INDEX IF EXISTS `PRIMARY`,
  ADD INDEX IF NOT EXISTS `id_idx` (`id`);

-- Altinstallationen, die die alte Tabelle noch haben (1e nie ausgefuehrt):
-- Spaltentypen an player.player angleichen (nur Erweiterungen, vgl. F-07b),
-- sonst werden Werte beim Archivieren gekappt. Bei neuer Tabelle ohne Wirkung.
ALTER TABLE `player`.`player_deleted`
  MODIFY `hp` int(11) NOT NULL DEFAULT 0,
  MODIFY `mp` int(11) NOT NULL DEFAULT 0,
  MODIFY `exp` int(10) unsigned NOT NULL DEFAULT 0,
  MODIFY `part_main` int(11) NOT NULL DEFAULT 0,
  MODIFY `part_base` int(11) NOT NULL DEFAULT 0,
  MODIFY `part_hair` int(11) NOT NULL DEFAULT 0;

-- [R2-07] Eintrag als eingespielt (player.schema_migration); die db startet nur mit diesem Eintrag.
-- Steht am Ende: wird nur erreicht, wenn alles darueber ohne Fehler lief.
CREATE TABLE IF NOT EXISTS `player`.`schema_migration` (
  `name` varchar(64) NOT NULL,
  `applied_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
INSERT IGNORE INTO `player`.`schema_migration` (`name`) VALUES ('g16_player_deleted');
