# Run2check – zweiter Gesamtaudit aller vier Repos (29.12.2026)

> Reiner Prüfbericht – **keine** Code-, Daten- oder Konfigurationsänderung. Liegt inhaltsgleich in allen vier Repos unter `Documents/Run2check.md` (Branch `ki`). TODO/DONE wurden bewusst **nicht** geändert.
> Auftrag (Projektinhaber 29.12.2026 15:27): „Prüfe die gesamten 4 repos nochmals auf Security, Leaks, Errors und Modernisierung, sowie Deadcode. Gib anschließend final unter Documents/Run2check.md aus mit Lösungsansatz und Vorgehensweise und optimalem Agent“.
> Geprüfter Stand (`ki`): `m2dev-server-src@315d4ad`, `m2dev-server@6aa2436`, `m2dev-client-src@bdb0502`, `m2dev-client@7fb04bc4`. `main` unverändert: `ff37302` / `baece27` / `1fa22c8` / `565a4a0`.
> Grundlage (nicht erneut gemeldet): `src:Documents/AUDIT.md`, `audit_gesamt_2026-12-27.md` (Run 1, `[G-01]`…`[G-17]`), `STRUKTUR.md`, `DONE.md`, `TODO.md`, `db.md`; `cl-src:Documents/` `AUDIT`/`STRUKTUR`/`DONE`/`TODO`, `client_design.md`, `audit_client_2026-12.md`. Seit Run 1 erledigt und hier nur nachgeprüft: `[G-01]`…`[G-06]`, `[G-16]`, `[G-17]`, `[F-15]` (Won), `[F-16]` (4 Inventarseiten), `[F-17]` (k-Schreibweise), `[F-18]` (Handel 4 × 6), `[C-DESIGN-a…j]`, Maximalstufe 115.
> Kürzel: `src:` = `m2dev-server-src`, `srv:` = `m2dev-server`, `cl-src:` = `m2dev-client-src`, `cl:` = `m2dev-client`. Neue IDs `[R2-nn]`; bekannte Punkte mit ihrer TODO-ID.
> Modell: Claude Opus 5.5. Werkzeuge nur in der Arbeitsumgebung (`/tmp/run2/`), nichts im Repo installiert.

---

## 0. Umfang, Methode, Grenzen

**Methode / Werkzeuge (Versionen):**
| Bereich | Werkzeug | Lauf |
|---|---|---|
| Server-Code seit Run 1 | `git diff 2f62df3..315d4ad -- src` (26 Dateien, +963/−65) vollständig gelesen; dazu gezielt Paket-Handler (`MYSHOP`, `EXCHANGE`, `SHOP`), Privatladen, Lager, Löschcode, Item-Award | statisch |
| Client-Code seit Run 1 | `git diff 3df8c4c..bdb0502 -- src` (C++), `git diff 8381c54f..7fb04bc4` (38 Python-Dateien) | statisch |
| Laufzeit Server | eigene Builds clang 18.1.3: Release (`RelWithDebInfo`), ASan+UBSan (`-fsanitize=address,undefined`), TSan; Test-MariaDB (`/tmp/mdb`), Laufzeit `/tmp/rt` (db, auth, Kanal 1 Kerne 1–3), vorhandene Testreihen `/tmp/f18/t` (Handel 4×6), `/tmp/f15/t` (Won ta–td), `/tmp/f16/t` (4 Seiten), `/tmp/stb5/reg5.sh` (Admin-Port, Last, Fuzz), `/tmp/f03` (Dupe), `/tmp/g16`, `/tmp/gfix/t`, `/tmp/f05b` (Registrierung), `/tmp/n6`, `/tmp/f04a/b`, `/tmp/f07b`, `/tmp/tc/fuzz.py` | durchgeführt, Kap. 3 |
| C/C++ statisch | cppcheck 2.13.0 (`--enable=warning,performance,portability,unusedFunction`), Muster-Suche (`sprintf`/`strcpy`/`atoi`/`new`/`delete`), `#ifdef`-Analyse (nie definierte Schalter), MSVC-Warnliste aus dem letzten Server-CI-Log (`[F-18]`-Lauf, 378 eindeutige Stellen) | statisch |
| Python (Client) | pyflakes 4.1.0, vulture 2.16, bandit 1.9.4, Import-/Layout-Graph (eigenes Skript), Locale-Schlüsselprüfung (`/tmp/gfix/cl/keycheck_all.py`, 17 Sprachen), `cl-src:tools/design/check_assets.py`, `cl-src:tools/python/test_moneyinput.py` (89 Fälle, OK) | statisch |
| Abhängigkeiten | Websuche 29.12.2026 (python.org, mariadb.com, GitHub-Release-Spiegel) | – |

**Grenzen:** kein Windows-Lauf (weder Client noch Windows-Server; Client nur statisch/CI-Log); kein FreeBSD-Lauf; Website nicht in den Repos; nicht jeder der ~70 `CG`-Handler wurde neu gelesen (Schwerpunkt: Code seit Run 1 und klassische Metin2-Angriffsflächen); cppcheck ohne Projektkonfiguration bricht in Dateien mit Makros (`M2_FORMAT_ARG`, Lua-Registrierung, `libthecore`) mit `syntaxError` ab – dort ist `unusedFunction` unvollständig; Lua/FreeType-Versionen nicht erneut online geprüft (Upstream-Hosts in Run 1 gesperrt).

---


## 1. Kurzfazit

**Gesamt: 🟠 ORANGE** – ein **kritischer**, von jedem Spieler auslösbarer Serverfehler (`[R2-01]`, in Run 2 mit ASan zum Absturz gebracht) muss **vor Live-Betrieb** behoben werden; er betrifft bestehenden Upstream-Code, nicht die neuen Features. Die seit Run 1 neu dazugekommenen Features (`[F-15]` Won, `[F-16]` 4 Inventarseiten, `[F-17]` k-Schreibweise, `[F-18]` Handel 4 × 6) sind sauber gebaut: Grenzprüfungen (Won ≤ `WON_MAX`, 64-Bit-Rechnung vor jeder Buchung, `display_pos`/Feldnummern als `static_assert`, Preis-Steuer ganzzahlig), kein neuer Speicher-/Dupe-Fehler in den Laufzeittests (alle Suiten PASS, kein ASan/UBSan-Treffer außer dem absichtlich ausgelösten `[R2-01]`). Abhängigkeiten sind aktuell, keine CVE. Übrige Befunde sind Betriebsrisiken (Migrationsprüfung `[R2-07]`), kleine `db`-Leaks (`[R2-05]`, `[G-16a]`), Infrastruktur (Tests nicht im Repo, `[R2-15]`) und Dead Code / Modernisierung.

| Kategorie | kritisch | hoch | mittel | niedrig | Hinweis | Summe |
|---|---|---|---|---|---|---|
| Security | 1 (`R2-01`) | 0 | 0 | 2 (`R2-02`, `R2-03`) | 1 (`R2-04`) | 4 |
| Leaks | 0 | 0 | 0 | 2 (`R2-05`, `G-16a`) | 1 (`R2-06`) | 3 |
| Errors | 0 | 0 | 1 (`R2-07`) | 3 (`R2-08`, `R2-09`, `R2-10`) | 4 (`R2-11`–`R2-14`) | 8 |
| Modernisierung | 0 | 0 | 1 (`R2-15`) | 0 | 3 (`R2-16`–`R2-18`) | 4 |
| Dead Code | 0 | 0 | 0 | 1 (`R2-19`) | 2 (`R2-20`, `R2-21`) | 3 |
| **Summe** | **1** | **0** | **3** | **8** | **11** | **22** |

Dazu alle bekannten offenen Punkte aus Run 1 / TODO (unverändert gültig, hier nur wo berührt nachgeprüft): `[A-01]` (Client nie gestartet), `[3c-05]` (alter `qc`), `[2d-05]` (Zugangsdaten), `[G-02]`/`[G-04b]`/`[G-07]`–`[G-15]`, `[G-11]` Teil 2, `[2d-c1]`, `[F-04]` u. a.

---

## 2. Priorisierter Handlungsplan

### Sofort (vor dem nächsten öffentlichen Test)
1. **`[R2-01]` KRITISCH** – Stack-Überlauf im Privatladen (Preisliste) absichern: `bCount`/`display_pos`/Preislisten-Index begrenzen. Von jedem Spieler mit einem Seidenbündel auslösbar, Kern stürzt ab. **Opus 5.5, hoch.** (S)

### Vor Live-Betrieb
2. **`[R2-07]` MITTEL** – Start-/Migrationsprüfung auf **alle** Pflicht-Migrationen erweitern (sonst „Unknown column 'won'“ nach vergessener `f15`). Mit `[G-12]` (Migrationsübersicht). **Sonnet 5.5, hoch.** (S–M)
3. **`[R2-15]` MITTEL** – Laufzeit-Testreihen und ein ASan-CI-Job ins Repo (`src:tests/`), ohne Zugangsdaten; LSan-Unterdrückungsdatei; `test_moneyinput.py` in den Client-CI. **Opus 5.5, hoch.** (M–L)
4. **`[A-01]`** (bekannt, Sofort laut Run 1) – `ki`-Client erstmals bauen/starten (CI-Artefakt, Packs, Windows-Starttest); danach die Python-Aufräum-/Fix-Punkte (`[R2-08]`–`[R2-11]`, `[R2-19]`, `[1b-15]`).
5. **`[3c-05]`**, **`[2d-05]`**, **`[2d-12]`**, **Migrationen** (bekannte Sofort-Punkte Run 1) unverändert gültig.

### Bald
6. **`[R2-05]` + `[G-16a]`** – zwei kleine `db`-Leaks (Item-Award, Player-Delete) freigeben. **Sonnet 5.5, mittel.** (XS, ein Schritt)
7. **`[R2-02]` + `[G-11]` Teil 2** – Zweitgeheimnisse gehasht speichern und die Fehlversuchssperre kern­übergreifend/persistent machen. **Opus 5.5, mittel.** (M) – ✅ erledigt 30.12.2026 (B5; Lager-Passwort gehasht, Sperren über alle Kerne und `db`-Neustarts; Löschcode-Hash offen als `[G-11]` Teil 3).
8. **`[R2-04]`** – Ladenpreis-Rechnung 64-bit. **Sonnet 5.5, mittel.** (S, mit `[R2-01]`)

### Später / optional
9. `[R2-06]` Exit-Reste aufräumen oder unterdrücken (mit `[R2-15]`); `[R2-16]` alte C-APIs → RAII/`std::format` (modulweise); `[R2-03]` Client-Link-Parsing absichern; `[R2-08]`–`[R2-11]`, `[R2-19]`–`[R2-21]` Dead Code / kleine Fehler; `[R2-13]` Compiler-Warnungen (C4456/C4702) durchsehen; `[R2-14]` `AUDIT.md` als historisch kennzeichnen; `[R2-18]` Python-3.14-Stil; `[R2-17]` Abhängigkeiten – nur beobachten. Dazu bekannte Später-Punkte (`[G-04b]`, `[G-10]`, `[G-13]`, `[U-05]` …).

### Entscheidung Projektinhaber
- `[R2-02]`/`[G-11]`: Zweitgeheimnisse jetzt hashen (Protokoll-/Migrationsaufwand) oder zurückstellen? → entschieden 29.12.2026 („ja weiter mit b4 und b5“), umgesetzt in B5.
- `[R2-19]`: unreferenzierte Client-Module/Layouts (Auktion, Angeln-Fenster, Event-Taskbars) löschen oder als „bewusst behalten“ markieren?
- `[R2-15]`: Tests ins Haupt-Repo (`src:tests/`) oder in ein eigenes Test-Repo?

---

## Vorgeschlagene Bündel (je ein TODO-Schritt, „ein Schritt nach dem anderen“)
| Bündel | Befunde | Agent | Dateien (Konfliktvermeidung) | Reihenfolge |
|---|---|---|---|---|
| **B1** | `[R2-01]` (+ `[R2-04]`) | Opus 5.5, hoch | `src/game/input_main.cpp`, `char.cpp`, `shop.cpp`, `src/db/ClientManager*.cpp` | **zuerst** (Sicherheit) |
| **B2** | `[R2-07]` + `[G-12]` | Sonnet 5.5, hoch | `src/db/ClientManager.cpp`, `srv:sql/migration/*`, `sql/player.sql`/`account.sql`, `db.md` | nach B1 (andere Dateien, parallel möglich) |
| **B3** | `[R2-15]` (+ `[R2-06]` Supp., `[G-13]`) | Opus 5.5, hoch | `src:tests/`, `.github/workflows/`, `cl-src:.github/workflows/` | parallel zu B1/B2, vor großen Fixes fertig |
| **B4** | `[R2-05]` + `[G-16a]` | Sonnet 5.5, mittel | `src/db/ClientManager.cpp`, `ClientManagerPlayer.cpp`, `ItemAwardManager.cpp` | nach B2 (gleiche Dateien → nicht parallel zu B2) |
| **B5** | `[R2-02]` + `[G-11]` (2) | Opus 5.5, mittel | `src/db/ClientManager*.cpp`, `src/game/net_guard.*`, `char.cpp`, Migration | nach B4 |
| **B6** | `[R2-08]`,`[R2-09]`,`[R2-10]`,`[R2-11]`,`[R2-19]`,`[G-07]`,`[1b-15]` (Client-Aufräumen) | Sonnet/Haiku 5.5, niedrig | `cl:assets/**` (nur Client) | nach `[A-01]` (Starttest) |
| **B7** | `[R2-13]` C4456/C4702, `[R2-20]`,`[R2-21]` Dead Code Server | Sonnet 5.5, mittel | breit über `src/game`,`src/db` | spät, eigener Schritt |

B1, B2, B3 berühren verschiedene Dateien und können parallel von drei Agenten laufen; B4/B5 nacheinander (gleiche `db`-Dateien). Client-Bündel B6 erst nach `[A-01]`.
## 4. Befunde im Einzelnen

### 4.1 Security

#### `[R2-01]` KRITISCH – Stack-Überlauf beim Öffnen eines Privatladens mit Seidenbündel (Preisliste ohne Obergrenze) · **NEU** · Sofort · **in Run 2 mit ASan ausgelöst (Kern abgestürzt)**
- **Kategorie:** Security (Speicherfehler, Absturz durch Spieler, Schreibzugriff hinter Puffer). **Bereich:** `src:` `game`.
- **Beleg:** `src:src/game/input_main.cpp` Z. 3137–3163 (`CInputMain::MyShop`): `p->bCount` (BYTE, bis 255) wird nur gegen die Paketlänge geprüft, nicht gegen `SHOP_HOST_ITEM_MAX_NUM` (40). `src:src/game/char.cpp` `CHARACTER::OpenMyShop` Z. 653–707 füllt `itemkind[vnum]` für jede angebotene Sorte; Z. 742–756 (nur wenn der Spieler ein Seidenbündel 71049 hat) schreibt `header.aPriceInfo[idx]` (Z. 750–751) für **jede** Sorte – `aPriceInfo` hat nur `SHOP_PRICELIST_MAX_NUM` = 40 Einträge (`src:src/common/tables.h` Z. 975, `length.h` Z. 31), `header` ist eine lokale Stack-Variable (Z. 742). Die Grenze 40 greift erst danach in `CShop::SetShopItems` (`src:src/game/shop.cpp` Z. 83) – zu spät. Seit `[F-16]` hat das Inventar 180 Felder (vorher 90), > 40 verschiedene Sorten sind leicht erreichbar.
- **Nachweis (Run 2, 29.12.2026, ASan-Build):** PoC `/tmp/run2/poc_pricelist.py` (ein Konto, 1 Seidenbündel, 45 verschiedene Materialien 30000–30044, selbst gebautes `CG::MYSHOP`): Kern `channel1_core1` **abgestürzt** (nach dem Paket nur noch `db` und `game_auth` am Leben). AddressSanitizer: `stack-buffer-overflow`, `WRITE of size 4` in `CHARACTER::OpenMyShop` `char.cpp:751` – „`[480, 805) 'header'` … Memory access at offset 805 overflows this variable“ (`/tmp/run2/post/poc_asan/ubsan.17386`). Repro deterministisch.
- **Auswirkung:** Jeder Spieler mit einem Seidenbündel (im Spiel beschaffbar) und ≥ 41 verschiedenen Gegenständen bringt mit einem Paket den ganzen Spiel-Kern zum Absturz: **alle Spieler des Kerns getrennt**, ungespeicherte Stände gehen verloren (Dupe-/Rollback-Fenster), Betrieb gezielt störbar. Geschrieben werden Vnum und Preis des Angreifers direkt hinter den Puffer – bei weiter gefülltem Stack ist Schlimmeres (bis Codeausführung) nicht ausgeschlossen; Stack-Schutz/ASLR mindern das, verhindern den Absturz aber nicht. Der normale Client schickt höchstens 40 Einträge – das schützt nicht, da der Angreifer das Paket selbst baut.
- **Lösungsansatz:** (1) `CInputMain::MyShop`: `bCount > SHOP_HOST_ITEM_MAX_NUM` → Paket verwerfen + `HackLog`; (2) `OpenMyShop`: am Anfang `if (bItemCount > SHOP_HOST_ITEM_MAX_NUM) return;` (doppelte Absicherung); (3) Preisliste nur bis `SHOP_PRICELIST_MAX_NUM` füllen (`idx < …`), `byCount = idx`; (4) `display_pos` (< `SHOP_HOST_ITEM_MAX_NUM`) ausdrücklich prüfen.
- **Vorgehensweise:** Änderung in `input_main.cpp` und `char.cpp` (nur Server, Protokoll unverändert, kein Client-Update). Test: PoC mit 41/45/60 Sorten gegen ASan-Build → kein Bericht, Laden wird abgelehnt (Log), Kern läuft; Regression `/tmp/f15/t/td.py` (Won-Preise), `/tmp/tc/actions.py`, Fuzz `game`. `db`-Seite (`MYSHOP_PRICELIST_UPDATE`) prüft `byCount` ebenfalls gegen 40 (zusätzlich absichern).
- **Aufwand:** S. **Optimaler Agent:** Opus 5.5, hoch – Speicherfehler im Paketpfad, Exploit-Test mit ASan nötig. Parallel zu allem außer `[R2-04]` (gleiche Datei `char.cpp`/`shop.cpp`), berührt `src/game/input_main.cpp`, `src/game/char.cpp`, optional `src/db/ClientManager*.cpp` (Preisliste).
- **Abhängigkeiten:** keine. **Status:** ✅ erledigt (29.12.2026, Bündel B1: `src@d62fde9`; DONE „`[R2-01]`/`[R2-04]`“; PoC gegen ASan-Build: Anfrage abgelehnt, Kern läuft; Regressionstest `/tmp/b1/t_b1.py`). Zusätzlich behoben: `display_pos` 40–44 schrieb hinter `CShop::m_itemVector`, `db` speicherte Preislisten mit genau 40 Sorten nie. ⚑ Projektinhaber: `game` + `db` einspielen.

#### `[R2-02]` NIEDRIG – Fehlversuchssperren (Lager-Passwort, Löschcode) gelten nur je Spiel-Kern · **NEU** · Bald
- **Bereich:** `src:` `game` (`[G-01]`/`[G-05]`-Nachprüfung).
- **Beleg:** `src:src/game/net_guard.cpp` (Run-1-Fix): `s_mapSecretFail[SECRET_MAX]` ist ein prozesslokales `std::unordered_map` (Z. 46); kein Abgleich über `db` oder P2P. Jeder Kern (`srv:channels.py`: 4 Kanäle × 3 Kerne + Kanal 99) zählt eigene Fehlversuche; Neustart setzt alle Zähler zurück.
- **Auswirkung:** Die Sperre „5 Fehler → 10 min“ multipliziert sich mit der Zahl der erreichbaren Kerne (Kanalwechsel). Rechnung bei rein numerischem Lager-Passwort (6 Ziffern): ein Kern ≈ 10⁶ / 5 × 10 min ≈ 3,8 Jahre für alle Werte, 13 Kerne ≈ 107 Tage (Mittel ~53 Tage); Löschcode (7 Ziffern) ×10. Mit Kontozugang und viel Geduld also machbar, aber auffällig (`hack_log` je Sperre) – deshalb NIEDRIG. Gleiches gilt für `COMMAND_RATE_*` (je Verbindung, gewollt).
- **Lösungsansatz:** Zähler in die `db` verlagern (ein Prozess für alle Kerne; neues `GD`/`DG`-Paar oder Feld in `ClientHandleInfo`) **oder** bei Sperrbeginn per P2P an alle Kerne verteilen; alternativ Sperre in `account` speichern (übersteht Neustart).
- **Vorgehensweise:** Entwurf in `db` (`ClientManager.cpp` – Prüfung schon dort, `RESULT_SAFEBOX_LOAD`/`__RESULT_PLAYER_DELETE`), game fragt nur noch Ergebnis; Test mit zwei Kernen (`/tmp/gfix/t/g01.py`, `g05.py` auf Kern 1 und 2 im Wechsel).
- **Aufwand:** M. **Optimaler Agent:** Opus 5.5, mittel – Protokoll `game`↔`db`, Sicherheitslogik. Parallel zu `[R2-01]` (andere Dateien), nicht zu `[G-11]`-Teil 2 (gleiche Stellen) – am besten **zusammen mit `[G-11]` Teil 2** in einem Schritt.
- **Abhängigkeiten:** `[G-11]` (2). **Status:** ✅ erledigt (30.12.2026, Bündel B5 zusammen mit `[G-11]` Teil 2: `src@489fbe9`, Tests `src@6dfb888`, `srv@0782dc8`; DONE „`[R2-02]`/`[G-11]`“; CI `52641312269`). `db` zählt die Fehlversuche aller Kerne (`src/db/SecretGuard.cpp`), Grenzen weiter aus `game.txt`/`CONFIG`, laufende Sperren überstehen `db`-Neustarts (`player.secret_lock`); Lager-Passwort als HMAC-SHA-256 mit Pepper. Test `tests/suites/secret/b5.py` (CI): 4 Fehler auf Kern 1 + 1 auf Kern 2 → Sperre, Kern 1 danach von `db` abgelehnt; gleiches für den Löschcode. Löschcode selbst weiter Klartext (`[G-11]` Teil 3). ⚑ Projektinhaber: Migration `b5_safebox_password_hash.sql`, `SAFEBOX_PASSWORD_PEPPER` setzen, `db` + `game` zusammen einspielen.

#### `[R2-03]` NIEDRIG – Client: Item-Links im Chat werden ohne Fehlerbehandlung zerlegt · **NEU** · Später
- **Bereich:** `cl:` Python.
- **Beleg:** `cl:assets/root/uitooltip.py` Z. 2172–2198 (`SetHyperlinkItem`: `int(vnum, 16)`, `int(rests.pop())` ohne `try`), aufgerufen beim Klick auf einen Link (`cl:assets/root/game.py` Z. 1278–1286, `uichat.py` Z. 361–367, `interfacemodule.py` Z. 337–342). Der Link-Text kommt von anderen Spielern.
- **Auswirkung:** Ein manipulierter Link (z. B. `item:zz:…`) löst beim Anklicken eine Python-Ausnahme aus (Eintrag in `syserr.txt`, Tooltip fehlt). Kein Absturz, keine Codeausführung (kein `eval`; geprüft: `exec` nur in `system.py` für Pack-Dateien und in `intrologin.py` Z. 676 nur im Debug-Modus).
- **Lösungsansatz:** `try/except ValueError` um das Zerlegen, unbekannte vnum (`item.SelectItem` schlägt fehl) still ignorieren; optional Länge/Tokenzahl schon in `chat.GetLinkFromHyperlink` (C++) prüfen.
- **Vorgehensweise:** nur `uitooltip.py`; Test: pyflakes, Tooltip-Simulation mit Attrappen (`tools/design/preview.py` hat keine Link-Szene – kleiner Unit-Test mit Stub-Modulen), Windows-Probe im Chat.
- **Aufwand:** S. **Optimaler Agent:** Sonnet 5.5, niedrig – lokal begrenzte Python-Änderung. Parallel zu allen Server-Punkten; nicht gleichzeitig mit anderen Änderungen an `uitooltip.py`.
- **Status:** NEU.

#### `[R2-04]` HINWEIS – Preisrechnung im Laden 32-bit mit Vorzeichen-Casts · **NEU** · Später
- **Beleg:** `src:src/game/shop.cpp` Z. 238–244: `DWORD dwPrice = r_item.price; if (it->second) dwPrice *= 3; if (ch->GetGold() < (int) dwPrice)`; Z. 323 `PointChange(POINT_GOLD, -(int) dwPrice)`. Heute ungefährlich: Privatläden rufen `AddGuest(…, false)` (`char.cpp` Z. 5151), d. h. kein ×3; Privatladen-Summe < `GOLD_MAX` (`OpenMyShop` Z. 592–603); NPC-Preise klein. Ein Preis ≥ 2³¹ würde negativ und den Käufer **gutschreiben**.
- **Lösungsansatz:** Preis als `int64_t` rechnen, `price × 3` und Vergleich in 64 Bit, vor `PointChange` auf `GOLD_MAX` begrenzen (wie `[F-03a]`-Prüfung).
- **Aufwand:** S. **Optimaler Agent:** Sonnet 5.5, mittel – mechanisch, aber Geldpfad (Regression `/tmp/f15/t/td.py`, `/tmp/f03/dup.py`). **Nach `[R2-01]`** (gleiche Dateien in Nachbarschaft) oder im selben Schritt.
- **Status:** ✅ erledigt (29.12.2026, mit `[R2-01]` in Bündel B1, `src@d62fde9`): `CShop::Buy`/`CShopEx::Buy` Preis × 3 in 64 Bit, < `GOLD_MAX`, Steuer 64-bit.

**Nachgeprüft ohne neuen Befund (Security):**
| Bereich | Prüfung 29.12.2026 | Ergebnis |
|---|---|---|
| `[F-15]` Handel Won (`ExchangeSub::CG::WON_ADD`) | `input_main.cpp` Z. 1266–1282: `arg1 ≤ WON_MAX`, Partner-Grenze 64-Bit; `CExchange::AddWon` (Bestand, Annahme zurücksetzen), `Check` (Bestand bei Abschluss), `Accept` (64-Bit-Grenze beider Seiten **vor** jeder Buchung), `Done` (Buchung + Log) | in Ordnung |
| `[F-15]` Privatladen Won (`TShopItemTable.won_price`) | `OpenMyShop` Z. 608–629 (je Preis ≤ `WON_MAX`, Summe 64-Bit), `CShop::Buy` (Preis ≤ `WON_MAX`, Bestand, Verkäufer-Grenze vor Buchung, Steuer ganzzahlig ≤ 999.999 × 100), NPC-/ShopEx-Laden `won_price = 0` | in Ordnung |
| `[F-15]` Quest-API `pc.get_won`, `pc.yang_to_won`, `pc.won_to_yang` | `questlua_pc.cpp` (+143 Z.): ganze Zahl 1..`WON_MAX` (`double`-Prüfung), 64-Bit-Produkt (`≤ 10¹⁴`), Yang < `GOLD_MAX`, kein Handel/Laden/Lager/Würfel offen, `db` verbunden, Log + `SaveAndFlushTrade`; Casts nach `int` erst nach den Grenzen | in Ordnung |
| `[F-15]` Quest `won_exchange.quest` | Eingabe über `input()` → `tonumber` + Bereich; Anzeige-Grenzen nur informativ, Server prüft erneut; `math.mod` per Kompatibilität (`questlua_compat.cpp` Z. 81) | in Ordnung |
| `[F-16]` Felder 180/240 | `TItemPos::IsValidItemPosition` (`length.h` Z. 721–741) nutzt `INVENTORY_AND_EQUIP_SLOT_MAX`; `static_assert` < 255 Server + Client; `IsEmptyItemGrid` WORD statt BYTE; `CExchange::CheckSpace` je Seite | in Ordnung |
| `[F-18]` Handel 24 Felder | `AddItem` prüft `display_pos < EXCHANGE_ITEM_MAX_NUM` ausdrücklich; Client `CPythonExchange` prüft jede Position (`PythonExchange.cpp` Z. 41–168) | in Ordnung |
| `[G-01]`/`[G-05]` | Vergleich ohne frühen Abbruch (`SafeboxPasswordEquals`), Sperre/Intervall, Logzeilen ohne Code/`social_id` | in Ordnung (Reichweite → `[R2-02]`) |
| `[G-03]`/`[G-04]` | Token-Bucket je Verbindung, GMs ausgenommen; Speedhack-Zähler je `DESC` | in Ordnung (Restpunkt `[G-04b]` offen) |
| `[G-16]` | Archiv per Spaltenliste, Cache vorher geschrieben, Serverfehler zählt nicht als Fehlversuch | in Ordnung (Leak → `[G-16a]`) |
| SQL/Format-Strings neuer Code | alle neuen Abfragen mit Zahlen (`%u`/`%d`) oder festen Namen; keine Nutzereingabe im Format | in Ordnung |
| Item-Award (`why`-Spalte) | `ClientManagerPlayer.cpp` Z. 416–431, `ItemAwardManager.cpp` Z. 57–71: `strcpy` in 100-/20-Byte-Puffer, Quelle durch `strlcpy` auf 50 Zeichen bzw. `GetCommand` (`strlcpy` 20) begrenzt | sicher, aber unmodern → `[R2-16]` |
| Client C++ neu (`SetButtonStretchWidth`, `RenderHorizontalPart`, Won-Module) | keine neuen Allokationen/COM-Objekte; `dynamic_cast` vor Knopf-Zugriff; Won-Werte nur angezeigt | in Ordnung |
| Client Python `exec`/`eval`/`marshal` | bandit 1.9.4: 6× `exec` (Pack-Lader `system.py`, Layout-Lader `ui.py` Z. 3797, Debug-Autologin `intrologin.py` Z. 676, totes `utils.py`), 1× `marshal` (nur eigene `.pyc` aus Packs, → `[R2-09]`); kein `eval` | kein Angriffsweg von außen |
| Geheimnisse in den Repos | wie Run 1: Beispiel-Zugangsdaten in `srv:share/conf/game.txt`/`db.txt` (`[2d-05]`), Platzhalter-Pack-Schlüssel `cl-src:src/PackLib/config.h` (`[3b-02]`), Testkonten nur außerhalb der Repos – Werte nicht wiedergegeben | bekannt |

### 4.2 Leaks

#### `[R2-05]` NIEDRIG – `db`: `DELETE_AWARDID` entfernt Item-Awards aus dem Cache ohne `delete` · **NEU** · Bald
- **Beleg:** `src:src/db/ClientManager.cpp` `DeleteAwardId` (Z. 3863–3880): `kSet.erase(it->second)` und `GetMapAward().erase(data->dwID)`, das `TItemAward` (angelegt mit `new` in `src:src/db/ItemAwardManager.cpp` Z. 49) wird nicht freigegeben. LeakSanitizer (Run 2, Admin-Testlauf `tadmin`, der `DELETE_AWARDID` sendet): „Direct leak of 112 byte(s) in 1 object(s) … `ItemAwardManager::Load` … `ItemAwardManager.cpp:42`“ (Kap. 3.2, bestätigt).
- **Auswirkung:** je `DELETE_AWARDID` (Admin-Werkzeug/Item-Shop) 112 Byte im `db`-Prozess – im Betrieb mit vielen Item-Shop-Käufen wächst die `db` langsam. Kein Absturz.
- **Lösungsansatz:** in `DeleteAwardId` nach dem Entfernen `delete pAward;` (Zeiger vorher sichern); dabei prüfen, ob `Taken()` dasselbe Objekt noch braucht (`bTaken` – Reihenfolge `Taken` → `DELETE_AWARDID`).
- **Vorgehensweise:** `db`-Änderung; Test `/tmp/2d12/tadmin.py all` (sendet `DELETE_AWARDID`) mit ASan → kein `ItemAwardManager::Load`-Leak mehr.
- **Aufwand:** XS. **Optimaler Agent:** Sonnet 5.5, mittel – kleiner Lebensdauer-Fix; **zusammen mit `[G-16a]`** (gleiche Klasse von Fehler, beide `db`). Parallel zu Game-Punkten.
- **Status:** ✅ erledigt (29.12.2026, Bündel B4; DONE „`[R2-05]`/`[G-16a]`“): `m_map_award` mit `std::unique_ptr`; LSan vorher/nachher geprüft (Suite `dbleak`). Folgebefund `[B4-01]` (Preisliste bei SQL-Fehler: Datenverlust statt Absturz) ✅ behoben 30.12.2026 (`src@5a73db4`, DONE „`[B4-01]`“); neu TODO `[B4-02]` ✅ behoben 30.12.2026 (`src@7dc5644`, DONE „`[B4-02]`“).

#### `[G-16a]` (bekannt) – `__RESULT_PLAYER_DELETE` gibt `ClientHandleInfo` nicht frei · in Run 2 bestätigt (Kap. 3.2)
- Beleg/Lösung wie TODO `[G-16a]` (`src:src/db/ClientManagerPlayer.cpp` Z. 1043 `new ClientHandleInfo`, kein `delete` im Ergebnis-Handler). Agent wie `[R2-05]`, gleicher Schritt.
- **Status:** ✅ erledigt (29.12.2026, Bündel B4; DONE „`[R2-05]`/`[G-16a]`“). Gleiche Fehlerart zusätzlich behoben: Ergebnis ohne Peer (`AnalyzeQueryResult`), `RESULT_LOGIN_BY_KEY` (zwei Wege). ⚑ `db` einspielen.

#### `[R2-06]` HINWEIS – Exit-Reste im LeakSanitizer verdecken echte Leaks · **NEU (Einordnung)** · Später
- **Befund (Run 2, alle Berichte klassifiziert, Kap. 3.2):** Jeder Spiel-Kern meldet beim Beenden konstant 12.814 Byte in 435 Objekten (Cube `cube.cpp:408`, Blend `blend_item.cpp:94` = `[4a-18]`), die Auth zusätzlich 16–48 Byte `CLoginKey` (`desc_manager.cpp:512` = `[4a-20]`), die `db` 1–3 `CLoginData` (`ClientManager.cpp:1896`), 2–3 `TLogoutPlayer` (`ClientManagerPlayer.cpp:1354`) und die Item-Cache-Sätze (`CreateItemCacheSet`, `ClientManager.cpp:1497`). Die Zahl der Objekte hängt **nicht** von der Testmenge ab (hunderte Logins → immer 1–3 Einträge = die zum Ende noch Eingeloggten/Wartenden) → **Exit-Reste**, kein Wachstum im Betrieb. Echte Leaks sind nur `[R2-05]` und `[G-16a]`.
- **Lösungsansatz:** beim Beenden `CClientManager` (Login-Daten, Logout-Liste, Cache-Sätze), `Cube_*`/`Blend_*` und `DESC_MANAGER` (Login-Schlüssel) freigeben **oder** eine LSan-Unterdrückungsdatei (`lsan.supp`) mit genau diesen Stacks im Repo ablegen, damit neue Leaks auffallen.
- **Aufwand:** S. **Optimaler Agent:** Sonnet 5.5, mittel. Gehört zu `[R2-15]` (Tests/Sanitizer ins Repo).
- **Status:** teilweise (29.12.2026, B3): Unterdrückungsdatei `src:tests/harness/lsan.supp` mit genau diesen Exit-Resten (Funktionsnamen) und den offenen Leaks `[R2-05]`/`[G-16a]`; CI schlägt bei jedem anderen Leak fehl. Freigabe der Exit-Reste im Code steht aus; die Unterdrückungen für `[R2-05]`/`[G-16a]` sind seit B4 entfernt.

Laufzeit-Wachstum (RSS, stabil) und TSan (keine Data Race): Kap. 3.3.

**Client (statisch):** neuer C++-Code seit Run 1 ohne `new`/COM/`Py_INCREF`; bestehende Python-C-API-Aufrufe (`PythonApplicationModule.cpp` Z. 928–968, `PythonLauncher.cpp`, `PythonUtils.cpp`) geben Referenzen korrekt frei (Ausnahme ohne Belang: `loadFunc` bleibt liegen, wenn das Attribut existiert, aber nicht aufrufbar ist). D3D/COM-Bestand nicht neu geprüft (unverändert seit `cl:`-Audit 23.12.).

### 4.3 Errors

#### `[R2-07]` MITTEL – Startprüfung `schema_migration` kennt nur `f16`; fehlende `f15`-Migration legt alle Logins lahm · **NEU** · Vor Live-Betrieb
- **Beleg:** `src:src/db/ClientManager.cpp` `CheckSchemaMigrations` (Z. 3245–3273) prüft nur `f16_inventory_4pages`. Nur `srv:sql/migration/f16_inventory_4pages.sql` trägt sich in `player.schema_migration` ein; `f15_won.sql`, `g16_player_deleted.sql`, `f07b_…`, `f05a_…`, `f05b_…`, `f12a_…`, `2b16_…`, `5c_…` nicht. Die `db` lädt jeden Charakter mit `… ,horse_skill_point,won FROM player…` (`src:src/db/ClientManagerPlayer.cpp` Z. 368–371) und speichert `won = %d` (Z. 103).
- **Auswirkung (statisch abgeleitet):** Wird bei einer bestehenden DB `f16` eingespielt, aber `f15` vergessen, startet die `db` normal – jede Charakter-Ladeabfrage scheitert dann mit „Unknown column 'won'“ (kein Spieler kommt ins Spiel), Speichern scheitert ebenso. Ohne `g16` scheitert das Löschen (bekannt aus `[G-16]`), ohne `f07b` werden EXP > 2³¹ gekappt.
- **Lösungsansatz:** Jede Migration trägt sich in `schema_migration` ein (auch nachträglich: ein Sammelskript, das vorhandene Spalten/Tabellen erkennt und die Namen einträgt); `CheckSchemaMigrations` prüft eine Liste **aller** Pflicht-Migrationen (oder zusätzlich `SHOW COLUMNS … LIKE 'won'`) und nennt die fehlenden im `syserr`. Neue Installation: `player.sql`/`account.sql` enthalten die Einträge.
- **Vorgehensweise:** `srv:sql/migration/*.sql` (je eine `INSERT IGNORE`-Zeile), neues `srv:sql/migration/r2_register_migrations.sql` (erkennt Bestand), `srv:sql/player.sql`/`account.sql`, `src:src/db/ClientManager.cpp`; Test: Test-DB ohne `won` → `db` bricht mit klarer Meldung ab; vollständige DB → Start wie bisher; Regression `reg.sh`. Zusammen mit `[G-12]` (Migrationsübersicht) erledigen.
- **Aufwand:** S–M. **Optimaler Agent:** Sonnet 5.5, hoch – DB-Schema/Betrieb, keine Protokolländerung; Backup-Hinweise sorgfältig. Parallel zu `[R2-01]`; nicht parallel zu anderen `sql/`-Änderungen.
- **Abhängigkeiten:** `[G-12]`. **Status:** ✅ erledigt (29.12.2026, `[R2-07]`/`[G-12]`: `src@fc1271f`, `srv@243ab44`, `srv@9bf0b3d`; DONE „`[R2-07]`/`[G-12]`“, Übersicht `srv:sql/migration/README.md`). ⚑ Projektinhaber: bei bestehenden Datenbanken vor den neuen Programmen `register_existing.sql` ausführen.

#### `[R2-08]` NIEDRIG – Client-Konsole: Befehl `?` endet mit `UnboundLocalError` · **NEU** · Später
- **Beleg:** `cl:assets/root/consolemodule.py` Z. 777: `list = list(self.functionDict.keys())` (lokale Variable überdeckt das eingebaute `list`) – pyflakes „local variable 'list' defined as a builtin referenced before assignment“.
- **Auswirkung:** nur Entwickler-Konsole (Debug), `?` zeigt keine Befehlsliste.
- **Lösung:** Variable umbenennen (`names = sorted(self.functionDict)`). **Aufwand:** XS. **Agent:** Haiku 5.5, niedrig. Zusammen mit `[R2-09]`, `[R2-19]` (Python-Aufräumen, Batch B6).

#### `[R2-09]` NIEDRIG – Client: `.pyc`-Lader in `system.py` passt nicht zu Python 3 · **NEU** · Später
- **Beleg:** `cl:assets/root/system.py` Z. 244–259 (`__LoadCompiledFile__`): liest nach der Magic nur 4 Byte Kopf (Python-2-Format; ab Python 3.7 sind es 12 Byte nach der Magic) und `raise` ohne aktive Ausnahme (→ `RuntimeError: No active exception to reraise`). Im Repo gibt es keine `.pyc` (`git ls-files` 0 Treffer) – der Zweig ist heute tot.
- **Auswirkung:** Würde man `.pyc` packen (z. B. zum Verbergen der Skripte), lädt der Client sie nicht.
- **Lösung:** Zweig entfernen **oder** korrekt lesen (`importlib.util.MAGIC_NUMBER`, 16-Byte-Kopf, aussagekräftige Ausnahme). **Aufwand:** XS. **Agent:** Sonnet 5.5, niedrig (Startpfad des Clients – Windows-Starttest nach `[A-01]`).

#### `[R2-10]` NIEDRIG – Client: Bild der Quest-Liste fehlt (`quest/slot_button_01.sub`) · **NEU** · Später
- **Beleg:** `cl:assets/root/uicharacter.py` Z. 254–258 setzt `d:/ymir work/ui/game/quest/slot_button_01.sub` als Normalzustand der Quest-Knöpfe; die Datei gibt es in keinem Pack (auch nicht in `main`; vorhanden: `slot_button_02/03.sub`). `check_assets.py`: 60 fehlende Bildpfade – Einordnung: **58** gehören zum nie geladenen `uiscript/fishingwindow.py`, **1** zum nie geladenen `auctionwindow_registerpage.py` (→ `[R2-19]`), **1 echter** = dieser.
- **Auswirkung:** Quest-Reiter im Charakterfenster: Knopf im Normalzustand ohne Bild (Fehlerzeile im `syserr` beim Öffnen).
- **Lösung:** `slot_button_02.sub` als Normalzustand verwenden oder `_01.sub` (Rechteck aus `_02`) anlegen. **Aufwand:** XS. **Agent:** Haiku 5.5, niedrig (Design-Werkzeug `tools/design/check_assets.py` danach 59 → 0 echte Lücken).

#### `[R2-11]` HINWEIS – Einordnung der 41 Locale-Befunde · **NEU (Einordnung)**
- `keycheck_all.py` (17 Sprachen, 765 Referenzen): 41 = 17 × `LOGIN_FAILURE_TIMEOUT` + 17 × `TOOLTIP_NEXT_SKILL_LEVEL_3` + 7 × `ae` (Tiling).
  - `LOGIN_FAILURE_TIMEOUT` (`intrologin.py` Z. 395–396): nur wenn `self.timeOutMsg` wahr ist – es wird nur auf `False` gesetzt (Z. 155, 375) → **unerreichbar** (toter Zweig).
  - `TOOLTIP_NEXT_SKILL_LEVEL_3` (`uitooltip.py` Z. 2518–2519): nur für Fertigkeit 141/142; beide fehlen in `skilldesc.txt` (en) → **unerreichbar**, solange diese Fertigkeiten nicht eingebaut werden.
  - 7 × `ae` (`SYSTEM_OPTION_*_TILING_*`) = **echt**, bekannt `[G-07]`.
- **Vorschlag:** toten Zweig `timeOutMsg` entfernen oder Text ergänzen (eine Zeile je Sprache), `[G-07]` erledigen. Agent: Haiku 5.5, niedrig (Batch B6).

#### `[R2-12]` HINWEIS – Einordnung pyflakes (846 Meldungen) · **NEU (Einordnung)**
- pyflakes 4.1.0 über `cl:assets` (root 73, uiscript 82, `ae`-Layouts 17 Dateien): 518 „undefined name“ (337 × `SCREEN_WIDTH/HEIGHT` und 11 weitere vom Layout-Lader `ui.py` Z. 3793–3796 bzw. C++ (`__DEBUG__`, `pack_open`) gesetzt; 170 in `localeinfo.py` = Locale-Schlüssel, geprüft durch `[R2-11]`) → **kein Fehler**; 137 ungenutzte Importe, 68 ungenutzte Variablen, 67 unnötige `global`, 53 Neudefinitionen (`[1b-15]`, Aufräumen); 2 „shadowed by loop variable“ (`chrmgr` in `uiguild.py` Z. 2714, `playersettingmodule.py` Z. 1322 – harmlos); **1 echter Fehler** = `[R2-08]`.

#### `[R2-13]` HINWEIS – Einordnung der Compiler-Warnungen · **NEU (Einordnung)**
- Server-CI (MSVC 19.52, letzter Lauf `[F-18]`): 562 Meldungen = **378 eindeutige Stellen**: C4267 243 (`size_t` → kleiner, v. a. Längen an `int`/`DWORD`), C4244 64 (u. a. `time_t` → `DWORD` in `db`: `Cache.h` Z. 25, `ClientManager.cpp` Z. 900/902, `GuildManager.cpp`, `Marriage.cpp` – Jahr 2106; `my_ulonglong` → `int` Zeilenzahlen `ClientManagerPlayer.cpp` Z. 35/723/763; `float` → `int` in `ProtoReader.cpp`), C4456 49 (verdeckte lokale Variablen, z. B. `char_battle.cpp` Z. 1155–2878, `ClientManager.cpp` Z. 805/881/1896), C4702 22 (unerreichbarer Code, u. a. `char_horse.cpp` Z. 387–397, `blend_item.cpp` Z. 194/218 → Kandidaten für Dead Code). In Stichproben **kein echter Fehler** gefunden; Client-CI 1 fremde Warnung (C4005 FreeType).
- cppcheck 2.13.0: 2 gemeldete „Fehler“ sind Fehlalarme (`weekend_schedule.cpp` Z. 117 `tmLocal` wird von `localtime_r` gefüllt; `ClientManager.cpp` Z. 3807 Zeiger-Fortschalten); `uninitMemberVar` (z. B. `ClientHandleInfo::login/ip`, `CClientManager::m_looping`) = Modernisierung (`[R2-16]`).
- **Vorschlag:** C4456/C4702 einmal gezielt durchsehen (Agent Sonnet 5.5, mittel, Batch B7), C4267/C4244 mit `[3a-09]`/`/W4` angehen; `time_t`-Felder in Tabellen bei der nächsten Schemaänderung 64-bit.
- **Status:** ✅ erledigt (30.12.2026, B7: `src@6ef3ca1`; DONE „`[R2-13]`/`[R2-20]`/`[R2-21]`“). C4456 49 → 0, C4702 22 → 0 (CI `52685980118`, MSVC 372 → 291), kein echter Fehler darunter. C4267/C4244 offen (`[3a-09]`).

#### `[R2-14]` HINWEIS – `Documents/AUDIT.md` (Server) ist veraltet · **NEU** · Später
- **Beleg:** `src:Documents/AUDIT.md` (Stand 12.12.2026) nennt u. a. „C++20, C17“ (heute `CMAKE_CXX_STANDARD 23`, `src:CMakeLists.txt` Z. 20–23), Lua 5.0.3 (heute 5.5.1), libsodium 1.0.20 (heute 1.0.23), „CI nur Push auf main“ und „P1“-Punkte, die längst erledigt sind.
- **Lösung:** Kopfzeile „historischer Stand 12.12.2026 – aktueller Stand siehe `STRUKTUR.md`, `Run2check.md`“ ergänzen. **Aufwand:** XS. **Agent:** Haiku 5.5, niedrig (nur Doku, darf mit jedem Schritt laufen, der `Documents/` nicht berührt).

### 4.4 Modernisierung

#### `[R2-15]` MITTEL – Laufzeit-Testreihen liegen nur in `/tmp` der Arbeitsumgebung, nicht im Repo; CI ohne Tests · **NEU** (ergänzt `[G-13]`, `[2a-12]`) · Vor Live-Betrieb
- **Beleg:** Alle Server-Regressionstests dieses Audits (`/tmp/tc/*.py`, `/tmp/f03`, `/tmp/f15/t`, `/tmp/f16/t`, `/tmp/f18/t`, `/tmp/gfix/t`, `/tmp/g16`, `/tmp/f05b`, `/tmp/stb5/reg5.sh`, `/tmp/srv.sh`, `/tmp/mdb/start.sh`) liegen außerhalb der Repos; im Repo nur `cl-src:tools/python/test_moneyinput.py` (nicht im CI). `src:.github/workflows/main.yml` baut nur (FreeBSD/Windows), `cl-src:` ebenso.
- **Zusätzlich gefunden:** Die Fuzz-Phase `game` (`/tmp/tc/fuzz.py game`) erreicht in Run 2 **und** im `[F-18]`-Lauf 0 Sitzungen (`reg5`: „game seed 12 sessions 0 packets 0“, `own`: „game seed 16 sessions 0“; Log: jede Sitzung „closed by server“ schon beim Login) – die Spielphase wird seit mindestens `[F-18]` gar nicht gefuzzt; Handshake-/Auth-/Login-Phase laufen (150–157 Sitzungen, Server lebt).
- **Auswirkung:** Ein Neustart der Arbeitsumgebung oder ein anderer Rechner verliert die Tests (der Neustart heute 15:27 hat sie nur zufällig überlebt); Fixes wie `[R2-01]` lassen sich ohne sie nicht nachweisen; Fremde können nichts reproduzieren.
- **Lösungsansatz:** Ordner `src:tests/` (Python-Testclient `m2client.py`/`qlib.py`, Fixtures ohne echte Zugangsdaten – Konten werden vom Skript mit `pwhash` angelegt, nicht eingecheckt), `tests/run.sh` (MariaDB im Container/Tempdir, Server-Start, Suiten), LSan-Unterdrückungsdatei (`[R2-06]`); CI-Job „linux-asan“ (Ubuntu, clang, `-fsanitize=address,undefined`, MariaDB-Service) mit Kurzlauf (Login, Handel, Laden, Fuzz 60 s). Actions per SHA pinnen (`[G-13]`).
- **Vorgehensweise:** Dateien aus `/tmp/...` sichten, Zugangsdaten entfernen (Konten/Passwörter nur aus Umgebungsvariablen), nach `src:tests/` übernehmen; CI-Job ergänzen; `test_moneyinput.py` in den Client-CI-Job.
- **Aufwand:** M–L. **Optimaler Agent:** Opus 5.5, hoch – viele Dateien, Geheimnisse dürfen nicht ins Repo, CI-Sicherheit. Läuft parallel zu Code-Fixes (eigene Dateien: `tests/`, `.github/workflows/`), sollte aber **vor** größeren Fixes fertig sein, damit diese die Tests nutzen.
- **Status:** ✅ erledigt (29.12.2026, B3: `src@f7be3fd`…`src@61fc878`, `cl-src@7c586f6`, `cl-src@c0c5184`; DONE „`[R2-15]`/`[G-13]`“). `tests/` mit Harness/Testclient/Suiten/Paketgrößen, CI `linux-asan` grün (Lauf `52600967748`, 20/20 PASS, Sanitizer sauber), Client `python-tools` grün (`52572161454`). Fuzz-Phase `game` wieder mit Sitzungen (Ursache: NETGUARD-Login-Sperre aus der Phase `login`, jetzt eigene Quell-IP je Suite). Offen: `[R2-15a]`–`[R2-15d]` (TODO).

#### `[R2-16]` HINWEIS – Alte C-APIs und rohe Zeiger (Bestand) · bekannt teils `[4a-01]`
- **Zählung (eigener Code, ohne `liblua`/`vendor`):** Server `sprintf` 27 (u. a. `cube.cpp` Z. 718–870, `DragonSoul.cpp`, `char_item.cpp` Z. 2349–2404, `ClientManager.cpp` Z. 3986/3988), `strcpy` 10 (`char.h` Z. 1993, Item-Award), `strtok` 19, `atoi` 34, `sscanf` 14, `M2_NEW` 99 / `M2_DELETE` 114, `new X` 82 / `delete` 150; Client `sprintf` 33, `atoi` 181, `atol` 10, `strcpy` 3, `strcat` 2. Alle `sprintf`-Stellen schreiben Zahlen in ausreichend große Puffer (Stichprobe), kein Überlauf gefunden.
- **Vorschlag:** schrittweise `snprintf`/`std::format` (C++23 vorhanden), `std::from_chars` statt `atoi`, `std::unique_ptr` für `CExchange::m_pGrid`, `ClientHandleInfo`, `CLoginData`, `TItemAward` (behebt `[R2-05]`/`[G-16a]` gleich mit). **Aufwand:** L (über mehrere Schritte). **Agent:** Sonnet 5.5, mittel – mechanisch, je Modul ein Schritt mit ASan-Regression.

#### `[R2-17]` HINWEIS – Abhängigkeiten (Stand 29.12.2026) · kein Handlungsbedarf
| Bibliothek | im Repo | aktuell (Quelle) | Bewertung |
|---|---|---|---|
| libsodium (Server+Client) | 1.0.23 | 1.0.23 (GitHub-Release-Spiegel) | aktuell |
| MariaDB Connector/C | 3.4.12 | 3.4.12 vom 10.12.2026 (mariadb.com) | aktuell |
| spdlog | 1.17.0 | 1.17.0 (Tag-Spiegel) | aktuell |
| zstd (Client) | 1.6.0 | 1.6.0 (Nov. 2026) | aktuell |
| miniaudio (Client) | 0.11.26 | 0.11.26 | aktuell |
| Python (Client) | 3.14.11 | 3.14.11 vom 08.12.2026 (python.org) | aktuell (3.15 = `[U-05]`) |
| stb_image / stb_image_write | 2.34 / 1.19 | wie Run 1 | aktuell |
| Lua 5.5.1, FreeType 2.15.0 | – | nicht erneut geprüft (Run 1: aktuell) | vermutlich aktuell |
| DirectX 9/D3DX, Granny, SpeedTree | – | proprietär | `[3d-01]`–`[3d-04]` (cl) |

Keine CVE zu den eingesetzten Ständen gefunden. Server baut mit C++23/C23 (`src:CMakeLists.txt` Z. 20–23); `boost` nur noch im Kommentar `any_function.h` Z. 6.

#### `[R2-18]` HINWEIS – Python-3.14-Stil im Client
- 170 nackte `except:` (fangen auch `KeyboardInterrupt`/`SystemExit`), 188 `%`-Formatierungen, 14 `class X:` ohne Basis (in Python 3 ohnehin neue Klassen), 475 `__mem_func__`-Rückrufe. Kein Fehler; bei Berührung modernisieren (`except Exception:`, f-Strings). **Agent:** Sonnet 5.5, niedrig, nur zusammen mit `[1b-15]` nach `[A-01]`.

### 4.5 Dead Code

#### `[R2-19]` NIEDRIG – Unreferenzierte Client-Module und Layouts · **NEU** (ergänzt `[1b-15]`)
- **Nachweis (Import-/Ladegraph, alle `root/*.py`, `uiscript/*.py`, C++-Strings in `cl-src:src`):**
  - Python-Module ohne Import und ohne C++-Bezug: `cl:assets/root/uiauction.py`, `uiex.py`, `uilocalerefresh.py`, `utils.py` (`utils.Sandbox.execfile` hätte außerdem den Fehler `sys.stderr.write(e)`). Einstiegspunkte `system.py` (C++ `UserInterface.cpp` Z. 208) und `prototype.py` (`system.py` Z. 334) sind ausgenommen.
  - Layouts, die nirgends geladen werden (auch nicht per zusammengesetztem Namen): `uiscript/fishingwindow.py`, `guildwindow_guildinfopage_jp.py`, `skillpointresetdialog.py`, `systemdialog_formall.py`, `taskbar_easter.py`, `taskbar_haloween.py`, `taskbar_valentine.py`; dazu `auctionwindow_*` nur von `uiauction.py` benutzt.
- **Vorschlag:** löschen (nach `[A-01]`, mit Starttest) oder in `Documents/` als „bewusst behalten“ markieren; `check_assets.py` meldet danach nur noch `[R2-10]`.
- **Aufwand:** S. **Agent:** Sonnet 5.5, niedrig (Batch B6 mit `[R2-08]`–`[R2-11]`).

#### `[R2-20]` HINWEIS – Nie definierter Schalter `USE_DEBUG_PTR` · **NEU**
- **Beleg:** `src:src/game/typedef.h` Z. 5/12/19 (11 Verwendungen); weder im Code noch in CMake definiert. Übrige nie definierte Schalter im Server stammen aus `minilzo` (Fremdcode); im Client nur SpeedTree-/SphereLib-Konfigurationsschalter (Fremdcode-Optionen).
- **Lösung:** `#ifdef`-Zweige entfernen. **Aufwand:** XS. **Agent:** Haiku 5.5, niedrig (mit `[R2-21]`).
- **Status:** ✅ erledigt (30.12.2026, B7: `src@ddc4110`).

#### `[R2-21]` HINWEIS – Unbenutzte Funktionen im Server · Kap. 3.5 (`--gc-sections`-Build, nur Startliste)
- **Status:** ✅ erledigt (30.12.2026, B7: `src@58fe29a`…`src@49fffb5`; Nachweis und bewusst behaltene Kandidaten in DONE). Neu: TODO `[B7-01]` (Iterator-Fehler in `cube.cpp`, ✅ behoben 30.12.2026, `src@bb99392`), `[B7-02]`.
## 3. Laufzeitprüfungen (Testumgebung)

> Test-MariaDB vor Beginn gesichert (`/tmp/run2/db_before_run2.sql`, 4 Datenbanken) und am Ende wiederhergestellt; MariaDB und alle Server-Prozesse nach den Tests beendet. Läufe: eigene Testreihe `own.sh` (ASan), Regression `reg.sh` inkl. `reg5.sh` on/off (ASan), Nachlauf `post.sh` (PoC-ASan, TSan-Auth, RSS-Release). Build-IDs: ASan `game` 29.12. 15:30, `db` unverändert (keine `db`-Änderung seit Run 1 außer `[G-16]`/`[F-15]`/`[F-16]`).

### 3.1 Funktionstests (ASan-Build, keine FAILs)
| Suite | Inhalt | Ergebnis |
|---|---|---|
| `f18/own` main/full/k9 | Handel 4 × 6, 24 Felder voll, Raster-Grenzen, Abbruch, Won im Handel | 21 + 3 + 2 PASS |
| `f16` post/persist/fulla/fullb | 4 Inventarseiten, Ausrüstung/Gürtel alter Charaktere, Seite 4 belegen, Persistenz | 29 + 2 + 5 + 3 PASS |
| `f15` ta/ta2/tb/tc/td | Won: Spalte, Umtausch, Handel, Privatladen mit Won+Yang, Logs, Persistenz | 8 + 1 + 28 + 20 + 16 PASS |
| `f03` dup | Dupe-Fenster (Handel/Laden/Absturz) | 13 PASS |
| `g16` t16 | Charakter löschen + Archiv, Serverfehler | 10/10 OK |
| `gfix` g05 | Löschcode-Sperre | 17/17 OK |
| `f05b` t05b all | Registrierung (Felder, Escape, Raten, Rennen, Rate-Limit) | 47 PASS |
| `f07b` expa/expb | EXP > 2³¹, Maximalstufe | 12/12 + 1/1 PASS |
| `f04a`/`f04b` | Mehrsprachigkeit Server/Quest | 16/16 + 33/33 OK |
| `n6` sw | Speichern/Kanalwechsel/doppelte Auswahl | 15 PASS |
| `stb5/reg5` on/off | Admin-Port (`tadmin` 38/38), Last (`tload` 11/11), `t2d16` 51/51, `t2d` 51/51, `flow2b`, `actions` | alle OK |
| Fuzz (`/tmp/tc/fuzz.py`) | handshake/auth/login mit Zufallslast | Server lebt (155/79/150 Sitzungen); **Phase `game` erreicht 0 Sitzungen** → `[R2-15]` |

Ein einzelner Fehlstart `f15/tc.py` innerhalb von `own.sh` (Login scheitert bei `pair()`) ist ein **Fixture-Problem der verketteten Reihenfolge** (dieselbe `tc.py` als eigener Lauf: 20/20 PASS), kein Serverfehler.

### 3.2 LeakSanitizer – alle Berichte klassifiziert
Über alle ASan-Läufe (own, reg, reg5) wiederholt sich dasselbe Muster. **Echte Leaks im Betrieb (behebbar):**
- `[G-16a]` `db`: `__RESULT_PLAYER_DELETE` → `ClientHandleInfo` nie freigegeben (`ClientManagerPlayer.cpp:1043`); in den Läufen mit Löschtests 2–3 Objekte (je ~ wenige Byte). **Bestätigt.**
- `[R2-05]` `db`: `DELETE_AWARDID` → `TItemAward` nicht freigegeben (`ItemAwardManager.cpp:42`, Admin-Testlauf `tadmin`): „Direct leak 112 byte(s) in 1 object(s)“. **Bestätigt.**

**Exit-Reste (kein Wachstum im Betrieb, `[R2-06]`):** je Spiel-Kern konstant 12.814 Byte / 435 Objekte (`cube.cpp:408` + `blend_item.cpp:94`, = `[4a-18]`), unabhängig von der Testmenge; Auth zusätzlich 16–48 Byte `CLoginKey` (`desc_manager.cpp:512`, = `[4a-20]`); `db` 1–3 `CLoginData` (`ClientManager.cpp:1896`), 2–3 `TLogoutPlayer` (`ClientManagerPlayer.cpp:1354`) und die Item-Cache-Sätze (`CreateItemCacheSet`, `ClientManager.cpp:1497`) der beim Beenden noch eingeloggten/wartenden Spieler – Objektzahl bleibt bei hunderten Logins 1–3, also Zustand-zum-Ende, kein Leck. Kein `runtime error` (UBSan), **keine** AddressSanitizer-Meldung außer dem absichtlich ausgelösten `[R2-01]`.

### 3.3 Langlauf / Threads
- **RSS über 200 Login/Logout-Zyklen (Release):** RSS von `channel1_core1` 533 → 543 MB in den ersten ~125 Zyklen (Arena-Warmlauf/Cache), danach **flach** bis Zyklus 200 (keine weitere Zunahme); `db` 35,5 MB und `game_auth` 21,6 MB über den ganzen Lauf konstant; **Dateideskriptoren konstant** (core1 15, db 22, auth 14). → **kein unbegrenztes Wachstum, kein Descriptor-Leck.** (`/tmp/run2/post/rss.txt`.) Die „closed by server“-Fehler bei schnellen Zweit-Logins desselben Kontos sind ein Testartefakt, kein Serverfehler.
- **TSan auf den Auth-Workern (Registrierung + Login, `t05b all` 47/47 + `g05` 17/17):** **keine Data-Race-Meldung** (keine TSan-Berichtsdatei erzeugt). Argon2id-Worker, Warteschlangen und Login laufen ohne erkannten Wettlauf.

### 3.4 Gezielter Angriffstest `[R2-01]`
PoC `/tmp/run2/poc_pricelist.py` gegen den ASan-Build: 45 verschiedene Gegenstände + Seidenbündel → `CG::MYSHOP` → **`channel1_core1` abgestürzt**, AddressSanitizer `stack-buffer-overflow` (WRITE) in `OpenMyShop` `char.cpp:751` (`header.aPriceInfo[idx]` hinter dem Puffer, Offset 805 > Variablengröße). Beleg `/tmp/run2/post/poc_asan/ubsan.17386`. Siehe `[R2-01]`.

### 3.5 Dead-Code-Hilfe (`--gc-sections`)
`--gc-sections`-Build (`/home/claude/build/server-gc`, `-ffunction-sections -fdata-sections -Wl,--gc-sections`) und `cppcheck --enable=unusedFunction` liefern Kandidaten (u. a. `Reset`, `GetPlayerIDStart`, `ParseDays/ParsePhases` in `weekend_schedule`, viele Getter). Weil Vtable-/Template-/Registrierungs-Funktionen falsch-positiv erscheinen und cppcheck in Makro-Dateien abbricht, hier **nicht** als gesicherter Dead Code gemeldet – nur als Startliste für einen eigenen 1b-Folgeschritt (Agent Sonnet 5.5).

---

## 5. Was gegenüber Run 1 nachweislich besser ist
- `[G-01]`…`[G-06]`, `[G-16]`, `[G-17]` umgesetzt und in Run 2 durch Funktions- und ASan-Läufe bestätigt (Lager-Passwort-/Löschcode-Sperre, Befehlsrate, Speedhack-Trennung, Charakter löschen, Won-Einheit).
- `[F-15]`/`[F-16]`/`[F-17]`/`[F-18]` ohne neuen Speicher-, Überlauf- oder Dupe-Fehler in den Tests; Grenzen sauber als `static_assert` und 64-Bit-Prüfungen.
- Abhängigkeiten aktuell (libsodium 1.0.23, MariaDB-Connector 3.4.12, spdlog 1.17.0, zstd 1.6.0, miniaudio 0.11.26, Python 3.14.11), keine CVE.
- TSan auf den Auth-Workern ohne Data Race; RSS über 200 Login/Logout-Zyklen stabil.

## 6. Status der bekannten Punkte (Stichproben, unverändert offen)
`[A-01]` Client nie gestartet · `[3c-05]` alter `qc` · `[2d-05]` Beispiel-Zugangsdaten (Startwarnung greift) · `[2d-c1]` Schlüsseltausch ohne Server-Authentisierung · `[G-02]` Registrierung manuell freischalten · `[G-04b]` Bewegungsprüfung · `[G-07]` Locale `ae` · `[G-08]`–`[G-15]` · `[G-11]` Teil 2 · `[F-04]`/`[F-04b]`–`[F-04e]` Übersetzungen · `[4a-15]` doppelte Gruppen (im Test-`syserr` bestätigt) · `[U-05]` Python 3.15. Einzelheiten in den jeweiligen TODO-Einträgen.
