-- Local variables for globally defined variables and functions --
------------------------------------------------------------------

local sOmmActionCancelTable = {

-- Stationary
[ACT_IDLE]                              = { cancel_f = omm_act_idle_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_PANTING]                           = { cancel_f = omm_act_panting_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_COUGHING]                          = { cancel_f = omm_act_coughing_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SHIVERING]                         = { cancel_f = omm_act_shivering_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STANDING_AGAINST_WALL]             = { cancel_f = omm_act_standing_against_wall_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_IN_QUICKSAND]                      = { cancel_f = omm_act_in_quicksand_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_START_CROUCHING]                   = { cancel_f = omm_act_crouching_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_CROUCHING]                         = { cancel_f = omm_act_crouching_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STOP_CROUCHING]                    = { cancel_f = omm_act_crouching_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_START_CRAWLING]                    = { cancel_f = omm_act_crawling_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STOP_CRAWLING]                     = { cancel_f = omm_act_crawling_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BRAKING_STOP]                      = { cancel_f = omm_act_braking_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_JUMP_LAND_STOP]                    = { cancel_f = omm_act_jump_land_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DOUBLE_JUMP_LAND_STOP]             = { cancel_f = omm_act_double_jump_land_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SIDE_FLIP_LAND_STOP]               = { cancel_f = omm_act_side_flip_land_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FREEFALL_LAND_STOP]                = { cancel_f = omm_act_freefall_land_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TRIPLE_JUMP_LAND_STOP]             = { cancel_f = omm_act_triple_jump_land_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BACKFLIP_LAND_STOP]                = { cancel_f = omm_act_backflip_land_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_LONG_JUMP_LAND_STOP]               = { cancel_f = omm_act_long_jump_land_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_GROUND_POUND_LAND]                 = { cancel_f = omm_act_ground_pound_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Moving
[ACT_WALKING]                           = { cancel_f = omm_act_walking_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TURNING_AROUND]                    = { cancel_f = omm_act_turning_around_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FINISH_TURNING_AROUND]             = { cancel_f = omm_act_finish_turning_around_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_RIDING_SHELL_GROUND]               = { cancel_f = omm_act_riding_shell_ground_cancel, },
[ACT_BRAKING]                           = { cancel_f = omm_act_braking_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_CRAWLING]                          = { cancel_f = omm_act_crawling_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DECELERATING]                      = { cancel_f = omm_act_decelerating_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BUTT_SLIDE]                        = { cancel_f = omm_act_slide_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STOMACH_SLIDE]                     = { cancel_f = omm_act_slide_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SLIDE_KICK_SLIDE]                  = { cancel_f = omm_act_slide_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_CROUCH_SLIDE]                      = { cancel_f = omm_act_crouch_slide_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_JUMP_LAND]                         = { cancel_f = omm_act_jump_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FREEFALL_LAND]                     = { cancel_f = omm_act_freefall_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DOUBLE_JUMP_LAND]                  = { cancel_f = omm_act_double_jump_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SIDE_FLIP_LAND]                    = { cancel_f = omm_act_side_flip_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TRIPLE_JUMP_LAND]                  = { cancel_f = omm_act_triple_jump_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BACKFLIP_LAND]                     = { cancel_f = omm_act_backflip_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_QUICKSAND_JUMP_LAND]               = { cancel_f = omm_act_quicksand_jump_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_LONG_JUMP_LAND]                    = { cancel_f = omm_act_long_jump_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DIVE_SLIDE]                        = { cancel_f = omm_act_slide_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BURNING_GROUND]                    = { cancel_f = omm_act_burning_ground_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_MOVE_PUNCHING]                     = { cancel_f = omm_act_move_punching_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_SPIN_GROUND]                   = { cancel_f = omm_act_spin_ground_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_CAPPY_THROW_GROUND]            = { cancel_f = omm_act_cappy_throw_ground_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Airborne
[ACT_JUMP]                              = { cancel_f = omm_act_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DOUBLE_JUMP]                       = { cancel_f = omm_act_double_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TRIPLE_JUMP]                       = { cancel_f = omm_act_triple_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FLYING_TRIPLE_JUMP]                = { cancel_f = omm_act_flying_triple_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BACKFLIP]                          = { cancel_f = omm_act_backflip_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_LONG_JUMP]                         = { cancel_f = omm_act_long_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FREEFALL]                          = { cancel_f = omm_act_freefall_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BUTT_SLIDE_AIR]                    = { cancel_f = omm_act_butt_slide_air_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SIDE_FLIP]                         = { cancel_f = omm_act_side_flip_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WALL_KICK_AIR]                     = { cancel_f = omm_act_wall_kick_air_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_JUMP]                        = { cancel_f = omm_act_water_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_WATER_JUMP]                   = { cancel_f = omm_act_water_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FLYING]                            = { cancel_f = omm_act_flying_cancel, },
[ACT_GROUND_POUND]                      = { cancel_f = omm_act_ground_pound_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_JUMP_KICK]                         = { cancel_f = omm_act_jump_kick_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BURNING_JUMP]                      = { cancel_f = omm_act_burning_air_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BURNING_FALL]                      = { cancel_f = omm_act_burning_air_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TOP_OF_POLE_JUMP]                  = { cancel_f = omm_act_top_of_pole_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_RIDING_SHELL_JUMP]                 = { cancel_f = omm_act_riding_shell_air_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_RIDING_SHELL_FALL]                 = { cancel_f = omm_act_riding_shell_air_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TWIRLING]                          = { cancel_f = omm_act_twirling_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SOFT_BONK]                         = { cancel_f = omm_act_soft_bonk_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FORWARD_ROLLOUT]                   = { cancel_f = omm_act_air_rollout_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BACKWARD_ROLLOUT]                  = { cancel_f = omm_act_air_rollout_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_LAVA_BOOST]                        = { cancel_f = omm_act_lava_boost_cancel, },
[ACT_GETTING_BLOWN]                     = { cancel_f = omm_act_getting_blown_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_THROWN_FORWARD]                    = { cancel_f = omm_act_air_knockback_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_THROWN_BACKWARD]                   = { cancel_f = omm_act_air_knockback_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FORWARD_AIR_KB]                    = { cancel_f = omm_act_air_knockback_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BACKWARD_AIR_KB]                   = { cancel_f = omm_act_air_knockback_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HARD_FORWARD_AIR_KB]               = { cancel_f = omm_act_air_knockback_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HARD_BACKWARD_AIR_KB]              = { cancel_f = omm_act_air_knockback_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_CAPPY_BOUNCE]                  = { cancel_f = omm_act_cappy_bounce_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_CAPPY_VAULT]                   = { cancel_f = omm_act_cappy_vault_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_ROLL_AIR]                      = { cancel_f = omm_act_roll_air_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_VERTICAL_WIND]                     = { cancel_f = omm_act_vertical_wind_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Submerged
[ACT_WATER_IDLE]                        = { cancel_f = omm_act_water_idle_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_ACTION_END]                  = { cancel_f = omm_act_water_action_end_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BREASTSTROKE]                      = { cancel_f = omm_act_breaststroke_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SWIMMING_END]                      = { cancel_f = omm_act_swimming_end_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FLUTTER_KICK]                      = { cancel_f = omm_act_flutter_kick_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_WATER_IDLE]                   = { cancel_f = omm_act_hold_water_idle_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_WATER_ACTION_END]             = { cancel_f = omm_act_hold_water_action_end_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_SWIMMING_END]                 = { cancel_f = omm_act_hold_swimming_end_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_BREASTSTROKE]                 = { cancel_f = omm_act_hold_breaststroke_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_FLUTTER_KICK]                 = { cancel_f = omm_act_hold_flutter_kick_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_THROW]                       = { cancel_f = omm_act_water_throw_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_PUNCH]                       = { cancel_f = omm_act_water_punch_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_PLUNGE]                      = { cancel_f = omm_act_water_plunge_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_SHELL_SWIMMING]              = { cancel_f = omm_act_water_shell_swimming_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_WATER_GROUND_POUND_LAND]       = { cancel_f = omm_act_water_ground_pound_land_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_WATER_GROUND_POUND_JUMP]       = { cancel_f = omm_act_water_ground_pound_jump_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_WATER_DASH]                    = { cancel_f = omm_act_water_dash_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_CAPPY_THROW_WATER]             = { cancel_f = omm_act_cappy_throw_water_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Cutscene
[ACT_SHOCKED]                           = { cancel_f = omm_act_shocked_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Automatic
[ACT_START_HANGING]                     = { cancel_f = omm_act_start_hanging_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HANGING]                           = { cancel_f = omm_act_hanging_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HANG_MOVING]                       = { cancel_f = omm_act_hang_moving_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLDING_POLE]                      = { cancel_f = omm_act_holding_pole_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_CLIMBING_POLE]                     = { cancel_f = omm_act_climbing_pole_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TOP_OF_POLE_TRANSITION]            = { cancel_f = omm_act_top_of_pole_transition_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TOP_OF_POLE]                       = { cancel_f = omm_act_top_of_pole_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Object
[ACT_PUNCHING]                          = { cancel_f = omm_act_punching_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STOMACH_SLIDE_STOP]                = { cancel_f = omm_act_stomach_slide_stop_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLDING_BOWSER]                    = { cancel_f = omm_act_holding_bowser_cancel, moveset = OMM_SETTING_MOVESET_ODYSSEY },

}

local sOmmActionsNoCappyThrow = {
[ACT_FIRST_PERSON]                      = true,
[ACT_OMM_FIRST_PERSON]                  = true,
[ACT_OMM_WATER_FIRST_PERSON]            = true,
[ACT_OMM_METAL_WATER_FIRST_PERSON]      = true,
[ACT_DIVE]                              = true,
[ACT_SHOT_FROM_CANNON]                  = true,
[ACT_VERTICAL_WIND]                     = true,
[ACT_TWIRLING]                          = true,
[ACT_AIR_HIT_WALL]                      = true,
[ACT_GROUND_POUND]                      = true,
[ACT_SLIDE_KICK]                        = true,
[ACT_AIR_THROW]                         = true,
[ACT_WATER_THROW]                       = true,
[ACT_WATER_PLUNGE]                      = true,
[ACT_PICKING_UP]                        = true,
[ACT_DIVE_PICKING_UP]                   = true,
[ACT_STOMACH_SLIDE_STOP]                = true,
[ACT_PLACING_DOWN]                      = true,
[ACT_THROWING]                          = true,
[ACT_HEAVY_THROW]                       = true,
[ACT_PICKING_UP_BOWSER]                 = true,
[ACT_RELEASING_BOWSER]                  = true,
[ACT_OMM_SPIN_POUND]                    = true,
[ACT_OMM_METAL_WATER_DIVE]              = true,
[ACT_OMM_METAL_WATER_GROUND_POUND]      = true,
[ACT_OMM_METAL_WATER_SPIN_POUND]        = true,
[ACT_OMM_WALL_SLIDE]                    = true,
}

local bhvKoopaShellUnderwater = get_behavior_from_id(id_bhvKoopaShellUnderwater)

local hasDoneActionCancels = false

local function omm_mario_action_cancel(m)
    hasDoneActionCancels = false
    if gNetworkPlayers[m.playerIndex].connected then
        local mAction = m.action
        local moveset = omm_data_get_setting_moveset(m)
        local buttonCappy = omm_data_get_setting_buttons_cappy(m)

        -- Fix intended yaw
        m.intendedYaw = omm_camera_get_intended_yaw(m)

        -- Check if a menu is open
        if m.playerIndex == 0 then
            omm_menu_get_inputs()
        end

        if moveset == OMM_SETTING_MOVESET_ODYSSEY then

            -- Entering water with an underwater koopa shell
            if m.heldObj and m.heldObj.behavior == bhvKoopaShellUnderwater and m.prevAction == ACT_WATER_PLUNGE then
                omm_mario_set_action(m, ACT_WATER_SHELL_SWIMMING, 0, 0)
                if m.playerIndex == 0 then play_shell_music() end
            end
        end

        -- Check Cappy throw
        if (m.controller.buttonPressed & buttonCappy) ~= 0 and not is_game_paused() then
            if m.heldObj ~= nil and omm_mario_is_holding(m) then return end
            if m.riddenObj ~= nil and (mAction & ACT_FLAG_RIDING_SHELL) == 0 then return end
            if m.riddenObj == nil and (mAction & ACT_FLAG_RIDING_SHELL) ~= 0 then return end
            if (mAction & ACT_GROUP_MASK) == ACT_GROUP_CUTSCENE then return end
            if (mAction & ACT_GROUP_MASK) == ACT_GROUP_AUTOMATIC then return end
            if (mAction & ACT_FLAG_BUTT_OR_STOMACH_SLIDE) ~= 0 then return end
            if (mAction & ACT_FLAG_ON_POLE) ~= 0 then return end
            if (mAction & ACT_FLAG_HANGING) ~= 0 then return end
            if (mAction & ACT_FLAG_INTANGIBLE) ~= 0 then return end
            if (mAction & ACT_FLAG_INVULNERABLE) ~= 0 then return end
            if sOmmActionsNoCappyThrow[mAction] ~= nil then return end

            -- Cappy throw
            if omm_cappy_spawn(m) then
                local metalWater = (mAction & ACT_FLAG_METAL_WATER) ~= 0
                local metalWaterAir = (mAction == ACT_METAL_WATER_JUMP or mAction == ACT_METAL_WATER_FALLING)

                -- Shell ride
                if (mAction & ACT_FLAG_RIDING_SHELL) ~= 0 then
                    play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, (2 + (m.marioObj.oTimer % 3)) << 16)
                    if (mAction & ACT_FLAG_AIR) ~= 0 then
                        m.action = ACT_RIDING_SHELL_FALL -- prevent ACT_FLAG_CONTROL_JUMP_HEIGHT on ACT_RIDING_SHELL_JUMP from killing the upwards velocity
                        m.vel.y = math.max(m.vel.y, 32)
                    end
                    return
                end

                -- Flying throw
                if (mAction & ACT_FLAG_FLYING) == ACT_FLAG_FLYING then
                    play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, (2 + (m.marioObj.oTimer % 3)) << 16)
                    return
                end

                -- Metal water air throw
                if metalWater and (metalWaterAir or (mAction & ACT_FLAG_AIR) ~= 0) then
                    omm_mario_set_action(m, ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE, 0, buttonCappy | A_BUTTON | B_BUTTON)
                    return
                end

                -- Metal water ground throw
                if metalWater then
                    omm_mario_set_action(m, ACT_OMM_METAL_WATER_CAPPY_THROW_GROUND, 0, buttonCappy | A_BUTTON | B_BUTTON)
                    return
                end

                -- Water throw
                if (mAction & ACT_GROUP_MASK) == ACT_GROUP_SUBMERGED then
                    omm_mario_set_action(m, ACT_OMM_CAPPY_THROW_WATER, 0, buttonCappy | A_BUTTON | B_BUTTON)
                    return
                end

                -- Airborne throw
                if (mAction & ACT_FLAG_AIR) ~= 0 then
                    omm_mario_set_action(m, ACT_OMM_CAPPY_THROW_AIRBORNE, 0, buttonCappy | A_BUTTON | B_BUTTON)
                    return
                end

                -- Ground throw
                omm_mario_set_action(m, ACT_OMM_CAPPY_THROW_GROUND, 0, buttonCappy | A_BUTTON | B_BUTTON)
                return
            end
        end
    end
end

omm_hook_event(HOOK_BEFORE_MARIO_UPDATE, omm_mario_action_cancel)

-- Action cancels must occur before interactions, but after floors and inputs are processed.
local function omm_mario_do_action_cancels(m)
    if hasDoneActionCancels then return end
    hasDoneActionCancels = true

    local moveset = omm_data_get_setting_moveset(m)

    -- Action cancels
    local currentAction
    repeat
        currentAction = m.action
        local actionCancel = sOmmActionCancelTable[currentAction]
        if actionCancel and (actionCancel.moveset == nil or moveset == actionCancel.moveset) then
            actionCancel.cancel_f(m)
        end
    until currentAction == m.action
end

hook_event(HOOK_ALLOW_INTERACT, function (m, obj, int)
    if not gNetworkPlayers[m.playerIndex].connected then return end
    omm_mario_do_action_cancels(m)
end)

-- This hook is called after Mario's state is updated
omm_hook_event(HOOK_ON_INTERACTIONS, function (m)
    if not gNetworkPlayers[m.playerIndex].connected then return end

    omm_mario_do_action_cancels(m)

    -- Don't air kick walls
    if not omm_is_odyssey_moveset(m) then return end
    m.flags = m.flags & ~(MARIO_PUNCHING | MARIO_KICKING | MARIO_TRIPPING)
end)
