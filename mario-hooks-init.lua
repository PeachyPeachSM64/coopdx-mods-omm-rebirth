-- Local variables for globally defined variables and functions --
------------------------------------------------------------------

local sOmmActionInitTable = {

-- Stationary
[ACT_GROUND_POUND_LAND]                     = { init_f = omm_act_ground_pound_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_SPIN_GROUND]                       = { init_f = omm_act_spin_ground_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_SPIN_POUND_LAND]                   = { init_f = omm_act_ground_pound_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Moving
[ACT_WALKING]                               = { init_f = omm_act_walking_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DECELERATING]                          = { init_f = omm_act_decelerating_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_CRAWLING]                              = { init_f = omm_act_crawling_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_ROLL]                              = { init_f = omm_act_roll_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_CAPPY_THROW_GROUND]                = { init_f = omm_act_cappy_throw_ground_init, },

-- Airborne
[ACT_JUMP]                                  = { init_f = omm_act_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DOUBLE_JUMP]                           = { init_f = omm_act_double_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_TRIPLE_JUMP]                           = { init_f = omm_act_triple_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FLYING_TRIPLE_JUMP]                    = { init_f = omm_act_flying_triple_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FREEFALL]                              = { init_f = omm_act_freefall_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SIDE_FLIP]                             = { init_f = omm_act_side_flip_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WALL_KICK_AIR]                         = { init_f = omm_act_wall_kick_air_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_JUMP]                            = { init_f = omm_act_water_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_WATER_JUMP]                       = { init_f = omm_act_water_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STEEP_JUMP]                            = { init_f = omm_act_steep_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_DIVE]                                  = { init_f = omm_act_dive_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_JUMP_KICK]                             = { init_f = omm_act_jump_kick_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_GROUND_POUND]                          = { init_f = omm_act_ground_pound_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_AIR_HIT_WALL]                          = { init_f = omm_act_air_hit_wall_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_BACKWARD_AIR_KB]                       = { init_f = omm_act_air_knockback_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FORWARD_AIR_KB]                        = { init_f = omm_act_air_knockback_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HARD_FORWARD_AIR_KB]                   = { init_f = omm_act_air_knockback_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HARD_BACKWARD_AIR_KB]                  = { init_f = omm_act_air_knockback_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_SOFT_BONK]                             = { init_f = omm_act_air_knockback_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_GROUND_POUND_JUMP]                 = { init_f = omm_act_ground_pound_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_SPIN_AIR]                          = { init_f = omm_act_spin_air_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_SPIN_JUMP]                         = { init_f = omm_act_spin_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_SPIN_POUND]                        = { init_f = omm_act_spin_pound_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_MIDAIR_SPIN]                       = { init_f = omm_act_midair_spin_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_RAINBOW_SPIN]                      = { init_f = omm_act_rainbow_spin_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_CAPPY_BOUNCE]                      = { init_f = omm_act_cappy_bounce_init, },
[ACT_OMM_CAPPY_VAULT]                       = { init_f = omm_act_cappy_vault_init, },
[ACT_OMM_CAPPY_THROW_AIRBORNE]              = { init_f = omm_act_cappy_throw_airborne_init, },

-- Submerged
[ACT_WATER_THROW]                           = { init_f = omm_act_water_throw_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_PUNCH]                           = { init_f = omm_act_water_punch_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_WATER_SHELL_SWIMMING]                  = { init_f = omm_act_water_shell_swimming_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_WATER_GROUND_POUND]                = { init_f = omm_act_water_ground_pound_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_WATER_GROUND_POUND_LAND]           = { init_f = omm_act_water_ground_pound_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_WATER_GROUND_POUND_JUMP]           = { init_f = omm_act_water_ground_pound_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_CAPPY_THROW_WATER]                 = { init_f = omm_act_cappy_throw_water_init, },

-- Cutscene
[ACT_STAR_DANCE_EXIT]                       = { init_f = omm_act_star_dance_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STAR_DANCE_NO_EXIT]                    = { init_f = omm_act_star_dance_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_STAR_DANCE_WATER]                      = { init_f = omm_act_star_dance_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_FALL_AFTER_STAR_GRAB]                  = { init_f = omm_act_star_dance_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_READING_AUTOMATIC_DIALOG]              = { init_f = omm_act_reading_automatic_dialog_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Automatic
[ACT_GRAB_POLE_SLOW]                        = { init_f = omm_act_grab_pole_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_GRAB_POLE_FAST]                        = { init_f = omm_act_grab_pole_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_LEDGE_CLIMB_SLOW_1]                    = { init_f = omm_act_ledge_climb_slow_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_LEDGE_CLIMB_SLOW_2]                    = { init_f = omm_act_ledge_climb_slow_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_START_HANGING]                         = { init_f = omm_act_start_hanging_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },

-- Metal
[ACT_METAL_WATER_STANDING]                  = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_METAL_WATER_STANDING]             = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_METAL_WATER_WALKING]                   = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_METAL_WATER_WALKING]              = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_METAL_WATER_FALLING]                   = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_METAL_WATER_FALLING]              = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_METAL_WATER_FALL_LAND]                 = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_METAL_WATER_FALL_LAND]            = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_METAL_WATER_JUMP]                      = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_METAL_WATER_JUMP]                 = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_METAL_WATER_JUMP_LAND]                 = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_HOLD_METAL_WATER_JUMP_LAND]            = { init_f = omm_act_metal_water_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_JUMP]                  = { init_f = omm_act_metal_water_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_JUMP_LAND]             = { init_f = omm_act_metal_water_jump_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_DOUBLE_JUMP]           = { init_f = omm_act_metal_water_double_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND]      = { init_f = omm_act_metal_water_double_jump_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_TRIPLE_JUMP]           = { init_f = omm_act_metal_water_triple_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND]      = { init_f = omm_act_metal_water_triple_jump_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_BACKFLIP]              = { init_f = omm_act_metal_water_backflip_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_BACKFLIP_LAND]         = { init_f = omm_act_metal_water_backflip_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_SIDE_FLIP]             = { init_f = omm_act_metal_water_side_flip_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_SIDE_FLIP_LAND]        = { init_f = omm_act_metal_water_side_flip_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_LONG_JUMP]             = { init_f = omm_act_metal_water_long_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_LONG_JUMP_LAND]        = { init_f = omm_act_metal_water_long_jump_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_FREEFALL_LAND]         = { init_f = omm_act_metal_water_freefall_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_WALL_KICK_AIR]         = { init_f = omm_act_metal_water_wall_kick_air_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_PUNCHING]              = { init_f = omm_act_metal_water_punching_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_DIVE]                  = { init_f = omm_act_metal_water_dive_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_JUMP_KICK]             = { init_f = omm_act_metal_water_jump_kick_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_GROUND_POUND_LAND]     = { init_f = omm_act_metal_water_ground_pound_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_GROUND_POUND_JUMP]     = { init_f = omm_act_metal_water_ground_pound_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_BACKWARD_AIR_KB]       = { init_f = omm_act_metal_water_backward_air_kb_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_SPIN_GROUND]           = { init_f = omm_act_metal_water_spin_ground_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_SPIN_AIR]              = { init_f = omm_act_metal_water_spin_air_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_SPIN_JUMP]             = { init_f = omm_act_metal_water_spin_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_SPIN_POUND_LAND]       = { init_f = omm_act_metal_water_spin_pound_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_CAPPY_THROW_GROUND]    = { init_f = omm_act_metal_water_cappy_throw_ground_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE]  = { init_f = omm_act_metal_water_cappy_throw_airborne_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_CAPPY_BOUNCE]          = { init_f = omm_act_metal_water_cappy_bounce_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_CAPPY_VAULT]           = { init_f = omm_act_metal_water_cappy_vault_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_HOLD_JUMP]             = { init_f = omm_act_metal_water_hold_jump_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_HOLD_JUMP_LAND]        = { init_f = omm_act_metal_water_hold_jump_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },
[ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND]    = { init_f = omm_act_metal_water_hold_freefall_land_init, moveset = OMM_SETTING_MOVESET_ODYSSEY },

}

local function mario_action_init(m)
    if gNetworkPlayers[m.playerIndex].connected then
        if m.marioObj and m.action ~= ACT_OMM_ROLL and m.action ~= ACT_OMM_ROLL_AIR then
            m.marioObj.header.gfx.disableAutomaticShadowPos = false
        end

        if m.playerIndex == 0 and m.prevAction == ACT_WATER_SHELL_SWIMMING then
            stop_shell_music()
        end

        -- Action inits
        local actionInit = sOmmActionInitTable[m.action]
        if actionInit and (actionInit.moveset == nil or actionInit.moveset == omm_data_get_setting_moveset(m)) then
            actionInit.init_f(m)
        end
    end
end

omm_hook_event(HOOK_ON_SET_MARIO_ACTION, mario_action_init)
