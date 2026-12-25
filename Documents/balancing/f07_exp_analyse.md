# `[F-07]` EXP-Raten und Level-Dauer – Analyse

- **Stand:** 25.12.2026 · Claude Opus 5.5 (Unteragent) · **nur Analyse, keine Spieldaten oder Code geändert**
- **Grundlage:** `srv@ki` (Daten) und `src@ki` (Code, nur gelesen), Grundbonus `[2a-21]` (DONE „Feature `[2a-21]`“)
- **Rechenmodell:** `Documents/balancing/f07_calc.py` (Standardbibliothek + `numpy`, für Bilder `matplotlib`), Ausgabe `f07_ausgabe.txt`, Bilder `f07_exp_table.png`, `f07_kumuliert.png`
- **Neu rechnen:** `python3 f07_calc.py --png` (Parameter: `--tref-scale`, `--overhead`, `--share`, `--maxdelta`, `--target`, `--json`)

> **Lesehinweis:** Die EXP-Tabelle, Mob-Werte, Spawns und Quest-Belohnungen sind exakt aus den Dateien gelesen.
> Die **Spielzeiten sind ein Modell** mit offengelegten Annahmen (Kap. 3) – sie zeigen Größenordnungen und
> vor allem **Verhältnisse** (wo wird es plötzlich langsam, was bringt welcher Bonus). Absolute Stunden
> schwanken je nach Spielweise um Faktor 3–5, darum stehen überall Spannen.

## 0. Kurzfassung

| Ziel (kumuliert, Stunden online, solo) | ohne Grundbonus (alt) | **Grundbonus +50 % (jetzt)** | jetzt + Event +50 % |
|---|---|---|---|
| Stufe 75 | 128 – 754 (mittel 485) | **85 – 502 (mittel 323)** | 64 – 377 (mittel 242) |
| Stufe 90 | 498 – 2.936 (mittel 1.891) | **332 – 1.958 (mittel 1.261)** | 249 – 1.468 (mittel 946) |
| Stufe 99 | 1.014 – 6.000 (mittel 3.887) | **676 – 4.000 (mittel 2.592)** | 507 – 3.000 (mittel 1.944) |
| Stufe 105 | 2.136 – 12.651 | **1.424 – 8.434 (mittel 5.478)** | 1.068 – 6.326 |
| Stufe 110 | 4.315 – 25.591 | **2.877 – 17.061 (mittel 11.111)** | 2.157 – 12.796 |
| Stufe 120 | 41.897 – 248.727 | **27.952 – 165.943 (mittel 108.269)** | 20.948 – 124.363 |

(Spanne = Szenario „Profi (Pulls)“ bis „langsam“, Kap. 3.)

**Wichtigste Befunde**

1. **Der Grundbonus wirkt fast exakt linear:** alle Zeiten × 1/1,5 (−33 %), mit Event × 1/2 (−50 %). Der Deckel
   `NextExp/10` je Kill greift bei normalen Karten praktisch nie. Am Verhältnis der Stufen untereinander ändert der Bonus nichts –
   die Mauern bleiben Mauern.
2. **Top-3-Mauern** (Kap. 5):
   - **Stufe 76–82:** Die EXP/h fällt im Modell von ≈ 8 Mio. (Stufe 60–72) auf ≈ 2,7 Mio. (Stufe 77–81), weil für dieses Band
     keine gute Karte existiert (Rote Geisterbäume `trent02` und Teufelskatakombe liefern 0,12–0,33 EXP je HP, die Grotte 1
     erst ab ≈ 82 nutzbar). Zugleich springt die Tabelle bei **78 um +43 %** (165,7 → 237,0 Mio.). Je Stufe 40–145 h statt 10–15 h.
   - **Stufe 91–99:** Tabelle springt bei **91 um +40 %** (743,7 Mio. → 1,04 Mrd.), danach +10 %/Stufe; die beste Karte bleibt die
     Grotte 2 (Mobs Stufe 87–97), deren EXP durch den Stufenabstand sinkt. 105 → 276 h je Stufe.
   - **Ab Stufe ≈ 100 (bis 120):** Die neuen Karten (Drachenfeuer-Kap, Nephritbucht, Donnerberge, Nebelwald, Feuerdungeon) haben
     Mobs Stufe 95–107 mit **≈ 0,2 EXP je HP – rund 5 × weniger als die Grotte 2 (≈ 1,0)**. Ab ≈ 105 gibt es keine Mobs mehr über
     der eigenen Stufe, der Stufenabstand drückt die EXP (Stufe 115: Mobs 15 Stufen tiefer → 1 %). Ergebnis: 110 → 120
     ist im heutigen Datenstand **praktisch unerreichbar** (Modell: ~ 97.000 h). Die EXP-Tabelle selbst ist ab 99 fast flach
     (2,05 → 2,50 Mrd.), das hilft nicht, weil die Mob-EXP fehlt.
3. **Quests** decken 1–30 rund 30 % der benötigten EXP, danach nur noch 7–14 %, ab 105 fast nichts (Kap. 4).
4. **Gruppe:** 2–4 Spieler gleicher Stufe bekommen je Kopf ≈ 0,7–1,05 × der Solo-EXP, 7–8 Spieler 1,05–1,64 × (Kap. 6). Gruppenspiel lohnt sich erst ab 5 Spielern deutlich.
5. **Maximalstufe:** Der Code setzt `gPlayerMaxLevel = 99` (`src/game/config.cpp` Z. 127), überschreibbar mit `PLAYER_MAX_LEVEL` in
   `game.txt`. `game.txt` wurde in diesem Lauf **nicht gelesen** (Datei enthält Zugangsdaten). Für den Ausrüstungspfad `[F-09]`
   (75 → 90 → **110**) muss `PLAYER_MAX_LEVEL` ≥ 110 gesetzt sein – bitte prüfen.
6. **Empfehlung:** **Variante A** (gezielte Datenkorrektur der drei Mauern, Kap. 8) zuerst, danach mit Testspielern messen und
   den globalen Wert `BONUS_EXP_PCT` fein einstellen. Variante C (neue Tabelle aus Zielzeiten) als spätere größere Überarbeitung.

## 1. Datenquellen und EXP-Formel

| Was | Datei / Stelle |
|---|---|
| EXP-Tabelle | `src/game/constants.cpp` `exp_table_common[121]` (Z. 61). Locale `english` setzt keine eigene Tabelle (`locale_service.cpp` Z. 426 ff.), daher greift `LocaleService_TransferDefaultSetting` Z. 1159 → `exp_table_common`. Locale aus `sql/common.sql` (`LOCALE` = `english`). |
| Stufenabstand | `aiPercentByDeltaLev_euckr` (`constants.cpp` Z. 353), Makro `CALCULATE_VALUE_LVDELTA` (`constants.h` Z. 110) |
| Gruppenbonus | `CHN_aiPartyBonusExpPercentByMemberCount` (`constants.cpp` Z. 855, gilt weil `g_iUseLocale = TRUE`), `party.cpp` Z. 1637 ff., +5 % Langzeitbonus Z. 1363 |
| Todesverlust | `aiExpLossPercents` (`constants.cpp` Z. 812), `char_battle.cpp` Z. 330, Deckel 800.000 (`LC_IsEurope`, `english` zählt dazu) |
| EXP-Vergabe | `GiveExp` (`char_battle.cpp` Z. 2455–2590), Verteilung `DistributeExp` Z. 2736 ff. |
| Monster | `share/conf/mob_proto.txt` (Stufe, Rang, HP, EXP) |
| Spawns | `share/locale/english/map/<karte>/regen.txt`, `stone.txt`, `boss.txt`; Gruppen `group.txt`, `group_group.txt`; aktive Karten `channels.py` `MAP_ALLOW_NORMAL` (36 Karten mit Monstern) |
| Quests | aktive Quests laut `quest/locale_list`; `pc.give_exp2`/`give_exp`/`give_exp_perc`; Stufenquest `levelup.quest` + `questlib.lua` `special.levelup_*` |

**Reihenfolge in `GiveExp` (Spieler bekommt EXP für einen Kill):**

```
e = MobEXP × Stufenabstand%/100                       (CALCULATE_VALUE_LVDELTA)
e = e × (100 + Grundbonus + priv + (mob_exp − 100)) / 100   ([2a-21], BaseBonus_GetSum)
e += Ringe/Medaillen/Reittier/Premium/Hochzeit/Mall-Punkte  (je eigener Faktor; hier nicht angesetzt)
e = min(e, NextExp/10)                                 (Deckel je Kill)
e = AdjustExpByLevel(e)                                 (nur Stufe > 120 → hier ohne Wirkung)
```

Quest-EXP (`pc.give_exp2`) wird **ohne** Grundbonus direkt gutgeschrieben (`questlua_pc.cpp` Z. 1066). Metin-Steine:
Monster, die ein Stein ruft, geben die Hälfte ihrer EXP an den Stein, der sie beim Zerstören verteilt (`char_battle.cpp` Z. 2818) – in Summe gleich.

## 2. EXP-Tabelle Stufe 1–120

![EXP je Stufe](f07_exp_table.png)

*„benötigt“ = EXP von Stufe L nach L+1 (`exp_table_common[L]`); „kumuliert“ = Summe bis zum Erreichen von Stufe L.*

| Stufe | benötigt | kumuliert | Stufe | benötigt | kumuliert | Stufe | benötigt | kumuliert |
|---|---|---|---|---|---|---|---|---|
| 1 | 300 | 0 | 2 | 800 | 300 | 3 | 1.500 | 1.100 |
| 4 | 2.500 | 2.600 | 5 | 4.300 | 5.100 | 6 | 7.200 | 9.400 |
| 7 | 11.000 | 16.600 | 8 | 17.000 | 27.600 | 9 | 24.000 | 44.600 |
| 10 | 33.000 | 68.600 | 11 | 43.000 | 101.600 | 12 | 58.000 | 144.600 |
| 13 | 76.000 | 202.600 | 14 | 100.000 | 278.600 | 15 | 130.000 | 378.600 |
| 16 | 169.000 | 508.600 | 17 | 219.000 | 677.600 | 18 | 283.000 | 896.600 |
| 19 | 365.000 | 1.179.600 | 20 | 472.000 | 1.544.600 | 21 | 610.000 | 2.016.600 |
| 22 | 705.000 | 2.626.600 | 23 | 813.000 | 3.331.600 | 24 | 937.000 | 4.144.600 |
| 25 | 1.077.000 | 5.081.600 | 26 | 1.237.000 | 6.158.600 | 27 | 1.418.000 | 7.395.600 |
| 28 | 1.624.000 | 8.813.600 | 29 | 1.857.000 | 10.437.600 | 30 | 2.122.000 | 12.294.600 |
| 31 | 2.421.000 | 14.416.600 | 32 | 2.761.000 | 16.837.600 | 33 | 3.145.000 | 19.598.600 |
| 34 | 3.580.000 | 22.743.600 | 35 | 4.073.000 | 26.323.600 | 36 | 4.632.000 | 30.396.600 |
| 37 | 5.194.000 | 35.028.600 | 38 | 5.717.000 | 40.222.600 | 39 | 6.264.000 | 45.939.600 |
| 40 | 6.837.000 | 52.203.600 | 41 | 7.600.000 | 59.040.600 | 42 | 8.274.000 | 66.640.600 |
| 43 | 8.990.000 | 74.914.600 | 44 | 9.753.000 | 83.904.600 | 45 | 10.560.000 | 93.657.600 |
| 46 | 11.410.000 | 104.217.600 | 47 | 12.320.000 | 115.627.600 | 48 | 13.270.000 | 127.947.600 |
| 49 | 14.280.000 | 141.217.600 | 50 | 15.340.000 | 155.497.600 | 51 | 16.870.000 | 170.837.600 |
| 52 | 18.960.000 | 187.707.600 | 53 | 19.980.000 | 206.667.600 | 54 | 21.420.000 | 226.647.600 |
| 55 | 22.930.000 | 248.067.600 | 56 | 24.530.000 | 270.997.600 | 57 | 26.200.000 | 295.527.600 |
| 58 | 27.960.000 | 321.727.600 | 59 | 29.800.000 | 349.687.600 | 60 | 32.780.000 | 379.487.600 |
| 61 | 36.060.000 | 412.267.600 | 62 | 39.670.000 | 448.327.600 | 63 | 43.640.000 | 487.997.600 |
| 64 | 48.000.000 | 531.637.600 | 65 | 52.800.000 | 579.637.600 | 66 | 58.080.000 | 632.437.600 |
| 67 | 63.890.000 | 690.517.600 | 68 | 70.280.000 | 754.407.600 | 69 | 77.310.000 | 824.687.600 |
| 70 | 85.040.000 | 901.997.600 | 71 | 93.540.000 | 987.037.600 | 72 | 102.900.000 | 1.080.577.600 |
| 73 | 113.200.000 | 1.183.477.600 | 74 | 124.500.000 | 1.296.677.600 | 75 | 137.000.000 | 1.421.177.600 |
| 76 | 150.700.000 | 1.558.177.600 | 77 | 165.700.000 | 1.708.877.600 | 78 | 236.990.000 | 1.874.577.600 |
| 79 | 260.650.000 | 2.111.567.600 | 80 | 286.780.000 | 2.372.217.600 | 81 | 315.380.000 | 2.658.997.600 |
| 82 | 346.970.000 | 2.974.377.600 | 83 | 381.680.000 | 3.321.347.600 | 84 | 419.770.000 | 3.703.027.600 |
| 85 | 461.760.000 | 4.122.797.600 | 86 | 508.040.000 | 4.584.557.600 | 87 | 558.740.000 | 5.092.597.600 |
| 88 | 614.640.000 | 5.651.337.600 | 89 | 676.130.000 | 6.265.977.600 | 90 | 743.730.000 | 6.942.107.600 |
| 91 | 1.041.222.000 | 7.685.837.600 | 92 | 1.145.344.200 | 8.727.059.600 | 93 | 1.259.878.620 | 9.872.403.800 |
| 94 | 1.385.866.482 | 11.132.282.420 | 95 | 1.524.453.130 | 12.518.148.902 | 96 | 1.676.898.443 | 14.042.602.032 |
| 97 | 1.844.588.288 | 15.719.500.475 | 98 | 2.029.047.116 | 17.564.088.763 | 99 | 2.050.000.000 | 19.593.135.879 |
| 100 | 2.150.000.000 | 21.643.135.879 | 101 | 2.210.000.000 | 23.793.135.879 | 102 | 2.250.000.000 | 26.003.135.879 |
| 103 | 2.280.000.000 | 28.253.135.879 | 104 | 2.310.000.000 | 30.533.135.879 | 105 | 2.330.000.000 | 32.843.135.879 |
| 106 | 2.350.000.000 | 35.173.135.879 | 107 | 2.370.000.000 | 37.523.135.879 | 108 | 2.390.000.000 | 39.893.135.879 |
| 109 | 2.400.000.000 | 42.283.135.879 | 110 | 2.410.000.000 | 44.683.135.879 | 111 | 2.420.000.000 | 47.093.135.879 |
| 112 | 2.430.000.000 | 49.513.135.879 | 113 | 2.440.000.000 | 51.943.135.879 | 114 | 2.450.000.000 | 54.383.135.879 |
| 115 | 2.460.000.000 | 56.833.135.879 | 116 | 2.470.000.000 | 59.293.135.879 | 117 | 2.480.000.000 | 61.763.135.879 |
| 118 | 2.490.000.000 | 64.243.135.879 | 119 | 2.490.000.000 | 66.733.135.879 | 120 | 2.500.000.000 | 69.223.135.879 |


**Auffälligkeiten der Tabelle**

| Stelle | Wert | Bemerkung |
|---|---|---|
| 21 → 22 | +16 % (statt +29 % davor) | Knick nach unten, harmlos |
| 52 → 53 | +5 % (18,96 → 19,98 Mio.) | Knick nach unten, harmlos |
| **77 → 78** | **+43 %** (165,7 → 237,0 Mio.) | sonst +10 %/Stufe – harter Sprung |
| **90 → 91** | **+40 %** (743,7 Mio. → 1,04 Mrd.) | harter Sprung |
| 98 → 99 | +1 % (2,029 → 2,05 Mrd.) | ab hier fast flach |
| 99 → 120 | 2,05 → 2,50 Mrd. (+0,5–4 %/Stufe) | 118 und 119 gleich (2,49 Mrd.) |
| ab 100 | > 2.147.483.647 | Wert passt nicht mehr in `int32` – siehe Kap. 9 |

Summe 1 → 99: 19,6 Mrd. EXP; 99 → 110: 25,1 Mrd.; 110 → 120: 24,5 Mrd. (99 → 110 allein kostet mehr EXP als 1 → 99).

## 3. Modell EXP/Stunde – Annahmen

Alle Annahmen stehen in `ASSUMPTIONS` am Anfang von `f07_calc.py` und können per Parameter geändert werden.

| Annahme | Wert („mittel“) | Begründung / Unsicherheit |
|---|---|---|
| **Referenz-Tötezeit `t_ref`** für ein Monster mit Referenz-HP der eigenen Stufe (effektiv, inkl. Flächenschaden auf Gruppen) | 2,5 s (1–30), 3,0 s (31–60), 3,5 s (61–90), 4,0 s (91–120) | **größte Unsicherheit** (Klasse, Ausrüstung, Fertigkeiten) |
| Referenz-HP je Stufe | Ausgleichskurve log(HP) über alle `MONSTER` mit Rang PAWN/S_PAWN und EXP > 0 aus `mob_proto` (nicht fallend) | aus Daten; z. B. Stufe 50 ≈ 3.200, 90 ≈ 10.500 HP |
| Tötezeit je Monster | `overhead + t_ref × min(40, HP_mob / HP_ref(Spielerstufe))` | schwächere Mobs gehen schneller, Bosse/Steine teurer |
| Zusatzzeit je Monster `overhead` (Laufen, Ziehen, Aufheben) | 1,2 s | Annahme |
| Szenarien (Faktor auf `t_ref` / `overhead`) | langsam 1,5/1,7 · mittel 1/1 · schnell 0,5/0,5 · **Profi (Pulls)** 0,25/0,3 | ergibt im Modell (5.–95. Perzentil über die Stufen) ≈ 310–690 / 480–1.090 / 950–2.170 / 1.850–4.050 Kills/h |
| Nachschub-Grenze | Spawns/h der Karte aus `regen/stone/boss.txt` (Anzahl × 3600 / Respawnzeit) × **Anteil 0,5** (andere Spieler) | greift nur im Profi-Szenario an 2 Stufen |
| Metin-Steine | jeder Stein ruft im Mittel **15** Gruppen aus seinem Bereich [`ATTACK_SPEED`, `MOVE_SPEED`] (Code: bis 22, `char_state.cpp` Z. 367–481) | Steine sind im Kartenmittel selten; gezieltes Stein-Farmen ist nicht modelliert |
| Gemiedene Mobs | Mobs > Spielerstufe + 5 werden ausgelassen; Karte nur geeignet, wenn ≥ 60 % ihres Nachschubs übrig bleiben | Annahme |
| Kartenwahl | je Stufe die Karte mit der höchsten EXP/h (aktive Karten aus `channels.py`, auch Dungeon-Karten wie Grotte/Spinnen) | Laufwege zwischen Karten, Zugangsquests und Dungeon-Sperren nicht berücksichtigt |
| Leveln je Online-Stunde | 80 % (Stadt, Handel, Reparatur) | Annahme |
| Nicht angesetzt | Ringe/Medaillen/Reittier-/Hochzeitsbonus, Premium, Tode (Verlust ≤ 800.000 je Tod), Biologe, Dungeon-Abschlüsse, Gruppe | bewusst „nackt“, damit nur Tabelle + Mobs + Grundbonus wirken |

**Typische EXP/h der besten Karte je Band** (Szenario mittel; Spanne über die Stufen im Band; Werte für „langsam“ ×0,64, „schnell“ ×2, „Profi“ ×3,8):

| Band | beste Karte(n) im Modell | Ø Mobstufe | ohne Bonus | **jetzt (+50 %)** | jetzt + Event |
|---|---|---|---|---|---|
| 1–29 | Karte 1 (a1/b1/c1) → Gildenkarte → Affen-Dungeon (leicht) → Karte 2 (b3) | 3–28 | 0,02–0,73 Mio. | **0,02–1,09 Mio.** | 0,03–1,46 Mio. |
| 30–49 | Karte 2 (a3) → Dreiwege-Pass → Wüste | 29–45 | 0,75–2,44 Mio. | **1,12–3,66 Mio.** | 1,49–4,89 Mio. |
| 50–74 | Spinnendungeon 1 → Spinnendungeon 2 | 52–64 | 2,43–5,45 Mio. | **3,64–8,17 Mio.** | 4,85–10,89 Mio. |
| 75–89 | Spinnen 2 → Rote Geisterbäume (`trent02`) → Grotte 1 → Grotte 2 | 64–90 | 1,78–8,55 Mio. | **2,67–12,83 Mio.** | 3,56–17,10 Mio. |
| 90–98 | Grotte 2 (`skipia_dungeon_02`) | 90 | 6,32–8,51 Mio. | **9,49–12,76 Mio.** | 12,65–17,02 Mio. |
| 99–104 | Grotte 2 | 90 | 2,18–5,87 Mio. | **3,27–8,81 Mio.** | 4,36–11,74 Mio. |
| 105–109 | Nebelwald (`dawnmistwood`) | 99 | 1,42–2,00 Mio. | **2,13–3,00 Mio.** | 2,83–4,01 Mio. |
| 110–119 | Donnerberge / Nebelwald | 99–100 | 0,10–1,18 Mio. | **0,15–1,77 Mio.** | 0,20–2,36 Mio. |

Je-Stufe-Liste (Karte, Kills/h, EXP/h, Stunden) für das Szenario „jetzt | mittel“: `f07_ausgabe.txt`.

## 3a. Spielzeit je Band (Stunden online, solo)

| Band | langsam (jetzt) | **mittel (jetzt)** | schnell (jetzt) | Profi (jetzt) | mittel ohne Bonus | mittel + Event |
|---|---|---|---|---|---|---|
| 1 → 30 | 25 | **16** | 8 | 4 | 25 | 12 |
| 30 → 50 | 130 | **84** | 42 | 22 | 126 | 63 |
| 50 → 75 | 347 | **223** | 112 | 59 | 335 | 167 |
| 75 → 90 | 1.455 | **938** | 469 | 247 | 1.406 | 703 |
| 90 → 99 | 2.042 | **1.331** | 665 | 344 | 1.996 | 998 |
| 99 → 105 | 4.434 | **2.887** | 1.443 | 748 | 4.330 | 2.165 |
| 105 → 110 | 8.627 | **5.632** | 2.816 | 1.453 | 8.448 | 4.224 |
| 110 → 120 | 148.882 | **97.158** | 48.579 | 25.076 | 145.615 | 72.808 |

![Kumulierte Spielzeit](f07_kumuliert.png)

**Bezug zu `[F-09]` (Ausrüstung 75 → 90 → 110):** Mit heutigen Daten liegt die Stufe 75 bei ≈ 85–500 h, 90 bei ≈ 330–1.960 h,
110 bei ≈ 2.900–17.000 h. Der Weg 90 → 110 (mittel ≈ 9.850 h) ist im Modell **≈ 8 × so lang** wie 1 → 90 (≈ 1.260 h); ein Stufe-110-Set wäre für
fast alle Spieler unerreichbar, solange Kap. 5 (Mauer ab 100) nicht behoben ist.

## 4. Quest-EXP je Band

Ausgewertet nur Quests aus `locale_list`. `pc.give_exp2`-Zahlen direkt aus dem Quelltext; Variablen über `define NAME wert` bzw.
`name = zahl` aufgelöst. Gleiche Beträge in einer Datei werden **einmal** gezählt (fast immer Alternativ-Zweige). Stufenquest
(`levelup.quest`, Stufe 2–89, eine je Stufe): Erwartungswert aus `special.levelup_reward_exp*` (Stufe 2–20: 10 %, 21–30: 4,72 %,
31–50: 3,30 %, 51–83: 2,25 %, 84–89: 7,15 % der Stufen-EXP). Quest-EXP bekommt **keinen** Grundbonus.

| Band | EXP gebraucht | Haupt-/Nebenquests | Stufenquest | Anteil gesamt |
|---|---|---|---|---|
| 1 → 30 | 12,3 Mio. | 2,99 Mio. (24,3 %) | 0,69 Mio. (5,6 %) | **29,9 %** |
| 30 → 50 | 143 Mio. | 10,4 Mio. (7,3 %) | 4,7 Mio. (3,3 %) | **10,6 %** |
| 50 → 75 | 1,27 Mrd. | 75,2 Mio. (5,9 %) | 28,6 Mio. (2,3 %) | **8,2 %** |
| 75 → 90 | 5,52 Mrd. | 511 Mio. (9,3 %) | 283 Mio. (5,1 %) | **14,4 %** |
| 90 → 99 | 12,65 Mrd. | 1,27 Mrd. (10,0 %) | – (endet bei 89) | **10,0 %** |
| 99 → 105 | 13,25 Mrd. | 921 Mio. (7,0 %) | – | **7,0 %** |
| 105 → 110 | 11,84 Mrd. | 109 Mio. (0,9 %) | – | **0,9 %** |
| 110 → 120 | 24,54 Mrd. | 0 | – | **0 %** |

Größte Einzelposten: `new_quest_lv80` (190 Mio.), `main_quest_lv84` (147 Mio.), `new_quest_lv75` (90 Mio.), `main_quest_lv78` (84 Mio.),
`main_quest_lv90`–`98` (74–203 Mio. je Datei), `main_quest_flame_lv99`–`105` (86–214 Mio. je Datei). Unsicherheit: Zweige, die sich
nicht ausschließen, oder Wiederholungen werden unter- bzw. überschätzt (±20 % je Band realistisch). Einzelaufstellung: Funktion
`quest_exp` (mit `--json` in `f07_result.json` → `quest_details`).

## 5. Mauern (Stufen, an denen die Zeit springt)

Stunden je Stufe im Szenario „jetzt | mittel“ (aus `f07_ausgabe.txt`):

| Stufe | 60 | 70 | 73 | 74 | 75 | **76** | **77** | **78** | **79** | **81** | 82 | 85 | 90 | **91** | 95 | 99 | 100 | 104 | **105** | 110 | 115 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| h | 4,4 | 13,5 | 22,3 | 28,0 | 12,4* | **51,8** | **72,0** | **66,3** | **116** | **144** | 51,3 | 66,7 | 65,5 | **105** | 158 | 276 | 323 | 801 | **924** | 1.700 | 10.152 |

\* Stufe 75 billig wegen `new_quest_lv75` (90 Mio.).

1. **Mauer 1 – Stufe 76–81 (Kartenlücke + Tabellensprung 78):** Spinnendungeon 2 wird zu schwach (Ø Mobstufe 64 → Stufenabstand
   −10 bis −15 = 50 % … 1 %), die Nachfolgekarten sind schlecht:
   - Rote Geisterbäume (`trent02`, Mobs 74–82): 0,26–0,33 EXP je HP;
   - Teufelskatakombe (`devilcatacomb`, Mobs 79–83): **0,12–0,15 EXP je HP**;
   - Grotte 1 (`skipia_dungeon_01`, Mobs 81–89): 0,56–0,77 EXP je HP, aber erst ab ≈ 82 im Modell nutzbar.
   EXP/h fällt von ≈ 8 Mio. auf ≈ 2,7 Mio. Gleichzeitig +43 % EXP-Bedarf bei 78.
2. **Mauer 2 – Stufe 91–99:** +40 % Tabellensprung bei 91, danach +10 %/Stufe; die Grotte 2 (Ø 90) wird mit jeder Stufe schlechter
   (Stufenabstand −5 … −9 → 92 % … 70 %), eine Nachfolgekarte mit guter EXP gibt es nicht.
3. **Mauer 3 – ab ≈ 100 (bis 120): neue Karten geben zu wenig EXP.** Mobs auf Drachenfeuer-Kap / Nephritbucht / Donnerberge / Nebelwald
   (Stufe 95–103, z. B. 3002 *Gnoll Archer* L96: 14.388 HP / 3.049 EXP) und im Feuerdungeon (Stufe 97–107) liegen bei **0,14–0,25 EXP je HP**,
   die Grotte 2 bei **0,5–1,3** (z. B. 2411 *Setaou Soldier* L91: 17.000 HP / 19.474 EXP). Normale Mobs gibt es nur bis Stufe ≈ 103,
   darüber nur Bosse/Könige (bis 110). Ab Spielerstufe ≈ 110 sind alle normalen Mobs ≥ 7–15 Stufen tiefer (85 % … 1 %).

## 6. Stufenabstand, Gruppe, Todesverlust

**Stufenabstand** (`aiPercentByDeltaLev_euckr`, Index = Mobstufe + 15 − Spielerstufe; gilt für alle Mobs, die Boss-Tabelle wird für EXP nicht benutzt):

| Mob gegenüber Spieler | −15 | −12 | −10 | −8 | −6 | −5 | −4 | −3 | −2 | −1/0 | +1 | +3 | +5 | +10 | +15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| EXP % | 1 | 20 | 50 | 80 | 90 | 92 | 94 | 96 | 98 | 100 | 105 | 115 | 125 | 150 | 180 |

Wirkung: Ab 10 Stufen Abstand halbiert, ab 13 fast null – das ist gewollt (kein „Low-Level-Farmen“), macht aber jede **Kartenlücke**
sofort zur Mauer (Kap. 5). Mobs über der eigenen Stufe geben bis +80 % – eine Karte mit Mobs 3–5 Stufen über dem Spieler ist der
schnellste Weg, wenn die Ausrüstung reicht.

**Gruppe** (alle Mitglieder in Reichweite, gleiche Stufe; Bonus = CHN-Tabelle + 5 % nach `PARTY_ENOUGH_MINUTE_FOR_EXP_BONUS`;
Bonus nur, wenn der Kill nahe beim Leiter ist – `IsPositionNearLeader`). Annahme: Je Kopf tötet eine Gruppe 60–80 % so effizient wie solo (Überlappung, Laufen):

| Mitglieder | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|
| Gruppenbonus | +17 % | +23 % | +31 % | +45 % | +58 % | +75 % | +105 % |
| EXP je Kopf vs. solo | 0,70–0,94 | 0,74–0,98 | 0,79–1,05 | 0,87–1,16 | 0,95–1,26 | 1,05–1,40 | 1,23–1,64 |

Bei unterschiedlichen Stufen wird nach `party_exp_distribute_table` gewichtet (z. B. Stufe 90: 8.800 vs. Stufe 50: 1.800) – der
Stufenabstand gilt je Mitglied gegen den Mob. Große Gruppen brauchen entsprechend Nachschub (Karte muss 8 × so viele Kills/h liefern).
Mit dem Gegenstand „Gruppen-EXP-Bonus“ des Leiters kommen pauschal +30 % hinzu (`party.cpp` Z. 1655).

**Todesverlust:** 5 % (Stufe 1–9) … 1 % (ab 63) der Stufen-EXP, aber höchstens **800.000** (Europa-Zweig). Ab Stufe ≈ 50 unter
5 % einer Stunde Spielzeit je Tod – für die Level-Dauer bedeutungslos.

## 7. Vergleich mit offiziellen Servern (nur grob)

- Gameforge nennt für Metin2 **80–200 Stunden** für die „Hauptlevelphase bis zum Endgame“ ([Gameforge, „MMO with years of content“](https://gameforge.com/en-GB/games/mmo-with-years-content.html)) und
  „Stufe 90 in wenigen Wochen“ mit konzentriertem Grinden, Quests und optionalen EXP-Ringen ([Gameforge, Metin2 Level Guide](https://gameforge.com/en-GB/games/metin2-level-guide.html)); Stufe 1–30
  „in wenigen Stunden“ ([Gameforge, Leveling Guide 1–30](https://gameforge.com/en-GB/games/metin2-leveling-guide-1-30.html)).
- In den ersten Jahren der offiziellen Server war Stufe 99 über lange Zeit kaum erreichbar ([mein-mmo.de](https://mein-mmo.de/en/pure-nostalgia-from-2005-how-good-was-the-mmorpg-metin2-really,858076/)).
- **Einordnung:** Das Modell (jetzt, „schnell“ bis „Profi“) liegt für 1 → 30 bei 4–8 h (passt), für 1 → 90 bei 330–630 h – also
  über den heutigen offiziellen Angaben, aber unter dem frühen Offiziell-Stand. Heutige offizielle Server haben viele zusätzliche
  EXP-Quellen (Ringe, Tränke, Happy Hours, neue Karten/Dungeons mit höherer EXP), die hier bewusst fehlen. Die Zahlen sind Marketing-
  bzw. Ratgeberangaben ohne Messmethode – **nur grobe Orientierung**.

## 8. Vorschläge (nicht umgesetzt)

Ziel und gewünschte Spielzeit legt der Projektinhaber fest. `f07_calc.py --target "stufe:stunden,…"` rechnet für beliebige
Zielzeiten den nötigen Faktor je Abschnitt aus. Beispiel-Ziel (nur zur Veranschaulichung, „jetzt | mittel“):
30 → 15 h, 50 → 60 h, 75 → 150 h, 90 → 400 h, 99 → 700 h, 105 → 1.000 h, 110 → 1.400 h, 120 → 2.400 h:

| Abschnitt | Modell heute | Ziel | nötiger Faktor |
|---|---|---|---|
| 1 → 30 | 16 h | 15 h | 1,09 |
| 30 → 50 | 84 h | 45 h | 1,86 |
| 50 → 75 | 223 h | 90 h | 2,48 |
| 75 → 90 | 938 h | 250 h | 3,75 |
| 90 → 99 | 1.331 h | 300 h | 4,44 |
| 99 → 105 | 2.887 h | 300 h | 9,6 |
| 105 → 110 | 5.632 h | 400 h | 14,1 |
| 110 → 120 | 97.158 h | 1.000 h | 97 |

### Variante A – gezielte Korrektur der drei Mauern (empfohlen, zuerst)

Nur Daten, kleiner Eingriff, Verhältnis der übrigen Stufen bleibt. Im Modell nachgerechnet mit
`python3 f07_calc.py --variante A` (wird **nur im Speicher** angewendet, Werte in `VARIANT_A` im Skript):

1. **EXP-Tabelle glätten:** Stufe 78–98 geometrisch zwischen den unveränderten Werten von 77 (165,7 Mio.) und 99 (2,05 Mrd.),
   also gleichmäßig **+12,1 %/Stufe** statt der Sprünge +43 % (78) und +40 % (91). Beispiele: 78 → 185,8 Mio. (statt 237,0),
   85 → 413,6 Mio. (461,8), 90 → 732,6 Mio. (743,7), 91 → 821,3 Mio. (1.041), 95 → 1,30 Mrd. (1,52), 98 → 1,83 Mrd. (2,03).
2. **Mob-EXP der Karten ab Stufe 95** (vnum 3000–3899 = Drachenfeuer-Kap/Nephritbucht/Donnerberge/Nebelwald, 6001–6009 = Feuerdungeon)
   **× 4,5** (0,2 → ≈ 0,9 EXP je HP, Niveau Grotte 2).
3. **Kartenlücke 76–82:** Rote Geisterbäume (2311–2315) **× 2**, Teufelskatakombe (2501–2505) **× 3,5** (auf ≈ 0,5–0,6 EXP je HP).
4. **Stufe 110–120:** Ohne neue Mobs ab Stufe 105+ bleibt der Bereich wegen des Stufenabstands blockiert (auch mit A: ~ 40.000 h).
   Entweder `PLAYER_MAX_LEVEL` vorerst bei **105 oder 110** festlegen (passt zu `[F-09]` Stufe 110) oder neue Inhalte planen (`[F-06]`).

**Ergebnis Modell (jetzt, kumulierte Stunden):**

| Stufe | heute langsam / **mittel** / Profi | mit A langsam / **mittel** / Profi | Änderung (mittel) |
|---|---|---|---|
| 75 | 502 / **323** / 85 | 502 / **323** / 85 | – |
| 90 | 1.958 / **1.261** / 332 | 1.442 / **930** / 244 | −26 % |
| 99 | 4.000 / **2.592** / 676 | 2.748 / **1.782** / 464 | −31 % |
| 105 | 8.434 / **5.478** / 1.424 | 4.493 / **2.920** / 758 | −47 % |
| 110 | 17.061 / **11.111** / 2.877 | 6.500 / **4.230** / 1.096 | −62 % |

Abschnitte (mittel): 75 → 90: 938 → 607 h, 90 → 99: 1.331 → 852 h, 99 → 105: 2.887 → 1.138 h, 105 → 110: 5.632 → 1.309 h.
Die Kurve ist danach ohne Mauer; das **Gesamttempo** stellt man anschließend über `BONUS_EXP_PCT` ein (Variante B als Feinschliff).
- **Aufwand/Risiko:** `mob_proto.txt` (Server) und `exp_table_common` (`src/game/constants.cpp`, Neubau). Der Client bekommt die
  Stufen-EXP über `POINT_NEXT_EXP` (kein Client-Eingriff für die Tabelle; ob der Client eigene Mob-EXP-Anzeigen hat, beim Umsetzen prüfen).
  Nur auf `ki` und mit Testspielern einführen; Spieler mitten in Stufe 78–98 behalten ihre absoluten EXP (relativ dann etwas weiter).

### Variante B – nur globale Raten (schnell, kein Datenumbau)

- `BONUS_EXP_PCT` in `game.txt` anheben, z. B. 50 → 150 (Summe 250 %, × 1,67 gegenüber heute); Wochenend-Events über `[F-08]`.
- **Modell (Summe 250 %, mittel):** 75 → 194 h, 90 → 757 h, 99 → 1.555 h, 110 → 6.666 h (Profi: 51 / 199 / 406 / 1.726 h).
- Wirkung: **alle** Zeiten linear, Mauern bleiben im Verhältnis gleich; 1 → 30 wird sehr kurz (≈ 10 h mittel, 2,6 h Profi);
  110–120 bleibt blockiert (Stufenabstand).
- Vorteil: nur Konfiguration (Neustart), sofort umkehrbar, im Client als Server-Bonus sichtbar. Nachteil: löst die Ursachen nicht.
- **Kombination A + B** (`--variante A --bonus-extra 250`): 75 → 194 h, 90 → 558 h, 99 → 1.069 h, 105 → 1.752 h, 110 → 2.538 h (mittel).

### Variante C – neue EXP-Tabelle aus Zielzeiten (größerer Umbau, später)

- Zielzeiten je Band festlegen (Beispiel oben), mit `--target` die Faktoren rechnen und **Tabelle ÷ Faktor** (bzw. Mob-EXP × Faktor)
  je Abschnitt; Übergänge glätten, Ergebnis wieder durch `f07_calc.py` prüfen.
- Dazu zwingend Mob-EXP 95+ (wie A.2) und Entscheidung zur Maximalstufe – eine Tabelle allein kann den Stufenabstand ab 105 nicht ausgleichen.
- Wirkung: beliebig genau einstellbar; Aufwand: Tabelle 120 Werte + Abstimmung + längerer Test. Auch die Quest-Belohnungen
  (absolute Zahlen) müssten anteilig mitwachsen bzw. -schrumpfen.

**Quest-Belohnungen (zu A oder C):** Die Stufenquest endet bei 89 – eine Verlängerung bis 105/110 (z. B. 5–7 % der Stufen-EXP
wie 84–89) brächte 90+ etwa 5–7 % je Stufe. Die Hauptquests 30–75 liefern nur 6–7 % – hier könnten die Beträge × 2 steigen, ohne die
Kurve zu verbiegen.

## 9. Nebenbefunde (für das TODO, nicht geändert)

- **`int32`-Grenze:** `exp_table_common` ab Stufe 100 ≥ 2.150.000.000 > 2.147.483.647. `TPacketGCPointChange`/`TPacketGCPoints`
  übertragen Punkte als `int32_t` (`packet_structs.h` Z. 713) – `POINT_NEXT_EXP` kommt für Stufe ≥ 100 im Client vermutlich
  **negativ** an (EXP-Balken/Anzeige). Außerdem `int iLoss` in `char_battle.cpp` Z. 330 (hier wegen Deckel 800.000 unkritisch).
  Vor einer Maximalstufe > 99 prüfen (Vorschlag: neuer TODO-Punkt).
- **Maximalstufe** `gPlayerMaxLevel` Standard 99 (`config.cpp` Z. 127); bei Maximalstufe bekommt der Spieler keine EXP mehr
  (`char.cpp` Z. 3139). Wert in `game.txt` nicht geprüft.
- **Metin-Steine:** Eigene EXP der Steine ist sehr klein (z. B. 8026 *Metin Tu-Young* L85: 48 EXP); ihr Wert liegt in den
  gerufenen Gruppen. Gezieltes Stein-Farmen wäre ein eigenes Szenario (nicht modelliert).
- `group_group.txt`: Die Wahrscheinlichkeits-Spalte wird vom Server gelesen, aber **nicht benutzt** (`mob_manager.cpp` Z. 344–351,
  `AddMember(dwMobVnum)` ohne `prob`) – alle Gruppen einer Gruppen-Gruppe sind gleich wahrscheinlich.

## 10. Grenzen des Modells

- Kein echter Kampf: Klasse, Fertigkeiten, Ausrüstung, Mob-Schaden/Verteidigung und Laufwege stecken in zwei Zahlen (`t_ref`, `overhead`).
- Kartenwahl ist „ideal“ (jede Stufe die beste Karte, sofort dort); Zugangsbedingungen (z. B. Grotte, Spinnen 2, Dämonenturm), Dungeon-Abschlüsse und Bosse nicht als eigene Läufe gerechnet.
- Nachschub je Karte ist ein Durchschnitt über die ganze Karte; lokale Dichte (gute Spots) und Kanalzahl nicht modelliert.
- **Kalibrierung:** Nach dem Test mit echten Spielern (`/state` zeigt die Raten, `LevelLog` in der Log-DB enthält Stufe und Spielzeit)
  `t_ref`/`overhead` per `--tref-scale`/`--overhead` anpassen, bis das Modell die gemessenen Zeiten trifft – dann sind die Vorschläge
  belastbar.
