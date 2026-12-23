local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:NewAddon("Catalog", true)

Catalog.Version = {
  ["Major"] = 1,
  ["Minor"] = 3,
  ["Build"] = 2
}

Catalog.Defaults = {
  ["Account"] = {
    ["Locked"] = false,
    ["Position"] = {
      ["X"] = 100,
      ["Y"] = 100
    },
    ["Scale"] = 1.0,
    ["Category"] = "dungeon",
    ["Sort"] = "level",
    ["PrimeLevel"] = 150,
    ["Language"] = "auto"
  },
  ["Character"] = {
    ["ItemTypes"] = {},
    ["ShowHidden"] = true,
    ["Wishlist"] = {}
  }
}

Catalog.Locales = {
  [1] = "enUS",
  [2] = "deDE",
  [3] = "frFR"
}

-- Auswahl der Sprachoption (Reihenfolge beim Umschalten)
Catalog.LanguageChoices = { "auto", "deDE", "enUS", "frFR" }
Catalog.LanguageNames = { ["deDE"] = "Deutsch", ["enUS"] = "English", ["frFR"] = "Français" }

-- Texte je Sprache; die Dateien in Locales/ tragen sich hier ein
Catalog.Strings = {}

function Catalog:RegisterStrings(locale, strings)
  self.Strings[locale] = strings
end

Catalog.Options = Catalog.Defaults

local Database = Catalog:NewModule("Database")
Database.tEntries = {}
Database.tInfo = {}
Database.tPrimeBudget = {}
Database.tPrimeStats = {}

function Catalog:OnInitialize()
  self:ApplyLanguage()
  Apollo.RegisterSlashCommand("catalog", "Toggle", self:GetModule("Browser"))
  Apollo.RegisterSlashCommand("loot", "Toggle", self:GetModule("Browser"))
  Apollo.RegisterSlashCommand("catalogreset", "Reset", self)
end

function Catalog:OnEnable()
  Apollo.RegisterEventHandler("InterfaceMenuListHasLoaded", "OnInterfaceMenuListHasLoaded", self)
end

function Catalog:OnInterfaceMenuListHasLoaded()
  Event_FireGenericEvent("InterfaceMenuList_NewAddOn", "NexCatalog", {
    "Catalog_ToggleBrowser",
    "",
    "IconSprites:Icon_Windows32_UI_CRB_InterfaceMenu_Lore"
  })
end

function Catalog:OnSave(type)
  local Utility = self:GetModule("Utility")
  if type == GameLib.CodeEnumAddonSaveLevel.Character then
    return Utility:TableCopyRecursive(self.Options.Character)
  elseif type == GameLib.CodeEnumAddonSaveLevel.Account then
    return Utility:TableCopyRecursive(self.Options.Account)
  end
  return nil
end

function Catalog:OnRestore(type, table)
  if table == nil then
    return
  end
  local Utility = self:GetModule("Utility")
  if type == GameLib.CodeEnumAddonSaveLevel.Character then
    for k, v in pairs(Catalog.Defaults.Character) do
      if table[k] == nil then
        table[k] = v
      end
    end
    self.Options.Character = Utility:TableCopyRecursive(table, self.Options.Character)
  elseif type == GameLib.CodeEnumAddonSaveLevel.Account then
    for k, v in pairs(Catalog.Defaults.Account) do
      if table[k] == nil then
        table[k] = v
      end
    end
    self.Options.Account = Utility:TableCopyRecursive(table, self.Options.Account)
    -- Scale option removed; ignore any saved scale
    self.Options.Account.Scale = 1.0
    -- Gespeicherte Sprache übernehmen (alte Spielstände ohne Eintrag bleiben auf "auto")
    self:ApplyLanguage()
  end
end

function Catalog:OnConfigure()
  local Browser = self:GetModule("Browser")
  Browser:Toggle()
end

-- Sprache des Spielclients: Konsolenvariable, sonst über den Text von "Abbrechen"
function Catalog:GetClientLocale()
  local ok, id = pcall(Apollo.GetConsoleVariable, "locale.languageId")
  id = ok and tonumber(id) or nil
  if id ~= nil and (id == 1 or id == 2 or id == 3) then
    return self.Locales[id]
  end
  local ok2, cancel = pcall(Apollo.GetString, 1)
  if ok2 and cancel == "Abbrechen" then
    return "deDE"
  elseif ok2 and cancel == "Annuler" then
    return "frFR"
  end
  return "enUS"
end

-- Aktive Sprache: Einstellung (deDE/enUS/frFR) oder bei "auto" die Clientsprache
function Catalog:GetLocale()
  local setting = self.Options.Account.Language
  if setting ~= nil and self.Strings[setting] ~= nil then
    return setting
  end
  return self:GetClientLocale()
end

-- Füllt die GeminiLocale-Tabelle neu: erst Englisch (Rückfall), dann die aktive Sprache
function Catalog:ApplyLanguage()
  local L = Apollo.GetPackage("Gemini:Locale-1.0").tPackage:GetLocale("Catalog", true)
  if L == nil then
    return
  end
  for k in pairs(L) do
    rawset(L, k, nil)
  end
  for k, v in pairs(self.Strings["enUS"] or {}) do
    rawset(L, k, v)
  end
  local active = self:GetLocale()
  if active ~= "enUS" then
    for k, v in pairs(self.Strings[active] or {}) do
      rawset(L, k, v)
    end
  end
end

-- Spracheinstellung setzen ("auto", "deDE", "enUS", "frFR")
function Catalog:SetLanguage(setting)
  if setting ~= "auto" and self.Strings[setting] == nil then
    setting = "auto"
  end
  self.Options.Account.Language = setting
  self:ApplyLanguage()
end

function Catalog:Reset()
  local Browser = self:GetModule("Browser")
  self.Options.Account.Position = self.Defaults.Account.Position
  self.Options.Account.Scale = self.Defaults.Account.Scale
  Browser:Close()
  Browser:Open()
end
