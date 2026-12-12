-- Local variables for globally defined variables and functions --
local math_min, math_max, math_abs, coss, sins, atan2s, b2n, if_then_else, s16 =
      math.min, math.max, math.abs, coss, sins, atan2s, b2n, if_then_else, s16
------------------------------------------------------------------

local sOmmKbInfo = {
    [ACT_BACKWARD_AIR_KB]      = { endAction = ACT_BACKWARD_GROUND_KB,      animID = CHAR_ANIM_BACKWARD_AIR_KB, fvel = -20, yvel = 20, isForward = false },
    [ACT_FORWARD_AIR_KB]       = { endAction = ACT_FORWARD_GROUND_KB,       animID = CHAR_ANIM_AIR_FORWARD_KB,  fvel =  20, yvel = 20, isForward = true  },
    [ACT_HARD_BACKWARD_AIR_KB] = { endAction = ACT_HARD_BACKWARD_GROUND_KB, animID = CHAR_ANIM_BACKWARD_AIR_KB, fvel = -20, yvel = 20, isForward = false },
    [ACT_HARD_FORWARD_AIR_KB]  = { endAction = ACT_HARD_FORWARD_GROUND_KB,  animID = CHAR_ANIM_AIR_FORWARD_KB,  fvel =  20, yvel = 20, isForward = true  },
    [ACT_SOFT_BONK]            = { endAction = ACT_FREEFALL_LAND,           animID = CHAR_ANIM_GENERAL_FALL,                           isForward = false },
}

local sOmmWaterJumpStates = {
    [0] = { endAction = ACT_JUMP_LAND,        animID = CHAR_ANIM_SINGLE_JUMP,         sound = CHAR_SOUND_YAH_WAH_HOO       }, -- Regular
    [1] = { endAction = ACT_DOUBLE_JUMP_LAND, animID = CHAR_ANIM_TRIPLE_JUMP,         sound = CHAR_SOUND_YAHOO_WAHA_YIPPEE }, -- Super
    [2] = { endAction = ACT_HOLD_JUMP_LAND,   animID = CHAR_ANIM_JUMP_WITH_LIGHT_OBJ, sound = CHAR_SOUND_YAH_WAH_HOO       }, -- Hold
}

local function get_water_jump_state(m)
    if m.action == ACT_HOLD_WATER_JUMP then
        return sOmmWaterJumpStates[2]
    end
    if m.actionArg == 2 then
        return sOmmWaterJumpStates[1]
    end
    return sOmmWaterJumpStates[0]
end

----------
-- Init --
----------

function omm_act_jump_init(m)
    omm_mario_set_action(m, 0, 0, B_BUTTON)
end

function omm_act_double_jump_init(m)
    omm_mario_set_action(m, 0, 0, B_BUTTON)
end

function omm_act_triple_jump_init(m)
    omm_mario_set_action(m, 0, 0, B_BUTTON)
    omm_mario_init_action(m, m.forwardVel, 69 + 0.25 * math_max(0, m.forwardVel / 0.8 - 20), 0, 0, 0)
end

function omm_act_flying_triple_jump_init(m)
    omm_mario_set_action(m, 0, 0, B_BUTTON)
end

function omm_act_freefall_init(m)
    omm_mario_set_action(m, 0, 0, B_BUTTON)
end

function omm_act_side_flip_init(m)
    omm_mario_set_action(m, 0, 0, B_BUTTON)
end

function omm_act_wall_kick_air_init(m)
    omm_mario_set_action(m, 0, 0, B_BUTTON)
end

function omm_act_water_jump_init(m)
    local wj = get_water_jump_state(m)
    omm_mario_init_action(m, m.forwardVel, m.vel.y, 0, SOUND_ACTION_UNKNOWN432, wj.sound)
    set_character_animation(m, wj.animID)
end

function omm_act_steep_jump_init(m)
    omm_mario_set_action(m, ACT_JUMP, 0, B_BUTTON)
end

function omm_act_jump_kick_init(m)
    local cappy = omm_cappy_get_object(m)
    if cappy ~= nil and cappy.oSubAction == 1 then
        omm_mario_set_action(m, ACT_OMM_RAINBOW_SPIN, 0, B_BUTTON)
    else
        omm_mario_init_action(m, m.forwardVel, omm_mario_get_initial_upwards_velocity(m, 20), 0, 0, 0)
    end
end

function omm_act_dive_init(m)
    local prevAction = m.prevAction
    local forwardVel = m.forwardVel

    -- Cancel check_ground_dive_or_punch
    if (prevAction == ACT_WALKING or prevAction == ACT_DECELERATING or prevAction == ACT_CRAWLING) and
        (forwardVel >= 29 and m.controller.stickMag > 48 and m.vel.y == 20) then
        omm_mario_set_action(m, ACT_MOVE_PUNCHING, 0, B_BUTTON)
        return
    end

    -- Cancel check_kick_or_dive_in_air
    if (prevAction == ACT_JUMP or prevAction == ACT_DOUBLE_JUMP) and forwardVel > 28 then
        omm_mario_set_action(m, ACT_JUMP_KICK, 0, B_BUTTON)
        return
    end

    omm_mario_init_action(m, 32, omm_mario_get_initial_upwards_velocity(m, 40), PARTICLE_MIST_CIRCLE, nil, nil)
    vec3s_set(m.faceAngle, 0, m.faceAngle.y, 0)
end

function omm_act_ground_pound_init(m)
    if omm_action_b_pressed(m, true, ACT_DIVE, 0) then return end
    omm_mario_init_action(m, 0, -50, 0, SOUND_ACTION_SPIN, nil)
end

function omm_act_air_hit_wall_init(m)
    if omm_mario_can_perform_wall_slide(m, false, false, false) then
        omm_mario_set_action(m, ACT_OMM_WALL_SLIDE, 0, 0)
    end
end

function omm_act_ground_pound_jump_init(m)
    omm_mario_init_action(m, 0, 67, 0, nil, CHAR_SOUND_YAHOO)
end

function omm_act_spin_air_init(m)
    omm_mario_init_action(m, m.forwardVel, omm_mario_get_initial_upwards_velocity(m, 12), 0, nil, nil)
end

function omm_act_spin_jump_init(m)
    omm_mario_init_action(m, m.forwardVel, 45, 0, nil, CHAR_SOUND_YAHOO_WAHA_YIPPEE)
end

function omm_act_spin_pound_init(m)
    omm_mario_init_action(m, 0, -60, 0, 0, nil)
end

function omm_act_midair_spin_init(m)
    local g = omm_data_get_mario(m)
    omm_sound_play(OMM_SOUND_EFFECT_MIDAIR_SPIN, m.pos, 0.6)
    omm_mario_init_action(m, m.forwardVel, omm_mario_get_initial_upwards_velocity(m, 0), 0, nil, nil)
    m.actionTimer = 0
    g.midairSpinTimer = 24
    g.midairSpinCounter = g.midairSpinCounter + 1
end

function omm_act_rainbow_spin_init(m)
    play_character_sound(m, CHAR_SOUND_PUNCH_HOO)
    m.vel.y = omm_mario_get_initial_upwards_velocity(m, 30)
    mario_anim_reset(m.marioObj.header.gfx.animInfo)
    m.actionTimer = 0
end

function omm_act_cappy_bounce_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.8, omm_mario_get_initial_upwards_velocity(m, 56), 0, nil, CHAR_SOUND_HOOHOO)
    mario_anim_reset(m.marioObj.header.gfx.animInfo)
end

function omm_act_cappy_vault_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.8, omm_mario_get_initial_upwards_velocity(m, 68), 0, nil, CHAR_SOUND_YAHOO_WAHA_YIPPEE)
    mario_anim_reset(m.marioObj.header.gfx.animInfo)
end

function omm_act_cappy_throw_airborne_init(m)
    omm_mario_init_action(m, math_min(m.forwardVel, 8), omm_mario_get_initial_upwards_velocity(m, 16), 0, nil, nil)
    omm_mario_play_cappy_throw_sound(m)
    mario_anim_reset(m.marioObj.header.gfx.animInfo)
end

function omm_act_air_knockback_init(m)

    -- Arena has special knockbacks, don't override them
    if _G.Arena ~= nil then return end

    local kbAction = m.action
    local kbActionArg = m.actionArg
    local ommKbInfo = sOmmKbInfo[kbAction]
    omm_mario_set_action(m, ACT_OMM_AIR_KNOCKBACK, kbAction, 0)
    omm_mario_init_action(m,
        if_then_else(ommKbInfo and ommKbInfo.fvel, ommKbInfo.fvel, m.forwardVel),
        if_then_else(ommKbInfo and ommKbInfo.yvel, ommKbInfo.yvel, 0),
        0, nil, nil
    )
    m.actionState = kbActionArg
end

------------
-- Cancel --
------------

function omm_act_jump_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_double_jump_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_triple_jump_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_flying_triple_jump_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
end

function omm_act_backflip_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
end

function omm_act_long_jump_cancel(m)
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
end

function omm_act_freefall_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_butt_slide_air_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
end

function omm_act_side_flip_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_wall_kick_air_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_water_jump_cancel(m)
    local hold = m.action == ACT_HOLD_WATER_JUMP
    if omm_action_condition(m, hold and (m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT) ~= 0, ACT_FREEFALL, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_b_pressed(m, not hold, ACT_JUMP_KICK, 0) then return end
    if omm_action_b_pressed(m, hold, ACT_AIR_THROW, 0) then return end
    if omm_action_midair_spin(m, not hold) then return end
    if omm_action_spin_air(m, not hold) then return end
    if omm_action_condition(m, m.actionTimer > 30, hold and ACT_HOLD_FREEFALL or ACT_FREEFALL, 0) then return end
end

function omm_act_flying_cancel(m)
    if omm_action_condition(m, omm_data_get_setting_powerups(m) == OMM_SETTING_POWER_UPS_IMPROVED, ACT_OMM_FLYING, 0) then return end
end

function omm_act_ground_pound_cancel(m)
    if omm_action_b_pressed(m, true, ACT_DIVE, 0) then return end
end

function omm_act_jump_kick_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, (m.pos.y - m.floorHeight) >= 200 and (m.flags & MARIO_WING_CAP) ~= 0, ACT_OMM_FLYING, 0) then return end
    if omm_action_midair_spin(m, m.actionTimer >= 16) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
    m.controller.buttonPressed = m.controller.buttonPressed & (~(B_BUTTON))
    m.actionTimer = m.actionTimer + 1
end

function omm_act_burning_air_cancel(m)
    if omm_action_condition(m, m.marioObj.oMarioBurnTimer > 160, ACT_FREEFALL, 0) then return end
end

function omm_act_top_of_pole_jump_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_riding_shell_air_cancel(m)
    if omm_action_z_pressed(m, true, ACT_FREEFALL, 0) then
        mario_stop_riding_object(m)
        spawn_sync_object(id_bhvKoopaShell, E_MODEL_KOOPA_SHELL, m.pos.x, m.pos.y, m.pos.z, function (o) obj_set_face_angle(o, 0, 0, 0) end)
        return
    end

    -- Fixes the Wario/Waluigi offset bug
    if m.character.type == CT_WALUIGI or m.character.type == CT_WARIO then
        local g = omm_data_get_mario(m)
        g.gfxOffset.x = 0
        g.gfxOffset.y = 42
        g.gfxOffset.z = 0
        g.gfxOffset.active = true
    end
end

function omm_act_twirling_cancel(m)
    if omm_action_z_pressed(m, true, ACT_OMM_SPIN_POUND, 0) then return end
end

function omm_act_air_rollout_cancel(m)
    m.actionTimer = m.actionTimer + 1
    omm_action_condition(m, m.actionTimer > 15 or m.actionState == 2, ACT_FREEFALL, 0)
end

function omm_act_lava_boost_cancel(m)
    local g = omm_data_get_mario(m)
    g.airCombo = 0
end

function omm_act_getting_blown_cancel(m)
    m.actionTimer = 0
    m.actionArg = m.actionArg + 1
    if omm_action_condition(m, m.actionArg > 60, ACT_FREEFALL, 0) then return end
end

function omm_act_air_knockback_cancel(m)
    if m.health > 0xFF and m.vel.y < 0 then m.actionTimer = m.actionTimer + 1 end
    if omm_action_condition(m, m.actionTimer > 30, ACT_FREEFALL, 0) then return end
end

function omm_act_soft_bonk_cancel(m)
    local prevAction = m.prevAction
    if (prevAction == ACT_LEDGE_GRAB or
        prevAction == ACT_LEDGE_CLIMB_SLOW_1 or
        prevAction == ACT_LEDGE_CLIMB_SLOW_2 or
        prevAction == ACT_LEDGE_CLIMB_DOWN or
        prevAction == ACT_LEDGE_CLIMB_FAST) then
        omm_mario_set_action(m, ACT_FREEFALL, 0, 0)
        return
    end
    if m.vel.y < 0 then m.actionTimer = m.actionTimer + 1 end
    if omm_action_condition(m, m.actionTimer > 20, ACT_FREEFALL, 0) then return end
end

function omm_act_cappy_bounce_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_cappy_vault_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
    if omm_action_midair_spin(m, true) then return end
    if omm_action_spin_air(m, true) then return end
    if omm_action_condition(m, omm_mario_can_perform_wall_slide(m, true, false, true), ACT_OMM_WALL_SLIDE, 0) then return end
end

function omm_act_roll_air_cancel(m)
    if (m.controller.buttonDown & Z_TRIG) == 0 then
        if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return end
        if omm_action_midair_spin(m, true) then return end
        if omm_action_spin_air(m, true) then return end
        if omm_action_condition(m, m.forwardVel < 45, ACT_FREEFALL, 0) then return end
    end
end

function omm_act_vertical_wind_cancel(m)
    if omm_action_condition(m, m.actionTimer > 15, ACT_FREEFALL, 0) then return end
    m.actionTimer = (m.actionTimer + 1) * b2n[m.vel.y < 0 and m.floor.type ~= SURFACE_VERTICAL_WIND]
end

------------
-- Update --
------------

function omm_act_water_jump(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    local hold = m.action == ACT_HOLD_WATER_JUMP
    local wj = get_water_jump_state(m)

    if m.vel.y <= 0 then
        update_air_without_turn(m)
        m.actionTimer = m.actionTimer + 1
    end

    local step = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)
    if step == AIR_STEP_LANDED then
        omm_mario_set_action(m, wj.endAction, 0, 0)
        if m.playerIndex == 0 then
            set_camera_mode(m.area.camera, m.area.camera.defMode, 1)
        end
        return 0

    elseif step == AIR_STEP_HIT_WALL and not hold and omm_mario_can_perform_wall_slide(m, true, false, true) then
        omm_mario_set_action(m, ACT_OMM_WALL_SLIDE, 0, 0)
        if m.playerIndex == 0 then
            set_camera_mode(m.area.camera, m.area.camera.defMode, 1)
        end
        return 0

    elseif step == AIR_STEP_GRABBED_LEDGE and not hold then
        omm_mario_set_action(m, ACT_LEDGE_GRAB, 0, 0)
        set_character_animation(m, MARIO_ANIM_IDLE_ON_LEDGE)
        if m.playerIndex == 0 then
            set_camera_mode(m.area.camera, m.area.camera.defMode, 1)
        end
        return 0

    elseif step == AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall(m) then
        omm_mario_set_action(m, ACT_LAVA_BOOST, 0, 0)
        return 0
    end

    if wj.animID == CHAR_ANIM_TRIPLE_JUMP then
        play_flip_sounds(m, 2, 8, 20)
    end
    return 0
end

function omm_act_wall_slide(m)
    local wall = m.wall
    if omm_action_not_odyssey_moveset(m, ACT_AIR_HIT_WALL, 0) then return 1 end
    if omm_action_condition(m, wall == nil, ACT_FREEFALL, 0) then play_character_sound(m, CHAR_SOUND_UH) return 1 end
    if omm_action_a_pressed(m, true, ACT_WALL_KICK_AIR, 0) then return omm_mario_cancel_wall_slide(m, 24, 52, 1, false) end
    if omm_action_z_pressed(m, true, ACT_FREEFALL, 0) then return omm_mario_cancel_wall_slide(m, -8, 0, 0, false) and play_character_sound(m, CHAR_SOUND_UH) end
    if omm_action_spin_air(m, true) then return omm_mario_cancel_wall_slide(m, 8, 0, 1, false) end

    local marioGfx = m.marioObj.header.gfx
    set_character_animation(m, CHAR_ANIM_START_WALLKICK)
    play_sound(SOUND_MOVING_TERRAIN_SLIDE + m.terrainSoundAddend, marioGfx.cameraToObject)
    m.particleFlags = m.particleFlags | PARTICLE_DUST

    m.faceAngle.y = s16(0x8000 + atan2s(wall.normal.z, wall.normal.x))
    mario_set_forward_vel(m, 1.0)
    local step = perform_air_step(m, 0)
    -- Get our new wall.
    wall = m.wall
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_FREEFALL_LAND, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_NONE, ACT_FREEFALL, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall(m), ACT_LAVA_BOOST, 1) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL and omm_mario_should_stop_wall_slide(m), ACT_FREEFALL, 0) then return 0 end

    marioGfx.angle.y = atan2s(wall.normal.z, wall.normal.x)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    return 0
end

function omm_act_ground_pound_jump(m)
    if omm_action_not_odyssey_moveset(m, ACT_FREEFALL, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return 1 end
    if omm_action_midair_spin(m, true) then return 1 end
    if omm_action_spin_air(m, true) then return 1 end

    local velY = m.vel.y

    if velY >= 42 then
        local step = perform_air_step(m, 0)
        if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_JUMP_LAND, 0) then return 0 end
    else
        local step = common_air_action_step(m, ACT_JUMP_LAND, CHAR_ANIM_SINGLE_JUMP, AIR_STEP_CHECK_LEDGE_GRAB)
        if omm_action_condition(m, step ~= AIR_STEP_NONE, 0, 0) then return 0 end
    end

    set_character_animation(m, CHAR_ANIM_SINGLE_JUMP)
    local g = omm_data_get_mario(m)
    if (m.actionTimer == 0 or (g.spinYaw ~= 0 and g.spinYaw < 65536)) and velY > 0 then
        g.spinYaw = math_min(g.spinYaw + (128 * velY), 65536)
        m.actionTimer = 1
    else
        g.spinYaw = 0
    end
    m.marioObj.header.gfx.angle.y = m.faceAngle.y + g.spinYaw
    if velY > 0 then
        m.particleFlags = m.particleFlags | PARTICLE_DUST
    end
    return 0
end

function omm_act_roll_air(m)
    if omm_action_not_odyssey_moveset(m, ACT_FREEFALL, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return 1 end
    if omm_action_condition(m, m.forwardVel < 45 and (m.controller.buttonDown & Z_TRIG) == 0, ACT_FREEFALL, 0) then return 1 end

    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_OMM_ROLL, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall(m), ACT_LAVA_BOOST, 1) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL, ACT_BACKWARD_AIR_KB, 0) then
        m.particleFlags = m.particleFlags | PARTICLE_VERTICAL_STAR
        return 0
    end

    omm_mario_update_roll_anim(m)
    return 0
end

function omm_act_spin_air(m)
    if omm_action_not_odyssey_moveset(m, ACT_FREEFALL, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_SPIN_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return 1 end
    if omm_action_condition(m, m.actionTimer >= OMM_MARIO_SPIN_DURATION, ACT_FREEFALL, 0) then return 1 end

    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_JUMP_LAND, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall(m), ACT_LAVA_BOOST, 1) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL and omm_mario_can_perform_wall_slide(m, true, true, false), ACT_OMM_WALL_SLIDE, 0) then return 0 end

    set_character_animation(m, CHAR_ANIM_TWIRL)
    local g = omm_data_get_mario(m)
    local prevSpinYaw = g.spinYaw
    local marioGfx = m.marioObj.header.gfx
    g.spinYaw = s16(g.spinYaw + math_min(0x4714, 0x400 * (OMM_MARIO_SPIN_DURATION - m.actionTimer)))
    if g.spinYaw < prevSpinYaw then play_sound(SOUND_ACTION_SPIN, marioGfx.cameraToObject) end
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.actionTimer = if_then_else(g.spinTimer > 0, 0, m.actionTimer + 1)
    g.spinTimer = 0
    return 0
end

function omm_act_spin_jump(m)
    if omm_action_not_odyssey_moveset(m, ACT_FREEFALL, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_SPIN_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return 1 end

    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_JUMP_LAND, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall(m), ACT_LAVA_BOOST, 1) then return 0 end
    if omm_action_condition(m, m.vel.y <= 0.0, ACT_FREEFALL, 0) then return 0 end

    set_character_animation(m, CHAR_ANIM_TWIRL)
    local g = omm_data_get_mario(m)
    local prevSpinYaw = g.spinYaw
    local marioGfx = m.marioObj.header.gfx
    g.spinYaw = s16(g.spinYaw + math_min(0x45C0, 0x400 * m.vel.y))
    if g.spinYaw < prevSpinYaw then play_sound(SOUND_ACTION_SPIN, marioGfx.cameraToObject) end
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.particleFlags = m.particleFlags | PARTICLE_SPARKLES
    return 0
end

function omm_act_spin_pound(m)
    if omm_action_not_odyssey_moveset(m, ACT_FREEFALL, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_DIVE, 0) then return 1 end
    local marioGfx = m.marioObj.header.gfx
    marioGfx.angle.x = 0
    marioGfx.angle.y = m.faceAngle.y
    marioGfx.angle.z = 0

    mario_set_forward_vel(m, 0)
    local step = perform_air_step(m, 0)
    if step == AIR_STEP_LANDED then
        omm_mario_set_action(m, ACT_OMM_SPIN_POUND_LAND, m.actionArg, 0)
        play_mario_heavy_landing_sound(m, SOUND_ACTION_TERRAIN_HEAVY_LANDING)
        m.particleFlags = m.particleFlags | PARTICLE_MIST_CIRCLE | PARTICLE_HORIZONTAL_STAR
        if m.playerIndex == 0 then set_camera_shake_from_hit(SHAKE_GROUND_POUND) end
        return 0
    end

    set_character_animation(m, CHAR_ANIM_TWIRL)
    local g = omm_data_get_mario(m)
    local prevSpinYaw = g.spinYaw
    g.spinYaw = s16(g.spinYaw + 0x4000)
    if g.spinYaw < prevSpinYaw then play_sound(SOUND_ACTION_SIDE_FLIP_UNK, marioGfx.cameraToObject) end
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.particleFlags = m.particleFlags | PARTICLE_DUST
    return 0
end

function omm_act_midair_spin(m)
    if omm_action_not_odyssey_moveset(m, ACT_FREEFALL, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_JUMP_KICK, 0) then return 1 end

    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_JUMP_LAND, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall(m), ACT_LAVA_BOOST, 1) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL and omm_mario_can_perform_wall_slide(m, true, true, false), ACT_OMM_WALL_SLIDE, 0) then return 0 end

    if m.actionTimer == 8 then
        if m.prevAction == ACT_DOUBLE_JUMP then
            set_character_animation(m, CHAR_ANIM_DOUBLE_JUMP_FALL)
            m.prevAction = m.action
            m.action = ACT_DOUBLE_JUMP
            m.actionArg = 0
            m.actionState = 1
            m.actionTimer = 1
            m.flags = m.flags | MARIO_ACTION_SOUND_PLAYED | MARIO_MARIO_SOUND_PLAYED
        else
            set_character_animation(m, CHAR_ANIM_GENERAL_FALL)
            omm_mario_set_action(m, ACT_FREEFALL, 0, 0)
        end
    else
        set_character_animation(m, CHAR_ANIM_TWIRL)
        m.actionTimer = m.actionTimer + 1
        m.marioObj.header.gfx.angle.y = m.faceAngle.y - s16(m.actionTimer * 0x2000)
        m.marioBodyState.handState = MARIO_HAND_FISTS
    end
    return 0
end

function omm_act_cappy_bounce(m)
    if m.vel.y < 0 then
        set_character_animation(m, CHAR_ANIM_DOUBLE_JUMP_FALL)
        m.action = ACT_DOUBLE_JUMP
        m.prevAction = ACT_DOUBLE_JUMP
        m.actionArg = 0
        m.actionState = 1
        m.actionTimer = 1
        m.flags = m.flags | MARIO_ACTION_SOUND_PLAYED | MARIO_MARIO_SOUND_PLAYED
        return 1
    end

    m.actionTimer = m.actionTimer + 1
    local step = common_air_action_step(m, ACT_DOUBLE_JUMP_LAND, CHAR_ANIM_DOUBLE_JUMP_RISE, AIR_STEP_CHECK_LEDGE_GRAB)
    if omm_action_condition(m, step ~= AIR_STEP_NONE, 0, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL and omm_mario_can_perform_wall_slide(m, true, true, false), ACT_OMM_WALL_SLIDE, 0) then return 0 end
    return 0
end

function omm_act_rainbow_spin(m)
    if omm_action_not_odyssey_moveset(m, ACT_JUMP_KICK, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, (m.pos.y - m.floorHeight) >= 200 and (m.flags & MARIO_WING_CAP) ~= 0, ACT_FLYING, 0) then return 1 end
    if omm_action_midair_spin(m, m.actionTimer >= 16) then return 1 end
    m.controller.buttonPressed = m.controller.buttonPressed & (~(B_BUTTON))
    m.actionTimer = m.actionTimer + 1

    update_air_without_turn(m)
    local step = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_FREEFALL_LAND, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL and omm_mario_can_perform_wall_slide(m, true, true, false), ACT_OMM_WALL_SLIDE, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall(m), ACT_LAVA_BOOST, 1) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_GRABBED_LEDGE, ACT_LEDGE_GRAB, 0) then return 0 end

    if omm_data_get_setting_anims(m) == OMM_SETTING_ANIMS_ON then
        local frame = set_character_animation(m, MARIO_ANIM_OMM_CAPPY_RAINBOW_SPIN)
        if frame < 20 then m.flags = m.flags | MARIO_KICKING end
    else
        local frame = set_character_anim_with_accel(m, CHAR_ANIM_FINAL_BOWSER_RAISE_HAND_SPIN, 0x18000)
        mario_anim_clamp(m.marioObj.header.gfx.animInfo, 74, 94)
        if frame < 94 then m.flags = m.flags | MARIO_KICKING end
    end
    m.marioBodyState.punchState = 0
    return 0
end

function omm_act_flying(m)
    if omm_action_condition(m, omm_data_get_setting_powerups(m) ~= OMM_SETTING_POWER_UPS_IMPROVED, ACT_FLYING, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 1) then omm_mario_set_default_camera(m) return 1 end
    if omm_action_condition(m, (m.flags & MARIO_WING_CAP) == 0, ACT_FREEFALL, 0) then omm_mario_set_default_camera(m) return 1 end
    omm_mario_set_flying_camera(m)

    local marioGfx = m.marioObj.header.gfx
    local controller = m.controller

    -- Angles
    local ax = s16((controller.stickY / 64) * -0x3000)
    local ay = s16((controller.stickX / 64) * -0x0200)
    local az = s16((controller.stickX / 64) *  0x3000)
    m.faceAngle.x = ax - approach_s32(s16(ax - m.faceAngle.x), 0, 400, 400)
    m.faceAngle.y = ay                       + m.faceAngle.y
    m.faceAngle.z = az - approach_s32(s16(az - m.faceAngle.z), 0, 800, 800)

    -- Braking and targeting
    if (controller.buttonDown & B_BUTTON) ~= 0 then
        m.actionState = 0
        m.forwardVel = math_max(math_abs(m.forwardVel) - 2, 0)
        if m.forwardVel ~= 0 then
            mario_anim_reset(marioGfx.animInfo)
            m.particleFlags = m.particleFlags | PARTICLE_DUST
        end
        m.faceAngle.z = m.faceAngle.z * m.forwardVel / 60
        set_character_animation(m, CHAR_ANIM_FALL_FROM_SLIDE_KICK)

    -- Flying
    else
        m.forwardVel = math_min(math_abs(m.forwardVel) + 1, 60)
        if m.actionState < 2 then
            local frame = set_character_animation(m, CHAR_ANIM_FORWARD_SPINNING_FLIP)
            if frame == 0 then
                play_sound(SOUND_ACTION_SPIN, marioGfx.cameraToObject)
            end
            if frame >= 20 then
                m.actionState = 1
            end
            if frame >= m.marioObj.header.gfx.animInfo.curAnim.loopEnd - 1 then
                set_character_animation(m, CHAR_ANIM_WING_CAP_FLY)
                m.actionState = 2
            end
        end
    end

    -- Velocity
    m.vel.x = m.forwardVel * coss(m.faceAngle.x) * sins(m.faceAngle.y)
    m.vel.y = m.forwardVel * sins(m.faceAngle.x)
    m.vel.z = m.forwardVel * coss(m.faceAngle.x) * coss(m.faceAngle.y)
    m.slideVelX = m.vel.x
    m.slideVelZ = m.vel.z

    -- Step
    local step = perform_air_step(m, 0)
    if step == AIR_STEP_LANDED then
        m.faceAngle.x = 0
        omm_mario_set_action(m, ACT_DIVE_SLIDE, 0, 0)
        set_character_animation(m, CHAR_ANIM_DIVE)
        set_anim_to_frame(m, 7)
        omm_mario_set_default_camera(m)
        return 0
    elseif step == AIR_STEP_HIT_WALL then
        if m.wall ~= nil then
            m.faceAngle.x = 0
            m.vel.y = math_min(0, m.vel.y)
            mario_set_forward_vel(m, -16)
            play_sound(if_then_else((m.flags & MARIO_METAL_CAP) ~= 0, SOUND_ACTION_METAL_BONK, SOUND_ACTION_BONK), marioGfx.cameraToObject)
            m.particleFlags = m.particleFlags | PARTICLE_VERTICAL_STAR
            omm_mario_set_action(m, ACT_BACKWARD_AIR_KB, 0, 0)
            omm_mario_set_default_camera(m)
            return 0
        end
    elseif step == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
        return 0
    end

    -- Gfx and sound
    marioGfx.angle.x = -m.faceAngle.x
    marioGfx.angle.y =  m.faceAngle.y
    marioGfx.angle.z =  m.faceAngle.z
    play_sound(SOUND_MOVING_FLYING, marioGfx.cameraToObject)
    adjust_sound_for_speed(m)
    return 0
end

function omm_act_cappy_vault(m)
    m.actionTimer = m.actionTimer + 1
    local anim, flip, flip1, flip2, flip3
    if omm_data_get_setting_anims(m) == OMM_SETTING_ANIMS_ON then
        anim = MARIO_ANIM_OMM_CAPPY_VAULT
        flip = SOUND_ACTION_SIDE_FLIP_UNK
        flip1 = 6
        flip2 = 6
        flip3 = 6
    else
        anim = CHAR_ANIM_TRIPLE_JUMP
        flip = SOUND_ACTION_SPIN
        flip1 = 2
        flip2 = 8
        flip3 = 20
    end

    local step = common_air_action_step(m, ACT_DOUBLE_JUMP_LAND, anim, AIR_STEP_CHECK_LEDGE_GRAB)
    if omm_action_condition(m, step ~= AIR_STEP_NONE, 0, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL and omm_mario_can_perform_wall_slide(m, true, true, false), ACT_OMM_WALL_SLIDE, 0) then return 0 end
    if is_anim_past_frame(m, flip1) == 1 or is_anim_past_frame(m, flip2) == 1 or is_anim_past_frame(m, flip3) == 1 then
        play_sound(flip, m.marioObj.header.gfx.cameraToObject)
    end
    return 0
end

function omm_act_cappy_throw_airborne(m)
    local isOdysseyMoveset = omm_is_odyssey_moveset(m)
    if omm_action_z_pressed(m, isOdysseyMoveset, ACT_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, isOdysseyMoveset, ACT_JUMP_KICK, 0) then return 1 end
    if omm_action_midair_spin(m, isOdysseyMoveset) then return 1 end
    if omm_action_spin_air(m, isOdysseyMoveset) then return 1 end

    local step = common_air_action_step(m, ACT_FREEFALL_LAND, m.marioObj.header.gfx.animInfo.animID, 0)
    if omm_action_condition(m, omm_mario_update_cappy_throw_anim(m), ACT_FREEFALL, 0) then return 0 end
    if omm_action_condition(m, step ~= AIR_STEP_NONE, 0, 0) then return 0 end
    return 0
end

function omm_act_air_knockback(m)
    local kbAction = m.actionArg
    if omm_action_not_odyssey_moveset(m, kbAction, 0) then return 1 end

    -- Knockback sound
    play_character_sound_if_no_flag(m, if_then_else(math.random() < 0.5, CHAR_SOUND_DOH, CHAR_SOUND_UH), MARIO_MARIO_SOUND_PLAYED)

    -- Bonks from ledge grabs are shorter
    if (m.prevAction == ACT_LEDGE_GRAB or
        m.prevAction == ACT_LEDGE_CLIMB_SLOW_1 or
        m.prevAction == ACT_LEDGE_CLIMB_SLOW_2 or
        m.prevAction == ACT_LEDGE_CLIMB_DOWN or
        m.prevAction == ACT_LEDGE_CLIMB_FAST) then
        m.actionTimer = math_max(m.actionTimer, 15)
    end

    -- Perform step
    mario_set_forward_vel(m, m.forwardVel * 0.95)
    local ommKbInfo = sOmmKbInfo[kbAction]
    local step = perform_air_step(m, 0)
    if step == AIR_STEP_NONE then
        set_character_animation(m, ommKbInfo.animID)
        if m.health > 0xFF and m.actionTimer >= 30 + (15 * b2n[ommKbInfo.isForward]) then
            set_character_animation(m, CHAR_ANIM_GENERAL_FALL)
            omm_mario_set_action(m, ACT_FREEFALL, 0, 0)
            return 1
        end
        m.actionTimer = m.actionTimer + 1
    elseif step == AIR_STEP_LANDED then
        omm_mario_set_action(m, ommKbInfo.endAction, m.actionState, 0)
    elseif step == AIR_STEP_HIT_WALL then
        set_character_animation(m, CHAR_ANIM_BACKWARD_AIR_KB)
        mario_bonk_reflection(m, 0)
        mario_set_forward_vel(m, -m.forwardVel)
    elseif step == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
    end

    return 0
end
