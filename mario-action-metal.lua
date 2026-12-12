-- Local variables for globally defined variables and functions --
local math_min, math_max, math_abs, math_sqrt, coss, atan2s, vec3f_copy, if_then_else, clamp, relerp, s16 =
      math.min, math.max, math.abs, math.sqrt, coss, atan2s, vec3f_copy, if_then_else, clamp, relerp, s16
------------------------------------------------------------------

local function omm_metal_water_get_mario_y_vel_based_on_fspeed(m, velY, multiplier)
    return velY + multiplier * m.forwardVel
end

local function omm_metal_water_update_walking_speed(m)
    mario_set_forward_vel(m, approach_f32(m.forwardVel, OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED * m.intendedMag / 32, 1, 3))
    if m.forwardVel < 0 and (m.input & INPUT_NONZERO_ANALOG) == 0 then
        mario_set_forward_vel(m, 0)
    end

    local handling = relerp(math_abs(m.forwardVel), OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED / 4.0, OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED, 0x2000, 0x800)
    m.faceAngle.y = m.intendedYaw - approach_s32(s16(m.intendedYaw - m.faceAngle.y), 0, handling, handling)
end

local function omm_metal_water_play_step_sound(m, frame1, frame2)
    if is_anim_past_frame(m, frame1) == 1 or is_anim_past_frame(m, frame2) == 1 then
        play_sound(SOUND_ACTION_METAL_STEP_WATER, m.marioObj.header.gfx.cameraToObject)
        m.particleFlags = m.particleFlags | PARTICLE_DUST
    end
end

local function omm_metal_water_set_next_jump(m, jumpAction)
    local g = omm_data_get_mario(m)
    g.metalJumpNext = jumpAction
    g.metalJumpTimer = 8
end

local function omm_metal_water_common_stationary_step(m, animID)
    set_character_animation(m, animID)
    stationary_ground_step(m)
    return is_anim_at_end(m) == 1
end

local function omm_metal_water_common_air_action_step(m, landAction, animID)
    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if step == AIR_STEP_NONE then
        set_character_animation(m, animID)
    elseif step == AIR_STEP_LANDED then
        omm_mario_set_action(m, landAction, 0, 0)
    elseif step == AIR_STEP_HIT_WALL then
        set_character_animation(m, animID)
        if omm_mario_is_wall_sliding(m) then
            if m.forwardVel > 8 then
                local g = omm_data_get_mario(m)
                g.wallSlideAngle = atan2s(m.wall.normal.z, m.wall.normal.x)
                g.wallSlideHeight = m.pos.y
                omm_mario_set_action(m, ACT_OMM_METAL_WATER_WALL_SLIDE, 0, 0)
                return true
            end
        elseif m.forwardVel > 12 then
            mario_bonk_reflection(m, 0)
            m.faceAngle.y = m.faceAngle.y + 0x8000
            m.particleFlags = m.particleFlags | PARTICLE_VERTICAL_STAR
            omm_mario_set_action(m, ACT_OMM_METAL_WATER_BACKWARD_AIR_KB, 0, 0)
            return true
        elseif m.wall ~= nil then
            mario_set_forward_vel(m, 0)
        end
    end
    return false
end

local function omm_metal_water_check_object_grab(m)
    if m.marioObj.collidedObjInteractTypes & INTERACT_GRABBABLE ~= 0 then
        local obj = mario_get_collided_object(m, INTERACT_GRABBABLE)
        local dx = obj.oPosX - m.pos.x
        local dz = obj.oPosZ - m.pos.z
        local dAngleToObject = s16(atan2s(dz, dx) - m.faceAngle.y)
        if dAngleToObject >= -0x2AAA and dAngleToObject <= 0x2AAA then
            m.usedObj = obj
            mario_grab_used_object(m)
            if m.heldObj ~= nil then
                m.marioBodyState.grabPos = GRAB_POS_LIGHT_OBJ
                return true
            end
        end
    end
    return false
end

local function omm_metal_water_update_punch_sequence(m)
    local g = omm_data_get_mario(m)
    if g.metalPunch == 0 then
        m.flags = m.flags | MARIO_PUNCHING
        play_mario_action_sound(m, SOUND_ACTION_METAL_STEP_WATER, 0)
        set_character_animation(m, CHAR_ANIM_FIRST_PUNCH)
        if is_anim_past_end(m) == 1 then
            g.metalPunch = 1
            m.marioBodyState.punchState = (0 << 6) | 4
        end
    elseif g.metalPunch == 1 then
        m.flags = m.flags | MARIO_PUNCHING
        set_character_animation(m, CHAR_ANIM_FIRST_PUNCH_FAST)
        if m.playerIndex == 0 and omm_metal_water_check_object_grab(m) then
            mario_set_forward_vel(m, 0)
            g.metalPunch = 5
            return 0
        end
        if (m.controller.buttonPressed & B_BUTTON) ~= 0 then
            g.metalPunch = 2
            m.flags = m.flags & ~MARIO_ACTION_SOUND_PLAYED
        elseif is_anim_at_end(m) == 1 then
            return m.heldObj ~= nil and ACT_OMM_METAL_WATER_HOLD_IDLE or ACT_OMM_METAL_WATER_IDLE
        end
    elseif g.metalPunch == 2 then
        m.flags = m.flags | MARIO_PUNCHING
        play_mario_action_sound(m, SOUND_ACTION_METAL_STEP_WATER, 0)
        set_character_animation(m, CHAR_ANIM_SECOND_PUNCH)
        if is_anim_past_end(m) == 1 then
            g.metalPunch = 3
            m.marioBodyState.punchState = (1 << 6) | 4
        end
    elseif g.metalPunch == 3 then
        m.flags = m.flags | MARIO_PUNCHING
        set_character_animation(m, CHAR_ANIM_SECOND_PUNCH_FAST)
        if (m.controller.buttonPressed & B_BUTTON) ~= 0 then
            g.metalPunch = 4
            m.flags = m.flags & ~MARIO_ACTION_SOUND_PLAYED
        elseif is_anim_at_end(m) == 1 then
            return m.heldObj ~= nil and ACT_OMM_METAL_WATER_HOLD_IDLE or ACT_OMM_METAL_WATER_IDLE
        end
    elseif g.metalPunch == 4 then
        if (m.flags & MARIO_ACTION_SOUND_PLAYED) == 0 then
            play_mario_action_sound(m, SOUND_ACTION_METAL_JUMP_WATER, 0)
            m.marioBodyState.punchState = (2 << 6) | 6
        end
        if set_character_animation(m, CHAR_ANIM_GROUND_KICK) < 8 then
            m.flags = m.flags | MARIO_KICKING
        elseif is_anim_at_end(m) == 1 then
            return m.heldObj ~= nil and ACT_OMM_METAL_WATER_HOLD_IDLE or ACT_OMM_METAL_WATER_IDLE
        end
    elseif g.metalPunch == 5 then
        set_character_animation(m, CHAR_ANIM_PICK_UP_LIGHT_OBJ)
        if is_anim_at_end(m) == 1 then
            return m.heldObj ~= nil and ACT_OMM_METAL_WATER_HOLD_IDLE or ACT_OMM_METAL_WATER_IDLE
        end
    end
    return 0
end

local function omm_act_metal_water_update(m)

    -- Drown Metal Mario if 0 HP
    if m.health < 0x100 then
        omm_mario_set_action(m, ACT_DROWNING, 0, 0)
        return false
    end

    -- Return to Submerged action if not Metal
    if (m.flags & MARIO_METAL_CAP) == 0 then
        omm_mario_set_action(m, m.heldObj ~= nil and ACT_HOLD_WATER_IDLE or ACT_WATER_IDLE, 0, 0)
        return false
    end

    -- Return to vanilla actions if not Odyssey moveset
    if not omm_is_odyssey_moveset(m) then
        omm_mario_set_action(m, m.heldObj ~= nil and ACT_HOLD_METAL_WATER_FALLING or ACT_METAL_WATER_FALLING, 0, 0)
        return false
    end

    -- Check water jump
    if m.vel.y > 0 and m.pos.y > m.waterLevel - 100 then
        omm_mario_set_action(m, m.heldObj ~= nil and ACT_HOLD_WATER_JUMP or ACT_WATER_JUMP, 0, 0)
        play_sound(SOUND_ACTION_UNKNOWN430, m.marioObj.header.gfx.cameraToObject)
        m.particleFlags = m.particleFlags | PARTICLE_WATER_SPLASH
        vec3s_zero(m.angleVel)
        return false
    end

    -- Water surface
    if m.pos.y > m.waterLevel - OMM_MARIO_WATER_SURFACE_OFFSET then
        if m.floorHeight >= m.waterLevel - OMM_MARIO_WATER_SURFACE_OFFSET then
            transition_submerged_to_walking(m)
            play_sound(SOUND_ACTION_UNKNOWN430, m.marioObj.header.gfx.cameraToObject)
            m.particleFlags = m.particleFlags | PARTICLE_WATER_SPLASH
            return false
        end
        m.pos.y = m.waterLevel - OMM_MARIO_WATER_SURFACE_OFFSET
    end

    -- Jump timer
    local g = omm_data_get_mario(m)
    if g.metalJumpTimer <= 0 then
        g.metalJumpNext = m.heldObj ~= nil and ACT_OMM_METAL_WATER_HOLD_JUMP or ACT_OMM_METAL_WATER_JUMP
    else
        g.metalJumpTimer = g.metalJumpTimer - 1
    end

    -- Punch
    if m.action ~= ACT_OMM_METAL_WATER_PUNCHING then
        g.metalPunch = 0
    end

    -- Other
    g.airCombo = 0
    g.wallSlideJumped = 0
    g.midairSpinTimer = 0
    g.midairSpinCounter = 0
    m.quicksandDepth = 0
    m.marioBodyState.headAngle.y = 0
    m.marioBodyState.headAngle.z = 0
    m.particleFlags = m.particleFlags | PARTICLE_BUBBLE
    m.flags = m.flags & ~(MARIO_PUNCHING | MARIO_KICKING | MARIO_TRIPPING)
    return true
end

function hook_mario_omm_metal_water_action(action, func_f, interactionType)
    hook_mario_action(action, function (m)
        if not omm_act_metal_water_update(m) then return 1 end
        return func_f(m)
    end, interactionType)
end

----------
-- Init --
----------

local METAL_WATER_ACTIONS_VANILLA_TO_OMM = {
    [ACT_METAL_WATER_STANDING] = ACT_OMM_METAL_WATER_IDLE,
    [ACT_HOLD_METAL_WATER_STANDING] = ACT_OMM_METAL_WATER_HOLD_IDLE,
    [ACT_METAL_WATER_WALKING] = ACT_OMM_METAL_WATER_WALKING,
    [ACT_HOLD_METAL_WATER_WALKING] = ACT_OMM_METAL_WATER_HOLD_WALKING,
    [ACT_METAL_WATER_FALLING] = ACT_OMM_METAL_WATER_FREEFALL,
    [ACT_HOLD_METAL_WATER_FALLING] = ACT_OMM_METAL_WATER_HOLD_FREEFALL,
    [ACT_METAL_WATER_FALL_LAND] = ACT_OMM_METAL_WATER_FREEFALL_LAND,
    [ACT_HOLD_METAL_WATER_FALL_LAND] = ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND,
    [ACT_METAL_WATER_JUMP] = ACT_OMM_METAL_WATER_JUMP,
    [ACT_HOLD_METAL_WATER_JUMP] = ACT_OMM_METAL_WATER_HOLD_JUMP,
    [ACT_METAL_WATER_JUMP_LAND] = ACT_OMM_METAL_WATER_JUMP_LAND,
    [ACT_HOLD_METAL_WATER_JUMP_LAND] = ACT_OMM_METAL_WATER_HOLD_JUMP_LAND,
}

function omm_act_metal_water_init(m)
    omm_mario_set_action(m, METAL_WATER_ACTIONS_VANILLA_TO_OMM[m.action], 0, 0)
end

function omm_act_metal_water_jump_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.9, omm_metal_water_get_mario_y_vel_based_on_fspeed(m, 34, 0.12), PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_jump_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_DOUBLE_JUMP)
end

function omm_act_metal_water_double_jump_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.9, omm_metal_water_get_mario_y_vel_based_on_fspeed(m, 42, 0.12), PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_double_jump_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_TRIPLE_JUMP)
end

function omm_act_metal_water_triple_jump_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.9, omm_metal_water_get_mario_y_vel_based_on_fspeed(m, 52, 0.1), PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_triple_jump_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_JUMP)
end

function omm_act_metal_water_backflip_init(m)
    omm_mario_init_action(m, -OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED / 2, 48, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_backflip_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_DOUBLE_JUMP)
end

function omm_act_metal_water_side_flip_init(m)
    omm_mario_init_action(m, OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED / 4, 48, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
    m.faceAngle.y = m.faceAngle.y + 0x8000
end

function omm_act_metal_water_side_flip_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_DOUBLE_JUMP)
end

function omm_act_metal_water_long_jump_init(m)
    omm_mario_init_action(m, m.forwardVel * 1.5, 30, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_long_jump_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_LONG_JUMP)
end

function omm_act_metal_water_freefall_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_DOUBLE_JUMP)
end

function omm_act_metal_water_wall_kick_air_init(m)
    omm_mario_init_action(m, 18, 40, 0, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_punching_init(m)
    omm_mario_init_action(m, math_max(12, m.forwardVel), 0, 0, nil, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_JUMP)
end

function omm_act_metal_water_dive_init(m)
    omm_mario_init_action(m, 14, 20, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_ground_pound_land_init(m)
    omm_mario_init_action(m, 0, 0, 0, nil, nil)
    omm_metal_water_set_next_jump(m, ACT_OMM_METAL_WATER_JUMP)
end

function omm_act_metal_water_ground_pound_jump_init(m)
    omm_mario_init_action(m, 0, 51, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_backward_air_kb_init(m)
    omm_mario_init_action(m, if_then_else(m.prevAction == ACT_OMM_METAL_WATER_BACKWARD_GROUND_KB, m.forwardVel, -16), 16, 0, nil, nil)
end

function omm_act_metal_water_spin_ground_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, 0, nil, nil)
end

function omm_act_metal_water_spin_air_init(m)
    omm_mario_init_action(m, m.forwardVel, 12, 0, nil, nil)
end

function omm_act_metal_water_spin_jump_init(m)
    omm_mario_init_action(m, m.forwardVel, 58, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_spin_pound_land_init(m)
    omm_mario_init_action(m, 0, 0, 0, nil, nil)
end

function omm_act_metal_water_cappy_throw_ground_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, 0, SOUND_ACTION_METAL_STEP_WATER, nil)
    mario_anim_reset(m.marioObj.header.gfx.animInfo)
end

function omm_act_metal_water_cappy_throw_airborne_init(m)
    omm_mario_init_action(m, math_min(m.forwardVel, 4), 12, 0, SOUND_ACTION_METAL_STEP_WATER, nil)
    mario_anim_reset(m.marioObj.header.gfx.animInfo)
end

function omm_act_metal_water_jump_kick_init(m)
    local cappy = omm_cappy_get_object(m)
    m.actionArg = if_then_else(cappy ~= nil and cappy.oSubAction == 1, 1, 0)
end

function omm_act_metal_water_cappy_bounce_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.9, 45, 0, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_cappy_vault_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.9, 46, 0, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_hold_jump_init(m)
    omm_mario_init_action(m, m.forwardVel * 0.9, omm_metal_water_get_mario_y_vel_based_on_fspeed(m, 34, 0.12), PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_JUMP_WATER, nil)
end

function omm_act_metal_water_hold_jump_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
end

function omm_act_metal_water_hold_freefall_land_init(m)
    omm_mario_init_action(m, m.forwardVel, 0, PARTICLE_MIST_CIRCLE, SOUND_ACTION_METAL_LAND_WATER, nil)
end

------------
-- Update --
------------

function omm_act_metal_water_idle(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_START_CROUCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if omm_metal_water_common_stationary_step(m, CHAR_ANIM_IDLE_HEAD_LEFT + m.actionState) then
        m.actionState = (m.actionState + 1) % 3
    end
    return 0
end

function omm_act_metal_water_first_person(m)
    local animID = is_anim_at_end(m) and CHAR_ANIM_FIRST_PERSON or m.marioObj.header.gfx.animInfo.animID
    omm_metal_water_common_stationary_step(m, animID)
    return 0
end

function omm_act_metal_water_walking(m)
    if omm_action_za_pressed(m, m.forwardVel >= OMM_MARIO_METAL_WATER_LONG_JUMP_MIN_VEL, ACT_OMM_METAL_WATER_LONG_JUMP, 0) then return 1 end
    if omm_action_a_pressed(m, analog_stick_held_back(m) == 1 and m.forwardVel >= OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED / 4, ACT_OMM_METAL_WATER_SIDE_FLIP, 0) then m.faceAngle.y = 0x8000 + m.intendedYaw return 1 end
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, (m.forwardVel >= OMM_MARIO_METAL_WATER_LONG_JUMP_MIN_VEL or g.metalJumpNext == ACT_OMM_METAL_WATER_LONG_JUMP) and (m.controller.buttonDown & Z_TRIG) ~= 0, ACT_OMM_METAL_WATER_LONG_JUMP, 0) then return 1 end
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_START_CROUCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    omm_metal_water_update_walking_speed(m)
    local pos = { x = m.pos.x, y = m.pos.y, z = m.pos.z }
    local step = perform_ground_step(m)
    if omm_action_condition(m, step == GROUND_STEP_LEFT_GROUND, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 0 end
    if omm_action_condition(m, m.forwardVel == 0, ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    if step == GROUND_STEP_HIT_WALL then
        mario_set_forward_vel(m, math_min(m.forwardVel, OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED / 4))
        if m.wall == nil then
            set_character_animation(m, CHAR_ANIM_PUSHING)
            omm_metal_water_play_step_sound(m, 6, 18)
        else
            local wallAngle = atan2s(m.wall.normal.z, m.wall.normal.x)
            local dWallAngle = s16(wallAngle - m.faceAngle.y)
            if math_abs(dWallAngle) >= 0x7200 then
                set_character_animation(m, CHAR_ANIM_PUSHING)
                omm_metal_water_play_step_sound(m, 6, 18)
            else
                local animAccel = 2 * math_sqrt((m.pos.x - pos.x)^2 + (m.pos.z - pos.z)^2)
                set_character_anim_with_accel(m, CHAR_ANIM_SIDESTEP_LEFT + if_then_else(dWallAngle < 0, 1, 0), 0x10000 * animAccel)
                omm_metal_water_play_step_sound(m, 20, 20)
                m.marioObj.header.gfx.angle.y = wallAngle + 0x8000
            end
        end
    else
        set_character_anim_with_accel(m, CHAR_ANIM_WALKING, 0x10000 * math_max(0.1, (m.forwardVel / 4.0)))
        omm_metal_water_play_step_sound(m, 10, 49)
    end
    return 0
end

function omm_act_metal_water_start_crouching(m)
    if omm_action_a_pressed(m, m.forwardVel >= OMM_MARIO_METAL_WATER_LONG_JUMP_MIN_VEL and (m.controller.buttonDown & Z_TRIG) ~= 0, ACT_OMM_METAL_WATER_LONG_JUMP, 0) then return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_BACKFLIP, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    mario_set_forward_vel(m, math_max(0, m.forwardVel - 2))
    perform_ground_step(m)
    m.pos.y = m.floorHeight
    m.vel.y = 0
    local marioGfx = m.marioObj.header.gfx
    vec3f_copy(marioGfx.pos, m.pos)
    vec3s_set(marioGfx.angle, 0, m.faceAngle.y, 0)

    set_character_animation(m, CHAR_ANIM_START_CROUCHING)
    if m.forwardVel > 0 then m.particleFlags = m.particleFlags | PARTICLE_DUST end
    if omm_action_condition(m, m.forwardVel == 0 and is_anim_at_end(m) == 1, ACT_OMM_METAL_WATER_CROUCHING, 0) then return 0 end
    return 0
end

function omm_act_metal_water_crouching(m)
    if omm_action_condition(m, (m.controller.buttonDown & Z_TRIG) == 0, ACT_OMM_METAL_WATER_STOP_CROUCHING, 0) then return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_BACKFLIP, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_START_CRAWLING, 0) then return 1 end

    omm_metal_water_common_stationary_step(m, CHAR_ANIM_CROUCHING)
    return 0
end

function omm_act_metal_water_stop_crouching(m)
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_BACKFLIP, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_STOP_CROUCHING), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_start_crawling(m)
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_START_CRAWLING), ACT_OMM_METAL_WATER_CRAWLING, 0) then return 0 end
    return 0
end

function omm_act_metal_water_crawling(m)
    if omm_action_condition(m, (m.controller.buttonDown & Z_TRIG) == 0, ACT_OMM_METAL_WATER_STOP_CRAWLING, 0) then return 1 end
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    m.intendedMag = m.intendedMag / 8
    omm_metal_water_update_walking_speed(m)
    local step = perform_ground_step(m)
    if omm_action_condition(m, step == GROUND_STEP_LEFT_GROUND, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 0 end
    if omm_action_condition(m, m.forwardVel == 0, ACT_OMM_METAL_WATER_STOP_CRAWLING, 0) then return 0 end

    set_character_anim_with_accel(m, CHAR_ANIM_CRAWLING, m.forwardVel * 0x20000)
    omm_metal_water_play_step_sound(m, 26, 79)
    m.pos.y = m.floorHeight
    return 0
end

function omm_act_metal_water_stop_crawling(m)
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_STOP_CRAWLING), ACT_OMM_METAL_WATER_CROUCHING, 0) then return 0 end
    return 0
end

function omm_act_metal_water_jump(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_JUMP_LAND, CHAR_ANIM_SINGLE_JUMP), 0, 0) then return 0 end
    return 0
end

function omm_act_metal_water_jump_land(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_LAND_FROM_SINGLE_JUMP), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_double_jump(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND, if_then_else(m.vel.y > 0, CHAR_ANIM_DOUBLE_JUMP_RISE, CHAR_ANIM_DOUBLE_JUMP_FALL)), 0, 0) then return 0 end
    return 0
end

function omm_act_metal_water_double_jump_land(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_LAND_FROM_DOUBLE_JUMP), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_triple_jump(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND, CHAR_ANIM_TRIPLE_JUMP), 0, 0) then return 0 end
    play_flip_sounds(m, 2, 8, 20)
    return 0
end

function omm_act_metal_water_triple_jump_land(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_TRIPLE_JUMP_LAND), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_backflip(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_JUMP_LAND, CHAR_ANIM_BACKFLIP), 0, 0) then return 0 end
    play_flip_sounds(m, 2, 3, 17)
    return 0
end

function omm_act_metal_water_backflip_land(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_TRIPLE_JUMP_LAND), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_side_flip(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_JUMP_LAND, CHAR_ANIM_SLIDEFLIP), 0, 0) then return 0 end
    local marioGfx = m.marioObj.header.gfx
    if is_anim_past_frame(m, 6) == 1 then play_sound(SOUND_ACTION_SIDE_FLIP_UNK, marioGfx.cameraToObject) end
    marioGfx.angle.y = m.faceAngle.y + 0x8000
    return 0
end

function omm_act_metal_water_side_flip_land(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_SLIDEFLIP_LAND), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_long_jump(m)
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_LONG_JUMP_LAND, CHAR_ANIM_SLOW_LONGJUMP), 0, 0) then return 0 end
    return 0
end

function omm_act_metal_water_long_jump_land(m)
    local g = omm_data_get_mario(m)
    if omm_action_za_pressed(m, m.forwardVel > 8, g.metalJumpNext, 0) then return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_JUMP, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if (m.input & INPUT_NONZERO_ANALOG) == 0 then
        mario_set_forward_vel(m, math_max(0, m.forwardVel - 2))
    else
        mario_set_forward_vel(m, approach_f32(m.forwardVel, 0, 1.5, 1.5))
    end
    perform_ground_step(m)
    m.pos.y = m.floorHeight
    m.vel.y = 0
    local marioGfx = m.marioObj.header.gfx
    vec3f_copy(marioGfx.pos, m.pos)
    vec3s_set(marioGfx.angle, 0, m.faceAngle.y, 0)

    set_character_animation(m, CHAR_ANIM_CROUCHING)
    if m.forwardVel > 0 then m.particleFlags = m.particleFlags | PARTICLE_DUST end
    if omm_action_condition(m, m.forwardVel == 0, ACT_OMM_METAL_WATER_STOP_CROUCHING, 0) then return 0 end
    return 0
end

function omm_act_metal_water_freefall(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_FREEFALL_LAND, CHAR_ANIM_GENERAL_FALL), 0, 0) then return 0 end
    return 0
end

function omm_act_metal_water_freefall_land(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_GENERAL_LAND), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_wall_slide(m)
    if omm_action_condition(m, m.wall == nil, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_WALL_KICK_AIR, 0) then return omm_mario_cancel_wall_slide(m, 16, 36, 1, true) end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return omm_mario_cancel_wall_slide(m, -8, 0, 0, true) end
    if omm_action_metal_spin_air(m, true) then return omm_mario_cancel_wall_slide(m, 8, 0, 1, true) end

    local marioGfx = m.marioObj.header.gfx
    set_character_animation(m, CHAR_ANIM_START_WALLKICK)
    play_sound(SOUND_MOVING_TERRAIN_SLIDE + SOUND_TERRAIN_STONE, marioGfx.cameraToObject)
    m.particleFlags = m.particleFlags | PARTICLE_DUST

    m.faceAngle.y = s16(0x8000 + atan2s(m.wall.normal.z, m.wall.normal.x))
    mario_set_forward_vel(m, 1.0)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_OMM_METAL_WATER_FREEFALL_LAND, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_NONE, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL and not omm_mario_is_wall_sliding(m), ACT_OMM_METAL_WATER_FREEFALL, 0) then return 0 end
    if omm_action_condition(m, m.wall == nil, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 0 end

    marioGfx.angle.y = atan2s(m.wall.normal.z, m.wall.normal.x)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    return 0
end

function omm_act_metal_water_wall_kick_air(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_JUMP_LAND, CHAR_ANIM_SLIDEJUMP), 0, 0) then return 0 end
    return 0
end

function omm_act_metal_water_punching(m)
    local g = omm_data_get_mario(m)
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_OMM_METAL_WATER_FREEFALL, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_a_pressed(m, m.heldObj == nil, g.metalJumpNext, 0) then return 1 end
    if omm_action_off_floor(m, true, m.heldObj ~= nil and ACT_OMM_METAL_WATER_HOLD_FREEFALL or ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    mario_set_forward_vel(m, approach_f32(clamp(m.forwardVel, -OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED, OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED), 0, 1.5, 1))
    perform_ground_step(m)
    local action = omm_metal_water_update_punch_sequence(m)
    if omm_action_condition(m, action ~= 0, action, 0) then return 0 end
    if m.forwardVel ~= 0 then m.particleFlags = m.particleFlags | PARTICLE_DUST end
    return 0
end

function omm_act_metal_water_jump_kick(m)
    if m.actionState == 0 then
        mario_set_forward_vel(m, math_min(m.forwardVel, 8))
        m.vel.y = 25 + 5 * m.actionArg
        mario_anim_reset(m.marioObj.header.gfx.animInfo)
        m.actionTimer = 0
        m.actionState = 1
        m.particleFlags = m.particleFlags | PARTICLE_MIST_CIRCLE
        play_sound(SOUND_ACTION_METAL_JUMP_WATER, m.marioObj.header.gfx.cameraToObject)
    end

    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    m.controller.buttonPressed = m.controller.buttonPressed & ~B_BUTTON
    m.actionTimer = m.actionTimer + 1

    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_OMM_METAL_WATER_FREEFALL_LAND, 0) then return 0 end
    if omm_action_condition(m, step == AIR_STEP_HIT_WALL, 0, 0) then mario_set_forward_vel(m, 0) end

    if m.actionArg == 1 then
        if omm_data_get_setting_anims(m) == OMM_SETTING_ANIMS_ON then
            local frame = set_character_animation(m, MARIO_ANIM_OMM_CAPPY_RAINBOW_SPIN)
            if frame < 20 then m.flags = m.flags | MARIO_KICKING end
        else
            local frame = set_character_anim_with_accel(m, CHAR_ANIM_FINAL_BOWSER_RAISE_HAND_SPIN, 0x18000)
            mario_anim_clamp(m.marioObj.header.gfx.animInfo, 74, 94)
            if frame < 94 then m.flags = m.flags | MARIO_KICKING end
        end
        m.marioBodyState.punchState = 0
    else
        local frame = set_character_animation(m, CHAR_ANIM_AIR_KICK)
        if frame < 1 then m.marioBodyState.punchState = ((2 << 6) | 6) end
        if frame < 8 then m.flags = m.flags | MARIO_KICKING end
    end
    return 0
end

function omm_act_metal_water_dive(m)
    set_character_animation(m, CHAR_ANIM_DIVE)
    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if step == AIR_STEP_NONE then
        m.faceAngle.x = math_max(m.faceAngle.x - 0x200 * if_then_else(m.vel.y < 0, 1, 0), -0x2AAA)
        m.marioObj.header.gfx.angle.x = -m.faceAngle.x
    elseif step == AIR_STEP_LANDED then
        m.faceAngle.x = 0
        play_sound(SOUND_ACTION_METAL_LAND_WATER, m.marioObj.header.gfx.cameraToObject)
        omm_mario_set_action(m, ACT_OMM_METAL_WATER_FREEFALL_LAND, 0, 0)
    elseif step == AIR_STEP_HIT_WALL then
        mario_bonk_reflection(m, 1)
        m.faceAngle.x = 0
        m.vel.y = math_min(0, m.vel.y)
        m.particleFlags = m.particleFlags | PARTICLE_VERTICAL_STAR
        omm_mario_set_action(m, ACT_OMM_METAL_WATER_BACKWARD_AIR_KB, 0, 0)
    end
    return 0
end

function omm_act_metal_water_ground_pound(m)
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_DIVE, 0) then return 1 end

    if m.actionState == 0 then
        m.pos.y = math_min(m.pos.y + math_max(0, 20 - 2 * m.actionTimer), m.ceilHeight - 160)
        vec3f_copy(m.marioObj.header.gfx.pos, m.pos)
        mario_set_forward_vel(m, 0)
        set_character_animation(m, if_then_else(m.actionArg == 0, CHAR_ANIM_START_GROUND_POUND, CHAR_ANIM_TRIPLE_JUMP_GROUND_POUND))
        if m.actionTimer == 0 then
            play_sound(SOUND_ACTION_SPIN, m.marioObj.header.gfx.cameraToObject)
        end
        if m.actionTimer >= m.marioObj.header.gfx.animInfo.curAnim.loopEnd + 5 then
            m.vel.y = -48
            m.actionState = 1
        end
        m.actionTimer = m.actionTimer + 1
    else
        m.vel.y = -48
        mario_set_forward_vel(m, 0)
        set_character_animation(m, CHAR_ANIM_GROUND_POUND)
        m.particleFlags = m.particleFlags | PARTICLE_PLUNGE_BUBBLE
        local step = perform_air_step(m, 0)
        if step == AIR_STEP_LANDED then
            play_sound(SOUND_ACTION_METAL_LAND_WATER, m.marioObj.header.gfx.cameraToObject)
            m.particleFlags = m.particleFlags | PARTICLE_MIST_CIRCLE | PARTICLE_HORIZONTAL_STAR
            omm_mario_set_action(m, ACT_OMM_METAL_WATER_GROUND_POUND_LAND, 0, 0)
            if m.playerIndex == 0 then set_camera_shake_from_hit(SHAKE_GROUND_POUND) end
        end
    end
    return 0
end

function omm_act_metal_water_ground_pound_land(m)
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND_JUMP, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_GROUND_POUND_LANDING), ACT_OMM_METAL_WATER_GROUND_POUND_LAND_STOP, 0) then return 0 end
    return 0
end

function omm_act_metal_water_ground_pound_land_stop(m)
    local g = omm_data_get_mario(m)
    if omm_action_a_pressed(m, true, g.metalJumpNext, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_STOP_SLIDE), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_ground_pound_jump(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

    if m.vel.y >= 30 then
        local step = perform_air_step(m, 0)
        if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_OMM_METAL_WATER_JUMP_LAND, 0) then return 0 end
    else
        local shouldBreak = omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_JUMP_LAND, CHAR_ANIM_SINGLE_JUMP)
        if omm_action_condition(m, shouldBreak, 0, 0) then return 0 end
    end

    local g = omm_data_get_mario(m)
    set_character_animation(m, CHAR_ANIM_SINGLE_JUMP)
    if (m.actionTimer == 0 or (g.spinYaw ~= 0 and g.spinYaw < 65536)) and m.vel.y > 0 then
        g.spinYaw = math_min(g.spinYaw + (128 * m.vel.y), 65536)
        m.actionTimer = 1
    else
        g.spinYaw = 0
    end
    m.marioObj.header.gfx.angle.y = m.faceAngle.y + g.spinYaw
    if m.vel.y > 0 then
        m.particleFlags = m.particleFlags | PARTICLE_DUST
    end
    return 0
end

function omm_act_metal_water_backward_ground_kb(m)
    mario_drop_held_object(m)
    mario_set_forward_vel(m, m.forwardVel * 0.94)
    set_character_animation(m, CHAR_ANIM_BACKWARD_KB)

    local step = perform_ground_step(m)
    if omm_action_condition(m, step == GROUND_STEP_LEFT_GROUND, ACT_OMM_METAL_WATER_BACKWARD_AIR_KB, 0) then return 0 end
    if omm_action_condition(m, is_anim_at_end(m) == 1, ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_backward_air_kb(m)
    mario_drop_held_object(m)
    m.actionTimer = m.actionTimer + 1
    if omm_action_condition(m, m.actionTimer >= 60, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    mario_set_forward_vel(m, m.forwardVel * 0.97)
    set_character_animation(m, CHAR_ANIM_BACKWARD_AIR_KB)

    local step = perform_air_step(m, 0)
    if step == AIR_STEP_LANDED then
        play_sound(SOUND_ACTION_METAL_LAND_WATER, m.marioObj.header.gfx.cameraToObject)
        omm_mario_set_action(m, ACT_OMM_METAL_WATER_BACKWARD_GROUND_KB, 0, 0)
    elseif step == AIR_STEP_HIT_WALL then
        mario_bonk_reflection(m, 0)
        m.vel.y = math_min(0, m.vel.y)
        mario_set_forward_vel(m, m.forwardVel)
    end
    return 0
end

function omm_act_metal_water_spin_ground(m)
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_SPIN_JUMP, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_SPIN_AIR, 0) then return 1 end
    if omm_action_condition(m, m.actionTimer >= OMM_MARIO_SPIN_DURATION, ACT_OMM_METAL_WATER_IDLE, 0) then return 1 end

    local step = perform_ground_step(m)
    if omm_action_condition(m, step == GROUND_STEP_LEFT_GROUND, ACT_OMM_METAL_WATER_SPIN_AIR, 0) then return 0 end

    mario_set_forward_vel(m, math_max(0, m.forwardVel - 0.8))
    set_character_animation(m, CHAR_ANIM_TWIRL)
    local marioGfx = m.marioObj.header.gfx
    play_sound(SOUND_MOVING_TERRAIN_SLIDE + SOUND_TERRAIN_STONE, marioGfx.cameraToObject)

    local g = omm_data_get_mario(m)
    g.spinYaw = s16(g.spinYaw + math_min(0x238A, 0x200 * (OMM_MARIO_SPIN_DURATION - m.actionTimer)))
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.particleFlags = m.particleFlags | PARTICLE_DUST | PARTICLE_PLUNGE_BUBBLE
    m.actionTimer = if_then_else(g.spinTimer > 0, 0, m.actionTimer + 1)
    g.spinTimer = 0
    return 0
end

function omm_act_metal_water_spin_air(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_SPIN_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_condition(m, m.actionTimer >= OMM_MARIO_SPIN_DURATION, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    local shouldBreak = omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_JUMP_LAND, CHAR_ANIM_TWIRL)
    if omm_action_condition(m, shouldBreak, 0, 0) then return 0 end

    set_character_animation(m, CHAR_ANIM_TWIRL)
    local g = omm_data_get_mario(m)
    local prevSpinYaw = g.spinYaw
    local marioGfx = m.marioObj.header.gfx
    g.spinYaw = s16(g.spinYaw + math_min(0x4139, 0x300 * (OMM_MARIO_SPIN_DURATION - m.actionTimer)))
    if g.spinYaw < prevSpinYaw then play_sound(SOUND_ACTION_SPIN, marioGfx.cameraToObject) end
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.particleFlags = m.particleFlags | PARTICLE_PLUNGE_BUBBLE
    m.actionTimer = if_then_else(g.spinTimer > 0, 0, m.actionTimer + 1)
    g.spinTimer = 0
    return 0
end

function omm_act_metal_water_spin_jump(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_SPIN_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end

    local shouldBreak = omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_JUMP_LAND, CHAR_ANIM_TWIRL)
    if omm_action_condition(m, shouldBreak, 0, 0) then return 0 end
    if omm_action_condition(m, m.vel.y <= 0, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 0 end

    set_character_animation(m, CHAR_ANIM_TWIRL)
    local g = omm_data_get_mario(m)
    local prevSpinYaw = g.spinYaw
    local marioGfx = m.marioObj.header.gfx
    g.spinYaw = s16(g.spinYaw + math_min(0x44CD, 0x300 * m.vel.y))
    if g.spinYaw < prevSpinYaw then play_sound(SOUND_ACTION_SPIN, marioGfx.cameraToObject) end
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.particleFlags = m.particleFlags | PARTICLE_SPARKLES | PARTICLE_PLUNGE_BUBBLE
    return 0
end

function omm_act_metal_water_spin_pound(m)
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_DIVE, 0) then return 1 end

    local marioGfx = m.marioObj.header.gfx
    marioGfx.angle.x = 0
    marioGfx.angle.y = m.faceAngle.y
    marioGfx.angle.z = 0
    m.vel.y = -56
    mario_set_forward_vel(m, 0)

    local step = perform_air_step(m, 0)
    if step == AIR_STEP_LANDED then
        omm_mario_set_action(m, ACT_OMM_METAL_WATER_SPIN_POUND_LAND, 0, 0)
        play_sound(SOUND_ACTION_METAL_LAND_WATER | 0x0000FF00, marioGfx.cameraToObject)
        m.particleFlags = m.particleFlags | PARTICLE_MIST_CIRCLE | PARTICLE_HORIZONTAL_STAR
        if m.playerIndex == 0 then set_camera_shake_from_hit(SHAKE_GROUND_POUND) end
        return 0
    end

    set_character_animation(m, CHAR_ANIM_TWIRL)
    local g = omm_data_get_mario(m)
    local prevSpinYaw = g.spinYaw
    g.spinYaw = s16(g.spinYaw + 0x3000)
    if g.spinYaw < prevSpinYaw then play_sound(SOUND_ACTION_SIDE_FLIP_UNK, marioGfx.cameraToObject) end
    marioGfx.angle.y = s16(m.faceAngle.y - g.spinYaw)
    m.marioBodyState.handState = gOmmMarioHandOpenState
    m.particleFlags = m.particleFlags | PARTICLE_DUST | PARTICLE_PLUNGE_BUBBLE
    return 0
end

function omm_act_metal_water_spin_pound_land(m)
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND_JUMP, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_FREEFALL, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_GENERAL_LAND), ACT_OMM_METAL_WATER_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_cappy_throw_ground(m)
    if omm_action_za_pressed(m, m.forwardVel > 8, ACT_OMM_METAL_WATER_LONG_JUMP, 0) then return 1 end
    if omm_action_a_pressed(m, true, ACT_METAL_WATER_JUMP, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_PUNCHING, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_START_CROUCHING, 0) then return 1 end
    if omm_action_metal_spin_ground(m, true) then return 1 end

    local f = (coss(math_abs(m.faceAngle.y - m.intendedYaw)) * m.controller.stickMag) / 64
    mario_set_forward_vel(m, m.forwardVel * clamp(f, 0.80, 0.98))
    local step = perform_ground_step(m)
    if omm_action_condition(m, step == GROUND_STEP_LEFT_GROUND, ACT_METAL_WATER_FALLING, 0) then return 0 end
    if omm_action_condition(m, step == GROUND_STEP_HIT_WALL, ACT_METAL_WATER_STANDING, 0) then return 0 end
    if omm_action_condition(m, omm_mario_update_cappy_throw_anim(m), ACT_METAL_WATER_WALKING, 0) then return 0 end
    return 0
end

function omm_act_metal_water_cappy_throw_airborne(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end

    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_METAL_WATER_FALL_LAND, 0) then return 0 end
    if omm_action_condition(m, omm_mario_update_cappy_throw_anim(m), ACT_METAL_WATER_FALLING, 0) then return 0 end
    return 0
end

function omm_act_metal_water_cappy_bounce(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end
    if omm_action_condition(m, m.vel.y < 0, ACT_METAL_WATER_FALLING, 0) then return 1 end

    set_character_animation(m, CHAR_ANIM_DOUBLE_JUMP_RISE)
    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_METAL_WATER_FALL_LAND, 0) then return 0 end
    return 0
end

function omm_act_metal_water_cappy_vault(m)
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_METAL_WATER_JUMP_KICK, 0) then return 1 end
    if omm_action_metal_spin_air(m, true) then return 1 end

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

    set_character_animation(m, anim)
    update_air_without_turn(m)
    local step = perform_air_step(m, 0)
    if omm_action_condition(m, step == AIR_STEP_LANDED, ACT_METAL_WATER_FALL_LAND, 0) then return 0 end
    if is_anim_past_frame(m, flip1) == 1 or is_anim_past_frame(m, flip2) == 1 or is_anim_past_frame(m, flip3) == 1 then
        play_sound(flip, m.marioObj.header.gfx.cameraToObject)
    end
    return 0
end

function omm_act_metal_water_hold_idle(m)
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_OMM_METAL_WATER_IDLE, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_START_CROUCHING, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_HOLD_JUMP, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_HOLD_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_HOLD_WALKING, 0) then return 1 end

    omm_metal_water_common_stationary_step(m, CHAR_ANIM_IDLE_WITH_LIGHT_OBJ)
    return 0
end

function omm_act_metal_water_hold_walking(m)
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_OMM_METAL_WATER_WALKING, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_START_CROUCHING, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_HOLD_JUMP, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_HOLD_FREEFALL, 0) then return 1 end

    m.intendedMag = m.intendedMag * 0.4
    omm_metal_water_update_walking_speed(m)
    step = perform_ground_step(m)
    if omm_action_condition(m, step == GROUND_STEP_LEFT_GROUND, ACT_OMM_METAL_WATER_HOLD_FREEFALL, 0) then return 0 end
    if omm_action_condition(m, m.forwardVel == 0, ACT_OMM_METAL_WATER_HOLD_IDLE, 0) then return 0 end
    if step == GROUND_STEP_HIT_WALL then mario_set_forward_vel(m, 0) end

    local animSpeed = math.floor(0x10000 * math.max(OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED / 16.0, m.forwardVel / 2.0))
    set_character_anim_with_accel(m, CHAR_ANIM_RUN_WITH_LIGHT_OBJ, animSpeed)
    omm_metal_water_play_step_sound(m, 10, 49)
    return 0
end

function omm_act_metal_water_hold_jump(m)
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_OMM_METAL_WATER_FREEFALL, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then mario_drop_held_object(m) return 1 end

    omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_HOLD_JUMP_LAND, CHAR_ANIM_JUMP_WITH_LIGHT_OBJ)
    return 0
end

function omm_act_metal_water_hold_jump_land(m)
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_OMM_METAL_WATER_IDLE, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_START_CROUCHING, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_HOLD_JUMP, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_HOLD_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_HOLD_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_JUMP_LAND_WITH_LIGHT_OBJ), ACT_OMM_METAL_WATER_HOLD_IDLE, 0) then return 0 end
    return 0
end

function omm_act_metal_water_hold_freefall(m)
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_OMM_METAL_WATER_FREEFALL, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_GROUND_POUND, 0) then mario_drop_held_object(m) return 1 end

    omm_metal_water_common_air_action_step(m, ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND, CHAR_ANIM_FALL_WITH_LIGHT_OBJ)
    return 0
end

function omm_act_metal_water_hold_freefall_land(m)
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_OMM_METAL_WATER_IDLE, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_METAL_WATER_START_CROUCHING, 0) then mario_drop_held_object(m) return 1 end
    if omm_action_a_pressed(m, true, ACT_OMM_METAL_WATER_HOLD_JUMP, 0) then return 1 end
    if omm_action_off_floor(m, true, ACT_OMM_METAL_WATER_HOLD_FREEFALL, 0) then return 1 end
    if omm_action_moving(m, true, ACT_OMM_METAL_WATER_HOLD_WALKING, 0) then return 1 end

    if omm_action_condition(m, omm_metal_water_common_stationary_step(m, CHAR_ANIM_FALL_LAND_WITH_LIGHT_OBJ), ACT_OMM_METAL_WATER_HOLD_IDLE, 0) then return 0 end
    return 0
end
