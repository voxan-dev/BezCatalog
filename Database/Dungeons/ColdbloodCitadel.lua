local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")
local Database = Catalog:GetModule("Database")

-- [Dungeon] Coldblood Citadel
-- Released after the Jabbithole dump and not in the Bezgelor instance data yet:
-- listed for the journal, bosses and loot still missing.
Database.tEntries["ColdbloodCitadel"] = {
  ["name"] = {
    ["deDE"] = "Coldblood Citadel",
    ["frFR"] = "Coldblood Citadel",
    ["enUS"] = "Coldblood Citadel",
  },
  ["type"] = "dungeon",
  ["bosses"] = {},
}
