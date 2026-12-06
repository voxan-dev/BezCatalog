# BezCatalog

**English** · [Deutsch](README.de.md) · [Français](README.fr.md)

Loot catalog for WildStar (API 16), similar to AtlasLoot: shows which boss drops which items in adventures,
dungeons and raids, and keeps a wishlist that alerts you when a wanted item drops.
Made for [Bezgelor](https://github.com/voxan-dev/bezgelor) servers, but works with any API 16 client.

Based on the **Catalog** addon by Zhevron (Thomas Lokshall, 2014, API 9).

## Installation

1. Download `Catalog-<version>.zip` from the [releases](https://github.com/voxan-dev/BezCatalog/releases).
2. Extract it to `%APPDATA%\NCSOFT\WildStar\Addons\`, so there is a `Catalog` folder containing `toc.xml`.
3. In game, run `/reloadui` or log in again.

Installing straight from the repository: copy its contents into `Addons\Catalog`
(the folder must be named `Catalog`). The game does not need `tools/` or the Git files.

## Usage

| Command | Effect |
|---|---|
| `/catalog` or `/loot` | Open/close the catalog (also available from the interface menu) |
| `/catalogreset` | Reset the window position |

- **Ctrl + right-click** an item: preview in the dressing room (or decor preview)
- **Shift + right-click**: link the item in chat
- **Star**: add the item to the wishlist; an alert pops up when it drops
- Item types can be shown or hidden from their type row
- The right panel shows a rotatable 3D model of the selected boss (rooms and chests have none); "3D" collapses it, "+" opens a large resizable model window

## Included content

| Type | Content |
|---|---|
| Adventures | Riot in the Void, Hycrest Insurrection, War of the Wilds, Siege of Tempest Refuge, Crimelords of Whitevale, Malgrave Trail, Bay of Betrayal |
| Dungeons | Stormtalon's Lair, Ruins of Kel Voreth, Skullcano Island, Sanctuary of the Swordmaiden, Protogames Academy, Ultimate Protogames |
| Raids | Genetic Archives, The Datascape, Initialization Core Y-83 |

### Not included yet

| Type | Content | Reason |
|---|---|---|
| Raid | Redmoon Terror | not in the Jabbithole dump (released after game version 7) |
| Raid | Coldblood Citadel | not in the Jabbithole dump (released after game version 7) |

Within the covered instances, some bosses have no drops because Jabbithole never recorded them
(e.g. Icebox Mk. 2 in Protogames Academy, Mondo's Monstrosity in Ultimate Protogames).

## Where the data comes from

The original database dates from 2014. Bay of Betrayal, Protogames Academy, Ultimate Protogames, The Datascape and Y-83 are
generated from a Jabbithole data dump (game versions up to 7). Limitations:

- Carbine kept loot tables on the server; the client has no boss → item mapping.
  Jabbithole was crowd-sourced, so lists may be incomplete.
- New entries only have English names.
- Protogames Academy: loot was recorded for only one of a room's random bosses;
  the others get their room's loot pool (assumption).
- Y-83: loot was only recorded raid-wide, so it is grouped by item level (106/116/120).
- Bay of Betrayal: the random lieutenants are combined into one entry; Calidor Antevian has no recorded gear drops.
- The Datascape: only items of Excellent quality and above; the elemental pairs are combined as "Elemental Guardians".

## Rebuilding the database

```bash
python3 tools/jabbithole_extract.py jabbithole-dump.sql ext/
python3 tools/jabbithole_to_catalog.py ext/ .
```

The first step streams the SQL dump line by line and writes only the needed tables as TSV.
The second writes the files under `Database/`. Instances and boss mappings (Jabbithole creature ids)
are configured in `INSTANCES` at the top of `tools/jabbithole_to_catalog.py`. New files must be added to `toc.xml`.

Boss models: `python3 tools/catalog_models.py <bezgelor>/apps/bezgelor_data/priv/data/instances .` writes
`Database/Models.lua` (boss name → Creature2 id from Bezgelor's client-derived instance data).

## License

GPL v3, see [LICENSE.txt](LICENSE.txt). Includes the GeminiAddon and GeminiLocale libraries.
