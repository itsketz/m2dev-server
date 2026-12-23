# Vorlage: GM-Gruppen und Rechte

> Vorlage für Feature `[F-02]` (siehe `Documents/TODO.md`). **Noch nicht aktiv** – der Server nutzt weiterhin `common.gmlist.mAuthority` + `share/conf/CMD`. Seit `[2d-17]` (23.12.2026) lädt `game` die Datei `conf/CMD` tatsächlich (Log `CMD: loaded conf/CMD - 52 lines, 52 privileges set, 0 unknown`); vorher galten die Code-Stufen.
> Stand: 12.12.2026, erzeugt aus `src/game/cmd.cpp` (Befehlstabelle) und `share/conf/CMD` (überschriebene Stufen); 23.12.2026 (`[2d-17]`): Spalte „Heute“ gegen Code + `CMD` geprüft, `/mob_aggresive`, `/mon_coward`, `/mob_map`, `/polyitem` auf `GOD`.
> Bitte anpassen: `✓` = darf, `–` = darf nicht. Spalte „Heute“ zeigt die aktuell wirksame Stufe.

## Gruppen

| Kürzel | Name (Vorschlag) | Rang | Internes Basis-Level (für feste Code-Prüfungen, Quests, GM-Kennzeichen) |
|---|---|---|---|
| SA | Server-Admin | 1 | IMPLEMENTOR |
| GA | Game-Admin | 2 | GOD |
| SGM | Super-GM | 3 | HIGH_WIZARD |
| GM | Game Master | 4 | WIZARD |
| TGM | Test-/Trial-GM | 5 | LOW_WIZARD |
| CoMa | Community-Manager | 6 | LOW_WIZARD |

**Vorschlagslogik:** Höhere Gruppen erben die Rechte niedrigerer (SA ⊇ GA ⊇ SGM ⊇ GM ⊇ TGM). CoMa steht daneben: nur Kommunikation, Moderation, Info und Event-Leitung – keine Items, Charakterwerte oder Server-Befehle. TGM bekommt keine Werte-Manipulation (`con+`, Sockel, Unsterblichkeit …).

## GM-Befehle


### Info

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/detaillog` | Detail-Log an/aus | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/get_mob_count` | Mob-Anzahl der Karte | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/inventory` | Inventar eines Spielers ansehen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/item_id_list` | Item-IDs im Inventar auflisten | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/monsterlog` | Monster-Log an/aus | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/set_state` | Zustandswert setzen/anzeigen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/state` | Status eines Spielers anzeigen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/user` | Spielerliste mit Details | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | ✓ |  |
| `/who` | Anzahl/Liste eingeloggter Spieler | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | ✓ |  |

### Kommunikation

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/big_notice` | Große Bildschirm-Notiz | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | ✓ |  |
| `/notice` | Server-Notiz an alle | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/notice_map` | Notiz an aktuelle Karte | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |

### Moderation

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/break_marriage` | Ehe auflösen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/dc` | Spieler trennen (Kick) | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | ✓ |  |
| `/forgetme` | Mobs vergessen Aggro | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/invisible` | Unsichtbar schalten | WIZARD | ✓ | ✓ | ✓ | ✓ | – | ✓ |  |
| `/observer` | Beobachter-Modus | IMPLEMENTOR | ✓ | – | – | – | – | – |  |

### Bewegung

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/goto` | Zu Karte/Ort springen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/transfer` | Spieler zu sich holen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/warp` | Zu Koordinaten/Spieler teleportieren | WIZARD | ✓ | ✓ | ✓ | ✓ | – | ✓ |  |

### Charakter

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/advance` | Level erhöhen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/affect_remove` | Bestimmten Effekt entfernen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/all_skill_master` | Alle Skills auf Meister | GOD | ✓ | ✓ | – | – | – | – |  |
| `/con+` | VIT +1 | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/cooltime` | Skill-Abklingzeiten aus/an | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/dex+` | DEX +1 | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/do_clear_affect` | Alle eigenen Effekte entfernen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/int+` | INT +1 | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/level` | Level setzen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/polyitem` | Verwandlungs-Item erzeugen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/polymorph` | In Mob verwandeln | WIZARD | ✓ | ✓ | ✓ | ✓ | – | – |  |
| `/reset` | HP/SP auffüllen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/reset_subskill` | Nebenskills zurücksetzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/set` | Werte (Gold, Exp, …) eines Spielers setzen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/setjob` | Klasse/Job setzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/setskill` | Skill-Level setzen (eigener Char) | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/setskillother` | Skill-Level bei anderem Spieler | GOD | ✓ | ✓ | – | – | – | – |  |
| `/setskillpoint` | Skillpunkte setzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/stat_reset` | Statuspunkte zurücksetzen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/str+` | STR +1 | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |

### Items

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/add_attr` | Bonus hinzufügen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/add_socket` | Sockel hinzufügen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/attr_full_set` | Boni auf Ausrüstung | GOD | ✓ | ✓ | – | – | – | – |  |
| `/book` | Fertigkeitsbuch erzeugen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/change_attr` | Boni neu würfeln | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/full_set` | Komplette Ausrüstung | GOD | ✓ | ✓ | – | – | – | – |  |
| `/ipurge` | Inventar eines Spielers leeren | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/item` | Item erzeugen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/item_full_set` | Komplette Ausrüstung (Items) | GOD | ✓ | ✓ | – | – | – | – |  |
| `/safebox` | Lager eines Spielers öffnen/Größe setzen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/set_socket` | Sockelwert setzen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/socketitem` | Item mit Sockeln erzeugen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/special_item` | Sonder-Item erzeugen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/use_item` | Item per Befehl benutzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |

### Kampf

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/can_dead` | Unsterblichkeit aus | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/cannot_dead` | Eigene Unsterblichkeit an | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/kill` | Ziel töten | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/slow` | Ziel verlangsamen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/stun` | Ziel betäuben | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/weaken` | Mobs im Umkreis schwächen | GOD | ✓ | ✓ | – | – | – | – |  |

### Welt

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/aggregate` | Mobs sammeln | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/attract_ranger` | Fernkampf-Mobs anlocken | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/frog` | Frosch-Event-Mob | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/group` | Mob-Gruppe spawnen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/grrandom` | Zufällige Mob-Gruppe | GOD | ✓ | ✓ | – | – | – | – |  |
| `/mob` | Mob spawnen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/mob_aggresive` | Aggressiven Mob spawnen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/mob_ld` | Mob an Position spawnen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/mob_map` | Mob auf ganzer Karte spawnen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/mon_coward` | Feigen Mob spawnen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/pull_monster` | Mobs heranziehen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/purge` | Mobs/Items im Umkreis entfernen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/respawn` | Regen sofort auslösen | WIZARD | ✓ | ✓ | ✓ | ✓ | – | – |  |

### Events

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/duel` | Duell starten | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | – | – | TGM bewusst ohne |
| `/eclipse` | Finsternis-Event an/aus | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/end_all_duel` | Alle Duelle beenden | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/end_duel` | Duell beenden | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/eventflag` | Event-Flag setzen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | ✓ |  |
| `/eventhelper` | Event-Hilfsfunktionen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/get_oxevent_att` | OX-Teilnehmer | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/geteventflag` | Event-Flag lesen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/log_oxevent` | OX-Event-Log | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/priv_empire` | Reichs-Bonus (Drop/Exp) vergeben | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/show_arena_list` | Arenen anzeigen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/show_quiz` | OX-Quiz anzeigen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/siege` | Belagerung | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/threeway_info` | Dreiwege-Krieg Info | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/threeway_myinfo` | Dreiwege-Krieg eigene Info | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/weeklyevent` | Wochen-Event steuern | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  |
| `/xmas_boom` | Weihnachts-Feuerwerk | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/xmas_santa` | Weihnachtsmann spawnen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/xmas_snow` | Weihnachts-Schnee | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |

### Gilde

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/greset` | Eigene Gilde zurücksetzen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/clear_land` | Gildenland räumen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/deleteguild` | Gilde löschen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/gstate` | Gildenstatus | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/gwcancel` | Gildenkrieg abbrechen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/gwlist` | Gildenkriege auflisten | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/gwstop` | Gildenkrieg stoppen | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/makeguild` | Gilde anlegen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/priv_guild` | Gilden-Bonus vergeben | GOD | ✓ | ✓ | – | – | – | – |  |

### Quests

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/clear_quest` | Quest zurücksetzen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/delqf` | Quest-Flag löschen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/getqf` | Quest-Flag lesen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/qf` | Quest-Flags anzeigen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/setqf` | Quest-Flag setzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |

### Pferd

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/horse_level` | Pferdelevel setzen | GOD | ✓ | ✓ | – | – | – | – |  |
| `/horse_ride` | Aufsteigen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/horse_set_stat` | Pferdewerte setzen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/horse_state` | Pferdestatus | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/horse_summon` | Pferd rufen | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/horse_unsummon` | Pferd wegschicken | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |

### Server

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/console` | Konsolenmodus | LOW_WIZARD | ✓ | ✓ | ✓ | ✓ | ✓ | – |  |
| `/flush` | Spielerdaten sofort speichern | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/private` | Private Karte erzeugen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/reload` | Tabellen/Quests neu laden | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/shutdow` | Tippschutz für shutdown | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – | Schutz gegen Tippfehler, gleiche Rechte wie shutdown sinnvoll |
| `/shutdown` | Server herunterfahren | IMPLEMENTOR | ✓ | – | – | – | – | – |  |

### Entwicklung

| Befehl | Beschreibung | Heute | SA | GA | SGM | GM | TGM | CoMa | Hinweis |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `/effect` | Effekt abspielen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/fish_simul` | Angel-Simulation | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/jy` | Interner Testbefehl (jy) | HIGH_WIZARD | ✓ | ✓ | ✓ | – | – | – |  |
| `/max_pick` | Spitzhacke max. (Test) | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/mount_test` | Reittier-Test | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/refine_pick` | Spitzhacke verbessern (Test) | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/refine_rod` | Angel verbessern (Test) | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/saveati` | Attribut-Datei speichern | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/tcon` | Test: VIT setzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/tdex` | Test: DEX setzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/temp` | Temporärer Testbefehl | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/tint` | Test: INT setzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |
| `/tstr` | Test: STR setzen | IMPLEMENTOR | ✓ | – | – | – | – | – |  |


## Spielerbefehle (für alle, nicht Teil der Gruppenrechte)

Diese Befehle stehen in der Tabelle mit `GM_PLAYER` und sind für jeden Spieler freigegeben (Emotes, Logout, Party, Lager-Passwort, Pferd des Spielers usw.). Einige prüfen intern trotzdem GM-Rechte:

| Befehl | Interne Prüfung |
|---|---|
| `/view_equip` | nur GMs (`GetGMLevel() > GM_PLAYER`) |
| `/block_chat` | GM ab HIGH_WIZARD **oder** Quest-Flag `chat_privilege.block` |
| `/vote_block_chat` | ohne Funktion (beginnt mit `return;`, `[2b-09]`) |


Vollständige Liste: `/angry`, `/attractive`, `/banter`, `/block_chat`, `/block_chat_list`, `/build`, `/cheer1`, `/cheer2`, `/cheerup`, `/clap`, `/click_mall`, `/close_shop`, `/congratulation`, `/costume`, `/cube`, `/dance1`, `/dance2`, `/dance3`, `/dance4`, `/dance5`, `/dance6`, `/dice`, `/dragon_soul`, `/ds_list`, `/emotion_allow`, `/forgive`, `/french_kiss`, `/gift`, `/gskillup`, `/hair`, `/in_game_mall`, `/joy`, `/kiss`, `/logou`, `/logout`, `/mall_close`, `/mall_passwor`, `/mall_password`, `/messenger_auth`, `/mount`, `/nowar`, `/observer_exit`, `/party_request`, `/party_request_accept`, `/party_request_deny`, `/phase_selec`, `/phase_select`, `/pkmode`, `/pvp`, `/qui`, `/quit`, `/restart_here`, `/restart_town`, `/ride`, `/sad`, `/safebox_change_passwor`, `/safebox_change_password`, `/safebox_close`, `/safebox_passwor`, `/safebox_password`, `/set_run_mode`, `/set_walk_mode`, `/setblockmode`, `/shy`, `/skillup`, `/slap`, `/stat`, `/stat-`, `/ungroup`, `/unmount`, `/user_horse_back`, `/user_horse_feed`, `/user_horse_ride`, `/view_equip`, `/vote_block_chat`, `/war`


## Hinweise für die Umsetzung (`[F-02]`)

- In `share/conf/CMD` standen Einträge ohne Befehl im Code (`polymorph_item`, `ma`, `mm`, `mc`, `pcbang_check`, `pcbang_update`, `setmonarch`, `rmmonarch`) – entfernt in `[1e-04]` bzw. im Nachtrag zu `[F-12a]` (`[1e-06]`). `ma`/`mc`/`mm` waren die alten Namen von `mob_aggresive`/`mon_coward`/`mob_map` (dort `GOD` gewollt, Code `HIGH_WIZARD`), `polymorph_item` passte nie (`polyitem`). **Entschieden in `[2d-17]`:** `mob_aggresive`, `mon_coward`, `mob_map`, `polyitem` stehen jetzt mit `GOD` in `CMD` (wie `/mob`, `/item`).
- `common.gmlist.mAuthority` kennt die Stufe `WIZARD` nicht (Spalte `enum('IMPLEMENTOR','HIGH_WIZARD','GOD','LOW_WIZARD','PLAYER')`, `srv:sql/common.sql`), obwohl `db` sie auswertet. Befehle mit `WIZARD` in `CMD` (`/warp`, `/invisible`, `/polymorph`) sind daher für über `gmlist` vergebene Ränge erst ab `HIGH_WIZARD` nutzbar → `[2d-19]`.
- Abgekürzte Befehle (`/shutdow`, `/qui`, `/logou`, …) sind Absicherungen gegen versehentliches Ausführen; sie bekommen dieselben Rechte wie der volle Befehl.
- Befehle können per Präfix aufgerufen werden (`/not` → `notice`). Die Rechteprüfung erfolgt auf dem aufgelösten Befehl.
- Die Admin-Textschnittstelle (`CG::TEXT`, `[2d-07]`) führt Befehle ohne Charakter aus und ist von den Gruppen unabhängig.
