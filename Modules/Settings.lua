local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")
local Settings = Catalog:NewModule("Settings")

function Settings:OnInitialize()
  self.Xml = XmlDoc.CreateFromFile("Forms/Settings.xml")
  if self.Xml == nil then
    Apollo.AddAddonErrorText(Catalog, "Could not load the Catalog settings window")
    return
  end
  self.Xml:RegisterCallback("OnDocumentReady", self)
end

function Settings:OnDocumentReady()
  self.Window = Apollo.LoadForm(self.Xml, "CatalogSettings", nil, self)
  local version = Catalog.Version.Major.."."..Catalog.Version.Minor.."."..Catalog.Version.Build
  self.Window:FindChild("VersionText"):SetText(version)
end

function Settings:Open()
  local Wishlist = Catalog:GetModule("Wishlist")
  if self.Window and self.Window:IsValid() then
    Wishlist:Close()
    self:Position()
    self:Localize()
    self:ApplyCurrent()
    self.Window:Show(true)
  end
end

function Settings:Close()
  local Browser = Catalog:GetModule("Browser")
  if self.Window and self.Window:IsValid() then
    Browser.Window:FindChild("SettingsButton"):SetCheck(false)
    self.Window:Show(false)
  end
end

function Settings:Localize()
  local GeminiLocale = Apollo.GetPackage("Gemini:Locale-1.0").tPackage
  local L = GeminiLocale:GetLocale("Catalog", true)
  GeminiLocale:TranslateWindow(L, self.Window)
  self:UpdateLanguageButton()
end

-- Beschriftung des Sprachknopfs: "Sprache: Auto (Deutsch)" / "Sprache: English"
function Settings:UpdateLanguageButton()
  local L = Apollo.GetPackage("Gemini:Locale-1.0").tPackage:GetLocale("Catalog", true)
  local button = self.Window:FindChild("LanguageButton")
  local setting = Catalog.Options.Account.Language
  local name = Catalog.LanguageNames[setting]
  if name == nil then
    name = L["langAuto"].." ("..(Catalog.LanguageNames[Catalog:GetLocale()] or "English")..")"
  end
  button:SetText(L["language"]..": "..name)
  button:SetTooltip(L["langTip"])
end

-- Nächste Sprache: auto -> deDE -> enUS -> frFR -> auto
function Settings:OnLanguageClick(handler, control)
  local choices = Catalog.LanguageChoices
  local current = Catalog.Options.Account.Language
  local nextIndex = 1
  for i, v in ipairs(choices) do
    if v == current then
      nextIndex = (i % #choices) + 1
    end
  end
  Catalog:SetLanguage(choices[nextIndex])
  -- Fenster erst nach dem Klick neu aufbauen (der Knopf gehört zum alten Fenster)
  self.RebuildTimer = ApolloTimer.Create(0.05, false, "OnRebuildTimer", self)
end

-- Alle Fenster neu laden, damit die Beschriftungen die neue Sprache bekommen
function Settings:OnRebuildTimer()
  local Browser = Catalog:GetModule("Browser")
  local Wishlist = Catalog:GetModule("Wishlist")
  local bBrowser = Browser.Window ~= nil and Browser.Window:IsValid() and Browser.Window:IsShown()
  for _, module in ipairs({ Browser, Wishlist, self }) do
    if module.Window ~= nil and module.Window:IsValid() then
      module.Window:Destroy()
    end
    module:OnDocumentReady()
  end
  if bBrowser then
    Browser:Open()
    Browser.Window:FindChild("SettingsButton"):SetCheck(true)
    self:Open()
  end
end

function Settings:Position()
  local Browser = Catalog:GetModule("Browser")
  local _, top, right = Browser.Window:GetAnchorOffsets()
  local offset = (right - 15) * (1 - Browser.Window:GetScale())
  local form = Apollo.LoadForm(self.Xml, "CatalogSettings", nil, self)
  local _, _, width, height = form:GetAnchorOffsets()
  form:Destroy()
  self.Window:SetAnchorOffsets(right - 15 - offset, top + 5, right - 15 -offset + width, top + 5 + height)
  self.Window:SetScale(Browser.Window:GetScale())
end

function Settings:ApplyCurrent()
  self.Window:FindChild("LockedButton"):SetCheck(Catalog.Options.Account.Locked)
end

function Settings:OnToggleLocked(handler, control)
  local Browser = Catalog:GetModule("Browser")
  Catalog.Options.Account.Locked = control:IsChecked()
  if not Catalog.Options.Account.Locked then
    Browser.Window:AddStyle("Moveable")
  else
    Browser.Window:RemoveStyle("Moveable")
  end
end
