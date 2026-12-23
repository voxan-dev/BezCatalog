# NexCatalog

[English](README.md) · **Deutsch** · [Français](README.fr.md)

Loot-Katalog für WildStar (API 16), ähnlich wie AtlasLoot: zeigt für Adventures, Dungeons und Raids,
welcher Boss welche Items droppt, und hat eine Wunschliste mit Alarm, wenn ein gewünschtes Item fällt.
Gedacht für [Bezgelor](https://github.com/voxan-dev/bezgelor)-Server, läuft aber mit jedem Client auf API 16.

Basiert auf dem Addon **Catalog** von Zhevron (Thomas Lokshall, 2014, API 9).

![Vorschau von NexCatalog: Instanz-Journal und Beuteansicht (Deutsch)](docs/preview.de.png)

*Vorschau, gezeichnet aus dem Fensteraufbau und den Farben des Addons (kein Screenshot); Startseite des Instanz-Journals und Beuteansicht einer Instanz, die Kachelbilder sind Farbflächen.*

## Installation

1. Die Datei `Catalog-<Version>.zip` aus den [Releases](https://github.com/voxan-dev/NexCatalog/releases) laden.
2. Entpacken nach `%APPDATA%\NCSOFT\WildStar\Addons\`, sodass dort ein Ordner `Catalog` mit der `toc.xml` liegt.
3. Im Spiel `/reloadui` oder neu einloggen.

Wer direkt aus dem Repo installiert: den Repo-Inhalt in den Ordner `Addons\Catalog` kopieren
(der Ordner muss `Catalog` heißen). `tools/` und die Git-Dateien braucht das Spiel nicht.

## Bedienung

Der Katalog funktioniert wie ein Instanz-Journal: Die Startseite zeigt Adventures, Dungeons und Raids als Kacheln
(Reiter unten, sortiert nach Stufe oder Name, Stufenfarbe: rot = zu niedrig, grün = passend, grau = trivial).
Ein Klick auf eine Kachel öffnet die Instanz mit den Bossen links und den Reitern **Übersicht**, **Beute** und **Karte**
rechts. Die Suche filtert auf der Startseite die Kacheln und in einer Instanz die Beute;
die Beute lässt sich zusätzlich nach Gegenstandsart filtern.


| Befehl | Wirkung |
|---|---|
| `/catalog` oder `/loot` | Katalog öffnen/schließen (auch über das Interface-Menü) |
| `/catalogreset` | Fensterposition zurücksetzen |

- **Strg + Rechtsklick** auf ein Item: Vorschau in der Umkleide (bzw. Deko-Vorschau)
- **Shift + Rechtsklick**: Item im Chat verlinken
- **Stern**: Item auf die Wunschliste; fällt es, erscheint ein Alarm
- Item-Typen lassen sich über die Typ-Zeile ein- und ausblenden
- Der Karten-Reiter zeigt die Instanzkarte des Clients (experimentell; Ebenen mit den Pfeilen wechseln)
- **Sprache:** Auto (Spielclient), Deutsch, English oder Français – im Einstellungsfenster umschaltbar; die Wahl wird accountweit gespeichert und wirkt sofort.

## Enthaltene Inhalte

| Typ | Inhalte |
|---|---|
| Adventures | Riot in the Void, Hycrest Insurrection, War of the Wilds, Siege of Tempest Refuge, Crimelords of Whitevale, Malgrave Trail, Bay of Betrayal |
| Dungeons | Stormtalon's Lair, Ruins of Kel Voreth, Skullcano Island, Sanctuary of the Swordmaiden, Protogames Academy, Ultimate Protogames, Coldblood Citadel (nur Prime-Beute, keine Bosse) |
| Raids | Genetic Archives, The Datascape, Initialization Core Y-83, Redmoon Terror |

### Noch nicht enthalten

| Typ | Inhalt | Grund |
|---|---|---|
| Dungeon | Coldblood Citadel (Bosse) | nicht im Jabbithole-Dump (erst nach Spielversion 7 erschienen) |

Bei den erfassten Instanzen fehlen außerdem Drops für einige Bosse, die Jabbithole nie aufgezeichnet hat
(z. B. Icebox Mk. 2 in der Protogames Academy, Mondo's Monstrosity in Ultimate Protogames).

## Herkunft der Daten

Die Original-Datenbank stammt von 2014. Bay of Betrayal, Protogames Academy, Ultimate Protogames, Datascape und Y-83 sind aus
einem Jabbithole-Datendump erzeugt (Spielversion bis 7). Einschränkungen:

- Loot-Tabellen lagen bei Carbine auf dem Server; der Client enthält keine Zuordnung Boss → Item.
  Jabbithole ist crowd-sourced, Listen können also unvollständig sein.
- Neue Einträge haben nur englische Namen.
- Protogames Academy: Für die Zufallsbosse eines Raums ist der Loot nur bei einem Boss erfasst;
  die anderen bekommen den Loot-Pool ihres Raums (Annahme).
- Y-83: Loot ist nur raidweit erfasst und deshalb nach Itemlevel (106/116/120) gruppiert.
- Bay of Betrayal: Die zufälligen Leutnants sind in einem Eintrag zusammengefasst; für Calidor Antevian ist keine Ausrüstung erfasst.
- Datascape: nur Items ab Qualität „Exzellent“; die Elementar-Paare sind als „Elemental Guardians“ zusammengefasst.
- Redmoon Terror, die neueren Genetic-Archives-Items und die Prime-Beute der Dungeons stammen aus zwei Community-BiS-Listen
  („Primal Matrix BiS Lists TFP“, „Prime GA BiS Lists“, 2016/17). Die Item-IDs wurden per Name in der Item2-Tabelle des
  Clients nachgeschlagen. Für die Prime-Beute nennen die Listen nur die Instanz, daher gibt es je Dungeon einen Eintrag
  „Prime-Beute (Boss unbekannt)“. BiS-Listen enthalten nur die besten Items, keine vollständigen Beutetabellen.
- Prime-Items gibt es im Client nur als Vorlage (Itemstufe 5). Bei Prime-Beute zeigt Catalog im Tooltip die Zweitwerte
  bei einer wählbaren Itemstufe (130-150), berechnet mit der Formel der BiS-Liste (Abweichung 1-2 möglich).

## Datenbank neu erzeugen

```bash
python3 tools/jabbithole_extract.py jabbithole-dump.sql ext/
python3 tools/jabbithole_to_catalog.py ext/ .
```

Der erste Schritt liest den SQL-Dump zeilenweise und schreibt nur die benötigten Tabellen als TSV.
Der zweite erzeugt die Dateien unter `Database/`. Instanzen und Boss-Zuordnungen (Jabbithole-Creature-IDs)
stehen oben in `tools/jabbithole_to_catalog.py` in `INSTANCES`. Neue Dateien müssen in der `toc.xml` eingetragen werden.

## Lizenz

GPL v3, siehe [LICENSE.txt](LICENSE.txt). Enthält die Bibliotheken GeminiAddon und GeminiLocale.
