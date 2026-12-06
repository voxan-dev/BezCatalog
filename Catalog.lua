local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:NewAddon("Catalog", true)

Catalog.Version = {
  ["Major"] = 1,
  ["Minor"] = 3,
  ["Build"] = 1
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
    ["PrimeLevel"] = 150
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

Catalog.Options = Catalog.Defaults

local Database = Catalog:NewModule("Database")
Database.tEntries = {}
Database.tInfo = {}
Database.tPrimeBudget = {}
Database.tPrimeStats = {}

function Catalog:OnInitialize()
  Apollo.RegisterSlashCommand("catalog", "Toggle", self:GetModule("Browser"))
  Apollo.RegisterSlashCommand("loot", "Toggle", self:GetModule("Browser"))
  Apollo.RegisterSlashCommand("catalogreset", "Reset", self)
end

function Catalog:OnEnable()
  Apollo.RegisterEventHandler("InterfaceMenuListHasLoaded", "OnInterfaceMenuListHasLoaded", self)
end

function Catalog:OnInterfaceMenuListHasLoaded()
  Event_FireGenericEvent("InterfaceMenuList_NewAddOn", "BezCatalog", {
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
  end
end

function Catalog:OnConfigure()
  local Browser = self:GetModule("Browser")
  Browser:Toggle()
end

function Catalog:GetLocale()
  local localeId = Apollo.GetConsoleVariable("locale.languageId") or 1
  return self.Locales[localeId]
end

function Catalog:Reset()
  local Browser = self:GetModule("Browser")
  self.Options.Account.Position = self.Defaults.Account.Position
  self.Options.Account.Scale = self.Defaults.Account.Scale
  Browser:Close()
  Browser:Open()
end
