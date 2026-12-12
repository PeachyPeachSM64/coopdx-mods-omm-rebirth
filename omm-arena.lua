-- Local variables for globally defined variables and functions --
local coss, sins, if_then_else =
      coss, sins, if_then_else
local for_each_object_with_behavior = for_each_object_with_behavior
------------------------------------------------------------------

local oOmmArenaLastPosX_index = OBJECT_NUM_FIELDS - 4
local oOmmArenaLastPosY_index = OBJECT_NUM_FIELDS - 3
local oOmmArenaLastPosZ_index = OBJECT_NUM_FIELDS - 2
local oOmmArenaLastPosStored_index = OBJECT_NUM_FIELDS - 1

local function omm_arena_store_object_pos(obj)
    if obj_get_field_u32(obj, oOmmArenaLastPosStored_index) == 0 then
        obj_set_field_f32(obj, oOmmArenaLastPosX_index, obj.oPosX)
        obj_set_field_f32(obj, oOmmArenaLastPosY_index, obj.oPosY)
        obj_set_field_f32(obj, oOmmArenaLastPosZ_index, obj.oPosZ)
        obj_set_field_u32(obj, oOmmArenaLastPosStored_index, 1)
    end
end

local function omm_arena_restore_object_pos(obj)
    if obj_get_field_u32(obj, oOmmArenaLastPosStored_index) == 1 then
        obj.oPosX = obj_get_field_f32(obj, oOmmArenaLastPosX_index)
        obj.oPosY = obj_get_field_f32(obj, oOmmArenaLastPosY_index)
        obj.oPosZ = obj_get_field_f32(obj, oOmmArenaLastPosZ_index)
        obj_set_field_u32(obj, oOmmArenaLastPosStored_index, 0)
    end
end

local function omm_arena_get_player_team(playerIndex)
    return _G.Arena.get_player_team(playerIndex)
end

local function omm_arena_allow_cappy_object_interaction(m, obj)
    local objGfx = obj.header.gfx
    local bhvId = get_id_from_behavior(obj.behavior)

    -- Arena flag
    --- Not invisible
    --- Not held by someone
    --- On ground or opposite team
    if bhvId == id_bhvArenaFlag then
        return (objGfx.node.flags & GRAPH_RENDER_INVISIBLE) == 0 and
                obj_get_field_u32(obj, oArenaFlagHeldByGlobal_index) == 0xFF and (
                obj_get_field_u32(obj, oArenaFlagAtBase_index) == 0 or
                obj_get_field_u32(obj, oArenaFlagTeam_index) ~= omm_arena_get_player_team(m.playerIndex))
    end

    -- Arena item
    --- Not invisible
    --- Touched flag
    if bhvId == id_bhvArenaItem then
        return (objGfx.node.flags & GRAPH_RENDER_INVISIBLE) == 0 and
                obj_get_field_u32(obj, oArenaItemTouched_index) == 0
    end

    -- Thrown bob-omb
    --- Not exploding
    if bhvId == id_bhvArenaBobomb then
        return obj.oAction == 0
    end

    -- Throw cannon ball
    --- Always
    if bhvId == id_bhvArenaCannonBall then
        return true
    end
end

local function omm_arena_allow_cappy_mario_interaction(cappyPlayerIndex, cappySetting)
    if cappyPlayerIndex == 0 then return true end

    -- If no team, one can bounce only on their Cappy, but can damage others
    local team0 = omm_arena_get_player_team(0)
    local teamI = omm_arena_get_player_team(cappyPlayerIndex)
    if team0 == 0 or teamI == 0 then
        return cappySetting == OMM_SETTING_CAPPY_DAMAGE
    end

    -- Don't help opposing team, don't sabotage own team
    return if_then_else(cappySetting == OMM_SETTING_CAPPY_DAMAGE, team0 ~= teamI, team0 == teamI)
end

local function omm_arena_process_cappy_object_interaction(m, cappy, obj)
    local bhvId = get_id_from_behavior(obj.behavior)
    local globalPlayerIndex = network_global_index_from_local(m.playerIndex)

    -- Arena flag
    --- Teleports to Mario, unset oArenaFlagAtBase to be able to move it and call Cappy back
    if bhvId == id_bhvArenaFlag then
        obj_set_field_u32(obj, oArenaFlagAtBase_index, 0)
        obj.oPosX = m.pos.x + m.vel.x
        obj.oPosY = m.pos.y + m.vel.y
        obj.oPosZ = m.pos.z + m.vel.z
        omm_cappy_return_to_mario(m, cappy)
        return true
    end

    -- Arena item
    --- Teleports to Mario and call Cappy back
    if bhvId == id_bhvArenaItem then
        omm_arena_store_object_pos(obj)
        obj.oPosX = m.pos.x + m.vel.x
        obj.oPosY = m.pos.y + m.vel.y
        obj.oPosZ = m.pos.z + m.vel.z
        omm_cappy_return_to_mario(m, cappy)
        return true
    end

    -- Arena bob-omb
    --- Deflect the bomb and Uno reverse card it
    if bhvId == id_bhvArenaBobomb then
        local angle = obj_angle_to_object(m.marioObj, obj)
        obj.oFaceAngleYaw = angle
        obj.oMoveAngleYaw = angle
        obj.oVelX = sins(obj.oMoveAngleYaw) * obj.oForwardVel
        obj.oVelY = 30
        obj.oVelZ = coss(obj.oMoveAngleYaw) * obj.oForwardVel
        obj_set_field_u32(obj, oArenaBobombGlobalOwner_index, globalPlayerIndex)
        obj.globalPlayerIndex = globalPlayerIndex
        omm_sync_object(obj, true)
        play_sound(SOUND_OBJ_BULLY_METAL, obj.header.gfx.cameraToObject)
        omm_cappy_bounce_back(m, cappy)
        return true
    end

    -- Arena cannon ball
    --- Deflect the ball and Uno reverse card it
    if bhvId == id_bhvArenaCannonBall then
        local angle = obj_angle_to_object(m.marioObj, obj)
        obj.oFaceAngleYaw = angle
        obj.oMoveAngleYaw = angle
        obj.oVelX = sins(obj.oMoveAngleYaw) * obj.oForwardVel
        obj.oVelZ = coss(obj.oMoveAngleYaw) * obj.oForwardVel
        obj_set_field_u32(obj, oArenaCannonBallGlobalOwner_index, globalPlayerIndex)
        obj.globalPlayerIndex = globalPlayerIndex
        omm_sync_object(obj, true)
        play_sound(SOUND_OBJ_BULLY_METAL, obj.header.gfx.cameraToObject)
        omm_cappy_bounce_back(m, cappy)
        return true
    end
end

local function omm_arena_update_objects()

    -- Arena flag
    --- Set hitbox for Cappy targeting and interaction
    for_each_object_with_behavior(id_bhvArenaFlag, function (obj)
        obj.hitboxRadius = 160
        obj.hitboxHeight = 500
        obj.hitboxDownOffset = 250
    end)

    -- Arena item
    --- Set hitbox for Cappy targeting and interaction
    --- Restore initial pos after teleportation
    for_each_object_with_behavior(id_bhvArenaItem, function (obj)
        obj.hitboxRadius = 120
        obj.hitboxHeight = 240
        obj.hitboxDownOffset = 120
        omm_arena_restore_object_pos(obj)
    end)

    -- Arena bomb
    --- Set hitbox for Cappy targeting and interaction
    for_each_object_with_behavior(id_bhvArenaBobomb, function (obj)
        obj.hitboxRadius = 200
        obj.hitboxHeight = 400
        obj.hitboxDownOffset = 200
    end)

    -- Arena cannon ball
    --- Set hitbox for Cappy targeting and interaction
    for_each_object_with_behavior(id_bhvArenaCannonBall, function (obj)
        local scale = obj.header.gfx.scale.x
        obj.hitboxRadius = 160 * scale
        obj.hitboxHeight = 320 * scale
        obj.hitboxDownOffset = 160 * scale
    end)
end

local function omm_arena_update_globals()
    gOmmMarioHandOpenState = MARIO_HAND_FISTS
    _G.OmmApi.omm_force_setting(OMM_SETTING_PLAYER, OMM_SETTING_PLAYER_PVP)
    _G.OmmApi.omm_force_setting(OMM_SETTING_DAMAGE, OMM_SETTING_DAMAGE_MEDIUM)
    _G.OmmApi.omm_force_setting(OMM_SETTING_STARS, OMM_SETTING_STARS_NON_STOP)
    _G.OmmApi.omm_force_setting(OMM_SETTING_POWER_UPS, OMM_SETTING_POWER_UPS_CLASSIC)
    _G.OmmApi.omm_force_setting(OMM_SETTING_BUBBLE, OMM_SETTING_BUBBLE_OFF)
    _G.OmmApi.omm_force_setting(OMM_SETTING_HUD, OMM_SETTING_HUD_NONE)
    _G.OmmApi.omm_force_setting(OMM_SETTING_HUD_SIZE, OMM_SETTING_HUD_SIZE_MEDIUM)
    _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_STAR_DANCE, true)
    _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_DEATH, true)
    _G.OmmApi.omm_disable_feature(OMM_FEATURE_INFINITE_LIVES, true)
    _G.OmmApi.omm_disable_feature(OMM_FEATURE_LOST_COINS, true)
    _G.OmmApi.omm_disable_feature(OMM_FEATURE_SPIN_SHORTCUT, true)
    _G.OmmApi.omm_disable_feature(OMM_FEATURE_TRUE_NON_STOP, true)
    _G.OmmApi.omm_disable_feature(OMM_FEATURE_STARS_DISPLAY, true)
    _G.OmmApi.omm_hook_on_allow_cappy_object_interaction(omm_arena_allow_cappy_object_interaction)
    _G.OmmApi.omm_hook_on_process_cappy_object_interaction(omm_arena_process_cappy_object_interaction)
    _G.OmmApi.omm_hook_on_allow_cappy_mario_interaction(omm_arena_allow_cappy_mario_interaction)
end

function omm_arena_update()
    omm_arena_update_objects()
    omm_arena_update_globals()
end
