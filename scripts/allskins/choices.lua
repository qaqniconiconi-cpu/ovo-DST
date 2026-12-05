local choice = GetModConfigData("SKIN_CHOICE") or "none"
if choice == "none" then return end

local fixed = { set1 = 1, set2 = 2, set3 = 3 }
if not fixed[choice] and choice ~= "random" then return end

local function StableHash(text)
    local hash = 0
    for i = 1, #text do hash = (hash * 31 + text:byte(i)) % 2147483647 end
    return hash
end

local function ApplyChoice(inst)
    if not inst:IsValid() or not TheWorld.ismastersim
        or inst:HasTag("playerghost") or not inst.components.skinner
        or not CanUseYocoSkins(inst.userid or "") then
        return
    end
    local skins = {}
    for _, name in ipairs(PREFAB_SKINS[inst.prefab] or {}) do
        local data = Prefabs[name]
        if IsAddedSkin(name) and data and data.type == "base"
            and not data.is_npc_base and data.skins and data.skins.normal_skin then
            skins[#skins + 1] = name
        end
    end
    table.sort(skins)
    if #skins == 0 then return end
    local index = fixed[choice]
    if not index then
        local seed = TheWorld.meta and TheWorld.meta.seed or ""
        index = StableHash(tostring(inst.userid or "") .. ":" .. tostring(seed)
            .. ":" .. inst.prefab) % #skins + 1
    end
    inst.components.skinner:SetSkinName(skins[(index - 1) % #skins + 1])
end

AddPlayerPostInit(function(inst)
    if not TheWorld.ismastersim then return end
    inst:DoTaskInTime(0, ApplyChoice)
    inst:ListenForEvent("ms_respawnedfromghost", function()
        inst:DoTaskInTime(0, ApplyChoice)
    end)
end)
