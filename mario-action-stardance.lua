-- Local variables for globally defined variables and functions --
local math_min, math_abs, coss, sins, vec3f_copy, if_then_else, clamp =
      math.min, math.abs, coss, sins, vec3f_copy, if_then_else, clamp
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]

local sOmmStarDanceAnimFrames = {
    [OMM_SETTING_ANIMS_OFF] = {
        [0]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [1]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [2]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [3]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0080, offset = 0 },
        [4]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0100, offset = 0 },
        [5]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0200, offset = 0 },
        [6]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0400, offset = 0 },
        [7]  = { anim = CHAR_ANIM_TRIPLE_JUMP_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0800, offset = 0 },
        [8]  = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_FISTS, yaw = 0x1000, offset = 0 },
        [9]  = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_FISTS, yaw = 0x2000, offset = 0 },
        [10] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_FISTS, yaw = 0x4000, offset = 0 },
        [11] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_FISTS, yaw = 0x6000, offset = 0 },
        [12] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0x8000, offset = 0 },
        [13] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0xA000, offset = 0 },
        [14] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0xC000, offset = 0 },
        [15] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0xE000, offset = 0 },
        [16] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [17] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0x2000, offset = 0 },
        [18] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0x4000, offset = 0 },
        [19] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0x6000, offset = 0 },
        [20] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0x8000, offset = 0 },
        [21] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0xA000, offset = 0 },
        [22] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0xC000, offset = 0 },
        [23] = { anim = CHAR_ANIM_TWIRL, hands = MARIO_HAND_OPEN, yaw = 0xE000, offset = 0 },
        [24] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0xF000, offset = 0 },
        [25] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0xF800, offset = 0 },
        [26] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0xFC00, offset = 0 },
        [27] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0xFE00, offset = 0 },
        [28] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0xFF00, offset = 0 },
        [29] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [30] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [31] = { anim = CHAR_ANIM_TWIRL_LAND, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [32] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 16 },
        [33] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 24 },
        [34] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 28 },
        [35] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 30 },
        [36] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 31 },
        [37] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [38] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [39] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [40] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [41] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [42] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [43] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [44] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [45] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [46] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [47] = { anim = CHAR_ANIM_SINGLE_JUMP, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
    },
    [OMM_SETTING_ANIMS_ON] = {
        [0]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [1]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [2]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [3]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0080, offset = 0 },
        [4]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [5]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [6]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [7]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [8]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [9]  = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [10] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [11] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [12] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [13] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [14] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [15] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [16] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [17] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [18] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [19] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [20] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [21] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [22] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [23] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [24] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [25] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_OPEN, yaw = 0x0000, offset = 0 },
        [26] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [27] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [28] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [29] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [30] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [31] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [32] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [33] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [34] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [35] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [36] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [37] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 0 },
        [38] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 8 },
        [39] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_FISTS, yaw = 0x0000, offset = 16 },
        [40] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 22 },
        [41] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 26 },
        [42] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 29 },
        [43] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 31 },
        [44] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [45] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [46] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
        [47] = { anim = MARIO_ANIM_OMM_STARDANCE, hands = MARIO_HAND_PEACE_SIGN, yaw = 0x0000, offset = 32 },
    },
}

----------------------
-- Celebration star --
----------------------

local function bhv_omm_celebration_star_init(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
end

local function bhv_omm_celebration_star_loop(o)
    local m = gMarioStates[o.oBehParams]
    local t = m.actionTimer - 1
    if m.action ~= ACT_OMM_STAR_DANCE then
        obj_mark_for_deletion(o)
        return
    end

    -- Orbits around Mario
    if t <= 24 then
        local sparkle = spawn_non_sync_object(id_bhvCelebrationStarSparkle, E_MODEL_SPARKLES, o.oPosX, o.oPosY, o.oPosZ, nil)
        obj_scale(sparkle, o.header.gfx.scale.x)
        local r = t / 24
        local r2 = r * r
        local da = r2 * 3 * 0x10000
        local dx = o.oParentRelativePosX * (1 - r2)
        local dy = o.oParentRelativePosY * r
        local dz = o.oParentRelativePosZ * (1 - r2)
        o.oPosX = o.oHomeX + dx * sins(m.faceAngle.y - da)
        o.oPosY = o.oHomeY + dy
        o.oPosZ = o.oHomeZ + dz * coss(m.faceAngle.y - da)
        o.oFaceAngleYaw = m.faceAngle.y + t * 0x3000
        obj_scale(o, 0.5 + 0.5 * r)
        return
    end

    -- Slows down
    if t < 32 then
        o.oFaceAngleYaw = o.oFaceAngleYaw + (0x8000 >> (t - 24))
        return
    end

    -- Disappears
    if t < 36 then
        o.oFaceAngleYaw = m.faceAngle.y
        obj_scale(o, 1 - (t - 31) / 4)
        return
    end

    -- Grows up to 1.25x and moves up
    if t < 40 then
        obj_scale(o, 1.25 * (t - 35) / 4)
        o.oPosY = o.oHomeY + o.oParentRelativePosY + omm_data_get_mario(m).gfxOffset.y
        return
    end

    -- Goes back to 1x
    if t < 44 then
        obj_scale(o, 1 + 0.25 * (1 - (t - 40) / 4))
        return
    end

    -- Wait for Mario to exit the star dance action
    obj_scale(o, 1)
end

id_bhvOmmStarCelebration = hook_behavior(nil, OBJ_LIST_LEVEL, false, bhv_omm_celebration_star_init, bhv_omm_celebration_star_loop, "bhvOmmStarCelebration")

function omm_star_dance_spawn_celebration_star(m, dx, dy, dz)
    local star = spawn_non_sync_object(id_bhvOmmStarCelebration, E_MODEL_STAR, m.pos.x, m.pos.y, m.pos.z, nil)
    star.oBehParams = m.playerIndex
    star.oHomeX = m.pos.x
    star.oHomeY = m.pos.y
    star.oHomeZ = m.pos.z
    star.oParentRelativePosX = dx + 80
    star.oParentRelativePosY = dy + 80
    star.oParentRelativePosZ = dz + 80
    star.oFaceAnglePitch = 0
    star.oFaceAngleRoll = 0
    obj_scale(star, 0)
end

------------
-- Update --
------------

function omm_star_dance_update(m)
    local g = omm_data_get_mario(m)
    local marioGfx = m.marioObj.header.gfx

    -- Init star dance
    if m.actionTimer == 0 then
        m.faceAngle.y = m.area.camera.yaw
        marioGfx.angle.x = 0
        marioGfx.angle.y = m.area.camera.yaw
        marioGfx.angle.x = 0
        disable_background_sound()
        play_course_clear()
        local dx =  60 * marioGfx.scale.x
        local dy = 160 * marioGfx.scale.y
        local dz =  60 * marioGfx.scale.z
        omm_star_dance_spawn_celebration_star(m, dx, dy, dz)

    -- Display the text box "You got a star"
    elseif m.actionTimer == 39 then
        if m.playerIndex == 0 then
            local g = omm_data_get_mario(m)
            gGlobalSyncTable.ommStarDance = (
                ((np0.globalIndex      & 0x00FF) << 24) |
                ((g.starDanceStar      & 0x00FF) << 16) |
                ((g.starDanceStarBhvId & 0xFFFF) <<  0)
            )
            g.starDanceTimer = 120
        end

    -- Here we go!
    elseif m.actionTimer == 40 then
        play_character_sound(m, CHAR_SOUND_HERE_WE_GO)
        if m.playerIndex == 0 then
            set_camera_shake_from_hit(SHAKE_GROUND_POUND)
        end

    -- Resume action
    elseif m.actionTimer == 80 then
        enable_background_sound()
        return true
    end

    -- Fix the camera during the animation
    if m.playerIndex == 0 then
        omm_mario_lock_camera(m, true)
    end

    -- Animation
    local anim = sOmmStarDanceAnimFrames[omm_data_get_setting_anims(m)][clamp(m.actionTimer, 0, 47)]
    set_character_animation(m, anim.anim)
    vec3f_copy(marioGfx.pos, m.pos)
    g.gfxOffset.x = 0
    g.gfxOffset.y = anim.offset
    g.gfxOffset.z = 0
    g.gfxOffset.active = true
    marioGfx.angle.y = m.faceAngle.y - anim.yaw
    m.marioBodyState.handState = anim.hands
    m.actionTimer = m.actionTimer + 1
    return false
end

------------
-- Render --
------------

local function omm_star_dance_render_text(text, y0, font, t, shadow)
    djui_hud_set_resolution(RESOLUTION_N64)
    djui_hud_set_font(font)
    local s = if_then_else(font == FONT_NORMAL, 0.45, 1)
    local x = (djui_hud_get_screen_width() - djui_hud_measure_text(text) * s) / 2
    local y = djui_hud_get_screen_height() - y0
    if shadow then
        djui_hud_set_color(0, 0, 0, 255 * t)
        djui_hud_print_text(text, x + 1, y + 1, s)
    end
    djui_hud_set_color(255, 255, 255, 255 * t)
    djui_hud_print_text(text, x, y, s)
end

function omm_star_dance_render()
    local g0 = omm_data_get_mario(m0)
    if g0.starDanceTimer > 0 then
        djui_hud_set_resolution(RESOLUTION_N64)
        local t = if_then_else(g0.starDanceTimer > 115, (120 - g0.starDanceTimer) / 4, math_min(1, g0.starDanceTimer / 15))
        local d = if_then_else(g0.starDanceTimer > 115, 2 * (2 - math_abs(g0.starDanceTimer - 118)), 0)
        local w = 200
        local h = 64
        local x = (djui_hud_get_screen_width() - w) / 2
        local y = djui_hud_get_screen_height() - (32 + h)
        for i = 0, 63 do
            djui_hud_set_color(0, 0, 0, 128 * t * (i / 63))
            djui_hud_render_rect(x, y + i, w, 1)
        end
        omm_star_dance_render_text("YOU GOT A STAR", 94 + d, FONT_HUD, t, false)
        omm_star_dance_render_text(get_level_name_ascii(g0.starDanceCourse, g0.starDanceLevel, g0.starDanceArea, 1), 70 + d, FONT_NORMAL, t, true)
        omm_star_dance_render_text(omm_get_star_name(g0.starDanceCourse, g0.starDanceStar, g0.starDanceStarBhvId, 1), 52 + d, FONT_NORMAL, t, true)
        g0.starDanceTimer = g0.starDanceTimer - 1
    end
end

------------
-- Pop-up --
------------

function omm_star_dance_display_popup(globalIndex, starNum, starBhvId)
    local i = network_local_index_from_global(globalIndex)
    local np = gNetworkPlayers[i]
    if np.localIndex ~= 0 then
        djui_popup_create(
            network_get_player_text_color_string(i) .. np.name .. "\\#ffffff\\ got a \\#ffff00\\Star\\#ffffff\\!\n" ..
            "\\#ffffff\\" .. get_level_name_ascii(np.currCourseNum, np.currLevelNum, np.currAreaIndex, -1) .. "\n" ..
            "\\#ffffff\\" .. omm_get_star_name(np.currCourseNum, starNum, starBhvId, -1), 3
        )
    end
end

function omm_star_dance_on_sync_table_change(_, oldValue, newValue)
    if gOmmIsNetworkLoaded and oldValue ~= 0 and newValue ~= 0 and oldValue ~= newValue then
        local globalIndex = ((newValue >> 24) & 0x00FF)
        local starNum     = ((newValue >> 16) & 0x00FF)
        local starBhvId   = ((newValue >>  0) & 0xFFFF)
        omm_star_dance_display_popup(globalIndex, starNum, starBhvId)
    end
end

omm_hook_event(HOOK_ON_HUD_RENDER_BEHIND, omm_star_dance_render)
hook_on_sync_table_change(gGlobalSyncTable, "ommStarDance", 0, omm_star_dance_on_sync_table_change)
