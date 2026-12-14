local shown = {}
local function frame()
    local f = {}
    function f:RegisterEvent() end
    function f:SetScript(name, callback) self[name] = callback end
    function f:SetSize() end
    function f:EnableMouse() end
    function f:Hide() self.visible = false end
    function f:Show() self.visible = true end
    function f:SetShown(value) self.visible = value end
    function f:CreateTexture()
        return {SetAllPoints = function() end, SetAtlas = function() end}
    end
    function f:CreateFontString()
        return {
            SetPoint = function() end, SetTextColor = function() end,
            SetJustifyH = function() end, SetText = function(self, value) self.value = value end,
        }
    end
    function f:ClearAllPoints() end
    function f:SetPoint() end
    shown[#shown + 1] = f
    return f
end
CreateFrame = frame
wipe = function(t) for key in pairs(t) do t[key] = nil end end
UnitIsUnit = function() return false end
UnitIsPlayer = function() return false end
UnitIsDeadOrGhost = function() return false end
UnitCanAttack = function() return true end
local npcID = 938
UnitGUID = function() return "Creature-0-0-0-0-" .. npcID .. "-0000000000" end
GetItemInfo = function() return "Jungle Remedy" end
Enum = {TooltipDataLineType = {QuestTitle = 1, QuestObjective = 2}}
local objective = {text = "Jungle Remedy: 0/7", type = "item", finished = false,
    numFulfilled = 0, numRequired = 7}
local questIsActive = true
C_QuestLog = {
    GetNumQuestLogEntries = function() return questIsActive and 1 or 0 end,
    GetInfo = function() return {title = "Bad Medicine", questID = 204} end,
    GetQuestObjectives = function() return {objective} end,
    UnitIsRelatedToActiveQuest = function() return false end,
}
local tooltipText = "Jungle Remedy"
local tooltipTitle = "Bad Medicine"
local tooltipHave, tooltipNeed, tooltipCompleted
local tooltipHasObjective = true
C_TooltipInfo = {GetUnit = function()
    if not tooltipHasObjective then return {lines = {{type = 0, leftText = "Kurzen Medicine Man"}}} end
    return {lines = {{type = 1, leftText = tooltipTitle},
        {type = 2, leftText = tooltipText, numFulfilled = tooltipHave,
            numRequired = tooltipNeed, completed = tooltipCompleted}}}
end}
local plate = {UnitFrame = {healthBar = {}}}
function plate:GetChildren() return end
C_NamePlate = {
    GetNamePlates = function() return {} end,
    GetNamePlateForUnit = function() return plate end,
}
SLASH_LH_NAMEPLATEQUESTINFO1 = nil
SlashCmdList = {}
local chunk = assert(loadfile("LH_NameplateQuestInfo.lua"))
chunk("LH_NameplateQuestInfo")
local events = shown[1]
local function update()
    events.OnEvent(events, "QUEST_LOG_UPDATE")
    events.OnEvent(events, "NAME_PLATE_UNIT_ADDED", "nameplate1")
    return shown[2]
end
local icon = update()
assert(icon.visible == true, "unfinished item name should show the marker")
assert(icon.progressFrame and icon.progressFrame.text.value == "0/7",
    "item name should use the quest-log counter")
objective.finished, objective.numFulfilled = true, 7
icon = update()
assert(icon.visible == false, "finished item should hide the marker")
objective.finished, objective.numFulfilled = false, 0
tooltipText = "Jungle Remedy: 0/7"
icon = update()
assert(icon.visible == true, "existing tooltip counter should still work")
tooltipText = "Unrelated item"
icon = update()
assert(icon.visible == false, "an unmatched item should not show the marker")
tooltipTitle = "[34] Bad Medicine"
tooltipText = "Jungle Remedy"
tooltipHave, tooltipNeed, tooltipCompleted = 0, 7, false
icon = update()
assert(icon.visible == true, "structured tooltip progress should work without a title match")
assert(icon.progressFrame.text.value == "0/7", "structured progress should show the counter")
tooltipCompleted = true
icon = update()
assert(icon.visible == false, "completed structured objective should hide the marker")
tooltipHasObjective = false
tooltipCompleted = nil
npcID = 940
icon = update()
assert(icon.visible == true, "Medicine Man without tooltip objective should show the marker")
assert(icon.progressFrame.text.value == "0/7", "known drop should use active quest progress")
objective.finished, objective.numFulfilled = true, 7
icon = update()
assert(icon.visible == false, "completed known drop should hide the marker")
objective.finished, objective.numFulfilled = false, 0
npcID = 937
icon = update()
assert(icon.visible == false, "Kurzen Jungle Fighter should not inherit the drop marker")
questIsActive, npcID = false, 940
icon = update()
assert(icon.visible == false, "known drop should require the active quest")
print("quest objective checks passed")
