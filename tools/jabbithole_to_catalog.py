#!/usr/bin/env python3
"""Build Catalog database files from TSVs written by jabbithole_extract.py.

Usage: python3 jabbithole_to_catalog.py EXTRACT_DIR CATALOG_DIR
Instances and bosses are configured in INSTANCES below. A boss is a list of
Jabbithole creature ids (several ids are merged, e.g. loot-chest units).
Optionally group drops by item effective_level ("split_by_level").
The dump only has English names, so every locale gets the English text.
"""
import csv, os, sys, collections
csv.field_size_limit(10**9)

INSTANCES = [
    {
        "key": "BayOfBetrayal", "type": "adventure", "file": "Adventures/BayOfBetrayal.lua",
        "name": "Bay of Betrayal",
        "bosses": [
            # Random lieutenants (rank 5) in the bay, the Stalker's Den and the Elder Vault
            ("Lieutenants", [31507, 31591, 31743, 31383, 31381, 31765, 31435, 31513, 31447, 31527, 31458,
                             31456, 31301, 31560, 31528, 31328, 31510, 31559, 32130, 31766, 31373,
                             31440, 31441, 31445, 31450, 31452, 31453, 31457, 31461, 32149, 32150,
                             32151, 32354, 32457]),
            ("Calidor Antevian", [31393, 31385]),
            ("End Chest", [31378]),
        ],
    },
    {
        "key": "ProtogamesAcademy", "type": "dungeon", "file": "Dungeons/ProtogamesAcademy.lua",
        "name": "Protogames Academy", "keep_empty": True,
        "bosses": [
            # Random room bosses. Jabbithole only recorded drops for one boss per room;
            # the others are assumed to share that room's boss pool (room 1: Iruki, room 2: Super-Invulnotron).
            ("Invulnotron", [28208, 28267]),
            ("Gromka the Flamewitch", [28251, 28267]),
            ("Iruki Boldbeard", [28267]),
            ("Seek-N-Slaughter", [28241, 28268]),
            ("Icebox Mk. 2", [28268]),
            ("Super-Invulnotron", [28268]),
            ("Wrathbone", [28226]),
            ("Room Loot (chests)", [31552, 31534]),
        ],
    },
    {
        "key": "UltimateProtogames", "type": "dungeon", "file": "Dungeons/UltimateProtogames.lua",
        "name": "Ultimate Protogames", "keep_empty": True,
        "bosses": [
            # Event rooms (1, 3, 5 are drawn from these); boss + room loot chest
            ("Elemental Hospital: Elemental Master", [28000, 31602]),
            ("Prototentiary: Gatekeeper & Warden", [28398, 28413, 31724]),
            ("Lost and Found: Mondo's Monstrosity", [28306, 31691]),
            ("Squirgnasium: Bubbles", [31761]),
            ("Destruct-O-Derby", [30965]),
            ("Pest Control: Ruffles", [31479]),
            ("H.M.S. Phineas", [31466]),
            ("Cuboar Coterie", [31540]),
            # Boss rooms 2, 4, 6
            ("Bev-O-Rage", [28283, 28520]),
            ("Slimy Feast", [28275, 28928, 28446]),
            ("Hut-Hut", [28298, 28285]),
        ],
    },
    {
        "key": "TheDatascape", "type": "raid", "file": "Raids/TheDatascape.lua",
        "name": "The Datascape", "names": {"deDE": "Datenzone", "frFR": "L'Infosph\u00e8re"}, "min_quality": 4, "keep_empty": True,
        "bosses": [
            ("System Daemons", [27469, 27728]),
            ("Gloomclaw", [25826, 32504, 25927]),
            ("Maelstrom Authority", [25641, 27470]),
            ("Elemental Guardians", [26020, 26023, 27255]),
            ("Avatus", [27408, 30156]),
            ("Challenge: Volatility Lattice", [25781]),
            ("Challenge: Limbo Infomatrix", [25833]),
            ("Challenge: Contemplations on Perspective", [26022, 27254]),
            ("Optimized Memory Probe ED-1", [25744, 25772]),
            ("Optimized Memory Probe TX-67", [25692, 25694]),
            ("Optimized Memory Probe P2-Z", [25757, 25961, 25762]),
            ("Warmonger Agratha", [25633]),
            ("Warmonger Chuna", [25636]),
            ("Warmonger Talarii", [25652]),
            ("Grand Warmonger Tar'gresh", [25654]),
            ("Frost-Boulder Avalanche", [25660]),
            ("Frostbringer Warlock", [25669]),
            ("Bio-Enhanced Broodmother", [25752]),
            ("Fully-Optimized Canimid", [25743]),
            ("Logic Guided Rockslide", [25746]),
            ("Hyper-Accelerated Skeledroid", [25906]),
            ("Augmented Herald of Avatus", [25941]),
            ("Abstract Augmentation Algorithm", [25947]),
        ],
    },
    {
        "key": "InitializationCoreY83", "type": "raid", "file": "Raids/InitializationCoreY83.lua",
        "name": "Initialization Core Y-83",
        # Jabbithole only recorded the shared loot unit, not the individual bosses.
        "split_by_level": [("Loot (item level 106)", 106), ("Loot (item level 116)", 116),
                           ("Loot (item level 120)", 120)],
        "bosses": [("Raid Loot", [31636])],
    },
]

MIN_QUALITY = 3          # Item.CodeEnumItemQuality.Good and above
EQUIPPABLE_ONLY = True

def load(d, n):
    return list(csv.DictReader(open(os.path.join(d, n), encoding="utf-8"), delimiter="\t", quoting=csv.QUOTE_NONE))

def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'

def name_block(name, ind, loc=None):
    p = " " * ind
    loc = loc or {}
    return (f'{p}["name"] = {{\n{p}  ["deDE"] = {lua_str(loc.get("deDE", name))},\n'
            f'{p}  ["frFR"] = {lua_str(loc.get("frFR", name))},\n{p}  ["enUS"] = {lua_str(name)},\n{p}}},\n')

def main(ext, catalog):
    items = {r["id"]: r for r in load(ext, "items.tsv")}
    drops = collections.defaultdict(dict)
    for r in load(ext, "item_drops.tsv") + load(ext, "versioned_item_drops.tsv"):
        drops[r["creature_id"]][r["item_id"]] = True
    written = []
    for inst in INSTANCES:
        bosses = []
        for bname, cids in inst["bosses"]:
            ids = set()
            for cid in cids:
                for iid in drops.get(str(cid), {}):
                    it = items.get(iid)
                    if not it or it["game_id"] in ("", "\\N"):
                        continue
                    if EQUIPPABLE_ONLY and it["is_equippable"] != "t":
                        continue
                    if int(it["quality"] or 0) < inst.get("min_quality", MIN_QUALITY):
                        continue
                    ids.add((int(it["game_id"]), int(it["effective_level"] or 0)))
            if inst.get("split_by_level"):
                for label, lvl in inst["split_by_level"]:
                    bosses.append((label, sorted(g for g, l in ids if l == lvl)))
            else:
                bosses.append((bname, sorted(g for g, _ in ids)))
        out = ['local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")',
               'local Database = Catalog:GetModule("Database")', "",
               f'-- [{inst["type"].capitalize()}] {inst["name"]} (generated from Jabbithole dump)',
               f'Database.tEntries[{lua_str(inst["key"])}] = {{']
        s = name_block(inst["name"], 2, inst.get("names")) + f'  ["type"] = {lua_str(inst["type"])},\n  ["bosses"] = {{\n'
        for bname, ids in bosses:
            if not ids and not inst.get("keep_empty"):
                continue
            s += "    {\n" + name_block(bname, 6) + '      ["veteran"] = false,\n      ["drops"] = {\n'
            s += "".join(f"        {i},\n" for i in ids) + "      },\n    },\n"
            print(inst["key"], "|", bname, "|", len(ids), "items")
        s += "  },\n}\n"
        path = os.path.join(catalog, "Database", inst["file"])
        with open(path, "w", encoding="utf-8", newline="\r\n") as f:
            f.write("\n".join(out) + "\n" + s)
        written.append("Database/" + inst["file"])
    print("written:", written)

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
