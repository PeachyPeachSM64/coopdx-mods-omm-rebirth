-- Local variables for globally defined variables and functions --
local math_max, coss, sins, vec3f_copy, if_then_else, clamp, s16 =
      math.max, coss, sins, vec3f_copy, if_then_else, clamp, s16
local for_each_object_with_behavior = for_each_object_with_behavior
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]

local sOmmDeathHandlers = {
    [ACT_OMM_DEATH_DEFAULT] = {
        type = 0,
        lookAtCamera = 1,
        tAnim2 = 24,
        tBowserFace = 84,
        anims = {
            [OMM_SETTING_ANIMS_OFF] = {
                anim1 = {
                    animID = CHAR_ANIM_AIR_FORWARD_KB,
                    animAccel = 1.00,
                    anglePitch = 0xE000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 16,
                },
                anim2 = {
                    animID = CHAR_ANIM_BACKWARDS_WATER_KB,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 20,
                    yVelInit = 40,
                    yVelDec = -2,
                    yVelLimit = -40,
                },
            },
            [OMM_SETTING_ANIMS_ON] = {
                anim1 = {
                    animID = MARIO_ANIM_OMM_DEATH,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 5,
                    yOffset = 0,
                },
                anim2 = {
                    animID = MARIO_ANIM_OMM_DEATH,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 6,
                    frameMax = 91,
                    yVelInit = 40,
                    yVelDec = -2,
                    yVelLimit = -50,
                },
            },
        },
        func_f = nil,
    },
    [ACT_OMM_DEATH_WATER] = {
        type = 1,
        lookAtCamera = 1,
        tAnim2 = 24,
        tBowserFace = 84,
        anims = {
            [OMM_SETTING_ANIMS_OFF] = {
                anim1 = {
                    animID = CHAR_ANIM_DROWNING_PART2,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 16,
                },
                anim2 = {
                    animID = CHAR_ANIM_BACKWARDS_WATER_KB,
                    animAccel = 0.75,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 20,
                    yVelInit = 20,
                    yVelDec = -1,
                    yVelLimit = -20,
                },
            },
            [OMM_SETTING_ANIMS_ON] = {
                anim1 = {
                    animID = MARIO_ANIM_OMM_DROWN,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 5,
                    yOffset = 0,
                },
                anim2 = {
                    animID = MARIO_ANIM_OMM_DROWN,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 6,
                    frameMax = 91,
                    yVelInit = 20,
                    yVelDec = -1,
                    yVelLimit = -20,
                },
            },
        },
        func_f = nil,
    },
    [ACT_OMM_DEATH_FALL] = {
        type = 2,
        lookAtCamera = 0,
        tAnim2 = 0,
        tBowserFace = 60,
        anims = {
            [OMM_SETTING_ANIMS_OFF] = {
                anim1 = {
                    animID = CHAR_ANIM_BEING_GRABBED,
                    animAccel = 2.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 30,
                    yOffset = 0,
                },
                anim2 = {
                    animID = CHAR_ANIM_BEING_GRABBED,
                    animAccel = 2.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 30,
                    yVelInit = -1,
                    yVelDec = -2,
                    yVelLimit = -90,
                },
            },
            [OMM_SETTING_ANIMS_ON] = {
                anim1 = {
                    animID = CHAR_ANIM_BEING_GRABBED,
                    animAccel = 2.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 30,
                    yOffset = 0,
                },
                anim2 = {
                    animID = CHAR_ANIM_BEING_GRABBED,
                    animAccel = 2.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 30,
                    yVelInit = -1,
                    yVelDec = -2,
                    yVelLimit = -90,
                },
            },
        },
        func_f = nil,
    },
    [ACT_OMM_DEATH_FROZEN] = {
        type = 0,
        lookAtCamera = 2,
        tAnim2 = 0,
        tBowserFace = 84,
        anims = {
            [OMM_SETTING_ANIMS_OFF] = {
                anim1 = {
                    animID = 0,
                    animAccel = 0.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 0,
                },
                anim2 = {
                    animID = -1,
                    animAccel = 0.00,
                    anglePitch = -1,
                    frameMin = -1,
                    frameMax = -1,
                    yVelInit = 0,
                    yVelDec = 0,
                    yVelLimit = 0,
                },
            },
            [OMM_SETTING_ANIMS_ON] = {
                anim1 = {
                    animID = 0,
                    animAccel = 0.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 0,
                },
                anim2 = {
                    animID = MARIO_ANIM_OMM_FREEZE,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 7,
                    yVelInit = 0,
                    yVelDec = 0,
                    yVelLimit = 0,
                },
            },
        },
        func_f = nil,
    },
    [ACT_OMM_DEATH_EATEN_BY_BUBBA] = {
        type = 0,
        lookAtCamera = 0,
        tAnim2 = 0,
        tBowserFace = 84,
        anims = {
            [OMM_SETTING_ANIMS_OFF] = {
                anim1 = {
                    animID = 0,
                    animAccel = 0.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 0,
                },
                anim2 = {
                    animID = -1,
                    animAccel = 1.00,
                    anglePitch = -1,
                    frameMin = -1,
                    frameMax = -1,
                    yVelInit = 0,
                    yVelDec = 0,
                    yVelLimit = 0,
                },
            },
            [OMM_SETTING_ANIMS_ON] = {
                anim1 = {
                    animID = 0,
                    animAccel = 0.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 0,
                },
                anim2 = {
                    animID = -1,
                    animAccel = 1.00,
                    anglePitch = -1,
                    frameMin = -1,
                    frameMax = -1,
                    yVelInit = 0,
                    yVelDec = 0,
                    yVelLimit = 0,
                },
            },
        },
        func_f = function(m)
            local marioGfx = m.marioObj.header.gfx
            marioGfx.node.flags = marioGfx.node.flags | GRAPH_RENDER_INVISIBLE
        end,
    },
    [ACT_OMM_DEATH_QUICKSAND] = {
        type = 2,
        lookAtCamera = 0,
        tAnim2 = 0,
        tBowserFace = 60,
        anims = {
            [OMM_SETTING_ANIMS_OFF] = {
                anim1 = {
                    animID = CHAR_ANIM_DYING_IN_QUICKSAND,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 60,
                    yOffset = 8,
                },
                anim2 = {
                    animID = CHAR_ANIM_DYING_IN_QUICKSAND,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 60,
                    yVelInit = 0,
                    yVelDec = -3,
                    yVelLimit = -3,
                },
            },
            [OMM_SETTING_ANIMS_ON] = {
                anim1 = {
                    animID = CHAR_ANIM_DYING_IN_QUICKSAND,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 60,
                    yOffset = 8,
                },
                anim2 = {
                    animID = CHAR_ANIM_DYING_IN_QUICKSAND,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 60,
                    yVelInit = 0,
                    yVelDec = -3,
                    yVelLimit = -3,
                },
            },
        },
        func_f = function(m)
            if m.actionTimer < 75 then
                play_sound(SOUND_MOVING_QUICKSAND_DEATH, m.marioObj.header.gfx.cameraToObject)
            end
        end,
    },
    [ACT_OMM_DEATH_SQUISHED] = {
        type = 0,
        lookAtCamera = 0,
        tAnim2 = 0,
        tBowserFace = 84,
        anims = {
            [OMM_SETTING_ANIMS_OFF] = {
                anim1 = {
                    animID = 0,
                    animAccel = 0.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 0,
                },
                anim2 = {
                    animID = CHAR_ANIM_A_POSE,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yVelInit = 0,
                    yVelDec = 0,
                    yVelLimit = 0,
                },
            },
            [OMM_SETTING_ANIMS_ON] = {
                anim1 = {
                    animID = 0,
                    animAccel = 0.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yOffset = 0,
                },
                anim2 = {
                    animID = CHAR_ANIM_A_POSE,
                    animAccel = 1.00,
                    anglePitch = 0x0000,
                    frameMin = 0,
                    frameMax = 0,
                    yVelInit = 0,
                    yVelDec = 0,
                    yVelLimit = 0,
                },
            },
        },
        func_f = function(m)
            local marioGfx = m.marioObj.header.gfx
            m.squishTimer = 0xFF
            marioGfx.scale.x = 2.00
            marioGfx.scale.y = 0.05
            marioGfx.scale.z = 2.00
        end,
    },
}

----------------
-- Lost coins --
----------------

local sOmmCurrLevelNum = LEVEL_NONE
local sOmmLocalNumCoins = 0
local sOmmNumLostCoins = 0

local function omm_mario_spawn_lost_coins()
    local numCoinsToSpawn = clamp(sOmmLocalNumCoins, 0, OMM_MARIO_MAX_LOST_COINS)
    for i = 0, numCoinsToSpawn - 1 do
        spawn_sync_object(id_bhvYellowCoin, E_MODEL_YELLOW_COIN, m0.pos.x, m0.pos.y, m0.pos.z, function (coin)
            coin.oVelY = 52
            coin.oForwardVel = 8
            coin.oMoveAngleYaw = s16((i * 0x10000) / numCoinsToSpawn)
            coin.oAction = 0xF0 -- Magic value to identify lost coins
            coin.oIntangibleTimer = -1
        end)
    end
    sOmmLocalNumCoins = sOmmLocalNumCoins - numCoinsToSpawn
    sOmmNumLostCoins = sOmmNumLostCoins + numCoinsToSpawn
    network_send(true, { ommCurrLevelNum = sOmmCurrLevelNum, ommNumLostCoins = numCoinsToSpawn })
end

local function omm_mario_update_lost_coins()
    for_each_object_with_behavior(id_bhvYellowCoin, function(o)

        -- Return if this is just a regular coin or a lost coin that doesn't need to update anymore
        if o.oAction ~= 0xF0 then return end
        o.oIntangibleTimer = if_then_else(o.oTimer < 30, -1, 0)

        -- Update coin velocities
        o.oVelX = o.oForwardVel * sins(o.oMoveAngleYaw)
        o.oVelY = math_max(o.oVelY - 4, -72)
        o.oVelZ = o.oForwardVel * coss(o.oMoveAngleYaw)

        -- Move coin
        local numSteps = if_then_else(find_water_level(o.oPosX, o.oPosZ) < o.oPosY, 8, 5)
        local prevX = o.oPosX
        local prevY = o.oPosY
        local prevZ = o.oPosZ
        local floorY = 0
        for _ = 0, numSteps do
            local x = o.oPosX
            local y = o.oPosY
            local z = o.oPosZ
            o.oPosX = o.oPosX + (o.oVelX / 8)
            o.oPosY = o.oPosY + (o.oVelY / 8)
            o.oPosZ = o.oPosZ + (o.oVelZ / 8)

            -- Walls
            local pos = { x = o.oPosX, y = o.oPosY, z = o.oPosZ }
            local wall = resolve_and_return_wall_collisions(pos, 0, 40)
            if wall ~= nil then
                obj_set_pos(o, pos.x, pos.y, pos.z)
            end

            -- Floor
            local rii = collision_find_surface_on_ray(o.oPosX, o.oPosY + 50, o.oPosZ, 0, gLevelValues.floorLowerLimit - gLevelValues.cellHeightLimit, 0)
            local floor = rii.surface
            if floor then
                floorY = rii.hitPos.y

                -- Bounce
                if o.oPosY <= floorY then
                    o.oPosY = floorY
                    o.oVelY = o.oVelY * -0.85
                    o.oForwardVel = o.oForwardVel * 0.8
                    if o.oForwardVel < 1 then o.oForwardVel = 0 end

                    -- Death plane: delete that coin
                    if floor.type == SURFACE_DEATH_PLANE then
                        obj_mark_for_deletion(o)
                        return
                    end
                    break
                end

            -- Out of bounds and cannot move: delete that coin
            elseif o.oForwardVel == 0 then
                obj_mark_for_deletion(o)
                return

            -- Step out of bounds: stop moving horizontally
            else
                obj_set_pos(o, x, y, z)
                o.oForwardVel = 0
            end
        end

        -- if the coin didn't move and is on ground, it doesn't need to update anymore
        local diff = vec3f_dist({ x = prevX, y = prevY, z = prevZ }, { x = o.oPosX, y = o.oPosY, z = o.oPosZ })
        if diff < 5 and o.oPosY == floorY then
            o.oAction = 0
            o.oIntangibleTimer = 0
        end
    end)

    -- Update Mario's coin counter
    if not gOmmDisableFeatures.lostCoins and sOmmNumLostCoins > 0 then
        m0.numCoins = math_max(0, m0.numCoins - 1)
        hud_set_value(HUD_DISPLAY_COINS, m0.numCoins)
        sOmmNumLostCoins = sOmmNumLostCoins - 1
    end

    -- Reset local coin counter if the player goes into another level
    if np0.currLevelNum ~= sOmmCurrLevelNum then
        sOmmCurrLevelNum = np0.currLevelNum
        sOmmLocalNumCoins = 0
    end
end

local function omm_mario_update_local_coin_counter(interactor, interactee, interactType, _)
    if interactor.playerIndex == 0 and interactType == INTERACT_COIN then
        sOmmLocalNumCoins = sOmmLocalNumCoins + interactee.oDamageOrCoinValue
    end
end

omm_hook_event(HOOK_ON_INTERACT, omm_mario_update_local_coin_counter)

local function omm_mario_update_num_lost_coins(data)
    if data ~= nil and data.ommNumLostCoins ~= nil and data.ommNumLostCoins > 0 and data.ommCurrLevelNum ~= nil and data.ommCurrLevelNum == np0.currLevelNum then
        sOmmNumLostCoins = sOmmNumLostCoins + data.ommNumLostCoins
    end
end

omm_hook_event(HOOK_ON_PACKET_RECEIVE, omm_mario_update_num_lost_coins)

-----------
-- Death --
-----------

function omm_act_death_handler(m)
    local g                = omm_data_get_mario(m)
    local warpEntry        = g.warpEntry
    local warpDeath        = g.warpDeath

    -- Handler
    local handler          = sOmmDeathHandlers[m.action]
    local type             = handler.type
    local lookAtCamera     = handler.lookAtCamera
    local tAnim2           = handler.tAnim2
    local tBowserFace      = handler.tBowserFace
    local anims            = handler.anims[omm_data_get_setting_anims(m)]
    local func_f           = handler.func_f

    -- Anim params
    local marioGfx         = m.marioObj.header.gfx
    local animInfo         = marioGfx.animInfo
    local anim1_animId     = if_then_else(anims.anim1.animID == -1, animInfo.animID, anims.anim1.animID)
    local anim1_animAccel  = (anims.anim1.animAccel)
    local anim1_anglePitch = if_then_else(anims.anim1.anglePitch == -1, marioGfx.angle.x, anims.anim1.anglePitch)
    local anim1_frameMin   = if_then_else(anims.anim1.frameMin == -1, animInfo.animFrame, anims.anim1.frameMin)
    local anim1_frameMax   = if_then_else(anims.anim1.frameMax == -1, animInfo.animFrame, anims.anim1.frameMax)
    local anim1_yOffset    = (anims.anim1.yOffset)
    local anim2_animId     = if_then_else(anims.anim2.animID == -1, animInfo.animID, anims.anim2.animID)
    local anim2_animAccel  = (anims.anim2.animAccel)
    local anim2_anglePitch = if_then_else(anims.anim2.anglePitch == -1, marioGfx.angle.x, anims.anim2.anglePitch)
    local anim2_frameMin   = if_then_else(anims.anim2.frameMin == -1, animInfo.animFrame, anims.anim2.frameMin)
    local anim2_frameMax   = if_then_else(anims.anim2.frameMax == -1, animInfo.animFrame, anims.anim2.frameMax)
    local anim2_yVelInit   = if_then_else(anims.anim2.yVelInit == -1, m.vel.y, anims.anim2.yVelInit)
    local anim2_yVelDec    = (anims.anim2.yVelDec)
    local anim2_yVelLimit  = (anims.anim2.yVelLimit)

    -- Init
    if m.actionTimer == 0 then
        mario_stop_riding_and_holding(m)

        -- Lower sound
        if m.playerIndex == 0 then
            seq_player_lower_volume(0, 60, 40)
        end

        -- Play death sound
        omm_character_death_sound_play(type, m)

        -- Check for bubble
        if omm_data_get_setting_bubble(m) == OMM_SETTING_BUBBLE_ON and mario_can_bubble(m) then
            mario_set_bubbled(m)
            return 1
        end

        -- Set health to dead, remove cap, save death pos, reset anim,
        -- make Mario look at cam, play death sound, lower bgm volume
        if m.playerIndex == 0 and not gOmmDisableFeatures.lostCoins then
            omm_mario_spawn_lost_coins()
        end
        m.capTimer = 1
        warpDeath.x = m.pos.x
        warpDeath.y = m.pos.y + anim1_yOffset
        warpDeath.z = m.pos.z
        mario_anim_reset(animInfo)
        if lookAtCamera == 1 or (lookAtCamera == 2 and omm_data_get_setting_anims(m) == OMM_SETTING_ANIMS_ON) then
            m.faceAngle.y = m.area.camera.yaw
            marioGfx.angle.y = m.area.camera.yaw
        end
        if type ~= 2 then
            play_sound(SOUND_ACTION_HIT, marioGfx.cameraToObject)
            set_camera_shake_from_hit(SHAKE_FALL_DAMAGE)
        end
    end

    -- Fix the camera during the animation
    if m.playerIndex == 0 and m.actionTimer < tBowserFace + 30 then
        omm_mario_lock_camera(m, false)
    end

    m.healCounter = 0
    m.hurtCounter = 30

    -- Animations
    if m.actionTimer < tAnim2 then
        set_character_anim_with_accel(m, anim1_animId, anim1_animAccel * 0x10000)
        mario_anim_clamp(animInfo, anim1_frameMin, anim1_frameMax)
        marioGfx.angle.x = anim1_anglePitch
    else
        set_character_anim_with_accel(m, anim2_animId, anim2_animAccel * 0x10000)
        mario_anim_clamp(animInfo, anim2_frameMin, anim2_frameMax)
        marioGfx.angle.x = anim2_anglePitch
        local anim2Vel = math_max(anim2_yVelInit + (m.actionTimer - tAnim2) * anim2_yVelDec, anim2_yVelLimit)
        warpDeath.y = warpDeath.y + anim2Vel
    end
    m.marioBodyState.eyeState = MARIO_EYES_DEAD
    marioGfx.node.flags = marioGfx.node.flags & ~GRAPH_RENDER_INVISIBLE
    marioGfx.angle.z = 0
    if m.actionTimer < tBowserFace + 30 then
        vec3f_copy(marioGfx.pos, m.pos)
        g.gfxOffset.x = warpDeath.x - m.pos.x
        g.gfxOffset.y = warpDeath.y - m.pos.y
        g.gfxOffset.z = warpDeath.z - m.pos.z
        g.gfxOffset.active = true
    end

    -- Fade-out, Bowser face
    -- 30 frames long, then black screen
    if m.playerIndex == 0 and m.actionTimer == tBowserFace then
        play_transition(0x13, 30, 0x00, 0x00, 0x00)
    end

    -- During the black screen, make Mario invisible and move it to the entry point
    if m.actionTimer >= tBowserFace + 30 then
        m.pos.x = warpEntry.x
        m.pos.y = warpEntry.y
        m.pos.z = warpEntry.z
        m.vel.x = 0
        m.vel.y = 0
        m.vel.z = 0
        m.faceAngle.x = 0
        m.faceAngle.y = warpEntry.yaw
        m.faceAngle.z = 0
        m.forwardVel = 0
        marioGfx.pos.x = m.pos.x
        marioGfx.pos.y = m.pos.y
        marioGfx.pos.z = m.pos.z
        marioGfx.angle.x = m.faceAngle.x
        marioGfx.angle.y = m.faceAngle.y
        marioGfx.angle.z = m.faceAngle.z
        marioGfx.node.flags = marioGfx.node.flags | GRAPH_RENDER_INVISIBLE

        -- On cap courses, give the power-up again
        if m.playerIndex == 0 and m.actionTimer == tBowserFace + 30 then
            local courseNum = np0.currCourseNum
            if courseNum == COURSE_COTMC then
                m0.flags = m0.flags | MARIO_METAL_CAP | MARIO_CAP_ON_HEAD
                m0.capTimer = gLevelValues.metalCapDurationCotmc
                play_cap_music(SEQUENCE_ARGS(4, gLevelValues.metalCapSequence))
            elseif courseNum == COURSE_TOTWC then
                m0.flags = m0.flags | MARIO_WING_CAP | MARIO_CAP_ON_HEAD
                m0.capTimer = gLevelValues.wingCapDurationTotwc
                play_cap_music(SEQUENCE_ARGS(4, gLevelValues.wingCapSequence))
            elseif courseNum == COURSE_VCUTM then
                m0.flags = m0.flags | MARIO_VANISH_CAP | MARIO_CAP_ON_HEAD
                m0.capTimer = gLevelValues.vanishCapDurationVcutm
                play_cap_music(SEQUENCE_ARGS(4, gLevelValues.vanishCapSequence))
            end
        end
    end

    -- Make Mario visible again, heal him and restart the entry action
    if m.playerIndex == 0 and m.actionTimer == tBowserFace + 45 then
        m0.health = 0x880
        m0.healCounter = 0
        m0.hurtCounter = 0
        m0.squishTimer = 0
        m0.freeze = 0
        m0.framesSinceA = 0xFF
        m0.framesSinceB = 0xFF
        m0.invincTimer = 0
        marioGfx.node.flags = marioGfx.node.flags & ~GRAPH_RENDER_INVISIBLE
        omm_mario_set_action(m0, warpEntry.action, warpEntry.actionArg, 0xFFFF)
        play_transition(0x0A, 15, 0x00, 0x00, 0x00)
        seq_player_unlower_volume(0, 60)
        reset_camera(m0.area.camera)
        omm_camera_init()
        g.warpPipe.exiting = warpEntry.action == ACT_EMERGE_FROM_PIPE and warpEntry.actionArg == 1

        -- Unload cappy
        local cappy = omm_cappy_get_object(m0)
        if cappy and cappy.oSubAction ~= 0 then
            omm_cappy_unload(m0, cappy)
        end

        -- Reset interacted objects
        m0.interactObj = nil
        m0.heldObj = nil
        m0.usedObj = nil
        m0.riddenObj = nil
        m0.bubbleObj = nil
        return 1
    end

    -- Run extra function and increase action timer
    if func_f ~= nil then func_f(m) end
    m.actionTimer = m.actionTimer + 1
    return 0
end

local function omm_mario_should_check_dead()
    return not gOmmDisableFeatures.odysseyDeath and
           np0.currCourseNum ~= COURSE_NONE and
           omm_is_odyssey_moveset(m0) and
           omm_data_get_setting_stars(m0) ~= OMM_SETTING_STARS_CLASSIC and
           omm_data_get_mario(m0).warpEntry.action ~= 0
end

local function omm_mario_check_dead()
    if omm_mario_should_check_dead() then
        local mAction = m0.action

        -- OMM death actions
        --- Return to avoid a softlock
        if mAction == ACT_OMM_DEATH_DEFAULT then return end
        if mAction == ACT_OMM_DEATH_WATER then return end
        if mAction == ACT_OMM_DEATH_FALL then return end
        if mAction == ACT_OMM_DEATH_FROZEN then return end
        if mAction == ACT_OMM_DEATH_EATEN_BY_BUBBA then return end
        if mAction == ACT_OMM_DEATH_QUICKSAND then return end
        if mAction == ACT_OMM_DEATH_SQUISHED then return end
        if mAction == ACT_BUBBLED then return end

        -- Vanilla death actions
        --- Turn them into OMM death actions
        local ACT_OMM_DEATH_SUBMERGED = if_then_else((m0.area.terrainType & 7) == TERRAIN_SNOW, ACT_OMM_DEATH_FROZEN, ACT_OMM_DEATH_WATER)
        if omm_action_condition(m0, mAction == ACT_STANDING_DEATH, ACT_OMM_DEATH_DEFAULT, 0) then return end
        if omm_action_condition(m0, mAction == ACT_ELECTROCUTION, ACT_OMM_DEATH_DEFAULT, 0) then return end
        if omm_action_condition(m0, mAction == ACT_SUFFOCATION, ACT_OMM_DEATH_DEFAULT, 0) then return end
        if omm_action_condition(m0, mAction == ACT_DEATH_ON_BACK, ACT_OMM_DEATH_DEFAULT, 0) then return end
        if omm_action_condition(m0, mAction == ACT_DEATH_ON_STOMACH, ACT_OMM_DEATH_DEFAULT, 0) then return end
        if omm_action_condition(m0, mAction == ACT_QUICKSAND_DEATH, ACT_OMM_DEATH_QUICKSAND, 0) then return end
        if omm_action_condition(m0, mAction == ACT_EATEN_BY_BUBBA, ACT_OMM_DEATH_EATEN_BY_BUBBA, 0) then return end
        if omm_action_condition(m0, mAction == ACT_DROWNING, ACT_OMM_DEATH_SUBMERGED, 0) then return end
        if omm_action_condition(m0, mAction == ACT_WATER_DEATH, ACT_OMM_DEATH_SUBMERGED, 0) then return end

        -- Death barrier
        --- Check height and set OMM death action
        if (mAction & ACT_GROUP_MASK) ~= ACT_GROUP_CUTSCENE and m0.floor ~= nil and (m0.floor.type == SURFACE_DEATH_PLANE or m0.floor.type == SURFACE_VERTICAL_WIND) then
            if omm_action_condition(m0, m0.pos.y < m0.floorHeight + 2048, ACT_OMM_DEATH_FALL, 0) then return end
        end

        -- Zero health (account for incoming damage)
        --- Set appropriate OMM death action depending on Mario's state
        local health = m0.health - 0x40 * math_max(0, m0.hurtCounter - m0.healCounter)
        if omm_action_condition(m0, health < 0x100 and m0.squishTimer == 0xFF, ACT_OMM_DEATH_SQUISHED, 0) then return end
        if omm_action_condition(m0, health < 0x100 and (mAction & ACT_GROUP_MASK) == ACT_GROUP_SUBMERGED, ACT_OMM_DEATH_SUBMERGED, 0) then return end
        if omm_action_condition(m0, health < 0x100, ACT_OMM_DEATH_DEFAULT, 0) then return end
    end
end

local function omm_mario_on_death(m)
    if m.playerIndex == 0 and omm_mario_should_check_dead() then
        m0.health = 0xFF
        omm_mario_check_dead()
        return false
    end
end

----------------
-- Level exit --
----------------

local sOmmDeathExitActive = false

local function omm_exit_level_find_position(x0, y0, z0, yaw, dist)
    for d = dist, 1, -10 do
        local x = x0 + d * sins(yaw + 0x8000)
        local z = z0 + d * coss(yaw + 0x8000)
        for dy = 0, 5001, 100 do
            local y = y0 + dy
            local rii = collision_find_surface_on_ray(x, y, z, 0, gLevelValues.floorLowerLimit - gLevelValues.cellHeightLimit, 0)
            local floor = rii.surface
            if (floor ~= nil and
                floor.type ~= SURFACE_WARP and
                floor.type ~= SURFACE_BURNING and
                floor.type ~= SURFACE_DEATH_PLANE and
                floor.type ~= SURFACE_VERTICAL_WIND and
                floor.type ~= SURFACE_DEEP_QUICKSAND and
                floor.type ~= SURFACE_INSTANT_QUICKSAND and
                floor.type ~= SURFACE_INSTANT_MOVING_QUICKSAND) then
                return x, rii.hitPos.y, z
            end
        end
    end
    return x0, y0, z0
end

local function omm_mario_update_death_exit(m)
    if m.playerIndex ~= 0 then return end
    local warpEntry = omm_data_get_mario(m0).warpEntry
    local mAction = m0.action
    if sOmmDeathExitActive and warpEntry.active then
        if (mAction == ACT_DEATH_EXIT or
            mAction == ACT_UNUSED_DEATH_EXIT or
            mAction == ACT_SPECIAL_DEATH_EXIT or
            mAction == ACT_FALLING_DEATH_EXIT) then
            local mPos = m0.pos
            local marioGfx = m0.marioObj.header.gfx
            play_sound(SOUND_MENU_MARIO_CASTLE_WARP, marioGfx.cameraToObject)

            -- Find exit position
            mPos.x, mPos.y, mPos.z = omm_exit_level_find_position(warpEntry.x, warpEntry.y, warpEntry.z, warpEntry.yaw, omm_get_game_data().levelExitDistance)

            -- Update Mario
            marioGfx.node.flags = (marioGfx.node.flags | GRAPH_RENDER_ACTIVE) & ~GRAPH_RENDER_INVISIBLE
            omm_mario_set_action(m0, ACT_IDLE, 0, 0)
            m0.health = 0x880
            m0.controller.buttonPressed = 0
            m0.controller.buttonDown = 0
            m0.statusForCamera.action = 0 -- stop camera cutscene

            -- Update warp entry
            vec3f_copy(warpEntry, mPos)
            warpEntry.action = ACT_IDLE
            warpEntry.actionArg = 0
        end
        sOmmDeathExitActive = false
    end
    warpEntry.active = false
end

local function omm_mario_enable_death_exit(usedExitToCastle)
    if (not usedExitToCastle and
        np0.currLevelNum ~= LEVEL_BOWSER_1 and
        np0.currLevelNum ~= LEVEL_BOWSER_2 and
        np0.currLevelNum ~= LEVEL_BOWSER_3) then
        sOmmDeathExitActive = true
    end
end

------------
-- Update --
------------

local function omm_mario_check_warp()
    local warpEntry = omm_data_get_mario(m0).warpEntry
    if warpEntry.level ~= np0.currLevelNum or warpEntry.area ~= np0.currAreaIndex then
        warpEntry.x = m0.pos.x
        warpEntry.y = m0.pos.y
        warpEntry.z = m0.pos.z
        warpEntry.yaw = m0.faceAngle.y
        warpEntry.action = if_then_else((m0.action & ACT_GROUP_MASK) == ACT_GROUP_SUBMERGED, ACT_WATER_IDLE, ACT_FREEFALL)
        warpEntry.actionArg = 0
        warpEntry.level = np0.currLevelNum
        warpEntry.area = np0.currAreaIndex
        warpEntry.active = true
    end
end

local function omm_mario_on_warp()
    if m0.action ~= ACT_TELEPORT_FADE_IN and m0.action ~= ACT_TELEPORT_FADE_OUT then
        local warpEntry = omm_data_get_mario(m0).warpEntry
        warpEntry.x = m0.pos.x
        warpEntry.y = m0.pos.y
        warpEntry.z = m0.pos.z
        warpEntry.yaw = m0.faceAngle.y
        warpEntry.action = m0.action
        warpEntry.actionArg = m0.actionArg
        warpEntry.level = np0.currLevelNum
        warpEntry.area = np0.currAreaIndex
        warpEntry.active = true
    end
end

local function omm_mario_update_death(m)
    if m.playerIndex ~= 0 then return end
    omm_mario_check_dead()
    omm_mario_check_warp()
    omm_mario_update_lost_coins()
end

local function omm_mario_on_hazard_surface(m, hazardType)
    if hazardType ~= HAZARD_TYPE_QUICKSAND then return end
    if not omm_is_odyssey_moveset(m) then return end

    -- Walk on quicksand with the Metal cap
    if (m.flags & MARIO_METAL_CAP) ~= 0 then
        m.quicksandDepth = 0
        return false
    end

    -- Take 3 points of damage instead of dying instantly to instant quicksands
    if (m.action & ACT_FLAG_RIDING_SHELL) == 0 and m.floor and (m.floor.type == SURFACE_INSTANT_QUICKSAND or m.floor.type == SURFACE_INSTANT_MOVING_QUICKSAND) then
        if m.invincTimer < 1 then
            m.hurtCounter = m.hurtCounter + 12
            if (m.health - (m.hurtCounter - m.healCounter) * 0x40) <= 0xFF then
                m.health = 0xFF
                return
            else
                play_character_sound(m, CHAR_SOUND_ATTACKED)
                if m.playerIndex == 0 then set_camera_shake_from_hit(SHAKE_FALL_DAMAGE) end
                m.invincTimer = 30
            end
        end
        return false
    end
end

omm_hook_event(HOOK_MARIO_UPDATE, omm_mario_update_death)
omm_hook_event(HOOK_ON_DEATH, omm_mario_on_death)
omm_hook_event(HOOK_ON_WARP, omm_mario_on_warp)
omm_hook_event(HOOK_ALLOW_HAZARD_SURFACE, omm_mario_on_hazard_surface)
omm_hook_event(HOOK_BEFORE_MARIO_UPDATE, omm_mario_update_death_exit)
omm_hook_event(HOOK_ON_PAUSE_EXIT, omm_mario_enable_death_exit)
