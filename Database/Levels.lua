local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")
local Database = Catalog:GetModule("Database")

-- Normal-mode level of each entry (veteran is 50); used to sort the list.
-- Source: Bezgelor instance data (apps/bezgelor_data/priv/data/instances, "level").
Database.tLevels = {
  ["HycrestInsurrection"] = 15,
  ["RiotInTheVoid"] = 20,
  ["WarOfTheWilds"] = 25,
  ["SiegeOfTempestRefuge"] = 30,
  ["CrimelordsOfWhitevale"] = 40,
  ["MalgraveTrail"] = 45,
  ["BayOfBetrayal"] = 50,
  ["ProtogamesAcademy"] = 10,
  ["StormtalonsLair"] = 20,
  ["RuinsOfKelVoreth"] = 25,
  ["SkullcanoIsland"] = 35,
  ["SanctuaryOfTheSwordmaiden"] = 40,
  ["UltimateProtogames"] = 50,
  ["GeneticArchives"] = 50,
  ["TheDatascape"] = 50,
  ["InitializationCoreY83"] = 50,
}
