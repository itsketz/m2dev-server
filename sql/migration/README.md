# Datenbank-Migrationen – Gesamtübersicht (`[G-12]`, `[R2-07]`)

Stand 31.12.2026 (B5: Nr. 9, `[G-11]` Teil 3: Nr. 10), Branch `ki`. Nur für **bestehende** Datenbanken. Eine **neue Installation** aus `sql/account.sql`, `common.sql`, `log.sql`, `player.sql` enthält bereits alles (auch die Einträge in `schema_migration`) und braucht keines dieser Skripte.

## 1. Pflicht-Migrationen (ohne Eintrag startet der Server nicht)

Reihenfolge von oben nach unten. „Nötig ab“ = Commit in `m2dev-server-src`, ab dem die Programme die Änderung voraussetzen.

| # | Datei | DB | Zweck | Setzt voraus | Mehrfach ausführbar | Server stoppen | Nötig ab | Geprüft von |
|---|---|---|---|---|---|---|---|---|
| 1 | `f05a_account_password_argon2id.sql` | `account` | `account.password` auf `varchar(255)` (Argon2id) | – | ja | empfohlen (Auth) | `193fc96` | Auth (`game_auth`) |
| 2 | `f05b_account_registration.sql` | `account` | E-Mail eindeutig/NULL, `account_mail_queue`, `account_verification` | 1 | ja | empfohlen (Auth) | `b9445f5` | Auth |
| 3 | `2b16_highscore.sql` | `player` | Tabelle `highscore` (`highscore.register/show`, Angel-Event) | – | ja | nein | alle `ki`-Stände (Code nutzt die Tabelle, sie fehlte im Schema) | `db` |
| 4 | `f12a_proto_namen_64.sql` | `player` | Namensspalten der Proto-Spiegel auf 64 Zeichen | – | ja | ja | `df38ab5` | `db` |
| 5 | `f07b_player_exp_unsigned.sql` | `player` | `player.exp` vorzeichenlos (Stufe 99+) | – | ja | ja | `5167e68` | `db` |
| 6 | `g16_player_deleted.sql` | `player` | Archiv `player_deleted` (ohne sie kein Charakter löschbar) | – | ja | nein | `e1a7cd1` | `db` |
| 7 | `f15_won.sql` | `player` | `player.won`, `player_deleted.won` | (6, falls `player_deleted` noch fehlt: 6 übernimmt `won` sonst nicht vorab – beide Reihenfolgen gehen) | ja | ja | `89b70e4` | `db` |
| 8 | `f16_inventory_4pages.sql` | `player` | Gürtel-Inventar und Schnellleiste auf neue Feldnummern (4 Inventarseiten) | – | ja (Eintrag sperrt Wiederholung) | **ja, mit den alten Programmen beenden** | `273bc7c` (Client zusammen aktualisieren) | `db` |
| 9 | `b5_safebox_password_hash.sql` | `player` | `safebox.password` auf `varchar(128)` (Lager-Passwort als HMAC-Hash, `[G-11]`), Tabelle `secret_lock` (Sperren über alle Kerne, `[R2-02]`). Klartext-Passwörter werden von der neuen `db` beim ersten richtigen Eingeben umgestellt; dafür in `db.txt` `SAFEBOX_PASSWORD_PEPPER` setzen (nie ändern) | – | ja | empfohlen; `db` **und** `game` danach zusammen tauschen | `489fbe9` | `db` |
| 10 | `g11c_delete_code_hash.sql` | `account` | Spalte `account.delete_code_hash` (`varchar(128)` ascii_bin, NULL): Charakter-Löschcode als HMAC-Hash (`[G-11]` Teil 3). Klartext-Codes in `social_id` gelten weiter und werden von der neuen `db` beim ersten richtigen Löschen umgestellt (SQL allein kann nicht hashen – Pepper nur in der Konfiguration); dafür `DELETE_CODE_PEPPER` in `db.txt` **und** `game.txt` (Auth) und in der Website-Konfiguration gleich setzen (nie ändern) | 2 | ja | empfohlen; `db`, `game` (alle Kerne + Auth) und `pwhash` danach zusammen tauschen | `43762b8` | Auth |

Jedes Skript trägt sich **am Ende** in `schema_migration` **seiner** Datenbank ein (`INSERT IGNORE`; nur erreicht, wenn der `mariadb`-Client vorher auf keinen Fehler gestoßen ist – Skripte deshalb mit `mariadb < datei.sql` ausführen, ohne `--force`).

## 2. Empfohlene und optionale Migrationen (werden nicht geprüft, kein Eintrag)

| Datei | DB | Zweck | Wann | Mehrfach ausführbar |
|---|---|---|---|---|
| `5c_log_innodb.sql` | `log` | `log` auf InnoDB | empfohlen; **erst nach** dem Update von `game` (alte Programme schreiben `INSERT DELAYED`). Die neuen Programme laufen auch ohne. | ja (Tabellen werden jedes Mal neu geschrieben) |
| `3d_engine_innodb_VORSCHLAG.sql` (Teil A) | `common`, `player` | InnoDB (Entscheidung 15.12.2026) | empfohlen, Server gestoppt, **vor** Nr. 6 (damit `player_deleted` InnoDB wird) | ja (wie oben) |
| `1e_unused_tables_columns.sql` | `log`, `player` | ungenutzte Tabellen/Spalten entfernen | optional; vorher prüfen, ob externe Werkzeuge sie lesen; Datenverlust in den entfernten Objekten | ja |

## 3. Bestehende Datenbank aktualisieren

1. Alle Kerne, Auth und `db` beenden (mit den **alten** Programmen).
2. Backup aller Datenbanken: `mariadb-dump --single-transaction --routines --databases account common log player > backup.sql`
3. `mariadb -u <admin-benutzer> -p < register_existing.sql` – erkennt bereits eingespielte Migrationen (über `information_schema`) und trägt sie ein. Die Ausgabe nennt je Pflicht-Migration `eingetragen` oder `FEHLT`.
4. Die als `FEHLT` genannten Skripte in der Reihenfolge aus Tabelle 1 ausführen (optionale nach Wunsch, siehe Tabelle 2).
5. Kontrolle: `register_existing.sql` noch einmal ausführen – alle zehn Zeilen `eingetragen`.
6. Neue Programme `db` und `game` (zusammen, Client passend) einspielen und starten; danach ggf. `5c_log_innodb.sql` (Server dafür wieder beenden).

`register_existing.sql` trägt `f16_inventory_4pages` **nie** ein: die Migration verschiebt nur Daten und ist am Schema nicht erkennbar. Ein Eintrag entsteht nur durch das Skript selbst (oder `player.sql` bei einer Neuinstallation). **Keine Einträge von Hand setzen**, um den Start zu erzwingen.

Eine eigene „Baseline“ für Neuinstallationen ist nicht nötig: die Einträge stehen in `account.sql`/`player.sql`. Ein Skript, das ungeprüft alles als eingespielt markiert, gibt es absichtlich nicht.

## 4. Die Startprüfung

- `schema_migration` (`name`, `applied_at`) gibt es **je Datenbank** (`player`, `account`): jeder Prozess fragt nur die Datenbank ab, mit der er ohnehin verbunden ist, und eine zurückgespielte Sicherung einer Datenbank bringt ihren Stand mit.
- `db` prüft beim Start `player`, die Auth (`game` mit `AUTH_SERVER`) prüft `account`. Spielkerne prüfen nicht (ohne `db` laufen sie nicht).
- Fehlt etwas: `syserr` mit `[R2-07]` und der Liste der fehlenden Dateien, Prozess endet mit Code 1.
- Geprüft wird der **Eintrag**, nicht das Schema selbst. Wer einzelne Tabellen aus einer alten Sicherung zurückspielt, muss die betroffenen Skripte erneut ausführen.
- Rechte: der Server-Benutzer braucht nur `SELECT` (vorhanden); Migrationen und `register_existing.sql` mit einem Admin-Benutzer ausführen.

## 5. Neue Migration anlegen

Skript (idempotent, am Ende `INSERT IGNORE` in `schema_migration`) → Name in `src/common/schema_migrations.h` (`m2dev-server-src`) → Erkennung und Ergebniszeile in `register_existing.sql` → Änderung **und** Eintrag in `sql/player.sql` bzw. `account.sql` → Zeile in Tabelle 1.
