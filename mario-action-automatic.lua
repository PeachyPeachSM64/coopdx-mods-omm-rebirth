-- Local variables for globally defined variables and functions --
local vec3f_copy, clamp, relerp, s16 =
      vec3f_copy, clamp, relerp, s16
------------------------------------------------------------------

local HANGING_ACTIONS = {
    [ACT_START_HANGING] = true,
    [ACT_HANGING] = true,
    [ACT_HANG_MOVING] = true,
}

local sHangingMaxHeight = {}

-- Update all hanging heights at the end of the frame
-- to make sure the anim parts pos are synced with the gfx pos
omm_hook_event(HOOK_UPDATE, function ()
    for i = 0, MAX_PLAYERS - 1 do
        local m = gMarioStates[i]
        if m.marioObj and m.marioObj.header.gfx.sharedChild then
            if not sHangingMaxHeight[i] then
                sHangingMaxHeight[i] = { height = 0, model = nil }
            end

            -- reset height if the model changes or if Mario is not in a hanging action
            local model = m.marioObj.header.gfx.sharedChild._pointer
            if model ~= sHangingMaxHeight[i].model or not HANGING_ACTIONS[m.action] then
                sHangingMaxHeight[i].height = 0
                sHangingMaxHeight[i].model = model

            -- compute hanging height
            else
                local lhand = mario_get_hand_pos(m, true)
                local rhand = mario_get_hand_pos(m, false)
                sHangingMaxHeight[i].height = math.max(sHangingMaxHeight[i].height, math.max(lhand.y, rhand.y) - m.marioObj.header.gfx.pos.y)
            end
        end
    end
end)

local function omm_act_hanging_get_height(m)
    return sHangingMaxHeight[m.playerIndex] and sHangingMaxHeight[m.playerIndex].height or 0
end

local function omm_act_hanging_update(m)
    m.vel.y = 0
    m.pos.y = m.ceilHeight - 160
    m.peakHeight = m.pos.y
    mario_set_forward_vel(m, 0)
    vec3f_copy(m.marioObj.header.gfx.pos, m.pos)
    vec3s_set(m.marioObj.header.gfx.angle, 0, m.faceAngle.y, 0)
    m.marioObj.header.gfx.pos.y = m.ceilHeight - omm_act_hanging_get_height(m)
end

----------
-- Init --
----------

-- Fix fake pole grabs
function omm_act_grab_pole_init(m)
    local pole = m.usedObj
    if pole == nil then return end
    local poleMin = pole.oPosY - pole.hitboxDownOffset + 5.0
    local poleMax = pole.oPosY + pole.hitboxHeight - 100.0
    m.pos.x = pole.oPosX
    m.pos.z = pole.oPosZ
    m.pos.y = clamp(m.pos.y, poleMin, poleMax)
    m.marioObj.oMarioPolePos = m.pos.y - pole.oPosY
end

function omm_act_ledge_climb_slow_init(m)
    omm_mario_set_action(m, ACT_LEDGE_CLIMB_FAST, 0, 0)
end

function omm_act_start_hanging_init(m)
    omm_mario_init_action(m, 0, 0, 0, nil, CHAR_SOUND_WHOA)
end

------------
-- Cancel --
------------

function omm_act_start_hanging_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_a_pressed(m, true, ACT_FREEFALL, 0) then return end
    if omm_action_b_pressed(m, true, ACT_FREEFALL, 0) then return end
    if omm_action_condition(m, m.ceil == nil or m.ceil.type ~= SURFACE_HANGABLE, ACT_FREEFALL, 0) then return end
    if omm_action_condition(m, m.input & INPUT_NONZERO_ANALOG ~= 0 and m.actionTimer >= 15, ACT_HANG_MOVING, 0) then return end
    set_character_anim_with_accel(m, CHAR_ANIM_HANG_ON_CEILING, 0x20000)
    if omm_action_condition(m, is_anim_at_end(m) == 1, ACT_HANGING, 0) then return end
end

function omm_act_hanging_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_a_pressed(m, true, ACT_FREEFALL, 0) then return end
    if omm_action_b_pressed(m, true, ACT_FREEFALL, 0) then return end
    if omm_action_condition(m, m.ceil == nil or m.ceil.type ~= SURFACE_HANGABLE, ACT_FREEFALL, 0) then return end
    if omm_action_condition(m, m.input & INPUT_NONZERO_ANALOG ~= 0, ACT_HANG_MOVING, m.actionArg) then return end
end

function omm_act_hang_moving_cancel(m)
    if omm_action_z_pressed(m, true, ACT_GROUND_POUND, 0) then return end
    if omm_action_a_pressed(m, true, ACT_FREEFALL, 0) then return end
    if omm_action_b_pressed(m, true, ACT_FREEFALL, 0) then return end
    if omm_action_condition(m, m.ceil == nil or m.ceil.type ~= SURFACE_HANGABLE, ACT_FREEFALL, 0) then return end
    set_character_anim_with_accel(m, m.marioObj.header.gfx.animInfo.animID, 0x20000)
end

function omm_act_holding_pole_cancel(m)
    if omm_action_z_pressed(m, true, ACT_FREEFALL, 0) then
        mario_set_forward_vel(m, -10)
    end
end

function omm_act_climbing_pole_cancel(m)
    if (m.controller.buttonDown & B_BUTTON) ~= 0 then
        m.controller.stickY = m.controller.stickY * 2
    end
end

function omm_act_top_of_pole_transition_cancel(m)
    set_character_anim_with_accel(m, m.marioObj.header.gfx.animInfo.animID, 0x20000)
end

function omm_act_top_of_pole_cancel(m)
    if omm_action_z_pressed(m, true, ACT_TOP_OF_POLE_JUMP, 0) then m.vel.y = 48 end
end

------------
-- Update --
------------

function omm_act_start_hanging(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    omm_act_hanging_update(m)
    set_character_anim_with_accel(m, CHAR_ANIM_HANG_ON_CEILING, 0x20000)
    play_sound_if_no_flag(m, SOUND_ACTION_HANGING_STEP, MARIO_ACTION_SOUND_PLAYED)
    return 0
end

function omm_act_hanging(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    omm_act_hanging_update(m)
    set_character_anim_with_accel(m, m.actionArg ~= 0 and CHAR_ANIM_HANDSTAND_LEFT or CHAR_ANIM_HANDSTAND_RIGHT, 0x10000)
    return 0
end

function omm_act_hang_moving(m)
    if not omm_is_odyssey_moveset(m) then return EXECUTE_VANILLA_ACTION end

    -- Update velocity
    m.forwardVel = approach_f32(m.forwardVel, OMM_MARIO_HANG_MAX_SPEED * math.min(m.intendedMag, 32.0) / 32.0, 2.0, 4.0)
    local handling = omm_mario_get_handling(m, { vel = 1, mag = 1 }, 4.0, OMM_MARIO_HANG_MAX_SPEED, 0x800, 0x2000)
    m.faceAngle.y = m.intendedYaw - approach_s32(s16(m.intendedYaw - m.faceAngle.y), 0, handling, handling)
    m.slideYaw = m.faceAngle.y
    mario_set_forward_vel(m, m.forwardVel)

    -- Step
    local ny = m.ceil and m.ceil.normal.y or -1
    local nextPos = {
        x = m.pos.x - ny * m.vel.x,
        y = m.pos.y,
        z = m.pos.z - ny * m.vel.z,
    }
    local step = perform_hanging_step(m, nextPos)
    vec3f_copy(m.marioObj.header.gfx.pos, m.pos)
    vec3s_set(m.marioObj.header.gfx.angle, 0, m.faceAngle.y, 0)
    m.marioObj.header.gfx.pos.y = m.ceilHeight - omm_act_hanging_get_height(m)
    if omm_action_condition(m, step == 2, ACT_FREEFALL, 0) then return 0 end -- HANG_LEFT_CEIL

    -- Animation
    local animSpeed = math.floor(relerp(m.forwardVel, 0, OMM_MARIO_HANG_MAX_SPEED, 1.0, 2.0) * 0x10000)
    set_character_anim_with_accel(m, m.actionArg ~= 0 and CHAR_ANIM_MOVE_ON_WIRE_NET_RIGHT or CHAR_ANIM_MOVE_ON_WIRE_NET_LEFT, animSpeed)
    if is_anim_past_frame(m, 12) == 1 then
        play_sound_if_no_flag(m, SOUND_ACTION_HANGING_STEP, MARIO_ACTION_SOUND_PLAYED)
    end
    if is_anim_past_end(m) == 1 then
        m.actionArg = 1 - m.actionArg
        m.flags = m.flags & ~MARIO_ACTION_SOUND_PLAYED
        if omm_action_condition(m, m.input & INPUT_NONZERO_ANALOG == 0, ACT_HANGING, m.actionArg) then return 1 end
    end

    return 0
end
