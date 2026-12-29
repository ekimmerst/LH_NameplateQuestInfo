-- Platynator bars reject anchors from frames without the restricted template.
local frames = {}
local bar = {restricted = true}
local rejectAll = false
CreateFrame = function(_, _, _, template)
    local frame = {template = template}
    function frame:RegisterEvent() end
    function frame:SetScript(name, callback) self[name] = callback end
    function frame:SetSize() end
    function frame:EnableMouse() end
    function frame:Hide() self.shown = false end
    function frame:Show() self.shown = true end
    function frame:SetShown(value) self.shown = value end
    function frame:ClearAllPoints() self.point = nil end
    function frame:SetPoint(...)
        local _, anchor = ...
        if rejectAll or (anchor.restricted and self.template ~= "DisableUntrustedLayoutScriptsTemplate") then
            error("Anchoring disallowed")
        end
        self.point = {...}
    end
    function frame:CreateTexture() return {SetAllPoints = function() end, SetAtlas = function() end} end
    function frame:CreateFontString()
        return {SetPoint = function() end, SetTextColor = function() end,
            SetJustifyH = function() end, SetText = function() end}
    end
    frames[#frames + 1] = frame
    return frame
end
wipe = function(t) for key in pairs(t) do t[key] = nil end end
UnitIsUnit = function() return false end
UnitIsPlayer = function() return false end
UnitIsDeadOrGhost = function() return false end
UnitCanAttack = function() return true end
C_QuestLog = {UnitIsRelatedToActiveQuest = function() return true end}
Enum = {TooltipDataLineType = {QuestObjective = 2}}
C_TooltipInfo = {GetUnit = function() return {lines = {{type = 2, leftText = "Objective: 0/5"}}} end}
bar.kind, bar.details, bar.IsShown = "bars", {kind = "health"}, function() return true end
local display = {unit = "nameplate1", widgets = {bar}}
local plate = {UnitFrame = {healthBar = {}}, GetChildren = function() return display end}
C_NamePlate = {GetNamePlates = function() return {} end, GetNamePlateForUnit = function() return plate end}
SlashCmdList = {}

assert(loadfile("LH_NameplateQuestInfo.lua"))("LH_NameplateQuestInfo")
local events = frames[1]
events.OnEvent(events, "NAME_PLATE_UNIT_ADDED", "nameplate1")
local icon = frames[2]
local progress = icon.progressFrame
assert(icon.shown and icon.point[2] == bar, "icon should anchor to the Platynator bar")
assert(progress.shown and progress.point[2] == bar, "progress should anchor to the Platynator bar")

rejectAll = true
events.OnEvent(events, "NAME_PLATE_UNIT_ADDED", "nameplate1")
assert(not icon.shown and not progress.shown, "unanchored overlays must be hidden")

rejectAll = false
Platynator = {}
local pending
C_Timer = {After = function(_, callback) pending = callback end}
events.OnEvent(events, "NAME_PLATE_UNIT_ADDED", "nameplate1")
assert(not icon.shown and not progress.shown, "wait for Platynator before drawing")
pending()
assert(icon.shown and progress.shown and icon.point[2] == bar, "draw on the next frame")

events.OnEvent(events, "NAME_PLATE_UNIT_ADDED", "nameplate1")
events.OnEvent(events, "NAME_PLATE_UNIT_REMOVED", "nameplate1")
pending()
assert(not icon.shown and not progress.shown, "a removed plate must stay empty")

print("Platynator anchor checks passed")
