-- ---------------------------------------------------------------------------
-- 3d: Speicher-Engines vereinheitlichen (InnoDB)
-- Stand: 15.12.2026 (Branch ki), siehe Documents/TODO.md [3d-09]
--
-- ENTSCHEIDUNG PROJEKTINHABER 15.12.2026: InnoDB nutzen.
--   Teil A (common + player) ist FREIGEGEBEN und in common.sql/player.sql fuer
--   neue Installationen bereits umgesetzt. Bestehende Datenbanken: Teil A
--   dieses Skripts einmal ausfuehren (Backup vorher!).
--   Teil B (log) ist seit Schritt 5c (22.12.2026) umgesetzt: "INSERT DELAYED"
--   ist aus dem Code entfernt, log.sql ist InnoDB. Fuer bestehende Datenbanken
--   steht Teil B in der eigenen Datei 5c_log_innodb.sql (damit Teil A nicht
--   ein zweites Mal laeuft). Unten nur noch als Verweis.
-- Dateiname enthaelt historisch noch "VORSCHLAG".
--
-- Warum: Heute mischen die Dumps drei Engines - InnoDB (18 Tabellen),
-- Aria (32) und MyISAM (7). InnoDB ist bei MariaDB Standard, sichert jede
-- Aenderung transaktional (Absturz/Stromausfall), sperrt zeilenweise statt
-- tabellenweise und wird von mariadb-dump --single-transaction / mariabackup
-- konsistent gesichert. Aria/MyISAM-Tabellen koennen nach einem harten
-- Abbruch als "crashed" markiert sein (in 3d beobachtet: log.bootlog, log.log,
-- log.command_log nach einem abgebrochenen MariaDB-Prozess) und muessen dann
-- mit mariadb-check --auto-repair repariert werden.
--
-- Erprobt (3d): Teil A auf MariaDB 12.3.4 gegen eine Kopie der Testdatenbank
-- angewendet, danach Server-Tests (Login, Charakter, Warp, 65 GM-Befehle,
-- 51 Haertungspruefungen) fehlerfrei. Datenmengen vorher/nachher gleich.
-- Leistung (Ladezeiten, Speicherbedarf) ist NICHT gemessen -> Schritt 5.
--
-- VOR DEM AUSFUEHREN EIN VOLLSTAENDIGES BACKUP ANLEGEN, z. B.:
--   mariadb-dump --single-transaction --routines --databases account common log player > backup_vor_3d.sql
-- Server (db, game) vorher beenden. Voraussetzung: MariaDB 10.6+ (getestet 10.11, 12.3).
-- Ausfuehren: mariadb -u <admin-benutzer> -p < 3d_engine_innodb_VORSCHLAG.sql
-- Hinweis: Aria-Tabellen behalten die wirkungslose Option PAGE_CHECKSUM=1.
-- ---------------------------------------------------------------------------

-- ===== Teil A: common und player (Aria -> InnoDB) ==========================
-- Kein Code betroffen: diese Tabellen werden nur mit SELECT/INSERT/UPDATE/
-- DELETE/REPLACE benutzt.

ALTER TABLE `common`.`gmhost`   ENGINE=InnoDB;
ALTER TABLE `common`.`gmlist`   ENGINE=InnoDB;
ALTER TABLE `common`.`locale`   ENGINE=InnoDB;
ALTER TABLE `common`.`spam_db`  ENGINE=InnoDB;

ALTER TABLE `player`.`banword`          ENGINE=InnoDB;
ALTER TABLE `player`.`guild_comment`    ENGINE=InnoDB;
ALTER TABLE `player`.`guild_grade`      ENGINE=InnoDB;
ALTER TABLE `player`.`guild_member`     ENGINE=InnoDB;
ALTER TABLE `player`.`horse_name`       ENGINE=InnoDB;
ALTER TABLE `player`.`item_attr`        ENGINE=InnoDB;
ALTER TABLE `player`.`item_attr_rare`   ENGINE=InnoDB;
ALTER TABLE `player`.`item_award`       ENGINE=InnoDB;
ALTER TABLE `player`.`item_proto`       ENGINE=InnoDB;
ALTER TABLE `player`.`land`             ENGINE=InnoDB;
ALTER TABLE `player`.`marriage`         ENGINE=InnoDB;
ALTER TABLE `player`.`messenger_list`   ENGINE=InnoDB;
ALTER TABLE `player`.`mob_proto`        ENGINE=InnoDB;
ALTER TABLE `player`.`myshop_pricelist` ENGINE=InnoDB;
ALTER TABLE `player`.`object`           ENGINE=InnoDB;
ALTER TABLE `player`.`object_proto`     ENGINE=InnoDB;
ALTER TABLE `player`.`player`           ENGINE=InnoDB;
ALTER TABLE `player`.`player_index`     ENGINE=InnoDB;
ALTER TABLE `player`.`refine_proto`     ENGINE=InnoDB;
ALTER TABLE `player`.`safebox`          ENGINE=InnoDB;
ALTER TABLE `player`.`shop`             ENGINE=InnoDB;
ALTER TABLE `player`.`shop_item`        ENGINE=InnoDB;
ALTER TABLE `player`.`skill_proto`      ENGINE=InnoDB;

-- ===== Teil B: log (Aria/MyISAM -> InnoDB) -> 5c_log_innodb.sql ===========
-- Umgesetzt in Schritt 5c (Documents/TODO.md [5c-03]): src/game/log.cpp
-- schreibt ohne DELAYED (weiter asynchron ueber den SQL-Thread), sql/log.sql
-- legt alle log-Tabellen als InnoDB an. Bestehende Datenbanken: Datei
-- 5c_log_innodb.sql einmal ausfuehren - ERST NACH dem Update von game
-- (alte game-Programme mit INSERT DELAYED verlieren auf InnoDB jedes Log).

-- ===== Teil C: Zeichensaetze - bewusst KEINE Umstellung =====================
-- Die Tabellen tragen feste Zeichensaetze (account.account ascii, sonst latin1,
-- im log-Schema big5; Altlasten euckr/gb2312 in den gametime*-Tabellen).
-- Der Server verbindet sich mit dem Zeichensatz der Locale (english: latin1)
-- und behandelt Texte als Bytes fester Laenge (z. B. Namen 24 Byte); der
-- Client sendet Codepage-Text, kein UTF-8. Eine Umstellung auf utf8mb4 waere
-- daher kein Schema-, sondern ein Client+Server-Projekt (Byte-Laengen,
-- Umwandlung vorhandener Texte, Namenspruefung). Seit MariaDB 11.8 ist
-- utf8mb4 nur der Standard fuer NEUE Datenbanken/Tabellen ohne Angabe - die
-- Dumps geben den Zeichensatz je Tabelle an und sind davon nicht betroffen.
