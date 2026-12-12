-- Local variables for globally defined variables and functions --
local math_abs, coss, sins, atan2s, vec3f_dot, vec3f_rotate_zxy, if_then_else, clamp, s16, u16 =
      math.abs, coss, sins, atan2s, vec3f_dot, vec3f_rotate_zxy, if_then_else, clamp, s16, u16
------------------------------------------------------------------

local ls = gLakituState

function omm_mario_init_action(m, forwardVel, upwardsVel, particles, sfx, charSfx)
    mario_set_forward_vel(m, forwardVel)
    m.vel.y = upwardsVel
    m.particleFlags = m.particleFlags | particles
    local marioObj = m.marioObj
    if sfx ~= nil then play_sound(sfx, marioObj.header.gfx.cameraToObject) end
    if charSfx ~= nil then
        if charSfx == CHAR_SOUND_YAHOO_WAHA_YIPPEE then play_character_sound_offset(m, charSfx, (2 + (marioObj.oTimer % 3)) << 16)
        else play_character_sound(m, charSfx) end
    end
end

function omm_mario_set_action(m, action, actionArg, buttons)
    local isOdysseyMoveset = omm_is_odyssey_moveset(m)

    -- Set action and remove buttons pressed
    if (action ~= 0) then set_mario_action(m, action, actionArg) end
    if (buttons & A_BUTTON) then m.input = m.input & (~(INPUT_A_PRESSED)) end
    if (buttons & B_BUTTON) then m.input = m.input & (~(INPUT_B_PRESSED)) end
    if (buttons & Z_TRIG  ) then m.input = m.input & (~(INPUT_Z_PRESSED)) end
    m.controller.buttonPressed = m.controller.buttonPressed & (~(buttons))
    local mAction = m.action
    local mPrevAction = m.prevAction

    -- Set Mario's facing direction
    if (isOdysseyMoveset and m.controller.stickMag > 32 and (
        (mAction == ACT_OMM_GROUND_POUND_JUMP) or
        (mAction == ACT_OMM_SPIN_JUMP) or
        (mAction == ACT_DIVE and (mPrevAction == ACT_GROUND_POUND or mPrevAction == ACT_OMM_SPIN_POUND)) or
        (mAction == ACT_OMM_CAPPY_THROW_GROUND) or
        (mAction == ACT_OMM_CAPPY_THROW_AIRBORNE) or
        (mAction == ACT_OMM_METAL_WATER_CAPPY_THROW_GROUND) or
        (mAction == ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE) or
        (mAction == ACT_OMM_ROLL and (mPrevAction ~= ACT_OMM_ROLL and mPrevAction ~= ACT_OMM_ROLL_AIR))))
    then
        m.faceAngle.y = m.intendedYaw
    end

    -- Update Mario's graphics
    if (mAction ~= ACT_WATER_IDLE and
        mAction ~= ACT_WATER_ACTION_END and
        mAction ~= ACT_SWIMMING_END and
        mAction ~= ACT_BREASTSTROKE and
        mAction ~= ACT_FLUTTER_KICK and
        mAction ~= ACT_HOLD_WATER_IDLE and
        mAction ~= ACT_HOLD_WATER_ACTION_END and
        mAction ~= ACT_HOLD_SWIMMING_END and
        mAction ~= ACT_HOLD_BREASTSTROKE and
        mAction ~= ACT_HOLD_FLUTTER_KICK and
        mAction ~= ACT_OMM_ROLL and
        mAction ~= ACT_OMM_ROLL_AIR and
        mAction ~= ACT_OMM_WATER_GROUND_POUND and
        mAction ~= ACT_OMM_WATER_DASH and
        mAction ~= ACT_OMM_CAPPY_THROW_WATER and
        (mAction & ACT_FLAG_FLYING) ~= ACT_FLAG_FLYING)
    then
        m.faceAngle.x = 0
        m.faceAngle.z = 0
        local marioGfx = m.marioObj.header.gfx
        marioGfx.angle.x = 0
        marioGfx.angle.y = m.faceAngle.y
        marioGfx.angle.z = 0
    end

    -- Reset spin
    local g = omm_data_get_mario(m)
    g.spinYaw = 0
    g.spinTimer = 0
end

local function omm_action_buttons_pressed(buttons, m, condition, nextAction, actionArg)
    if (m.controller.buttonPressed & buttons) ~= 0 and condition and not is_game_paused() then
        omm_mario_set_action(m, nextAction, actionArg, buttons)
        return true
    end
    return false
end

local function omm_action_buttons_down(buttons, m, condition, nextAction, actionArg)
    if (m.controller.buttonDown & buttons) ~= 0 and condition then
        omm_mario_set_action(m, nextAction, actionArg, buttons)
        return true
    end
    return false
end

function omm_action_condition(m, condition, nextAction, actionArg)
    if condition then
        omm_mario_set_action(m, nextAction, actionArg, 0)
        return true
    end
    return false
end

function omm_action_a_pressed(m, condition, nextAction, actionArg)
    return omm_action_buttons_pressed(A_BUTTON, m, condition, nextAction, actionArg)
end

function omm_action_b_pressed(m, condition, nextAction, actionArg)
    return omm_action_buttons_pressed(B_BUTTON, m, condition, nextAction, actionArg)
end

function omm_action_z_pressed(m, condition, nextAction, actionArg)
    return omm_action_buttons_pressed(Z_TRIG, m, condition, nextAction, actionArg)
end

function omm_action_za_pressed(m, condition, nextAction, actionArg)
    return omm_action_buttons_pressed(A_BUTTON, m, condition and (m.controller.buttonDown & Z_TRIG) ~= 0, nextAction, actionArg)
end

function omm_action_zb_pressed(m, condition, nextAction, actionArg)
    return omm_action_buttons_pressed(B_BUTTON, m, condition and (m.controller.buttonDown & Z_TRIG) ~= 0, nextAction, actionArg)
end

function omm_action_spin_ground(m, condition)
    local g = omm_data_get_mario(m)
    return omm_action_condition(m, condition and g.spinTimer > 0, ACT_OMM_SPIN_GROUND, 0)
end

function omm_action_spin_air(m, condition)
    local g = omm_data_get_mario(m)
    return omm_action_condition(m, condition and g.spinTimer > 0 and m.vel.y <= 12, ACT_OMM_SPIN_AIR, 0)
end

function omm_action_metal_spin_ground(m, condition)
    local g = omm_data_get_mario(m)
    return omm_action_condition(m, condition and g.spinTimer > 0, ACT_OMM_METAL_WATER_SPIN_GROUND, 0)
end

function omm_action_metal_spin_air(m, condition)
    local g = omm_data_get_mario(m)
    return omm_action_condition(m, condition and g.spinTimer > 0 and m.vel.y <= 12, ACT_OMM_METAL_WATER_SPIN_AIR, 0)
end

function omm_action_midair_spin(m, condition)
    local g = omm_data_get_mario(m)
    return omm_action_condition(m, condition and (m.controller.buttonPressed & A_BUTTON) ~= 0 and m.vel.y < 0 and g.midairSpinTimer == 0, ACT_OMM_MIDAIR_SPIN, 0)
end

function omm_action_off_floor(m, condition, nextAction, actionArg)
    return omm_action_condition(m, condition and (m.input & INPUT_OFF_FLOOR) ~= 0, nextAction, actionArg)
end

function omm_action_moving(m, condition, nextAction, actionArg)
    return omm_action_condition(m, condition and (m.input & INPUT_NONZERO_ANALOG) ~= 0, nextAction, actionArg)
end

function omm_action_not_odyssey_moveset(m, fallbackAction, actionArg)
    return omm_action_condition(m, not omm_is_odyssey_moveset(m), fallbackAction, actionArg)
end

------------
-- States --
------------

function omm_mario_is_star_dancing(m)
    local mAction = m.action
    return (mAction == ACT_STAR_DANCE_EXIT or
            mAction == ACT_STAR_DANCE_NO_EXIT or
            mAction == ACT_STAR_DANCE_WATER or
            mAction == ACT_OMM_STAR_DANCE or
            mAction == ACT_JUMBO_STAR_CUTSCENE)
end

function omm_mario_is_reading(m)
    local mAction = m.action
    return (mAction == ACT_READING_SIGN or
            mAction == ACT_READING_NPC_DIALOG or
            mAction == ACT_READING_AUTOMATIC_DIALOG)
end

function omm_mario_is_idling(m)
    local mAction = m.action
    return (mAction == ACT_IDLE or
            mAction == ACT_START_SLEEPING or
            mAction == ACT_SLEEPING or
            mAction == ACT_COUGHING or
            mAction == ACT_WAKING_UP or
            mAction == ACT_PANTING or
            mAction == ACT_HOLD_PANTING_UNUSED or
            mAction == ACT_HOLD_IDLE or
            mAction == ACT_HOLD_HEAVY_IDLE or
            mAction == ACT_STANDING_AGAINST_WALL or
            mAction == ACT_SHIVERING or
            mAction == ACT_FIRST_PERSON or
            mAction == ACT_OMM_FIRST_PERSON or
            mAction == ACT_WATER_IDLE or
            mAction == ACT_HOLD_WATER_IDLE or
            mAction == ACT_METAL_WATER_STANDING or
            mAction == ACT_HOLD_METAL_WATER_STANDING or
            mAction == ACT_READING_SIGN or
            mAction == ACT_READING_NPC_DIALOG or
            mAction == ACT_READING_AUTOMATIC_DIALOG or
            mAction == ACT_TELEPORT_FADE_OUT or
            mAction == ACT_TELEPORT_FADE_IN or
            mAction == ACT_HOLDING_POLE or
            mAction == ACT_TOP_OF_POLE or
            mAction == ACT_LEDGE_GRAB or
            mAction == ACT_OMM_METAL_WATER_IDLE or
            mAction == ACT_OMM_METAL_WATER_HOLD_IDLE)
end

function omm_mario_is_wall_sliding(m)
    local mAction = m.action
    if mAction == ACT_AIR_HIT_WALL then mAction = m.prevAction end
    return (mAction ~= ACT_DIVE and
            mAction ~= ACT_LONG_JUMP and
            mAction ~= ACT_OMM_METAL_WATER_DIVE and
            mAction ~= ACT_OMM_METAL_WATER_LONG_JUMP and
            m.heldObj == nil and
            m.wall ~= nil and
            m.wall.type < SURFACE_PAINTING_WOBBLE_A6 and
            omm_is_odyssey_moveset(m))
end

function omm_mario_is_roll_landing(m)
    return (m.controller.buttonDown & Z_TRIG) ~= 0 and
            m.forwardVel >= OMM_MARIO_ROLL_MIN_SPEED
end

function omm_mario_is_spinning(m)
    local mAction = m.action
    return (mAction == ACT_OMM_SPIN_GROUND or
            mAction == ACT_OMM_SPIN_AIR or
            mAction == ACT_OMM_METAL_WATER_SPIN_GROUND or
            mAction == ACT_OMM_METAL_WATER_SPIN_AIR)
end

function omm_mario_is_ground_pounding(m)
    local mAction = m.action
    return (mAction == ACT_GROUND_POUND or
            mAction == ACT_OMM_SPIN_POUND or
            mAction == ACT_OMM_WATER_GROUND_POUND or
            mAction == ACT_OMM_METAL_WATER_GROUND_POUND)
end

function omm_mario_is_ground_pound_landing(m)
    local mAction = m.action
    return (mAction == ACT_GROUND_POUND_LAND or
            mAction == ACT_OMM_SPIN_POUND_LAND or
            mAction == ACT_OMM_WATER_GROUND_POUND_LAND or
            mAction == ACT_OMM_METAL_WATER_GROUND_POUND_LAND)
end

function omm_mario_is_holding(m)
    local mAction = m.action
    return (mAction == ACT_HOLD_PANTING_UNUSED or
            mAction == ACT_HOLD_IDLE or
            mAction == ACT_HOLD_HEAVY_IDLE or
            mAction == ACT_HOLD_JUMP_LAND_STOP or
            mAction == ACT_HOLD_FREEFALL_LAND_STOP or
            mAction == ACT_HOLD_BUTT_SLIDE_STOP or
            mAction == ACT_HOLD_WALKING or
            mAction == ACT_HOLD_HEAVY_WALKING or
            mAction == ACT_HOLD_DECELERATING or
            mAction == ACT_HOLD_BEGIN_SLIDING or
            mAction == ACT_HOLD_BUTT_SLIDE or
            mAction == ACT_HOLD_STOMACH_SLIDE or
            mAction == ACT_HOLD_JUMP_LAND or
            mAction == ACT_HOLD_FREEFALL_LAND or
            mAction == ACT_HOLD_QUICKSAND_JUMP_LAND or
            mAction == ACT_HOLD_JUMP or
            mAction == ACT_HOLD_FREEFALL or
            mAction == ACT_HOLD_BUTT_SLIDE_AIR or
            mAction == ACT_HOLD_WATER_JUMP or
            mAction == ACT_HOLD_WATER_IDLE or
            mAction == ACT_HOLD_WATER_ACTION_END or
            mAction == ACT_HOLD_BREASTSTROKE or
            mAction == ACT_HOLD_SWIMMING_END or
            mAction == ACT_HOLD_FLUTTER_KICK or
            mAction == ACT_HOLD_METAL_WATER_STANDING or
            mAction == ACT_HOLD_METAL_WATER_WALKING or
            mAction == ACT_HOLD_METAL_WATER_FALLING or
            mAction == ACT_HOLD_METAL_WATER_FALL_LAND or
            mAction == ACT_HOLD_METAL_WATER_JUMP or
            mAction == ACT_HOLD_METAL_WATER_JUMP_LAND or
            mAction == ACT_OMM_METAL_WATER_HOLD_IDLE or
            mAction == ACT_OMM_METAL_WATER_HOLD_WALKING or
            mAction == ACT_OMM_METAL_WATER_HOLD_JUMP or
            mAction == ACT_OMM_METAL_WATER_HOLD_JUMP_LAND or
            mAction == ACT_OMM_METAL_WATER_HOLD_FREEFALL or
            mAction == ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND or
            mAction == ACT_HOLDING_POLE or
            mAction == ACT_HOLDING_BOWSER or
            mAction == ACT_CRAZY_BOX_BOUNCE or
            mAction == ACT_WATER_SHELL_SWIMMING)
end

function omm_mario_is_punching(m)
    local mAction = m.action
    return (mAction == ACT_PUNCHING or
            mAction == ACT_MOVE_PUNCHING or
            mAction == ACT_OMM_METAL_WATER_PUNCHING)
end

function omm_mario_is_kicking(m)
    local mAction = m.action
    return (mAction == ACT_JUMP_KICK or
            mAction == ACT_OMM_RAINBOW_SPIN or
            mAction == ACT_OMM_METAL_WATER_JUMP_KICK)
end

function omm_mario_is_riding_shell(m)
    local mAction = m.action
    return (mAction == ACT_RIDING_SHELL_GROUND or
            mAction == ACT_RIDING_SHELL_JUMP or
            mAction == ACT_RIDING_SHELL_FALL)
end

function omm_mario_allow_first_person(m)
    local mAction = m.action
    return (mAction & ACT_FLAG_ALLOW_FIRST_PERSON) ~= 0 or
           -- Underwater actions --
           mAction == ACT_WATER_IDLE or
           mAction == ACT_WATER_ACTION_END or
           mAction == ACT_BREASTSTROKE or
           mAction == ACT_SWIMMING_END or
           mAction == ACT_FLUTTER_KICK or
           mAction == ACT_OMM_WATER_FIRST_PERSON or
           -- Improved Metal water actions --
           mAction == ACT_OMM_METAL_WATER_IDLE or
           mAction == ACT_OMM_METAL_WATER_FIRST_PERSON or
           mAction == ACT_OMM_METAL_WATER_WALKING or
           mAction == ACT_OMM_METAL_WATER_START_CROUCHING or
           mAction == ACT_OMM_METAL_WATER_CROUCHING or
           mAction == ACT_OMM_METAL_WATER_STOP_CROUCHING or
           mAction == ACT_OMM_METAL_WATER_START_CRAWLING or
           mAction == ACT_OMM_METAL_WATER_CRAWLING or
           mAction == ACT_OMM_METAL_WATER_STOP_CRAWLING or
           mAction == ACT_OMM_METAL_WATER_JUMP_LAND or
           mAction == ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND or
           mAction == ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND or
           mAction == ACT_OMM_METAL_WATER_BACKFLIP_LAND or
           mAction == ACT_OMM_METAL_WATER_SIDE_FLIP_LAND or
           mAction == ACT_OMM_METAL_WATER_LONG_JUMP_LAND or
           mAction == ACT_OMM_METAL_WATER_FREEFALL_LAND or
           mAction == ACT_OMM_METAL_WATER_GROUND_POUND_LAND_STOP or
           mAction == ACT_OMM_METAL_WATER_SPIN_POUND_LAND
end

local airActions = {
    [ACT_DIVE]                     = { inc = -1, apply = false },
    [ACT_JUMP_KICK]                = { inc =  1, apply = true  },
    [ACT_OMM_SPIN_AIR]             = { inc =  1, apply = true  },
    [ACT_OMM_MIDAIR_SPIN]          = { inc =  0, apply = true  },
    [ACT_OMM_RAINBOW_SPIN]         = { inc =  1, apply = true  },
    [ACT_OMM_CAPPY_BOUNCE]         = { inc = -1, apply = false },
    [ACT_OMM_CAPPY_VAULT]          = { inc = -1, apply = false },
    [ACT_OMM_CAPPY_THROW_AIRBORNE] = { inc =  1, apply = true  },
}
function omm_mario_get_initial_upwards_velocity(m, vel)
    local g = omm_data_get_mario(m)
    local airAction = airActions[m.action]
    if airAction ~= nil then
        g.airCombo = g.airCombo + airAction.inc
        if airAction.apply then vel = vel * clamp(1.0 - ((g.airCombo - 6) / 6.0), 0.0, 1.0) end
        return vel
    end
    g.airCombo = 0
    return vel
end

function omm_mario_should_stop_wall_slide(m)
    return omm_data_get_setting_moveset(m) == OMM_SETTING_MOVESET_CLASSIC or
           (m.wall == nil) or
           (m.wall.type >= SURFACE_PAINTING_WOBBLE_A6) or
           (m.action ~= ACT_OMM_WALL_SLIDE and m.action ~= ACT_OMM_METAL_WATER_WALL_SLIDE)
end

-------------
-- Actions --
-------------

local sOmmCappyThrowAnims = {
    [OMM_SETTING_ANIMS_OFF] = {
        [OMM_CAPPY_BHV_DEFAULT_GROUND]   = { animID = CHAR_ANIM_GROUND_THROW,                 animSpeed = 0x18000, frameStart =  0, frameEnd = 18 },
        [OMM_CAPPY_BHV_DEFAULT_AIR]      = { animID = CHAR_ANIM_THROW_LIGHT_OBJECT,           animSpeed = 0x10000, frameStart =  0, frameEnd = 10 },
        [OMM_CAPPY_BHV_UPWARDS_GROUND]   = { animID = CHAR_ANIM_GROUND_KICK,                  animSpeed = 0x18000, frameStart =  0, frameEnd = 24 },
        [OMM_CAPPY_BHV_UPWARDS_AIR]      = { animID = CHAR_ANIM_AIR_KICK,                     animSpeed = 0x18000, frameStart =  0, frameEnd = 18 },
        [OMM_CAPPY_BHV_DOWNWARDS_GROUND] = { animID = CHAR_ANIM_GROUND_THROW,                 animSpeed = 0x18000, frameStart =  0, frameEnd = 18 },
        [OMM_CAPPY_BHV_DOWNWARDS_AIR]    = { animID = CHAR_ANIM_THROW_LIGHT_OBJECT,           animSpeed = 0x10000, frameStart =  0, frameEnd = 10 },
        [OMM_CAPPY_BHV_SPIN_GROUND]      = { animID = CHAR_ANIM_FINAL_BOWSER_RAISE_HAND_SPIN, animSpeed = 0x18000, frameStart = 62, frameEnd = 94 },
        [OMM_CAPPY_BHV_SPIN_AIR]         = { animID = CHAR_ANIM_FINAL_BOWSER_RAISE_HAND_SPIN, animSpeed = 0x18000, frameStart = 62, frameEnd = 94 },
        [OMM_CAPPY_BHV_FLYING]           = { animID = CHAR_ANIM_WING_CAP_FLY,                 animSpeed = 0x10000, frameStart =  0, frameEnd = 99 },
    },
    [OMM_SETTING_ANIMS_ON] = {
        [OMM_CAPPY_BHV_DEFAULT_GROUND]   = { animID = MARIO_ANIM_OMM_CAPPY_THROW,             animSpeed = 0x18000, frameStart =  0, frameEnd = 28 },
        [OMM_CAPPY_BHV_DEFAULT_AIR]      = { animID = MARIO_ANIM_OMM_CAPPY_THROW,             animSpeed = 0x18000, frameStart = 31, frameEnd = 71 },
        [OMM_CAPPY_BHV_UPWARDS_GROUND]   = { animID = MARIO_ANIM_OMM_CAPPY_UP_THROW,          animSpeed = 0x14000, frameStart =  0, frameEnd = 27 },
        [OMM_CAPPY_BHV_UPWARDS_AIR]      = { animID = MARIO_ANIM_OMM_CAPPY_UP_THROW,          animSpeed = 0x14000, frameStart = 29, frameEnd = 46 },
        [OMM_CAPPY_BHV_DOWNWARDS_GROUND] = { animID = MARIO_ANIM_OMM_CAPPY_DOWN_THROW,        animSpeed = 0x14000, frameStart =  0, frameEnd = 27 },
        [OMM_CAPPY_BHV_DOWNWARDS_AIR]    = { animID = MARIO_ANIM_OMM_CAPPY_DOWN_THROW,        animSpeed = 0x14000, frameStart = 29, frameEnd = 47 },
        [OMM_CAPPY_BHV_SPIN_GROUND]      = { animID = MARIO_ANIM_OMM_CAPPY_SPIN_THROW,        animSpeed = 0x14000, frameStart =  0, frameEnd = 37 },
        [OMM_CAPPY_BHV_SPIN_AIR]         = { animID = MARIO_ANIM_OMM_CAPPY_SPIN_THROW,        animSpeed = 0x14000, frameStart = 39, frameEnd = 76 },
        [OMM_CAPPY_BHV_FLYING]           = { animID = CHAR_ANIM_WING_CAP_FLY,                 animSpeed = 0x10000, frameStart =  0, frameEnd = 99 },
    },
}

function omm_mario_play_cappy_throw_sound(m)
    local cappy = omm_cappy_get_object(m)
    if cappy ~= nil then
        local t = m.marioObj.oTimer
        if cappy.oBehParams2ndByte >= OMM_CAPPY_BHV_SPIN_GROUND then
            play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, (2 + (t % 3)) << 16)
        else
            if (t % 3) == 0 then play_character_sound(m, CHAR_SOUND_PUNCH_YAH) end
            if (t % 3) == 1 then play_character_sound(m, CHAR_SOUND_PUNCH_WAH) end
            if (t % 3) == 2 then play_character_sound(m, CHAR_SOUND_PUNCH_HOO) end
        end
    end
end

function omm_mario_update_cappy_throw_anim(m)
    local cappy = omm_cappy_get_object(m)
    if cappy ~= nil then
        local anim = sOmmCappyThrowAnims[omm_data_get_setting_anims(m)][cappy.oBehParams2ndByte]
        if anim ~= nil then
            set_character_anim_with_accel(m, anim.animID, anim.animSpeed)
            mario_anim_clamp(m.marioObj.header.gfx.animInfo, anim.frameStart, anim.frameEnd)
            return is_anim_past_frame(m, anim.frameEnd) == 1
        end
    end
    return true
end

function omm_mario_update_roll_anim(m)
    local g = omm_data_get_mario(m)
    local marioGfx = m.marioObj.header.gfx
    local prevPitch = m.faceAngle.x
    local pitchSpeed = (0x1C00 * m.forwardVel) / 60.0
    m.faceAngle.x = s16(m.faceAngle.x + pitchSpeed)
    marioGfx.angle.x = 0
    if prevPitch > m.faceAngle.x then play_sound(SOUND_ACTION_SPIN, marioGfx.cameraToObject) end
    set_character_anim_with_accel(m, CHAR_ANIM_FORWARD_SPINNING, 0.01 * 0x10000)
    set_anim_to_frame(m, 0)
    local v = { x = 0, y = -60, z = -20, }
    v = vec3f_rotate_zxy(v, { x = m.faceAngle.x, y = m.faceAngle.y, z = 0 })
    g.gfxOffset.x = v.x
    g.gfxOffset.y = v.y + 50 + 10 * sins(m.faceAngle.x)
    g.gfxOffset.z = v.z
    g.gfxOffset.active = true
    marioGfx.angle.x = m.faceAngle.x
    marioGfx.disableAutomaticShadowPos = true
end

function omm_mario_cancel_wall_slide(m, forwardVel, upwardsVel, jump, isMetalWater)
    if jump then
        local wAngle = atan2s(m.wall.normal.z, m.wall.normal.x)
        if m.controller.stickMag > 32 then
            local dAngle = s16(clamp(s16(m.intendedYaw - wAngle), -OMM_MARIO_WALL_SLIDE_JUMP_ANGLE_MAX, OMM_MARIO_WALL_SLIDE_JUMP_ANGLE_MAX))
            m.faceAngle.y = s16(wAngle + dAngle)
        else
            m.faceAngle.y = wAngle
        end
    else
        m.faceAngle.y = -atan2s(m.wall.normal.z, m.wall.normal.x)
    end
    mario_set_forward_vel(m, forwardVel)
    m.vel.y = omm_mario_get_initial_upwards_velocity(m, upwardsVel)
    local g = omm_data_get_mario(m)
    g.wallSlideHeight = m.pos.y - if_then_else(isMetalWater, 0, 200)
    g.wallSlideJumped = if_then_else(isMetalWater, 0, 1)
    g.midairSpinCounter = 0
    return 1
end

function omm_mario_can_perform_wall_slide(m, checkYvel, checkFvel, checkYaw)
    if omm_mario_is_wall_sliding(m) then
        local wallAngle = atan2s(m.wall.normal.z, m.wall.normal.x)
        local dot = if_then_else(m.intendedMag ~= 0, vec3f_dot({ x = sins(m.intendedYaw), y = 0, z = coss(m.intendedYaw) }, { x = m.wall.normal.x, y = 0, z = m.wall.normal.z }), 0)
        if (not checkYvel or m.vel.y < 0) and
           (not checkFvel or m.forwardVel > 8) and
           (not checkYaw or dot < -0.7)
        then
            local g = omm_data_get_mario(m)
            local wallHeight = m.pos.y
            if g.wallSlideJumped == 1 then
                local diffAngle = u16(math_abs(wallAngle - g.wallSlideAngle))
                local diffHeight = wallHeight - g.wallSlideHeight
                if diffAngle < 0x2000 and diffHeight > 0 then return end
            end
            g.wallSlideAngle = wallAngle
            g.wallSlideHeight = wallHeight
            return true
        end
    end
    return false
end

function omm_mario_set_flying_camera(m)
    if m.playerIndex == 0 and m.area.camera.mode ~= CAMERA_MODE_BEHIND_MARIO and m.area.camera.mode ~= CAMERA_MODE_NEWCAM then
        set_camera_mode(m.area.camera, CAMERA_MODE_BEHIND_MARIO, 1)
    end
end

function omm_mario_set_default_camera(m)
    if m.playerIndex == 0 and m.area.camera.mode == CAMERA_MODE_BEHIND_MARIO then
        set_camera_mode(m.area.camera, m.area.camera.defMode, 1)
    end
end

function omm_mario_lock_camera(m, isStarCutscene)
    if isStarCutscene then
        ls.posHSpeed = 0.1
        ls.posVSpeed = 0.1
        ls.focHSpeed = 0.2
        ls.focVSpeed = 0.2
        ls.goalPos.x = m.pos.x + 1024 * sins(m.faceAngle.y)
        ls.goalPos.y = m.pos.y + 256
        ls.goalPos.z = m.pos.z + 1024 * coss(m.faceAngle.y)
        ls.goalFocus.x = m.pos.x
        ls.goalFocus.y = m.pos.y
        ls.goalFocus.z = m.pos.z
    else
        ls.posHSpeed = 0
        ls.posVSpeed = 0
        ls.goalFocus.x = m.pos.x
        ls.goalFocus.y = m.pos.y
        ls.goalFocus.z = m.pos.z
    end
end

-- Allow ledge grabs out of a kick, allow ceiling hang out of a wallkick
-- HOOK_AFTER_PHYS_STEP doesn't exist, which is why its done this way
local sOmmAirStep = false
local function omm_mario_step_air_hook(m, stepType, stepArgs)
    if sOmmAirStep then return end
    if stepType ~= STEP_TYPE_AIR then return end
    local mAction = m.action
    if mAction ~= ACT_JUMP_KICK and mAction ~= ACT_WALL_KICK_AIR then return end
    if not omm_is_odyssey_moveset(m) then return end
    if mAction == ACT_JUMP_KICK then stepArgs = stepArgs | AIR_STEP_CHECK_LEDGE_GRAB end
    if mAction == ACT_WALL_KICK_AIR then stepArgs = stepArgs | AIR_STEP_CHECK_HANG end
    sOmmAirStep = true
    local stepResult = perform_air_step(m, stepArgs | AIR_STEP_CHECK_LEDGE_GRAB)
    sOmmAirStep = false
    if stepResult == AIR_STEP_GRABBED_LEDGE and mAction == ACT_JUMP_KICK then
        set_mario_action(m, ACT_LEDGE_GRAB, 0)
        set_character_animation(m, CHAR_ANIM_IDLE_ON_LEDGE)
    end
    return stepResult
end
omm_hook_event(HOOK_BEFORE_PHYS_STEP, omm_mario_step_air_hook)
