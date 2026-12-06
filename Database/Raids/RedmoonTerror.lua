local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")
local Database = Catalog:GetModule("Database")

-- [Raid] Redmoon Terror
-- Bosses from the Bezgelor instance data (redmoon-terror.json). The Jabbithole dump ends
-- before this raid, so there is no loot data yet.
local function boss(name)
  return { ["name"] = { ["enUS"] = name }, ["drops"] = {} }
end

Database.tEntries["RedmoonTerror"] = {
  ["name"] = {
    ["deDE"] = "Redmoon Terror",
    ["frFR"] = "Redmoon Terror",
    ["enUS"] = "Redmoon Terror",
  },
  ["type"] = "raid",
  ["bosses"] = {
    boss("Swabbie Ski'Li"),
    boss("Robomination"),
    boss("Chief Engineer Wilbargh & Head Engineer Orvulgh"),
    boss("Mordechai Redmoon"),
    boss("Star-Eater the Voracious"),
    boss("Starmap"),
    boss("Laveka the Dark-Hearted"),
  },
}
