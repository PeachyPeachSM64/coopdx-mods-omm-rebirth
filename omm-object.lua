-- Local variables for globally defined variables and functions --
local math_min, math_max, vec3f_rotate_zxy =
      math.min, math.max, vec3f_rotate_zxy
local get_id_from_behavior = get_id_from_behavior
local obj_has_behavior_id = obj_has_behavior_id
local obj_spawn_loot_yellow_coins = obj_spawn_loot_yellow_coins
local obj_mark_for_deletion = obj_mark_for_deletion
local play_sound = play_sound
local set_camera_shake_from_point = set_camera_shake_from_point
local spawn_sync_object = spawn_sync_object
local spawn_non_sync_object = spawn_non_sync_object
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]
local mCamToObj = m0.marioObj.header.gfx.cameraToObject

local sObjStarBehaviors = {
    [id_bhvStar] = true,
    [id_bhvStarSpawnCoordinates] = true,
    [id_bhvSpawnedStar] = true,
    [id_bhvSpawnedStarNoLevelExit] = true,
}

local sObjNotStarBehaviors = {
    [id_bhvBowserKey] = true,
    [id_bhvGrandStar] = true,
}

local sObjBreakableBehaviors = {
    [id_bhvBreakableBox] = true,
    [id_bhvBreakableBoxSmall] = true,
    [id_bhvHiddenObject] = true,
    [id_bhvJumpingBox] = true,
}

local function obj_has_behavior_in_list(obj, list)
    for id, _ in pairs(list) do -- done this way to account for overridden behaviors
        if obj_has_behavior_id(obj, id) == 1 then
            return true
        end
    end
    return false
end

local function is_behavior_in_list(bhvId, list)
    local bhv = get_behavior_from_id(bhvId)
    for id, _ in pairs(list) do -- done this way to account for overridden behaviors
        if bhv == get_behavior_from_id(id) then
            return true
        end
    end
    return false
end

------------------
-- Object types --
------------------

local bhvMario = get_behavior_from_id(id_bhvMario)
function obj_is_mario(obj)
    if obj == m0.marioObj then return false end
    if obj.behavior ~= bhvMario then return false end
    if (obj.header.gfx.node.flags & GRAPH_RENDER_ACTIVE) == 0 then return false end
    if (obj.header.gfx.node.flags & GRAPH_RENDER_INVISIBLE) ~= 0 then return false end
    if obj.oBehParams < 1 or obj.oBehParams > MAX_PLAYERS then return false end
    if gMarioStates[obj.oBehParams - 1].action == ACT_BUBBLED then return true end
    if obj.oIntangibleTimer ~= 0 then return false end
    if obj.oInteractStatus ~= 0 then return false end
    return true
end

function bhv_is_star(bhvId)
    return is_behavior_in_list(bhvId, sObjStarBehaviors)
end

function obj_is_star(obj)
    return obj_has_behavior_in_list(obj, sObjStarBehaviors) or (obj.oInteractType & INTERACT_STAR_OR_KEY) ~= 0
end

function obj_is_treasure_chest(obj)
    return obj_has_behavior_id(obj, id_bhvTreasureChestBottom) == 1 and obj.oAction == 0
end

function obj_is_breakable(obj)
    return obj_has_behavior_in_list(obj, sObjBreakableBehaviors)
end

function obj_is_npc(obj)
    return (obj.oInteractType & (INTERACT_TEXT)) ~= 0
end

function obj_is_water_diamond(obj)
    return obj_has_behavior_id(obj, id_bhvWaterLevelDiamond) ~= 0 and obj.oAction == WATER_LEVEL_DIAMOND_ACT_IDLE
end

function obj_is_mop(obj)
    local bhvId = get_id_from_behavior(obj.behavior)
    return bhvId == bhvSpring_MOP or
           bhvId == bhvFlipBlock_MOP or
           bhvId == bhvNoteblock_MOP or
           bhvId == bhvSandBlock_MOP or
           bhvId == bhvFlipswap_Platform_MOP or
           bhvId == bhvCheckpoint_Flag_MOP or
           bhvId == bhvGreen_Switchboard_MOP or
           bhvId == bhvShrink_Platform_MOP or
           bhvId == bhvFlipswitch_Panel_MOP or
           bhvId == bhvFlipswitch_Panel_StarSpawn_MOP or
           bhvId == bhvSwitchblock_MOP or
           bhvId == bhvSwitchblock_Switch_MOP or
           bhvId == bhvMoving_Rotating_Block_MOP or
           bhvId == bhvEmitter_MOP or
           bhvId == bhvPSwitch_MOP or
           bhvId == bhvShell_1_MOP or
           bhvId == bhvShell_2_MOP or
           bhvId == bhvJukebox_MOP or
           bhvId == bhvBlargg or
           bhvId == bhvFriendlyBlargg
end

---------------------
-- Object spawners --
---------------------

function obj_play_sound(o, soundBits)
    if soundBits ~= 0 then
        if o ~= nil then
            play_sound(soundBits, o.header.gfx.cameraToObject)
        else
            play_sound(soundBits, mCamToObj)
        end
    end
end

local id_bhvMistParticles = hook_behavior(nil, OBJ_LIST_UNIMPORTANT, false, function(o) spawn_mist_particles() end, function(o) obj_mark_for_deletion(o) end, "bhvMistParticles")
function obj_spawn_white_puff(obj, soundBits)
    spawn_non_sync_object(id_bhvMistParticles, E_MODEL_NONE, obj.oPosX, obj.oPosY, obj.oPosZ, nil)
    obj_play_sound(obj, soundBits)
end

local function obj_spawn_coins(obj, coins)
    obj.oNumLootCoins = coins
    if obj.oNumLootCoins < 0 then
        spawn_sync_object(id_bhvMrIBlueCoin, E_MODEL_BLUE_COIN, obj.oPosX, obj.oPosY, obj.oPosZ, nil)
    else
        obj_spawn_loot_yellow_coins(obj, obj.oNumLootCoins, 20)
    end
end

-- Make wooden posts spawn coins if fully pounded
local function bhv_wooden_post__spawn_coins_if_pounded(o)
    if o.oNumLootCoins >= 5 and o.oWoodenPostOffsetY <= -190 then
        o.oPosY = o.oHomeY
        obj_spawn_coins(o, o.oNumLootCoins)
        set_object_respawn_info_bits(o, 1)
        o.oNumLootCoins = 0
        o.oPosY = o.oHomeY + o.oWoodenPostOffsetY
    end
end

omm_hook_behavior(id_bhvWoodenPost, false, nil, bhv_wooden_post__spawn_coins_if_pounded)

-----------------------
-- Object destroyers --
-----------------------

local function obj_destroy_white_puff(obj, coins, sfx)
    obj_spawn_coins(obj, coins)
    obj_spawn_white_puff(obj, sfx)
    obj_mark_for_deletion(obj)
    return true
end

local id_bhvTriangleBreakParticles = hook_behavior(nil, OBJ_LIST_UNIMPORTANT, false, function(o) spawn_triangle_break_particles(20, 138, 0.7, 3) end, function(o) obj_mark_for_deletion(o) end, "bhvTriangleBreakParticles")
local function obj_destroy_break_particles(obj, coins, sfx)
    obj_spawn_coins(obj, coins)
    obj_spawn_white_puff(obj, sfx)
    spawn_non_sync_object(id_bhvTriangleBreakParticles, E_MODEL_NONE, obj.oPosX, obj.oPosY, obj.oPosZ, nil)
    obj_mark_for_deletion(obj)
    return true
end

local function obj_destroy_explosion(obj, coins)
    obj_spawn_coins(obj, coins)
    set_camera_shake_from_point(SHAKE_POS_SMALL, obj.oPosX, obj.oPosY, obj.oPosZ)
    obj_spawn_white_puff(obj, 0)
    spawn_non_sync_object(id_bhvExplosion, E_MODEL_EXPLOSION, obj.oPosX, obj.oPosY, obj.oPosZ, function(o) o.oGraphYOffset = o.oGraphYOffset + 100 end)
    obj_mark_for_deletion(obj)
    return true
end

local id_bhvSpawnDefaultStar = hook_behavior(nil, OBJ_LIST_LEVEL, false, function(o) spawn_default_star(o.oHomeX, o.oHomeY, o.oHomeZ) end, function(o) obj_mark_for_deletion(o) end, "bhvSpawnDefaultStar")
local function obj_destroy_spawn_star(obj, pos, sfx)
    obj_spawn_white_puff(obj, sfx)
    spawn_non_sync_object(id_bhvSpawnDefaultStar, E_MODEL_NONE, obj.oPosX, obj.oPosY + 100, obj.oPosZ, function(o)
        o.oHomeX = pos.x
        o.oHomeY = pos.y
        o.oHomeZ = pos.z
        o.oBehParams = obj.oBehParams
    end)
    obj_mark_for_deletion(obj)
    return true
end

local function obj_destroy_king_whomp(obj)
    play_sound(SOUND_OBJ2_WHOMP_SOUND_SHORT, obj.header.gfx.cameraToObject)
    play_sound(SOUND_OBJ_KING_WHOMP_DEATH, obj.header.gfx.cameraToObject)
    obj.oHealth = 0
    obj.oAction = 8
    return true
end

local function obj_destroy_eyerock_hand(obj)
    if obj.parentObj ~= nil and obj.parentObj.oAction >= EYEROK_BOSS_ACT_FIGHT then
        obj.parentObj.oEyerokBossNumHands = obj.parentObj.oEyerokBossNumHands - 1
        set_camera_shake_from_point(SHAKE_POS_SMALL, obj.oPosX, obj.oPosY, obj.oPosZ)
        obj_destroy_break_particles(obj, 0, SOUND_OBJ2_EYEROK_SOUND_SHORT)
    end
    return true
end

local function obj_destroy_piranha_plant(obj)
    play_sound(SOUND_OBJ2_PIRANHA_PLANT_DYING, obj.header.gfx.cameraToObject)
    for i = 1, 20 do
        spawn_non_sync_object(id_bhvPurpleParticle, E_MODEL_PURPLE_MARBLE, obj.oPosX, obj.oPosY, obj.oPosZ, nil)
    end
    obj.oAction = 5
    return true
end

local function obj_destroy_water_bomb(obj)
    play_sound(SOUND_OBJ_DIVING_IN_WATER, obj.header.gfx.cameraToObject)
    obj.oAction = WATER_BOMB_ACT_EXPLODE
    return true
end

local function obj_destroy_bullet_bill(obj)
    obj_spawn_white_puff(obj, SOUND_OBJ_DEFAULT_DEATH)
    obj.oAction = 0
    return true
end

local sOmmObjDestroyTable = {
    [id_bhvWaterBomb]             = function(obj) return obj_destroy_water_bomb(obj) end,
    [id_bhvBowlingBall]           = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvPitBowlingBall]        = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvFreeBowlingBall]       = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvMadPiano]              = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_MAD_PIANO_CHOMPING) end,
    [id_bhvMrBlizzard]            = function(obj) return obj_destroy_white_puff(obj, 3, SOUND_OBJ_DEFAULT_DEATH) end,
    [id_bhvBulletBill]            = function(obj) return obj_destroy_bullet_bill(obj) end,
    [id_bhvHauntedChair]          = function(obj) return obj_destroy_white_puff(obj, 0, SOUND_OBJ_DEFAULT_DEATH) end,
    [id_bhvJrbSlidingBox]         = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvSpiny]                 = function(obj) return obj_destroy_white_puff(obj, 0, SOUND_OBJ_DEFAULT_DEATH) end,
    [id_bhvSmallWhomp]            = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_THWOMP) end,
    [id_bhvWhompKingBoss]         = function(obj) return obj_destroy_king_whomp(obj) end,
    [id_bhvThwomp]                = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_THWOMP) end,
    [id_bhvThwomp2]               = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_THWOMP) end,
    [id_bhvWfBreakableWallLeft]   = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvWfBreakableWallRight]  = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvLllVolcanoFallingTrap] = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvToxBox]                = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_THWOMP) end,
    [id_bhvGrindel]               = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_THWOMP) end,
    [id_bhvHorizontalGrindel]     = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_THWOMP) end,
    [id_bhvSpindel]               = function(obj) return obj_destroy_break_particles(obj, 5, SOUND_OBJ_THWOMP) end,
    [id_bhvEyerokHand]            = function(obj) return obj_destroy_eyerock_hand(obj) end,
    [id_bhvBigBoulder]            = function(obj) return obj_destroy_break_particles(obj, 0, SOUND_GENERAL_WALL_EXPLOSION) end,
    [id_bhvPiranhaPlant]          = function(obj) return obj_destroy_piranha_plant(obj) end,
    [id_bhvMrI]                   = function(obj)
        if obj.oBehParams2ndByte ~= 0 then
            return obj_destroy_spawn_star(obj, gLevelValues.starPositions.MrIStarPos, SOUND_OBJ_MRI_DEATH)
        end
        return obj_destroy_white_puff(obj, -1, SOUND_OBJ_MRI_DEATH)
    end,
}

function obj_destroy(obj)
    local bhvId = get_id_from_behavior(obj.behavior)
    if sOmmObjDestroyTable[bhvId] ~= nil then
        return sOmmObjDestroyTable[bhvId](obj)
    end
    return false
end

------------------
-- Object fixes --
------------------

-- Fix the water ring hitbox
omm_hook_behavior(id_bhvMantaRayWaterRing, false, nil, function(o)
    local dest = vec3f_rotate_zxy(gVec3fY(), {
        x = o.oFaceAnglePitch,
        y = o.oFaceAngleYaw,
        z = o.oFaceAngleRoll
    })
    o.oWaterRingNormalX = dest.x
    o.oWaterRingNormalY = dest.y
    o.oWaterRingNormalZ = dest.z
end)

-- Always spawn Mips past 120 stars
omm_hook_behavior(id_bhvMips, false, function(o)
    if m0.numStars >= 120 and level_is_vanilla_level(np0.currLevelNum) then
        o.activeFlags = ACTIVE_FLAG_ACTIVE
        o.oBehParams2ndByte = 1
        o.oMipsForwardVelocity = 50
        o.oInteractionSubtype = INT_SUBTYPE_HOLDABLE_NPC
        o.oGravity = 15
        o.oFriction = 0.89
        o.oBuoyancy = 1.2
        o.oMipsStarStatus = MIPS_STAR_STATUS_HAVENT_SPAWNED_STAR
        cur_obj_init_animation(0)
    end
end)

-- Always spawn and make Bowser's sub tangible during Non-Stop mode
omm_hook_behavior(id_bhvBowsersSub, true, function(o)
    o.oFlags = OBJ_FLAG_ACTIVE_FROM_AFAR | OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.oDrawingDistance = 20000
    o.oCollisionDistance = 20000
    o.collisionData = gGlobalObjectCollisionData.ddd_seg7_collision_submarine
end, function()
    load_object_collision_model()
    if omm_data_get_setting_stars(m0) == OMM_SETTING_STARS_CLASSIC or gOmmDisableFeatures.trueNonStop then
        bhv_bowsers_sub_loop()
    end
end)

-- Reduce moving yellow coin RNG
omm_hook_behavior(id_bhvMovingYellowCoin, false, function(o)
    o.oForwardVel = o.oForwardVel / 2
end)

-- Make sure spawned stars don't go inside ceilings or below floors and make them grabbable earlier (xalo-style)
omm_hook_behavior(id_bhvSpawnedStarNoLevelExit, false, nil, function(o)

    -- Make sure spawned stars don't go inside ceilings or below floors
    if o.oVelY > 0 then
        local ceilHeight = find_ceil_height(o.oPosX, o.oPosY - 100, o.oPosZ)
        o.oPosY = math_min(o.oPosY, ceilHeight - 60)
    elseif o.oVelY < 0 then
        local floorHeight = find_floor_height(o.oPosX, o.oPosY, o.oPosZ)
        o.oPosY = math_max(o.oPosY, floorHeight + 60)
        o.oHomeY = math_max(o.oHomeY, floorHeight + 60) + 0.01
    elseif o.oAction < 2 and o.oTimer > 60 then -- fail-safe (shouldn't happen)
        o.oVelY = 0
        o.oGravity = 0
        o.oAction = 2
    end

    -- Don't play the star spawn jingle if the cutscene doesn't play
    if o.oAction == 0 and o.oVelY < 0 and o.oPosY < o.oHomeY and get_cutscene_focus() ~= o then
        o.oAction = 1
        o.oForwardVel = 0
        o.oVelY = 20
        o.oGravity = -1
    end

    -- Grab star earlier
    if o.oAction == 2 then
        m0.freeze = 0
        clear_time_stop_flags(TIME_STOP_ENABLED | TIME_STOP_MARIO_AND_DOORS)
        o.activeFlags = o.activeFlags & ~ACTIVE_FLAG_INITIATED_TIME_STOP
        o.oAction = 3
    end
end)

-- Make the SSL pillar touch detector hitboxes bigger
omm_hook_behavior(id_bhvPyramidPillarTouchDetector, false, function(o)
    o.hitboxHeight = 200
    o.hitboxRadius = 100
end)

-- Chain chomp cutscene skip
omm_hook_event(HOOK_BEFORE_SET_MARIO_ACTION, function (m, action)
    if action == ACT_READING_NPC_DIALOG and m.playerIndex == 0 and m.usedObj then
        local o = m.usedObj
        if (get_id_from_behavior(o.behavior) == id_bhvChainChomp and o.oAction == CHAIN_CHOMP_ACT_MOVE and
            o.oChainChompReleaseStatus == CHAIN_CHOMP_RELEASED_TRIGGER_CUTSCENE and
            o.oMoveFlags & OBJ_MOVE_MASK_ON_GROUND ~= 0) then
            o.oForwardVel = 0
            o.oGravity = -4
            o.oChainChompReleaseStatus = CHAIN_CHOMP_RELEASED_LUNGE_AROUND
            o.oTimer = 0
            m.usedObj = nil
            return 1
        end
    end
end)

-- Update Blue coin numbers
omm_hook_behavior(id_bhvBlueCoinNumber, true, function (o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    obj_set_billboard(o)
end, function (o)
    bhv_blue_coin_number_loop()
    if o.activeFlags ~= ACTIVE_FLAG_DEACTIVATED then
        for i = 0, MAX_PLAYERS - 1 do
            local m = gMarioStates[i]
            if m.marioObj.platform == o.oHiddenBlueCoinSwitch then
                local mPos = m.pos
                obj_set_pos(o, mPos.x, mPos.y + 200, mPos.z)
                obj_scale(o, 0.8)
                break
            end
        end
    end
end)

-- Star heal
omm_hook_event(HOOK_ALLOW_INTERACT, function (m, _, interactType)
    if interactType == INTERACT_STAR_OR_KEY then
        if omm_is_odyssey_moveset(m) then
            omm_set_level_values({ starHeal = 1 })
        else
            omm_unset_level_values({ "starHeal" })
        end
    end
end)

-- Mushroom 1-up heal
omm_hook_event(HOOK_UPDATE, function ()
    if omm_is_odyssey_moveset(m0) then
        omm_set_level_values({ mushroom1UpHeal = 1 })
    else
        omm_unset_level_values({ "mushroom1UpHeal" })
    end
end)
