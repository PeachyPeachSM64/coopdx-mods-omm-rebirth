-- Local variables for globally defined variables and functions --
local math_min, math_max, math_sqrt, coss, sins, vec3f_rotate_zxy, if_then_else, clamp, s16 =
      math.min, math.max, math.sqrt, coss, sins, vec3f_rotate_zxy, if_then_else, clamp, s16
------------------------------------------------------------------

local function omm_cappy_init_behavior(m, cappy)
    local cappyBhv = cappy.oBehParams2ndByte
    local isWater = if_then_else((m.action & ACT_GROUP_MASK) == ACT_GROUP_SUBMERGED and (m.action & ACT_FLAG_METAL_WATER) == 0, 1, 0)
    local throwStrength = cappy.oDragStrength / 4
    cappy.hitboxRadius = OMM_CAPPY_HITBOX_RADIUS
    cappy.hitboxHeight = OMM_CAPPY_HITBOX_HEIGHT
    cappy.hitboxDownOffset = OMM_CAPPY_HITBOX_OFFSET
    obj_set_angle(cappy, 0, 0, 0)

    -- Regular throw
    if cappyBhv == OMM_CAPPY_BHV_DEFAULT_GROUND or cappyBhv == OMM_CAPPY_BHV_DEFAULT_AIR then
        obj_set_pos(cappy,
            m.pos.x,
            m.pos.y + OMM_CAPPY_BHV_DEFAULT_OFFSET * (1 - isWater),
            m.pos.z
        )
        obj_set_vel(cappy,
            OMM_CAPPY_BHV_DEFAULT_VEL * throwStrength * coss(m.faceAngle.x * isWater) * sins(m.faceAngle.y),
            OMM_CAPPY_BHV_DEFAULT_VEL * throwStrength * sins(m.faceAngle.x * isWater),
            OMM_CAPPY_BHV_DEFAULT_VEL * throwStrength * coss(m.faceAngle.x * isWater) * coss(m.faceAngle.y)
        )

    -- Up-throw
    elseif cappyBhv == OMM_CAPPY_BHV_UPWARDS_GROUND or cappyBhv == OMM_CAPPY_BHV_UPWARDS_AIR then
        obj_set_pos(cappy,
            m.pos.x + OMM_CAPPY_BHV_UPWARDS_OFFSET * sins(m.faceAngle.y),
            m.pos.y + OMM_CAPPY_BHV_UPWARDS_OFFSET,
            m.pos.z + OMM_CAPPY_BHV_UPWARDS_OFFSET * coss(m.faceAngle.y)
        )
        obj_set_vel(cappy,
            0,
            OMM_CAPPY_BHV_UPWARDS_VEL,
            0
        )

    -- Down-throw
    elseif cappyBhv == OMM_CAPPY_BHV_DOWNWARDS_GROUND or cappyBhv == OMM_CAPPY_BHV_DOWNWARDS_AIR then
        obj_set_pos(cappy,
            m.pos.x + OMM_CAPPY_BHV_DOWNWARDS_OFFSET * sins(m.faceAngle.y),
            m.pos.y + OMM_CAPPY_BHV_DOWNWARDS_OFFSET,
            m.pos.z + OMM_CAPPY_BHV_DOWNWARDS_OFFSET * coss(m.faceAngle.y)
        )
        obj_set_vel(cappy,
            0,
            -OMM_CAPPY_BHV_DOWNWARDS_VEL,
            0
        )

    -- Spin throw
    elseif cappyBhv == OMM_CAPPY_BHV_SPIN_GROUND or cappyBhv == OMM_CAPPY_BHV_SPIN_AIR then
        obj_set_pos(cappy,
            m.pos.x,
            m.pos.y + OMM_CAPPY_BHV_SPIN_OFFSET,
            m.pos.z
        )

    -- Flying throw
    elseif cappyBhv == OMM_CAPPY_BHV_FLYING then
        obj_set_pos(cappy,
            m.pos.x,
            m.pos.y + OMM_CAPPY_BHV_FLYING_OFFSET,
            m.pos.z
        )
    end
end

local function omm_cappy_update_behavior(m, cappy)
    local cappyBhv = cappy.oBehParams2ndByte

    -- Homing attack
    if cappy.oCapUnkF8 == 2 then
        if (m.controller.buttonPressed & omm_data_get_setting_buttons_cappy(m)) ~= 0 then
            omm_cappy_return_to_mario(m, cappy)
        else
            omm_cappy_perform_step(m, cappy, cappy.oVelX, cappy.oVelY, cappy.oVelZ, 0, 0)
        end
        return
    end

    -- Regular throw
    if cappyBhv == OMM_CAPPY_BHV_DEFAULT_GROUND or cappyBhv == OMM_CAPPY_BHV_DEFAULT_AIR then
        if cappy.oTimer < OMM_CAPPY_BHV_DEFAULT_CALL_BACK_START then
            cappy.oCapUnkF8 = 0
            omm_cappy_perform_step(m, cappy, cappy.oVelX, cappy.oVelY, cappy.oVelZ, OMM_CAPPY_COL_WALL_DEFAULT, 0)
            omm_cappy_slowdown(cappy)
        else
            cappy.oCapUnkF8 = 1
            omm_cappy_call_back(m, cappy, OMM_CAPPY_BHV_DEFAULT_CALL_BACK_START)
        end

    -- Up-throw
    elseif cappyBhv == OMM_CAPPY_BHV_UPWARDS_GROUND or cappyBhv == OMM_CAPPY_BHV_UPWARDS_AIR then
        if cappy.oTimer < OMM_CAPPY_BHV_UPWARDS_CALL_BACK_START then
            cappy.oCapUnkF8 = 0
            omm_cappy_perform_step(m, cappy, cappy.oVelX, cappy.oVelY, cappy.oVelZ, 0, 0)
            omm_cappy_slowdown(cappy)
        else
            cappy.oCapUnkF8 = 1
            omm_cappy_call_back(m, cappy, OMM_CAPPY_BHV_UPWARDS_CALL_BACK_START)
        end

    -- Down-throw
    elseif cappyBhv == OMM_CAPPY_BHV_DOWNWARDS_GROUND or cappyBhv == OMM_CAPPY_BHV_DOWNWARDS_AIR then
        if cappy.oTimer < OMM_CAPPY_BHV_DOWNWARDS_CALL_BACK_START then
            cappy.oCapUnkF8 = 0
            omm_cappy_perform_step(m, cappy, cappy.oVelX, cappy.oVelY, cappy.oVelZ, 0, OMM_CAPPY_COL_FLOOR_CHANGE_BEHAVIOR)
            omm_cappy_slowdown(cappy)
            if cappy.oVelY == 0 then
                obj_set_vel(cappy, 0, -(math_sqrt(cappy.oVelX^2 + cappy.oVelZ^2) * OMM_CAPPY_BHV_DOWNWARDS_VEL) / OMM_CAPPY_BHV_DEFAULT_VEL, 0)
            end
        else
            cappy.oCapUnkF8 = 1
            omm_cappy_call_back(m, cappy, OMM_CAPPY_BHV_DOWNWARDS_CALL_BACK_START)
        end

    -- Spin throw
    elseif cappyBhv == OMM_CAPPY_BHV_SPIN_GROUND or cappyBhv == OMM_CAPPY_BHV_SPIN_AIR then
        local r = math_min(cappy.oTimer * OMM_CAPPY_BHV_SPIN_RADIUS_GROWTH, OMM_CAPPY_BHV_SPIN_RADIUS_MAX)
        local dy = if_then_else((m.action & ACT_FLAG_RIDING_SHELL) ~= 0, 42, 0)
        obj_set_pos(cappy, m.pos.x, m.pos.y + dy + OMM_CAPPY_BHV_SPIN_OFFSET, m.pos.z)
        cappy.oMoveAngleYaw = s16(cappy.oMoveAngleYaw + OMM_CAPPY_BHV_SPIN_ANGLE_VEL)
        cappy.oCapUnkF8 = 0
        omm_cappy_perform_step(m, cappy, r * coss(cappy.oMoveAngleYaw), 0, r * sins(cappy.oMoveAngleYaw), OMM_CAPPY_COL_WALL_FULL_STOP, 0)
        omm_cappy_call_back(m, cappy, OMM_CAPPY_BHV_SPIN_CALL_BACK_START)

    -- Flying throw
    elseif cappyBhv == OMM_CAPPY_BHV_FLYING then
        if (m.action & ACT_FLAG_FLYING) == ACT_FLAG_FLYING then
            local r = math_min(cappy.oTimer * OMM_CAPPY_BHV_FLYING_RADIUS_GROWTH, OMM_CAPPY_BHV_FLYING_RADIUS_MAX)
            local a = s16(cappy.oTimer * OMM_CAPPY_BHV_FLYING_ANGLE_VEL)
            local v = { x = r * coss(a), y = r * sins(a), z = 0 }
            v = vec3f_rotate_zxy(v, { x = -m.faceAngle.x, y = m.faceAngle.y, z = 0 })
            obj_set_pos(cappy, m.pos.x, m.pos.y + OMM_CAPPY_BHV_FLYING_OFFSET, m.pos.z)
            omm_cappy_perform_step(m, cappy, v.x, v.y, v.z, OMM_CAPPY_COL_WALL_FULL_STOP, 0)
        else
            omm_cappy_return_to_mario(m, cappy)
        end
        cappy.oMoveAngleYaw = m.faceAngle.y
        cappy.oCapUnkF8 = 0
        omm_cappy_call_back(m, cappy, OMM_CAPPY_BHV_FLYING_CALL_BACK_START)
    end
end

function omm_cappy_update(m, cappy)

    -- Unload Cappy if the player is not connected
    if not gNetworkPlayers[m.playerIndex].connected then
        omm_cappy_unload(m, cappy)
        cappy.oCapUnkF4 = 0
        return
    end

    -- Unload Cappy if Cappy setting is set to None
    if omm_data_get_setting_cappy(m) == OMM_SETTING_CAPPY_NONE then
        omm_cappy_unload(m, cappy)
        cappy.oCapUnkF4 = 0
        return
    end

    -- Unload Cappy if not the same location as local Mario's
    if not is_player_active(m) then
        omm_cappy_unload(m, cappy)
        cappy.oCapUnkF4 = 0
        return
    end

    -- If not spawned, reset some values
    if cappy.oSubAction == 0 then
        obj_set_pos(cappy, m.pos.x, m.pos.y, m.pos.z)
        obj_set_vel(cappy, 0, 0, 0)
        cappy.oMoveAngleYaw = 0
        cappy.oCapUnkF8 = 0
        cappy.oTimer = -255
        return
    end

    -- Unload Cappy if Mario bubbled
    if m.action == ACT_BUBBLED then
        omm_cappy_unload(m, cappy)
        cappy.oCapUnkF4 = 0
        return
    end

    -- Unload Cappy if Mario lost his cap
    if (m.flags & MARIO_CAP_ON_HEAD) == 0 then
        omm_cappy_unload(m, cappy)
        return
    end

    -- Call Cappy back if Mario is dead (needs to be here to avoid glitches when OMM death is disabled)
    if (m.health - 0x40 * math_max(0, m.hurtCounter - m.healCounter)) < 0x100 then
        omm_cappy_return_to_mario(m, cappy)
    end

    -- Init Cappy
    if cappy.oTimer == 0 then
        omm_cappy_init_behavior(m, cappy)
        cappy.oMoveAngleYaw = m.faceAngle.y
    end

    -- Update Cappy's behavior
    if cappy.oTimer >= 0 then
        if cappy.oTimer < OMM_CAPPY_LIFETIME and m.marioObj.header.gfx.node.flags & GRAPH_RENDER_ACTIVE ~= 0 then
            omm_cappy_update_behavior(m, cappy)
            omm_cappy_process_object_interactions(m, cappy)
        elseif cappy.oTimer == OMM_CAPPY_LIFETIME then
            omm_cappy_return_to_mario(m, cappy)
        elseif omm_cappy_perform_step_return_to_mario(m, cappy) then
            omm_cappy_unload(m, cappy)
            return
        end
    end

    -- Increase Cappy throw strength
    if m.playerIndex == 0 then
        if cappy.oTimer < 0 and (m.controller.buttonDown & omm_data_get_setting_buttons_cappy(m)) ~= 0 then
            cappy.oDragStrength = cappy.oDragStrength + 1
        end
        if m.controller.stickMag > 60 then
            cappy.oDragStrength = 4
        else
            cappy.oDragStrength = clamp(cappy.oDragStrength, 1, 4)
        end
    end

    -- Send an init event when about to init
    if cappy.oTimer == -1 then
        omm_cappy_send_event_init(m, cappy)
    end
end

local function omm_cappy_main(m)
    if gNetworkPlayers[m.playerIndex].connected then
        if (m.controller.buttonDown & A_BUTTON) == 0 then
            m.framesSinceA = 0xFF
        end

        -- Apply weaker gravity on air throws
        if m.action == ACT_OMM_CAPPY_THROW_AIRBORNE then
            m.vel.y = clamp(m.vel.y + 2, -75, 100)
        elseif m.action == ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE then
            m.vel.y = clamp(m.vel.y + 1, -75, 100)
        end

        local marioObj = m.marioObj
        local marioGfx = marioObj.header.gfx

        -- Process Mario interactions with Cappy's and update Mario's state
        local cappy = omm_cappy_get_or_create_object(m)
        if cappy ~= nil then
            if m.playerIndex == 0 then

                -- Reset bounced flag for all Cappy's when grounded or when lava boosting
                if (m.action & ACT_FLAG_AIR == 0 and m.floor ~= nil and m.floor.type ~= SURFACE_BURNING) or m.action == ACT_LAVA_BOOST then
                    local obj = obj_get_first_with_behavior_id(bhvOmmCappy)
                    while obj ~= nil do
                        obj.oCapUnkF4 = 0
                        obj = obj_get_next_with_same_behavior_id(obj)
                    end
                end
                omm_cappy_process_mario_interactions(cappy)
                marioObj.hitboxRadius = 37
            end

            -- Process Cappy events
            omm_cappy_process_events(m)

            -- Update Mario's yaw during a spin throw on a shell
            if cappy.oSubAction == 1 and (cappy.oBehParams2ndByte == OMM_CAPPY_BHV_SPIN_GROUND or cappy.oBehParams2ndByte == OMM_CAPPY_BHV_SPIN_AIR) and (m.action & ACT_FLAG_RIDING_SHELL) ~= 0 and cappy.oTimer < OMM_CAPPY_BHV_FLYING_CALL_BACK_START then
                marioGfx.angle.y = s16(marioGfx.angle.y - (cappy.oTimer * 0x10000) / OMM_CAPPY_BHV_FLYING_CALL_BACK_START)
            end

            -- Update Mario's roll during a flying throw
            if cappy.oSubAction == 1 and cappy.oBehParams2ndByte == OMM_CAPPY_BHV_FLYING and (m.action & ACT_FLAG_FLYING) == ACT_FLAG_FLYING and cappy.oTimer < OMM_CAPPY_BHV_FLYING_CALL_BACK_START then
                marioGfx.angle.z = s16(marioGfx.angle.z + (cappy.oTimer * 0x10000) / OMM_CAPPY_BHV_FLYING_CALL_BACK_START)
            end

            -- Update Mario's cap state
            if cappy.oSubAction == 1 and cappy.oTimer >= 0 then
                m.marioBodyState.capState = MARIO_HAS_DEFAULT_CAP_OFF
            end
        end
    end
end

omm_hook_event(HOOK_MARIO_UPDATE, omm_cappy_main, 100)
