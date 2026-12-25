# `[F-04b]` Quest-Texte je Spielersprache – Bestandsaufnahme, Entwurf, Umsetzung

> Stand 25.12.2026 · Entscheidung Projektinhaber 25.12.2026 18:20: „Mach erst die quest texte“.
> Grundlage `[F-04a]` (`f04a_mehrsprachigkeit.md`): Sprache je Verbindung, `LOCALE_LANGUAGES: en de`, Mehrsprachen-Text (`ESC "ML"`).
> Nur `[F-04b]`. Nicht Teil davon: Item-/Mob-Namen (`[F-04c]`), weitere Sprachen (`[F-04d]`), Restfälle C++ (`[F-04e]`).
> Commits: `src@5acfca9` + `src@000cb10` (Server-Code), `srv@eb81179` (Texte, `questlib.lua`, Prüfskript), Doku siehe DONE.

## 1. Bestandsaufnahme

### 1.1 Wie Quests übersetzt und geladen werden
| Schritt | Stelle | Befund |
|---|---|---|
| Quellen | `srv:share/locale/english/quest/*.quest` (246, davon 239 in `locale_list`) | Texte stehen **nicht** in den Quests, sondern als Verweis `gameforge.<quest>.<schlüssel>` (z. B. `say(gameforge.change_empire._100_say)`) |
| Übersetzen | `make.py` → `pre_qc.py` → `qc` (`src:src/qc`) → `quest/object/` | `qc` übernimmt den Ausdruck **unverändert** in den Lua-Code (`say ( gameforge . change_empire . _100_say )`) – nichts wird beim Übersetzen eingesetzt. Auch die Menüpunkte (`when 20011.chat.gameforge.x._10_npcChat`) landen als Ausdruck in `.arg`-Dateien. |
| Laufzeit | `src:src/game/questlua.cpp` `InitializeLua` | Ein Lua-Zustand je Kern: `settings.lua` → `questlib.lua` → **`translate.lua`** (setzt die Globale `gameforge`) → **`quest/locale.lua`** (baut die Globale `locale` aus `gameforge` zusammen, z. B. `locale.cancel = gameforge.locale.cancel`) → alle Zustandsdateien → `m2lua_seal` |
| Auswertung | jeder Zugriff `gameforge.x.y` / `locale.x` | **zur Laufzeit** beim Aufruf (globale Tabelle) – mit Ausnahme von `quest/locale.lua`, das beim Laden Texte kopiert und verkettet (`locale.QUEST_TEMP_REWARD = Farbe .. gameforge… .. Farbe`) |
| Chat-Menüs | `questnpc.cpp` `NPC::OnChat` → `ScriptToString(arg)` | `.arg`-Ausdruck wird beim Klick im Haupt-Lua-Zustand ausgewertet, dazu `LC_TEXT("닫기")` |
| Monster-Sprüche | `char.cpp` `CHARACTER::MonsterChat` → `ScriptToString("locale.monster_chat[…]")` | ohne Quest, ohne Spieler; Ergebnis per `PacketAround` an alle Zuschauer |

Ergebnis: Es genügt, **was die Globalen `gameforge` und `locale` beim Zugriff liefern**, je Spieler zu wählen – kein Neuübersetzen der Quests nötig (`.quest`-Dateien und `quest/object` unverändert).

### 1.2 Wege Lua → Spieler und wo der „aktuelle Spieler“ bekannt ist
| Weg | Empfänger | Sprache bekannt über | `[F-04b]` |
|---|---|---|---|
| `say`, `say_title`, `say_reward`, `raw_script`, `setskin`, `select`, `input`, `confirm`, Brief/`send_letter`/`makequestbutton`, `q.set_title`/Zähler/Uhr | aktueller Quest-Charakter (`CQuestManager::SendScript` → `GetCurrentCharacterPtr`) | `GetCurrentCharacterPtr()->GetLanguage()` | gameforge/locale dieses Charakters |
| `notice`, `chat`, `syschat`, `cmdchat` | aktueller Charakter (`ChatPacket "%s"`) | wie oben | wie oben |
| NPC-Menü (`OnChat`, `.arg`) | klickender Spieler | Klick-Paket → `GetPC` | wie oben; „Schließen“ (`LC_TEXT`) über `[F-04a]` |
| `pc.select(vid)`, `begin_other_pc_block(pid)` | danach der gewählte Spieler | `GetPC` setzt den aktuellen Charakter um | Texte danach in dessen Sprache |
| Quest-Timer je Spieler, Login-, Kill-, Level-Ereignisse | der Spieler | `GetPC(pid)` vor dem Ausführen | wie oben; `LC_TEXT` darin jetzt auch in dessen Sprache (`RunState`) |
| `notice_all` | alle Spieler aller Kerne (lokal `SendNotice`, `GG::NOTICE` P2P) | – (viele) | **Mehrsprachen-Text** |
| `notice_in_map`, `say_in_map` | alle auf einer Karte | – | Mehrsprachen-Text (`say_in_map` je Empfänger als Skript) |
| `d.notice`, `d.say_diff_by_item_group` | alle im Dungeon | – | Mehrsprachen-Text |
| `party.chat`, `party.syschat` | alle Gruppenmitglieder | – | Mehrsprachen-Text |
| `notice_multiline(text, f)` (`questlib.lua`, 380 Aufrufe) | je nach `f` | Zeilen werden an `[ENTER]` getrennt – die Zeilenzahl ist je Sprache verschieden | bei `notice_all`/`notice_in_map`/`d.notice`: Zeilen je Sprache (`multilang_lines`) |
| Server-Timer (`server_timer`, `when x.server_timer`) | kein Spieler (`m_pCurrentCharacter = NULL`) | – | Auswertung in der Standardsprache, Ansagen als Mehrsprachen-Text |
| Monster-/NPC-Sprüche (`locale.monster_chat`) | alle Zuschauer | – | je Zuschauer |
| `mob_name()`, `item_name()` in Texten | – | – | **nicht Teil** (`[F-04c]`): Namen bleiben englisch |
| OX-Quiz (`oxquiz.lua`, eigener Ladeweg in `questlua_oxevent.cpp`) | alle Teilnehmer | – | nicht umgestellt (Folgeschritt) |

### 1.3 Zustand der Textdateien (vor `[F-04b]`)
- Kodierung: `translate.lua` und `translate_de.lua` **UTF-8** ohne BOM (wie `locale_string_de.txt` aus `[F-04a]` und die Client-Dateien `cl:assets/locale/locale/de/locale_game.txt`, ebenfalls UTF-8) → keine Umkodierung nötig; kein doppelt kodierter Text gefunden.
- Umfang: `translate.lua` 8.544 Texte + 383 Tabellen, `translate_de.lua` 8.575 Texte + 350 Tabellen. Der Unterschied „2 Zeilen weniger“ sind die zwei in `[2c]` nachgetragenen englischen Einträge `pre_event_heavens_cave._340_say_title`/`_350_say_reward`.
- **33 Schlüssel sind in `translate.lua` `{}` (leere Tabelle) statt Text**, in `translate_de.lua` aber Text. Ursache: Texte ohne Buchstaben (`"%s: %d[ENTER]%s: %d "`, `". "`) und einige Event-Texte gingen beim Export verloren. 9 davon sind Formate aktiver Quests (`main_quest_lv90`–`98`, Flammen-Quests 100–105, `change_empire`) → **Lua-Fehler bei englischen Spielern** („bad argument #1 to 'format' (string expected, got table)“).
- 3 englische Formate haben mehr Platzhalter, als die Quest übergibt (`guild_war_bet._80_say` 3 statt 1, `levelup._90_sayReward` 6 statt 1, `questscroll5._150_sayReward` 4 statt 2) → Lua-Fehler „no value“. Die deutschen Texte passen zur Aufrufstelle.
- **56 Texte in `translate_de.lua` sind französisch** (fast die ganze `flame_dungeon`-Quest „Rotdrachen-Festung“, z. B. „Entrer“, „Temps restant“) und `locale.cancel` = „Annuler“ (75 Verwendungen „Abbrechen“).
- `main_quest_flame_lv99._430_say` (de) enthielt fest „Level 100“, die Quests rufen mit 100 und 101 auf.

## 2. Entwurf und Umsetzung

### 2.1 Ein Lua-Zustand, eine Tabelle je Sprache
Kein Lua-Zustand je Sprache: Quests, Timer, Quest-Zustände (`__codecache`, laufende Dialoge, Server-Timer) gehören zu einem Zustand; mehrere Zustände hätten jede Quest doppelt geladen und Ereignisse doppelt ausgeführt. Stattdessen (`src:src/game/quest_language.cpp/.h`, `lang::Load` aus `InitializeLua`):
1. `translate.lua` = Sprache **en** und Rückfall für alle (wie bisher Pflicht, Startfehler wenn sie fehlt).
2. Für jede weitere Sprache aus `LOCALE_LANGUAGES` `translate_<xx>.lua` daneben (fehlt/fehlerhaft → `syserr` `QUEST_LANGUAGE: … quests use English`, Sprache nutzt Englisch). Jede Untertabelle bekommt eine Metatabelle `__index` = englische Tabelle → **Rückfall Spielersprache → Englisch → nil** (wie bisher bei fehlenden englischen Einträgen).
3. `quest/locale.lua` einmal je Sprache mit deren `gameforge` → `locale` je Sprache.
4. Die Globalen `gameforge` und `locale` werden durch leere **Stellvertreter-Tabellen** ersetzt; `__index` (C-Funktion) liefert die Tabelle der **Textsprache**: erzwungene Sprache (`ScopedTextLanguage`) > Sprache von `CQuestManager::GetCurrentCharacterPtr()` (Spieler) > `locale_text::GetCurrentLanguage()` (`ScopedLanguage`, sonst `LOCALE_DEFAULT_LANGUAGE`). Zuweisungen (`__newindex`) gehen in alle Sprachen. `pairs(gameforge)` liefert jetzt nichts mehr – wird nirgends benutzt (geprüft: Quests, `questlib.lua`, `GFquestlib.lua`, `locale.lua`).
5. `RunState` setzt um jede Fortsetzung `ScopedLanguage(Textsprache)` → auch `LC_TEXT` in Quest-Funktionen kommt bei Quest-Timern und Login-Ereignissen (kein Client-Paket) in der Spielersprache.
6. Prüfung beim Laden: Zugriffe auf `gameforge`/`locale` während des Ladens der Zustandsdateien werden gezählt (`QUEST_LANGUAGE: … accesses while loading quest states`) – gemessen **0**.

Speicher (Start, `syslog`): `QUEST_LANGUAGE: quest texts per player language (en de), 2 translate tables, reverse index 15387 texts; Lua memory 4644 KB for all texts (index 1582 KB)` – rund 4,6 MB je Kern für en+de+zwei `locale`-Tabellen+Rücksuche (vorher nur en+`locale`). Kosten je Zugriff: ein C-Aufruf und zwei Tabellenzugriffe.

**Sandbox `[3c-06]` unverändert:** geladen wird nur während `InitializeLua` (vor `m2lua_seal`) mit `m2lua_dofile` (nur Text-Chunks); kein `io`/`debug`, kein `load`/`loadfile`/`dofile` nach dem Start. Neu sichtbar für Quests sind nur die Stellvertreter, die Funktion `multilang_lines` und ein `string.format`, das dasselbe Ergebnis liefert.

### 2.2 Texte an viele Spieler
Ein Text an viele Empfänger wurde im Kontext **eines** Spielers (oder ohne Spieler) ausgewertet. `lang::ToMulti` macht daraus einen Mehrsprachen-Text (`[F-04a]`, Auswahl je Empfänger in `ChatPacket`/`Select`), wenn der Text
- (a) **genau** ein Text aus `gameforge`/`locale` einer Sprache ist (Rücksuche Text → Pfad, aufgebaut beim Start; Texte aus nur Leer-/Satzzeichen ausgenommen), oder
- (b) das **Ergebnis eines der letzten 32 `string.format`-Aufrufe** mit einem solchen Format ist: `string.format` (die Lua-5.0-Schicht bleibt darunter) merkt sich Format und Argumente; je Sprache wird das Format dieser Sprache mit denselben Argumenten formatiert, Argumente, die selbst bekannte Texte sind (z. B. `locale.empire_names[1]`), werden mit übersetzt (verschachtelt bis Tiefe 4).

Sonst bleibt der Text unverändert (wie vorher: Sprache des Auslösers bzw. Standardsprache).
Umgestellt: `notice_all` (lokal + `GG::NOTICE`, Mehrsprachen-Text bis 4 KB über P2P seit `[F-04a]`), `notice_in_map`, `say_in_map` und `d.say_diff_by_item_group` (Skript je Empfänger, `FSendScriptByLanguage`/`SendScriptByLanguage` in `questlua.cpp`), `d.notice`, `party.chat`/`party.syschat`. `questlib.lua` `notice_multiline`: bei `notice_all`/`notice_in_map`/`d.notice` liefert `multilang_lines(str)` die Zeilen je Sprache (gleiche Trennregel wie die Lua-Schleife), Zeile *i* als Mehrsprachen-Text; hat eine Sprache weniger Zeilen, bleibt ihr Teil leer und `ChatPacketV` sendet ihn nicht (neu: leere Fassung eines Mehrsprachen-Texts wird nicht gesendet).
Monster-/NPC-Sprüche: Zufallszeile einmal gewählt, Spruch je Sprache ausgewertet (`ScopedTextLanguage`), je Zuschauer `Select`.

Abdeckung der Aufrufstellen (alle `.quest`, ohne Kommentare): `notice_multiline(…, notice_all|notice_in_map|d.notice)` 126 (111 Text, 15 `string.format`), `d.notice` 15 (13 erkannt, 1 Tabelle aus `gameforge`-Texten, 1 Debug-Dateiname), `notice_all` 1 (`string.format`), `say_in_map` 6 (5 erkannt, **1 mit `..` verkettet** – `snow_dungeon.quest` Z. 1271, bleibt in der Sprache des Auslösers), `d.say_diff_by_item_group` 2.

### 2.3 Eine Sprache / alter Client
- Nur eine Sprache in `LOCALE_LANGUAGES` (oder keine translate-Datei außer `translate.lua`): **kein** Stellvertreter, **kein** Ersatz von `string.format`, `ToMulti` gibt den Text zurück – Verhalten wie vor `[F-04b]`.
- Alter Client ohne Sprachanhang und unbekannte Sprache: `GetLanguage()` = Standardsprache (`en`) → englische Tabelle (getestet).

## 3. Texte (Änderungen, alle zur Durchsicht)
Prüfskript **`check_translate.py`** (neu, dieser Ordner): liest die Dateien wie Lua, prüft Schlüssel, Typen, Kodierung/Steuerzeichen und **Lua-Formate gegen die Aufrufstellen** (`string.format(gameforge…)`/`string.format(locale…)` in allen Quests und Bibliotheken: 379 Schlüssel, 974 Aufrufstellen; Lua-5.5-Regeln aus `lstrlib.c`). Ergebnis jetzt: **en 0 Fehler, de 0 Fehler** (vorher en 13: 10 × `{}` statt benutztem Text, 3 Formate mit zu vielen Platzhaltern; de 0); Befundliste `f04b_pruefliste.csv` (182 Warnungen).

| Datei | Schlüssel | Änderung | Status |
|---|---|---|---|
| `translate.lua` | `change_empire._240_stringFormat`, `collect_quest_lv90._240_2_say`, `locale.count_prefix`, `locale.guild_your_rank3`, `locale.levelup.slay_them2`, `locale.stash.enlarge_first3`, `main_quest_lv90._760_say`, `main_quest_lv91._770_say`, `main_quest_lv94._1070_say`, `main_quest_lv94._1090_say`, `main_quest_lv95._770_sayReward`, `main_quest_lv96._490_say`, `main_quest_lv97._680_sayReward`, `main_quest_lv98._690_sayReward` (14) | `{}` → Wert aus `translate_de.lua` (nur Platzhalter/Satzzeichen, sprachneutral) | eindeutig |
| `translate.lua` | `hair._011_sayTitle`, `hair._012_say` (Test-Menü nur auf Testservern) | `{}` → „TEST! Apply old hair“, „Adjust hair by entering the item VNUM“ | ungeprüft |
| `translate.lua` | `guild_war_bet._80_say` | Platzhalter an Aufruf (1 Argument): „It seems that guild[ENTER]%s has a good chance of winning.[ENTER]Which guild do you want to bet on?“ | ungeprüft |
| `translate.lua` | `levelup._90_sayReward` | „Received: %s piece(s).“ (Aufruf übergibt „Name Anzahl“) | ungeprüft |
| `translate.lua` | `questscroll5._150_sayReward` | „(Remaining: %s %s)“ (2 Argumente, wie Deutsch) | ungeprüft |
| `translate_de.lua` | 56 × `flame_dungeon.*` | französisch → in `[F-04b]` auskommentiert, seit `[F-04b-1]` (25.12.2026) deutsch aus dem Englischen übersetzt, französische Zeilen ersetzt (im Git-Verlauf); Liste: `f04b_pruefliste.csv`, Art `UNGEPRUEFT` | ungeprüft |
| `translate_de.lua` | `locale.cancel` | „Annuler“ → „Abbrechen“ (wie `locale.guild.cancel`) | eindeutig |
| `translate_de.lua` | `main_quest_flame_lv99._430_say` | „Level 100“ → „Level %d“ | eindeutig |
| `translate_de.lua` | `pre_event_heavens_cave._340_say_title`, `_350_say_reward` | neu „Größte Spender:“, „%d. %d Yang“ | ungeprüft |

**Abdeckung nach `[F-04b]`** (seit `[F-04b-1]`: de 8.577 Texte, kein `W-MISSING`): en 8.560 Texte; de 8.521 eigene Texte – von den 8.560 englischen Schlüsseln fehlen in de **56** (alle `flame_dungeon`, Rückfall Englisch). Dazu 17 Schlüssel nur deutsch (`W-TYPE`, englisch `{}`, von keiner Quest benutzt: `gamesultan`, `ingame_message`, `collect_quest_lv90._240_2_say`… nicht benutzt), 10 deutsche Texte gleich dem englischen (`W-SAME`, fast nur Debug-Ausgaben).

**Nur gemeldet, nicht geändert** (`f04b_pruefliste.csv`): 55 × `W-ARGS en` (englischer Text zeigt Angaben nicht, die die Quest übergibt – z. B. „Task:“ statt „Auftrag %s“; deutsch vollständig), 35 × `W-PH` (Texte ohne `string.format` mit `%`-Folgen; meist englische Texte wie „Yang: %d“, die per `..` verkettet werden und `%d` wörtlich zeigen – die deutschen sind an die Verkettung angepasst), 8 × `W-INTSTR` (`%d` ↔ `%s`, Anzeige gleich), 1 × `W-CALL` (`main_quest_flame_lv100.quest` Z. 96 übergibt 1 statt 2 Argumente an `main_quest_lv98._670_sayReward` → Lua-Fehler in allen Sprachen; Quest-Fehler → `[F-06]`). In `main_quest_flame_lv103.quest` Z. 216 steht ein CP949-Literal (koreanischer Mob-Name) statt `mob_name()` → `[F-04c]`/`[F-06]`.

## 4. Tests (Arbeitsumgebung, nicht im Repo)
Laufzeitkopie `/tmp/rt` mit `LOCALE_LANGUAGES: en de`, aktuellen Text-/`locale_string`-Dateien und einer **nur dort** übersetzten Testquest `/tmp/f04b/q/f04b_test.quest` (mit dem neuen `qc`, 8 Objektdateien, danach entfernt): NPC 20016 Menüpunkte „F04B Dialog“ (`say_title`, `say`, `select`), „F04B Notice“ (`notice_all`, `notice_multiline(string.format(…, pc.name), notice_all)`, `string.format` mit `locale.empire_names[1]`, unbekannter Text, `say_in_map`, `notice_multiline(…, notice_in_map)`, `server_timer`) und Server-Timer (`notice_all`, `string.format`, `notice_multiline`).
- `/tmp/f04b/f04btest.py` (A = KiTest `de` Kern 1, B = KiEmp2 `en` Kern 2): **33/33** – Menü inkl. „Schließen“/„Close“, Dialog/`select` je Sprache („Einverstanden/Abbrechen“ – „Understood./Cancel“), `notice_all` A deutsch / B (P2P) englisch, mehrzeilig 2 Zeilen de / 1 Zeile en, Reichsname im Format übersetzt, unbekannter Text unverändert, Server-Timer je Sprache, keine Steuerzeichen/leeren Zeilen beim Client, gleiche Karte: `say_in_map`/`notice_in_map` A deutsch, B englisch; alter Client und Sprache `xx` → Englisch.
- `/tmp/f04b/mchat.py`: derselbe NPC-Spruch (VID 2800) beim de-Zuschauer „Mein Sonnenschein...“, beim en-Zuschauer „You are my sunshine...“.
- `syserr` ohne `LUA`-/`QUEST_LANGUAGE`-Fehler; Regression/CI: DONE `[F-04b]`.

## 5. Grenzen / Folgeschritte
- Mit `..` verkettete Texte an viele Spieler (1 Stelle `snow_dungeon.quest` Z. 1271) und Formate, deren Ergebnis vor der Ansage weiterverarbeitet wird, bleiben in der Sprache des Auslösers. Abhilfe bei Bedarf in der Quest (`string.format` bzw. zwei Ansagen) → `[F-06]`.
- Namen in Quest-Texten (`mob_name`, `item_name`, `pc.name` ist ein Spielername) → `[F-04c]`.
- OX-Quiz (`oxquiz.lua`/`oxquiz_germany.lua`) und weitere Sprachen (`translate_<xx>.lua` für cz … tr: dieselben Exportfehler zu erwarten, `translate_fr.lua` enthält u. a. deutsche Texte) → `[F-04d]`; vor Aufnahme in `LOCALE_LANGUAGES` `check_translate.py --lang <xx>`.
- Englische Textfehler (`W-ARGS en`, `W-PH`) und die 56 deutschen `flame_dungeon`-Texte (`[F-04b-1]`, ungeprüft): Durchsicht Projektinhaber.
