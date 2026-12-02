local Addon = {}
canaccessallvalues = function() return true end
GetLocale = function() return "frFR" end
Addon.RegisterNameTooltipComponent = function() end
local mappings = { [900001] = 10, [900002] = 20, [900003] = 30 }
local sources = { [10] = "Même nom", [20] = "Même nom", [30] = "Sans traduction" }
local targets = { [10] = "First faction", [20] = "Second faction" }
ForeverRosettaStoneDB = {
    GetNpcFactionID = function(_, id) return mappings[id] end,
    GetFactionName = function(_, id, locale) return locale == 'frFR' and sources[id] or targets[id] end,
}
assert(loadfile("ForeverRosettaStone/database/npc-tooltip-data.lua"))("ForeverRosettaStone", Addon)
assert(loadfile("ForeverRosettaStone/tooltips/components/npc-tooltip.lua"))("ForeverRosettaStone", Addon)
assert(Addon:TranslateNpcTooltipText("Même nom", "enUS", 900001) == "First faction")
assert(Addon:TranslateNpcTooltipText("Même nom", "enUS", 900002) == "Second faction")
assert(Addon:TranslateNpcTooltipText("Même nom", "enUS", 900004) == nil,
    "Do not infer an unknown NPC's faction from a matching name")
assert(Addon:TranslateNpcTooltipText("Même nom", "enUS") == nil)
assert(Addon:TranslateNpcTooltipText("Sans traduction", "enUS", 900003) == nil)
assert(Addon:TranslateNpcTooltipText("Faction changed at runtime", "enUS", 900001) == nil)
sources[10] = nil
assert(Addon:TranslateNpcTooltipText("Même nom", "enUS", 900001) == nil)
local catalogLabels = {
    UNIT_LEVEL_TEMPLATE = "Catalog level %d",
    UNIT_PLUS_LEVEL_TEMPLATE = "Catalog elite level %d",
    UNIT_LETHAL_LEVEL_TEMPLATE = "Catalog unknown level",
    ELITE = "Catalog elite",
    BOSS = "Catalog boss",
    PVP_ENABLED = "Catalog PvP",
}
ForeverRosettaStoneDB.GetGlobalStringByKey = function(_, key, locale)
    if locale == "xxXX" then return catalogLabels[key] end
end
assert(Addon:TranslateNpcTooltipText("Niveau 61 (Élite)", "xxXX") == "Catalog level 61 (Catalog elite)")
assert(Addon:TranslateNpcTooltipText("Niveau 61 (Boss)", "xxXX") == "Catalog level 61 (Catalog boss)")
assert(Addon:TranslateNpcTooltipText("Niveau ??", "xxXX") == "Catalog unknown level")
assert(Addon:TranslateNpcTooltipText("JcJ", "xxXX") == "Catalog PvP")
assert(Addon:TranslateNpcTooltipText("Cadavre de niveau 61", "xxXX") == nil)
assert(Addon:TranslateNpcTooltipText("Niveau 61", "yyYY") == nil)
print("PASS: visible faction names use the NPC-owned faction ID; unrelated and missing names remain native")
