-- -----------------------------------------------------------------------------
-- Activation.lua
-- -----------------------------------------------------------------------------

local CC     = CruxCounter
local EM     = EVENT_MANAGER
local logger = CC.Logger

--- @class Activation
local M      = {}

local CLASS_ARCANIST = 117
local maybeActivateCallId = nil

--- Is the player's current class an Arcanist or do they have Arcanist skill lines?
--- @return boolean
local function isCruxUser()
    local playerClassId = GetUnitClassId("player")
    if playerClassId == CLASS_ARCANIST then
        logger:Verbose("isCruxUser: Arcanist")
        return true
    end

    -- Check for subclassed character with Arcanist skill lines
    local numActiveClassSkillLines = SKILLS_DATA_MANAGER:GetNumActiveClassSkillLines()
    for index = 1, numActiveClassSkillLines do
        local skillLine = SKILLS_DATA_MANAGER:GetActiveClassSkillLine(index)
        if skillLine:GetClassId() == CLASS_ARCANIST then
            logger:Verbose("isCruxUser: Subclassed")
            return true
        end
    end

    logger:Verbose("isCruxUser: No")
    return false
end

local function maybeActivate()
    logger:Verbose("maybeActivate()")

    if not isCruxUser() then
        logger:Info("Player is not a crux user -> Hiding")
        CC.State:Disable()
    else
        logger:Info("Player is a crux user -> Showing")
        CC.State:Enable()
    end
end

--- Delayed check for character skill lines
local function maybeActivateLater()
    if maybeActivateCallId ~= nil then
        logger:Verbose("Canceling existing call to maybeActivate()")
        zo_removeCallLater(maybeActivateCallId)
        maybeActivateCallId = nil
    end

    maybeActivateCallId = zo_callLater(function()
        maybeActivateCallId = nil
        maybeActivate()
    end, 100);
end

local function onPlayerActivated()
    maybeActivate()
end

local function onSkillLineAdded(eventId, skillType, skillLineIndex, advised)
    logger:Debug("skillLineAdded - skillType: %d, skillLineIndex: %d, advised: %s", skillType, skillLineIndex, tostring(advised))
    maybeActivateLater()
end

function M:RegisterForActivation()
    EM:RegisterForEvent(CC.Addon.name .. "_PlayerActivated", EVENT_PLAYER_ACTIVATED, onPlayerActivated)
    EM:RegisterForEvent(CC.Addon.name .. "_SkillLineAdded", EVENT_SKILL_LINE_ADDED, onSkillLineAdded)
end

CC.Activation = M