<img width="877" height="571" alt="image" src="https://github.com/user-attachments/assets/e6eb1284-6c62-43c0-b5a8-8ffd7311bff6" />
<img width="878" height="573" alt="image" src="https://github.com/user-attachments/assets/41f741b7-2d9b-4c03-8daf-0b58459be144" />
<img width="885" height="563" alt="image" src="https://github.com/user-attachments/assets/a0ff08e8-3d4f-4863-a626-28bcae5af437" />


# NexCatalog

**English** · [Deutsch](README.de.md) · [Français](README.fr.md)

Loot catalog for WildStar (API 16), similar to AtlasLoot: shows which boss drops which items in adventures,
dungeons and raids, and keeps a wishlist that alerts you when a wanted item drops.
Made for [Bezgelor](https://github.com/voxan-dev/bezgelor) servers, but works with any API 16 client.

Based on the **Catalog** addon by Zhevron (Thomas Lokshall, 2014, API 9).

![Preview of NexCatalog: instance journal and loot view (English)](docs/preview.en.png)

*Preview drawn from the addon's own window layout and colours (not a screenshot); instance journal start page and the loot view of an instance; tile images are colour fields.*

## Installation

1. Download `Catalog-<version>.zip` from the [releases](https://github.com/voxan-dev/NexCatalog/releases).
2. Extract it to `%APPDATA%\NCSOFT\WildStar\Addons\`, so there is a `Catalog` folder containing `toc.xml`.
3. In game, run `/reloadui` or log in again.

Installing straight from the repository: copy its contents into `Addons\Catalog`
(the folder must be named `Catalog`). The game does not need `tools/` or the Git files.

## Usage

The catalog works like an instance journal: the start page shows adventures, dungeons and raids as tiles
(tabs at the bottom, sorted by level or name, level colour: red = too low, green = fitting, grey = trivial).
Clicking a tile opens the instance with its bosses on the left and the tabs **Overview**, **Loot** and **Map**
on the right. The search box filters the tiles on the start page and the loot inside an instance;
the loot can also be filtered by item type.


| Command | Effect |
|---|---|
| `/catalog` or `/loot` | Open/close the catalog (also available from the interface menu) |
| `/catalogreset` | Reset the window position |

- **Ctrl + right-click** an item: preview in the dressing room (or decor preview)
- **Shift + right-click**: link the item in chat
- **Star**: add the item to the wishlist; an alert pops up when it drops
- Item types can be shown or hidden from their type row
- The map tab shows the client's own instance map (experimental; levels can be switched with the arrows)
- **Language:** Auto (game client), Deutsch, English or Français – switch it in the settings window; the choice is saved account-wide and applies immediately.

## Included content

| Type | Content |
|---|---|
| Adventures | Riot in the Void, Hycrest Insurrection, War of the Wilds, Siege of Tempest Refuge, Crimelords of Whitevale, Malgrave Trail, Bay of Betrayal |
| Dungeons | Stormtalon's Lair, Ruins of Kel Voreth, Skullcano Island, Sanctuary of the Swordmaiden, Protogames Academy, Ultimate Protogames, Coldblood Citadel (Prime loot only, no bosses) |
| Raids | Genetic Archives, The Datascape, Initialization Core Y-83, Redmoon Terror |

### Not included yet

| Type | Content | Reason |
|---|---|---|
| Dungeon | Coldblood Citadel (bosses) | not in the Jabbithole dump (released after game version 7) |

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
- Redmoon Terror, the newer Genetic Archives items and the Prime dungeon loot come from two community BiS lists
  ("Primal Matrix BiS Lists TFP", "Prime GA BiS Lists", 2016/17). Item ids were looked up by name in the client's
  Item2 table. The lists name only the instance for Prime dungeon loot, so it is one entry per dungeon,
  "Prime Loot (boss unknown)". BiS lists only contain the best items, not complete loot tables.
- Prime items exist in the client only as templates (item level 5). For Prime loot, Catalog shows the budget-based
  stats at a chosen item level (130-150) in the tooltip, computed with the BiS list formula (may differ by 1-2).

## Rebuilding the database

```bash
python3 tools/jabbithole_extract.py jabbithole-dump.sql ext/
python3 tools/jabbithole_to_catalog.py ext/ .
```

The first step streams the SQL dump line by line and writes only the needed tables as TSV.
The second writes the files under `Database/`. Instances and boss mappings (Jabbithole creature ids)
are configured in `INSTANCES` at the top of `tools/jabbithole_to_catalog.py`. New files must be added to `toc.xml`.

## License

GPL v3, see [LICENSE.txt](LICENSE.txt). Includes the GeminiAddon and GeminiLocale libraries.
