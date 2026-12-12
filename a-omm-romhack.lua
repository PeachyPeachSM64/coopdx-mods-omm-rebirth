local m0 = gMarioStates[0]

local function obj_get_nearest_object_with_behavior_id_and_field_s32(o, behaviorId, fieldIndex, value)
    local distMin = 100000
    local nearestObj = nil
    local obj = obj_get_first_with_behavior_id_and_field_f32(behaviorId, fieldIndex, value)
    while obj do
        local dist = dist_between_objects(o, obj)
        if dist < distMin then
            nearestObj = obj
            distMin = dist
        end
        obj = obj_get_next_with_same_behavior_id_and_field_s32(obj, fieldIndex, value)
    end
    return nearestObj
end

-----------------------
-- Flipswitch panels --
-----------------------

local sFlipswitchPanelRadarData = nil
local sFlipswitchPanelStarSpawner = {}

local function omm_romhack_flipswitch_panel_load_texture(flipswitchPanel)
    local radarData = omm_romhack_flipswitch_panel_get_radar_data()
    if not radarData[1][0] then

        -- Locate flipswitch off texture
        local texture, width, height = nil, nil, nil
        geo_traverse_graph_node(flipswitchPanel.header.gfx.sharedChild, function (node)
            if node.type == GRAPH_NODE_TYPE_DISPLAY_LIST then
                local gfx = cast_graph_node(node).displayList
                gfx_parse(gfx, function(cmd, op)
                    if op == G_SETTIMG then
                        texture = gfx_get_texture(cmd)
                    elseif op == G_SETTILESIZE then
                        width = 1 + (((cmd.w1 >> 12) & 0xFFF) >> 2)
                        height = 1 + (((cmd.w1 >> 0) & 0xFFF) >> 2)
                    end
                    if texture and width and height then
                        return true
                    end
                end)
            end
            return not texture or not width or not height
        end)
        if not texture or not width or not height then
            return
        end

        -- Extract texture and flip it (it's upside down)
        local pixels = texture_to_lua_table(texture)
        for i = 1, #pixels / 2 do
            local j = #pixels - (1 + math.floor((i - 1) / width)) * width + (1 + (i - 1) % width)
            pixels[i], pixels[j] = pixels[j], pixels[i]
        end
        radarData[1][0] = omm_texture_load("omm_tex_hud_flipswitch", pixels, width, height)
    end
end

function omm_romhack_flipswitch_panel_get_radar_data()
    if not sFlipswitchPanelRadarData then
        sFlipswitchPanelRadarData = {
            get_target = "omm_romhack_flipswitch_panel_radar_get_target",
            arrow = get_texture_info("omm_tex_hud_arrow_flipswitch"),
            color = { r = 0x40, g = 0x80, b = 0xFF },
            [1] = {
                size = 1.0,
                count = 1,
                r = 0xFF, g = 0xFF, b = 0xFF,
                [0] = nil -- placeholder, texture will be loaded later
            },
            [2] = {
                size = 1.25,
                count = 8,
                r = 0x40, g = 0x80, b = 0xFF,
                [0] = get_texture_info("gd_texture_white_star_0"),
                [1] = get_texture_info("gd_texture_white_star_1"),
                [2] = get_texture_info("gd_texture_white_star_2"),
                [3] = get_texture_info("gd_texture_white_star_3"),
                [4] = get_texture_info("gd_texture_white_star_4"),
                [5] = get_texture_info("gd_texture_white_star_5"),
                [6] = get_texture_info("gd_texture_white_star_6"),
                [7] = get_texture_info("gd_texture_white_star_7"),
            }
        }
    end
    return sFlipswitchPanelRadarData
end

_ENV.omm_romhack_flipswitch_panel_radar_get_target = function ()
    if not bhvFlipswitch_Panel_MOP then
        return 0, 0, 0, 0
    end

    -- Flipswitch panel star
    -- If the star spawns before all panels are pressed, make the radar prioritize it
    local flipswitchPanelStar = omm_hud_radar_get_star_object(sFlipswitchPanelStarSpawner, { id_bhvStarSpawnCoordinates })
    if flipswitchPanelStar then
        return 2, flipswitchPanelStar.oPosX, flipswitchPanelStar.oPosY, flipswitchPanelStar.oPosZ
    end

    -- Nearest not pressed flipswitch panel
    local flipswitchPanel = obj_get_nearest_object_with_behavior_id_and_field_s32(m0.marioObj, bhvFlipswitch_Panel_MOP, oAnimState_index, 0)
    if flipswitchPanel then
        omm_romhack_flipswitch_panel_load_texture(flipswitchPanel)
        return 1, flipswitchPanel.oPosX, flipswitchPanel.oPosY, flipswitchPanel.oPosZ
    end

    -- Flipswitch panel star spawner
    local flipswitchPanelStarSpawner = sFlipswitchPanelStarSpawner.spawner
    if flipswitchPanelStarSpawner and flipswitchPanelStarSpawner.oAction == 0 then
        return 2, flipswitchPanelStarSpawner.oPosX, flipswitchPanelStarSpawner.oPosY, flipswitchPanelStarSpawner.oPosZ
    end

    -- Nothing found
    return 0, 0, 0, 0
end

------------------
-- Purple coins --
------------------

local id_bhvPurpleCoin = nil
local sPurpleCoinStarSpawner = {}

local function omm_romhack_locate_purple_coin_behavior()
    if not id_bhvPurpleCoin then

        -- If the behavior is already exposed, use it
        id_bhvPurpleCoin = _G.bhvPurpleCoin or _G.id_bhvPurpleCoin
        if id_bhvPurpleCoin then
            return
        end

        -- If the star behavior doesn't exist, end here
        if not bhvPurpleCoinStar then
            return
        end

        -- If there is no purple coins star, don't bother to try to find coins
        if not obj_get_first_with_behavior_id(bhvPurpleCoinStar) then
            return
        end

        -- Find all custom behaviors that could be a purple coin
        local candidates = {}
        local bhvId = 0x8000
        while get_behavior_name_from_id(bhvId) do
            local obj = obj_get_first_with_behavior_id(bhvId)
            if obj and obj.oInteractType == INTERACT_COIN and obj.oDamageOrCoinValue == 0 and obj.oNumLootCoins == 0 then
                candidates[#candidates+1] = {
                    bhvId = bhvId,
                    count = obj_count_objects_with_behavior_id(bhvId)
                }
            end
            bhvId = bhvId + 1
        end

        -- Sort by count and by id, then pick first
        table.sort(candidates, function (l, r)
            if l.count == r.count then return l.bhvId > r.bhvId end
            return l.count > r.count
        end)
        if #candidates > 0 then
            id_bhvPurpleCoin = candidates[1].bhvId
        end
    end
end

local sPurpleCoinHudTextures = {
    get_texture_info("coin_seg3_texture_03005780"),
    get_texture_info("coin_seg3_texture_03005F80"),
    get_texture_info("coin_seg3_texture_03006780"),
    get_texture_info("coin_seg3_texture_03006F80")
}

function omm_romhack_render_hud_purple_coin_count(flags, y)
    local purpleCoinsCount = id_bhvPurpleCoin and obj_count_objects_with_behavior_id(id_bhvPurpleCoin) or 0
    if purpleCoinsCount > 0 then
        djui_hud_set_color(0xC0, 0x40, 0xFF, 0xFF)
        omm_hud_render_texture(sPurpleCoinHudTextures[1 + math.floor(get_global_timer() / 2) % #sPurpleCoinHudTextures], OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
        omm_render_number(OMM_HUD_VALUE_X, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_NUMBER_OFFSET_X, 0xFF, 0xFF, 0xFF, 0xFF, purpleCoinsCount, 3, true)
        return y + OMM_HUD_OFFSET_Y
    end
    return y
end

function omm_romhack_purple_coins_get_radar_data()
    return {
        get_target = "omm_romhack_purple_coins_radar_get_target",
        arrow = get_texture_info("omm_tex_hud_arrow_purple"),
        color = { r = 0xC0, g = 0x40, b = 0xFF },
        [1] = {
            size = 1.0,
            count = 4,
            r = 0xC0, g = 0x40, b = 0xFF,
            [0] = get_texture_info("coin_seg3_texture_03005780"),
            [1] = get_texture_info("coin_seg3_texture_03005F80"),
            [2] = get_texture_info("coin_seg3_texture_03006780"),
            [3] = get_texture_info("coin_seg3_texture_03006F80"),
        },
        [2] = {
            size = 1.25,
            count = 8,
            r = 0xC0, g = 0x40, b = 0xFF,
            [0] = get_texture_info("gd_texture_white_star_0"),
            [1] = get_texture_info("gd_texture_white_star_1"),
            [2] = get_texture_info("gd_texture_white_star_2"),
            [3] = get_texture_info("gd_texture_white_star_3"),
            [4] = get_texture_info("gd_texture_white_star_4"),
            [5] = get_texture_info("gd_texture_white_star_5"),
            [6] = get_texture_info("gd_texture_white_star_6"),
            [7] = get_texture_info("gd_texture_white_star_7"),
        }
    }
end

_ENV.omm_romhack_purple_coins_radar_get_target = function ()
    if not id_bhvPurpleCoin then
        return 0, 0, 0, 0
    end

    -- Purple coin star
    -- If the star spawns before all coins are collected, make the radar prioritize it
    local purpleCoinStar = omm_hud_radar_get_star_object(sPurpleCoinStarSpawner, { id_bhvStar, id_bhvStarSpawnCoordinates })
    if purpleCoinStar then
        return 2, purpleCoinStar.oPosX, purpleCoinStar.oPosY, purpleCoinStar.oPosZ
    end

    -- Nearest purple coin
    local purpleCoin = obj_get_nearest_object_with_behavior_id(m0.marioObj, id_bhvPurpleCoin)
    if purpleCoin then
        return 1, purpleCoin.oPosX, purpleCoin.oPosY, purpleCoin.oPosZ
    end

    -- Purple coin star spawner
    local purpleCoinStarSpawner = sPurpleCoinStarSpawner.spawner
    if purpleCoinStarSpawner and purpleCoinStarSpawner.oAction == 0 then
        return 2, purpleCoinStarSpawner.oPosX, purpleCoinStarSpawner.oPosY, purpleCoinStarSpawner.oPosZ
    end

    -- Nothing found
    return 0, 0, 0, 0
end

-----------
-- Hooks --
-----------

local function omm_romhack_on_level_init()
    omm_hud_radar_reset_star_spawner(sFlipswitchPanelStarSpawner)
    omm_hud_radar_reset_star_spawner(sPurpleCoinStarSpawner)
end

local function omm_romhack_update()
    omm_romhack_locate_purple_coin_behavior()

    if bhvFlipswitch_Panel_StarSpawn_MOP then
        omm_hud_radar_update_star_spawner(sFlipswitchPanelStarSpawner, { bhvFlipswitch_Panel_StarSpawn_MOP })
    end
    if bhvPurpleCoinStar then
        omm_hud_radar_update_star_spawner(sPurpleCoinStarSpawner, { bhvPurpleCoinStar })
    end
end

if gOmmGameIsRomHack then
    omm_hook_event(HOOK_UPDATE, omm_romhack_update)
    omm_hook_event(HOOK_ON_LEVEL_INIT, omm_romhack_on_level_init)
end
