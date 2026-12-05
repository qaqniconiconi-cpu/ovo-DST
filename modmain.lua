local G = GLOBAL
G.setmetatable(env, { __index = function(_, key) return G.rawget(G, key) end })

-- Keep the configuration name in sync with modinfo.lua.
if GetModConfigData("UNLOCK_WARDROBE") == false then return end
if env._allskins_initialized then return end
env._allskins_initialized = true

Assets = {}
PrefabFiles = { "allskins_skins" }

local DEFAULT_PREFIX = "yoco_"
function string:start_with_that_prefix()
    return self:sub(1, #DEFAULT_PREFIX) == DEFAULT_PREFIX
end
function string:trip_that_prefix()
    return self:sub(#DEFAULT_PREFIX + 1)
end

-- Definitions and files both use yoco_, including build.bin inside each ZIP.
modimport("scripts/allskins/permissions.lua")
modimport("skinloader/skinloader.lua")
_ModdedCurios = require("allskins/clothing")
initializeModMain()
modimport("scripts/allskins/choices.lua")
