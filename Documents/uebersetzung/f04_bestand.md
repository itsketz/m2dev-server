# `[F-04]` Item-/Mob-Namen übersetzen – Bestandsaufnahme

> Stand 25.12.2026 · nur gelesen, **keine Spieldatei geändert**. **Nachtrag `[F-04a]`:** der Server lädt jetzt `locale_string_de.txt` zusätzlich (Sprache je Spieler, `f04a_mehrsprachigkeit.md`); Item-/Mob-Namen weiter nur Englisch → `[F-04c]`. Grundlage: `srv:share/conf/*_names*.txt`, `item_proto.txt`, `mob_proto.txt` (Branch `ki`), Client `cl:assets/locale/locale/<sprache>/item_proto`, `mob_proto`, `itemdesc.txt`, `common/item_list.txt` (Branch `ki`), Quellcode `itsketz/m2dev-server-src` (`src/db/ClientManagerBoot.cpp`) und `itsketz/m2dev-client-src` (`GameLib/ItemManager.cpp`, `UserInterface/PythonNonPlayer.cpp`, `DumpProto/dump_proto.cpp`).
> Die binären Client-Dateien `item_proto` (`MIPX`) und `mob_proto` (`MMPT`) wurden zum Zählen mit einem eigenen Lesewerkzeug (LZO + XChaCha20 wie `EterBase/lzo.cpp`/`tea.cpp`, Schlüssel aus dem Client-Quellcode) entpackt – nur gelesen, nicht neu geschrieben.

## 1. Wo die Namen liegen

| Ort | Datei(en) | Inhalt | wird genutzt von |
|---|---|---|---|
| Server | `share/conf/item_proto.txt`, `mob_proto.txt` | 5.748 Items (davon 150 Bereichszeilen `110000~110099` …), 1.338 Mobs; Spalte `ITEM_NAME(K)`/`NAME` enthält **englische** Namen (kein Koreanisch mehr) | `db` beim Start |
| Server | `share/conf/item_names.txt`, `mob_names.txt` | Englisch (Basis), 5.748 / 1.338 Zeilen | `db` lädt **nur diese** (`ClientManagerBoot.cpp` Z. 197/550) → Namen in Server-Meldungen (z. B. „%s erhalten“) |
| Server | `share/conf/item_names_<xx>.txt`, `mob_names_<xx>.txt` | 15 Sprachen: `ae cz de dk es fr gr hu it nl pl pt ro ru tr`, je gleiche Vnum-Menge | **von keinem Code geladen** (nur Vorlage) |
| Server | `share/locale/english/locale_string_de.txt`, `translate_de.lua`, `oxquiz_germany.lua` | deutsche Server-/Quest-Texte | **nicht geladen** – der Server lädt `locale/english/locale_string.txt` (`locale_service.cpp` Z. 437) |
| Client | `locale/<xx>/item_proto`, `mob_proto` (binär) | je Eintrag `szName` (= englischer Basisname) + `szLocaleName` (= Name der Sprache) | Client zeigt **`szLocaleName`** (`ItemData.cpp` Z. 176, `PythonNonPlayer.cpp` Z. 77/141) |
| Client | `locale/<xx>/itemdesc.txt` | Vnum, Name, Beschreibung (Tooltip); `de`: 2.408 Zeilen, 2.205 mit Beschreibung | Tooltip-Text |
| Client | `locale/common/item_list.txt` | Vnum, Typ, Symbol, Modell – **keine Namen** | Symbole/Modelle |

**Woher die deutschen Namen im Client kommen:** `DumpProto` (`m2dev-client-src/src/DumpProto/dump_proto.cpp` Z. 537/777 ff.) baut die Client-`item_proto`/`mob_proto` aus `item_proto.txt`/`mob_proto.txt` + `item_names.txt`/`mob_names.txt` des jeweiligen Arbeitsordners. Abgleich: Client `de` `szLocaleName` = Server `item_names_de.txt` bei **allen 5.748 Items** und `mob_names_de.txt` bei **1.337 von 1.338 Mobs** (Ausnahme 10097: Server mit Leerzeichen am Ende). Client-`szName` = Server `item_names.txt`/`item_proto.txt` bei allen Items. Die deutschen Namen sind also schon vollständig in den Client eingebaut; die Server-Dateien `_de` sind die Quelle dafür.

**Folge für deutschsprachige Spieler heute:** Im Client (Inventar, Tooltip, Zielanzeige) erscheinen die deutschen Namen. Texte, die der **Server** schickt (Chat-/Systemmeldungen mit Itemnamen, `locale_string`-Texte, Quests), sind englisch, weil der Server nur die englischen Dateien lädt. Ob der Server auf Deutsch umgestellt wird (eine Sprache je Server: `item_names.txt`/`mob_names.txt`/`locale_string.txt`/Quest-`translate.lua` durch die `_de`-Fassungen ersetzen), ist eine **Entscheidung des Projektinhabers** – nicht Teil dieser Liste.

## 2. Zahlen je Sprache

### Items (5.748 Zeilen; Server = Client, gleiche Zahlen)

| Sprache | gleich wie Englisch | nur `?` | Platzhalter | Zeichensalat (koreanisch, falsch kodiert) |
|---|---:|---:|---:|---:|
| Englisch (Basis) | – | 0 | **143 × `NoNAme`** | 11 |
| **Deutsch** | **81** | **1** (30315 `???`) | **29 × „Siehe Kommentar“** | **11** |
| es | 66 | 0 | – | 86 |
| ru | 136 | 0 | – | 0 |
| tr | 173 | 0 | – | 2 |
| pl / it / hu / gr | 187 / 191 / 205 / 166 | 0 | – | 0 / 2 / 0 / 0 |
| cz / fr / nl / ae | 240 / 269 / 288 / 120 (Server) bzw. 270 (Client) | 0 | – | 0 / 11 / 2 / 0 |
| pt / dk / ro | 310 / 315 / 320 | 0 | – | 2 / 2 / 0 |

Die 81 deutschen „gleich wie Englisch“ sind fast nur Eigennamen in Umschrift (z. B. Rüstungen `Gang-Ma`, `Ho-Young`, Waffen `Chakram+0…9`, `Amija+0…9`, Vnum 1 `Yang`, Vnum 2 `By TMP4`) – kein Übersetzungsbedarf, nur kurz prüfen.
Von den 143 englischen `NoNAme` haben **113 einen echten deutschen Namen** (77 Material, 16 Verbrauch, 10 Geschenkboxen, 6 Unique, 2 Spezial, 1 Quest, 1 Blend) – hier fehlt nur Englisch; bei 30 fehlen beide (29 „Siehe Kommentar“ + 30315).
Zeichensalat Deutsch (= Englisch, 11 Zeilen): 41319 „흑사갑“, 45155 „흑사투구“, 53507–53515 „녹각 보관함“ (koreanisch, als Latin‑1 gelesen; Original über `latin1 → cp949` lesbar).
`itemdesc.txt` (de): 203 Vnums ohne Eintrag in `item_proto`, 1 Namensabweichung (30332 `Nordstern` vs. `Nordsterne`).

### Mobs (1.338 Zeilen)

| Sprache | gleich wie Englisch | nur `?` | Zeichensalat |
|---|---:|---:|---:|
| Englisch (Basis) | – | **118** | 18 (+ 12 × `NoNAme`) |
| **Deutsch** | **389** (davon 118 `?`, **271 echte Gleichheit**) | **118** | **18** |
| andere Sprachen | 271–406 | 118 (außer `ae`: 0) | 0–18 (`ae cz gr hu pl ro ru`: 0) |

Die 271 deutschen Gleichheiten sind ganz überwiegend Eigennamen (`Mu-Rang`, `Beran-Setaou`, `Azrael`, `Nemere` …); auffällig nur **11** mit englischen Wörtern: `General Yonghan/Huashin/Outis/Kappa/Lobster/Ogg/Albus` (Titel „General“ – im Deutschen gleich), `white lion` (20114, klein geschrieben, unübersetzt), `Young-Ji`, `Metin Tu-Young`, `Heuk-Young` (Eigennamen). Außerdem Platzhalter-artige Namen wie `phoenix1` (34001, de = en).
Bei den 12 englischen `NoNAme` (1310, 7037, 7044, 7045, 7062, 20119, 20389, 33003–33007) hat Deutsch einen Namen.

**Die 118 `?`-Mobs** (`mob_proto.txt` und alle `mob_names*.txt` außer `ae`): Die Koreanischen Originalnamen sind beim Umkodieren verloren gegangen. Sie lassen sich **wiederherstellen**: die Client-Sprache `ae` enthält bei diesen Vnums den koreanischen EUC-KR-Text als arabisch gelesenen Zeichensalat; `cp1256 → cp949` ergibt bei **106 von 118** lesbares Koreanisch (99 plausibel, 7 Zeichensalat: 11106/11108/11110/11112/11114/11116, 20096; 12 sind dort echtes Arabisch). Ebenso ergeben die 18 Zeichensalat-Mobs (10097/10098, 20220–20227, 34004, 34009, 34011–34016) (`latin1 → cp949`) Koreanisch (z. B. 10097 „거미동굴2층“, 20220 „크리스마스 순록“, 34011 „아기 백곰“).
Aufteilung der 118: 46 `WARP` (unsichtbare Warp-Punkte, Name = Ort + Koordinaten, Level 70), 42 `MONSTER` (30 × Level 60–89, 12 × Level 90+), 30 `NPC` (29 × Level 1–29 – Reittiere 20120–20218, Shop-NPC 30000/30001, 33001 …). **41** haben einen anderen, benannten Mob mit gleichem Modellordner (`FOLDER`, z. B. `orc_lord`, `spider_queen`), dessen Name als Vorlage dienen kann; bei 76 (alle WARP, 11106–11117, 11506–11510, mehrere NPC) ist der Ordner leer, bei 1 (34002) gibt es keinen benannten Mob mit diesem Modell.

## 3. Vorschlag Ablauf in Paketen

Jedes Paket = eine CSV im Format von `2b14_fehlende_texte.csv` (Spalten `Nr;Schlüssel;Stelle im Code;Englisch;Deutsch;Quelle;Hinweis`, hier `Schlüssel` = Vnum, `Stelle im Code` = Typ/Untertyp/Level), Prüfung mit `check_placeholders.py` (doppelte Vnums, leere Felder), Durchsicht durch den Projektinhaber, erst dann Eintrag in `item_names(_de).txt`/`mob_names(_de).txt` **und** Neuerzeugung der Client-`item_proto`/`mob_proto` (DumpProto) sowie ggf. `itemdesc.txt`.

| Paket | Inhalt | Umfang | Quelle der Namen |
|---|---|---:|---|
| M1 | Mob-Bosse/Monster ohne Namen (`?`), Level 60–89 und 90+ (8600–8615 Boss-Kopien, 1096, 2431–2454, 11106–11117, 11506–11510) | 42 | wiederhergestelltes Koreanisch + Name des Mobs mit gleichem Modell |
| M2 | NPC/Reittiere ohne Namen oder mit Zeichensalat (20096, 20120–20125, 20201–20227, 30000/30001, 33001, 34002–34016) | 30 + 16 | wiederhergestelltes Koreanisch, vorhandene Reittier-Namen (`Pony`, `Pferd`, `Löwe`) |
| M3 | Warp-Punkte (10037–10092, 10097/10098) | 46 + 2 | Muster der vorhandenen Warp-Namen (`Roter_Wald 11199 708`, `Drachenpforte 1731 12205`) – für Spieler unsichtbar, geringste Priorität |
| M4 | Englische `NoNAme`-Mobs mit deutschem Namen, `white lion`, `phoenix1` | 12 + 2 | nur Englisch nachziehen |
| I1 | Items ohne deutschen Namen (`Siehe Kommentar`, `???`), nach Typ: 27 Material (Leder-Untertyp 30538–30579, 31047, 31067, 71122), 2 `ITEM_NONE` (50184/50185), 1 Spezial (30315) | 30 | unklar – kein Koreanisch im Bestand; zuerst klären, ob die Items im Spiel vorkommen |
| I2 | Items mit Zeichensalat (41319, 45155, 53507–53515) | 11 | über `latin1 → cp949` lesbares Koreanisch |
| I3 | Englische `NoNAme` mit deutschem Namen, nach Typ (77 Material, 16 Verbrauch, 10 Geschenkbox, 6 Unique, 4 Rest) | 113 | Englisch aus dem deutschen Namen ableiten |
| I4 | Kurzprüfung der 81 Item- und 271 Mob-Gleichheiten (Eigennamen), `itemdesc.txt`-Abweichung 30332, 203 alte `itemdesc`-Zeilen | – | Entscheidung je Zeile |

Für Waffen/Rüstungen (2.911 Zeilen) und alle übrigen Typen besteht im Deutschen **kein** Übersetzungsbedarf (abgesehen von den Paketen oben).

## 4. Beispielzeilen (30)

„Koreanisch“: aus dem Bestand wiederhergestellt (Mobs über Client `ae` bzw. Zeichensalat) – für Items gibt es im Bestand keine koreanischen Namen. „Vorschlag“ ist ein Vorschlag zur Durchsicht, keine Eintragung.

| Vnum | Koreanisch | Englisch | Deutsch vorhanden? | Vorschlag |
|---|---|---|---|---|
| Mob 8600 | 웅귀대족장 („Großhäuptling der Ungui/Orks“) | `?????` | nein (`?????`) | EN „Chief Orc“, DE „Oberork“ (wie 691, gleiches Modell `orc_lord`, BOSS Lv 73) |
| Mob 8601 | 웅귀대족장 | `?????` | nein | wie 8600 (KING Lv 86) – ggf. Zusatz zur Unterscheidung (Entscheidung) |
| Mob 8602 | 밀교대주교 („Großerzbischof des Geheimkults“) | `?????` | nein | EN „Dark Leader“, DE „Dunkler Anführer“ (wie 791, Modell `milgyo_founder`) |
| Mob 8604 | 명사귀왕 („König der Toten“) | `????` | nein | EN „Demon King“, DE „Dämonenkönig“ (wie 1091, Modell `skeleton_king`) – unklar, wörtlich abweichend |
| Mob 8606 | 사신 („Todesbote“) | `??` | nein | EN „Death Reaper“, DE „Sensenmann“ (wie 1093) |
| Mob 8608 | 구미호 („Neunschwänziger Fuchs“) | `???` | nein | EN „Nine Tails“, DE „Neunschwanz“ (wie 1901) |
| Mob 8610 | 누렁투범귀 („Gelber Tigergeist“) | `?????` | nein | EN „Yellow Tiger Ghost“, DE „Gelber Tigergeist“ (wie 1304) |
| Mob 8612 | 여왕거미 („Spinnenkönigin“) | `????` | nein | EN „Queen Spider“, DE „Königinnenspinne“ (wie 2091) |
| Mob 8614 | 거대사막거북 („Riesige Wüstenschildkröte“) | `??????` | nein | EN „Giant Tortoise“, DE „Große Wüstenschildkröte“ (wie 2191) |
| Mob 1096 | 진사귀왕 („Wahrer Totenkönig“) | `????` | nein | unklar – Modell `skeleton_king` (wie 1091 „Dämonenkönig“), Lv 75 |
| Mob 2431 | 천의병사 („Soldat des Cheon-ui“) | `????` | nein | unklar – Modell `ch_footman` wie 2401 „Setaou-Kämpfer“; Bezug 천의 prüfen |
| Mob 2454 | 진천의장수 („Wahrer Cheon-ui-General“) | `?????` | nein | unklar – Modell `ch_officer` wie 2414 „Setaou-Kommandant“ |
| Mob 11506 | 봉화 („Signalfeuer“) | `??` | nein | EN „Beacon Fire“, DE „Leuchtfeuer“ (wörtlich; KNIGHT Lv 100, kein Modell) |
| Mob 20120 | 청의전갑호 („Blau gekleideter Kampfrüstungs-Tiger“) | `?????` | nein | unklar – Reittier (Modell `pony`); Bedeutung von 전갑 („Kampfrüstung“) prüfen |
| Mob 20204 | 전갑사자 („Kampfrüstungs-Löwe“) | `???????` | nein | unklar – Reittier, Modell `lion` (wie 20113 „Löwe“), z. B. „Gepanzerter Löwe“ |
| Mob 20220 | 크리스마스 순록 („Weihnachts-Rentier“) | Zeichensalat | nein (Zeichensalat) | EN „Christmas Reindeer“, DE „Weihnachtsrentier“ |
| Mob 30000 | 개인상점 („Privater Laden“) | `????` | nein | EN „Private Shop“, DE „Privater Laden“ (Begriff aus `locale_string_de.txt`) |
| Mob 33001 | 모험가의 해골 („Schädel des Abenteurers“) | `?????? ???` | nein | EN „Adventurer's Skull“, DE „Schädel des Abenteurers“ |
| Mob 10063 | 귀목림 3031 266 („Geisterwald“) | `??? 3031 266` | nein | EN „Ghost_Forest 3031 266“, DE „Geisterwald 3031 266“ (Muster vorhandener Warp-Namen, Kartenname Client `MAP_TRENT`) |
| Mob 10097 | 거미동굴2층 7040 5235 („Spinnenhöhle Ebene 2“) | Zeichensalat | nein (Zeichensalat, Leerzeichen am Ende) | Muster der Warp-Namen, z. B. „Spinnendungeon_2 7040 5235“ – Ortsname mit Client-Kartennamen abgleichen |
| Mob 20114 | – | `white lion` | nein (`white lion`) | EN „White Lion“, DE „Weißer Löwe“ |
| Mob 34001 | – | `phoenix1` | nein (`phoenix1`) | unklar – Platzhalter (Modellname); Haustier/Phönix? |
| Mob 1310 | – | `NoNAme` | ja: „Böser gelber Tigergeist“ | nur EN ergänzen, z. B. wie 1306 „Elite Yellow Tiger Ghost“ (gleicher deutscher Name) |
| Item 30315 | – | `NoNAme` | nein (`???`, Beschreibung „I dont know what this is“) | unklar – `ITEM_SPECIAL`/`SPECIAL_MAP`; Herkunft klären |
| Item 30538 | – | `NoNAme` | nein („Siehe Kommentar“) | unklar – Material (Leder-Untertyp); prüfen, ob im Spiel erhältlich |
| Item 30526 | – | `NoNAme` | ja: „Gold-Doppelring“ | nur EN: „Gold Double Ring“ |
| Item 41319 | 흑사갑 („Schwarze Schlangenrüstung“) | Zeichensalat | nein (Zeichensalat) | unklar – Wortsinn 흑사 („schwarze Schlange/Sand“) prüfen; Rüstungsreihe abgleichen |
| Item 53507 | 녹각 보관함 („Aufbewahrungskiste für Hirschgeweih“) | Zeichensalat | nein (Zeichensalat; 53507–53515 gleich) | unklar – wörtlich „Geweih-Truhe“; Zweck klären |
| Item 30332 | – | `North Star` | ja: Proto „Nordsterne“, `itemdesc` „Nordstern“ | eine Form festlegen (Einzahl wie EN) |
| Item 11503 | – | `Ho-Young` | ja (gleich `Ho-Young`) | unverändert (Eigenname der Rüstung) |

## 5. Offene Punkte für den Projektinhaber
1. Soll der Server Deutsch sprechen (deutsche Dateien statt englischer laden) oder bleibt Englisch Server-Sprache und nur der Client ist deutsch?
2. Paketreihenfolge M1 → I2 → M2 → I1 → I3/M4 → M3 → I4 bestätigen.
3. Bei Boss-Kopien (8600–8615, je BOSS Lv 73 und KING Lv 86): gleicher Name wie das Original oder Zusatz?
4. Wiederherstellung des Koreanischen aus Client `ae`/Zeichensalat als Hilfsspalte zulassen (nur zur Bedeutung, nicht zum Eintragen).
