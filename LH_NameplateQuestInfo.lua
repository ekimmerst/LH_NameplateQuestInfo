local addonName = ...
local Addon = {}
LH_NameplateQuestInfo = Addon
local events = CreateFrame("Frame")
local activePlates, icons = {}, {}
local elapsed = 0
local questObjectivesByTitle, databaseObjectivesByNPC, questObjectivesDirty = {}, {}, true
local distances = {
    iconDistance = {default = 6, max = 50},
    progressDistance = {default = 6, max = 50},
    iconTargetDistance = {default = 24, max = 80},
    progressTargetDistance = {default = 24, max = 80},
}
local function ClampDistance(key, value)
    local config = distances[key]
    return math.max(0, math.min(config.max, math.floor(value + 0.5)))
end
local function GetOptions()
    LH_NameplateQuestInfoDB = type(LH_NameplateQuestInfoDB) == "table" and LH_NameplateQuestInfoDB or {}
    for _, key in ipairs({"enabled", "showIcon", "showProgress"}) do
        if type(LH_NameplateQuestInfoDB[key]) ~= "boolean" then LH_NameplateQuestInfoDB[key] = true end
    end
    for key, config in pairs(distances) do
        local value = LH_NameplateQuestInfoDB[key]
        LH_NameplateQuestInfoDB[key] = type(value) == "number" and ClampDistance(key, value)
            or config.default
    end
    return LH_NameplateQuestInfoDB
end
function Addon:GetOption(key) return GetOptions()[key] end
local function IsSecret(value)
    return issecretvalue and issecretvalue(value)
end

local function ObjectiveLabel(text)
    if IsSecret(text) or type(text) ~= "string" then return nil end
    return text:gsub("%d+%s*/%s*%d+", ""):gsub(":%s*$", "")
        :gsub("^%s+", ""):gsub("%s+$", "")
end

local function QuestieDatabase()
    if type(GetLibQuestieDB) ~= "function" then return nil end
    local ok, db = pcall(GetLibQuestieDB, 6, "LH_NameplateQuestInfo")
    if ok and type(db) == "table" and type(db.Quest) == "table"
        and type(db.Item) == "table" and type(db.Npc) == "table" then return db end
end

local function DatabaseField(entity, id, key)
    if type(entity.Get) ~= "function" then return nil end
    local ok, value = pcall(entity.Get, id, key)
    if ok and not IsSecret(value) then return value end
end

local function AddDatabaseObjective(byNPC, npcID, objective)
    if type(npcID) ~= "number" or type(objective) ~= "table"
        or objective.finished or not objective.have or not objective.need
        or objective.have >= objective.need then return end
    local counter = objective.have .. "/" .. objective.need
    local entry = byNPC[npcID] or {counters = {}, seen = {}}
    byNPC[npcID] = entry
    if not entry.seen[counter] then
        entry.counters[#entry.counters + 1] = counter
        entry.seen[counter] = true
    end
end

local function CacheQuestObjectives()
    local byTitle, byNPC = {}, {}
    local db = QuestieDatabase()
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo
        and C_QuestLog.GetQuestObjectives then
        local count = C_QuestLog.GetNumQuestLogEntries()
        if IsSecret(count) or type(count) ~= "number" then return byTitle, byNPC end
        for index = 1, count do
            local info = C_QuestLog.GetInfo(index)
            if not IsSecret(info) and type(info) == "table"
                and not IsSecret(info.isHeader) and not info.isHeader
                and not IsSecret(info.title) and type(info.title) == "string"
                and not IsSecret(info.questID) and type(info.questID) == "number" then
                local objectives = C_QuestLog.GetQuestObjectives(info.questID)
                if not IsSecret(objectives) and type(objectives) == "table" then
                    local byLabel = byTitle[info.title] or {}
                    byTitle[info.title] = byLabel
                    for _, objective in ipairs(objectives) do
                        if not IsSecret(objective) and type(objective) == "table" then
                            local label = ObjectiveLabel(objective.text)
                            local kind = objective.type
                            if label and label ~= "" and not IsSecret(kind) and type(kind) == "string" then
                                -- A shared label cannot identify one objective's progress.
                                if byLabel[label] then
                                    byLabel[label] = false
                                elseif byLabel[label] == nil then
                                    local finished = objective.finished
                                    local have, need = objective.numFulfilled, objective.numRequired
                                    byLabel[label] = {
                                        kind = kind,
                                        finished = not IsSecret(finished) and finished == true,
                                        have = not IsSecret(have) and type(have) == "number" and have or nil,
                                        need = not IsSecret(need) and type(need) == "number" and need or nil,
                                    }
                                end
                            end
                        end
                    end
                    if db then
                        local questObjectives = DatabaseField(db.Quest, info.questID, "objectives")
                        local creatureObjectives = type(questObjectives) == "table" and questObjectives[1]
                        if type(creatureObjectives) == "table" then
                            for _, creatureObjective in ipairs(creatureObjectives) do
                                local npcID = type(creatureObjective) == "table" and creatureObjective[1]
                                if type(npcID) == "number" then
                                    local npcName = DatabaseField(db.Npc, npcID, "name")
                                    if type(npcName) == "string" then
                                        for label, logObjective in pairs(byLabel) do
                                            if type(label) == "string" and (label == npcName
                                                or label:sub(1, #npcName + 1) == npcName .. " ")
                                                and type(logObjective) == "table"
                                                and logObjective.kind == "monster" then
                                                AddDatabaseObjective(byNPC, npcID, logObjective)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        local itemObjectives = type(questObjectives) == "table" and questObjectives[3]
                        if type(itemObjectives) == "table" then
                            for _, itemObjective in ipairs(itemObjectives) do
                                local itemID = type(itemObjective) == "table" and itemObjective[1]
                                if type(itemID) == "number" then
                                    local itemName = DatabaseField(db.Item, itemID, "name")
                                    local logObjective = type(itemName) == "string" and byLabel[itemName]
                                    if type(logObjective) == "table" and logObjective.kind == "item"
                                        and not logObjective.finished and logObjective.have and logObjective.need
                                        and logObjective.have < logObjective.need then
                                        local droppers = DatabaseField(db.Item, itemID, "npcDrops")
                                        if type(droppers) == "table" then
                                            for _, npcID in ipairs(droppers) do
                                                AddDatabaseObjective(byNPC, npcID, logObjective)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return byTitle, byNPC
end

local function GetQuestObjectivesByTitle()
    if questObjectivesDirty then
        local ok, byTitle, byNPC = pcall(CacheQuestObjectives)
        questObjectivesByTitle = ok and byTitle or {}
        databaseObjectivesByNPC = ok and byNPC or {}
        questObjectivesDirty = false
    end
    return questObjectivesByTitle
end

local function DatabaseQuestObjective(unit)
    if not UnitGUID then return nil end
    local ok, guid = pcall(UnitGUID, unit)
    if not ok or IsSecret(guid) or type(guid) ~= "string" then return nil end
    local npcID = tonumber(guid:match("^Creature%-.-%-(%d+)%-[^%-]+$"))
    GetQuestObjectivesByTitle()
    local entry = databaseObjectivesByNPC[npcID]
    if entry then return true, table.concat(entry.counters, "\n") end
end

-- Inspect structured objective lines, without English-only kill/loot keywords.
-- nil means unavailable or restricted data; false means no unfinished objective.
-- The third return value identifies a friendly NPC's single-step interaction.
local function TooltipQuestObjective(unit)
    if not (C_TooltipInfo and C_TooltipInfo.GetUnit and Enum
        and Enum.TooltipDataLineType and Enum.TooltipDataLineType.QuestObjective) then
        return nil
    end
    local data = C_TooltipInfo.GetUnit(unit)
    if IsSecret(data) or type(data) ~= "table" then return nil end
    if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(data) end
    if IsSecret(data.lines) or type(data.lines) ~= "table" then return nil end
    local restricted, foundObjective = false, false
    local counters, seen = {}, {}
    local title, onlyConversation = nil, true
    local unfinishedCount, singleZeroOfOne = 0, false
    local byTitle = GetQuestObjectivesByTitle()
    for _, line in ipairs(data.lines) do
        if IsSecret(line) or type(line) ~= "table" then return nil end
        if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(line) end
        if IsSecret(line.type) then
            restricted = true
        elseif Enum.TooltipDataLineType.QuestTitle
            and line.type == Enum.TooltipDataLineType.QuestTitle then
            title = not IsSecret(line.leftText) and line.leftText or nil
        elseif line.type == Enum.TooltipDataLineType.QuestObjective then
            foundObjective = true
            local text = line.leftText
            if IsSecret(text) or type(text) ~= "string"
                or not text:match("%d+%s*/%s*%d+") then
                local rightText = line.rightText
                if not IsSecret(rightText) and type(rightText) == "string"
                    and rightText:match("%d+%s*/%s*%d+") then
                    text = rightText
                end
            end
            if IsSecret(text) then
                restricted = true
            elseif type(text) == "string" then
                -- The counter can precede or follow a localized objective label.
                local have, need = text:match("(%d+)%s*/%s*(%d+)")
                local label = ObjectiveLabel(text)
                local logObjective = title and byTitle[title] and byTitle[title][label]
                local kind = type(logObjective) == "table" and logObjective.kind
                local structuredHave, structuredNeed = line.numFulfilled, line.numRequired
                local completed = line.completed
                if not have and not IsSecret(structuredHave) and not IsSecret(structuredNeed)
                    and type(structuredHave) == "number" and type(structuredNeed) == "number" then
                    have, need = structuredHave, structuredNeed
                end
                if have and need then
                    if (IsSecret(completed) or completed ~= true)
                        and tonumber(have) < tonumber(need) then
                        unfinishedCount = unfinishedCount + 1
                        singleZeroOfOne = tonumber(have) == 0 and tonumber(need) == 1
                        if kind ~= "event" and kind ~= "log" then onlyConversation = false end
                        local counter = tostring(have) .. "/" .. tostring(need)
                        if not seen[counter] then
                            counters[#counters + 1] = counter
                            seen[counter] = true
                        end
                    end
                elseif type(logObjective) == "table" and not logObjective.finished
                    and logObjective.have and logObjective.need
                    and logObjective.have < logObjective.need then
                    -- Some loot targets show only the item name in their tooltip.
                    -- Get the missing counter from the matching active quest objective.
                    local current, required = logObjective.have, logObjective.need
                    unfinishedCount = unfinishedCount + 1
                    singleZeroOfOne = current == 0 and required == 1
                    if kind ~= "event" and kind ~= "log" then onlyConversation = false end
                    local counter = current .. "/" .. required
                    if not seen[counter] then
                        counters[#counters + 1] = counter
                        seen[counter] = true
                    end
                elseif type(logObjective) ~= "table" then
                    -- Without a unique quest-log match, the objective is unknown.
                    restricted = true
                end
            else
                restricted = true
            end
        end
    end
    if #counters > 0 then
        -- Forever can classify a conversation as a monster objective. A lone
        -- 0/1 step on a non-attackable NPC needs no second marker or counter.
        return true, table.concat(counters, "\n"),
            (onlyConversation or (unfinishedCount == 1 and singleZeroOfOne)) and not restricted
    end
    if restricted or not foundObjective then return nil end
    return false
end

local function QuestRelation(unit)
    if C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest then
        local ok, related = pcall(C_QuestLog.UnitIsRelatedToActiveQuest, unit)
        if ok then return related end
    end
end

local function HideOverlay(icon)
    icon:Hide()
    if icon.progressFrame then icon.progressFrame:Hide() end
end

-- Platynator draws and scales its own health bar above Blizzard's hidden bar.
local function GetHealthAnchor(plate, unit)
    local children = {plate:GetChildren()}
    for _, display in ipairs(children) do
        if display.unit == unit and type(display.widgets) == "table" then
            for _, widget in ipairs(display.widgets) do
                if widget.kind == "bars" and widget.details
                    and widget.details.kind == "health" and widget:IsShown() then
                    return widget
                end
            end
        end
    end
end

-- Platynator's bars only accept anchors from frames that disable untrusted
-- layout scripts. Clients without that template use a plain frame.
local function NewOverlay(plate)
    local ok, frame = pcall(CreateFrame, "Frame", nil, plate, "DisableUntrustedLayoutScriptsTemplate")
    return ok and frame or CreateFrame("Frame", nil, plate)
end

-- A frame left without an anchor keeps being drawn at its old screen position,
-- so always end up anchored or hidden.
local function PlaceOverlay(frame, plate, unit, point, relativePoint, offset)
    local unitFrame = plate.UnitFrame
    local blizzard = unitFrame and (unitFrame.healthBar or unitFrame.HealthBar
        or unitFrame.HealthBarsContainer) or plate
    for _, anchor in ipairs({GetHealthAnchor(plate, unit) or blizzard, blizzard}) do
        frame:ClearAllPoints()
        if pcall(frame.SetPoint, frame, point, anchor, relativePoint, offset, 0) then return true end
    end
    frame:Hide()
    return false
end

-- Keep text independent: a text/layout failure must never suppress the icon.
local function UpdateProgress(icon, plate, unit, text, targeted, options)
    if not text or text == "" then return end
    local frame = icon.progressFrame
    if not frame then
        frame = NewOverlay(plate)
        frame:Hide()
        icon.progressFrame = frame
        frame:SetSize(100, 20)
        frame:EnableMouse(false)
    end
    if not frame.text then
        local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("LEFT", frame, "LEFT", 0, 0)
        label:SetTextColor(1, 0.82, 0)
        label:SetJustifyH("LEFT")
        frame.text = label
    end
    if not PlaceOverlay(frame, plate, unit, "LEFT", "RIGHT",
        targeted and options.progressTargetDistance or options.progressDistance) then return end
    frame.text:SetText(text)
    frame:Show()
end

local function GetIcon(plate, unit, targeted, options)
    local icon = icons[plate]
    if not icon then
        -- Own unprotected overlay; never change Blizzard's nameplate visibility.
        icon = NewOverlay(plate)
        icon:SetSize(20, 20)
        icon:EnableMouse(false)
        local texture = icon:CreateTexture(nil, "OVERLAY")
        texture:SetAllPoints()
        texture:SetAtlas("QuestNormal")
        icon:Hide()
        icons[plate] = icon
    end
    local placed = PlaceOverlay(icon, plate, unit, "RIGHT", "LEFT",
        -(targeted and options.iconTargetDistance or options.iconDistance))
    return icon, placed
end

local function UpdatePlate(unit, plate)
    local options = GetOptions()
    if not options.enabled then return end
    local targetOK, isTarget = pcall(UnitIsUnit, unit, "target")
    local targeted = targetOK and not IsSecret(isTarget) and isTarget == true
    local icon, placed = GetIcon(plate, unit, targeted, options)
    HideOverlay(icon)
    if not placed then return end
    if not options.showIcon and not options.showProgress then return end
    local ok, isPlayer = pcall(UnitIsPlayer, unit)
    if not ok or IsSecret(isPlayer) or isPlayer then return end
    local deadOK, dead = pcall(UnitIsDeadOrGhost, unit)
    if deadOK and not IsSecret(dead) and dead then return end

    local related = QuestRelation(unit)
    local tooltipOK, objective, progress, onlyConversation = pcall(TooltipQuestObjective, unit)
    if not tooltipOK or objective ~= true then
        local databaseOK, databaseObjective, databaseProgress = pcall(DatabaseQuestObjective, unit)
        if databaseOK and databaseObjective then
            tooltipOK, objective, progress, onlyConversation = true, true, databaseProgress, false
        end
    end
    if tooltipOK and objective == true and onlyConversation then
        local attackOK, attackable = pcall(UnitCanAttack, "player", unit)
        if attackOK and not IsSecret(attackable) and attackable == false then return end
    end
    -- A turn-in NPC is related to an active quest too. Without an unfinished
    -- objective, do not put our yellow objective marker beside its quest mark.
    if objective ~= true then
        local attackOK, attackable = pcall(UnitCanAttack, "player", unit)
        if attackOK and not IsSecret(attackable) and attackable == false then return end
    end
    if not IsSecret(related) and related == false then
        -- Attackable NPCs can have objective counters despite a false relation.
        -- Require explicit unfinished tooltip evidence before overriding it.
        if not tooltipOK or objective ~= true then return end
        local attackOK, attackable = pcall(UnitCanAttack, "player", unit)
        if not attackOK or IsSecret(attackable) or attackable ~= true then return end
    end
    if tooltipOK and objective ~= nil then
        icon:SetShown(options.showIcon and objective)
        if objective and options.showProgress then
            if not pcall(UpdateProgress, icon, plate, unit, progress, targeted, options) and icon.progressFrame then
                icon.progressFrame:Hide()
            end
        end
    elseif IsSecret(related) then
        -- A secret boolean may only be passed to the engine, never inspected.
        if options.showIcon and not pcall(icon.SetShown, icon, related) then icon:Hide() end
    else
        icon:SetShown(options.showIcon and related == true)
    end
end

local function UpdateAll()
    for unit, plate in pairs(activePlates) do UpdatePlate(unit, plate) end
end

local function DiscoverPlates()
    for _, icon in pairs(icons) do HideOverlay(icon) end
    wipe(activePlates)
    if not Addon:GetOption("enabled") then return end
    if C_NamePlate and C_NamePlate.GetNamePlates then
        for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
            local unit = plate.namePlateUnitToken
            if not IsSecret(unit) and type(unit) == "string" then activePlates[unit] = plate end
        end
    end
    -- Some client/layout combinations omit namePlateUnitToken on plate frames.
    -- Resolve the engine's unit tokens directly when discovering existing plates.
    if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
        for i = 1, 40 do
            local unit = "nameplate" .. i
            local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
            if ok and plate then activePlates[unit] = plate end
        end
    end
    UpdateAll()
end

function Addon:SetOption(key, value)
    if distances[key] then
        if type(value) ~= "number" then return end
        GetOptions()[key] = ClampDistance(key, value)
    elseif key == "enabled" or key == "showIcon" or key == "showProgress" then
        GetOptions()[key] = value == true
    else
        return
    end
    if key == "enabled" and value == true then questObjectivesDirty = true end
    elapsed = 0
    DiscoverPlates()
    if self.RefreshSettings then self:RefreshSettings() end
end

for _, event in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD",
    "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "QUEST_LOG_UPDATE",
    "UNIT_QUEST_LOG_CHANGED", "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }) do
    events:RegisterEvent(event)
end

events:SetScript("OnEvent", function(_, event, unit)
    if event == "ADDON_LOADED" then
        if unit == addonName then GetOptions(); DiscoverPlates() end
        return
    end
    if not Addon:GetOption("enabled") then return end
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        questObjectivesDirty = true
        DiscoverPlates()
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        local plate = C_NamePlate and C_NamePlate.GetNamePlateForUnit(unit)
        if plate then
            -- Clear a recycled plate's old marker before evaluating its new mob.
            if icons[plate] then HideOverlay(icons[plate]) end
            activePlates[unit] = plate
            if Platynator and C_Timer then
                -- Platynator may build its bar after this handler; drawing now
                -- would briefly use Blizzard's narrower hidden bar.
                C_Timer.After(0, function()
                    if activePlates[unit] == plate then UpdatePlate(unit, plate) end
                end)
            else
                UpdatePlate(unit, plate)
            end
        end
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        local plate = activePlates[unit]
        if plate and icons[plate] then HideOverlay(icons[plate]) end
        activePlates[unit] = nil
    elseif event ~= "UNIT_QUEST_LOG_CHANGED" or unit == "player" then
        if event == "QUEST_LOG_UPDATE" or event == "UNIT_QUEST_LOG_CHANGED" then
            questObjectivesDirty = true
        end
        UpdateAll()
    end
end)

-- Retry delayed tooltip data and keep anchors current when plate layouts change.
-- Only visible tracked plates are inspected.
events:SetScript("OnUpdate", function(_, delta)
    if not Addon:GetOption("enabled") or not next(activePlates) then
        elapsed = 0
        return
    end
    elapsed = elapsed + delta
    if elapsed >= 0.5 then
        elapsed = 0
        UpdateAll()
    end
end)

SLASH_LH_NAMEPLATEQUESTINFO1 = "/lh_nameplatequestinfo"
local function DebugTarget()
    local function Safe(value)
        if IsSecret(value) then return "<secret>" end
        if value == nil then return "nil" end
        return tostring(value)
    end
    local function Inspect(unit)
        local related = QuestRelation(unit)
        print("LH_NameplateQuestInfo debug:", unit, "related=" .. Safe(related))
        if not (C_TooltipInfo and C_TooltipInfo.GetUnit) then return end
        local data = C_TooltipInfo.GetUnit(unit)
        if IsSecret(data) or type(data) ~= "table" then
            print("  tooltip=" .. Safe(data))
            return
        end
        if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(data) end
        if IsSecret(data.lines) or type(data.lines) ~= "table" then
            print("  lines=" .. Safe(data.lines))
            return
        end
        print("  lines=" .. #data.lines)
        for index, line in ipairs(data.lines) do
            if index > 20 then break end
            if not IsSecret(line) and type(line) == "table" then
                if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(line) end
                print("  " .. index, "type=" .. Safe(line.type),
                    "left=" .. Safe(line.leftText), "right=" .. Safe(line.rightText),
                    "have=" .. Safe(line.numFulfilled), "need=" .. Safe(line.numRequired),
                    "done=" .. Safe(line.completed))
            end
        end
    end
    local ok, err = pcall(Inspect, "target")
    if not ok then print("LH_NameplateQuestInfo debug error:", err) end
    for unit in pairs(activePlates) do
        local sameOK, same = pcall(UnitIsUnit, unit, "target")
        if sameOK and not IsSecret(same) and same then
            ok, err = pcall(Inspect, unit)
            if not ok then print("LH_NameplateQuestInfo debug error:", err) end
            break
        end
    end
end
SlashCmdList.LH_NAMEPLATEQUESTINFO = function(message)
    local command = (message or ""):lower():match("^%s*(.-)%s*$")
    if command == "on" or command == "off" then
        Addon:SetOption("enabled", command == "on")
        print(Addon:GetOption("enabled") and "LH_NameplateQuestInfo: Enabled." or "LH_NameplateQuestInfo: Disabled.")
    elseif command == "debug" then
        DebugTarget()
    elseif command == "" and Addon.category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(Addon.category:GetID())
    elseif command == "" then
        print("LH_NameplateQuestInfo: /lh_nameplatequestinfo on | off. Install and load LH Tweaks for settings.")
    else
        print("LH_NameplateQuestInfo: /lh_nameplatequestinfo on | off. Use /lh_nameplatequestinfo to open settings.")
    end
end
