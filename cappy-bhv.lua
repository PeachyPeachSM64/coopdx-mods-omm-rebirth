-- Cappy fields
-- oAction              -> index (Mario's global index + 1)
-- oSubAction           -> spawned
-- oTimer               -> timer
-- oUnkBC               -> timestamp
-- oPosX, oPosY, oPosZ  -> position
-- oVelX, oVelY, oVelZ  -> velocity
-- oMoveAngleYaw        -> direction
-- oBehParams2ndByte    -> behavior
-- oCapUnkF4            -> bounced
-- oCapUnkF8            -> flags: 0 = none, 1 = interact with local Mario, 2 = homing attack
-- oDragStrength        -> cappy throw strength

-- Local variables for globally defined variables and functions --
local b2n, if_then_else =
      b2n, if_then_else
------------------------------------------------------------------

function omm_cappy_update_gfx(m, cappy, visible)
    if visible then
        cappy.oFaceAngleYaw = cappy.oFaceAngleYaw + OMM_CAPPY_GFX_ANGLE_VEL
        obj_scale_xyz(cappy, OMM_CAPPY_GFX_SCALE_X, OMM_CAPPY_GFX_SCALE_Y, OMM_CAPPY_GFX_SCALE_Z)
        cappy.header.gfx.node.flags = cappy.header.gfx.node.flags & ~GRAPH_RENDER_INVISIBLE

        -- Model
        -- Uses the character cap model
        local capType = 2 + if_then_else((m.flags & MARIO_WING_CAP) ~= 0, 1, 0) + if_then_else((m.flags & MARIO_METAL_CAP) ~= 0 or (m.marioBodyState.modelState & MODEL_STATE_METAL) ~= 0, 2, 0)
        cappy.hookRender = omm_model_get_hook_render_id(m.playerIndex, m.character.type, capType)

        -- Opacity
        -- Remote players: Cappy appears (more) transparent if OMM_SETTING_CAPPY_PLAYER
        cappy.oOpacity = if_then_else((m.marioBodyState.modelState & 0x100) ~= 0, m.marioBodyState.modelState & 0xFF, 0xFF)
        if m.playerIndex ~= 0 and omm_data_get_setting_cappy(m) == OMM_SETTING_CAPPY_PLAYER then cappy.oOpacity = cappy.oOpacity / 2 end

        -- Particles
        -- Remote players: No particles for OMM_SETTING_CAPPY_PLAYER, fire particles for OMM_SETTING_CAPPY_DAMAGE
        if m.playerIndex == 0 then
            spawn_non_sync_object(id_bhvSparkleSpawn, E_MODEL_NONE, cappy.oPosX, cappy.oPosY, cappy.oPosZ, nil)
        elseif omm_data_get_setting_cappy(m) == OMM_SETTING_CAPPY_DAMAGE then
            spawn_non_sync_object(id_bhvKoopaShellFlame, E_MODEL_RED_FLAME, cappy.oPosX, cappy.oPosY, cappy.oPosZ, nil)
        elseif omm_data_get_setting_cappy(m) ~= OMM_SETTING_CAPPY_PLAYER then
            spawn_non_sync_object(id_bhvSparkleSpawn, E_MODEL_NONE, cappy.oPosX, cappy.oPosY, cappy.oPosZ, nil)
        end
    else
        cappy.header.gfx.node.flags = cappy.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
    end
end

function bhv_omm_cappy_loop(o)
    if o.oAction ~= 0 then
        local i = network_local_index_from_global(o.oAction - 1)
        local m = gMarioStates[i]
        omm_cappy_update(m, o)
        omm_cappy_update_gfx(m, o, o.oSubAction == 1 and o.oTimer >= 0)
    end
end

---@api omm_cappy_get_object
---@section Cappy
---@param m MarioState Mario state.
---@return Object|nil cappy Cappy object.
---
---Returns the `cappy` object corresponding to the MarioState `m`.
function omm_cappy_get_object(m)
    local index = network_global_index_from_local(m.playerIndex) + 1
    return obj_get_first_with_behavior_id_and_field_s32(bhvOmmCappy, oAction_index, index)
end

function omm_cappy_get_or_create_object(m)
    local cappy = omm_cappy_get_object(m)
    if cappy == nil then
        local index = network_global_index_from_local(m.playerIndex) + 1
        cappy = spawn_non_sync_object(bhvOmmCappy, E_MODEL_NONE, m.pos.x, m.pos.y, m.pos.z, nil)
        if cappy ~= nil then
            cappy.oAction = index
            cappy.globalPlayerIndex = index - 1
        end
    end
    return cappy
end

local function omm_cappy_get_behavior(m)
    local action = m.action
    local controller = m.controller
    local air = b2n[(action & (ACT_FLAG_AIR | ACT_FLAG_SWIMMING)) ~= 0]
    if (action & ACT_FLAG_FLYING) == ACT_FLAG_FLYING then return OMM_CAPPY_BHV_FLYING end
    if (action & ACT_FLAG_RIDING_SHELL) ~= 0      then return OMM_CAPPY_BHV_SPIN_GROUND + air end
    if (controller.buttonDown & U_JPAD) ~= 0      then return OMM_CAPPY_BHV_UPWARDS_GROUND + air end
    if (controller.buttonDown & D_JPAD) ~= 0      then return OMM_CAPPY_BHV_DOWNWARDS_GROUND + air end
    if (controller.buttonDown & L_JPAD) ~= 0      then return OMM_CAPPY_BHV_SPIN_GROUND + air end
    if (controller.buttonDown & R_JPAD) ~= 0      then return OMM_CAPPY_BHV_SPIN_GROUND + air end
    if (controller.buttonPressed & A_BUTTON) ~= 0 then return OMM_CAPPY_BHV_UPWARDS_GROUND + air end
    if omm_mario_is_ground_pound_landing(m)       then return OMM_CAPPY_BHV_DOWNWARDS_GROUND end
    if omm_mario_is_spinning(m)                   then return OMM_CAPPY_BHV_SPIN_GROUND + air end
    return OMM_CAPPY_BHV_DEFAULT_GROUND + air
end

function omm_cappy_spawn(m)
    if omm_data_get_setting_cappy(m) ~= OMM_SETTING_CAPPY_NONE then
        local cappy = omm_cappy_get_or_create_object(m)
        if cappy ~= nil and cappy.oSubAction == 0 and (m.flags & MARIO_CAP_ON_HEAD) ~= 0 then
            if m.playerIndex == 0 then
                local behavior = omm_cappy_get_behavior(m)
                cappy.oBehParams2ndByte = behavior
                cappy.oSubAction = 1
                cappy.oTimer = if_then_else(behavior < OMM_CAPPY_BHV_SPIN_GROUND, -4, 0)
                cappy.oUnkBC = m.marioObj.oTimer
                cappy.oCapUnkF8 = 0
                cappy.oDragStrength = 0
                obj_set_angle(cappy, 0, m.faceAngle.y, 0)
                omm_cappy_send_event_spawn(m, cappy)
            end
            return true
        end
    end
    return false
end

function omm_cappy_unload(m, cappy)
    if cappy.oSubAction ~= 0 then
        cappy.oSubAction = 0
        omm_cappy_send_event_unload(m, cappy)
    end
end
