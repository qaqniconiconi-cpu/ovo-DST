local admin_only = GetModConfigData("ADMIN_ONLY") == true

-- This controls permission to SELECT a skin. Never gate skin definitions or
-- resource registration: guests must still render skins used by other players.
function CanUseYocoSkins(userid)
    if not admin_only then return true end

    local net = GLOBAL.TheNet
    if not net then return false end
    local is_local = userid == nil
    if is_local then userid = net:GetUserID() end
    if type(userid) ~= "string" or userid == "" then return false end

    local client = net:GetClientTableForUser(userid)
    if client ~= nil then return client.admin == true end

    -- Before the local player spawns, the server-admin flag may already be
    -- available. This fallback is only for LOCAL inventory queries. A remote
    -- user's permission must never inherit the host's admin status.
    return is_local and not net:IsDedicated() and net:GetIsServerAdmin() == true
end

if not admin_only then return end

local function FilterWardrobeSkins(doer, skins)
    if skins == nil or CanUseYocoSkins(doer.userid or "") then return skins end
    local filtered = {}
    for slot, skin in pairs(skins) do
        if not IsAddedSkin(skin) then filtered[slot] = skin end
    end
    return filtered
end

-- Wardrobe changes reach these methods on the server. Filter the request using
-- the ACTOR's userid (also when dressing a mannequin), not the target's owner.
AddComponentPostInit("wardrobe", function(self)
    local apply_skins = self.ApplySkins
    self.ApplySkins = function(component, doer, skins, ...)
        return apply_skins(component, doer, FilterWardrobeSkins(doer, skins), ...)
    end

    local apply_target_skins = self.ApplyTargetSkins
    self.ApplyTargetSkins = function(component, target, doer, skins, ...)
        return apply_target_skins(component, target, doer, FilterWardrobeSkins(doer, skins), ...)
    end
end)
