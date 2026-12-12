-- Local variables for globally defined variables and functions --
------------------------------------------------------------------

local m0 = gMarioStates[0]

----------
-- Init --
----------

------------
-- Cancel --
------------

function omm_act_punching_cancel(m)
    if omm_action_zb_pressed(m, true, ACT_OMM_ROLL, 0) then return end
end

function omm_act_stomach_slide_stop_cancel(m)
    if m.heldObj == nil and (m.input & INPUT_ABOVE_SLIDE) == 0 then
        if omm_action_a_pressed(m, true, if_then_else(m.forwardVel >= 0, ACT_FORWARD_ROLLOUT, ACT_BACKWARD_ROLLOUT), 0) then return end
        if omm_action_b_pressed(m, true, if_then_else(m.forwardVel >= 0, ACT_FORWARD_ROLLOUT, ACT_BACKWARD_ROLLOUT), 0) then return end
    end
end

local sTargetBomb = nil
local sTargetDist = 0

local function omm_act_holding_bowser_locate_nearest_bomb(obj)
    local distToObj = vec3f_dist({ x = m0.pos.x, y = 0, z = m0.pos.z }, { x = obj.oPosX, y = 0, z = obj.oPosZ })
    if distToObj < sTargetDist then
        sTargetDist = distToObj
        sTargetBomb = obj
        m0.angleVel.y = 0x1000 * math.sign(m0.angleVel.y)
        m0.actionState = 1
    end
end

function omm_act_holding_bowser_cancel(m)
    if m.playerIndex ~= 0 then return end

    local bPressed = m.controller.buttonPressed & B_BUTTON ~= 0
    local aDown = m.controller.buttonDown & A_BUTTON ~= 0

    -- If A is down, B is pressed and Mario spins fast enough, try to locate the nearest bomb
    if m.actionState == 0 and aDown and bPressed and math.abs(m.angleVel.y) >= 0xF00 then
        sTargetBomb = nil
        sTargetDist = 0x10000
        for_each_object_with_behavior(id_bhvBowserBomb, omm_act_holding_bowser_locate_nearest_bomb)
    end

    -- If A is still down, hold Bowser until he's aligned with the bomb, then throw him
    if m.actionState == 1 and sTargetBomb ~= nil then
        if aDown then
            local angleToTarget = obj_angle_to_object(m.marioObj, sTargetBomb)
            if math.abs(s16(angleToTarget - m.faceAngle.y)) <= 0x800 then
                m.faceAngle.y = angleToTarget
                m.input = m.input | INPUT_B_PRESSED
                m.controller.buttonPressed = m.controller.buttonPressed | B_BUTTON
            else
                -- Force these values to keep spinning
                m.intendedMag = math.max(21.0, m.intendedMag)
                m.twirlYaw = m.intendedYaw
                m.input = m.input & ~INPUT_B_PRESSED
                m.controller.buttonPressed = m.controller.buttonPressed & ~B_BUTTON
            end
        else
            m.input = m.input | INPUT_B_PRESSED
            m.controller.buttonPressed = m.controller.buttonPressed | B_BUTTON
        end
    end

    -- Update Bowser values
    if m.input & INPUT_B_PRESSED ~= 0 then
        local bowser = m.heldObj
        if bowser ~= nil and obj_has_behavior_id(bowser, id_bhvBowser) == 1 then
            bowser.oBowserHeldAnglePitch = m.marioObj.header.gfx.angle.x
            bowser.oBowserHeldAngleVelYaw = m.angleVel.y
            bowser.oMoveAngleYaw = m.faceAngle.y
            omm_sync_object(bowser, true)
        end
    end
end

------------
-- Update --
------------
