-- Local variables for globally defined variables and functions --
local vec3f_copy, b2n, if_then_else =
      vec3f_copy, b2n, if_then_else
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]

----------
-- Init --
----------

function omm_act_star_dance_init(m)
    if m.playerIndex == 0 then
        local g = omm_data_get_mario(m0)
        local o = m0.interactObj
        if (o.oInteractType & INTERACT_STAR_OR_KEY) ~= 0 then
            if (np0.currLevelNum ~= LEVEL_BOWSER_1 and
                np0.currLevelNum ~= LEVEL_BOWSER_2 and
                np0.currLevelNum ~= LEVEL_BOWSER_3 and
                obj_has_behavior_id(o, id_bhvBowserKey) == 0 and
                (o.oInteractionSubtype & INT_SUBTYPE_GRAND_STAR) == 0)
            then
                g.starDanceCourse = np0.currCourseNum
                g.starDanceLevel = np0.currLevelNum
                g.starDanceArea = np0.currAreaIndex
                g.starDanceStar = (o.oBehParams >> 24) + 1
                g.starDanceStarBhvId = get_id_from_behavior(o.behavior)
            else
                g.starDanceStar = 0
            end
        end
        local underwater = (m0.prevAction & ACT_FLAG_METAL_WATER) ~= 0 or (m0.prevAction & ACT_GROUP_MASK) == ACT_GROUP_SUBMERGED
        if omm_action_condition(m0, (
                not gOmmDisableFeatures.odysseyStarDance and
                g.starDanceStar ~= 0 and
                omm_data_get_setting_stars(m0) == OMM_SETTING_STARS_ODYSSEY
            ), ACT_OMM_STAR_DANCE, b2n[underwater]
        ) then return end
    end
end

function omm_act_reading_automatic_dialog_init(m)
    if omm_data_get_setting_stars(m) ~= OMM_SETTING_STARS_CLASSIC then
        local dialogId = ((m.actionArg >> 16) ~= 0) and (m.actionArg >> 16) or (m.actionArg & 0xFFFF)
        if dialogId < DIALOG_022 or dialogId > DIALOG_029 then m.actionState = 24 end
    end
end

local sOmmLevelInitTextActions = {
    [ACT_FLYING] = 1,
    [ACT_SPAWN_SPIN_AIRBORNE] = 1,
    [ACT_SPAWN_SPIN_LANDING] = 1,
    [ACT_SPAWN_NO_SPIN_LANDING] = 1,
}
omm_hook_event(HOOK_ON_DIALOG, function (dialogId)
    if omm_data_get_setting_stars(m0) ~= OMM_SETTING_STARS_CLASSIC and sOmmLevelInitTextActions[m0.action] then
        return false
    end
end)

if not handle_special_dialog_text then
    function handle_special_dialog_text(dialogID)
        local dialogBossStart = {
            [DIALOG_017] = true,
            [DIALOG_114] = true,
            [DIALOG_128] = true,
            [DIALOG_117] = true,
            [DIALOG_150] = true,
        }

        local dialogRaceSound = {
            [DIALOG_005] = true,
            [DIALOG_009] = true,
            [DIALOG_055] = true,
            [DIALOG_164] = true,
        }

        local dialogStarSound = {
            [DIALOG_010] = true,
            [DIALOG_011] = true,
            [DIALOG_012] = true,
            [DIALOG_013] = true,
            [DIALOG_014] = true,
        }

        local dialogBossStop = {
            [DIALOG_017] = true,
            [DIALOG_115] = true,
            [DIALOG_116] = true,
            [DIALOG_118] = true,
            [DIALOG_152] = true,
        }

        if dialogBossStart[dialogID] then
            seq_player_unlower_volume(SEQ_PLAYER_LEVEL, 60)
            play_music(SEQ_PLAYER_LEVEL, SEQUENCE_ARGS(4, SEQ_EVENT_BOSS), 0)
            return
        end

        if dialogRaceSound[dialogID] then
            play_race_fanfare()
            return
        end

        if dialogStarSound[dialogID] then
            play_sound(SOUND_MENU_STAR_SOUND, gGlobalSoundSource)
            return
        end

        if dialogBossStop[dialogID] then
            seq_player_fade_out(SEQ_PLAYER_LEVEL, 1)
            return
        end
    end
end

-- Close dialog box if pressed B (set_dialog_box_state is only available in modern coop versions)
if set_dialog_box_state then
    omm_hook_event(HOOK_ON_HUD_RENDER_BEHIND, function ()
        local state = get_dialog_box_state()
        if not is_game_paused() and (state == 1 or state == 2) and m0.controller.buttonPressed & B_BUTTON ~= 0 then
            handle_special_dialog_text(get_dialog_id())
            set_dialog_box_state(3)
            m0.controller.buttonPressed = m0.controller.buttonPressed & ~B_BUTTON -- Remove the input to not scroll
        end
    end)
end

------------
-- Cancel --
------------

function omm_act_shocked_cancel(m)
    if m.actionArg == 0 then
        m.actionState = m.actionState + 1
        if omm_action_condition(m, m.actionState > 45, ACT_FREEFALL, 0) then return end
    end
end

------------
-- Update --
------------

function omm_act_star_dance(m)
    if omm_star_dance_update(m) then
        local g = omm_data_get_mario(m)

        -- WF Tower transition
        if level_is_vanilla_level(LEVEL_WF) and gNetworkPlayers[m.playerIndex].currCourseNum == COURSE_WF and g.starDanceStar == 1 then
            omm_mario_set_action(m, ACT_OMM_TRANSITION_WF_TOWER, 0, 0)
            return 1
        end

        mario_set_forward_vel(m, 0)
        omm_mario_set_action(m, if_then_else(m.actionArg == 1, ACT_WATER_IDLE, ACT_FREEFALL), 0, 0)
        return 1
    end
    return 0
end

function omm_act_transition_wf_tower(m)
    if m.actionTimer == 15 and m.playerIndex == 0 then
        play_transition(WARP_TRANSITION_FADE_INTO_COLOR, 30, 0xFF, 0xFF, 0xFF)
    elseif m.actionTimer == 45 and m.playerIndex == 0 then
        play_sound(SOUND_MENU_STAR_SOUND, m.marioObj.header.gfx.cameraToObject)
        local whompKingBoss = obj_get_first_with_behavior_id(id_bhvWhompKingBoss)
        if whompKingBoss then
            stop_background_music(SEQ_EVENT_BOSS)
            obj_mark_for_deletion(whompKingBoss)
        end
    elseif m.actionTimer == 75 then
        m.pos.x = 840
        m.pos.y = 3584
        m.pos.z = 1230
        m.intendedYaw = 0xA000
        m.faceAngle.y = 0xA000
        m.marioObj.oFaceAngleYaw = 0xA000
        m.marioObj.header.gfx.angle.y = 0xA000
        mario_set_forward_vel(m, 0)
        omm_mario_set_action(m, ACT_FREEFALL, 0, 0xFFFF)
        if m.playerIndex == 0 then play_transition(WARP_TRANSITION_FADE_FROM_COLOR, 30, 0xFF, 0xFF, 0xFF) end
        return 1
    end
    m.actionTimer = m.actionTimer + 1
    return 0
end

function omm_act_enter_warp_pipe(m)
    local marioGfx = m.marioObj.header.gfx
    if m.playerIndex == 0 then
        if m0.actionTimer == 0 then
            play_sound(SOUND_MENU_ENTER_PIPE, marioGfx.cameraToObject)
            play_transition(WARP_TRANSITION_FADE_INTO_STAR, 20, 0x00, 0x00, 0x00)
        elseif m0.actionTimer == 20 then
            local dest = ((m0.actionArg >> 16) & 0xFF)
            local area = ((m0.actionArg >>  8) & 0xFF)
            local node = ((m0.actionArg >>  0) & 0xFF)
            if np0.currAreaIndex ~= area then
                initiate_warp(np0.currLevelNum, area, node, 0)
            end
            local g = omm_data_get_mario(m0)
            g.warpPipe.exiting = true
            g.warpPipe.id = dest
            g.warpPipe.area = area
        end
    end
    m.vel.y = 0
    mario_set_forward_vel(m, 0)
    set_character_animation(m, CHAR_ANIM_A_POSE)
    vec3f_copy(marioGfx.pos, m.pos)
    vec3s_set(marioGfx.angle, 0, m.faceAngle.y, 0)
    marioGfx.node.flags = marioGfx.node.flags & ~GRAPH_RENDER_ACTIVE
    m.actionTimer = m.actionTimer + 1
    return 0
end
