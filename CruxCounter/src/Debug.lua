-- -----------------------------------------------------------------------------
-- Debug.lua
-- -----------------------------------------------------------------------------

local CC = CruxCounter

if LibDebugLogger then
    -- Use optional dependency LibDebugLogger
    CC.Logger = LibDebugLogger(CC.Addon.name)
else
    local dummyFunction = function(...) end
    local dummyLogger = setmetatable({}, { __index = function(_, _) return dummyFunction end })
    function dummyLogger:Create(...)
        return dummyLogger
    end
    CC.Logger = dummyLogger
end