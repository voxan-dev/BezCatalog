local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")
local Database = Catalog:GetModule("Database")

-- Per-entry presentation data for the instance journal.
--   level:  normal-mode level, used for sorting and the level colour
--   order:  tie-break within the same level (release order)
--   range:  level range shown on the tile (portal range where the client has one)
--   image:  sprite from CatalogImages.xml (Images/*.tga); entries without one get a plain tile
--   maps:   MapZone ids of the instance levels for the map tab (from the Jabbithole zone table)
-- Levels and ranges: Bezgelor instance data (apps/bezgelor_data/priv/data/instances, "level").
Database.tInfo = {
  ["HycrestInsurrection"] = { level = 15, range = "15+", image = "HycrestInsurrection", maps = { 33 } },
  ["RiotInTheVoid"] = { level = 15, range = "15+", image = "RiotInTheVoid", maps = { 36 } },
  ["WarOfTheWilds"] = { level = 25, range = "25+", image = "WarOfTheWilds", maps = { 32 } },
  ["SiegeOfTempestRefuge"] = { level = 30, range = "30+", image = "SiegeOfTempestRefuge", maps = { 23 } },
  ["CrimelordsOfWhitevale"] = { level = 40, range = "40+", image = "CrimelordsOfWhitevale", maps = { 35 } },
  ["MalgraveTrail"] = { level = 45, range = "45+", image = "MalgraveTrail", maps = { 24 } },
  ["BayOfBetrayal"] = { level = 50, range = "50", image = "BayOfBetrayal", maps = { 307 } },
  ["ProtogamesAcademy"] = { level = 10, range = "10+", image = "ProtogamesAcademy", maps = { 470 } },
  ["StormtalonsLair"] = { level = 20, range = "17 - 20", image = "StormtalonsLair", maps = { 19 } },
  ["RuinsOfKelVoreth"] = { level = 25, range = "22 - 25", image = "RuinsOfKelVoreth", maps = { 21 } },
  ["SkullcanoIsland"] = { level = 35, range = "32 - 35", image = "SkullcanoIsland", maps = { 20, 72, 73 } },
  ["SanctuaryOfTheSwordmaiden"] = { level = 40, range = "37 - 40", image = "SanctuaryOfTheSwordmaiden", maps = { 85 } },
  ["UltimateProtogames"] = { level = 50, order = 1, range = "50", image = "UltimateProtogames", maps = { 170, 174, 176, 180, 205 } },
  ["GeneticArchives"] = { level = 50, order = 1, range = "50", image = "GeneticArchives", maps = { 148, 149, 150 } },
  ["TheDatascape"] = { level = 50, order = 2, range = "50", image = "TheDatascape", maps = { 98, 216, 215 } },
  ["InitializationCoreY83"] = { level = 50, order = 3, range = "50", image = "InitializationCoreY83", maps = { 475 } },
  ["RedmoonTerror"] = { level = 50, order = 4, range = "50", image = "RedmoonTerror", maps = {} },
  ["ColdbloodCitadel"] = { level = 50, order = 2, range = "50", image = "ColdbloodCitadel", maps = {} },
}
