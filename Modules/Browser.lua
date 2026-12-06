local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")
local Browser = Catalog:NewModule("Browser")

Browser.ItemColor = {
  [Item.CodeEnumItemQuality.Inferior] = ApolloColor.new("ItemQuality_Inferior"),
  [Item.CodeEnumItemQuality.Average] = ApolloColor.new("ItemQuality_Average"),
  [Item.CodeEnumItemQuality.Good] = ApolloColor.new("ItemQuality_Good"),
  [Item.CodeEnumItemQuality.Excellent] = ApolloColor.new("ItemQuality_Excellent"),
  [Item.CodeEnumItemQuality.Superb] = ApolloColor.new("ItemQuality_Superb"),
  [Item.CodeEnumItemQuality.Legendary] = ApolloColor.new("ItemQuality_Legendary"),
  [Item.CodeEnumItemQuality.Artifact] = ApolloColor.new("ItemQuality_Artifact")
}

-- Level colours on the tiles: too low, fitting, trivial
Browser.LevelColor = {
  ["low"] = ApolloColor.new("ffff5050"),
  ["ok"] = ApolloColor.new("ff50ff50"),
  ["trivial"] = ApolloColor.new("ff9a9a9a")
}

Browser.Categories = {
  ["AdventureTab"] = "adventure",
  ["DungeonTab"] = "dungeon",
  ["RaidTab"] = "raid"
}

Browser.Tabs = {
  ["overview"] = { "OverviewTab", "OverviewPanel" },
  ["loot"] = { "LootTab", "LootPanel" },
  ["map"] = { "MapTab", "MapPanel" }
}

Browser.ListEntryHeight = 36

local function GetL()
  return Apollo.GetPackage("Gemini:Locale-1.0").tPackage:GetLocale("Catalog", true)
end

local function Localized(names)
  return names[Catalog:GetLocale()] or names["enUS"] or ""
end

function Browser:OnInitialize()
  self.Xml = XmlDoc.CreateFromFile("Forms/Browser.xml")
  if self.Xml == nil then
    Apollo.AddAddonErrorText(Catalog, "Could not load the Catalog browser")
    return
  end
  -- Instance pictures (Images/*.tga); referenced as "CatalogImages:<name>"
  Apollo.LoadSprites("CatalogImages.xml", "CatalogImages")
  self.Search = ""
  self.MapIndex = 1
  self.Xml:RegisterCallback("OnDocumentReady", self)
end

function Browser:OnEnable()
  Apollo.RegisterEventHandler("Catalog_ToggleBrowser", "Toggle", self)
end

function Browser:OnDocumentReady()
  self.Window = Apollo.LoadForm(self.Xml, "CatalogBrowser", nil, self)
  for name, category in pairs(self.Categories) do
    self.Window:FindChild(name):SetData(category)
  end
  for name, tab in pairs(self.Tabs) do
    self.Window:FindChild(tab[1]):SetData(name)
  end
end

function Browser:Open()
  -- Scale option removed: if an old scale is still active, rebuild the window from the form
  Catalog.Options.Account.Scale = 1.0
  if self.Window and self.Window:IsValid() and self.Window:GetScale() ~= 1.0 then
    self.Window:Destroy()
    self:OnDocumentReady()
  end
  if self.Window and self.Window:IsValid() then
    local left = Catalog.Options.Account.Position.X
    local top = Catalog.Options.Account.Position.Y
    local form = Apollo.LoadForm(self.Xml, "CatalogBrowser", nil, self)
    local _, _, right, bottom = form:GetAnchorOffsets()
    form:Destroy()
    self.Window:SetAnchorOffsets(left, top, left + right, top + bottom)
    self.Window:SetScale(1.0)
    if Catalog.Options.Account.Locked then
      self.Window:RemoveStyle("Moveable")
    end
    self.Window:FindChild("ShowHiddenButton"):SetCheck(Catalog.Options.Character.ShowHidden)
    self:Localize()
    if self.Entry ~= nil then
      self:ShowInstance(self.Entry, self.Tab)
    else
      self:ShowHome()
    end
    self.Window:Show(true)
  end
end

function Browser:Close()
  local Settings = Catalog:GetModule("Settings")
  local Wishlist = Catalog:GetModule("Wishlist")
  if self.Window and self.Window:IsValid() then
    Settings:Close()
    Wishlist:Close()
    self.Window:Show(false)
  end
end

function Browser:Toggle()
  if self.Window and self.Window:IsValid() then
    if self.Window:IsShown() then
      self:Close()
    else
      self:Open()
    end
  end
end

function Browser:Localize()
  local GeminiLocale = Apollo.GetPackage("Gemini:Locale-1.0").tPackage
  GeminiLocale:TranslateWindow(GetL(), self.Window)
end

-- ---------------------------------------------------------------- helpers

function Browser:GetCategory()
  local category = Catalog.Options.Account.Category
  if category ~= "adventure" and category ~= "dungeon" and category ~= "raid" then
    category = "dungeon"
  end
  return category
end

function Browser:GetCategoryName(category)
  for name, value in pairs(self.Categories) do
    if value == category then
      return self.Window:FindChild(name):GetText()
    end
  end
  return ""
end

function Browser:GetInfo(key)
  local Database = Catalog:GetModule("Database")
  return Database.tInfo[key] or { level = 50, range = "50", maps = {} }
end

function Browser:Matches(text)
  if self.Search == nil or self.Search == "" then
    return true
  end
  return string.find(string.lower(text or ""), self.Search, 1, true) ~= nil
end

-- Entries of a category, sorted by level or name
function Browser:GetEntries(category, bFiltered)
  local Database = Catalog:GetModule("Database")
  local entries = {}
  for key, entry in pairs(Database.tEntries) do
    local name = Localized(entry.name)
    if entry.type == category and (not bFiltered or self:Matches(name)) then
      table.insert(entries, { key = key, name = name, entry = entry, info = self:GetInfo(key) })
    end
  end
  local bByName = Catalog.Options.Account.Sort == "name"
  table.sort(entries, function(a, b)
    if not bByName and a.info.level ~= b.info.level then
      return a.info.level < b.info.level
    end
    if not bByName and (a.info.order or 99) ~= (b.info.order or 99) then
      return (a.info.order or 99) < (b.info.order or 99)
    end
    return a.name < b.name
  end)
  return entries
end

function Browser:GetPlayerLevel()
  local unit = GameLib.GetPlayerUnit()
  if unit ~= nil then
    return unit:GetLevel() or 50
  end
  return 50
end

function Browser:GetLevelColor(info)
  local level = self:GetPlayerLevel()
  local minimum = tonumber(string.match(info.range or "", "%d+")) or info.level
  if level < minimum then
    return self.LevelColor["low"]
  elseif info.level < 50 and level >= info.level + 10 then
    return self.LevelColor["trivial"]
  end
  return self.LevelColor["ok"]
end

function Browser:SetImage(window, info)
  if info.image ~= nil then
    window:SetSprite("CatalogImages:"..info.image)
    return true
  end
  window:SetSprite("")
  return false
end

-- Fills a dropdown list with { text, data } entries and sizes it
function Browser:FillList(list, entries)
  local items = list:FindChild("Items")
  items:DestroyChildren()
  for _, e in ipairs(entries) do
    local form = Apollo.LoadForm(self.Xml, "ListEntry", items, self)
    form:SetText(e.text)
    form:SetData(e.data)
  end
  items:ArrangeChildrenVert()
  local left, top, right = list:GetAnchorOffsets()
  local height = math.min(#entries, 9) * self.ListEntryHeight + 14
  list:SetAnchorOffsets(left, top, right, top + height)
end

function Browser:OnListEntry(handler, control)
  local data = control:GetData()
  if data == nil then
    return
  end
  if data.list == "crumb" then
    self.Window:FindChild("CrumbList"):Show(false)
    self.Window:FindChild("CrumbButton"):SetCheck(false)
    self:ShowInstance(data.key)
  elseif data.list == "type" then
    self.Window:FindChild("TypeList"):Show(false)
    self.Window:FindChild("TypeButton"):SetCheck(false)
    self.TypeFilter = data.value
    self:BuildItemList(self.Boss)
  end
end

-- ---------------------------------------------------------------- home page

function Browser:ShowHome()
  local L = GetL()
  local category = self:GetCategory()
  self.Entry = nil
  self.Boss = nil
  for name, value in pairs(self.Categories) do
    self.Window:FindChild(name):SetCheck(value == category)
  end
  self.Window:FindChild("CrumbButton"):Show(false)
  self.Window:FindChild("CrumbList"):Show(false)
  self.Window:FindChild("InstancePage"):Show(false)
  self.Window:FindChild("HomePage"):Show(true)
  local sort = Catalog.Options.Account.Sort == "name" and L["sortName"] or L["sortLevel"]
  self.Window:FindChild("SortButton"):SetText(L["sort"]..": "..sort)
  self:BuildTiles()
end

function Browser:BuildTiles()
  local L = GetL()
  local grid = self.Window:FindChild("TileGrid")
  grid:DestroyChildren()
  local entries = self:GetEntries(self:GetCategory(), true)
  for _, e in ipairs(entries) do
    local tile = Apollo.LoadForm(self.Xml, "Tile", grid, self)
    tile:FindChild("TileButton"):SetData(e.key)
    self:SetImage(tile:FindChild("TileImage"), e.info)
    tile:FindChild("TileName"):SetText(e.name)
    tile:FindChild("TileLevel"):SetText(L["level"].." "..e.info.range)
    tile:FindChild("TileLevel"):SetTextColor(self:GetLevelColor(e.info))
  end
  grid:ArrangeChildrenTiles(0)
  self.Window:FindChild("NoResultText"):SetText(L["noResults"])
  self.Window:FindChild("NoResultText"):Show(#entries == 0)
end

function Browser:OnHome()
  self:ShowHome()
end

function Browser:OnCategorySelect(handler, control)
  Catalog.Options.Account.Category = control:GetData()
  self:ShowHome()
end

function Browser:OnSortToggle()
  if Catalog.Options.Account.Sort == "name" then
    Catalog.Options.Account.Sort = "level"
  else
    Catalog.Options.Account.Sort = "name"
  end
  self:ShowHome()
end

function Browser:OnTileSelect(handler, control)
  self:ShowInstance(control:GetData())
end

-- ---------------------------------------------------------------- instance page

function Browser:ShowInstance(key, tab)
  local Database = Catalog:GetModule("Database")
  local entry = Database.tEntries[key]
  if entry == nil then
    self:ShowHome()
    return
  end
  if self.Entry ~= key then
    self.Boss = nil
    self.TypeFilter = nil
    self.MapIndex = 1
  end
  self.Entry = key
  Catalog.Options.Account.Category = entry.type
  for name, value in pairs(self.Categories) do
    self.Window:FindChild(name):SetCheck(value == entry.type)
  end
  self.Window:FindChild("HomePage"):Show(false)
  self.Window:FindChild("InstancePage"):Show(true)
  local crumb = self.Window:FindChild("CrumbButton")
  crumb:SetText(Localized(entry.name))
  crumb:SetCheck(false)
  crumb:Show(true)
  self:BuildBossList(entry)
  self:UpdateOverview(key, entry)
  self:SelectTab(tab or "overview")
end

function Browser:BuildBossList(entry)
  local list = self.Window:FindChild("BossList")
  list:DestroyChildren()
  for index, boss in ipairs(entry.bosses) do
    local form = Apollo.LoadForm(self.Xml, "Boss", list, self)
    form:SetData(boss)
    form:FindChild("BossNumber"):SetText(tostring(index))
    form:FindChild("BossText"):SetText(Localized(boss.name))
    form:FindChild("BossButton"):SetCheck(boss == self.Boss)
  end
  list:ArrangeChildrenVert()
end

function Browser:UpdateOverview(key, entry)
  local L = GetL()
  local info = self:GetInfo(key)
  local bImage = self:SetImage(self.Window:FindChild("InstanceImage"), info)
  self.Window:FindChild("ImageTitle"):SetText(bImage and "" or Localized(entry.name))
  self.Window:FindChild("InstanceName"):SetText(Localized(entry.name))
  local text = self:GetCategoryName(entry.type).."  ·  "..L["level"].." "..info.range.."  ·  "..#entry.bosses.." "..L["bosses"]
  self.Window:FindChild("InstanceInfo"):SetText(text)
  self.Window:FindChild("InstanceHint"):SetText(#entry.bosses > 0 and L["pickBoss"] or L["noData"])
end

function Browser:SelectTab(tab)
  if self.Tabs[tab] == nil then
    tab = "overview"
  end
  self.Tab = tab
  for name, t in pairs(self.Tabs) do
    self.Window:FindChild(t[1]):SetCheck(name == tab)
    self.Window:FindChild(t[2]):Show(name == tab)
  end
  self.Window:FindChild("TypeList"):Show(false)
  if tab == "loot" then
    if self.Boss == nil then
      local first = self.Window:FindChild("BossList"):GetChildren()[1]
      if first ~= nil then
        first:FindChild("BossButton"):SetCheck(true)
        self.Boss = first:GetData()
      end
    end
    self:BuildItemList(self.Boss)
  elseif tab == "map" then
    self:UpdateMap()
  end
end

function Browser:OnTabSelect(handler, control)
  self:SelectTab(control:GetData())
end

function Browser:OnBossSelect(handler, control)
  self.Boss = control:GetParent():GetData()
  self.TypeFilter = nil
  self:SelectTab("loot")
end

function Browser:OnCrumbOpen()
  local entries = {}
  for _, e in ipairs(self:GetEntries(self:GetCategory(), false)) do
    table.insert(entries, { text = e.name, data = { list = "crumb", key = e.key } })
  end
  self:FillList(self.Window:FindChild("CrumbList"), entries)
  self.Window:FindChild("CrumbList"):Show(true)
end

function Browser:OnCrumbClose()
  self.Window:FindChild("CrumbList"):Show(false)
end

-- ---------------------------------------------------------------- loot

-- Items of a boss for the current mode (normal/veteran), best quality first
function Browser:GetBossItems(boss)
  local veteran = self.Window:FindChild("ModeButton"):IsChecked()
  local items = {}
  for i = Item.CodeEnumItemQuality.Legendary, Item.CodeEnumItemQuality.Good, -1 do
    for _, id in pairs(boss.drops) do
      local item = Item.GetDataFromId(id)
      if item ~= nil and item:GetItemQuality() == i then
        if boss.veteran and veteran and item:GetRequiredLevel() < 50 then
          -- Ignore it. Not a veteran drop.
        elseif boss.veteran and not veteran and item:GetRequiredLevel() >= 50 then
          -- Ignore it. Not a normal drop.
        else
          table.insert(items, item)
        end
      end
    end
  end
  return items
end

function Browser:BuildItemList(boss)
  local L = GetL()
  local list = self.Window:FindChild("ItemList")
  list:DestroyChildren()
  list:SetData(boss)
  self.Window:FindChild("TypeList"):Show(false)
  self.Window:FindChild("TypeButton"):SetCheck(false)
  if boss == nil then
    self.Window:FindChild("LootTitle"):SetText("")
    self.Window:FindChild("NoLootText"):SetText(L["noLoot"])
    self.Window:FindChild("NoLootText"):Show(true)
    return
  end
  self.Window:FindChild("LootTitle"):SetText(Localized(boss.name))
  self.Window:FindChild("ModeText"):Show(boss.veteran == true)
  self.Window:FindChild("ModeButton"):Show(boss.veteran == true)
  self:UpdatePrimeLevel()
  local all = self:GetBossItems(boss)
  -- Type filter: only types this boss drops
  self.TypeNames = {}
  local bFilterValid = false
  for _, item in ipairs(all) do
    self.TypeNames[item:GetItemType()] = item:GetItemTypeName()
    if item:GetItemType() == self.TypeFilter then
      bFilterValid = true
    end
  end
  if not bFilterValid then
    self.TypeFilter = nil
  end
  self.Window:FindChild("TypeButton"):SetText(self.TypeFilter and self.TypeNames[self.TypeFilter] or L["allTypes"])
  self.Window:FindChild("TypeButton"):Show(#all > 0)
  local items = {}
  local order = {}
  local count = 0
  for _, item in ipairs(all) do
    local type = item:GetItemType()
    if (self.TypeFilter == nil or type == self.TypeFilter) and self:Matches(item:GetName()) then
      if items[type] == nil then
        items[type] = {}
        table.insert(order, type)
      end
      table.insert(items[type], item)
      count = count + 1
    end
  end
  self.Window:FindChild("NoLootText"):SetText(#boss.drops == 0 and L["noLoot"] or L["noResults"])
  self.Window:FindChild("NoLootText"):Show(count == 0)
  for _, type in ipairs(order) do
    local tbl = items[type]
    local formType = Apollo.LoadForm(self.Xml, "ItemType", list, self)
    formType:SetData({})
    local rows = math.ceil(#tbl / 2)
    for row = 1, rows do
      local form = Apollo.LoadForm(self.Xml, "ItemRow", list, self)
      for i = 1, 2 do
        local num = ((row - 1) * 2) + i
        if num <= #tbl then
          local item = tbl[num]
          formType:FindChild("ItemTypeButton"):SetText(item:GetItemTypeName())
          formType:FindChild("ItemTypeButton"):SetData(item:GetItemType())
          formType:FindChild("StatusIcon"):SetData(true)
          form:SetName("CatalogItems_"..item:GetItemType().."_"..row)
          form:FindChild("Item"..i):SetData(item)
          form:FindChild("Item"..i):FindChild("ItemIcon"):SetSprite(item:GetIcon())
          form:FindChild("Item"..i):FindChild("ItemText"):SetText(item:GetName())
          form:FindChild("Item"..i):FindChild("ItemText"):SetTextColor(self.ItemColor[item:GetItemQuality()])
          local found = false
          for _, w in pairs(Catalog.Options.Character.Wishlist) do
            if w["Id"] == item:GetItemId() then
              found = true
            end
          end
          form:FindChild("Item"..i):FindChild("WishlistButton"):SetTooltip(L["addWishlist"])
          form:FindChild("Item"..i):FindChild("WishlistButton"):SetCheck(found)
          form:FindChild("Item"..i):Show(true)
        else
          form:FindChild("Item"..i):Show(false)
        end
      end
      local forms = formType:GetData()
      table.insert(forms, form:GetName())
      formType:SetData(forms)
      local status = Catalog.Options.Character.ItemTypes[tostring(formType:FindChild("ItemTypeButton"):GetData())]
      if status ~= nil then
        form:Show(status)
        formType:FindChild("StatusIcon"):SetData(status)
        if status then
          formType:FindChild("StatusIcon"):SetSprite("achievements:sprAchievements_Icon_Complete")
        else
          formType:FindChild("StatusIcon"):SetSprite("ClientSprites:LootCloseBox_Holo")
          formType:Show(self.Window:FindChild("ShowHiddenButton"):IsChecked())
        end
      end
    end
  end
  list:ArrangeChildrenVert()
  list:SetVScrollPos(0)
end

function Browser:OnTypeListOpen()
  local L = GetL()
  local entries = { { text = L["allTypes"], data = { list = "type", value = nil } } }
  local types = {}
  for type, name in pairs(self.TypeNames or {}) do
    table.insert(types, { type = type, name = name })
  end
  table.sort(types, function(a, b) return a.name < b.name end)
  for _, t in ipairs(types) do
    table.insert(entries, { text = t.name, data = { list = "type", value = t.type } })
  end
  self:FillList(self.Window:FindChild("TypeList"), entries)
  self.Window:FindChild("TypeList"):Show(true)
end

function Browser:OnTypeListClose()
  self.Window:FindChild("TypeList"):Show(false)
end

function Browser:OnToggleItemType(handler, control)
  local status = not control:GetParent():FindChild("StatusIcon"):GetData()
  local type = tostring(control:GetParent():FindChild("ItemTypeButton"):GetData())
  control:GetParent():FindChild("StatusIcon"):SetData(status)
  Catalog.Options.Character.ItemTypes[type] = status
  for _, name in pairs(control:GetParent():GetData()) do
    self.Window:FindChild(name):Show(status)
  end
  self.Window:FindChild("ItemList"):ArrangeChildrenVert()
  if status then
    control:GetParent():FindChild("StatusIcon"):SetSprite("achievements:sprAchievements_Icon_Complete")
  else
    control:GetParent():FindChild("StatusIcon"):SetSprite("ClientSprites:LootCloseBox_Holo")
  end
end

-- ---------------------------------------------------------------- prime

local knPrimeLevels = { 130, 135, 140, 145, 150 }
local knFocusPool = 5

function Browser:GetPrimeLevel()
  local Database = Catalog:GetModule("Database")
  local nLevel = Catalog.Options.Account.PrimeLevel
  if Database.tPrimeBudget[nLevel] == nil then
    nLevel = 150
  end
  return nLevel
end

function Browser:UpdatePrimeLevel()
  local bPrime = self.Boss ~= nil and self.Boss.prime == true
  local L = GetL()
  local button = self.Window:FindChild("PrimeLevelButton")
  button:Show(bPrime)
  button:SetText(string.format(L["primeLevel"], self:GetPrimeLevel()))
end

function Browser:OnPrimeLevel(handler, control)
  local nLevel = self:GetPrimeLevel()
  local nNext = knPrimeLevels[1]
  for i, n in ipairs(knPrimeLevels) do
    if n == nLevel and knPrimeLevels[i + 1] then
      nNext = knPrimeLevels[i + 1]
    end
  end
  Catalog.Options.Account.PrimeLevel = nNext
  -- rebuild the rows: the client keeps a generated tooltip until its window is recreated
  self:BuildItemList(self.Boss)
end

-- Stats of a Prime item at the chosen item level, as AML for the tooltip (nil if not a Prime item)
function Browser:GetPrimeText(item)
  if self.Boss == nil or not self.Boss.prime then
    return nil
  end
  local Database = Catalog:GetModule("Database")
  local tStats = Database.tPrimeStats[item:GetItemId()]
  local nLevel = self:GetPrimeLevel()
  local fBudget = Database.tPrimeBudget[nLevel]
  if tStats == nil or fBudget == nil then
    return nil
  end
  local L = GetL()
  local tLines = { string.format('<P Font="CRB_InterfaceSmall" TextColor="UI_TextHoloTitle">%s</P>', string.format(L["primeStats"], nLevel)) }
  for i = 2, #tStats - 1, 2 do
    local eProperty, fShare = tStats[i], tStats[i + 1]
    local fValue = fBudget * tStats[1] * fShare
    if eProperty == knFocusPool then
      fValue = fValue * 0.15
    end
    local strName = Item.GetPropertyName(eProperty) or tostring(eProperty)
    table.insert(tLines, string.format('<P Font="CRB_InterfaceMedium_B" TextColor="ff2fdc02">%d %s</P>', math.floor(fValue), strName))
  end
  return table.concat(tLines, "")
end

-- Adds the computed Prime stats as an extra block at the end of the item tooltip
function Browser:AddPrimeBlock(wndTooltip, strAml)
  if wndTooltip == nil or strAml == nil then
    return
  end
  local wndItems = wndTooltip:FindChild("Items")
  if wndItems == nil then
    return
  end
  local wnd = Apollo.LoadForm("ui\\Tooltips\\TooltipsForms.xml", "ItemTooltip_Flavor", wndItems, self)
  local wndText = wnd and wnd:FindChild("ItemTooltip_FlavorML")
  if wndText == nil then
    return
  end
  wndText:SetAML(strAml)
  local _, nTextHeight = wndText:SetHeightToContentHeight()
  local nLeft, nTop, nRight, nBottom = wnd:GetAnchorOffsets()
  local nHeight = nTextHeight + 23
  wnd:SetAnchorOffsets(nLeft, nTop, nRight, nTop + nHeight)
  wndItems:ArrangeChildrenVert(0)
  nLeft, nTop, nRight, nBottom = wndTooltip:GetAnchorOffsets()
  wndTooltip:SetAnchorOffsets(nLeft, nTop, nRight, nBottom + nHeight)
end

function Browser:OnModeChange(handler, control)
  self:BuildItemList(self.Boss)
end

function Browser:OnToggleHidden(handler, control)
  Catalog.Options.Character.ShowHidden = control:IsChecked()
  self:BuildItemList(self.Boss)
end

-- ---------------------------------------------------------------- map

-- The client's own zone map of the instance (MapZone ids in Database/Info.lua)
function Browser:UpdateMap()
  local L = GetL()
  local info = self:GetInfo(self.Entry)
  local maps = info.maps or {}
  local zoneMap = self.Window:FindChild("ZoneMap")
  local bShown = false
  local name = ""
  if #maps > 0 then
    if self.MapIndex > #maps then
      self.MapIndex = 1
    end
    local id = maps[self.MapIndex]
    bShown = pcall(function()
      zoneMap:SetZone(id)
      zoneMap:SetDisplayMode(ZoneMapWindow.CodeEnumDisplayMode.Scaled)
    end)
    local ok, zone = pcall(function() return zoneMap:GetZoneInfo(id) end)
    if ok and type(zone) == "table" then
      name = zone.strName or zone.name or ""
    end
  end
  zoneMap:Show(bShown)
  self.Window:FindChild("NoMapText"):SetText(L["noMap"])
  self.Window:FindChild("NoMapText"):Show(not bShown)
  local bMulti = bShown and #maps > 1
  self.Window:FindChild("MapPrev"):Show(bMulti)
  self.Window:FindChild("MapNext"):Show(bMulti)
  if bMulti then
    name = self.MapIndex.."/"..#maps..(name ~= "" and ("  "..name) or "")
  end
  self.Window:FindChild("MapLevelText"):SetText(bShown and name or "")
end

function Browser:OnMapPrev()
  local maps = self:GetInfo(self.Entry).maps or {}
  self.MapIndex = self.MapIndex - 1
  if self.MapIndex < 1 then
    self.MapIndex = #maps
  end
  self:UpdateMap()
end

function Browser:OnMapNext()
  self.MapIndex = self.MapIndex + 1
  self:UpdateMap()
end

-- ---------------------------------------------------------------- search

function Browser:OnSearchChanged(handler, control)
  self.Search = string.lower(control:GetText() or "")
  self.Window:FindChild("SearchClearButton"):Show(self.Search ~= "")
  self:RefreshSearch()
end

function Browser:OnSearchClear()
  self.Window:FindChild("SearchEditBox"):SetText("")
  self.Search = ""
  self.Window:FindChild("SearchClearButton"):Show(false)
  self:RefreshSearch()
end

-- On the home page the search filters instances, inside an instance it filters the loot
function Browser:RefreshSearch()
  if self.Entry == nil then
    self:BuildTiles()
  elseif self.Tab == "loot" then
    self:BuildItemList(self.Boss)
  end
end

-- ---------------------------------------------------------------- wishlist, items, window

function Browser:OnWishlistCheck(handler, control)
  local Wishlist = Catalog:GetModule("Wishlist")
  Wishlist:Open()
end

function Browser:OnWishlistUncheck(handler, control)
  local Wishlist = Catalog:GetModule("Wishlist")
  Wishlist:Close()
end

function Browser:OnWishlistAdd(handler, control)
  local Wishlist = Catalog:GetModule("Wishlist")
  local item = control:GetParent():GetData()
  table.insert(Catalog.Options.Character.Wishlist, {
    ["Id"] = item:GetItemId(),
    ["Alert"] = true
  })
  if Wishlist.Window and Wishlist.Window:IsShown() then
    Wishlist:BuildItemList()
  end
end

function Browser:OnWishlistRemove(handler, control)
  local Wishlist = Catalog:GetModule("Wishlist")
  local item = control:GetParent():GetData()
  local id = item:GetItemId()
  for k = #Catalog.Options.Character.Wishlist, 1, -1 do
    if Catalog.Options.Character.Wishlist[k]["Id"] == id then
      table.remove(Catalog.Options.Character.Wishlist, k)
    end
  end
  if Wishlist.Window and Wishlist.Window:IsShown() then
    Wishlist:BuildItemList()
  end
end

function Browser:OnMouseButtonDown(handler, control, button)
  if button ~= GameLib.CodeEnumInputMouse.Right then
    return
  end
  local item = control:GetParent():GetData()
  if Apollo.IsControlKeyDown() then
    if item:GetHousingDecorInfoId() ~= nil and item:GetHousingDecorInfoId() ~= 0 then
      Event_FireGenericEvent("GenericEvent_LoadDecorPreview", item:GetHousingDecorInfoId())
    else
      -- "ShowItemInDressingRoom" only opens the item context menu; this opens the preview window
      Event_FireGenericEvent("GenericEvent_LoadItemPreview", item)
    end
  elseif Apollo.IsShiftKeyDown() then
    Event_FireGenericEvent("ItemLink", item)
  end
end

function Browser:OnToggleSettings(handler, control)
  local Settings = Catalog:GetModule("Settings")
  if control:IsChecked() then
    Settings:Open()
  else
    Settings:Close()
  end
end

function Browser:OnWindowMove(handler, control)
  local Settings = Catalog:GetModule("Settings")
  local left, top = self.Window:GetAnchorOffsets()
  Catalog.Options.Account.Position.X = left
  Catalog.Options.Account.Position.Y = top
  Settings:Position()
end

function Browser:OnGenerateTooltip(handler, control)
  local item = control:GetParent():GetData()
  local equipped = item:GetEquippedItemForItemType()
  local wndTooltip = Tooltip.GetItemTooltipForm(self, control, item, {
    bPrimary = true,
    bSelling = false,
    itemCompare = equipped
  })
  self:AddPrimeBlock(wndTooltip, self:GetPrimeText(item))
end
