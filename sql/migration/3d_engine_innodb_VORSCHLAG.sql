-- ---------------------------------------------------------------------------
-- 3d: Speicher-Engines vereinheitlichen (InnoDB)
-- Stand: 15.12.2026 (Branch ki), siehe Documents/TODO.md [3d-09]
--
-- ENTSCHEIDUNG PROJEKTINHABER 15.12.2026: InnoDB nutzen.
--   Teil A (common + player) ist FREIGEGEBEN und in common.sql/player.sql fuer
--   neue Installationen bereits umgesetzt. Bestehende Datenbanken: Teil A
--   dieses Skripts einmal ausfuehren (Backup vorher!).
--   Teil B (log) bleibt auskommentiert, bis "INSERT DELAYED" aus dem Code
--   entfernt ist (vorgemerkt: Documents/TODO.md [5c-03]).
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

-- ===== Teil B: log (Aria/MyISAM -> InnoDB) - NUR MIT CODE-AENDERUNG =========
-- ACHTUNG: src/game/log.cpp schreibt in log, loginlog, money_log, goldlog,
-- cube, change_name und command_log mit "INSERT DELAYED". MariaDB (10.11 wie
-- 12.3 geprueft) erlaubt DELAYED nur fuer MyISAM/MEMORY/ARCHIVE; auf InnoDB
-- oder Aria endet jede dieser Abfragen mit
--   ERROR 1616: DELAYED option not supported for table '...'
-- und das Log ginge verloren. Erst "DELAYED" aus log.cpp entfernen (eigener
-- Code-Schritt), dann diesen Block freischalten. ROW_FORMAT=FIXED kennt
-- InnoDB nicht, daher DYNAMIC.
--
-- ALTER TABLE `log`.`log`            ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`loginlog`       ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`money_log`      ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`goldlog`        ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`cube`           ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`change_name`    ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`command_log`    ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- Aria-Tabellen ohne DELAYED (koennten auch schon mit Teil A umgestellt werden):
-- ALTER TABLE `log`.`bootlog`        ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`dragon_slay_log` ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`fish_log`       ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`hack_log`       ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
-- ALTER TABLE `log`.`levellog`       ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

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
