#!/usr/bin/env python3
"""Stream a Jabbithole PostgreSQL dump and write selected COPY tables as TSV.

Usage: python3 jabbithole_extract.py DUMP.sql OUTDIR
Only the tables/columns listed in WANT are kept; the dump is never loaded whole.
"""
import os, re, sys

WANT = {
    "zones": ["id", "game_id", "name", "is_dungeon", "is_adventure", "first_seen_in", "last_seen_in"],
    "creatures": ["id", "zone_id", "name", "level_min", "level_max", "difficulty", "eliteness", "rank",
                  "is_veteran", "item_drops_count", "game_id", "first_seen_in", "last_seen_in"],
    "items": ["id", "game_id", "name", "quality", "required_level", "effective_level", "item_type_id",
              "item_slot_id", "is_equippable", "is_root", "root_item_id", "is_instance"],
    "item_drops": ["item_id", "creature_id", "drop_times", "game_id_item", "last_seen_in"],
    "versioned_item_drops": ["item_id", "creature_id", "game_version", "drop_times", "game_id_item"],
}

def main(dump, outdir):
    os.makedirs(outdir, exist_ok=True)
    cur = None
    with open(dump, encoding="utf-8", errors="replace") as f:
        for line in f:
            if cur is None:
                if line.startswith("COPY "):
                    m = re.match(r"COPY (\w+) \((.*)\) FROM stdin;", line)
                    if m and m.group(1) in WANT:
                        cols = [c.strip() for c in m.group(2).split(",")]
                        want = [c for c in WANT[m.group(1)] if c in cols]
                        idx = [cols.index(c) for c in want]
                        out = open(os.path.join(outdir, m.group(1) + ".tsv"), "w", encoding="utf-8")
                        out.write("\t".join(want) + "\n")
                        cur = (out, idx, m.group(1), 0)
                continue
            if line.startswith("\\."):
                cur[0].close()
                print(cur[2], cur[3], "rows")
                cur = None
                continue
            parts = line.rstrip("\n").split("\t")
            cur[0].write("\t".join(parts[i] for i in cur[1]) + "\n")
            cur = (cur[0], cur[1], cur[2], cur[3] + 1)

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
