-- Local variables for globally defined variables and functions --
local math_min, math_max, math_floor, math_abs, math_sqrt, coss, sins, atan2s, vec3f_copy, vec3f_normalize, vec3f_dot, vec3f_length, b2n, clamp, lerp, invlerp, s16 =
      math.min, math.max, math.floor, math.abs, math.sqrt, coss, sins, atan2s, vec3f_copy, vec3f_normalize, vec3f_dot, vec3f_length, b2n, clamp, lerp, invlerp, s16
------------------------------------------------------------------

local function OMM_MARIO_SWIMMING_MAX_SPEED(hold) return hold and 25 or 30 end
local function OMM_MARIO_FLUTTER_KICK_MAX_SPEED(hold) return hold and 20 or 24 end

local function get_buoyancy(m)

    -- Metal Mario
    if (m.flags & MARIO_METAL_CAP) ~= 0 then
        return (m.action & ACT_FLAG_INVULNERABLE) ~= 0 and -2.0 or -18.0
    end

    -- Near surface
    if m.waterLevel - m.pos.y < 480.0 then
        return 1.25
    end

    -- Not moving
    if (m.action & ACT_FLAG_MOVING) == 0 then
        return -2.0
    end

    -- No buoyancy
    return 0.0
end

local function omm_mario_get_water_handling(m, velMin, velMax, handlingMin, handlingMax)
    return handlingMin + (1.0 - invlerp(math_abs(m.forwardVel), velMin, velMax))^2 * (handlingMax - handlingMin)
end

local function omm_act_submerged_update_swimming_pitch(m, hold)
    local handling = omm_mario_get_water_handling(m, 8.0, OMM_MARIO_SWIMMING_MAX_SPEED(hold), 0x200, 0x400)
    m.faceAngle.x = m.faceAngle.x - math_floor((math_abs(m.controller.stickY) > 8) and (handling * m.controller.stickY / 64.0) or ((handling / 4) * math.sign0(m.faceAngle.x)))
    m.faceAngle.x = (math_abs(m.faceAngle.x) > handling / 8) and clamp(m.faceAngle.x, -0x3F00, 0x3F00) or 0
end

local function omm_act_submerged_update_swimming_yaw_and_roll(m, hold, maxRollMult)
    local handling = omm_mario_get_water_handling(m, 8.0, OMM_MARIO_SWIMMING_MAX_SPEED(hold), 0x200, 0x400)
    m.faceAngle.y = m.faceAngle.y - math_floor((math_abs(m.controller.stickX) > 8) and (handling * m.controller.stickX / 64.0) or 0)
    m.faceAngle.z = approach_s32(m.faceAngle.z, math_floor(0x1000 * maxRollMult * m.controller.stickX / 64.0), 0x200, 0x200)
end

local function omm_act_submerged_update_swimming_speed(m, hold)
    local buoyancy = math_max(0, get_buoyancy(m))
    m.forwardVel = clamp(m.forwardVel - ((m.action & ACT_FLAG_STATIONARY) ~= 0 and 4 or 0), 0.0, OMM_MARIO_SWIMMING_MAX_SPEED(hold))
    m.vel.x = m.forwardVel * coss(m.faceAngle.x) * sins(m.faceAngle.y)
    m.vel.y = m.forwardVel * sins(m.faceAngle.x) + buoyancy
    m.vel.z = m.forwardVel * coss(m.faceAngle.x) * coss(m.faceAngle.y)
    vec3s_set(m.angleVel, 0, 0, 0)
end

local function omm_act_submerged_update_water_pitch(m)
    local marioGfx = m.marioObj.header.gfx
    if marioGfx.angle.x > 0 then
        marioGfx.pos.y = marioGfx.pos.y + 60.0 * sins(marioGfx.angle.x)^2
        marioGfx.angle.x = marioGfx.angle.x * 1.25
    elseif marioGfx.angle.x < 0 then
        marioGfx.angle.x = marioGfx.angle.x * 0.6
    end
end

local sWasAtSurface = {}
local function omm_act_submerged_set_swimming_at_surface_particles(m, particleFlag)
    local isAtSurface = (m.pos.y >= m.waterLevel - OMM_MARIO_WATER_PARTICLES_SURFACE_OFFSET)
    if isAtSurface then
        m.particleFlags = m.particleFlags | particleFlag
        if isAtSurface ~= (sWasAtSurface[m.playerIndex] or false) then
            play_sound(SOUND_ACTION_UNKNOWN431, m.marioObj.header.gfx.cameraToObject)
        end
    end
    sWasAtSurface[m.playerIndex] = isAtSurface
end

local function omm_act_submerged_idle_step(m, hold, animID, animAccel)
    omm_act_submerged_update_swimming_pitch(m, hold)
    omm_act_submerged_update_swimming_yaw_and_roll(m, hold, 1.0)
    omm_act_submerged_update_swimming_speed(m, hold)
    perform_water_step(m)
    omm_act_submerged_update_water_pitch(m)
    m.marioBodyState.headAngle.x = (
        m.faceAngle.x > 0 and
        approach_s32(m.marioBodyState.headAngle.x, m.faceAngle.x / 2, 0x80, 0x200) or
        approach_s32(m.marioBodyState.headAngle.x, 0, 0x200, 0x200)
    )
    set_character_anim_with_accel(m, animID, 0x10000 * animAccel)
    omm_act_submerged_set_swimming_at_surface_particles(m, PARTICLE_IDLE_WATER_WAVE)
end

local function omm_act_submerged_perform_water_step_and_correct_pitch_and_yaw(m)
    local speedFactor     = vec3f_length(m.vel) / OMM_MARIO_WATER_SHELL_MAX_SPEED
    local pitchCorrection = math_floor(0x200 * speedFactor * clamp(1.0 - (math_abs(m.controller.stickY) / 64.0), 0, 1))
    local yawCorrection   = math_floor(0x200 * speedFactor * clamp(1.0 - (math_abs(m.controller.stickX) / 64.0), 0, 1))
    local step = perform_water_step(m)
    if step == WATER_STEP_HIT_FLOOR then
        m.faceAngle.x = m.faceAngle.x + pitchCorrection
    elseif step == WATER_STEP_HIT_CEILING then
        m.faceAngle.x = m.faceAngle.x - pitchCorrection
    elseif step == WATER_STEP_HIT_WALL then
        if m.wall and math_abs(m.faceAngle.x) < 0x1000 then
            local angleDiff = atan2s(m.wall.normal.z, m.wall.normal.x) - m.faceAngle.y
            m.faceAngle.y = m.faceAngle.y + math_floor(
                ((angleDiff >  0x4000 and angleDiff <  0x7000) and math_min(yawCorrection, math_abs(angleDiff - 0x4000)) or 0) -
                ((angleDiff < -0x4000 and angleDiff > -0x7000) and math_min(yawCorrection, math_abs(angleDiff + 0x4000)) or 0)
            )
        end
    end
    return step
end

local function omm_act_submerged_common_swimming_step(m, hold)
    omm_act_submerged_update_swimming_pitch(m, hold)
    omm_act_submerged_update_swimming_yaw_and_roll(m, hold, 1.25)
    omm_act_submerged_update_swimming_speed(m, hold)
    omm_act_submerged_perform_water_step_and_correct_pitch_and_yaw(m)
    omm_act_submerged_update_water_pitch(m)
    m.marioBodyState.headAngle.x = approach_s32(m.marioBodyState.headAngle.x, 0, 0x200, 0x200)
    omm_act_submerged_set_swimming_at_surface_particles(m, PARTICLE_WAVE_TRAIL)
end

local function omm_act_submerged_stationary_slow_down(m, slowModifier)
    m.angleVel.x = 0
    m.angleVel.y = 0
    m.faceAngle.x = approach_s32(m.faceAngle.x, 0, 0x200, 0x200)
    m.faceAngle.z = approach_s32(m.faceAngle.z, 0, 0x100, 0x100)
    m.forwardVel = approach_f32(m.forwardVel, 0, slowModifier, slowModifier)
    m.vel.x = m.forwardVel * coss(m.faceAngle.x) * sins(m.faceAngle.y)
    m.vel.z = m.forwardVel * coss(m.faceAngle.x) * coss(m.faceAngle.y)
    m.vel.y = approach_f32(m.vel.y, 0, 2.0 * slowModifier, slowModifier)
    omm_act_submerged_set_swimming_at_surface_particles(m, PARTICLE_IDLE_WATER_WAVE)
end

local sFramesAtSurface = {}
local function omm_act_submerged_check_water_jump(m, action, checkInputs)
    if sFramesAtSurface[m.playerIndex] ~= nil and m.pos.y >= m.waterLevel - OMM_MARIO_WATER_JUMP_SURFACE_OFFSET then
        if not checkInputs or ((m.controller.buttonDown & A_BUTTON) ~= 0 and (m.controller.stickY < -60)) then
            local superJump = (
                checkInputs and
                omm_is_odyssey_moveset(m) and
                (action == ACT_WATER_JUMP) and
                (m.forwardVel >= OMM_MARIO_WATER_SUPER_JUMP_SPEED_THRESHOLD) and
                (sFramesAtSurface[m.playerIndex] < OMM_MARIO_WATER_SUPER_JUMP_FRAMES) and
                (m.framesSinceA < OMM_MARIO_WATER_SUPER_JUMP_FRAMES)
            )

            -- Compute now the water jump velocity
            -- The more horizontal Mario swims, the further
            -- The more vertical Mario swims, the higher
            local pitchFactor = invlerp(m.faceAngle.x, 0x2000, 0x3F00)
            local forwardVel = m.forwardVel * (1.0 - pitchFactor) * 0.9
            local upwardsVel = (superJump and 64.0 or 48.0) * lerp(pitchFactor^2, 1.0, 1.0 + m.forwardVel / 300.0)
            omm_mario_set_action(m, action, superJump and 2 or 0, 0)
            mario_set_forward_vel(m, forwardVel)
            m.vel.y = upwardsVel
            m.particleFlags = m.particleFlags | PARTICLE_WATER_SPLASH
            vec3s_zero(m.angleVel)
            sFramesAtSurface[m.playerIndex] = 0
            return true
        end
        sFramesAtSurface[m.playerIndex] = sFramesAtSurface[m.playerIndex] + 1
    else
        sFramesAtSurface[m.playerIndex] = 0
    end
    return false
end

----------
-- Init --
----------

function omm_act_water_throw_init(m)
    omm_mario_init_action(m, m.forwardVel / 2.0, 0, 0, SOUND_ACTION_SWIM, nil)
end

function omm_act_water_punch_init(m)
    omm_mario_init_action(m, m.actionArg == 0 and 24.0 or 0, 0, 0, SOUND_ACTION_SWIM, nil)
end

function omm_act_water_shell_swimming_init(m)
    if m.playerIndex == 0 then play_shell_music() end
end

function omm_act_water_ground_pound_land_init(m)
    omm_mario_init_action(m, 0, 0, 0, nil, nil)
end

function omm_act_water_ground_pound_init(m)
    omm_mario_init_action(m, 0, 0, 0, SOUND_ACTION_SPIN, nil)
end

function omm_act_water_ground_pound_jump_init(m)
    omm_mario_init_action(m, 0, 48, 0, SOUND_ACTION_SPIN, nil)
end

function omm_act_cappy_throw_water_init(m)
    omm_mario_init_action(m, m.forwardVel, m.vel.y, 0, nil, nil)
    omm_mario_play_cappy_throw_sound(m)
    mario_anim_reset(m.marioObj.header.gfx.animInfo)
end

------------
-- Cancel --
------------

function omm_act_water_idle_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_METAL_WATER_FALLING, 0) then return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_WATER_PUNCH, 0) then return end
    if omm_action_a_pressed(m, true, ACT_BREASTSTROKE, 0) then return end
end

function omm_act_water_action_end_cancel(m)
    omm_mario_set_action(m, ACT_WATER_IDLE, 1, 0)
end

function omm_act_breaststroke_cancel(m)
    m.actionTimer = m.actionTimer + 1
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_METAL_WATER_FALLING, 0) then return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_WATER_PUNCH, 0) then return end
    if omm_action_condition(m, m.actionTimer >= 14, ACT_FLUTTER_KICK, 0) then return end
end

function omm_act_swimming_end_cancel(m)
    m.actionTimer = m.actionTimer + 1
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_METAL_WATER_FALLING, 0) then return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_WATER_PUNCH, 0) then return end
    if omm_action_condition(m, m.actionTimer >= 15, ACT_WATER_ACTION_END, 0) then return end
    if omm_action_condition(m, (m.controller.buttonDown & A_BUTTON) ~= 0 and m.actionTimer > 7, ACT_BREASTSTROKE, 0) then return end
end

function omm_act_flutter_kick_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_METAL_WATER_FALLING, 0) then return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return end
    if omm_action_b_pressed(m, true, ACT_WATER_PUNCH, 0) then return end
    if omm_action_condition(m, (m.controller.buttonDown & A_BUTTON) == 0, ACT_SWIMMING_END, 0) then return end
end

function omm_act_hold_water_idle_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_HOLD_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_HOLD_METAL_WATER_FALLING, 0) then return end
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_WATER_IDLE, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_b_pressed(m, true, ACT_WATER_THROW, 0) then return end
    if omm_action_a_pressed(m, true, ACT_HOLD_BREASTSTROKE, 0) then return end
end

function omm_act_hold_water_action_end_cancel(m)
    omm_mario_set_action(m, ACT_HOLD_WATER_IDLE, 1, 0)
end

function omm_act_hold_swimming_end_cancel(m)
    m.actionTimer = m.actionTimer + 1
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_HOLD_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_HOLD_METAL_WATER_FALLING, 0) then return end
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_WATER_IDLE, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_b_pressed(m, true, ACT_WATER_THROW, 0) then return end
    if omm_action_condition(m, m.actionTimer >= 15, ACT_HOLD_WATER_ACTION_END, 0) then return end
    if omm_action_condition(m, (m.controller.buttonDown & A_BUTTON) ~= 0 and m.actionTimer > 7, ACT_HOLD_BREASTSTROKE, 0) then return end
end

function omm_act_hold_breaststroke_cancel(m)
    m.actionTimer = m.actionTimer + 1
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_HOLD_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_HOLD_METAL_WATER_FALLING, 0) then return end
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_WATER_IDLE, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_b_pressed(m, true, ACT_WATER_THROW, 0) then return end
    if omm_action_condition(m, m.actionTimer >= 14, ACT_HOLD_FLUTTER_KICK, 0) then return end
end

function omm_act_hold_flutter_kick_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_HOLD_WATER_JUMP, true), 0, 0) then return end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_HOLD_METAL_WATER_FALLING, 0) then return end
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_WATER_IDLE, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_b_pressed(m, true, ACT_WATER_THROW, 0) then return end
    if omm_action_condition(m, m.controller.buttonDown & A_BUTTON == 0, ACT_HOLD_SWIMMING_END, 0) then return end
end

function omm_act_water_throw_cancel(m)
    if m.heldObj == nil then
        if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_HOLD_WATER_JUMP, true), 0, 0) then return end
        if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_HOLD_METAL_WATER_FALLING, 0) then return end
        if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return end
        if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return end
        if omm_action_b_pressed(m, true, ACT_WATER_PUNCH, 0) then return end
        if omm_action_a_pressed(m, true, ACT_BREASTSTROKE, 0) then return end
    end
end

function omm_act_water_punch_cancel(m)
    if m.heldObj == nil then
        if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_HOLD_WATER_JUMP, true), 0, 0) then return end
        if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_HOLD_METAL_WATER_FALLING, 0) then return end
        if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return end
        if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return end
        if omm_action_a_pressed(m, true, ACT_BREASTSTROKE, 0) then return end
    end
end

function omm_act_water_ground_pound_land_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_WATER_JUMP, false), 0, 0) then return 1 end
end

function omm_act_water_ground_pound_jump_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_WATER_JUMP, false), 0, 0) then return 1 end
    if omm_action_condition(m, m.vel.y <= 0, ACT_WATER_IDLE, 0) then return 1 end
end

function omm_act_water_dash_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_WATER_JUMP, true), 0, 0) then return 1 end
    if omm_action_condition(m, m.controller.buttonDown & B_BUTTON == 0, ACT_WATER_ACTION_END, 0) then return 1 end
end

function omm_act_cappy_throw_water_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return end
end

function omm_act_water_shell_swimming_cancel(m)
    if omm_action_condition(m, omm_act_submerged_check_water_jump(m, ACT_HOLD_WATER_JUMP, true), 0, 0) then
        if m.playerIndex == 0 then stop_shell_music() end
        return
    end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_METAL_WATER_FALLING, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_condition(m, m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT ~= 0, ACT_WATER_IDLE, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then mario_stop_riding_and_holding(m) return end
    if omm_action_b_pressed(m, true, ACT_WATER_THROW, 0) then return end
end

function omm_act_water_plunge_cancel(m)
    if m.controller.buttonDown & Z_TRIG ~= 0 and (m.prevAction == ACT_GROUND_POUND or m.prevAction == ACT_OMM_SPIN_POUND) then
        if m.flags & MARIO_METAL_CAP == 0 then
            omm_mario_set_action(m, ACT_OMM_WATER_GROUND_POUND, 0, 0)
        elseif m.prevAction == ACT_OMM_SPIN_POUND then
            omm_mario_set_action(m, ACT_OMM_METAL_WATER_SPIN_POUND, 0, 0)
        else
            omm_mario_set_action(m, ACT_OMM_METAL_WATER_GROUND_POUND, 0, 0)
        end
        m.actionState = 1
        play_sound(SOUND_ACTION_UNKNOWN430, m.marioObj.header.gfx.cameraToObject)
        m.particleFlags = m.particleFlags | PARTICLE_WATER_SPLASH
        mario_drop_held_object(m)
        return
    end
    if m.flags & MARIO_METAL_CAP ~= 0 then
        omm_mario_set_action(m, m.heldObj ~= nil and ACT_OMM_METAL_WATER_HOLD_FREEFALL or ACT_OMM_METAL_WATER_FREEFALL, 0, 0)
        return
    end
    if m.controller.buttonDown & B_BUTTON ~= 0 and m.prevAction == ACT_DIVE then
        omm_mario_set_action(m, ACT_OMM_WATER_DASH, 0, 0)
        mario_drop_held_object(m)
        return
    end
    if omm_action_zb_pressed(m, true, ACT_OMM_WATER_DASH, 0) then
        mario_drop_held_object(m)
        return
    end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then
        mario_drop_held_object(m)
        return
    end
end

------------
-- Update --
------------

function omm_act_water_idle(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    if m.actionArg ~= 0 then
        omm_act_submerged_idle_step(m, false, CHAR_ANIM_WATER_ACTION_END, 1.0)
        if is_anim_at_end(m) == 1 then
            m.actionArg = 0
        end
    else
        omm_act_submerged_idle_step(m, false, CHAR_ANIM_WATER_IDLE, m.faceAngle.x < -0x1000 and 3.0 or 1.0)
    end
    return 0
end

function omm_act_breaststroke(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = m.forwardVel + 1.5 * b2n[m.actionTimer < 6] + 2.5 * b2n[m.actionTimer >= 9]
    m.actionState = m.actionState + b2n[m.actionTimer >= 2 and m.actionTimer < 6 and (m.controller.buttonPressed & A_BUTTON) ~= 0]
    if m.actionState ~= 0 and m.actionTimer == 9 then
        mario_anim_set_frame(m.marioObj.header.gfx.animInfo, 0)
        m.actionState = 0
        m.actionTimer = 1
    end
    set_character_animation(m, CHAR_ANIM_SWIM_PART1)
    omm_act_submerged_common_swimming_step(m, false)
    if m.actionTimer == 1 then
        mario_play_sound(m, SOUND_ACTION_SWIM_FAST)
    end
    return 0
end

function omm_act_swimming_end(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = m.forwardVel - 0.25
    set_character_animation(m, CHAR_ANIM_SWIM_PART2)
    omm_act_submerged_common_swimming_step(m, false)
    return 0
end

function omm_act_flutter_kick(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = approach_f32(m.forwardVel, OMM_MARIO_FLUTTER_KICK_MAX_SPEED(false), 0.4, 0.2)
    omm_act_submerged_common_swimming_step(m, false)
    if m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_FLUTTERKICK then
        local frame = m.marioObj.header.gfx.animInfo.animFrame
        if frame == 0 or frame == 12 then
            mario_play_sound(m, SOUND_ACTION_UNKNOWN434)
        end
    elseif is_anim_past_end(m) == 1 then
        set_character_animation(m, CHAR_ANIM_FLUTTERKICK)
    end
    return 0
end

function omm_act_hold_water_idle(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    if m.actionArg ~= 0 then
        omm_act_submerged_idle_step(m, true, m.actionArg == 2 and CHAR_ANIM_STOP_GRAB_OBJ_WATER or CHAR_ANIM_WATER_ACTION_END_WITH_OBJ, 1.0)
        if is_anim_at_end(m) == 1 then
            m.actionArg = 0
        end
    else
        omm_act_submerged_idle_step(m, true, CHAR_ANIM_WATER_IDLE_WITH_OBJ, m.faceAngle.x < -0x1000 and 3.0 or 1.0)
    end
    return 0
end

function omm_act_hold_swimming_end(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = m.forwardVel - 0.25
    set_character_animation(m, CHAR_ANIM_SWIM_WITH_OBJ_PART2)
    omm_act_submerged_common_swimming_step(m, true)
    return 0
end

function omm_act_hold_breaststroke(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = m.forwardVel + 1.0 * b2n[m.actionTimer < 6] + 2.0 * b2n[m.actionTimer >= 9]
    m.actionState = m.actionState + b2n[m.actionTimer >= 2 and m.actionTimer < 6 and (m.controller.buttonPressed & A_BUTTON) ~= 0]
    if m.actionState ~= 0 and m.actionTimer == 9 then
        mario_anim_set_frame(m.marioObj.header.gfx.animInfo, 0)
        m.actionState = 0
        m.actionTimer = 1
    end
    set_character_animation(m, CHAR_ANIM_SWIM_WITH_OBJ_PART1)
    omm_act_submerged_common_swimming_step(m, true)
    if m.actionTimer == 1 then
        mario_play_sound(m, SOUND_ACTION_SWIM)
    end
    return 0
end

function omm_act_hold_flutter_kick(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = approach_f32(m.forwardVel, OMM_MARIO_FLUTTER_KICK_MAX_SPEED(true), 0.4, 0.2)
    omm_act_submerged_common_swimming_step(m, true)
    if m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_FLUTTERKICK_WITH_OBJ then
        local frame = m.marioObj.header.gfx.animInfo.animFrame
        if frame == 0 or frame == 12 then
            mario_play_sound(m, SOUND_ACTION_UNKNOWN434)
        end
    elseif is_anim_past_end(m) == 1 then
        set_character_animation(m, CHAR_ANIM_FLUTTERKICK_WITH_OBJ)
    end
    return 0
end

function omm_act_knockback_water(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    omm_act_submerged_stationary_slow_down(m, 1.5)
    perform_water_step(m)

    local animID = (m.action == ACT_BACKWARD_WATER_KB and CHAR_ANIM_BACKWARDS_WATER_KB or CHAR_ANIM_WATER_FORWARD_KB)
    set_character_anim_with_accel(m, animID, 0x18000)
    m.marioBodyState.headAngle.x = 0
    if is_anim_at_end(m) == 1 then
        m.invincTimer = 30 * b2n[m.actionArg > 0]
        omm_mario_set_action(m, m.health < 0x100 and ACT_WATER_DEATH or ACT_WATER_IDLE, 0, 0)
    end
    return 0
end

function omm_act_water_throw(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = approach_f32(m.forwardVel, 0, 0, 0.5)
    omm_act_submerged_idle_step(m, m.heldObj ~= nil, CHAR_ANIM_WATER_THROW_OBJ, 2.0)
    if m.heldObj ~= nil then
        m.actionTimer = m.actionTimer + 1
        if m.actionTimer > 3 then
            mario_throw_held_object(m)
        end
    end
    if omm_action_condition(m, m.heldObj == nil and is_anim_at_end(m) == 1, ACT_WATER_IDLE, 0) then
        return 0
    end
    return 0
end

function omm_act_water_punch(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    m.forwardVel = approach_f32(m.forwardVel, 0, 0, 1)
    if m.actionState == 0 then
        omm_act_submerged_idle_step(m, false, CHAR_ANIM_WATER_GRAB_OBJ_PART1, 2.0)
        if is_anim_at_end(m) == 1 then
            m.actionState = 1
            if m.marioObj.collidedObjInteractTypes & INTERACT_GRABBABLE ~= 0 then
                local obj = mario_get_collided_object(m, INTERACT_GRABBABLE)
                local dx = obj.oPosX - m.pos.x
                local dz = obj.oPosZ - m.pos.z
                local dAngleToObject = atan2s(dz, dx) - m.faceAngle.y
                if math_abs(dAngleToObject) < 0x2AAA then
                    m.usedObj = obj
                    mario_grab_used_object(m)
                    m.marioBodyState.grabPos = GRAB_POS_LIGHT_OBJ
                    m.actionState = 2
                end
            end
        end

    elseif m.actionState == 1 then
        omm_act_submerged_idle_step(m, false, CHAR_ANIM_WATER_GRAB_OBJ_PART2, 2.0)
        if omm_action_condition(m, is_anim_at_end(m) == 1, ACT_WATER_ACTION_END, 0) then
            return 0
        end

    elseif m.actionState == 2 then
        omm_act_submerged_idle_step(m, true, CHAR_ANIM_WATER_PICK_UP_OBJ, 2.0)
        if is_anim_at_end(m) == 1 then
            if omm_action_condition(m, m.heldObj ~= nil and obj_has_behavior_id(m.heldObj, id_bhvKoopaShellUnderwater) == 1, ACT_WATER_SHELL_SWIMMING, 0) then
                return 0
            end
            if omm_action_condition(m, true, ACT_HOLD_WATER_IDLE, 2) then
                return 0
            end
        end
    end
    return 0
end

function omm_act_water_first_person(m)
    m.faceAngle.z = 0
    local animID = is_anim_at_end(m) and CHAR_ANIM_FIRST_PERSON or m.marioObj.header.gfx.animInfo.animID
    omm_act_submerged_update_swimming_speed(m, false)
    perform_water_step(m)
    set_character_animation(m, animID)
    omm_act_submerged_set_swimming_at_surface_particles(m, PARTICLE_IDLE_WATER_WAVE)
    return 0
end

function omm_act_water_shell_swimming(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    -- Pitch
    local targetPitch = s16(-250.0 * m.controller.stickY)
    m.faceAngle.x = targetPitch - approach_s32(s16(targetPitch - m.faceAngle.x), 0, 0x200, 0x200)

    -- Yaw
    local yawVel = s16(0x300 * math_abs(m.controller.stickX / 64.0))
    m.faceAngle.y = m.intendedYaw - approach_s32(s16(m.intendedYaw - m.faceAngle.y), 0, yawVel, yawVel)

    -- Roll
    local targetRoll = s16(0x1800 * m.controller.stickX / 64.0)
    m.faceAngle.z = approach_s32(m.faceAngle.z, targetRoll, 0x400, 0x400)

    -- Step
    m.forwardVel = approach_f32(m.forwardVel, OMM_MARIO_WATER_SHELL_MAX_SPEED, 4, 1)
    m.vel.x = m.forwardVel * coss(m.faceAngle.x) * sins(m.faceAngle.y)
    m.vel.y = m.forwardVel * sins(m.faceAngle.x)
    m.vel.z = m.forwardVel * coss(m.faceAngle.x) * coss(m.faceAngle.y)
    omm_act_submerged_perform_water_step_and_correct_pitch_and_yaw(m)

    -- Animation and sound
    m.particleFlags = m.particleFlags | (m.pos.y >= m.waterLevel - OMM_MARIO_WATER_PARTICLES_SURFACE_OFFSET and PARTICLE_WAVE_TRAIL or (PARTICLE_BUBBLE | (PARTICLE_PLUNGE_BUBBLE * b2n[m.marioObj.oTimer % 3 == 0])))
    m.marioBodyState.headAngle.x = approach_s32(m.marioBodyState.headAngle.x, 0, 0x200, 0x200)
    set_character_anim_with_accel(m, CHAR_ANIM_FLUTTERKICK_WITH_OBJ, 0x20000)
    omm_act_submerged_set_swimming_at_surface_particles(m, PARTICLE_WAVE_TRAIL)
    local frame = m.marioObj.header.gfx.animInfo.animFrame
    if frame == 0 or frame == 12 then
        mario_play_sound(m, SOUND_ACTION_UNKNOWN434)
    end

    return 0
end

function omm_act_water_ground_pound(m)
    if omm_action_not_odyssey_moveset(m, ACT_WATER_IDLE, 0) then return 1 end
    if omm_action_condition(m, (m.flags & MARIO_METAL_CAP) ~= 0, ACT_METAL_WATER_FALLING, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return 1 end

    -- Approach angles instead of setting them directly to not break the transition to water dashing
    local marioGfx = m.marioObj.header.gfx
    m.faceAngle.x = s16(0 - approach_s32(s16(0 - m.faceAngle.x), 0, 0x800, 0x800))
    m.faceAngle.z = s16(0 - approach_s32(s16(0 - m.faceAngle.z), 0, 0x800, 0x800))
    marioGfx.angle.x = s16(0 - approach_s32(s16(0 - marioGfx.angle.x), 0, 0x800, 0x800))
    marioGfx.angle.y = s16(m.faceAngle.y - approach_s32(s16(m.faceAngle.y - marioGfx.angle.y), 0, 0x800, 0x800))
    marioGfx.angle.z = s16(0 - approach_s32(s16(0 - marioGfx.angle.z), 0, 0x800, 0x800))

    if m.actionState == 0 then
        m.vel.y = 0
        mario_set_forward_vel(m, 0)
        set_character_anim_with_accel(m, CHAR_ANIM_START_GROUND_POUND, 0x14000)

        if m.actionTimer < 10 then
            local yOffset = 20 - 2 * m.actionTimer
            if m.pos.y + yOffset + 160 < m.ceilHeight then
                m.pos.y = m.pos.y + yOffset
                vec3f_copy(marioGfx.pos, m.pos)
            end
        end

        m.actionTimer = m.actionTimer + 1
        if m.actionTimer >= 12 then
            play_character_sound(m, CHAR_SOUND_GROUND_POUND_WAH)
            play_sound(SOUND_ACTION_UNKNOWN430, marioGfx.cameraToObject)
            m.actionState = 1
            m.actionTimer = 0
        end
    else
        if m.actionState == 1 or (m.controller.buttonDown & Z_TRIG) ~= 0 then
            m.vel.y = math_min(m.vel.y, -80)
            m.actionState = 2
        end

        mario_set_forward_vel(m, 0)
        m.vel.y = m.vel.y + 5
        m.particleFlags = m.particleFlags | PARTICLE_PLUNGE_BUBBLE | PARTICLE_BUBBLE
        m.actionTimer = m.actionTimer + 1
        m.health = m.health - 3
        set_character_animation(m, CHAR_ANIM_GROUND_POUND)

        local floorHeight = m.floorHeight
        local step = perform_water_step(m)
        if m.pos.y < floorHeight then
            m.pos.y = floorHeight
            marioGfx.pos.y = floorHeight
            step = WATER_STEP_HIT_FLOOR
        end

        if omm_action_condition(m, m.vel.y >= 0, ACT_WATER_IDLE, 0) then return 0 end
        if omm_action_condition(m, step == WATER_STEP_HIT_FLOOR, ACT_OMM_WATER_GROUND_POUND_LAND, 0) then
            m.particleFlags = m.particleFlags | PARTICLE_MIST_CIRCLE | PARTICLE_HORIZONTAL_STAR
            return 0
        end
    end
    return 0
end

function omm_act_water_ground_pound_land(m)
    if omm_action_not_odyssey_moveset(m, ACT_WATER_IDLE, 0) then return 1 end
    if omm_action_condition(m, (m.flags & MARIO_METAL_CAP) ~= 0, ACT_METAL_WATER_FALL_LAND, 0) then return 1 end

    m.vel.y = 0
    mario_set_forward_vel(m, 0)
    stationary_ground_step(m)
    if m.actionState == 0 then
        set_character_anim_with_accel(m, CHAR_ANIM_GROUND_POUND_LANDING, 0xC000)
        if omm_action_a_pressed(m, true, ACT_OMM_WATER_GROUND_POUND_JUMP, 0) then return 0 end
        if m.actionTimer >= 6 then
            m.actionState = 1
            m.actionTimer = 0
        end
    else
        set_character_animation(m, CHAR_ANIM_STOP_SLIDE)
        if omm_action_condition(m, m.actionTimer >= 18, ACT_WATER_IDLE, 0) then return 0 end
    end
    m.actionTimer = m.actionTimer + 1
    return 0
end

function omm_act_water_ground_pound_jump(m)
    if omm_action_not_odyssey_moveset(m, ACT_WATER_IDLE, 0) then return 1 end
    if omm_action_condition(m, (m.flags & MARIO_METAL_CAP) ~= 0, ACT_METAL_WATER_FALLING, 0) then return 1 end
    if omm_action_z_pressed(m, true, ACT_OMM_WATER_GROUND_POUND, 0) then return 1 end
    if omm_action_b_pressed(m, true, ACT_OMM_WATER_DASH, 0) then return 1 end

    m.vel.y = 48 - 2 * m.actionTimer
    mario_set_forward_vel(m, 0)
    m.angleVel.x = 0
    m.angleVel.y = 0
    m.faceAngle.x = approach_s32(m.faceAngle.x, 0, 0x200, 0x200)
    m.faceAngle.z = approach_s32(m.faceAngle.z, 0, 0x100, 0x100)
    perform_water_step(m)

    set_character_animation(m, CHAR_ANIM_DOUBLE_JUMP_RISE)
    local g = omm_data_get_mario(m)
    if m.actionTimer == 0 or (g.spinYaw ~= 0 and g.spinYaw < 65536) then
        g.spinYaw = math_min(g.spinYaw + (0x90 * m.vel.y), 65536)
    else
        g.spinYaw = 0
    end
    m.actionTimer = m.actionTimer + 1
    m.marioObj.header.gfx.angle.y = m.faceAngle.y + g.spinYaw
    m.particleFlags = m.particleFlags | PARTICLE_PLUNGE_BUBBLE | PARTICLE_BUBBLE
    return 0
end

function omm_act_water_dash(m)
    if omm_action_not_odyssey_moveset(m, ACT_WATER_IDLE, 0) then return 1 end
    if omm_action_condition(m, m.flags & MARIO_METAL_CAP ~= 0, ACT_METAL_WATER_FALLING, 0) then return 1 end

    -- Speed
    m.forwardVel = OMM_MARIO_WATER_DASH_MAX_SPEED
    m.vel.x = m.forwardVel * coss(m.faceAngle.x) * sins(m.faceAngle.y)
    m.vel.y = m.forwardVel * sins(m.faceAngle.x)
    m.vel.z = m.forwardVel * coss(m.faceAngle.x) * coss(m.faceAngle.y)

    -- Pitch
    local targetPitch = s16(-250.0 * m.controller.stickY)
    m.faceAngle.x = targetPitch - approach_s32(s16(targetPitch - m.faceAngle.x), 0, 0x200, 0x200)

    -- Yaw
    local yawVel = s16(0x200 * math_abs(m.controller.stickX / 64.0))
    m.faceAngle.y = m.intendedYaw - approach_s32(s16(m.intendedYaw - m.faceAngle.y), 0, yawVel, yawVel)

    -- Roll
    local targetRoll = s16(0x1800 * m.controller.stickX / 64.0)
    m.faceAngle.z = approach_s32(m.faceAngle.z, targetRoll, 0x400, 0x400)

    -- Step
    local step = omm_act_submerged_perform_water_step_and_correct_pitch_and_yaw(m)
    if step == WATER_STEP_HIT_WALL and m.wall ~= nil then
        local v = vec3f_normalize(vec3f_copy(gVec3fZero(), m.vel))
        local n = { x = m.wall.normal.x, y = m.wall.normal.y, z = m.wall.normal.z }
        local dot = vec3f_dot(v, n)
        if dot < -0.85 then
            m.vel.y = m.vel.y / 1.5
            mario_set_forward_vel(m, m.forwardVel / 1.5)
            play_character_sound(m, CHAR_SOUND_OOOF2)
            m.particleFlags = m.particleFlags | PARTICLE_VERTICAL_STAR
            if omm_action_condition(m, true, ACT_BACKWARD_WATER_KB, 0) then
                return 0
            end
        end
    end

    -- Animation
    m.health = m.health - 2
    m.particleFlags = m.particleFlags | PARTICLE_PLUNGE_BUBBLE | PARTICLE_BUBBLE
    m.marioBodyState.headAngle.x = approach_s32(m.marioBodyState.headAngle.x, 0, 0x200, 0x200)
    set_character_anim_with_accel(m, CHAR_ANIM_FLUTTERKICK, 0x30000)
    omm_act_submerged_set_swimming_at_surface_particles(m, PARTICLE_WAVE_TRAIL)
    m.actionTimer = m.actionTimer + 1
    if m.actionTimer % 4 == 0 then
        mario_play_sound(m, SOUND_ACTION_UNKNOWN434)
    end

    return 0
end

function omm_act_cappy_throw_water(m)
    local isOdysseyMoveset = omm_is_odyssey_moveset(m)
    if omm_action_condition(m, (m.flags & MARIO_METAL_CAP) ~= 0, ACT_METAL_WATER_FALLING, 0) then return 1 end
    if omm_action_a_pressed(m, isOdysseyMoveset, ACT_BREASTSTROKE, 0) then return 1 end
    if omm_action_b_pressed(m, isOdysseyMoveset, ACT_WATER_PUNCH, 0) then return 1 end

    if m.actionTimer == 0 then
        m.angleVel.x = m.vel.x
        m.angleVel.y = m.vel.y
        m.angleVel.z = m.vel.z
    end
    m.vel.x = m.angleVel.x * 0.9 ^ (m.actionTimer)
    m.vel.y = m.angleVel.y * 0.9 ^ (m.actionTimer)
    m.vel.z = m.angleVel.z * 0.9 ^ (m.actionTimer)
    mario_set_forward_vel(m, math_sqrt(m.vel.x^2 + m.vel.z^2))
    m.actionTimer = m.actionTimer + 1

    perform_water_step(m)
    if omm_action_condition(m, omm_mario_update_cappy_throw_anim(m), ACT_WATER_ACTION_END, 0) then return 0 end
    return 0
end
