-- Texte (English); werden über Catalog:RegisterStrings abgelegt und von Catalog:ApplyLanguage geladen.
local Catalog = Apollo.GetPackage("Gemini:Addon-1.1").tPackage:GetAddon("Catalog")

Catalog:RegisterStrings("enUS", {
  ["lock"] = "Lock window",
  ["showHidden"] = "Show hidden",
  ["wishlist"] = "Wishlist",
  ["addWishlist"] = "Add to wishlist",
  ["dropWishlist"] = "Wishlist item dropped!",
  ["alertWishlist"] = "Click to toggle alert",
  ["home"] = "Home",
  ["sort"] = "Sort",
  ["sortLevel"] = "Level",
  ["sortName"] = "Name",
  ["overview"] = "Overview",
  ["loot"] = "Loot",
  ["map"] = "Map",
  ["allTypes"] = "All item types",
  ["level"] = "Level",
  ["bosses"] = "bosses",
  ["pickBoss"] = "Pick a boss on the left to see its loot.",
  ["noLoot"] = "No loot data for this boss yet.",
  ["noMap"] = "No map available for this instance.",
  ["noResults"] = "Nothing found.",
  ["primeLevel"] = "Prime item level: %d",
  ["primeStats"] = "At item level %d (computed, may differ by 1-2):",
  ["noData"] = "No bosses or loot data for this instance yet.",
  ["language"] = "Language",
  ["langAuto"] = "Auto",
  ["langTip"] = "Addon language: Auto (game client), Deutsch, English or Français.",
})

-- Standardsprache bei GeminiLocale anmelden (legt die Tabelle an; Inhalt füllt ApplyLanguage)
Apollo.GetPackage("Gemini:Locale-1.0").tPackage:NewLocale("Catalog", "enUS", true)
