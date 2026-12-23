local errors = 0
local W = {}
W.__index = function(t, k)
  local v = rawget(W, k)
  if v then return v end
  return function() end
end
local function newwin(def, parent)
  local w = setmetatable({ def = def, name = def.name, children = {}, shown = def.visible, text = def.text,
    anchors = { def.anchors[1], def.anchors[2], def.anchors[3], def.anchors[4] }, parent = parent }, W)
  for _, c in ipairs(def.children) do table.insert(w.children, newwin(c, w)) end
  return w
end
function W:FindChild(n)
  for _, c in ipairs(self.children) do
    if c.name == n then return c end
    local r = c:FindChild(n); if r then return r end
  end
  return nil
end
function W:GetChildren() return self.children end
function W:DestroyChildren() self.children = {} end
function W:Destroy() end
function W:IsValid() return true end
function W:Show(b) self.shown = b end
function W:IsShown() return self.shown end
function W:SetText(t) assert(type(t) == "string" or type(t) == "number", "SetText "..tostring(t).." on "..self.name); self.text = t end
function W:GetText() return self.text or "" end
function W:SetData(d) self.data = d end
function W:GetData() return self.data end
function W:SetCheck(b) self.checked = b end
function W:IsChecked() return self.checked == true end
function W:GetParent() return self.parent end
function W:GetAnchorOffsets() return table.unpack(self.anchors) end
function W:SetAnchorOffsets(a, b, c, d) self.anchors = { a, b, c, d } end
function W:GetScale() return 1.0 end
function W:SetSprite(s) assert(type(s) == "string", "SetSprite "..tostring(s)); self.sprite = s end
function W:SetName(n) self.name = n end
function W:GetName() return self.name end
function W:SetTextColor(c) assert(c ~= nil, "nil color on "..self.name) end

local xmlobj = {}
function xmlobj:RegisterCallback(_, obj) self.obj = obj end
XmlDoc = { CreateFromFile = function(f) return setmetatable({}, { __index = xmlobj }) end }
local lastForm = {}
Apollo = {
  LoadForm = function(xml, name, parent, handler)
    local def = FORMS[name]; assert(def, "no form "..name)
    local w = newwin(def, parent)
    if parent then table.insert(parent.children, w) end
    return w
  end,
  LoadSprites = function() end,
  RegisterEventHandler = function() end,
  RegisterSlashCommand = function() end,
  AddAddonErrorText = function(_, t) error(t) end,
  GetConsoleVariable = function() return 2 end,
  IsControlKeyDown = function() return false end,
  IsShiftKeyDown = function() return false end,
}
ApolloColor = { new = function(s) return { s } end }
local Q = { Inferior = 1, Average = 2, Good = 3, Excellent = 4, Superb = 5, Legendary = 6, Artifact = 7 }
local itemmt = { __index = {
  GetItemQuality = function(s) return 3 + (s.id % 3) end,
  GetRequiredLevel = function(s) return (s.id % 2 == 0) and 50 or 20 end,
  GetItemType = function(s) return s.id % 4 end,
  GetItemTypeName = function(s) return "Type"..(s.id % 4) end,
  GetName = function(s) return "Item "..s.id end,
  GetIcon = function() return "icon" end,
  GetItemId = function(s) return s.id end,
} }
Item = { CodeEnumItemQuality = Q, GetDataFromId = function(id) return setmetatable({ id = id }, itemmt) end,
  GetPropertyName = function(e) return "Prop"..e end }
GameLib = { GetPlayerUnit = function() return { GetLevel = function() return 30 end } end, CodeEnumInputMouse = { Right = 1 }, CodeEnumAddonSaveLevel = { Character = 1, Account = 2 } }
ZoneMapWindow = { CodeEnumDisplayMode = { Scaled = 2 } }
function W:SetZone(id) self.zone = id end
function W:GetZoneInfo(id) return { strName = "Zone "..id } end

-- Gemini mocks
local Catalog = { modules = {} }
function Catalog:NewModule(n) local m = {}; self.modules[n] = m; return m end
function Catalog:GetModule(n) return self.modules[n] end
local L = setmetatable({}, { __index = function(t, k) return nil end })
local Locale = {}
function Locale:NewLocale(_, loc, def) return {} end
function Locale:GetLocale() return L end
function Locale:TranslateWindow() end
local pkgs = {
  ["Gemini:Addon-1.1"] = { tPackage = { NewAddon = function() return Catalog end, GetAddon = function() return Catalog end } },
  ["Gemini:Locale-1.0"] = { tPackage = Locale },
}
function Apollo.GetPackage(n) return pkgs[n] end

local function load(f)
  local fh = assert(io.open(ROOT.."/"..f)); local src = fh:read("a"); fh:close()
  assert(load and true)
  local chunk, err = _G.load(src, f); assert(chunk, err); chunk()
end
local toc = io.open(ROOT.."/toc.xml"):read("a")
for f in toc:gmatch('<Script Name="([^"]+)"') do
  if not f:find("^Libs/") then load(f) end
end
-- Sprache: Standard (Clientsprache der Mock = Deutsch), Wechsel auf Franzoesisch und Englisch
Catalog.Options = Catalog.Defaults
Catalog:ApplyLanguage()
assert(L["sort"] == "Sortierung", "de erwartet")
Catalog:SetLanguage("frFR"); assert(L["sort"] == "Tri", "fr erwartet")
Catalog:SetLanguage("enUS"); assert(L["sort"] == "Sort", "en erwartet")
Catalog:SetLanguage("bogus"); assert(Catalog.Options.Account.Language == "auto")
assert(L["sort"] == "Sortierung", "auto = de")
for _, loc in ipairs({ "enUS", "deDE", "frFR" }) do
  for k in pairs(Catalog.Strings.enUS) do assert(Catalog.Strings[loc][k], loc.." fehlt "..k) end
end
-- every locale key used in Browser.lua must exist in German
local src = io.open(ROOT.."/Modules/Browser.lua"):read("a")
for k in src:gmatch('L%["([%w_]+)"%]') do if L[k] == nil then print("MISSING LOCALE", k); errors = errors + 1 end end

local B = Catalog:GetModule("Browser")
Catalog.Options = Catalog.Defaults
for _, m in pairs(Catalog.modules) do if m.OnInitialize then m:OnInitialize() end end
for _, m in pairs(Catalog.modules) do if m.OnDocumentReady then m:OnDocumentReady() end end
local function step(name, f)
  local ok, err = pcall(f)
  if not ok then print("FAIL", name, err); errors = errors + 1 else print("ok", name) end
end
step("open", function() B:Open() end)
for _, cat in ipairs({ "AdventureTab", "DungeonTab", "RaidTab" }) do
  step("category "..cat, function()
    B:OnCategorySelect(nil, B.Window:FindChild(cat))
    print("  tiles", #B.Window:FindChild("TileGrid").children)
  end)
end
step("sort", function() B:OnSortToggle(); B:OnSortToggle() end)
step("search home", function() local e = B.Window:FindChild("SearchEditBox"); e.text = "STORM"; B:OnSearchChanged(nil, e); B:OnSearchClear() end)
local Database = Catalog:GetModule("Database")
for key, entry in pairs(Database.tEntries) do
  step("instance "..key, function()
    B:ShowInstance(key)
    B:SelectTab("loot")
    B:OnTypeListOpen()
    local items = B.Window:FindChild("TypeList"):FindChild("Items").children
    if #items > 1 then B:OnListEntry(nil, items[2]) end
    local boss = B.Window:FindChild("BossList").children[#B.Window:FindChild("BossList").children]
    if boss then B:OnBossSelect(nil, boss:FindChild("BossButton")) end
    local e = B.Window:FindChild("SearchEditBox"); e.text = "item 1"; B:OnSearchChanged(nil, e); B:OnSearchClear()
    B:SelectTab("map"); B:OnMapNext(); B:OnMapPrev()
    B:OnCrumbOpen()
    local c = B.Window:FindChild("CrumbList"):FindChild("Items").children[1]
    B:OnListEntry(nil, c)
    B:OnHome()
  end)
end
step("prime stats", function()
  B:ShowInstance("SkullcanoIsland")
  B:SelectTab("loot")
  local list = B.Window:FindChild("BossList").children
  B:OnBossSelect(nil, list[#list]:FindChild("BossButton"))
  assert(B.Window:FindChild("PrimeLevelButton"):IsShown(), "prime button hidden")
  Catalog.Options.Account.PrimeLevel = 150
  local t = B:GetPrimeText(Item.GetDataFromId(91419))
  assert(t and t:find(">706 Prop29<") and t:find(">1059 Prop47<"), "prime values: "..tostring(t))
  B:OnPrimeLevel()
  assert(Catalog.Options.Account.PrimeLevel == 130, "cycle")
  B:OnBossSelect(nil, list[1]:FindChild("BossButton"))
  assert(B:GetPrimeText(Item.GetDataFromId(91419)) == nil, "not prime boss")
  assert(not B.Window:FindChild("PrimeLevelButton"):IsShown(), "prime button shown")
end)
step("close/open in instance", function() B:ShowInstance("StormtalonsLair"); B:Close(); B:Open() end)
print("ERRORS", errors)
