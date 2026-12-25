#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
[F-07] EXP-Raten und Level-Dauer - Rechenmodell (nur Analyse, aendert keine Spieldaten).

Liest (nur lesend):
  SRC/src/game/constants.cpp        exp_table_common, aiPercentByDeltaLev_euckr,
                                    CHN_aiPartyBonusExpPercentByMemberCount, aiExpLossPercents
  SRV/share/conf/mob_proto.txt      Stufe, Rang, Typ, HP, EXP je Monster
  SRV/share/locale/english/group.txt, group_group.txt
  SRV/share/locale/english/map/index, */regen.txt, stone.txt, boss.txt
  SRV/channels.py                   aktive Karten (MAP_ALLOW_NORMAL)
  SRV/share/locale/english/quest/   locale_list, *.quest, questlib.lua (levelup-Quest)

Aufruf:
  python3 f07_calc.py [--src PFAD] [--srv PFAD] [--out ORDNER] [--png] [--json] [--target ...]
                      [--tref-scale 1.0] [--overhead 1.5] [--share 0.5] [--maxdelta 5]

Alle Modellannahmen stehen in ASSUMPTIONS unten und werden in die Ausgabe geschrieben.
"""
import argparse, glob, json, math, os, re, statistics, sys
from collections import defaultdict

# --------------------------------------------------------------------------------------
# Modellannahmen (keine Spieldaten! Bitte bei Bedarf anpassen)
# --------------------------------------------------------------------------------------
ASSUMPTIONS = {
    # Sekunden, um ein "Referenz-Monster" zu toeten (HP = Median-HP der PAWN/S_PAWN-Monster
    # auf Spielerstufe) - effektiv inkl. Flaechenschaden auf Gruppen. Je Stufenband.
    "t_ref": {(1, 30): 2.5, (31, 60): 3.0, (61, 90): 3.5, (91, 120): 4.0},
    # Fester Zusatz je Monster (Laufen, Ziehen, Aufheben, Pausen) in Sekunden ("mittel").
    "overhead": 1.2,
    # Szenarien: (Faktor auf t_ref, Faktor auf overhead). "langsam" = Gelegenheitsspieler /
    # schwache Ausruestung, "mittel", "schnell" = gute Ausruestung, grosse Zuege (Mob-Pulls) mit AoE.
    "scenarios": {"langsam": (1.5, 1.7), "mittel": (1.0, 1.0), "schnell": (0.5, 0.5),
                  "Profi (Pulls)": (0.25, 0.3)},
    # Monster, die mehr als maxdelta Stufen ueber dem Spieler liegen, werden gemieden.
    "maxdelta": 5,
    # Karte nur geeignet, wenn nach dem Filter >= 60 % des Monster-Nachschubs uebrig bleibt.
    "min_rate_share": 0.6,
    # Anteil des Karten-Nachschubs (Respawn), den ein Spieler fuer sich hat (andere Spieler).
    "share": 0.5,
    # HP-Gewicht je Monster nach oben begrenzt (Bosse/Steine sonst unendlich teuer).
    "w_cap": 40.0,
    # Gruppen, die ein Metin-Stein beim Abbauen ruft (Code: 22; schnelles Zerstoeren
    # ueberspringt Stufen -> Annahme 15 im Mittel).
    "stone_groups": 15,
    # Spielanteil "reines Leveln" je Online-Stunde (Stadt, Handel, Reparatur, Pausen).
    "active_share": 0.8,
    # Bonus-Szenarien (Summe in %, 100 = normal) - Formel [2a-21]: 100 + B + priv + (Flag-100)
    "bonus": {"ohne Grundbonus (alt)": 100, "Grundbonus +50 % (jetzt)": 150,
              "Grundbonus + Event +50 %": 200},
}

ACTIVE_CHANNEL_MAPS = "MAP_ALLOW_NORMAL"


def band_of(level, table):
    for (a, b), v in table.items():
        if a <= level <= b:
            return v
    return list(table.values())[-1]


# --------------------------------------------------------------------------------------
# Parser
# --------------------------------------------------------------------------------------
def parse_c_array(text, name):
    m = re.search(r"%s\s*\[[^\]]*\]\s*=\s*\{(.*?)\};" % re.escape(name), text, re.S)
    if not m:
        raise SystemExit("Array %s nicht gefunden" % name)
    body = re.sub(r"//[^\n]*", "", m.group(1))
    return [int(x) for x in re.findall(r"-?\d+", body)]


def read_file(repo, rel, ref=None):
    """Datei aus dem Arbeitsstand oder (nur lesend) aus einem git-Stand `ref` (git show ref:rel)."""
    if ref:
        import subprocess
        return subprocess.run(["git", "-C", repo, "show", "%s:%s" % (ref, rel)], check=True,
                              capture_output=True).stdout.decode("latin-1")
    return open(os.path.join(repo, rel), encoding="latin-1").read()


def load_constants(src, ref=None):
    t = read_file(src, "src/game/constants.cpp", ref)
    return {
        "exp": parse_c_array(t, "exp_table_common"),
        "delta": parse_c_array(t, "aiPercentByDeltaLev_euckr"),
        "party": parse_c_array(t, "CHN_aiPartyBonusExpPercentByMemberCount"),
        "loss": parse_c_array(t, "aiExpLossPercents"),
    }


def load_mobs(srv, ref=None):
    mobs = {}
    lines = read_file(srv, "share/conf/mob_proto.txt", ref).split("\n")
    head = lines[0].rstrip("\n").split("\t")
    ix = {h: i for i, h in enumerate(head)}
    for line in lines[1:]:
        c = line.rstrip("\n").split("\t")
        if len(c) < len(head) - 5:
            continue
        try:
            v = int(c[ix["VNUM"]])
            mobs[v] = dict(vnum=v, name=c[ix["NAME"]], rank=c[ix["RANK"]], type=c[ix["TYPE"]],
                           level=int(c[ix["LEVEL"]] or 0), hp=int(c[ix["MAX_HP"]] or 0),
                           exp=int(c[ix["EXP"]] or 0),
                           aspd=int(c[ix["ATTACK_SPEED"]] or 0), mspd=int(c[ix["MOVE_SPEED"]] or 0))
        except ValueError:
            continue
    return mobs


def parse_blocks(path):
    """Group/{...} Bloecke -> {vnum: [token-zeilen]}"""
    blocks, cur, vnum = {}, None, None
    for raw in open(path, encoding="latin-1"):
        line = raw.strip()
        if not line or line.startswith("//"):
            continue
        if line.startswith("{"):
            cur, vnum = [], None
            continue
        if line.startswith("}"):
            if cur is not None and vnum is not None:
                blocks.setdefault(vnum, cur)
            cur = None
            continue
        if cur is None:
            continue
        toks = re.findall(r'"[^"]*"|\S+', line)
        if toks[0].lower() == "vnum":
            vnum = int(toks[1])
        else:
            cur.append(toks)
    return blocks


def load_groups(srv):
    base = os.path.join(srv, "share/locale/english")
    groups = {}
    for v, rows in parse_blocks(os.path.join(base, "group.txt")).items():
        mem = []
        for t in rows:  # Leader name vnum / k name vnum
            try:
                mem.append(int(t[-1]))
            except ValueError:
                pass
        groups[v] = mem
    gg = {}
    for v, rows in parse_blocks(os.path.join(base, "group_group.txt")).items():
        mem = []
        for t in rows:
            if t[0].isdigit() and len(t) >= 2:
                mem.append(int(t[1]))  # Wahrscheinlichkeit wird vom Server ignoriert (mob_manager.cpp)
        gg[v] = mem
    return groups, gg


def load_active_maps(srv):
    txt = open(os.path.join(srv, "channels.py"), encoding="utf-8").read()
    m = re.search(ACTIVE_CHANNEL_MAPS + r"\s*=\s*\{(.*?)\}", txt, re.S)
    ids = set()
    for s in re.findall(r'"([\d ]+)"', m.group(1)):
        ids.update(int(x) for x in s.split())
    idx = {}
    for line in open(os.path.join(srv, "share/locale/english/map/index"), encoding="latin-1"):
        p = line.split()
        if len(p) >= 2:
            idx[int(p[0])] = p[1]
    return {i: idx[i] for i in sorted(ids) if i in idx}


def parse_time(s):
    t, n = 0, 0
    for ch in s:
        if ch.isdigit():
            n = n * 10 + int(ch)
        elif ch == "h":
            t, n = t + n * 3600, 0
        elif ch == "m":
            t, n = t + n * 60, 0
        elif ch == "s":
            t, n = t + n, 0
    return t


def expand(kind, vnum, groups, gg):
    """-> Liste (mobvnum, erwartete Anzahl) fuer 1 Spawn"""
    if kind == "m":
        return [(vnum, 1.0)]
    if kind == "g":
        return [(x, 1.0) for x in groups.get(vnum, [])]
    if kind == "r":
        opts = gg.get(vnum, [])
        out = defaultdict(float)
        for g in opts:
            for x in groups.get(g, []):
                out[x] += 1.0 / len(opts)
        return list(out.items())
    return []


def load_map_spawns(srv, mapname, groups, gg, mobs=None, stone_groups=0):
    """-> {mobvnum: Spawns pro Stunde (maximaler Nachschub)}, {mobvnum: gleichzeitig vorhanden}"""
    rate, alive = defaultdict(float), defaultdict(float)
    d = os.path.join(srv, "share/locale/english/map", mapname)
    for fn in ("regen.txt", "stone.txt", "boss.txt"):
        p = os.path.join(d, fn)
        if not os.path.exists(p):
            continue
        for line in open(p, encoding="latin-1"):
            c = line.split()
            if len(c) < 11 or c[0][0] not in "mgr":
                continue
            try:
                t = parse_time(c[7]); cnt = int(c[9]); v = int(c[10])
            except ValueError:
                continue
            for mv, n in expand(c[0][0], v, groups, gg):
                alive[mv] += n * cnt
                if t > 0:
                    rate[mv] += n * cnt * 3600.0 / t
    # Metin-Steine rufen beim Abbauen Gruppen aus dem Bereich [ATTACK_SPEED, MOVE_SPEED]
    # (char_state.cpp __StateIdle_Stone: 22 SpawnGroup-Aufrufe zwischen 90 % und 10 % HP).
    if mobs and stone_groups:
        for sv, r in list(rate.items()):
            m = mobs.get(sv)
            if not m or m["type"] != "STONE":
                continue
            lo, hi = sorted((m["aspd"], m["mspd"]))
            cand = [g for g in range(lo, hi + 1) if g in groups]
            for g in cand:
                for x in groups[g]:
                    rate[x] += r * stone_groups / len(cand)
    return rate, alive


# --------------------------------------------------------------------------------------
# Quests
# --------------------------------------------------------------------------------------
def quest_exp(srv, exp_table):
    qdir = os.path.join(srv, "share/locale/english/quest")
    active = set(l.strip() for l in open(os.path.join(qdir, "locale_list"), encoding="latin-1") if l.strip())
    per_level = defaultdict(float)
    details = []
    for fn in sorted(active):
        p = os.path.join(qdir, fn)
        if fn == "levelup.quest" or not os.path.exists(p):
            continue
        txt = open(p, encoding="latin-1").read()
        code = re.sub(r"--[^\n]*", "", txt)
        if "give_exp" not in code:
            continue
        m = re.search(r"lv(\d+)", fn)
        if not m:
            continue
        lvl = int(m.group(1))
        vars_ = {k: float(v) for k, v in re.findall(r"\b([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(\d+(?:\.\d+)?)\b", code)}
        vars_.update({k: float(v) for k, v in re.findall(r"^\s*define\s+(\w+)\s+(\d+(?:\.\d+)?)", code, re.M)})
        vals = []
        for arg in re.findall(r"pc\.give_exp2\s*\(\s*([^)]*?)\s*\)", code):
            if re.fullmatch(r"\d+", arg):
                vals.append(float(arg))
            elif arg in vars_:
                vals.append(vars_[arg])
        for arg in re.findall(r"pc\.give_exp\s*\([^,]*,\s*(\d+)\s*\)", code):
            vals.append(float(arg))
        for lv, pc in re.findall(r"pc\.give_exp_perc\s*\([^,]*,\s*(\d+)\s*,\s*(\d+(?:\.\d+)?)\s*\)", code):
            vals.append(exp_table[int(lv)] * float(pc) / 100)
        # gleiche Werte in einer Datei sind fast immer Alternativ-Zweige -> nur einmal zaehlen
        uniq = sorted(set(vals))
        s = sum(uniq)
        if s > 0:
            per_level[lvl] += s
            details.append((fn, lvl, int(s), len(vals), len(uniq)))
    # levelup.quest (Sammel-/Jagdauftrag je Stufe 2-89): Erwartungswert in % der Stufen-EXP
    lib = open(os.path.join(qdir, "questlib.lua"), encoding="latin-1").read()
    def tab(name):
        m = re.search(r"special\.%s\s*=\s*\{(.*?)\n\}" % name, lib, re.S)
        return [(float(a), float(b)) for a, b in re.findall(r"\{\s*([\d.]+)\s*,\s*([\d.]+)\s*\}", m.group(1))]
    ev = {k: sum(a * b for a, b in tab("levelup_reward_exp" + k)) / 100.0 for k in ("21", "31", "41", "51", "84")}
    lu = {}
    for lev in range(2, 90):
        if lev <= 20:
            pct = 10.0
        elif lev <= 30:
            pct = ev["21"]
        elif lev <= 40:
            pct = ev["31"]
        elif lev <= 50:
            pct = ev["41"]
        elif lev <= 83:
            pct = ev["51"]
        else:
            pct = ev["84"]
        lu[lev] = exp_table[lev] * pct / 100
    return per_level, details, lu, ev


# --------------------------------------------------------------------------------------
# Modell
# --------------------------------------------------------------------------------------
def build_hp_ref(mobs):
    """Referenz-HP je Stufe: Ausgleichskurve log(HP) = a + b*L + c*L^2 ueber alle
    MONSTER mit Rang PAWN/S_PAWN und EXP > 0 (robust gegen einzelne Ausreisser)."""
    import numpy as np
    xs, ys = [], []
    for m in mobs.values():
        if m["type"] == "MONSTER" and m["rank"] in ("PAWN", "S_PAWN") and m["hp"] > 0 and m["exp"] > 0 \
                and 1 <= m["level"] <= 120:
            xs.append(m["level"]); ys.append(math.log(m["hp"]))
    c = np.polyfit(xs, ys, 2)
    ref, top = {}, 0.0
    for L in range(1, 121):  # nicht fallend (die Kurve biegt oberhalb ~106 sonst nach unten ab)
        top = max(top, float(math.exp(np.polyval(c, L))))
        ref[L] = top
    return ref


def pct_delta(delta_tab, me, victim):
    i = max(0, min(len(delta_tab) - 1, victim + 15 - me))
    return delta_tab[i]


def map_exph(L, rate, mobs, C, hpref, bonus, scen_factor, A):
    """EXP/h eines Spielers der Stufe L auf einer Karte (oder None, wenn ungeeignet)."""
    next_cap = C["exp"][L] // 10
    t_ref = band_of(L, A["t_ref"]) * scen_factor[0]
    overhead = A["overhead"] * scen_factor[1]
    tot_rate = sum(r for v, r in rate.items() if v in mobs and mobs[v]["exp"] > 0)
    if tot_rate <= 0:
        return None
    use = [(mobs[v], r) for v, r in rate.items()
           if v in mobs and mobs[v]["exp"] > 0 and mobs[v]["level"] <= L + A["maxdelta"]]
    rr = sum(r for _, r in use)
    if rr < A["min_rate_share"] * tot_rate:
        return None
    exp_sum = time_sum = lvl_sum = 0.0
    for m, r in use:
        e = m["exp"] * pct_delta(C["delta"], L, m["level"]) // 100
        e = min(e * bonus // 100, next_cap)
        w = min(A["w_cap"], m["hp"] / hpref[L])
        exp_sum += r * e
        time_sum += r * (overhead + w * t_ref)
        lvl_sum += r * m["level"]
    sec_per_mob = time_sum / rr
    kills_self = 3600.0 / sec_per_mob          # was der Spieler schafft
    kills_supply = rr * A["share"]             # was nachkommt
    kills = min(kills_self, kills_supply)
    return dict(exph=kills * exp_sum / rr, kills=kills, kills_self=kills_self,
                supply=rr, avg_lvl=lvl_sum / rr, exp_per_kill=exp_sum / rr,
                limited="Nachschub" if kills_supply < kills_self else "Toetezeit")


# Vorschlag A (Kap. 8 der Analyse) - wird NUR im Speicher angewendet, keine Datei geaendert.
# Seit 25.12.2026 ist A in den Daten umgesetzt (Kap. 11): --variante A nur noch zusammen mit
# --ref-src/--ref-srv auf den Stand VOR der Umsetzung anwenden (Gegenprobe), sonst doppelt.
VARIANT_A = {
    # Tabelle 78..98 geometrisch zwischen Stufe 77 und 99 (Werte 77 und 99 bleiben)
    "table_smooth": (77, 99),
    # Mob-EXP-Faktoren je vnum-Bereich (umgesetzt 25.12.2026: alle Monster der Karten ab Stufe 95,
    # also auch 3904-3913 und 6051/6091, siehe Kap. 11)
    "mob_factor": [((3000, 3899), 4.5), ((3904, 3913), 4.5), ((6001, 6009), 4.5), ((6051, 6051), 4.5),
                   ((6091, 6091), 4.5), ((2311, 2315), 2.0), ((2501, 2505), 3.5)],
}


def apply_variant_a(C, mobs):
    a, b = VARIANT_A["table_smooth"]
    e = C["exp"]
    q = (e[b] / e[a]) ** (1.0 / (b - a))
    if e[a + 1] == int(round(e[a] * q)):
        raise SystemExit("Variante A ist in diesen Daten schon umgesetzt - --ref-src/--ref-srv angeben")
    for L in range(a + 1, b):
        e[L] = int(round(e[a] * q ** (L - a)))
    for (lo, hi), f in VARIANT_A["mob_factor"]:
        for v, m in mobs.items():
            if lo <= v <= hi and m["exp"] > 0:
                m["exp"] = int(m["exp"] * f)  # abgerundet wie in mob_proto.txt umgesetzt
    print("Variante A im Speicher angewendet: Tabelle 78-98 je Stufe x%.4f, Mob-Faktoren %s"
          % (q, VARIANT_A["mob_factor"]))


def run(args):
    import copy
    A = copy.deepcopy(ASSUMPTIONS)
    A["overhead"] = args.overhead
    A["share"] = args.share
    A["maxdelta"] = args.maxdelta
    A["t_ref"] = {k: v * args.tref_scale for k, v in ASSUMPTIONS["t_ref"].items()}

    C = load_constants(args.src, args.ref_src)
    mobs = load_mobs(args.srv, args.ref_srv)
    groups, gg = load_groups(args.srv)
    maps = load_active_maps(args.srv)
    hpref = build_hp_ref(mobs)  # vor Variante A (HP aendern sich nicht)
    if args.variante == "A":
        apply_variant_a(C, mobs)
    if args.bonus_extra:
        for v in args.bonus_extra.split(","):
            A["bonus"]["Summe %s %%" % v] = int(v)
    spawns = {}
    for mid, name in maps.items():
        rate, alive = load_map_spawns(args.srv, name, groups, gg, mobs, A["stone_groups"])
        if rate:
            spawns[(mid, name)] = (rate, alive)
    qlit, qdet, qlu, qev = quest_exp(args.srv, C["exp"])

    out = {"assumptions": {k: (str(v) if isinstance(v, dict) else v) for k, v in A.items()},
           "maps": {}, "levels": {}}
    for (mid, name), (rate, alive) in spawns.items():
        tot = sum(r for v, r in rate.items() if v in mobs and mobs[v]["exp"] > 0)
        lv = [mobs[v]["level"] for v in rate if v in mobs and mobs[v]["exp"] > 0]
        out["maps"][name] = dict(id=mid, spawns_per_h=round(tot), alive=round(sum(alive.values())),
                                 lvl_min=min(lv) if lv else 0, lvl_max=max(lv) if lv else 0)

    for bname, bonus in A["bonus"].items():
        for sname, sf in A["scenarios"].items():
            key = "%s | %s" % (bname, sname)
            rows = []
            cum = 0.0
            for L in range(1, 120):
                best = None
                for (mid, name), (rate, _) in spawns.items():
                    r = map_exph(L, rate, mobs, C, hpref, bonus, sf, A)
                    if r and (best is None or r["exph"] > best[1]["exph"]):
                        best = (name, r)
                need = C["exp"][L]
                quest = qlit.get(L, 0.0) + qlu.get(L, 0.0)
                grind = max(0.0, need - quest)
                if best is None or best[1]["exph"] <= 0:
                    hours = float("inf")
                else:
                    hours = grind / best[1]["exph"] / A["active_share"]
                cum += hours
                rows.append(dict(level=L, need=need, quest=round(quest), map=best[0] if best else "-",
                                 exph=round(best[1]["exph"]) if best else 0,
                                 kills=round(best[1]["kills"]) if best else 0,
                                 limited=best[1]["limited"] if best else "-",
                                 avg_lvl=round(best[1]["avg_lvl"], 1) if best else 0,
                                 hours=hours, cum=cum))
            out["levels"][key] = rows

    out["quest_literal"] = {str(k): v for k, v in sorted(qlit.items())}
    out["quest_details"] = qdet
    out["levelup_ev_pct"] = qev
    out["levelup_exp"] = {str(k): v for k, v in qlu.items()}
    out["exp_table"] = C["exp"]
    out["delta"] = C["delta"]
    out["party"] = C["party"]
    out["loss"] = C["loss"]
    out["hpref"] = {str(k): round(v) for k, v in hpref.items()}
    os.makedirs(args.out, exist_ok=True)
    if args.json:
        with open(os.path.join(args.out, "f07_result.json"), "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, indent=1, default=str)
    report(out, args)
    band_summary(out)
    target_factors(out, args.target)
    if args.png:
        plots(out, args.out)


def fmt_h(h):
    if h == float("inf"):
        return "∞"
    return "%.1f" % h if h < 100 else "%.0f" % h


def report(out, args):
    L = out["levels"]
    keys = list(L)
    print("Annahmen:", out["assumptions"])
    print("\nKumulierte Spielzeit (Stunden online) bis Stufe X:")
    marks = [30, 50, 75, 90, 99, 105, 110, 120]
    print("%-50s" % "Szenario" + "".join("%8d" % m for m in marks))
    for k in keys:
        rows = L[k]
        print("%-50s" % k + "".join("%8s" % fmt_h(rows[m - 2]["cum"]) for m in marks))
    k = [x for x in keys if "jetzt" in x and "mittel" in x][0]
    print("\nJe Stufe (%s):" % k)
    for r in L[k]:
        print("%3d need=%13d quest=%11d map=%-34s avgL=%5.1f kills/h=%5d exp/h=%11d %-10s h=%7s cum=%7s"
              % (r["level"], r["need"], r["quest"], r["map"], r["avg_lvl"], r["kills"], r["exph"],
                 r["limited"], fmt_h(r["hours"]), fmt_h(r["cum"])))


def band_summary(out):
    bands = [(1, 29), (30, 49), (50, 74), (75, 89), (90, 98), (99, 104), (105, 109), (110, 119)]
    print("\nStunden je Band (Stufe a -> b+1) und EXP/h-Spanne der besten Karte:")
    for k, rows in out["levels"].items():
        parts = []
        for a, b in bands:
            sel = [r for r in rows if a <= r["level"] <= b]
            h = sum(r["hours"] for r in sel)
            parts.append("%d-%d: %s h [%s-%s M/h]" % (a, b + 1, fmt_h(h),
                         "%.2f" % (min(r["exph"] for r in sel) / 1e6), "%.2f" % (max(r["exph"] for r in sel) / 1e6)))
        print(k, " | ".join(parts))
    print("\nGruppe (gleiche Stufe, Nachbarbonus CHN-Tabelle + 5 %% Langzeitbonus): EXP je Mitglied relativ zu solo")
    for n in range(2, 9):
        bonus = out["party"][n] + 5
        print("  %d Mitglieder: Bonus +%d %%, je Mitglied %.2f-%.2f x solo (Toete-Effizienz je Kopf 60-80 %%, ohne Nachschubgrenze)"
              % (n, bonus, (1 + bonus / 100) * 0.6, (1 + bonus / 100) * 0.8))


def target_factors(out, target):
    """Zielzeiten (kumulierte Stunden, Szenario 'jetzt | mittel') -> noetiger EXP-Faktor je Abschnitt.
    Faktor > 1: Abschnitt muss schneller werden (Mob-EXP x Faktor oder EXP-Tabelle / Faktor)."""
    if not target:
        return
    rows = out["levels"]["Grundbonus +50 % (jetzt) | mittel"]
    pts = sorted((int(a), float(b)) for a, b in (x.split(":") for x in target.split(",")))
    print("\nZielzeiten (%s) -> Faktor je Abschnitt (Szenario jetzt | mittel):" % target)
    prev_l, prev_h = 1, 0.0
    for lv, h in pts:
        model = sum(r["hours"] for r in rows if prev_l <= r["level"] < lv)
        want = h - prev_h
        print("  Stufe %3d -> %3d: Modell %8s h, Ziel %7.0f h, Faktor %.2f"
              % (prev_l, lv, fmt_h(model), want, model / want if want > 0 else float("nan")))
        prev_l, prev_h = lv, h


def plots(out, d):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    ink, ink2 = "#191919", "#666666"
    blue, orange, aqua = "#257de0", "#f47230", "#00b894"
    plt.rcParams.update({"font.size": 10, "axes.edgecolor": ink2, "axes.labelcolor": ink,
                         "xtick.color": ink2, "ytick.color": ink2})
    exp = out["exp_table"]
    fig, ax = plt.subplots(figsize=(9, 4.2), dpi=120)
    ax.bar(range(1, 120), exp[1:120], color=blue, width=0.8)
    ax.set_yscale("log")
    ax.set_xlabel("Stufe")
    ax.set_ylabel("EXP bis zur nächsten Stufe (log)")
    ax.set_title("exp_table_common: benötigte EXP je Stufe", color=ink, loc="left")
    for lv in (78, 91, 99):
        ax.annotate("%d" % lv, (lv, exp[lv]), xytext=(0, 6), textcoords="offset points",
                    ha="center", color=ink, fontsize=9)
    ax.grid(axis="y", color="#e6e6e6", linewidth=0.6)
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(os.path.join(d, "f07_exp_table.png"))
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(9, 4.6), dpi=120)
    cols = [blue, orange, aqua]
    names = [k for k in out["levels"] if "mittel" in k]
    for c, k in zip(cols, names):
        rows = out["levels"][k]
        xs = [r["level"] + 1 for r in rows if r["cum"] != float("inf")]
        ys = [r["cum"] for r in rows if r["cum"] != float("inf")]
        lab = k.split(" | ")[0]
        ax.plot(xs, ys, color=c, linewidth=2, label=lab)
    ax.set_yscale("log")
    ax.set_ylim(bottom=0.5)
    for lv in (75, 90, 110):
        ax.axvline(lv, color="#cccccc", linewidth=0.8, linestyle="--")
        ax.text(lv, ax.get_ylim()[1] * 0.7, " Stufe %d" % lv, color=ink2, fontsize=8, va="top")
    ax.set_xlabel("erreichte Stufe")
    ax.set_ylabel("kumulierte Stunden online (log)")
    ax.set_title("Modell: Spielzeit bis Stufe X (Szenario mittel, solo)", color=ink, loc="left")
    ax.legend(frameon=False, loc="upper left")
    ax.grid(axis="y", color="#e6e6e6", linewidth=0.6)
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(os.path.join(d, "f07_kumuliert.png"))
    plt.close(fig)


if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default="/home/claude/m2dev-server-src")
    ap.add_argument("--srv", default=os.path.normpath(os.path.join(here, "../..")))
    ap.add_argument("--out", default=here)
    ap.add_argument("--png", action="store_true")
    ap.add_argument("--json", action="store_true", help="alle Zwischenwerte nach f07_result.json")
    ap.add_argument("--variante", choices=["A"], help="Vorschlag A nur im Speicher durchrechnen")
    ap.add_argument("--ref-src", default=None,
                    help="constants.cpp aus diesem git-Stand von --src lesen (z. B. 9e352dd = vor Variante A)")
    ap.add_argument("--ref-srv", default=None,
                    help="mob_proto.txt aus diesem git-Stand von --srv lesen (z. B. 22f1a2e = vor Variante A)")
    ap.add_argument("--bonus-extra", default="", help="weitere EXP-Summen in %%, z. B. '250' (Variante B)")
    ap.add_argument("--target", default="30:15,50:60,75:150,90:400,99:700,105:1000,110:1400,120:2400",
                    help="Zielzeiten 'stufe:kum_stunden,...' fuer den Faktor-Vorschlag ('' = aus)")
    ap.add_argument("--tref-scale", type=float, default=1.0, help="Faktor auf alle t_ref")
    ap.add_argument("--overhead", type=float, default=ASSUMPTIONS["overhead"])
    ap.add_argument("--share", type=float, default=ASSUMPTIONS["share"])
    ap.add_argument("--maxdelta", type=int, default=ASSUMPTIONS["maxdelta"])
    run(ap.parse_args())
