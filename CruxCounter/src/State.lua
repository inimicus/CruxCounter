-- -----------------------------------------------------------------------------
-- State.lua
-- -----------------------------------------------------------------------------

local M      = {}
local CC     = CruxCounter
local logger = CC.Logger

--- @type integer Current number of Crux stacks
M.stacks    = 0

--- @type integer Maximum number of stacks
M.maxStacks = 3

--- @type boolean True when the player is in combat
M.inCombat  = false

--- @type boolean True when crux counter is active
M.enabled   = false

-- -----------------------------------------------------------------------------
-- Stacks State
-- -----------------------------------------------------------------------------

--- Set the number of stacks to the given value
--- @param count integer Number of stacks
--- @param playSound boolean? Optional: True to evaluate sound playback logic, false to force not playing a sound
--- @return nil
function M:SetStacks(count, playSound)
    -- Set default for not provided value
    if playSound == nil then playSound = true end

    local previousStacks = self.stacks
    self.stacks = count

    -- Do nothing if stack count hasn't changed
    if count == previousStacks then
        logger:Verbose("Crux Unchanged: %d -> %d", previousStacks, count)
        return
    end

    logger:Verbose("Updating Crux: %d -> %d", previousStacks, count)
    CruxCounter_Display:UpdateCount(count)

    local soundToPlay
    if count < previousStacks then
        logger:Verbose("Crux Lost: %d -> %d", previousStacks, count)
        soundToPlay = "cruxLost"
    elseif count > previousStacks and count < self.maxStacks then
        logger:Verbose("Crux Gained: %d -> %d", previousStacks, count)
        soundToPlay = "cruxGained"
    else
        logger:Verbose("Max Crux: %d -> %d", previousStacks, count)
        soundToPlay = "maxCrux"
    end

    if playSound then
        CC.UI:PlaySoundForType(soundToPlay)
    end
end

--- Reset stack count to zero
--- @return nil
function M:ClearStacks()
    self:SetStacks(0)
end

-- -----------------------------------------------------------------------------
-- Combat State
-- -----------------------------------------------------------------------------

--- Set the combat state
--- @param inCombat boolean
--- @return nil
function M:SetInCombat(inCombat)
    self.inCombat = inCombat
end

function M:Enable()
    logger:Verbose("Enable")
    if self.enabled then return end
    CC.Events:RegisterEvents()
    CruxCounter_Display:ApplySettings()
    self.enabled = true
end

function M:Disable()
    logger:Verbose("Disable")
    if not self.enabled then return end
    CC.Events:UnregisterEvents()
    CruxCounter_Display:RemoveSceneFragments()
    self.enabled = false
end

CC.State = M
