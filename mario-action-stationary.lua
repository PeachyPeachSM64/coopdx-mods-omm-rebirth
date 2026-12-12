-- Local variables for globally defined variables and functions --
local math_min, math_max, if_then_else, s16 =
      math.min, math.max, if_then_else, s16
------------------------------------------------------------------

----------
-- Init --
----------

function omm_act_ground_pound_land_init(m)
    omm_mario_init_action(m, 0, 0, 0, nil, nil)
end

function omm_act_spin_ground_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, 0, nil, nil)
end

------------
-- Cancel --
------------

function omm_act_idle_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_panting_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_coughing_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_shivering_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_standing_against_wall_cancel(m)
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_in_quicksand_cancel(m)
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_crouching_cancel(m)
    if omm_action_b_pressed(m, true, ACT_OMM_ROLL, 0) then return end
end

function omm_act_crawling_cancel(m)
    if omm_action_b_pressed(m, true, ACT_OMM_ROLL, 0) then return end
end

function omm_act_braking_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_jump_land_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_double_jump_land_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_side_flip_land_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_freefall_land_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_triple_jump_land_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_backflip_land_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_long_jump_land_stop_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

function omm_act_ground_pound_land_cancel(m)
    if omm_action_a_pressed(m, true, ACT_OMM_GROUND_POUND_JUMP, 0) then return end
    if omm_action_b_pressed(m, true, ACT_OMM_ROLL, 0) then return end
    if omm_action_spin_ground(m, true) then return end
end

------------
-- Update --
------------

function omm_act_spin_pound_land(m)
    if omm_action_not_odyssey_moveset(m, ACT_GROUND_POUND_LAND, 0) then return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_GROUND_POUND_JUMP, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_ROLL, 0) then return 1 end
    if omm_action_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_FREEFALL, 0) then return 1 end
    if omm_action_condition(m, (m.input & INPUT_UNKNOWN_10) ~= 0, ACT_SHOCKWAVE_BOUNCE, 0) then return 1 end
    landing_step(m, CHAR_ANIM_GENERAL_LAND, ACT_IDLE)
    return 0
end

function omm_act_spin_ground(m)
    if omm_action_not_odyssey_moveset(m, ACT_IDLE, 0) then return 1 end
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_SPIN_JUMP, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_MOVE_PUNCHING, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_SPIN_AIR, 0) then return 1 end
    if omm_action_condition(m, m.actionTimer >= OMM_MARIO_SPIN_DURATION, ACT_IDLE, 0) then return 1 end

    local step = perform_ground_step(m)
    if omm_action_condition(m, step == GROUND_STEP_LEFT_GROUND, ACT_OMM_SPIN_AIR, 0) then return 0 end

    mario_set_forward_vel(m, math_max(0, m.forwardVel - 1.0))
    set_character_animation(m, CHAR_ANIM_TWIRL)
    local marioGfx = m.marioObj.header.gfx
    play_sound(SOUND_MOVING_TERRAIN_SLIDE + m.terrainSoundAddend, marioGfx.cameraToObject)

    local g = omm_data_get_mario(m)
    g.spinYaw = s16(g.spinYaw + math_min(0x31E9, 0x280 * (OMM_MARIO_SPIN_DURATION - m.actionTimer)))
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.particleFlags = m.particleFlags | PARTICLE_DUST
    m.actionTimer = if_then_else(g.spinTimer > 0, 0, m.actionTimer + 1)
    g.spinTimer = 0
    return 0
end

function omm_act_first_person(m)
    if omm_action_condition(m, m.playerIndex == 0 and omm_data_get_setting_camera(m) == OMM_SETTING_CAMERA_OFF, ACT_FREEFALL, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_FREEFALL, 0) then return 1 end
    stationary_ground_step(m)
    set_character_animation(m, CHAR_ANIM_FIRST_PERSON)
    return 0
end
