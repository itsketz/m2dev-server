# `[F-04a]` Mehrsprachigkeit je Spieler – Bestandsaufnahme, Entwurf, Umsetzung

> Stand 25.12.2026 · Auftrag Projektinhaber: „der Server soll auf mehreren Sprachen verfügbar sein, wobei deutsch und Englisch primär genutzt werden“ und „Clientsprache in Login Interface wählbar (bei Änderung Client Neustart)“ (`src:Documents/TODO.md` `[F-04]`).
> Nur Schritt `[F-04a]` (Grundlage). Nicht Teil davon: Quest-Texte, Item-/Mob-Namen, weitere Sprachen → `[F-04b]`–`[F-04e]` (Abschnitt 6).
> Commits: `src@7c6a8ee` + `src@0a26948` (Server-Code), `srv@c826da6` (Texte/Konfiguration), `cl-src@2991960` (Client-C++), `cl@dc8ddc74` (Client-Python/Texte).

## 1. Bestandsaufnahme (Stand vor `[F-04a]`)

### 1.1 Wie der Server seine Sprache wählt
| Schritt | Stelle | Verhalten |
|---|---|---|
| Locale-Dienst | Tabelle `common.locale`, Zeile `LOCALE` → `LocaleService_Init` (`src:src/game/config.cpp` Z. ~1082, `locale_service.cpp`) | Wert `english` → `__LocaleService_Init_English`: Basispfad `locale/english` (Karten, Quests), Zeichensatz `latin1`, `g_stLocaleFilename = locale/english/locale_string.txt`, `g_iUseLocale = TRUE` |
| Texte laden | `LocaleService_LoadLocaleStringFile` → `locale_init` (`locale.cpp`) | **eine** Datei in **eine** `std::map` (erster Eintrag gewinnt), Format `"Schlüssel";` + `"Text";` |
| `LC_TEXT(s)` | `locale.hpp` → `locale_find` | Text aus der Map; fehlt er: `"@0949" + Schlüssel` in einem gemeinsamen `static`-Puffer und `LOCALE_ERROR` in `syserr` bei **jedem** Aufruf; bei `g_iUseLocale == 0` oder Korea: Schlüssel unverändert |
| Dateien je Sprache | `srv:share/locale/english/` | `locale_string.txt` (774 Einträge) + `locale_string_<xx>.txt` für **cz de dk es fr gr hu it nl pl pt ro ru tr** (je 767); `translate.lua` + `translate_<xx>.lua` (15), `oxquiz.lua`, `oxquiz_germany.lua` – **nur die englischen werden geladen** |

Es gab **eine Sprache je Kern**, keine Sprache je Spieler.

### 1.2 Arten von Texten Server → Spieler
| Art | Weg | Umfang / Beispiel |
|---|---|---|
| `LC_TEXT` im Chat | `CHARACTER::ChatPacket(type, LC_TEXT(..), …)` (`GC::CHAT` an genau einen Spieler) | 1.058 `LC_TEXT`-Stellen in 52 Dateien, davon ~884 direkt in `ChatPacket` |
| `LC_TEXT` in Puffern | `snprintf(buf, LC_TEXT(..), …)` → `ChatPacket("%s", buf)`, Notice, Flüstern | 174 Stellen außerhalb von `ChatPacket` (Notices, Bonus-Texte `FN_point_string`, Gildenrang-Namen, Pferdename, Angel-Tafel) |
| `ChatPacket` mit festen Zeichenketten | GM-/Test-Ausgaben (`/state`, `/weekend status` …) | englisch im Code, keine Übersetzung vorgesehen |
| Notice auf einem Kern | `SendNotice`, `SendNoticeMap`, `SendLog` (GM), `CWarMap::Notice`, `CDungeon::Notice`, `marriage::WeddingMap::Notice` → je Spieler `ChatPacket(NOTICE, "%s", text)` | Wochenend-Event (`weekend_event.cpp`), Gildenkrieg (`guild_manager.cpp`), Privilegien (`priv_manager.cpp`), Shutdown |
| Notice an alle Kerne | `BroadcastNotice` (`cmd_gm.cpp`) → `GG::NOTICE` (Text) → `CInputP2P::Notice` (`input_p2p.cpp`, Puffer 256 Zeichen) → `SendNotice` | Burgkrieg (`castle.cpp`), Kampfarena (`BattleArena.cpp`), Dreiwege-Krieg, GM `/notice`; Quest `notice_all` schreibt `GG::NOTICE` selbst (`questlua_global.cpp`) |
| Quest-Texte | kompilierte Quests `srv:share/locale/english/quest/` (246 `.quest`), Texte über `gameforge.*` aus `translate.lua`, ein Lua-Zustand je Kern | ~13.000 `gameforge.`-Verweise; `say()`, `notice_all` u. a. **nicht** über `LC_TEXT` |
| Item-/Mob-Namen in Server-Texten | `db` lädt nur `item_names.txt`/`mob_names.txt` (Englisch), `GetName()` in Meldungen | z. B. „%s erhalten“ – siehe `f04_bestand.md` |
| Gilde/Krieg | Gildenkrieg-Notices (s. o.), `CGuild` an Mitglieder per `ChatPacket`, Gildenchat P2P (`GG::GUILD`, nur Spielertext) | `guild.cpp`, `guild_war.cpp`, `guild_manager.cpp` |
| Gruppe | `CParty::ChatPacketToAllMember` (einmal formatiert, an alle gleich) | `/dice` in der Gruppe |
| System-Flüstern | `GC::WHISPER` `WHISPER_TYPE_SYSTEM` (`pvp.cpp`) | Duell-Anfrage |

### 1.3 Wie der Client seine Sprache wählt
- `cl:config/locale.cfg` (Inhalt `en`) → `LoadConfig` in `WinMain` (`cl-src:src/UserInterface/Locale.cpp`): `locale/<code>`, `GetLocaleName()`; `IsRTL()` für `ae`.
- `cl:assets/root/localeinfo.py` lädt `locale/<code>/locale_game.txt`, `uiscriptlocale.py` `locale_interface.txt`. **17 Sätze:** `ae br cz de dk en es fr gr hu it nl pl pt ro ru tr` (+ `common`).
- **Sprachwahl im Login-Fenster gab es schon** (seit dem Ausgangsstand `main`): `cl:assets/root/uilocaleselector.py` (Flaggen-Leiste mit allen 17 Sprachen, Rückfrage `LOCALE_CHANGE_CONFIRM`), `intrologin.py` `__OnLocaleChanged` schrieb `config/locale.cfg` und lud **ohne Neustart** nach (`app.ReloadLocale`, `__RefreshLocaleUI`). Außerdem Konsolenbefehl `reload_locale`. Kein Launcher mit Sprachwahl im Repo.
- Vorhandene `app`-Funktionen: `Exit`, `Abort`, `ReloadLocale`, `GetLocalePath`, `IsRTL` … – **kein** Neustart.

### 1.4 Anmeldung
`intrologin.py` → `net.SetLoginInfo`/`Connect` → Auth-Server `CG::LOGIN3` (Konto, Passwort) → `GC::AUTH_SUCCESS` (Login-Key) → Spielkern `CG::LOGIN2` (`TPacketCGLogin2`: `name[31]`, `login_key`, 39 Byte; Client `PythonNetworkStreamPhaseLogin.cpp` `SendLoginPacketNew`, Server `input_login.cpp` `LoginByKey`). Bei jedem Kernwechsel sendet der Client `LOGIN2` erneut an den neuen Kern (`SetLoginPhase`). **Kein Paket trug eine Sprache** (`CG::CLIENT_VERSION` enthält nur Dateiname/Zeitstempel).
Der Server liest Paketlängen aus dem Rahmen und verlangt nur die **Mindestlänge** (`input.cpp`, „SHORT PACKET“); längere Rahmen sind erlaubt.

## 2. Entwurf

### 2.1 Protokoll (Client → Server)
`CG::LOGIN2` bekommt einen **optionalen Anhang**; registriert bleibt die alte Mindestlänge.

| Byte | Feld | Inhalt |
|---:|---|---|
| 0–1 | `header` | `0x0101` (`CG::LOGIN2`) |
| 2–3 | `length` | **47** (neuer Client) bzw. 39 (alter Client) |
| 4–34 | `name[31]` | Konto |
| 35–38 | `login_key` | wie bisher |
| 39–46 | `language[8]` | neu: Code aus `config/locale.cfg`, z. B. `de`, NUL-terminiert (`TPacketCGLogin2Language`) |

- Alter Client (39 Byte) → Standardsprache. Neuer Client an alten Server → Anhang wird ignoriert. **Kein neuer Header, keine Änderung an `GC`-Paketen** (`PacketReadLimit.h`/`PacketLengthGuard.h` unberührt).
- Server (`input_login.cpp` Z. 147–166): Anhang nur, wenn `m_iPacketLen ≥ 39 + 8`; nur Buchstaben übernommen, Rest → `?`; unbekannte Sprache → Standardsprache. Sprache gilt je Verbindung (`DESC::m_bLanguage`, `desc.h` Z. 151/249) und damit für die Sitzung; jeder Kern erhält sie beim Kernwechsel neu. `syslog`: `LOGIN_BY_KEY: <konto> key <n> lang de (client: de)`.

### 2.2 Sprachen auf dem Server (`game.txt`/`CONFIG`)
```
LOCALE_LANGUAGES: en de
LOCALE_DEFAULT_LANGUAGE: en
```
- `en` = Datei der Locale-Einstellung (`locale/english/locale_string.txt`), jede andere Sprache `<xx>` = `locale/english/locale_string_<xx>.txt` daneben. Codes 1–7 Buchstaben, höchstens 32 Sprachen. Ohne `LOCALE_LANGUAGES` nur die Standardsprache (Verhalten wie vorher).
- Start (`stdout`): `LocaleService …/locale_string.txt (en: 838 texts)`, `… _de.txt (de: 832 texts)`, `LocaleService languages: en de (default en)`. Fehlende Datei → `syserr` „LOCALE: language xx: file … not found“, Sprache nicht verfügbar.
- **Platzhalterprüfung beim Laden** (`locale.cpp`, `LoadFile`): ein Text wird nur übernommen, wenn seine printf-Platzhalter (Umwandlung samt Längenangabe) denen des Schlüssels entsprechen und kein einzelnes `%`, kein `%n` und keine Positionsangabe enthalten ist; sonst `syserr` „LOCALE_PLACEHOLDER: … entry ignored“. So kann eine Übersetzung nie andere Argumente lesen als der Code übergibt. Dieselbe Regel prüft `check_placeholders.py --locale-string`.

### 2.3 Auflösung je Empfänger
- **Rückfall:** Spielersprache → Englisch (`en`, falls geladen) → Schlüssel (`"@0949"` + Schlüssel wie bisher; `LOCALE_ERROR` jetzt **einmal** je Schlüssel, fehlende Einträge einer Sprache einmal als `LOCALE_MISSING: de "…" (English used)` im `syslog`).
- **`LC_TEXT` im Kontext:** `locale_text::ScopedLanguage` setzt die „aktuelle Sprache“ während der Verarbeitung eines Client-Pakets (Sprache des Absenders, `input.cpp` Z. 220) und einer DB-Antwort für eine Verbindung (`input_db.cpp` Z. 2236). Ohne Kontext (Zeitereignisse, P2P) gilt die Standardsprache.
- **Zeiger wiedererkennen:** Jeder von `LC_TEXT` gelieferte Zeiger bleibt bis Prozessende gültig und ist registriert (alle Sprachtabellen und die Fehlertexte). `CHARACTER::ChatPacket`/`ChatPacketV` (`char.cpp` Z. ~3992–4040) übersetzt **das Format** (wenn es ein `LC_TEXT`-Zeiger ist) und bei Format `"%s"` **das Argument** (LC_TEXT-Zeiger oder Mehrsprachen-Text) in die Sprache des Empfängers. Damit erhalten alle ~884 `ChatPacket(LC_TEXT(..))`-Stellen und alle Notice-Wege mit `"%s"` die richtige Sprache, auch wenn der Text im Kontext eines anderen Spielers ausgewertet wurde.
- **Gruppe:** `CParty::ChatPacketToAllMember` formatiert jetzt je Mitglied (`ChatPacketV`, `party.cpp` Z. 362).
- **Mehrsprachen-Text** für viele Empfänger: `locale_text::BuildAll(fn)` ruft `fn` je geladener Sprache (in deren Kontext) auf und verbindet das Ergebnis zu `ESC "ML"` + je Sprache `0x1F <code> 0x1D <text>`; `LC_TEXT_ALL(fmt, args…)` (Makro, prüft die Platzhalter beim Kompilieren wie `LC_TEXT`) formatiert so und übersetzt Argumente, die selbst `LC_TEXT`-Zeiger sind (z. B. `EMPIRE_NAME`, Privilegnamen). `ChatPacket` wählt mit `locale_text::Select` die Fassung des Empfängers (sonst Standardsprache, sonst erste). Steuerzeichen `0x1B/0x1D/0x1F` werden aus den Teiltexten entfernt. Bei nur einer Sprache entsteht der normale Text.
- **P2P:** `BroadcastNotice` gibt einen `LC_TEXT`-Zeiger als Mehrsprachen-Text weiter (`cmd_gm.cpp` Z. 1168), Notices mit `LC_TEXT_ALL` sind es schon; `CInputP2P::Notice` (`input_p2p.cpp` Z. 118) nimmt Mehrsprachen-Texte bis 4 KB an (sonst wie bisher 256 Zeichen), jeder Kern wählt je Spieler.

### 2.4 Client
- Sprachwahl im Login-Fenster (vorhandene Flaggen-Leiste, alle 17 Sätze): Rückfrage `LOCALE_CHANGE_CONFIRM_RESTART` („Sprache auf %s ändern? Der Client wird neu gestartet.“) → `config/locale.cfg` schreiben → **Neustart** über neu `app.RestartClient(failMessage)`; gleiche Sprache → nichts. Ältere Programmdatei ohne `app.RestartClient`: Hinweis `LOCALE_CHANGE_RESTART_FAILED` und Beenden. Speichern fehlgeschlagen: `LOCALE_CHANGE_SAVE_FAILED`. Der bisherige Live-Wechsel im Login entfällt (Entscheidung „bei Änderung Client Neustart“); `app.ReloadLocale` und `reload_locale` (Konsole) bleiben unverändert.
- `app.RestartClient` (`cl-src:src/UserInterface/PythonApplicationModule.cpp` Z. 875): merkt die Anfrage und beendet wie `app.Exit`; **nach** dem vollständigen Beenden (`UserInterface.cpp` Z. 301, `Locale.cpp` Z. 125 ff.) startet `CreateProcessW` dieselbe Programmdatei mit derselben Befehlszeile im selben Arbeitsordner; schlägt das fehl, erscheint der Hinweis als Fenster.
- `SendLoginPacketNew` sendet `TPacketCGLogin2WithLanguage` (47 Byte) mit `GetLocaleName()`.

## 3. Was jetzt in der Spielersprache ankommt (Deutsch/Englisch)
| Abgedeckt | Wie |
|---|---|
| alle `ChatPacket(…, LC_TEXT(..), …)` an einen Spieler (eigene Aktionen **und** Meldungen an andere Spieler) | Format je Empfänger |
| Texte, die beim Verarbeiten des eigenen Pakets in Puffer formatiert werden (z. B. Chat-Sperre, Laden-Meldungen, `/costume`-Boni, Quest-Knopf „닫기“) | Kontext = Absender |
| `SendNotice`/`SendNoticeMap`/`CWarMap::Notice`/`CDungeon::Notice`/Hochzeit mit `LC_TEXT` ohne Argumente (Kampfarena, OX-Ereignis, Gildenkrieg-Karte, Hochzeit) | `"%s"`-Argument je Empfänger |
| `BroadcastNotice(LC_TEXT(..))` über alle Kerne | Mehrsprachen-Text über P2P |
| Notices mit Argumenten: Wochenend-Event, Burgkrieg (6), Gildenkrieg (6), Privilegien Reich/Gilde (4, mit übersetztem Reich- und Privilegnamen), Dreiwege-Krieg (3), Kampfarena-Start, Drachenhort, Shutdown (2), Flaggen im Gildenkrieg (2) | `LC_TEXT_ALL` |
| Gruppenwurf `/dice`, Leiterpunkte der Gilde, Duell-Anfrage (Chat + System-Flüstern) | je Mitglied/Empfänger |
| DB-Antworten für eine Verbindung (z. B. Meldungen beim Einloggen) | Kontext = Verbindung |

**Noch nicht abgedeckt (Grenzen dieses Schritts):**
- Quest-Texte (`say`, `notice_all`, `gameforge.*`) – ein `translate.lua` je Kern → `[F-04b]`.
- Item-/Mob-Namen in Server-Texten (immer Englisch aus `item_names.txt`) → `[F-04c]`.
- Weitere Sprachen: die vorhandenen `locale_string_<xx>.txt` (cz … tr) haben die 64 neuen Texte nicht (Rückfall Englisch); Client-Sprachen `br`/`ae` haben keine Server-Datei (→ Standardsprache) → `[F-04d]`.
- Restfälle `[F-04e]`: Texte, die **im Kontext eines Spielers** in einen Puffer formatiert und an **andere** gesendet werden (dann in der Sprache des Auslösers), `%s`-Argumente aus `LC_TEXT` bei Format ≠ `"%s"` an andere Empfänger, Zeitereignisse ohne Empfängerbezug mit eigener Pufferformatierung, gespeicherte Texte (Gildenrang-Namen bei Gildengründung, Pferdename „님의 말“, Angel-Tafel) in der Sprache des Auslösers bzw. Standardsprache.

## 4. Eingetragene Texte (alle **ungeprüft**, Durchsicht Projektinhaber)
- **`[2b-14]`** (`2b14_fehlende_texte.csv/.md`, neue Spalte „Status“): von 70 Zeilen
  - 64 neu in `locale_string.txt` (EN), 58 neu in `locale_string_de.txt` (DE),
  - 6 Datei-Schlüssel an den Code angeglichen statt neuer Einträge (Nr. 21, 22, 23, 56, 57: `%ld`/`%lu` → `%d`/`%u`; Nr. 70 Leerzeichen) – EN und DE,
  - **6 unklare Zeilen nur Englisch** (Nr. 9, 10, 11, 14, 39, 63: Bedeutung des Koreanischen nicht sicher) – Deutsch fällt zur Laufzeit auf Englisch zurück.
- **Wochenend-Event `[F-08]`** (nur DE neu, EN = Schlüssel war schon da):

| Schlüssel (= EN) | Deutsch | Status |
|---|---|---|
| `Weekend event: %s from %s until %02d:%02d!` | `Wochenend-Event: %s von %s bis %02d:%02d Uhr!` | ungeprüft |
| `Weekend event ended: %s from %s.` | `Wochenend-Event beendet: %s von %s.` | ungeprüft |
| `Double drop` | `Doppelter Drop` (wie Client `BONUS_WEEKEND_DOUBLE`) | ungeprüft |
| `%dx drop` | `%dx Drop` | ungeprüft |
| `field bosses` | `Feldbossen` (Dativ, steht nur nach „von“) | ungeprüft |
| `dungeon end bosses` | `Dungeon-Endbossen` | ungeprüft |
| `metin stones on farm maps` | `Metinsteinen auf Farm-Maps` | ungeprüft |

- **Platzhalter-Korrekturen** (beide Dateien, nur ungenutzte Einträge außer dem Angeltext): `%.2c` → `%.2f` im deutschen Angeltext (`이번에 잡은 물고기의 길이는 %.2fcm`, `fishing.cpp:664` – eindeutiger Platzhalterfehler), `국고 … %lu`-Texte `%u` → `%lu`, `%s 아이템 을 획득하셨습니다` „You have received %s, %d units.“ → „You have received %s.“ / „Du erhältst %s.“ (Text las ein zweites, nie übergebenes Argument). Ohne die Korrekturen würde der Server die Einträge jetzt beim Laden verwerfen.
- **Prüfung:** `python3 check_placeholders.py 2b14_fehlende_texte.csv --locale-string ../../share/locale/english/locale_string.txt --locale-string ../../share/locale/english/locale_string_de.txt` → **0 Fehler** (je 1 Warnung: Schlüssel `세금이 %d %로 설정되었습니다` enthält selbst ein einzelnes `%`; der Text ist korrekt, Schlüssel im Code nicht genutzt). Vorher: 9 (en) bzw. 10 (de) Fehler.
- Client (`locale_game.txt`, alle 17 Sätze): `LOCALE_CHANGE_CONFIRM_RESTART`, `LOCALE_CHANGE_RESTART_FAILED`, `LOCALE_CHANGE_SAVE_FAILED` – DE/EN eigene Texte, übrige Sprachen Englisch.

## 5. Tests (Arbeitsumgebung, nicht im Repo)
- `/tmp/f04a/f04atest.py` (Kern 1–3, Release und ASan/UBSan, je **16/16**): A = KiTest (`de`, Kern 1), B = KiEmp2 (`en`, Kern 2): `/dice` deutsch/englisch (neuer Text Nr. 53); `/weeklyevent 1` → Kampfarena-Start mit Reichsnamen: A „Monster marschieren auf die Burg im Shinsoo-Reich zu.“, B über P2P „Monsters are marching towards the castle of the Shinsoo Kingdom.“, Notice ohne Argumente (Nr. 13) je Sprache; kein Steuerzeichen beim Client; Kernwechsel von A nach Kern 2; `/weekend start metin 5` und `/weekend auto` → A „Wochenend-Event: Doppelter Drop von Metinsteinen auf Farm-Maps bis 16:49 Uhr!“ / „Wochenend-Event beendet: …“, B „Weekend event: Double drop from metin stones on farm maps until 16:49!“ / „Weekend event ended: …“; gleicher Kern: im Kontext von A (de) erzeugter `LC_TEXT`-Notice kommt bei B englisch an; **alter Client ohne Sprachanhang**: Login ok, englisch; unbekannte Sprache `xx`: englisch.
- Paketgrößen (`/tmp/f04a/cl/`): echte `cl-src:Packet.h` (Shim aus `/tmp/cl2b10/sizes`) und Server-`packet_structs.h`: `TPacketCGLogin2` 39/39, `TPacketCGLogin2Language` 8/8, `TPacketCGLogin2WithLanguage` 47 (Anhang ab Byte 39); Nachbildung von `SendLoginPacketNew` (ASan/UBSan): Bytes wie in 2.1, zu langer Code auf 7 Zeichen gekürzt und NUL-terminiert. `static_assert` Feldlänge = `LANGUAGE_CODE_MAX_LEN + 1`.
- Client-Python: `py_compile` und `pyflakes` (`intrologin.py`, `uilocaleselector.py`: gleiche 11 Meldungen wie vorher, keine neue); Schlüsselprüfung mit dem echten `LoadLocaleFile` aus `localeinfo.py` für alle 17 Sätze: 3 neue Schlüssel vorhanden, `%s` formatierbar.
- Regression und CI: DONE `[F-04a]`.

## 6. Folgeschritte (TODO)
- `[F-04b]` Quest-Texte je Spielersprache (`translate_<xx>.lua` je Sprache laden, `gameforge` je PC wählen; Kontextsprache in `CQuestManager` für Quest-Timer/Login-Ereignisse; `notice_all` aus Lua als Mehrsprachen-Text). **→ erledigt 25.12.2026, siehe `f04b_quest_texte.md`.**
- `[F-04c]` Item-/Mob-Namen in Server-Texten je Sprache (`item_names_<xx>.txt`/`mob_names_<xx>.txt` laden, Namen in Meldungen je Empfänger) – zusammen mit den Namenspaketen M1–M4/I1–I4 aus `f04_bestand.md`.
- `[F-04d]` Weitere Sprachen vervollständigen (64 neue Texte und 7 Wochenend-Texte für cz dk es fr gr hu it nl pl pt ro ru tr; Zuordnung Client `br` → `pt`?, `ae` ohne Server-Datei) und in `LOCALE_LANGUAGES` aufnehmen.
- `[F-04e]` Restfälle aus Abschnitt 3 (Puffer an andere Empfänger, gespeicherte Texte).
- ⚑ Durchsicht aller als „ungeprüft“ markierten Texte (Prüfliste + Tabelle 4).
