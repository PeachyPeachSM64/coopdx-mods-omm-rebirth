-- Local variables for globally defined variables and functions --
local b2n, if_then_else, clamp =
      b2n, if_then_else, clamp
local for_each_object_with_behavior = for_each_object_with_behavior
local omm_data_get_setting_stars = omm_data_get_setting_stars
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]
local marioObj = m0.marioObj
local marioGfx = marioObj.header.gfx

function obj_is_dormant(o)
    if o ~= nil and (o.activeFlags & ACTIVE_FLAG_DORMANT) ~= 0 then
        o.header.gfx.node.flags = o.header.gfx.node.flags & ~GRAPH_RENDER_ACTIVE
        o.oInteractStatus = INT_STATUS_INTERACTED
        return true
    end
    return false
end

function obj_set_dormant(o, set)
    if set then
        o.activeFlags = o.activeFlags | ACTIVE_FLAG_DORMANT
        o.header.gfx.node.flags = o.header.gfx.node.flags & ~GRAPH_RENDER_ACTIVE
        o.oInteractStatus = INT_STATUS_INTERACTED
        o.oIntangibleTimer = -1
    elseif (o.activeFlags & ACTIVE_FLAG_DORMANT) ~= 0 then
        o.activeFlags = o.activeFlags & ~ACTIVE_FLAG_DORMANT
        o.header.gfx.node.flags = o.header.gfx.node.flags | GRAPH_RENDER_ACTIVE
        o.oInteractStatus = 0
        o.oIntangibleTimer = 0
    end
end

function spawn_object_abs_with_rot(modelId, bhvId, x, y, z, rx, ry, rz, initFunc_f)
    local obj = spawn_non_sync_object(bhvId, modelId, 0, 0, 0, nil)
    if obj ~= nil then
        obj.parentObj = marioObj
        obj.header.gfx.areaIndex = marioObj.header.gfx.areaIndex
        obj.header.gfx.activeAreaIndex = marioObj.header.gfx.areaIndex
        obj.globalPlayerIndex = 0
        obj_set_pos(obj, x, y, z)
        obj_set_angle(obj, rx, ry, rz)
        if initFunc_f then initFunc_f(obj) end
    end
    return obj
end

----------------
-- Warp Pipes --
----------------

local function bhv_omm_warp_pipe_init(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.collisionData = smlua_collision_util_get("warp_pipe_seg3_collision_03009AC8")
    o.oInteractType = INTERACT_WARP
    o.oInteractStatus = 0
    o.hitboxRadius = 100
    o.hitboxHeight = 50
    o.hitboxDownOffset = 0
    o.oIntangibleTimer = 0
end

local function bhv_omm_warp_pipe_loop(o)
    if o.oSubAction == 1 or m0.action == ACT_OMM_ENTER_WARP_PIPE then
        o.oIntangibleTimer = -1
    else
        o.oIntangibleTimer = 0
    end
    local sy = 1 - clamp(if_then_else(o.oSubAction == 1, (o.oTimer - 40) / 20, 0), 0, 1)
    if sy == 0 then obj_scale(o, 0)
    else obj_scale_xyz(o, 1, sy, 1) end
    o.oInteractStatus = 0
    load_object_collision_model()
end

id_bhvOmmWarpPipe = hook_behavior(nil, OBJ_LIST_SURFACE, true, bhv_omm_warp_pipe_init, bhv_omm_warp_pipe_loop, "bhvOmmWarpPipe")

local sOmmWarpPipes = {}

function omm_clear_warp_pipes()
    sOmmWarpPipes = {}
end

function omm_register_warp_pipe(levelNum, id, areaIndex, node, dest, x, y, z, pitch, yaw, roll, exit)
    if sOmmWarpPipes[levelNum] == nil then sOmmWarpPipes[levelNum] = {} end
    sOmmWarpPipes[levelNum][id] = { area = areaIndex, node = node, dest = dest, x = x, y = y, z = z, pitch = pitch, yaw = yaw, roll = roll, exit = type(exit) == "boolean" and b2n[exit] or exit }
end

local function omm_warp_pipes_get(warpPipeId)
    local warpPipes = sOmmWarpPipes[np0.currLevelNum]
    if warpPipes ~= nil then
        return warpPipes[warpPipeId]
    end
    return nil
end

local function omm_warp_pipes_spawn()
    local warpPipes = sOmmWarpPipes[np0.currLevelNum]
    if warpPipes ~= nil then
        for warpPipeId, warpPipe in pairs(warpPipes) do
            if warpPipe.area == np0.currAreaIndex then
                if obj_get_first_with_behavior_id_and_field_s32(id_bhvOmmWarpPipe, oAction_index, warpPipeId) == nil then
                    local obj = spawn_non_sync_object(id_bhvOmmWarpPipe, E_MODEL_BITS_WARP_PIPE, warpPipe.x, warpPipe.y, warpPipe.z, nil)
                    if obj ~= nil then
                        obj_set_face_angle(obj, warpPipe.pitch, warpPipe.yaw, warpPipe.roll)
                        obj_scale_xyz(obj, 1, 1, 1)
                        obj.oAction = warpPipeId
                        obj.oPrevAction = warpPipeId
                        obj.oSubAction = warpPipe.exit
                        if obj.oSubAction == 1 then
                            obj.oTimer = 60
                        end
                    end
                end
            end
        end
    end
end

local function omm_warp_pipes_exit()
    local g = omm_data_get_mario(m0)
    if g.warpPipe.exiting and np0.currAreaIndex == g.warpPipe.area then
        local obj = obj_get_first_with_behavior_id_and_field_s32(id_bhvOmmWarpPipe, oAction_index, g.warpPipe.id)
        if obj ~= nil then
            local warpPipe = omm_warp_pipes_get(g.warpPipe.id)
            if warpPipe ~= nil then
                play_transition(WARP_TRANSITION_FADE_FROM_STAR, 16, 0x00, 0x00, 0x00)
                m0.pos.x = warpPipe.x
                m0.pos.y = warpPipe.y
                m0.pos.z = warpPipe.z
                m0.vel.x = 0
                m0.vel.y = 0
                m0.vel.z = 0
                m0.faceAngle.x = 0
                m0.faceAngle.y = warpPipe.yaw
                m0.faceAngle.z = 0
                marioGfx.pos.x = warpPipe.x
                marioGfx.pos.y = warpPipe.y
                marioGfx.pos.z = warpPipe.z
                marioGfx.angle.x = 0
                marioGfx.angle.y = warpPipe.yaw
                marioGfx.angle.z = 0
                marioGfx.node.flags = marioGfx.node.flags & ~GRAPH_RENDER_ACTIVE
                omm_mario_set_action(m0, ACT_EMERGE_FROM_PIPE, 0, 0)
                reset_camera(m0.area.camera)
                omm_camera_init()
                obj.oTimer = 0
                g.warpPipe.exiting = false

                local warpEntry = g.warpEntry
                warpEntry.x = warpPipe.x
                warpEntry.y = warpPipe.y
                warpEntry.z = warpPipe.z
                warpEntry.yaw = warpPipe.yaw
                warpEntry.action = ACT_EMERGE_FROM_PIPE
                warpEntry.actionArg = 1

                stop_cap_music()
                stop_shell_music()
            end
        end
    end
end

local function omm_warp_pipes_on_interact(interactor, interactee, _)
    if interactor.playerIndex == 0 and obj_has_behavior_id(interactee, id_bhvOmmWarpPipe) ~= 0 then
        local warpPipe = omm_warp_pipes_get(interactee.oAction)
        if warpPipe ~= nil then
            local destPipe = omm_warp_pipes_get(warpPipe.dest)
            if destPipe ~= nil then
                local actionArg = (
                    ((warpPipe.dest & 0xFF) << 16) |
                    ((destPipe.area & 0xFF) <<  8) |
                    ((destPipe.node & 0xFF) <<  0)
                )
                mario_stop_riding_and_holding(interactor)
                omm_mario_set_action(interactor, ACT_OMM_ENTER_WARP_PIPE, actionArg, 0)
                interactee.oInteractStatus = INT_STATUS_INTERACTED
            end
        end
        return false
    end
end

local function omm_warp_pipes_update()
    if not gOmmDisableFeatures.trueNonStop then
        omm_warp_pipes_spawn()
        omm_warp_pipes_exit()
    end
end

omm_hook_event(HOOK_ALLOW_INTERACT, omm_warp_pipes_on_interact)
omm_hook_event(HOOK_UPDATE, omm_warp_pipes_update)

-----------
-- World --
-----------

function omm_world_behavior_set_dormant(bhvId, set)
    for_each_object_with_behavior(bhvId, function(obj)
        obj_set_dormant(obj, set)
    end)
end

function omm_world_behavior_set_dormant_params(bhvId, params, set)
    for_each_object_with_behavior(bhvId, function(obj)
        if obj.oBehParams == params then obj_set_dormant(obj, set) end
    end)
end

local sOmmWorldUpdates = {}

function omm_clear_world_updates()
    sOmmWorldUpdates = {}
end

function omm_register_world_update(courseNum, flags, update)
    if sOmmWorldUpdates[courseNum] == nil then sOmmWorldUpdates[courseNum] = {} end
    sOmmWorldUpdates[courseNum][flags] = update
end

local function omm_world_update(m)
    if m.playerIndex ~= 0 then return end
    local worldUpdate = sOmmWorldUpdates[np0.currCourseNum]
    if not worldUpdate then return end

    -- Run updates registered for the current course
    local settingStarsFlag = (1 << omm_data_get_setting_stars(m0))
    for flags, update_f in pairs(worldUpdate) do
        if (flags == OMM_WORLD_UPDATE_ALWAYS or (               -- Always run, no matter the current setting, OR
            (flags & settingStarsFlag) ~= 0 and (               -- Must match the current setting, AND
            not gOmmDisableFeatures.trueNonStop or              -- True Non-Stop is enabled, OR
            settingStarsFlag == OMM_WORLD_UPDATE_STARS_CLASSIC  -- This is Classic setting
        ))) then
            update_f()
        end
    end
end

local function omm_world_check_non_stop_mode()
    if omm_data_get_setting_stars(m0) ~= OMM_SETTING_STARS_CLASSIC and not gOmmDisableFeatures.trueNonStop then
        omm_set_level_values({ disableActs = 1 })
        return false
    end
    omm_unset_level_values({ "disableActs" })
end

omm_hook_event(HOOK_MARIO_UPDATE, omm_world_update, -1)
omm_hook_event(HOOK_ON_LEVEL_INIT, omm_world_check_non_stop_mode)
omm_hook_event(HOOK_USE_ACT_SELECT, omm_world_check_non_stop_mode)
