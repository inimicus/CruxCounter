-- -----------------------------------------------------------------------------
-- Init.lua
-- -----------------------------------------------------------------------------

local CC     = CruxCounter
local EM     = EVENT_MANAGER

--- @type string Namespace for addon init event
local initNs = CC.Addon.name .. "_Init"

--- Unregister the addon
--- @see EVENT_ADD_ON_LOADED
--- @return nil
local function unregister()
    EM:UnregisterForEvent(initNs, EVENT_ADD_ON_LOADED)
end

--- Initialize the addon
--- @param addonName string Name of the addon loaded
--- @return nil
local function init(_, addonName)
    -- Skip addons that aren't this one
    if addonName ~= CC.Addon.name then return end

    CC.Language:Setup()
    CC.Settings:Setup()
    CC.Activation:RegisterForActivation()

    -- Ready to go
    unregister()
end

-- Make the magic happen
EM:RegisterForEvent(initNs, EVENT_ADD_ON_LOADED, init)
