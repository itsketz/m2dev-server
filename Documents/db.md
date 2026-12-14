# Datenbank-Sicherheit – Sammlung für später

> Angelegt am 14.12.2026 auf Wunsch des Projektinhabers. Sammelt alle bisherigen Befunde und Empfehlungen rund um die Absicherung der MariaDB-Datenbank. **Keine Zugangsdaten in diese Datei schreiben.**
> Liegt inhaltsgleich in `m2dev-server-src` und `m2dev-server` unter `Documents/db.md`. Verweise wie `[3b-03]` beziehen sich auf `Documents/TODO.md`.

## 1. Überblick

| Datenbank | Inhalt | Quelle Schema |
|---|---|---|
| `account` | Konten, Login, Sperren (`status`, `availDt`); `gametime*`, `string` | `srv:sql/account.sql` |
| `common` | GM-Liste (`gmlist`, `gmhost`), `locale`, `spam_db` | `srv:sql/common.sql` |
| `log` | Spiel-Logs (Items, Gold, Befehle, Logins …) | `srv:sql/log.sql` |
| `player` | Charaktere, Items, Gilden, Protos | `srv:sql/player.sql` |
| `hotbackup` | leer angelegt, vom Code nicht genutzt | `srv:sql/hotbackup_(empty).sql` |

- Empfohlen: MariaDB 11.8 (getestet lokal mit 10.11), `sql_mode=NO_ENGINE_SUBSTITUTION`.
- Zugriff: nur die Prozesse `db` (Lesen/Schreiben der Spielerdaten) und `game` (Login, Logs, einige direkte Abfragen) verbinden sich zur Datenbank. Spieler haben keinen direkten DB-Zugang.

## 2. Zugangsdaten und Rechte

- **Standard-Zugangsdaten ersetzen** (`[2d-05]`): Die mitgelieferten SQL-Zugangsdaten in `srv:share/conf/game.txt` und `db.txt` sind öffentlich bekannt (stehen im Repo). Vor dem Live-Betrieb eigene, lange Passwörter setzen – in MariaDB **und** in beiden Dateien.
- **Eigene DB-Benutzer statt „alle Rechte“:** `sql/Readme.txt` empfahl früher einen Benutzer mit allen Server-Rechten. Besser:
  - ein Benutzer für `db`/`game` mit `SELECT, INSERT, UPDATE, DELETE` auf `account`, `common`, `log`, `player` (kein `GRANT`, kein `FILE`, kein `SUPER`, kein `DROP`);
  - ein getrennter Admin-Benutzer nur für Wartung/Migrationen, nur von `localhost`;
  - ein Nur-Lese-Benutzer für die spätere Homepage-Statistik bzw. ein Benutzer mit genau den Rechten, die Registrierung/Login der Homepage brauchen.
- **Zugangsdaten nicht in Git:** Die echten `game.txt`/`db.txt` der Live-Server gehören nicht ins öffentliche Repo (z. B. eigene, nicht eingecheckte Kopie oder Umgebungs-spezifische Datei). Passwörter regelmäßig und bei jedem Personalwechsel im Team erneuern.
- **`ADMINPAGE_PASSWORD`** (kein DB-Passwort, aber gleiche Datei): mindestens 16 Zeichen, der Server warnt sonst beim Start (`[2d-05]`, `[2d-07]`, `[2d-12]`).

## 3. Netzwerk

- **MariaDB nur lokal:** Das Beispiel `srv:sql/my.cnf` bindet seit 2d an `127.0.0.1` (`[2d-05]`). Wenn Datenbank und Spielserver auf demselben Rechner laufen, so lassen; Port 3306 in der Firewall schließen.
- **DB-Server-Port 9000** (Prozess `db`, nicht MariaDB): bindet an `BIND_IP` (Standard `127.0.0.1`); unter Linux/Windows wurde das vor 2d ignoriert (`[2d-11]`, behoben). Von außen nie freigeben.
- **Datenbank auf anderem Rechner** (`[3b-02]`): Dann muss die Verbindung verschlüsselt werden.
  - MariaDB mit TLS-Zertifikat betreiben (`require_secure_transport=ON`), DB-Benutzer mit `REQUIRE SSL`.
  - Server mit `DEFAULT_SSL_VERIFY_SERVER_CERT ON` bauen (oder später einen eigenen Konfigurationsschlüssel einführen); heute bewusst `OFF`, weil eine MariaDB ohne TLS sonst nicht erreichbar ist (getestet in 3b).
  - Zusätzlich Firewall: Port 3306 nur für die IPs der Spielserver.

## 4. Passwörter der Spieler (Konten)

- **Ist** (`[3b-03]`): Prüfung über MySQL-`PASSWORD()` (SHA1-basiert, veraltet, in MySQL 8 entfernt). Das Klartext-Passwort steht dabei escaped in der SQL-Abfrage (`src:src/game/input_auth.cpp`).
- **Ziel** (`[F-05]`): ein aktuelles Verfahren (Argon2id über libsodium `crypto_pwhash_str`/`crypto_pwhash_str_verify`) **gemeinsam für Website, Client-Registrierung und Datenbank**:
  - Spalte `account.password` vergrößern (z. B. `VARCHAR(128)`), Migrationsskript;
  - alte Hashes beim nächsten erfolgreichen Login automatisch umstellen;
  - Hash wird im Server berechnet und geprüft, nicht in SQL; Klartext-Passwort nie in Abfragen oder Logs;
  - Prüfung nicht im Haupt-Thread (Argon2id ist absichtlich langsam);
  - Registrierung im Client: neues Paket über die bestehende verschlüsselte Verbindung (`SecureCipher`), Name/E-Mail-Prüfung und Rate-Limit wie beim Login (`[2d-10]`).
- Login-Sperre bei Fehlversuchen ist aktiv: `LOGIN_FAIL_LIMIT` 10, `LOGIN_BLOCK_TIME` 60 s (`[2d-10]`).
- Lager-Passwort (`player.safebox.password`, `varchar(6)`) wird escaped, aber im Klartext gespeichert – beim Umbau gleich mit betrachten.

## 5. SQL-Injection und Datenqualität

- Alle 176 Abfragen mit Zeichenketten wurden in 2b geprüft (`[2b-02]`): Namen über `check_name`, Freitexte über `EscapeString`. Einzige Lücke (`BlockChat`) behoben.
- Für neue Features (Registrierung, HWID-Bann `[F-01]`, GM-Gruppen `[F-02]`): nur escapte Werte oder vorbereitete Abfragen (Prepared Statements) verwenden.
- Positionsbasierte Zugriffe (`row[n]`) und `SELECT *` sind verbreitet: Spalten nie ohne Prüfung umsortieren oder entfernen (`[1e-03]`).

## 6. Sicherung (Backup) und Wiederherstellung

- **Regelmäßige Sicherung** aller vier Datenbanken, z. B. täglich:
  - `mariadb-dump --single-transaction --routines --databases account common log player` (konsistent im laufenden Betrieb), oder
  - `mariabackup` für große Datenbestände (schneller, physische Sicherung).
- **Aufbewahrung:** mehrere Generationen (z. B. 7 tägliche, 4 wöchentliche), mindestens eine Kopie auf einem anderen Rechner/Speicher; Sicherungen verschlüsseln, wenn sie das Haus verlassen.
- **Wiederherstellung regelmäßig testen** (in eine Test-Datenbank einspielen und Server dagegen starten – lokal so schon in 1e/2a geübt).
- **Vor jeder Migration Sicherung** (z. B. `srv:sql/migration/1e_unused_tables_columns.sql`, spätere Passwort-Migration).
- **Binärlog** (`log_bin`) aktivieren, wenn eine Wiederherstellung auf einen genauen Zeitpunkt möglich sein soll (z. B. nach einem Dupe-Bug, `[F-03]`).
- Die Tabelle `account.gametime*` (altes Bezahlmodell) ist nur noch für eine mögliche Homepage im Schema (`[1e-01a]`) – bei der Homepage-Planung entscheiden.

## 7. Betrieb und Überwachung

- **Log-Tabellen wachsen unbegrenzt** (`log`-Datenbank): Aufbewahrungsfrist festlegen und alte Einträge regelmäßig archivieren/löschen (oder Partitionierung nach Monat). Für Dupe-Untersuchungen (`[F-03]`) Item-/Gold-Logs ausreichend lange behalten.
- `command_log` (GM-Befehle) nicht löschen, solange Teammitglieder aktiv sind; später mit GM-Gruppe (`[F-02]`).
- Beim Beenden noch offene SQL-Ergebnisse werden nicht freigegeben (`[4b-02]`, kein Datenverlust, nur Speicher).
- Server sauber herunterfahren (SIGTERM), damit `db` den Cache in die Datenbank schreibt – nie per `kill -9` (getestet in 2a: Speicherung beim Shutdown funktioniert).
- MariaDB-Updates einspielen (Sicherheitsfixes), Connector im Server ist auf 3.4.12 (`[3b-04]`).

## 8. Offene Punkte (Kurzliste)

| ID | Thema | Status |
|---|---|---|
| `[2d-05]` | Eigene Zugangsdaten setzen, Rechte einschränken | offen – Projektinhaber |
| `[3b-02]` | TLS, falls DB auf anderem Rechner | bewertet, bei Bedarf |
| `[3b-03]` / `[F-05]` | Passwort-Hashing Argon2id (Website, Client, DB) | geplant |
| `[1e-01a]` | `gametime*`-Tabellen | Entscheidung bei Homepage |
| `[4b-02]` | SQL-Ergebnisse beim Beenden | Schritt 4b |
| – | Backup-Konzept, Log-Aufbewahrung | vor dem Live-Betrieb einrichten |
