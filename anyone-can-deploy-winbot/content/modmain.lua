local function AllowAnyoneToDeploy(inst)
    local deployable = inst.components.deployable
    if deployable ~= nil then
        deployable.restrictedtag = nil
    end
end

AddPrefabPostInit("winona_storage_robot", function(inst)
    if not GLOBAL.TheWorld.ismastersim then
        return
    end

    AllowAnyoneToDeploy(inst)

    -- Clear the deploy restriction again when recharging restores the Deploy action.
    inst:ListenForEvent("onfueldsectionchanged", AllowAnyoneToDeploy)
end)
