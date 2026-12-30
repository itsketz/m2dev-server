# Datenbank-Sicherheit – Sammlung für später

> Angelegt am 14.12.2026 auf Wunsch des Projektinhabers. Sammelt alle bisherigen Befunde und Empfehlungen rund um die Absicherung der MariaDB-Datenbank. **Keine Zugangsdaten in diese Datei schreiben.**
> Liegt inhaltsgleich in `m2dev-server-src` und `m2dev-server` unter `Documents/db.md`. Verweise wie `[3b-03]` beziehen sich auf `Documents/TODO.md`.

## 1. Überblick

| Datenbank | Inhalt | Quelle Schema |
|---|---|---|
| `account` | Konten, Login, Sperren (`status`, `availDt`); `gametime*`, `string` | `srv:sql/account.sql` |
| `common` | GM-Liste (`gmlist`, `gmhost`), `locale`, `spam_db` | `srv:sql/common.sql` |
| `log` | Spiel-Logs (Items, Gold, Befehle, Logins …), seit 5c vollständig InnoDB | `srv:sql/log.sql` |
| `player` | Charaktere, Items, Gilden, Protos | `srv:sql/player.sql` |
| `hotbackup` | leer angelegt, vom Code nicht genutzt | `srv:sql/hotbackup_(empty).sql` |

- **Version: MariaDB 12.3 LTS – festgelegt vom Projektinhaber am 15.12.2026** (neueste LTS, Pflege bis 06/2029; geprüft 15.12.2026, `[3d-05]`; 11.8 LTS bis 06/2028 ginge ebenfalls). Getestet: 12.3.4 (frischer Import aller Schema-Dateien, Upgrade einer 10.11-Datenbank, alle Server-Tests inkl. ASan) und 10.11. 11.8 liegt dazwischen, nicht eigens getestet. **10.6 erhält seit Juli 2026 keine Updates mehr**; Rolling-Versionen (z. B. 12.1, 13.x) nur wenige Monate. FreeBSD-Pakete: `mariadb118-server`, `mariadb123-server`.
- **`sql_mode=NO_ENGINE_SUBSTITUTION` wird empfohlen** (`[3d-08]`): Bis `[F-12a]` fehlten mit dem MariaDB-Standard (`STRICT_TRANS_TABLES …`) alle Einträge in `log.loginlog2` und `db` konnte `item_proto`/`mob_proto` nicht spiegeln. Beide Ursachen sind behoben (`[2b-12]`, 22.12.2026); im Strict-Modus laufen alle Server-Testreihen ohne SQL-Fehler. Für den Live-Betrieb bleibt `NO_ENGINE_SUBSTITUTION` die Empfehlung, bis der Projektinhaber entscheidet (nicht jeder Code-Pfad ist getestet; im Strict-Modus geht eine Abfrage mit unerwartetem Wert ganz verloren statt gekürzt zu werden).
- **Proto-Spiegel:** `db` schreibt beim Start `item_proto.txt`/`mob_proto.txt` per `REPLACE` in `player.item_proto`/`player.mob_proto` – nur für externe Werkzeuge, das Spiel liest diese Tabellen nicht. Namensspalten seit Nachtrag `[F-12a]` 64 Zeichen; bestehende Datenbanken: `srv:sql/migration/f12a_proto_namen_64.sql` einmal ausführen. `mob_proto.size` ist `NULL`, wenn das Feld in `mob_proto.txt` leer ist (derzeit bei allen Mobs).
- **Bestenlisten `player.highscore`** (`[2b-16]`, 24.12.2026): fehlte im Schema; genutzt von `highscore.register`/`highscore.show` (Quest) und der Angel-Event-Bestenliste. Spalten `board varchar(20)`, `pid int unsigned`, `value int`, Schlüssel `(board, pid)` (für `REPLACE`). Bestehende Datenbanken: `srv:sql/migration/2b16_highscore.sql` einmal ausführen (nur `CREATE TABLE IF NOT EXISTS`, bei laufendem Server möglich). Seit Block A (24.12.2026): `highscore.show` gibt die Top 10 als Chatzeilen aus (`[2c-15]`); Angel-Event-Tafeln werten „höher ist besser“ (längster Fisch, `[2a-26]`).
- **Pflicht-Migrationen `schema_migration`** (`[F-16]`, seit `[R2-07]` für alle): Abschnitt 5a. Zu `[F-16]`: `f16_inventory_4pages.sql` verschiebt das Gürtel-Inventar (`item` `INVENTORY` 152..167 → 224..239) und Schnellleisten-Einträge darauf; Feldaufteilung STRUKTUR Kap. 4.17.
- **Upgrade einer bestehenden Datenbank:** Server (`db`, `game`) sauber beenden → Backup (Abschnitt 6) → neue MariaDB-Version installieren und starten → einmal `mariadb-upgrade` → Server starten. In 3d mit 10.11 → 12.3.4 geprobt: alle 57 Spieltabellen „OK“.
- Zugriff: nur die Prozesse `db` (Lesen/Schreiben der Spielerdaten) und `game` (Login, Logs, einige direkte Abfragen) verbinden sich zur Datenbank. Spieler haben keinen direkten DB-Zugang.

## 2. Zugangsdaten und Rechte

- **Standard-Zugangsdaten ersetzen** (`[2d-05]`): Die mitgelieferten SQL-Zugangsdaten in `srv:share/conf/game.txt` und `db.txt` sind öffentlich bekannt (stehen im Repo). Vor dem Live-Betrieb eigene, lange Passwörter setzen – in MariaDB **und** in beiden Dateien. **Längen (seit 25.12.2026, `[F-03]`-Nachtrag):** Passwort bis 255 Zeichen, Benutzer bis 128, Host bis 255, Datenbankname bis 64; ein Passwort mit Leerzeichen in `game.txt` in `"…"` setzen, in `db.txt` keine Leerzeichen (die Zeile steht dort schon in Anführungszeichen). Zu lange Felder brechen den Start mit einer Meldung ab, die nur das Feld nennt (STRUKTUR 4.7).
- **Startwarnung (seit 24.12.2026, Block B):** `game` und `db` prüfen beim Start jeden SQL-Eintrag (`ACCOUNT_SQL`/`PLAYER_SQL`/`COMMON_SQL`/`LOG_SQL` bzw. `SQL_ACCOUNT`/`SQL_PLAYER`/`SQL_COMMON`/`SQL_HOTBACKUP`) und schreiben nach `syserr` und `syslog`:
  - `SECURITY WARNING: <Eintrag>: SQL password is <Grund> - set your own password (Documents/db.md, section 2)`, Gründe: `empty`, `shorter than 12 characters`, `equal to the user name`, `equal to the example value shipped in share/conf`;
  - `SECURITY WARNING: <Eintrag>: SQL user is root - use a user with rights on the game databases only …`;
  - `SECURITY WARNING: ADMINPAGE_PASSWORD is the example value shipped in share/conf/game.txt …` (nur `game`).

  Mit den ausgelieferten Dateien erscheint die erste Warnung (Gründe „kürzer als 12“ und „Beispielwert“) für alle acht Einträge – **erst eigene Zugangsdaten beseitigen sie**. Der Vergleich mit dem Beispielwert läuft über einen SHA-256-Hash (`src/common/credential_check.h`); kein Passwort und keine Passwortlänge erscheint im Log. Der Server startet trotz Warnung (Testumgebungen); im Live-Betrieb darf keine dieser Zeilen im `syserr` stehen. Prüfen: `grep "SECURITY WARNING" channels/*/syserr.log channels/*/*/syserr.log`.
- **Eigene DB-Benutzer statt „alle Rechte“:** `sql/Readme.txt` empfahl früher einen Benutzer mit allen Server-Rechten. Besser:
  - ein Benutzer für `db`/`game` mit `SELECT, INSERT, UPDATE, DELETE` auf `account`, `common`, `log`, `player` **und `SELECT` auf `hotbackup`** (kein `GRANT`, kein `FILE`, kein `SUPER`, kein `DROP`). **In 3d getestet** (MariaDB 12.3.4): Login, Charakter, Warp, 65 GM-Befehle, 51 Härtungsprüfungen fehlerfrei. Ohne Recht auf `hotbackup` wartet `db` beim Start endlos („Access denied … to database 'hotbackup'“) – die Datenbank wird nur für die Verbindung gebraucht, Hotbackup ist im Code abgeschaltet. Beispiel-Befehle (ohne Passwort): `srv:sql/Readme.txt`;
  - ein getrennter Admin-Benutzer nur für Wartung/Migrationen, nur von `localhost`;
  - ein Nur-Lese-Benutzer für die spätere Homepage-Statistik bzw. ein Benutzer mit genau den Rechten, die Registrierung/Login der Homepage brauchen.
- **Zugangsdaten nicht in Git:** Die echten `game.txt`/`db.txt` der Live-Server gehören nicht ins öffentliche Repo (z. B. eigene, nicht eingecheckte Kopie oder Umgebungs-spezifische Datei). Passwörter regelmäßig und bei jedem Personalwechsel im Team erneuern.
- **`ADMINPAGE_PASSWORD`** (kein DB-Passwort, aber gleiche Datei): mindestens 16 Zeichen, der Server warnt sonst beim Start (`syslog` und seit Block B auch `syserr`; zusätzlich Warnung, wenn es der ausgelieferte Beispielwert ist; `[2d-05]`, `[2d-07]`, `[2d-12]`).
- **Server nicht als `root`, DB-Benutzer nicht `root`:** `game`/`db` warnen beim Start, wenn ein SQL-Eintrag den MariaDB-Benutzer `root` verwendet. Seit Block B (`[4b-12]`) erben Kindprozesse keine MySQL-Verbindungen mehr (close-on-exec), und Quests können keine Prozesse/Dateien mehr öffnen (`[3c-06]`) – beides ersetzt keine eingeschränkten Rechte.

## 3. Netzwerk

- **MariaDB nur lokal:** Das Beispiel `srv:sql/my.cnf` bindet seit 2d an `127.0.0.1` (`[2d-05]`). Wenn Datenbank und Spielserver auf demselben Rechner laufen, so lassen; Port 3306 in der Firewall schließen.
- **DB-Server-Port 9000** (Prozess `db`, nicht MariaDB): bindet an `BIND_IP` (Standard `127.0.0.1`); unter Linux/Windows wurde das vor 2d ignoriert (`[2d-11]`, behoben). Von außen nie freigeben.
- **Admin-Ports 13000/13xxx** (`ADMIN_PORT` je Auth/Kern, seit `[2d-12]`, kein DB-Port, gleiche Regel): nur an `127.0.0.1` gebunden, nie in der Firewall öffnen; Fernzugriff für Admin-Werkzeuge per SSH-Tunnel (`STRUKTUR.md` Kap. 4.7). `ADMINPAGE_PASSWORD` ist dort für jeden Befehl außer `IS_SERVER_UP` Pflicht.
- **Datenbank auf anderem Rechner** (`[3b-02]`): Dann muss die Verbindung verschlüsselt werden.
  - MariaDB mit TLS-Zertifikat betreiben (`require_secure_transport=ON`), DB-Benutzer mit `REQUIRE SSL`.
  - Server mit `DEFAULT_SSL_VERIFY_SERVER_CERT ON` bauen (oder später einen eigenen Konfigurationsschlüssel einführen); heute bewusst `OFF`, weil eine MariaDB ohne TLS sonst nicht erreichbar ist (getestet in 3b).
  - Zusätzlich Firewall: Port 3306 nur für die IPs der Spielserver.

- **Anmeldeverfahren des DB-Benutzers (`[3d-04]`):** Standard ist `mysql_native_password` (SHA1-basiert). Ab MariaDB 11.6 (also 11.8/12.3) kann der Server-Benutzer stattdessen mit `IDENTIFIED VIA parsec USING PASSWORD('…')` oder `IDENTIFIED VIA ed25519 USING PASSWORD('…')` angelegt werden (Passwort wird nicht mehr als SHA1-Hash gespeichert; serverseitig ggf. `INSTALL SONAME 'auth_parsec'`). Der eingebaute Treiber beherrscht beide seit 3d (mit einem Testprogramm gegen 12.3.4 geprüft, mit `db`/`game` selbst noch nicht).

## 4. Passwörter der Spieler (Konten)

- **Stand seit `[F-05a]` (25.12.2026):** Passwörter werden als **Argon2id** gespeichert (libsodium `crypto_pwhash_str`, String `$argon2id$v=19$m=65536,t=2,p=1$<Salz>$<Hash>`, 97 Zeichen; Parameter und Salz stehen im String). Die Auth prüft **im eigenen Prozess** in Worker-Threads (`src:src/game/auth_password.cpp`, `src:src/common/password_hash.h`); die Abfrage an MariaDB enthält **nur den Login-Namen**, nie das Passwort. MySQL-`PASSWORD()` wird vom Server nicht mehr benutzt (MariaDB 12.3 und MySQL 8 ohne `PASSWORD()` gehen damit beide). Ablauf und Konfiguration: STRUKTUR Kap. 4.14.
- **Vorher** (`[3b-03]`, bis `main`/`ki` vor `[F-05a]`): `SELECT PASSWORD('<Passwort>'),password,… FROM account WHERE login=…` mit `strcmp` – doppeltes SHA1 ohne Salz, Klartext-Passwort im SQL-Text (General-/Slow-Query-Log, Prozessliste, SQL-Fehlerzeilen im `syserr`).
- **Spalte:** `account.password` `varchar(255)`, Zeichensatz `ascii`, Sortierung `ascii_bin` (`srv:sql/account.sql`). **Bestehende Datenbanken:** einmal `srv:sql/migration/f05a_account_password_argon2id.sql` (Backup vorher, mehrfach ausführbar). Ohne Migration laufen Logins weiter, aber kein Hash wird umgestellt (`syserr`: „AUTH_PASSWORD: account.password is too narrow …“).
- **Alte Konten** (`*` + 40 Hex aus `PASSWORD()`): werden weiter angenommen – die Auth rechnet `PASSWORD()` lokal nach (`*` + HEX(SHA1(SHA1(pw))), Vergleich in konstanter Zeit) – und **beim ersten erfolgreichen Login** auf Argon2id umgestellt (`UPDATE account SET password='<neu>' WHERE id=… AND password='<alt>'`; die Bedingung auf den alten Wert lässt eine inzwischen geänderte Spalte, z. B. durch eine Website, unberührt). Ebenso werden `$argon2i$`-Werte und Argon2id-Werte mit anderen Parametern umgestellt (`crypto_pwhash_str_needs_rehash`), z. B. nach einer Anhebung von `AUTH_PASSWORD_OPSLIMIT`. Stand prüfen (nur Anzahlen): `SELECT LEFT(password, 10), COUNT(*) FROM account.account GROUP BY 1;`.
- **Neue Konten:** nicht mehr mit `PASSWORD('…')` anlegen. Werkzeug **`pwhash`** (wird mit dem Server gebaut, `build/bin/pwhash` bzw. `pwhash.exe`): `./pwhash --sql <login> > neu.sql` (fragt das Passwort zweimal ohne Echo, nie als Argument), dann `mariadb -u <admin-benutzer> -p account < neu.sql`, Datei löschen. `--delete-code <7–13 Ziffern>` setzt `social_id` (letzte 7 Ziffern = Löschcode für Charaktere), sonst wird ein zufälliger 7-stelliger Code angezeigt. Neues Passwort für ein Konto: `./pwhash --update <login>`. Nur den Hash: `./pwhash`. Prüfen: `pwhash --verify` (stdin: Zeile 1 gespeicherter Wert, Zeile 2 Passwort). Login wie die Auth nur `a–z`/`0–9`, 2–30 Zeichen; Passwort 1–16 Zeichen (der Client sendet höchstens 16), ASCII empfohlen (Umlaute kodiert die Konsole evtl. anders als der Client). Die mitgelieferte Zeile `admin` in `account.sql` hat noch das Altformat → vor dem Live-Betrieb mit `pwhash --update admin` ein eigenes Passwort setzen. Gleiches Format für eine spätere Website: PHP `password_hash($pw, PASSWORD_ARGON2ID)` (verifizierbar, Standardparameter von PHP werden beim nächsten Login auf die Server-Parameter umgestellt) oder libsodium.
- **Parameter** (`srv:share/conf/game.txt`, in der `CONFIG` der Auth überschreibbar): `AUTH_PASSWORD_OPSLIMIT: 2`, `AUTH_PASSWORD_MEMLIMIT_MB: 64` (libsodium `INTERACTIVE`, Empfehlung für interaktive Logins; gemessen ≈ 60–70 ms je Prüfung), `AUTH_PASSWORD_THREADS: 2` (höchstens so viele wie CPU-Kerne; Speicher je Thread = `MEMLIMIT_MB`), `AUTH_PASSWORD_QUEUE: 256`, `AUTH_PASSWORD_PER_IP: 4`. Volle Warteschlange oder zu viele Prüfungen einer Adresse → Antwort `FULL` (Client: „zu viele Spieler“), zählt nicht als Fehlversuch. `pwhash --opslimit/--memlimit-mb` für abweichende Werte (sonst stellt die Auth beim Login um).
- **Logs:** Passwort und Hash erscheinen nicht in `syslog`/`syserr` (nur Konto-ID und Format, z. B. „password hash upgraded (legacy-mysql -> argon2id)“); SQL-Fehler-/Langsam-Zeilen zeigen Werte nach `password=` als `***`. Im MariaDB-General-Log steht beim Umstellen der neue und alte **Hash** (kein Passwort) – General-Log im Live-Betrieb ohnehin nicht einschalten.
- Login-Sperre bei Fehlversuchen ist aktiv: `LOGIN_FAIL_LIMIT` 10, `LOGIN_BLOCK_TIME` 60 s (`[2d-10]`); seit `[F-05a]` zählt ein falsches Passwort auch, wenn der Client während der Prüfung trennt.
- **Registrierung im Client (`[F-05b]`, 26.12.2026):** neues Paket über die verschlüsselte Auth-Verbindung, Hash im Server (Argon2id, Worker-Threads), E-Mail eindeutig, Konto startet `UNCONF` bis zur Bestätigung per Mail – Regeln und Vertrag mit der Website: Abschnitt 4a. Website (`[W-01]`, `[1e-01a]`) mit demselben Format.
- **Lager-/Item-Mall-Passwort (seit `[G-11]` Teil 2, 30.12.2026, Run2 B5):** `player.safebox.password` (`varchar(128)`) enthält **HMAC-SHA-256** statt Klartext: `sb1$<Schlüssel-ID 8 hex>$<Salz 32 hex>$<MAC 64 hex>` (110 Zeichen). Schlüssel = **Pepper** aus `db.txt` `SAFEBOX_PASSWORD_PEPPER` (steht nie in der Datenbank), Eingabe = `"m2sb1"` | `account_id` | Salz (16 Byte, neu bei jedem Speichern) | Passwort. Geprüft und gehasht nur in `db` (`src:src/db/SafeboxPassword.cpp`), Vergleich in konstanter Zeit (`sodium_memcmp`).
  - **Bedrohungsmodell:** (a) Nur die Datenbank (Dump, Backup, SQL-Zugang) gelangt nach außen → ohne Pepper ist aus dem Hash nichts zu erraten (HMAC mit 256-Bit-Schlüssel), auch kein Vergleich zwischen Konten (Salz, `account_id` im MAC). (b) Datenbank **und** `db.txt` → ein Passwort mit höchstens 6 Zeichen ist offline ratbar, egal mit welchem Verfahren: 10⁶ Ziffernfolgen kosten auch mit Argon2id (INTERACTIVE ≈ 65 ms) nur Stunden auf einem Rechner. Wer `db.txt` lesen kann, hat in der Regel ohnehin den Server. (c) Raten im Spiel → Fehlversuchssperre `[G-01]`/`[R2-02]` (5 Fehler → 10 min, jetzt über alle Kerne).
  - **Warum kein Argon2id:** kein Sicherheitsgewinn für ein 6-Zeichen-Geheimnis (siehe b), aber die Prüfung liefe im einzigen Hauptthread von `db` und hielte bei jeder Eingabe alle Kerne an (65 ms; Worker wie `[F-05a]` wären ein großer Umbau für keinen Gewinn). HMAC kostet Mikrosekunden.
  - **Pepper:** einmal zufällig erzeugen (`openssl rand -hex 32`, mindestens 32 Zeichen), in `db.txt` eintragen (`SAFEBOX_PASSWORD_PEPPER = <wert>`), **nie ändern**, sicher sichern (getrennt vom DB-Backup), nie ins Repository. Leer → `SECURITY WARNING` in `syserr`/`syslog` beim Start; die Hashes entstehen dann ohne Server-Geheimnis (Schlüssel-ID `00000000`) und werden nach dem späteren Setzen eines Peppers beim nächsten richtigen Eingeben umgestellt. Ein **geänderter** oder entfernter Pepper macht vorhandene Hashes unprüfbar: `syserr` „hashed with another SAFEBOX_PASSWORD_PEPPER (key id …, configured …)“, Eingabe wird abgelehnt, **zählt nicht** als Fehlversuch; Abhilfe: alten Pepper zurück oder Passwort des Kontos zurücksetzen (`UPDATE player.safebox SET password='' WHERE account_id=…` = 000000).
  - **Altbestand:** Werte mit höchstens 6 Zeichen sind Klartext alter Programme; sie werden exakt verglichen und beim ersten richtigen Eingeben (Lager, Item-Mall, Ändern) durch den Hash ersetzt (gleiche SQL-Warteschlange wie Lesen/Ändern, `OrderedQuery`; `syslog` „safebox password converted to a hash“, ohne Wert). Wer nie wieder öffnet, behält Klartext – Stand ohne Werte: `SELECT COUNT(*) FROM player.safebox WHERE password <> '' AND LENGTH(password) <= 6;`. Leer/NULL bzw. keine Zeile = Standardpasswort `000000` wie bisher (bleibt leer, kein Hash).
  - **Groß-/Kleinschreibung:** überall **exakt** (bisher: Öffnen/Mall exakt, `/safebox_change_password` ohne Beachtung, `[G-01]`). Wer beim Ändern das alte Passwort in anderer Schreibweise eingibt, bekommt jetzt „falsch“ – mit der beim Öffnen gültigen Schreibweise geht es wie immer.
  - **Logs:** weder Passwort noch Hash noch Pepper in `syslog`/`syserr` (geprüft in `tests/suites/secret/b5.py`). Die Kerne loggen von `/safebox_password`, `/mall_password`, `/safebox_change_password` nur den Befehlsnamen (`COMMAND:`); `log.command_log` erfasst nur GM-Befehle (`gm_level` ≥ `GM_LOW_WIZARD`), diese drei sind Spielerbefehle (`cmd.cpp`).
  - **Zurück zu alten Programmen** (nach der Umstellung): alte `db` vergleicht den Hash als Klartext → umgestellte Lager sind zu. Vorher `UPDATE player.safebox SET password='' WHERE LENGTH(password) > 6;` (Passwörter zurück auf 000000) und Spieler informieren.
- **Fehlversuchssperre über alle Kerne (`[R2-02]`, 30.12.2026):** `db` zählt falsche Lager-/Mall-Passwörter und abgelehnte Charakter-Löschungen je Konto (`src:src/db/SecretGuard.cpp`), Grenzen weiter aus `game.txt`/`CONFIG` der Kerne (`SAFEBOX_PASSWORD_FAIL_LIMIT`/`_BLOCK_TIME`, `DELETE_CODE_FAIL_LIMIT`/`_BLOCK_TIME`). Laufende Sperren stehen in `player.secret_lock` (`account_id`, `secret` 0 = Lager-Passwort, 1 = Löschcode, `locked_until` als Zeit der Datenbank) und überstehen einen Neustart von `db`; Zähler unterhalb der Grenze nicht (ein Neustart bringt höchstens `FAIL_LIMIT − 1` Versuche, kann aber von Spielern nicht ausgelöst werden). Abgelaufene Zeilen löscht `db` selbst (Start, alle 10 min). Sperre von Hand aufheben: `DELETE FROM player.secret_lock WHERE account_id=…` **und** `db` neu starten (die Sperre steht auch im Speicher von `db`); Kerne, denen `db` die Sperre schon gemeldet hat, lehnen bis zu deren Ablauf weiter selbst ab (Neustart des Kerns oder abwarten).
- Charakter-Löschcode = letzte 7 Ziffern von `account.social_id` – weiter **Klartext** (nicht Teil von B5: der Wert kommt aus der Registrierung/Website und dem Werkzeug `pwhash --delete-code`; eigener Punkt `[G-11]` Teil 3 in TODO). Seit `[G-05]` nicht mehr im `syslog`.

## 4a. Registrierung und E-Mail-Bestätigung – Vertrag Server ↔ Website/Mailer (seit `[F-05b]`)

> Verbindlich für die Website (`[W-01]`) und ihren Mailer. Server-Seite: STRUKTUR Kap. 4.15. Schema: `srv:sql/account.sql`, bestehende DBs `srv:sql/migration/f05b_account_registration.sql` (Backup vorher, mehrfach ausführbar). **Konto auf der Website = Spielkonto** (dieselbe Zeile in `account.account`).

**Spalten in `account.account`**
- `login` varchar(30), eindeutig, **klein gespeichert**. Neue Konten (Client und Website): `^[a-z0-9]{4,16}$` (Eingabe darf Großbuchstaben enthalten, wird vor Prüfung/Speichern klein gemacht – der Login macht dasselbe). Bestehende Konten mit 2–3 oder 17–30 Zeichen funktionieren weiter.
- `password` Argon2id-String (`$argon2id$v=19$m=65536,t=2,p=1$…`, libsodium `crypto_pwhash_str` bzw. PHP `password_hash($pw, PASSWORD_ARGON2ID, ['memory_cost'=>65536,'time_cost'=>2,'threads'=>1])`; andere Parameter stellt die Auth beim nächsten Login um). **Regeln für neue Passwörter:** 8–16 Zeichen (der Client sendet beim Login höchstens 16 – `PASSWD_MAX_LEN`; längere Passwörter bräuchten eine Protokolländerung in Client **und** Server), nur druckbares ASCII `0x20–0x7E`, mindestens ein Buchstabe **und** eine Ziffer, darf den Login-Namen nicht enthalten (ohne Groß-/Kleinschreibung).
- `email` varchar(64) **NULL** (= keine Adresse, alte Konten), **eindeutig** (Index `email`, Sortierung `ascii_general_ci` → Groß-/Kleinschreibung egal). Immer `trim` + **klein** speichern. Regeln: 6–64 Zeichen, genau ein `@`; lokaler Teil 1–64 Zeichen aus `a-z 0-9 . _ % + -`, nicht mit `.` beginnend/endend, kein `..`; Domain mindestens zwei Teile mit `.`, jeder Teil 1–63 Zeichen `a-z 0-9 -`, nicht mit `-` beginnend/endend, letzter Teil ≥ 2 Buchstaben. Nur ASCII (Spalte `ascii`; keine Umlaut-Domains). Doppelte Adresse → Ablehnung „E-Mail bereits vergeben“ (Datenbank erzwingt es zusätzlich; bei gleichzeitigen Anlagen gewinnt die erste, die zweite bekommt Fehler 1062 → als „vergeben“ melden).
- `status` varchar(8): **`UNCONF`** = registriert, E-Mail **nicht bestätigt** – die Auth lehnt den Login (nach richtigem Passwort) mit `UNCONF` ab (Client: „Bitte bestätige zuerst deine E-Mail-Adresse.“), solange `REGISTER_EMAIL_CONFIRM: 1` (Standard). `OK` = aktiv. Andere Werte (`BLOCK` …) wie bisher. **Bestehende Konten bleiben `OK`** (Migration ändert keinen Status).
- `social_id` varchar(13): Löschcode für Charaktere = letzte 7 Ziffern. Die Registrierung im Client erzeugt einen zufälligen 7-stelligen Code und zeigt ihn einmal an; die Website soll ebenso einen 7-stelligen Zufallscode (`random_int(0, 9999999)`, mit Nullen auf 7 Stellen) setzen und anzeigen. `create_time` = `NOW()` bei Anlage.

**Tabelle `account.account_mail_queue`** (schreibt der **Server** bzw. die Website; verschickt der **Mailer**)

| Spalte | Bedeutung |
|---|---|
| `id` | int unsigned, fortlaufend |
| `account_id` | → `account.id` (Fremdschlüssel, `ON DELETE CASCADE`) |
| `type` | `verify` = Bestätigungsmail nach der Registrierung (einziger Typ, den der Server anlegt; die Website darf für „erneut senden“ ebenfalls `verify` anlegen). **Erweiterung der Website (`[W-01]`):** zusätzlich `pwreset`, `email_change`, `email_notice` – deren Tokens liegen in der website-eigenen Tabelle `web_tokens` (DB `sw2_web`), nicht in `account_verification`. Spalte ist `varchar(16)` ohne Liste/CHECK; der Server legt nur `verify` an und liest/löscht keine Zeilen, andere Typen stören ihn nicht. Von Hand bestätigen (`pwhash --confirm`) storniert nur `verify`-Zeilen. |
| `email` | Adresse zum Zeitpunkt der Anlage (klein) |
| `language` | Sprache für den Mailtext (`en`, `de`, … – Client-Sprache bei der Registrierung, wenn sie in `LOCALE_LANGUAGES` der Auth steht, sonst deren Standardsprache) |
| `status` | `pending` (neu) → `sending` (vom Mailer beansprucht) → `sent` / `failed`; `cancelled` = nicht mehr nötig |
| `attempts`, `locked_at`, `sent_at`, `last_error` | Verwaltung des Mailers (`last_error` nie mit Token) |

Der Server legt **keinen Token** an und speichert nirgends einen Klartext-Token. Bei `REGISTER_EMAIL_CONFIRM: 0` legt er keine Zeile an (Konto sofort `OK`).

**Tabelle `account.account_verification`** (schreibt **nur der Mailer/die Website**)

| Spalte | Bedeutung |
|---|---|
| `account_id` | → `account.id` (`ON DELETE CASCADE`) |
| `purpose` | `register` |
| `token_hash` | `char(64)` `ascii_bin`, eindeutig: **SHA-256 (klein, hex) des Token-Strings** – PHP `hash('sha256', $token)`, SQL `SHA2('<token>', 256)` |
| `created_at`, `expires_at` | Gültigkeit **24 Stunden** ab Erzeugung |
| `used_at` | gesetzt beim Bestätigen (danach ungültig) |

**Token:** 32 Zufallsbytes (`random_bytes(32)`), als 64 Zeichen Hex klein (`bin2hex`) = Token-String. Der Klartext existiert **nur im Speicher des Mailers und in der Mail** (Link `{BASE_URL}/verify?token=<64 hex>`), nie in der Datenbank oder in Logs.

**Ablauf Mailer** (z. B. PHP-CLI per Cron, jede Minute):
1. Kandidaten: `SELECT id FROM account_mail_queue WHERE status='pending' OR (status='sending' AND locked_at < NOW() - INTERVAL 10 MINUTE) ORDER BY id LIMIT 20`.
2. Je Zeile beanspruchen: `UPDATE account_mail_queue SET status='sending', locked_at=NOW(), attempts=attempts+1 WHERE id=? AND (status='pending' OR (status='sending' AND locked_at < NOW() - INTERVAL 10 MINUTE))` – nur bei 1 geänderter Zeile weiter (mehrere Mailer möglich).
3. Konto prüfen: `SELECT status, email FROM account WHERE id=?` – nicht mehr `UNCONF` oder andere Adresse → `status='cancelled'`.
4. (nur `type='verify'`; andere Typen nach den Regeln der Website) Token erzeugen, alte unbenutzte Tokens des Kontos löschen (`DELETE FROM account_verification WHERE account_id=? AND used_at IS NULL` – betrifft nur Bestätigungs-Tokens, nicht `web_tokens`), `INSERT INTO account_verification (account_id, purpose, token_hash, expires_at) VALUES (?, 'register', ?, NOW() + INTERVAL 24 HOUR)`.
5. Mail senden (Sprache `language`, Link mit Token). Erfolg → `status='sent', sent_at=NOW()`; Fehler → `status = IF(attempts >= 5, 'failed', 'pending')`, `last_error` (ohne Token), Token-Zeile wieder löschen.

**Ablauf Bestätigung** (`{BASE_URL}/verify?token=…`): Token muss `^[0-9a-f]{64}$` sein, sonst Fehlerseite. In einer Transaktion: `SELECT id, account_id FROM account_verification WHERE token_hash=SHA-256(token) AND purpose='register' AND used_at IS NULL AND expires_at > NOW() FOR UPDATE` → `UPDATE account SET status='OK' WHERE id=? AND status='UNCONF'` → `UPDATE account_verification SET used_at=NOW() WHERE id=?` → Commit. Abgelaufen/unbekannt → Hinweis + „Mail erneut senden“. Ein gesperrtes Konto (`BLOCK`) wird durch Bestätigen **nicht** entsperrt (Bedingung `status='UNCONF'`).

**Erneut senden / Aufräumen (Website):** „erneut senden“ legt für ein `UNCONF`-Konto eine neue `verify`-Zeile an (Rate-Limit der Website, z. B. 1 je 5 min und 5 je Tag). Empfehlung: unbestätigte Konten nach 7 Tagen löschen (`DELETE FROM account WHERE status='UNCONF' AND create_time < NOW() - INTERVAL 7 DAY` – Warteschlange und Tokens fallen per Fremdschlüssel mit weg; frei gewordene Namen/Adressen sind wieder registrierbar). Erledigte Warteschlangen-Zeilen (`sent`/`cancelled`/`failed`) nach 30 Tagen löschen.

**Bis die Website existiert:** Konto von Hand bestätigen – `./pwhash --confirm <login>` gibt die passende SQL-Zeile aus (`… | mariadb -u <admin-benutzer> -p account`), oder direkt `UPDATE account.account SET status='OK' WHERE login='<login>' AND status='UNCONF'; UPDATE account.account_mail_queue q JOIN account.account a ON a.id=q.account_id SET q.status='cancelled' WHERE a.login='<login>' AND q.type='verify' AND q.status IN ('pending','sending');` (`srv:sql/Readme.txt` Abschnitt 5). Alternativ vorübergehend `REGISTER_EMAIL_CONFIRM: 0` (neue Konten sofort `OK`, `UNCONF`-Konten dürfen sich dann anmelden).

**Abwägung Auskunft („Name/E-Mail vergeben“):** Die Registrierung meldet „Name vergeben“ und „E-Mail vergeben“ ausdrücklich (Benutzbarkeit). Der Login-Name verrät nichts Neues (der Login unterscheidet schon immer `NOID`/`WRONGPWD`); „E-Mail vergeben“ verrät, dass zu einer Adresse ein Konto existiert. Begrenzt durch die Rate-Limits (`REGISTER_IP_*`, `REGISTER_GLOBAL_PER_MINUTE`, STRUKTUR 4.15). Spätere Alternative ohne Auskunft: Antwort „Mail gesendet“ und an die vorhandene Adresse eine Hinweis-Mail (neuer `type` im Mailer) – nicht umgesetzt.

## 5. SQL-Injection und Datenqualität

- Alle 176 Abfragen mit Zeichenketten wurden in 2b geprüft (`[2b-02]`): Namen über `check_name`, Freitexte über `EscapeString`. Einzige Lücke (`BlockChat`) behoben.
- Für neue Features (Registrierung, HWID-Bann `[F-01]`, GM-Gruppen `[F-02]`): nur escapte Werte oder vorbereitete Abfragen (Prepared Statements) verwenden.
- Positionsbasierte Zugriffe (`row[n]`) und `SELECT *` sind verbreitet: Spalten nie ohne Prüfung umsortieren oder entfernen (`[1e-03]`).
- **Wertebereich an den Code anpassen:** `player.exp` war `int(11)`, der Server schreibt aber uint32 (`exp = %u`, ab Stufe 99/100 bis 2.500.000.000). Ohne Strict-Modus wurde still auf 2.147.483.647 gekappt (EXP-Verlust beim Neu-Einloggen), im Strict-Modus wäre das ganze Speichern des Spielers abgelehnt worden. Seit `[F-07b]` `int(10) unsigned`; bestehende DBs: Migration `sql/migration/f07b_player_exp_unsigned.sql`.

## 5a. Migrationen und Startprüfung (`[R2-07]`, `[G-12]`, 29.12.2026)

Vollständige Übersicht (Reihenfolge, Voraussetzungen, Ablauf): `srv:sql/migration/README.md`.

| Datenbank | Pflicht-Einträge in `<db>.schema_migration` | geprüft von |
|---|---|---|
| `account` | `f05a_account_password_argon2id`, `f05b_account_registration` | Auth |
| `player` | `2b16_highscore`, `b5_safebox_password_hash`, `f07b_player_exp_unsigned`, `f12a_proto_namen_64`, `f15_won`, `f16_inventory_4pages`, `g16_player_deleted` | `db` |

- Eine Tabelle je Datenbank: jeder Prozess nutzt seine vorhandene Verbindung, eine zurückgespielte Sicherung bringt ihren Stand mit.
- Neue Installation: `account.sql`/`player.sql` enthalten Tabelle und Einträge.
- Bestehende Datenbank: Server beenden → Backup → `register_existing.sql` → die als `FEHLT` genannten Skripte → neue Programme. Keine Einträge von Hand setzen.
- Fehlt ein Eintrag: `syserr` `[R2-07]` nennt die Dateien, Exit-Code 1.
- Optional/empfohlen, ohne Eintrag: `5c_log_innodb.sql` (erst nach dem Update von `game`), `3d_engine_innodb_VORSCHLAG.sql`, `1e_unused_tables_columns.sql`.

## 6. Sicherung (Backup) und Wiederherstellung

- **Regelmäßige Sicherung** aller vier Datenbanken, z. B. täglich:
  - `mariadb-dump --single-transaction --routines --databases account common log player` (konsistent im laufenden Betrieb), oder
  - `mariabackup` für große Datenbestände (schneller, physische Sicherung).
- **Aufbewahrung:** mehrere Generationen (z. B. 7 tägliche, 4 wöchentliche), mindestens eine Kopie auf einem anderen Rechner/Speicher; Sicherungen verschlüsseln, wenn sie das Haus verlassen.
- **Wiederherstellung regelmäßig testen** (in eine Test-Datenbank einspielen und Server dagegen starten – lokal so schon in 1e/2a geübt).
- **Vor jeder Migration Sicherung** (z. B. `srv:sql/migration/1e_unused_tables_columns.sql`, `srv:sql/migration/f05a_account_password_argon2id.sql`).
- **Binärlog** (`log_bin`) aktivieren, wenn eine Wiederherstellung auf einen genauen Zeitpunkt möglich sein soll (z. B. nach einem Dupe-Bug, `[F-03]`).
- Die Tabelle `account.gametime*` (altes Bezahlmodell) ist nur noch für eine mögliche Homepage im Schema (`[1e-01a]`) – bei der Homepage-Planung entscheiden.
- **Won (`[F-15]`):** Spalte `player.won` (`int unsigned`, 0 … 999.999, auch in `player_deleted`; Migration `srv:sql/migration/f15_won.sql`, **vor** den neuen Programmen ausführen). Bewegungen stehen in `log.log` (`WON_FROM_YANG`, `WON_TO_YANG`, `EXCHANGE_WON_GIVE/TAKE`, `SHOP_WON_BUY/SELL`, `WON_GM_SET`, `OVERFLOW_WON`); für die Website (Charakterprofil) lesbar wie `gold`.
- **Archiv gelöschter Charaktere (`[G-16]`):** `db` kopiert vor jedem Löschen die Zeile aus `player.player` nach `player.player_deleted` (ohne die Tabelle lässt sich nichts löschen; Migration `srv:sql/migration/g16_player_deleted.sql`). Nur die Charakterzeile – Gegenstände und Quest-Flags werden gelöscht (Wiederherstellung dafür nur aus dem Backup). Die Tabelle wächst unbegrenzt und enthält `ip` und `account_id` → Aufbewahrungsfrist festlegen (Datenschutz). Neue Spalte in `player` → auch in `player_deleted` und in `c_szPlayerArchiveColumns`.

## 7. Betrieb und Überwachung

- **Log-Tabellen wachsen unbegrenzt** (`log`-Datenbank): Aufbewahrungsfrist festlegen und alte Einträge regelmäßig archivieren/löschen (oder Partitionierung nach Monat). Für Dupe-Untersuchungen (`[F-03]`) Item-/Gold-Logs ausreichend lange behalten.
- `command_log` (GM-Befehle) nicht löschen, solange Teammitglieder aktiv sind; später mit GM-Gruppe (`[F-02]`).
- Beim Beenden noch offene SQL-Ergebnisse werden nicht freigegeben (`[4b-02]`, kein Datenverlust, nur Speicher).
- Server sauber herunterfahren (SIGTERM), damit `db` den Cache in die Datenbank schreibt – nie per `kill -9` (getestet in 2a: Speicherung beim Shutdown funktioniert).
- **MariaDB selbst nie hart beenden:** Seit 15.12.2026 sind `account`, `common` und `player` vollständig InnoDB (transaktional, absturzsicher; Entscheidung Projektinhaber, `[3d-09]`). Seit 22.12.2026 (Schritt 5c, `[5c-03]`) ist auch `log` in `log.sql` vollständig InnoDB. Bestehende Datenbanken: Teil A von `srv:sql/migration/3d_engine_innodb_VORSCHLAG.sql` und – **nach dem Update der `game`-Programme** – `srv:sql/migration/5c_log_innodb.sql` je einmal ausführen (Backup vorher). Bis dahin gilt für eine alte Aria/MyISAM-`log`-Datenbank: nach harten Abbrüchen können Tabellen als „crashed“ markiert sein (in 3d beobachtet), prüfen/reparieren mit `mariadb-check --auto-repair --databases log`.
- **`log` auf InnoDB – Schreiblast (`[5c-02]`, `[5c-14]`):** `src/game/log.cpp` schreibt ohne `INSERT DELAYED` (ging nur auf MyISAM) über einen eigenen SQL-Thread; das Spiel wartet nie auf das Log. InnoDB schreibt jede Zeile als eigene Transaktion: gemessen (MariaDB 10.11, schneller Datenträger, eine Verbindung) 358 µs je Zeile gegen 148 µs mit MyISAM + `DELAYED`; im Server `sql.log.exec` 0,9–1,0 ms statt 0,5–0,6 ms, Warteschlange ≤ 3. Auf langsamen Platten ohne Schreibcache ist der Durchsatz je Verbindung geringer – bei sehr hoher Log-Last `sql.log.queue_depth` (`PERF_LOG`) beobachten; Abhilfe `innodb_flush_log_at_trx_commit=2` (alle Datenbanken, bis zu 1 s Verlust nur bei Stromausfall/OS-Absturz) oder gebündeltes Schreiben (Code).
- MariaDB-Updates einspielen (Sicherheitsfixes), Connector im Server ist auf 3.4.12 (`[3b-04]`).

## 8. Offene Punkte (Kurzliste)

| ID | Thema | Status |
|---|---|---|
| `[2d-05]` | Eigene Zugangsdaten setzen, Rechte einschränken | offen – Projektinhaber (seit 24.12.2026 Startwarnung in `syserr`/`syslog`, solange Beispielwerte, kurze Passwörter oder `root` verwendet werden) |
| `[3b-02]` | TLS, falls DB auf anderem Rechner | bewertet, bei Bedarf |
| `[3b-03]` / `[F-05]` | Passwort-Hashing Argon2id (Website, Client, DB) | Server + DB erledigt (`[F-05a]`, 25.12.2026); Registrierung im Client erledigt (`[F-05b]`, 26.12.2026, Abschnitt 4a); bestehende DBs: Migrationen `f05a_account_password_argon2id.sql` und `f05b_account_registration.sql` – Projektinhaber; Website `[W-01]` offen |
| `[1e-01a]` | `gametime*`-Tabellen | Entscheidung bei Homepage |
| `[4b-02]` | SQL-Ergebnisse beim Beenden | Schritt 4b |
| `[3d-05]` / `[3d-08]` | MariaDB 11.8/12.3 LTS, `sql_mode`, getestete Rechteliste | erledigt (Doku), Umsetzung Projektinhaber |
| `[3d-09]` / `[5c-03]` | Engines vereinheitlichen (InnoDB): Teil A (`common`/`player`) 3d, Teil B (`log`) 5c | umgesetzt; bestehende DBs: Migrationsskripte ausführen – Projektinhaber |
| `[5c-14]` | Log-Schreiblast auf InnoDB bei sehr vielen Logzeilen | beobachten, bei Bedarf Einstellung/Code |
| `[G-11]` / `[R2-02]` | Lager-Passwort gehasht (HMAC + Pepper), Sperren über alle Kerne | erledigt 30.12.2026 (Run2 B5); bestehende DBs: Migration `b5_safebox_password_hash.sql`, `SAFEBOX_PASSWORD_PEPPER` setzen – Projektinhaber; Löschcode (`social_id`) weiter Klartext (`[G-11]` Teil 3) |
| `[2b-12]` | `loginlog2.is_gm` immer 0, Proto-Spiegel abgeschnitten | erledigt (F-12a + Nachtrag); bestehende DBs: Migration `f12a_proto_namen_64.sql` – Projektinhaber |
| `[2d-17]` | GM-Rechtedatei `CMD` wird nicht geladen | erledigt (23.12.2026), `conf/CMD` wird gelesen |
| `[2d-19]` | `gmlist.mAuthority` ohne Rang `WIZARD` | offen, Entscheidung Projektinhaber (mit `[F-02]`) |
| `[2b-16]` | Tabelle `player.highscore` fehlte | erledigt (24.12.2026); bestehende DBs: Migration `2b16_highscore.sql` – Projektinhaber |
| `[2b-19]` | Gildenmitglied: Löschen/Einfügen auf getrennten Verbindungen | erledigt (24.12.2026), eine Warteschlange (`m_mainSQL`) |
| `[F-07b]` | `player.exp` vorzeichenbehaftet, EXP ab Stufe 100 gekappt | erledigt (25.12.2026); bestehende DBs: Migration `f07b_player_exp_unsigned.sql` – Projektinhaber |
| – | Backup-Konzept, Log-Aufbewahrung | vor dem Live-Betrieb einrichten |
| `[F-15]` | Spalte `player.won` (zweite Geldbörse) | Migration `f15_won.sql` – Projektinhaber, vor dem Einspielen von `db`/`game` |
