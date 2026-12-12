-- Local variables for globally defined variables and functions --
local math_max, math_abs, atan2s, vec3f_copy, if_then_else, clamp, invlerp, s16, u16 =
      math.max, math.abs, atan2s, vec3f_copy, if_then_else, clamp, invlerp, s16, u16
local omm_model_get_hook_render_id = omm_model_get_hook_render_id
local omm_data_get_mario = omm_data_get_mario
------------------------------------------------------------------

local m0 = gMarioStates[0]

----------
-- Data --
----------

local function omm_mario_update_data(m)
    local g = omm_data_get_mario(m)

    -- Update some flags on ground
    if (m.action & ACT_FLAG_AIR) == 0 then
        g.wallSlideHeight = gLevelValues.cellHeightLimit
        g.wallSlideJumped = 0
        g.wallSlideAngle = 0
        g.midairSpinTimer = 0
        g.midairSpinCounter = 0
        g.airCombo = 0
    end
end

--------------
-- Handling --
--------------

local sOmmHandlingParams = {

    -- Moving actions
    [ACT_WALKING]                              = { vel =   1, mag = 1.0 },
    [ACT_HOLD_WALKING]                         = { vel =   1, mag = 1.0 },
    [ACT_HOLD_HEAVY_WALKING]                   = { vel =   1, mag = 1.0 },
    [ACT_FINISH_TURNING_AROUND]                = { vel =   1, mag = 1.0 },
    [ACT_RIDING_SHELL_GROUND]                  = { vel =   1, mag = 1.0 },
    [ACT_CRAWLING]                             = { vel =   1, mag = 1.0 },
    [ACT_BURNING_GROUND]                       = { vel =   1, mag = 1.0 },
    [ACT_JUMP_LAND]                            = { vel =   1, mag = 1.0 },
    [ACT_FREEFALL_LAND]                        = { vel =   1, mag = 1.0 },
    [ACT_DOUBLE_JUMP_LAND]                     = { vel =   1, mag = 1.0 },
    [ACT_SIDE_FLIP_LAND]                       = { vel =   1, mag = 1.0 },
    [ACT_HOLD_JUMP_LAND]                       = { vel =   1, mag = 1.0 },
    [ACT_HOLD_FREEFALL_LAND]                   = { vel =   1, mag = 1.0 },
    [ACT_QUICKSAND_JUMP_LAND]                  = { vel =   1, mag = 1.0 },
    [ACT_HOLD_QUICKSAND_JUMP_LAND]             = { vel =   1, mag = 1.0 },
    [ACT_TRIPLE_JUMP_LAND]                     = { vel =   1, mag = 1.0 },
    [ACT_LONG_JUMP_LAND]                       = { vel =   1, mag = 1.0 },
    [ACT_BACKFLIP_LAND]                        = { vel =   1, mag = 1.0 },

    -- Airborne action
    [ACT_JUMP]                                 = { vel =   1, mag = 1.0 },
    [ACT_DOUBLE_JUMP]                          = { vel =   1, mag = 1.0 },
    [ACT_TRIPLE_JUMP]                          = { vel =   1, mag = 1.0 },
    [ACT_STEEP_JUMP]                           = { vel =   1, mag = 1.0 },
    [ACT_WALL_KICK_AIR]                        = { vel = 100, mag = 1.0 },
    [ACT_LONG_JUMP]                            = { vel = 100, mag = 1.0 },
    [ACT_WATER_JUMP]                           = { vel =   1, mag = 1.0, cond_f = function (m) return m.vel.y <= 0 end },
    [ACT_DIVE]                                 = { vel = 100, mag = 1.0 },
    [ACT_SIDE_FLIP]                            = { vel = 100, mag = 1.0 },
    [ACT_FREEFALL]                             = { vel =   1, mag = 1.0 },
    [ACT_TOP_OF_POLE_JUMP]                     = { vel =   1, mag = 1.0 },
    [ACT_RIDING_SHELL_JUMP]                    = { vel =   1, mag = 1.0 },
    [ACT_RIDING_SHELL_FALL]                    = { vel =   1, mag = 1.0 },
    [ACT_VERTICAL_WIND]                        = { vel =   1, mag = 1.0 },
    [ACT_HOLD_JUMP]                            = { vel =   1, mag = 1.0 },
    [ACT_HOLD_FREEFALL]                        = { vel =   1, mag = 1.0 },
    [ACT_HOLD_WATER_JUMP]                      = { vel =   1, mag = 1.0, cond_f = function (m) return m.vel.y <= 0 end },
    [ACT_FORWARD_ROLLOUT]                      = { vel =   1, mag = 1.0 },
    [ACT_BACKWARD_ROLLOUT]                     = { vel =   1, mag = 1.0 },
    [ACT_JUMP_KICK]                            = { vel =   1, mag = 1.0 },
    [ACT_CRAZY_BOX_BOUNCE]                     = { vel =   1, mag = 1.0 },
    [ACT_BURNING_JUMP]                         = { vel =   1, mag = 1.0 },
    [ACT_BURNING_FALL]                         = { vel =   1, mag = 1.0 },
    [ACT_LAVA_BOOST]                           = { vel =   1, mag = 1.0 },
    [ACT_HANG_MOVING]                          = { vel =   1, mag = 1.0 },
    [ACT_OMM_GROUND_POUND_JUMP]                = { vel =   1, mag = 1.0 },
    [ACT_OMM_ROLL_AIR]                         = { vel =   1, mag = 2.0 },
    [ACT_OMM_SPIN_AIR]                         = { vel =   1, mag = 1.0 },
    [ACT_OMM_SPIN_JUMP]                        = { vel =   1, mag = 1.0 },
    [ACT_OMM_MIDAIR_SPIN]                      = { vel =   1, mag = 1.0 },
    [ACT_OMM_RAINBOW_SPIN]                     = { vel =   1, mag = 1.0 },
    [ACT_OMM_CAPPY_BOUNCE]                     = { vel =   1, mag = 1.0 },
    [ACT_OMM_CAPPY_VAULT]                      = { vel =   1, mag = 1.0 },
    [ACT_OMM_CAPPY_THROW_AIRBORNE]             = { vel =   1, mag = 1.0 },

    -- Metal water actions
    [ACT_METAL_WATER_WALKING]                  = { vel =   1, mag = 1.5 },
    [ACT_HOLD_METAL_WATER_WALKING]             = { vel =   1, mag = 1.5 },
    [ACT_METAL_WATER_FALLING]                  = { vel =   1, mag = 1.5 },
    [ACT_HOLD_METAL_WATER_FALLING]             = { vel =   1, mag = 1.5 },
    [ACT_METAL_WATER_FALL_LAND]                = { vel =   1, mag = 1.5 },
    [ACT_HOLD_METAL_WATER_FALL_LAND]           = { vel =   1, mag = 1.5 },
    [ACT_METAL_WATER_JUMP]                     = { vel =   1, mag = 1.5 },
    [ACT_HOLD_METAL_WATER_JUMP]                = { vel =   1, mag = 1.5 },
    [ACT_METAL_WATER_JUMP_LAND]                = { vel =   1, mag = 1.5 },
    [ACT_HOLD_METAL_WATER_JUMP_LAND]           = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_WALKING]              = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_CRAWLING]             = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_JUMP]                 = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_JUMP_LAND]            = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_DOUBLE_JUMP]          = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND]     = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_TRIPLE_JUMP]          = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND]     = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_BACKFLIP_LAND]        = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_SIDE_FLIP]            = { vel = 100, mag = 1.5 },
    [ACT_OMM_METAL_WATER_SIDE_FLIP_LAND]       = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_LONG_JUMP]            = { vel = 100, mag = 1.5 },
    [ACT_OMM_METAL_WATER_LONG_JUMP_LAND]       = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_FREEFALL]             = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_FREEFALL_LAND]        = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_WALL_KICK_AIR]        = { vel = 100, mag = 1.5 },
    [ACT_OMM_METAL_WATER_JUMP_KICK]            = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_DIVE]                 = { vel = 100, mag = 1.5 },
    [ACT_OMM_METAL_WATER_GROUND_POUND_JUMP]    = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_SPIN_AIR]             = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_SPIN_JUMP]            = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_CAPPY_BOUNCE]         = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_CAPPY_VAULT]          = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE] = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_HOLD_IDLE]            = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_HOLD_WALKING]         = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_HOLD_JUMP]            = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_HOLD_JUMP_LAND]       = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_HOLD_FREEFALL]        = { vel =   1, mag = 1.5 },
    [ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND]   = { vel =   1, mag = 1.5 },
}

function omm_mario_get_handling(m, params, vmin, vmax, hmin, hmax)
    local vel = math_max(math_abs(m.forwardVel), params.vel)
    local mag = m.intendedMag / (32 * params.mag)
    if m.action == ACT_JUMP_KICK and m.actionArg == 1 then vel = vel / 1.5 end
    if (m.action & ACT_FLAG_RIDING_SHELL) ~= 0 then vmax = 48 end
    return ((hmin + (1.0 - invlerp(vel, vmin, vmax)^2) * (hmax - hmin)) * mag)
end

local function omm_mario_update_handling(m)
    if omm_is_odyssey_moveset(m) and (m.input & INPUT_NONZERO_ANALOG) ~= 0 then
        local params = sOmmHandlingParams[m.action]
        if params ~= nil and (params.cond_f == nil or params.cond_f(m)) then
            local handling = if_then_else(
                (m.action & ACT_FLAG_AIR) ~= 0,
                omm_mario_get_handling(m, params, 8, 24, 0x200, 0x2000),
                omm_mario_get_handling(m, params, 8, 32, 0x800, 0x4000)
            )
            m.faceAngle.y = s16(m.intendedYaw - approach_s32(s16(m.intendedYaw - m.faceAngle.y), 0, handling, handling))
            mario_set_forward_vel(m, m.forwardVel)
        end
    end
end

----------
-- Spin --
----------

local function omm_mario_get_spin_checkpoint(angle)
    return u16(u16(angle) / 0x4000)
end

local function omm_mario_get_spin_intended_next(cp, dir)
    return u16(u16(cp + dir + 4) & 3)
end

local function omm_mario_update_spin(m)
    local g = omm_data_get_mario(m)

    -- No spin if not Odyssey moveset
    if not omm_is_odyssey_moveset(m) then
        g.spinTimer = 0
        g.spinBufferTimer = 0
        g.spinNumHitCheckpoints = 0
        g.spinCheckpoint = -1
        g.spinDirection = 0
        g.midairSpinTimer = 0
        g.midairSpinCounter = 0
        return
    end

    if is_game_paused() then
        return
    end

    -- Update spin timer
    if g.spinTimer > 0 then
        g.spinTimer = g.spinTimer - 1
    end

    -- Update midair spin timer
    if g.midairSpinTimer > 0 then
        g.midairSpinTimer = g.midairSpinTimer - 1
    end

    -- Update spin buffer
    local controller = m.controller
    if controller.stickMag >= 40.0 then
        local cp = omm_mario_get_spin_checkpoint(atan2s(controller.stickY, controller.stickX))

        -- We first set the first cp
        if g.spinCheckpoint == -1 then
            g.spinCheckpoint = cp
            g.spinNumHitCheckpoints = g.spinNumHitCheckpoints + 1
            g.spinBufferTimer = OMM_MARIO_SPIN_BUFFER_DURATION

        -- Then we set the direction
        elseif g.spinDirection == 0 then
            if cp ~= g.spinCheckpoint then
                if cp == omm_mario_get_spin_intended_next(g.spinCheckpoint, -1) then
                    g.spinCheckpoint = cp
                    g.spinDirection = -1
                    g.spinNumHitCheckpoints = g.spinNumHitCheckpoints + 1
                    g.spinBufferTimer = OMM_MARIO_SPIN_BUFFER_DURATION
                elseif cp == omm_mario_get_spin_intended_next(g.spinCheckpoint, 1) then
                    g.spinCheckpoint = cp
                    g.spinDirection = 1
                    g.spinNumHitCheckpoints = g.spinNumHitCheckpoints + 1
                    g.spinBufferTimer = OMM_MARIO_SPIN_BUFFER_DURATION
                else
                    g.spinBufferTimer = 0
                end
            end

        -- And we check if the hit cp is the intended next
        elseif cp ~= g.spinCheckpoint then
            if cp == omm_mario_get_spin_intended_next(g.spinCheckpoint, g.spinDirection) then
                g.spinCheckpoint = cp
                g.spinNumHitCheckpoints = g.spinNumHitCheckpoints + 1
                g.spinBufferTimer = OMM_MARIO_SPIN_BUFFER_DURATION
            else
                g.spinBufferTimer = 0
            end
        end
    else
        g.spinBufferTimer = 0
    end

    -- Spin shortcut (Y)
    if not gOmmDisableFeatures.spinShortcut and (controller.buttonDown & omm_data_get_setting_buttons_spin(m)) ~= 0 then
        g.spinNumHitCheckpoints = OMM_MARIO_SPIN_MIN_HIT_CHECKPOINTS
    end

    -- If Mario has the Vanish cap, press (A) after a Midair Spin or during an Air Spin to perform or extend an Air Spin
    if (m.flags & MARIO_VANISH_CAP) ~= 0 and (m.prevAction == ACT_OMM_MIDAIR_SPIN or m.action == ACT_OMM_SPIN_AIR) and (controller.buttonPressed & A_BUTTON) ~= 0 then
        g.spinNumHitCheckpoints = OMM_MARIO_SPIN_MIN_HIT_CHECKPOINTS
    end

    -- If we successfully hit OMM_MARIO_SPIN_MIN_HIT_CHECKPOINTS checkpoints in a row, Mario can start spinning
    if g.spinNumHitCheckpoints == OMM_MARIO_SPIN_MIN_HIT_CHECKPOINTS then
        g.spinTimer = OMM_MARIO_SPIN_DURATION
        g.spinBufferTimer = 0
    end

    -- Update spin buffer timer
    if g.spinBufferTimer == 0 then
        g.spinNumHitCheckpoints = 0
        g.spinCheckpoint = -1
        g.spinDirection = 0
    else
        g.spinBufferTimer = g.spinBufferTimer - 1
    end
end

------------
-- Camera --
------------

local function omm_mario_update_camera(m)
    if m.playerIndex == 0 and not omm_camera_is_available() then
        local action = m0.action

        -- Not flying
        if (action & ACT_FLAG_FLYING) ~= ACT_FLAG_FLYING and action ~= ACT_SHOT_FROM_CANNON then
            local area = m0.area

            -- Area check
            if area ~= nil then
                local c = area.camera

                -- Camera check
                if c ~= nil and c.mode ~= CAMERA_MODE_NEWCAM then
                    local mode = c.mode
                    local group = (action & ACT_GROUP_MASK)

                    -- Return to default camera when leaving water
                    if (mode == CAMERA_MODE_WATER_SURFACE or mode == CAMERA_MODE_BEHIND_MARIO) and group ~= ACT_GROUP_SUBMERGED then
                        set_camera_mode(c, c.defMode, 0)
                    end

                    -- Set close camera if underwater with Metal Mario
                    if (mode == CAMERA_MODE_WATER_SURFACE or mode == CAMERA_MODE_BEHIND_MARIO) and (m0.flags & MARIO_METAL_CAP) ~= 0 then
                        set_camera_mode(c, CAMERA_MODE_CLOSE, 0)
                    end

                    -- Return to default camera when leaving water with Metal Mario
                    if mode == CAMERA_MODE_CLOSE and (m0.flags & MARIO_METAL_CAP) ~= 0 then
                        set_camera_mode(c, c.defMode, 0)
                    end
                end
            end
        end
    end
end

-------------
-- Physics --
-------------

local function omm_mario_update_physics(m)
    local action = m.action
    if action == ACT_OMM_WALL_SLIDE then m.vel.y = clamp(m.vel.y + 2.0, -32, 20)
    elseif action == ACT_OMM_SPIN_JUMP then m.vel.y = clamp(m.vel.y + 2.5, -20, 100)
    elseif action == ACT_OMM_SPIN_AIR then m.vel.y = clamp(m.vel.y + 2.5, -20, 100)
    elseif action == ACT_OMM_MIDAIR_SPIN then m.vel.y = clamp(m.vel.y + (4.0 - clamp((omm_data_get_mario(m).midairSpinCounter - 1) * 0.8, 0.01, 4.0)), -60, 0) end
end

---------
-- QoL --
---------

local function omm_mario_update_qol(m)
    local g = omm_data_get_mario(m)
    local marioGfx = m.marioObj.header.gfx
    local isOdysseyMoveset = omm_is_odyssey_moveset(m)

    -- No game over
    if not gOmmDisableFeatures.infiniteLives then
        m.numLives = math_max(m.numLives, 1)
    end

    -- No fall damage
    if isOdysseyMoveset then
        m.peakHeight = m.pos.y
    end

    -- No bad triple jump
    if isOdysseyMoveset then
        m.specialTripleJump = 0
    end

    -- Give 30 invincibility frames after a burn
    if isOdysseyMoveset and m.health > 0xFF and (m.action == ACT_BURNING_GROUND or m.action == ACT_BURNING_JUMP or m.action == ACT_BURNING_FALL) then
        m.invincTimer = 30
        marioGfx.node.flags = marioGfx.node.flags & ~GRAPH_RENDER_INVISIBLE
    end

    -- Fix CHAR_ANIM_FINAL_BOWSER_RAISE_HAND_SPIN
    if marioGfx.animInfo.animID == CHAR_ANIM_FINAL_BOWSER_RAISE_HAND_SPIN and m.action ~= ACT_JUMBO_STAR_CUTSCENE then
        g.gfxOffset.x = 0
        g.gfxOffset.y = 60
        g.gfxOffset.z = 0
        g.gfxOffset.active = true
    end

    -- Stop underwater shell music if not in ACT_WATER_SHELL_SWIMMING
    if m.playerIndex == 0 and m.action ~= ACT_WATER_SHELL_SWIMMING and m.heldObj ~= nil and obj_has_behavior_id(m.heldObj, id_bhvKoopaShellUnderwater) then
        stop_shell_music()
    end
end

-- Fix collision bugs during Mario's update
omm_hook_event(HOOK_BEFORE_MARIO_UPDATE, function (m)
    if omm_is_odyssey_moveset(m) then
        omm_set_level_values({
            fixCollisionBugs = 1,
            fixCollisionBugsFalseLedgeGrab = 1,
            fixCollisionBugsGroundPoundBonks = 1,
            fixCollisionBugsPickBestWall = 1,
            fixVanishFloors = 1,
        })
    end
end, 100)
omm_hook_event(HOOK_MARIO_UPDATE, function (m)
    omm_unset_level_values({
        "fixCollisionBugs",
        "fixCollisionBugsFalseLedgeGrab",
        "fixCollisionBugsGroundPoundBonks",
        "fixCollisionBugsPickBestWall",
        "fixVanishFloors",
    })
end, -100)

----------
-- Main --
----------

local function omm_mario_reset_fields()
    for i = 0, MAX_PLAYERS - 1 do
        local g = omm_data_get_mario({ playerIndex = i })

        -- State
        g.airCombo = 0

        -- Spin
        g.spinYaw = 0
        g.spinTimer = 0
        g.spinBufferTimer = 0
        g.spinNumHitCheckpoints = 0
        g.spinCheckpoint = -1
        g.spinDirection = 0
        g.spinDecel = 0

        -- Midair spin
        g.midairSpinTimer = 0
        g.midairSpinCounter = 0
    end
end

local function omm_mario_main(m)
    local index = m.playerIndex
    if gNetworkPlayers[index].connected then
        local marioObj = m.marioObj
        omm_mario_update_data(m)
        omm_mario_update_handling(m)
        omm_mario_update_spin(m)
        omm_mario_update_camera(m)
        omm_mario_update_physics(m)
        omm_mario_update_qol(m)
        marioObj.hookRender = omm_model_get_hook_render_id(index, m.character.type, 1)
        marioObj.globalPlayerIndex = network_global_index_from_local(index)

        -- Update Shadow position
        if marioObj.header.gfx.disableAutomaticShadowPos then
            vec3f_copy(marioObj.header.gfx.shadowPos, m.pos)
        end
    end
end

omm_hook_event(HOOK_ON_WARP, omm_mario_reset_fields)
omm_hook_event(HOOK_MARIO_UPDATE, omm_mario_main)
