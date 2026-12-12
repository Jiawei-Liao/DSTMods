local staff_functions = require("prefabs/staff_common").fns

local STAFF_BUILD = "portation_staff"
local SWAP_BUILD = "swap_portation_staff"
local INVENTORY_ATLAS = "images/inventoryimages/portation_staff.xml"

local assets = {
    Asset("ANIM", "anim/portation_staff.zip"),
    Asset("ANIM", "anim/swap_portation_staff.zip"),
    Asset("ATLAS", INVENTORY_ATLAS),
    Asset("IMAGE", "images/inventoryimages/portation_staff.tex"),
}

local prefabs = {
    "bufferedmapaction",
    "vault_portal_fx",
}

local function OnFinished(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    inst:Remove()
end

local function OnLoad(inst)
    -- A saved charge count can be over the limit if the world setting was lowered.
    local finiteuses = inst.components.finiteuses
    if finiteuses:GetPercent() > 1 then
        finiteuses:SetPercent(1)
    end
end

local function OnEquip(inst, owner)
    owner.AnimState:OverrideSymbol("swap_object", SWAP_BUILD, SWAP_BUILD)
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
end

local function OnUnequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

local function ArriveAtFocus(doer, target)
    local destination = target ~= nil and target:IsValid() and target or doer
    local x, y, z = destination.Transform:GetWorldPosition()
    SpawnPrefab("vault_portal_fx").Transform:SetPosition(x, y, z)
    if doer.Physics ~= nil then
        doer.Physics:Teleport(x, 0, z)
    else
        doer.Transform:SetPosition(x, 0, z)
    end
    if doer.isplayer and doer.SnapCamera ~= nil then
        doer:SnapCamera()
    end
    if doer.SoundEmitter ~= nil then
        doer.SoundEmitter:PlaySound("rifts6/vault_portal/teleport_arrive_FX")
    end
end

local function OnActivate(inst, doer, target)
    doer:PushEventImmediate("vault_teleport", {
        onplayerready = function()
            ArriveAtFocus(doer, target)
            if inst:IsValid() and inst.components.finiteuses ~= nil then
                inst.components.finiteuses:Use(1)
            end
        end,
    })
    return true
end

local function OnStartMapAction(inst, doer)
    doer:AddTag("vaultorbteleportdestinationtracker")
    return true
end

local function OnCancelMapAction(inst, doer)
    if doer ~= nil then
        doer:RemoveTag("vaultorbteleportdestinationtracker")
        doer:PushEvent("interruptcontinuousaction", inst)
    end
end

local function OnStopContinuousAction(inst)
    inst.components.vaultorbteleporter:CancelMapAction()
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(STAFF_BUILD)
    inst.AnimState:SetBuild(STAFF_BUILD)
    inst.AnimState:PlayAnimation("idle")
    inst:AddTag("nopunch")
    inst:AddTag("shadowlevel")

    MakeInventoryFloatable(inst, "med", 0.1, { 0.9, 0.4, 0.9 }, true, -13, {
        sym_build = SWAP_BUILD,
        sym_name = SWAP_BUILD,
        bank = STAFF_BUILD,
        anim = "idle",
    })

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst.swap_build = SWAP_BUILD
    inst.swap_symbol = SWAP_BUILD
    inst.crushitemcast_sound = "rifts6/vault_portal/teleport_fx"

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = INVENTORY_ATLAS
    inst:AddComponent("tradable")

    local equippable = inst:AddComponent("equippable")
    equippable:SetOnEquip(OnEquip)
    equippable:SetOnUnequip(OnUnequip)

    local max_uses = TUNING.PORTATION_STAFF_USES
    if type(max_uses) == "number" then
        local finiteuses = inst:AddComponent("finiteuses")
        finiteuses:SetMaxUses(max_uses)
        finiteuses:SetUses(max_uses)
        finiteuses:SetOnFinished(OnFinished)
        inst.OnLoad = OnLoad
    end

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(TUNING.STAFF_SHADOW_LEVEL)
    MakeHauntableLaunch(inst)
    staff_functions.purple(inst)

    local teleporter = inst:AddComponent("vaultorbteleporter")
    teleporter:SetOnActivateFn(OnActivate)
    teleporter:SetOnStartMapActionFn(OnStartMapAction)
    teleporter:SetOnCancelMapActionFn(OnCancelMapAction)
    inst:ListenForEvent("stopcontinuousaction", OnStopContinuousAction)

    return inst
end

return Prefab("portation_staff", fn, assets, prefabs)
