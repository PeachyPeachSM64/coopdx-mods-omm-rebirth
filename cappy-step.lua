-- Local variables for globally defined variables and functions --
local math_max, math_abs, math_sqrt, coss, sins, atan2s, s16 =
      math.max, math.abs, math.sqrt, coss, sins, atan2s, s16
------------------------------------------------------------------

---@api omm_cappy_return_to_mario
---@section Cappy
---@param m MarioState Mario state.
---@param cappy Object Cappy object.
---
---Using MarioState `m`, tells the `cappy` object to return to his Mario.
function omm_cappy_return_to_mario(m, cappy)
    if cappy.oTimer <= OMM_CAPPY_LIFETIME then
        cappy.oTimer = OMM_CAPPY_LIFETIME + 1
        omm_cappy_send_event_return(m, cappy)
    end
end

---@api omm_cappy_bounce_back
---@section Cappy
---@param m MarioState Mario state.
---@param cappy Object Cappy object.
---
---Using MarioState `m`, tells the `cappy` object to bounce back and return to his Mario.
function omm_cappy_bounce_back(m, cappy)
    if cappy.oBehParams2ndByte < OMM_CAPPY_BHV_SPIN_GROUND then
        spawn_non_sync_object(id_bhvHorStarParticleSpawner, E_MODEL_NONE, cappy.oPosX, cappy.oPosY, cappy.oPosZ, nil)
        play_sound(SOUND_OBJ_DEFAULT_DEATH, cappy.header.gfx.cameraToObject)
        omm_cappy_return_to_mario(m, cappy)
    end
end

function omm_cappy_perform_step(m, cappy, vx, vy, vz, wallColHandler, floorColHandler)
    for _ = 1, OMM_CAPPY_NUM_STEPS do
        local x = cappy.oPosX
        local y = cappy.oPosY
        local z = cappy.oPosZ
        obj_move_xyz(cappy,
            vx / OMM_CAPPY_NUM_STEPS,
            vy / OMM_CAPPY_NUM_STEPS,
            vz / OMM_CAPPY_NUM_STEPS
        )

        -- Walls
        if (m.flags & MARIO_VANISH_CAP) == 0 then
            local pos = { x = cappy.oPosX, y = cappy.oPosY, z = cappy.oPosZ }
            local wall = resolve_and_return_wall_collisions(pos, OMM_CAPPY_HITBOX_HEIGHT / 2, OMM_CAPPY_WALL_RADIUS)
            if wall ~= nil then
                obj_set_pos(cappy, pos.x, pos.y, pos.z)
                if wallColHandler == OMM_CAPPY_COL_WALL_DEFAULT then
                    local wallDYaw = s16(atan2s(wall.normal.z, wall.normal.x) - atan2s(cappy.oVelZ, cappy.oVelX))
                    if (wallDYaw < 0x2000 or wallDYaw > 0x6000) and (wallDYaw > -0x2000 or wallDYaw < -0x6000) then
                        obj_set_vel(cappy, 0, 0, 0)
                        return
                    end
                elseif wallColHandler == OMM_CAPPY_COL_WALL_FULL_STOP then
                    return
                end
            end
        end

        -- Floor
        local floorY = find_floor_height(cappy.oPosX, cappy.oPosY, cappy.oPosZ)
        if floorY > gLevelValues.floorLowerLimit then
            local diffY = cappy.oPosY - floorY
            if diffY < 0 then
                cappy.oPosY = floorY
                if floorColHandler == OMM_CAPPY_COL_FLOOR_CHANGE_BEHAVIOR then
                    if cappy.oVelY ~= 0 then
                        vx = (OMM_CAPPY_BHV_DEFAULT_VEL / OMM_CAPPY_BHV_DOWNWARDS_VEL) * sins(cappy.oMoveAngleYaw) * math_abs(cappy.oVelY)
                        vz = (OMM_CAPPY_BHV_DEFAULT_VEL / OMM_CAPPY_BHV_DOWNWARDS_VEL) * coss(cappy.oMoveAngleYaw) * math_abs(cappy.oVelY)
                        vy = 0
                        obj_set_vel(cappy, vx, vy, vz)
                    end
                end
            end
        else
            obj_set_pos(cappy, x, y, z)
        end

        -- Ceiling
        if (m.flags & MARIO_VANISH_CAP) == 0 then
            local ceilY = find_ceil_height(cappy.oPosX, cappy.oPosY, cappy.oPosZ)
            if ceilY < gLevelValues.cellHeightLimit then
                local height = OMM_CAPPY_HITBOX_HEIGHT - OMM_CAPPY_HITBOX_OFFSET
                if ceilY - height < cappy.oPosY and cappy.oPosY < ceilY then
                    cappy.oPosY = math_max(ceilY - height, floorY)
                end
            end
        end
    end
end

function omm_cappy_slowdown(cappy)
    local slowdown = OMM_CAPPY_SLOWDOWN_FACTOR ^ (-OMM_CAPPY_SLOWDOWN_POWER * (cappy.oTimer + 1)^2)
    obj_set_vel(cappy,
        cappy.oVelX * slowdown,
        cappy.oVelY * slowdown,
        cappy.oVelZ * slowdown
    )
end

local function omm_cappy_get_dpad_direction(yaw, udlrx)
    if udlrx == U_JPAD then return { x = 0, y = 1, z = 0 } end
    if udlrx == D_JPAD then return { x = 0, y = -1, z = 0 } end
    if udlrx == L_JPAD then return { x = sins(yaw + 0x4000), y = 0, z = coss(yaw + 0x4000) } end
    if udlrx == R_JPAD then return { x = sins(yaw - 0x4000), y = 0, z = coss(yaw - 0x4000) } end
    return gVec3fZero()
end

function omm_cappy_call_back(m, cappy, cbStart)
    if cappy.oTimer >= cbStart then
        local buttonCappy = omm_data_get_setting_buttons_cappy(m)
        local udlrx = m.controller.buttonPressed & (U_JPAD | D_JPAD | L_JPAD | R_JPAD | buttonCappy)
        if udlrx ~= 0 then

            -- Homing attack
            if (udlrx & buttonCappy) == 0 then
                cappy.oCapUnkF8 = 2
                cappy.oTimer = math_max(20, OMM_CAPPY_LIFETIME - OMM_CAPPY_HOMING_DURATION - 1)
                local cappyBhv = cappy.oBehParams2ndByte
                local duration = OMM_CAPPY_LIFETIME - (cappy.oTimer + 1)
                local origin, velocity
                if cappyBhv == OMM_CAPPY_BHV_SPIN_GROUND or cappyBhv == OMM_CAPPY_BHV_SPIN_AIR or cappyBhv == OMM_CAPPY_BHV_FLYING then
                    origin, velocity = { x = m.pos.x, y = m.pos.y, z = m.pos.z }, OMM_CAPPY_HOMING_VELOCITY_SPIN
                else
                    origin, velocity = { x = cappy.oPosX, y = cappy.oPosY, z = cappy.oPosZ }, OMM_CAPPY_HOMING_VELOCITY
                end
                local direction = omm_cappy_get_dpad_direction(cappy.oMoveAngleYaw, udlrx)
                local target = omm_cappy_find_target(m, origin, direction, velocity * duration)
                if target ~= nil then
                    local dx = target.oPosX - cappy.oPosX
                    local dy = target.oPosY - cappy.oPosY
                    local dz = target.oPosZ - cappy.oPosZ
                    local dv = math_sqrt(dx^2 + dy^2 + dz^2)
                    if dv > velocity * duration then
                        obj_set_vel(cappy, dx / duration, dy / duration, dz / duration)
                        omm_cappy_send_event_homing(m, cappy)
                    elseif dv ~= 0 then
                        obj_set_vel(cappy, velocity * dx / dv, velocity * dy / dv, velocity * dz / dv)
                        omm_cappy_send_event_homing(m, cappy)
                    else
                        omm_cappy_return_to_mario(m, cappy)
                    end
                else
                    if (cappyBhv == OMM_CAPPY_BHV_DEFAULT_GROUND or cappyBhv == OMM_CAPPY_BHV_DEFAULT_AIR or
                        cappyBhv == OMM_CAPPY_BHV_UPWARDS_GROUND or cappyBhv == OMM_CAPPY_BHV_UPWARDS_AIR or
                        cappyBhv == OMM_CAPPY_BHV_DOWNWARDS_GROUND or cappyBhv == OMM_CAPPY_BHV_DOWNWARDS_AIR) then
                        if udlrx == U_JPAD then
                            obj_set_vel(cappy, 0, velocity, 0)
                        elseif udlrx == D_JPAD then
                            obj_set_vel(cappy, 0, -velocity, 0)
                        elseif udlrx == L_JPAD then
                            obj_set_vel(cappy, velocity * sins(cappy.oMoveAngleYaw + 0x4000), 0, velocity * coss(cappy.oMoveAngleYaw + 0x4000))
                        elseif udlrx == R_JPAD then
                            obj_set_vel(cappy, velocity * sins(cappy.oMoveAngleYaw - 0x4000), 0, velocity * coss(cappy.oMoveAngleYaw - 0x4000))
                        else
                            omm_cappy_return_to_mario(m, cappy)
                            return
                        end
                        omm_cappy_send_event_homing(m, cappy)
                    else
                        omm_cappy_return_to_mario(m, cappy)
                    end
                end
            else
                omm_cappy_return_to_mario(m, cappy)
            end
        end
    end
end

function omm_cappy_perform_step_return_to_mario(m, cappy)
    local marioObj = m.marioObj
    local marioGfx = marioObj.header.gfx

    -- Disable interactions
    cappy.oCapUnkF8 = 0

    -- Move Cappy closer to Mario
    local dx = m.pos.x - cappy.oPosX
    local dy = m.pos.y - cappy.oPosY + (0.4 * marioObj.hitboxHeight * marioGfx.scale.y)
    local dz = m.pos.z - cappy.oPosZ
    local dv = math_sqrt(dx^2 + dy^2 + dz^2)
    if dv > OMM_CAPPY_RETURN_VEL then
        obj_move_xyz(cappy,
            (dx / dv) * OMM_CAPPY_RETURN_VEL,
            (dy / dv) * OMM_CAPPY_RETURN_VEL,
            (dz / dv) * OMM_CAPPY_RETURN_VEL
        )
    else
        obj_move_xyz(cappy, dx, dy, dz)
    end

    -- Unloads Cappy if he's close enough to Mario
    local marioRadius = marioGfx.scale.x * 50
    local cappyRadius = OMM_CAPPY_GFX_SCALE_X * OMM_CAPPY_HITBOX_RADIUS / 2
    return dv - OMM_CAPPY_RETURN_VEL <= marioRadius + cappyRadius
end
