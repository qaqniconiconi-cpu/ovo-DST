local _env = env
local _G = GLOBAL
_G.setfenv(1, _G)

--setmetatable(STRINGS.NAMES, {
--    __index = function()
--        return ""
--    end
--})
local function Proxy(name)
    local _fn = rawget(_G, name)
    local proxy = function(item, ...)
        if type(item) == "string" and item:start_with_that_prefix() then
            item = item:trip_that_prefix()
        end
        return _fn(item, ...)
    end
    rawset(_G, name, proxy)
end
Proxy("GetColorForItem")
Proxy("GetSkinDescription")
Proxy("GetSkinName")
Proxy("GetSkinInvIconName")
Proxy("GetModifiedRarityStringForItem")
local inv_replica = require("components/inventoryitem_replica")
local _SetImage = inv_replica.SetImage
function inv_replica.SetImage(self, item)
    if type(item) == "string" and item:start_with_that_prefix() then
        item = item:trip_that_prefix()
    end
    _SetImage(self, item)
end

if _G.TheNet:GetIsClient() then
    require("characterutil")
    local _SetSkinnedOvalPortraitTexture = SetSkinnedOvalPortraitTexture
    function SetSkinnedOvalPortraitTexture(image_widget, character, skin)
        if type(skin) == "string" and skin:start_with_that_prefix() then
            skin = skin:trip_that_prefix()
        end
        return _SetSkinnedOvalPortraitTexture(image_widget, character, skin)
    end
end
local function RegisterNoneSkin(skin_id, base_prefab)
    if not PREFAB_SKINS[base_prefab] then PREFAB_SKINS[base_prefab] = {} end
    if not PREFAB_SKINS_IDS[base_prefab] then PREFAB_SKINS_IDS[base_prefab] = {} end
    if not PREFAB_SKINS_IDS[base_prefab][skin_id] then
        local key = #PREFAB_SKINS[base_prefab] + 1
        PREFAB_SKINS[base_prefab][key] = skin_id
        PREFAB_SKINS_IDS[base_prefab][skin_id] = key
    end
end
--=================================


local VIGNETTE_ASSETS = {}
--=================================
local SKINS = {}
_env.IsAddedSkin = function(skin_id)
    return SKINS[skin_id] ~= nil
end

-- Append in definition order on every peer. Account ownership must not change
-- PREFAB_SKINS indices: those indices are used by the network skin protocol.
local function registerSkin(skin_id, data)
    if data.base_prefab then RegisterNoneSkin(skin_id, data.base_prefab) end
    SKINS[skin_id] = true
end

local SKIN_AFFINITY_INFO = require("skin_affinity_info")

--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
local function is_type_loading(data)
    return data.type == "loading"
end

local function is_type_feet(data)
    return data.type == "body" or data.type == "hand" or data.type == "legs" or
            data.type == "feet"
end
function is_type_emoji(data)
    return data.type == "emoji"
end

local function register_string(tbl, skin)
    if STRINGS[tbl][skin] == nil then
        local skinname = skin:start_with_that_prefix() and skin:trip_that_prefix() or skin
        STRINGS[tbl][skin] = STRINGS[tbl][skinname]
            or (tbl == "SKIN_NAMES" and skinname or "")
    end
end

local function wrap_default_string(skin_id, data)
    if data.type == "base" or is_type_feet(data) then
        local affinity = data.affinity ~= nil and data.affinity or data.base_prefab or ""
        if affinity then
            if not SKIN_AFFINITY_INFO[affinity] then SKIN_AFFINITY_INFO[affinity] = {} end
            table.insert(SKIN_AFFINITY_INFO[affinity], skin_id)
        end
        register_string("SKIN_QUOTES", skin_id)
    end
    register_string("SKIN_NAMES", skin_id)
    register_string("SKIN_DESCRIPTIONS", skin_id)
end

local function wrap_skin_data(skin_id, data)
    if data.skin_tags == nil then data.skin_tags = {} end

    if is_type_feet(data) then
        if not table.contains(data.skin_tags, "CLOTHING") then
            table.insert(data.skin_tags, "CLOTHING")
        end
        if not table.contains(data.skin_tags, "CLOTHING_" .. string.upper(data.type)) then
            table.insert(data.skin_tags, "CLOTHING_" .. string.upper(data.type))
        end
    elseif is_type_loading(data) and not table.contains(data.skin_tags, "LOADING") then
        table.insert(data.skin_tags, "LOADING")
    elseif is_type_emoji(data) and not table.contains(data.skin_tags, "EMOJI") then
        table.insert(data.skin_tags, "EMOJI")
    end
    data.skip_item_gen = true
    data.skip_giftable_gen = true
    return skin_id, data
end

local function registerClothing(skin_id, data)
    local clothing = {}
    for key, value in pairs(data) do clothing[key] = value end
    clothing.rarity_modifier = "Modded"
    CLOTHING[skin_id] = clothing
end

local function registerMiscItems(skin_id, data)
    MISC_ITEMS[skin_id] = {
        type = "loading",
        skin_tags = data.skin_tags,
        rarity = data.rarity,
        rarity_modifier = "Modded",
        release_group = data.release_group or 999,
    }
    local itemstate = Profile:GetCustomizationItemState(GetTypeForItem(skin_id), skin_id)
    if itemstate == nil then
        Profile:SetCustomizationItemState(GetTypeForItem(skin_id), skin_id, true)
    end
end

local function registerMiscOrEmoji(skin_id, data)
    SafeSkins[skin_id] = true
    MISC_ITEMS[skin_id] = {
        type = "emoji",
        skin_tags = data.skin_tags,
        rarity = data.rarity,
        rarity_modifier = "Modded",
        release_group = data.release_group or 999,
    }
    EMOJI_ITEMS[skin_id] = {
        rarity = data.rarity,
        rarity_modifier = "Modded",
        input_name = data.input_name or "UNKNOWN",
        type = "emoji",
        skin_tags = data.skin_tags,
        data =
        {
            item_type = skin_id,
            requires_validation = true,
            utf8_str = data.utf8_str,
        },
        release_group = data.release_group or 999,
    }
end

--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
function _env.initializeModMain()
    local ModdedCurios = _env._ModdedCurios

    for skin_id, data in pairs(ModdedCurios) do
        skin_id, data = wrap_skin_data(skin_id, data)
        ModdedCurios[skin_id] = data
        wrap_default_string(skin_id, data)
        registerSkin(skin_id, data)

        for _, asset in pairs(data.assets or {}) do
            table.insert(_env.Assets, asset)
            if is_type_loading(data) and (asset.type == "IMAGE" or asset.type == "ATLAS") then
                table.insert(VIGNETTE_ASSETS, asset)
            end
        end

        if skin_id then
            if is_type_feet(data) then
                registerClothing(skin_id, data)
            elseif is_type_loading(data) then
                registerMiscItems(skin_id, data)
            elseif is_type_emoji(data) then
                registerMiscOrEmoji(skin_id, data)
            end
        end
    end
end

local _CreatePrefabSkin = CreatePrefabSkin
CreatePrefabSkin = function(skin_id, data)
    if skin_id and skin_id:start_with_that_prefix() and skin_id:sub(#skin_id - 4, #skin_id) ~= "_none" then
        skin_id, data = wrap_skin_data(skin_id, data)
        wrap_default_string(skin_id, data)
        registerSkin(skin_id, data)
        if data.type ~= "base" then
            local clear_fn = rawget(_G, data.base_prefab .. "_" .. "clear" .. "_fn")
            if not clear_fn then
                rawset(_G, data.base_prefab .. "_" .. "clear" .. "_fn",
                        function(_inst) basic_clear_fn(_inst, _inst.prefab) end)
            end

            if (data.init_fn) then
                rawset(_G, skin_id .. "_" .. "init" .. "_fn", data.init_fn)
            end
        end
    elseif skin_id and skin_id:start_with_that_prefix() and skin_id:sub(#skin_id - 4, #skin_id) == "_none" then
        RegisterNoneSkin(skin_id, data.base_prefab)
    end
    return _CreatePrefabSkin(skin_id, data)
end
--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
local ProxySet = { rep = {}, pst = {} }
local function fns_call(name, fn, pst)
    local _fn = InventoryProxy[name]
    local replace = function() end
    if pst then
        replace = function(self, ...)
            local args = { _fn(self, ...) }
            local out = { fn(unpack(args)) }
            if next(out) then
                return unpack(out)
            end
            return unpack(args)
        end
    else
        replace = function(self, ...)
            local out = { fn(...) }
            if next(out) then
                return unpack(out)
            end
            return _fn(self, ...)
        end
    end
    InventoryProxy[name] = replace
end
local function checkClientOwnedSkins(skin_id, user_id)
    if _env.IsAddedSkin(skin_id) then
        return _env.CanUseYocoSkins(user_id)
    end
end
ProxySet.rep.CheckOwnership = function(skin_id, user_id)
    -- Return false explicitly for guests; "allowed and true or nil" would
    -- fall through to other hooks and could grant a denied skin.
    if _env.IsAddedSkin(skin_id) then return checkClientOwnedSkins(skin_id) end
end
ProxySet.rep.CheckClientOwnership = function(user_id, skin_id)
    if _env.IsAddedSkin(skin_id) then
        -- This is a request for a specific user, never a local inventory query.
        if type(user_id) ~= "string" or user_id == "" then return false end
        return checkClientOwnedSkins(skin_id, user_id)
    end
end
ProxySet.rep.CheckOwnershipGetLatest = function(skin_id)
    if _env.IsAddedSkin(skin_id) then
        return checkClientOwnedSkins(skin_id), 0
    end
end
ProxySet.rep.GetOwnedItemCount = function(skin_id)
    if _env.IsAddedSkin(skin_id) then return checkClientOwnedSkins(skin_id) and 1 or 0 end
end
ProxySet.pst.GetFullInventory = function(inv, ...)
    if type(inv) ~= "table" then return inv end
    local seen, result = {}, {}
    local allowed = _env.CanUseYocoSkins()
    -- Do not modify the native inventory cache. Remove synthetic entries from
    -- a previous query too, so losing admin status cannot leave them selectable.
    for _, item in ipairs(inv) do
        if allowed or not _env.IsAddedSkin(item.item_type) then
            result[#result + 1] = item
            seen[item.item_type] = true
        end
    end
    if allowed then
        for skin, _ in pairs(SKINS) do
            if not seen[skin] then
                table.insert(result, {
                    item_type = skin,
                    item_id = "0",
                    modified_time = -2147483647
                })
            end
        end
    end
    return result
end
local _SetItemOpened = InventoryProxy.SetItemOpened
InventoryProxy.SetItemOpened = function(self, item_id, ...)
    if not _env.IsAddedSkin(item_id) then
        return _SetItemOpened(self, item_id, ...)
    end
end
for name, fn in pairs(ProxySet.rep) do fns_call(name, fn) end
for name, fn in pairs(ProxySet.pst) do fns_call(name, fn, true) end
local SKIN_BUILDS = {}
local function ApplySkin(_inst, name, skin)
    if not _inst or not _inst.AnimState then return end
    _inst.skinname = skin
    local isGemPrefab, _, realprefab = name:find("^gemprefab_(.+)_%d+$")
    if isGemPrefab then
        name = realprefab
    end
    local _prefab = skin and Prefabs[skin] or nil
    local _fn = _prefab and _prefab.init_fn or
            skin and rawget(_G, name .. "_" .. "init" .. "_fn") or
            rawget(_G, name .. "_clear_fn")
    if not _fn then
        local def_build = _inst.AnimState:GetBuild()
        rawset(_G, name .. "_" .. "init" .. "_fn",
                function(__inst, build_name) basic_init_fn(__inst, build_name, def_build) end)
        _fn = rawget(_G, name .. "_" .. (skin and "init" or "clear") .. "_fn")
    end
    local build_name = (_prefab and _prefab.build_name_override) or skin
    if SKIN_BUILDS[_inst.AnimState] then
        SKIN_BUILDS[_inst.AnimState]:set(build_name or "")
    end
    _fn(_inst, build_name)
end

local _ReskinEntity = Sim.ReskinEntity
function Sim:ReskinEntity(targetGUID, currentskin, skin, idkwhat, userid, ...)
    -- Keep internal restore/linked-entity operations (no actor) working, but
    -- reject a player's denied yoco skin before changing the actual entity.
    if userid ~= nil and _env.IsAddedSkin(skin) and not _env.CanUseYocoSkins(userid) then
        return false
    end
    _ReskinEntity(self, targetGUID, currentskin, skin, idkwhat, userid, ...)
    local inst = Ents[targetGUID]
    if inst == nil then return end
    if skin and skin:start_with_that_prefix() and
            not table.contains(JoinArrays(DST_CHARACTERLIST, MODCHARACTERLIST), inst.prefab) then
        ApplySkin(inst, inst.prefab, skin or nil)
    elseif skin == nil then
        if SKIN_BUILDS[inst.AnimState] then
            SKIN_BUILDS[inst.AnimState]:set("")
        end
    end
end

local _SpawnPrefab = SpawnPrefab
function SpawnPrefab(name, skin, ...)
    local ent = _SpawnPrefab(name, skin, ...)
    if ent and skin and skin:start_with_that_prefix() then
        name = name:gsub("_placer", "")
        ApplySkin(ent, name, skin)
    end
    return ent
end

local _AddAnimState = Entity.AddAnimState
local _GetSkinBuild = AnimState.GetSkinBuild
local _Remove = EntityScript.Remove
function Entity:AddAnimState(...)
    local guid = self:GetGUID()
    local inst = Ents[guid]
    local hasanimstate = inst and inst.AnimState
    local animstate = _AddAnimState(self, ...)
    if inst and not hasanimstate then
        SKIN_BUILDS[animstate] = net_string(guid, "xyandtc.build")
    end
    return animstate
end
function AnimState:GetSkinBuild(...)
    return (SKIN_BUILDS[self] and SKIN_BUILDS[self]:value() ~= "" and SKIN_BUILDS[self]:value()) or _GetSkinBuild(self, ...)
end
function EntityScript:Remove(...)
    if self.AnimState then
        SKIN_BUILDS[self.AnimState] = nil
    end
    return _Remove(self, ...)
end
