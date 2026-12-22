-- ---------------------------------------------------------------------------
-- 5c: log-Datenbank auf InnoDB umstellen (Teil B der InnoDB-Umstellung)
-- Stand: 22.12.2026 (Branch ki), siehe Documents/TODO.md [5c-03], [3d-09]
--
-- ENTSCHEIDUNG PROJEKTINHABER 15.12.2026: InnoDB fuer alle Datenbanken.
-- Teil A (common + player) steht in 3d_engine_innodb_VORSCHLAG.sql.
-- Neue Installationen brauchen dieses Skript nicht: sql/log.sql legt die
-- Tabellen bereits als InnoDB an.
--
-- REIHENFOLGE (wichtig):
--   1. Server beenden (alle Kerne, Auth, db).
--   2. Vollstaendiges Backup, z. B.:
--        mariadb-dump --single-transaction --routines --databases log > backup_log_vor_5c.sql
--   3. Neue game-Programme (ab Schritt 5c) einspielen. Alte Programme schreiben
--      mit "INSERT DELAYED" - das geht nur auf MyISAM; auf InnoDB/Aria endet
--      jede dieser Abfragen mit ERROR 1616 und das Log geht verloren.
--   4. Dieses Skript ausfuehren:
--        mariadb -u <admin-benutzer> -p < 5c_log_innodb.sql
--   5. Server starten.
-- Dauer: je nach Umfang der log-Tabellen (jede Tabelle wird neu geschrieben;
-- grosse log.log/command_log koennen Minuten brauchen). Platzbedarf waehrend
-- der Umstellung: etwa die Groesse der jeweiligen Tabelle zusaetzlich.
--
-- Erprobt (5c): MariaDB 10.11 - frischer Import von log.sql, und dieses
-- Skript auf einer Kopie der Test-log-Datenbank (Zeilenzahlen vorher/nachher
-- gleich), danach Server-Testreihen ohne SQL-Fehler.
--
-- ROW_FORMAT=FIXED kennt InnoDB nicht, daher DYNAMIC.
-- Schreiblast: InnoDB schreibt jede Einzel-Zeile transaktional (Log-Flush je
-- INSERT bei innodb_flush_log_at_trx_commit=1). Das Spiel wartet darauf nicht
-- (eigener SQL-Thread). Messwerte und Hinweis zu sehr hoher Log-Last:
-- Documents/DONE.md (Schritt 5c) und Documents/db.md.
-- ---------------------------------------------------------------------------

-- bisher MyISAM, vom Code mit INSERT DELAYED beschrieben (jetzt INSERT)
ALTER TABLE `log`.`log`             ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`loginlog`        ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`money_log`       ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`goldlog`         ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`cube`            ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`change_name`     ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`command_log`     ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

-- bisher Aria
ALTER TABLE `log`.`bootlog`         ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`dragon_slay_log` ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`fish_log`        ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`hack_log`        ENGINE=InnoDB ROW_FORMAT=DYNAMIC;
ALTER TABLE `log`.`levellog`        ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

-- loginlog2, quest_reward_log, refinelog, shout_log, speed_hack sind bereits InnoDB.
