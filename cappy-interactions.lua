-- Local variables for globally defined variables and functions --
local math_max, math_sqrt, vec3f_normalize, vec3f_dot, vec3f_length, if_then_else, relerp =
      math.max, math.sqrt, vec3f_normalize, vec3f_dot, vec3f_length, if_then_else, relerp
local pairs = pairs
local obj_is_valid_for_interaction = obj_is_valid_for_interaction
local obj_is_coin = obj_is_coin
local obj_is_mushroom_1up = obj_is_mushroom_1up
local obj_is_exclamation_box = obj_is_exclamation_box
local obj_is_bully = obj_is_bully
local obj_is_grabbable = obj_is_grabbable
local obj_is_attackable = obj_is_attackable
local obj_has_behavior_id = obj_has_behavior_id
------------------------------------------------------------------

local m0 = gMarioStates[0]

-------------------------
-- Object interactions --
-------------------------

local sOmmCappyInteractionLists = {
    OBJ_LIST_DEFAULT,
    OBJ_LIST_LEVEL,
    OBJ_LIST_PLAYER,
    OBJ_LIST_SURFACE,
    OBJ_LIST_PUSHABLE,
    OBJ_LIST_GENACTOR,
    OBJ_LIST_DESTRUCTIVE,
}

local function omm_cappy_is_obj_targetable(m, obj)
    if obj_is_treasure_chest(obj) then return true end
    if obj_is_mario(obj) then return true end
    if omm_api_call_hook("omm_hook_on_allow_cappy_object_interaction", false, m, obj) then return true end
    if obj_is_valid_for_interaction(obj) == false then return false end
    if obj_is_mop(obj) then return false end
    if obj_is_coin(obj) then return true end
    if obj_is_water_diamond(obj) then return true end
    if obj_is_mushroom_1up(obj) then return true end
    if obj_is_exclamation_box(obj) then return true end
    if obj_is_bully(obj) then return true end
    if obj_is_grabbable(obj) then return true end
    if obj_is_breakable(obj) then return true end
    if obj_is_attackable(obj) then return true end
    return false
end

---@api omm_cappy_find_target
---@section Cappy
---@param m MarioState Mario state.
---@param origin Vec3f Cappy's origin position.
---@param direction Vec3f Targeting direction. If not zero, objects in the direction of that parameter are more likely to be targeted.
---@param distmax number Maximum distance from Cappy.
---@return Object|nil target Target object.
---
---Find and returns the nearest `target` object from position `origin` with a maximum distance of `distmax`, using MarioState `m`. Objects towards `direction` are more likely to be targeted.
function omm_cappy_find_target(m, origin, direction, distmax)
    local target = nil
    local targetCoin = nil
    local distmin = distmax
    local distminCoin = distmax
    for _, objList in pairs(sOmmCappyInteractionLists) do
        local obj = obj_get_first(objList)
        while obj ~= nil do
            if omm_cappy_is_obj_targetable(m, obj) then

                -- Cappy's homing attack range is greater if the targeted object is in
                -- the same direction as Cappy's displacement (D-pad or Cappy's velocity)
                local dirToObj = {
                    x = obj.oPosX - origin.x,
                    y = obj.oPosY - origin.y,
                    z = obj.oPosZ - origin.z
                }
                local distToObj = vec3f_length(dirToObj)
                local dotObjDirCappyDir = vec3f_dot(vec3f_normalize(dirToObj), direction)
                local distToCappy = (
                    (distToObj - (OMM_CAPPY_HITBOX_RADIUS + obj.hitboxRadius)) /
                    relerp(dotObjDirCappyDir, 0.0, 1.0, 1.0, OMM_CAPPY_HOMING_RANGE_MULT)
                )

                if obj_is_coin(obj) then
                    if distToCappy < distminCoin then
                        distminCoin = distToCappy
                        targetCoin = obj
                    end
                else
                    if distToCappy < distmin then
                        distmin = distToCappy
                        target = obj
                    end
                end
            end
            obj = obj_get_next(obj)
        end
    end
    return if_then_else(targetCoin ~= nil, targetCoin, target)
end

local function omm_cappy_mario_can_grab(m, obj)
    local marioAction = m.action
    if m.heldObj ~= nil or m.riddenObj ~= nil then return false end
    if marioAction == ACT_FIRST_PERSON then return false end
    if marioAction == ACT_OMM_FIRST_PERSON then return false end
    if (marioAction & ACT_GROUP_MASK) == ACT_GROUP_CUTSCENE then return false end
    if (marioAction & ACT_GROUP_MASK) == ACT_GROUP_AUTOMATIC then return false end
    if (marioAction & ACT_FLAG_AIR) ~= 0 then return false end
    if (marioAction & ACT_FLAG_ON_POLE) ~= 0 then return false end
    if (marioAction & ACT_FLAG_HANGING) ~= 0 then return false end
    if (marioAction & ACT_FLAG_INTANGIBLE) ~= 0 then return false end
    if (marioAction & ACT_FLAG_INVULNERABLE) ~= 0 then return false end
    if (marioAction & ACT_FLAG_RIDING_SHELL) ~= 0 then return false end
    if (obj_has_behavior_id(obj, id_bhvBowser) == 1) then return false end
    if (obj_has_behavior_id(obj, id_bhvBowserTailAnchor) == 1) then return false end
    if (marioAction & ACT_FLAG_SWIMMING) ~= 0 then return omm_is_odyssey_moveset(m) end
    if (marioAction & ACT_FLAG_METAL_WATER) ~= 0 then return omm_is_odyssey_moveset(m) end
    return true
end

local function omm_cappy_process_object_interaction(m, cappy, obj)
    local marioObj = m.marioObj

    -- Custom object interaction
    if omm_api_call_hook("omm_hook_on_process_cappy_object_interaction", false, m, cappy, obj) then
        return true
    end

    -- MOPs
    --- Don't interact with them by default
    --- Some have weird interaction types
    if obj_is_mop(obj) then
        return false
    end

    -- Coin
    --- Teleport it to Mario
    --- Homing attack: target the next nearest coin or object
    if obj_is_coin(obj) then

        -- Target next nearest object
        if cappy.oCapUnkF8 == 2 then
            obj.oInteractStatus = INT_STATUS_INTERACTED
            local duration = OMM_CAPPY_HOMING_DURATION
            local velocity = OMM_CAPPY_HOMING_VELOCITY_COIN
            local origin = { x = cappy.oPosX, y = cappy.oPosY, z = cappy.oPosZ }
            local direction = vec3f_normalize({ x = cappy.oVelX, y = cappy.oVelY, z = cappy.oVelZ })
            local target = omm_cappy_find_target(m, origin, direction, velocity * duration)
            obj.oInteractStatus = 0
            if target ~= nil then
                local dx = target.oPosX - cappy.oPosX
                local dy = target.oPosY - cappy.oPosY
                local dz = target.oPosZ - cappy.oPosZ
                local dv = math_sqrt(dx^2 + dy^2 + dz^2)
                if dv > velocity * duration then
                    obj_set_vel(cappy, dx / duration, dy / duration, dz / duration)
                    cappy.oTimer = math_max(20, OMM_CAPPY_LIFETIME - OMM_CAPPY_HOMING_DURATION - 1)
                    omm_cappy_send_event_homing(m, cappy)
                elseif dv ~= 0 then
                    obj_set_vel(cappy, velocity * dx / dv, velocity * dy / dv, velocity * dz / dv)
                    cappy.oTimer = math_max(20, OMM_CAPPY_LIFETIME - OMM_CAPPY_HOMING_DURATION - 1)
                    omm_cappy_send_event_homing(m, cappy)
                end
            end
        end

        -- Collect coin
        if m.playerIndex == 0 then
            if interact_coin then
                interact_coin(m, 0, obj)
            else
                obj_set_pos(obj,
                    m.pos.x + m.vel.x,
                    m.pos.y + m.vel.y + 60,
                    m.pos.z + m.vel.z
                )
            end
        else
            obj.oIntangibleTimer = -1
            obj.oInteractStatus = INT_STATUS_INTERACTED
        end
        obj.header.gfx.node.flags = obj.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
        return true
    end

    -- Secret
    --- Set interacted flag to collect it
    if obj_is_secret(obj) then
        obj.oInteractStatus = INT_STATUS_INTERACTED
        return false
    end

    -- Exclamation box
    --- Attack it to break it
    if obj_is_exclamation_box(obj) then
        obj.oInteractStatus = INT_STATUS_INTERACTED | INT_STATUS_WAS_ATTACKED
        omm_cappy_bounce_back(m, cappy)
        return true
    end

    -- Bully
    --- Bully the bully
    if obj_is_bully(obj) then
        local angle = obj_angle_to_object(obj, marioObj)
        obj.oForwardVel = 3600 / obj.hitboxRadius
        obj.oFaceAngleYaw = angle
        obj.oMoveAngleYaw = angle + 0x8000
        obj.oInteractStatus = ATTACK_KICK_OR_TRIP | INT_STATUS_INTERACTED | INT_STATUS_WAS_ATTACKED
        play_sound(SOUND_OBJ_BULLY_METAL, obj.header.gfx.cameraToObject)
        omm_cappy_bounce_back(m, cappy)
        return true
    end

    -- Grabbable
    --- Make Mario instantly grab the interacted object
    --- Change the current animation to the first punch, and make it end next frame
    if obj_is_grabbable(obj) then
        if omm_cappy_mario_can_grab(m, obj) then
            if m.playerIndex == 0 then
                m.usedObj = obj
                mario_grab_used_object(m)
                if m.action & ACT_FLAG_METAL_WATER ~= 0 then
                    omm_mario_set_action(m, ACT_OMM_METAL_WATER_PUNCHING, 0, B_BUTTON)
                    set_character_animation(m, CHAR_ANIM_PICK_UP_LIGHT_OBJ)
                    omm_data_get_mario(m).metalPunch = 5
                elseif m.action & ACT_FLAG_SWIMMING ~= 0 then
                    omm_mario_set_action(m, ACT_WATER_PUNCH, 0, B_BUTTON)
                    set_character_animation(m, CHAR_ANIM_WATER_PICK_UP_OBJ)
                    m.actionState = 2
                else
                    omm_mario_set_action(m, ACT_PICKING_UP, 0, B_BUTTON)
                    set_character_animation(m, CHAR_ANIM_FIRST_PUNCH)
                    local animInfo = marioObj.header.gfx.animInfo
                    mario_anim_clamp(animInfo, animInfo.curAnim.loopEnd - 2, animInfo.curAnim.loopEnd - 2)
                end
                mario_set_forward_vel(m, 0)
            end
            omm_cappy_return_to_mario(m, cappy)
            return true
        end
    end

    -- Breakable
    --- Set some specific flags to send a signal 'break that box'
    if obj_is_breakable(obj) then
        obj.oInteractStatus = ATTACK_KICK_OR_TRIP | INT_STATUS_INTERACTED | INT_STATUS_WAS_ATTACKED | INT_STATUS_STOP_RIDING
        omm_cappy_bounce_back(m, cappy)
        return true
    end

    -- Attackable
    --- Attack it to damage it
    --- Do a ground-pound type attack to huge goombas to make them spawn their blue coin
    if obj_is_attackable(obj) then
        if obj_has_behavior_id(obj, id_bhvWigglerHead) ~= 0 or (obj_has_behavior_id(obj, id_bhvGoomba) ~= 0 and m.flags & MARIO_METAL_CAP ~= 0) then
            obj.oInteractStatus = ATTACK_GROUND_POUND_OR_TWIRL | INT_STATUS_INTERACTED | INT_STATUS_WAS_ATTACKED
        else
            obj.oInteractStatus = ATTACK_KICK_OR_TRIP | INT_STATUS_INTERACTED | INT_STATUS_WAS_ATTACKED
        end
        omm_cappy_bounce_back(m, cappy)
        return true
    end

    -- Mushroom 1up
    --- Teleport it to Mario
    if obj_is_mushroom_1up(obj) then
        obj_set_pos(obj,
            m.pos.x + m.vel.x,
            m.pos.y + m.vel.y + 60,
            m.pos.z + m.vel.z
        )
        obj.header.gfx.node.flags = obj.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
        return false
    end

    -- Water diamond
    --- Trigger the water level change
    if obj_is_water_diamond(obj) then
        local manager = obj_get_nearest_object_with_behavior_id(obj, id_bhvInitializeChangingWaterLevel)
        obj.oAction = WATER_LEVEL_DIAMOND_ACT_CHANGE_WATER_LEVEL
        omm_sync_object(manager, true)
        return true
    end

    -- No interaction
    return false
end

function omm_cappy_process_object_interactions(m, cappy)

    -- Basic interactions
    for _, objList in pairs(sOmmCappyInteractionLists) do
        local obj = obj_get_first(objList)
        while obj ~= nil do
            if (obj_is_valid_for_interaction(obj) or omm_api_call_hook("omm_hook_on_allow_cappy_object_interaction", false, m, obj)) and
                obj_check_hitbox_overlap(cappy, obj) and
                omm_cappy_process_object_interaction(m, cappy, obj) then
                return
            end
            obj = obj_get_next(obj)
        end
    end

    -- Treasure chests
    for_each_object_with_behavior(id_bhvTreasureChestBottom, function (obj)
        local parentObj = obj.parentObj
        if obj.oAction == 0 and parentObj ~= nil then -- Not open
            obj.hitboxRadius = 120
            obj.hitboxHeight = 150
            obj.hurtboxRadius = 120
            obj.hurtboxHeight = 150
            obj.hitboxDownOffset = 0
            if obj_check_hitbox_overlap(cappy, obj) then
                if m.playerIndex == 0 then
                    if parentObj.oTreasureChestCurrentAnswer == obj.oBehParams2ndByte then
                        play_sound(SOUND_GENERAL2_RIGHT_ANSWER, obj.header.gfx.cameraToObject)
                        parentObj.oTreasureChestIsLastInteractionIncorrect = 0
                        parentObj.oTreasureChestCurrentAnswer = parentObj.oTreasureChestCurrentAnswer + 1
                        parentObj.oTreasureChestSound = 1
                        obj.oAction = 1
                    else
                        play_sound(SOUND_MENU_CAMERA_BUZZ, obj.header.gfx.cameraToObject)
                        parentObj.oTreasureChestIsLastInteractionIncorrect = 1
                        parentObj.oTreasureChestCurrentAnswer = 1
                        parentObj.oTreasureChestSound = 2
                        obj.oAction = 2
                        obj.oDamageOrCoinValue = 1
                        take_damage_and_knock_back(m, obj)
                    end
                    parentObj.oTreasureChestLastNetworkPlayerIndex = gNetworkPlayers[m.playerIndex].globalIndex
                    omm_sync_object(parentObj, false)
                    parentObj.oTreasureChestSound = 0
                end
                omm_cappy_bounce_back(m, cappy)
                obj.hitboxRadius = 300
                obj.hitboxHeight = 300
                obj.hurtboxRadius = 310
                obj.hurtboxHeight = 310
                obj.hitboxDownOffset = 0
                return
            end
        end
        obj.hitboxRadius = 300
        obj.hitboxHeight = 300
        obj.hurtboxRadius = 310
        obj.hurtboxHeight = 310
        obj.hitboxDownOffset = 0
        obj = obj_get_next_with_same_behavior_id(obj)
    end)
end

------------------------
-- Mario interactions --
------------------------

local function omm_cappy_mario_can_bounce()
    local marioAction = m0.action
    if m0.heldObj ~= nil or m0.riddenObj ~= nil then return false end
    if m0.vel.y <= 0 and (marioAction == ACT_LAVA_BOOST or marioAction == ACT_LAVA_BOOST_LAND) then return true end
    if marioAction == ACT_BUBBLED then return true end
    if marioAction == ACT_FIRST_PERSON then return false end
    if marioAction == ACT_OMM_FIRST_PERSON then return false end
    if (marioAction & ACT_GROUP_MASK) == ACT_GROUP_CUTSCENE then return false end
    if (marioAction & ACT_GROUP_MASK) == ACT_GROUP_AUTOMATIC then return false end
    if (marioAction & ACT_FLAG_ON_POLE) ~= 0 then return false end
    if (marioAction & ACT_FLAG_HANGING) ~= 0 then return false end
    if (marioAction & ACT_FLAG_INTANGIBLE) ~= 0 then return false end
    if (marioAction & ACT_FLAG_INVULNERABLE) ~= 0 then return false end
    if (marioAction & ACT_FLAG_RIDING_SHELL) ~= 0 then return false end
    if (marioAction & ACT_FLAG_METAL_WATER) ~= 0 and not omm_is_odyssey_moveset(m0) then return false end
    return true
end

function omm_cappy_process_mario_interactions(cappy)
    if omm_cappy_mario_can_bounce() then
        local marioObj = m0.marioObj
        obj_set_pos(marioObj, m0.pos.x, m0.pos.y, m0.pos.z)
        marioObj.hitboxRadius = 50
        local obj = obj_get_first_with_behavior_id(bhvOmmCappy)
        while obj ~= nil do
            if (obj.oSubAction == 1 and             -- Cappy is spawned
                obj.oTimer > 0 and                  -- Cappy is active
                obj.oTimer < OMM_CAPPY_LIFETIME and -- Cappy is not returning to Mario
                obj.oCapUnkF4 == 0 and (            -- Mario can bounce on that Cappy
                obj.oCapUnkF8 == 1 or               -- Cappy can interact with Mario
                obj.oAction ~= cappy.oAction)       -- That Cappy is not local Mario's
            ) then
                local li = network_local_index_from_global(obj.oAction - 1)
                local mi = gMarioStates[li]
                local mAction = m0.action
                local cappySetting = omm_data_get_setting_cappy(mi)

                -- Check that Cappy interaction setting
                if (obj.oAction == cappy.oAction or cappySetting >= OMM_SETTING_CAPPY_BOUNCE) and (marioObj.oIntangibleTimer == 0 or mAction == ACT_BUBBLED) then

                    -- Check hitbox overlap
                    if omm_api_call_hook("omm_hook_on_allow_cappy_mario_interaction", true, li, cappySetting) and obj_check_hitbox_overlap(marioObj, obj) then
                        local marioGfx = marioObj.header.gfx
                        local isAirborne = (mAction & ACT_FLAG_AIR) ~= 0
                        local isMetalWater = (mAction & ACT_FLAG_METAL_WATER) ~= 0
                        local isUnderwater = (mAction & ACT_FLAG_SWIMMING) ~= 0
                        local atWaterSurface = isUnderwater and (m0.pos.y > m0.waterLevel - OMM_MARIO_WATER_JUMP_SURFACE_OFFSET)

                        -- Pop bubble
                        if mAction == ACT_BUBBLED then
                            m0.vel.x = 0
                            m0.vel.y = 0
                            m0.vel.z = 0
                            m0.health = 0x100
                            m0.hurtCounter = 0
                            m0.healCounter = 31
                            m0.peakHeight = m0.pos.y
                            marioObj.oIntangibleTimer = 0
                            marioObj.activeFlags = marioObj.activeFlags & ~ACTIVE_FLAG_MOVE_THROUGH_GRATE
                            marioGfx.node.flags = marioGfx.node.flags & ~GRAPH_RENDER_INVISIBLE
                            if m0.pos.y < m0.waterLevel then
                                omm_mario_set_action(m0, ACT_WATER_IDLE, 0, 0)
                            else
                                omm_mario_set_action(m0, ACT_FREEFALL, 0, 0)
                            end
                            play_sound(SOUND_OBJ_DEFAULT_DEATH, marioGfx.cameraToObject)

                        -- Other players' Cappy damage Mario if friendly fire is enabled
                        -- Cappy can inflict damage on other players in the water
                        elseif obj.oAction ~= cappy.oAction and cappySetting == OMM_SETTING_CAPPY_DAMAGE and (not isUnderwater or li ~= 0) then
                            local damageSetting = omm_data_get_setting_damage(mi)
                            if damageSetting < OMM_SETTING_DAMAGE_MEDIUM then -- Weak
                                obj.oDamageOrCoinValue = 1
                                obj.oInteractionSubtype = 0
                            elseif damageSetting < OMM_SETTING_DAMAGE_HIGH then -- Normal
                                obj.oDamageOrCoinValue = 2
                                obj.oInteractionSubtype = 0
                            else -- Too much
                                obj.oDamageOrCoinValue = 3
                                obj.oInteractionSubtype = INT_SUBTYPE_BIG_KNOCKBACK
                            end
                            if take_damage_and_knock_back(m0, obj) == 0 then return end
                            m0.particleFlags = m0.particleFlags | PARTICLE_VERTICAL_STAR

                        -- Cappy bounce
                        elseif atWaterSurface or (not isUnderwater and (isAirborne or m0.floor.type == SURFACE_BURNING)) then
                            obj.oCapUnkF4 = isMetalWater and 0 or 1
                            if m0.framesSinceA < 3 then
                                omm_mario_set_action(m0, isMetalWater and ACT_OMM_METAL_WATER_CAPPY_VAULT or ACT_OMM_CAPPY_VAULT, 0, 0)
                                m0.particleFlags = m0.particleFlags | PARTICLE_SPARKLES
                            else
                                omm_mario_set_action(m0, isMetalWater and ACT_OMM_METAL_WATER_CAPPY_BOUNCE or ACT_OMM_CAPPY_BOUNCE, 0, 0)
                            end
                            play_sound(SOUND_GENERAL_BOING1, marioGfx.cameraToObject)
                            m0.particleFlags = m0.particleFlags | PARTICLE_HORIZONTAL_STAR
                            if atWaterSurface then
                                m0.particleFlags = m0.particleFlags | PARTICLE_WATER_SPLASH
                                play_sound(SOUND_ACTION_UNKNOWN432, marioGfx.cameraToObject)
                            end

                        -- Cappy vault
                        elseif not isUnderwater then
                            omm_mario_set_action(m0, isMetalWater and ACT_OMM_METAL_WATER_CAPPY_VAULT or ACT_OMM_CAPPY_VAULT, 0, 0)
                            play_sound(SOUND_GENERAL_BOING1, marioGfx.cameraToObject)
                            m0.particleFlags = m0.particleFlags | PARTICLE_HORIZONTAL_STAR
                        else
                            return
                        end

                        -- Custom Mario interaction
                        omm_api_call_hook("omm_hook_on_process_cappy_mario_interaction", nil, li, cappySetting)

                        -- Unload interacted Cappy
                        omm_cappy_send_event_bounce(m0, obj)
                        obj.oSubAction = 0
                        return
                    end
                end
            end
            obj = obj_get_next_with_same_behavior_id(obj)
        end
    end
end
