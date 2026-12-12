-- Local variables for globally defined variables and functions --
local math_min, math_max, math_floor, math_abs, math_random, coss, sins, atan2s, b2n, if_then_else, clamp, relerp, s16 =
      math.min, math.max, math.floor, math.abs, math.random, coss, sins, atan2s, b2n, if_then_else, clamp, relerp, s16
local omm_data_get_setting_color = omm_data_get_setting_color
local get_texture_info, hud_get_value, omm_mario_is_star_dancing, omm_mario_is_idling, is_game_paused, hud_show, hud_hide, omm_data_get_setting_hud, djui_hud_set_color =
      get_texture_info, hud_get_value, omm_mario_is_star_dancing, omm_mario_is_idling, is_game_paused, hud_show, hud_hide, omm_data_get_setting_hud, djui_hud_set_color
------------------------------------------------------------------

local OMM_HUD_RADAR_TIMER_CYCLE_DURATION = 30
local OMM_HUD_RADAR_TIMER_CYCLE_NEXT     = 10
local OMM_HUD_RADAR_TIMER_CYCLE_TOTAL    = OMM_HUD_RADAR_TIMER_CYCLE_NEXT * 2 + OMM_HUD_RADAR_TIMER_CYCLE_DURATION

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]
local mCamToObj = m0.marioObj.header.gfx.cameraToObject

local sOmmHudTex = {
    numbers = {
        [0] = get_texture_info("omm_tex_hud_0"),
        [1] = get_texture_info("omm_tex_hud_1"),
        [2] = get_texture_info("omm_tex_hud_2"),
        [3] = get_texture_info("omm_tex_hud_3"),
        [4] = get_texture_info("omm_tex_hud_4"),
        [5] = get_texture_info("omm_tex_hud_5"),
        [6] = get_texture_info("omm_tex_hud_6"),
        [7] = get_texture_info("omm_tex_hud_7"),
        [8] = get_texture_info("omm_tex_hud_8"),
        [9] = get_texture_info("omm_tex_hud_9"),
        m   = get_texture_info("omm_tex_hud_m"),
        s   = get_texture_info("omm_tex_hud_s"),
    },
    power = {
        [0] = get_texture_info("omm_tex_hud_power_0"),
        [1] = get_texture_info("omm_tex_hud_power_1"),
        [2] = get_texture_info("omm_tex_hud_power_2"),
        [3] = get_texture_info("omm_tex_hud_power_3"),
        [4] = get_texture_info("omm_tex_hud_power_4"),
        [5] = get_texture_info("omm_tex_hud_power_5"),
        [6] = get_texture_info("omm_tex_hud_power_6"),
        [7] = get_texture_info("omm_tex_hud_power_7"),
        [8] = get_texture_info("omm_tex_hud_power_8"),
        heart = get_texture_info("omm_tex_hud_power_heart"),
    },
    timer = {
        clock = get_texture_info("omm_tex_hud_clock"),
        hand = get_texture_info("omm_tex_hud_clock_hand"),
    },
    caps = {
        [CT_MARIO * 100 + 0]    = get_texture_info("omm_tex_hud_cap_000"),
        [CT_MARIO * 100 + 1]    = get_texture_info("omm_tex_hud_cap_001"),
        [CT_MARIO * 100 + 10]   = get_texture_info("omm_tex_hud_cap_010"),
        [CT_MARIO * 100 + 11]   = get_texture_info("omm_tex_hud_cap_011"),
        [CT_LUIGI * 100 + 0]    = get_texture_info("omm_tex_hud_cap_100"),
        [CT_LUIGI * 100 + 1]    = get_texture_info("omm_tex_hud_cap_101"),
        [CT_LUIGI * 100 + 10]   = get_texture_info("omm_tex_hud_cap_110"),
        [CT_LUIGI * 100 + 11]   = get_texture_info("omm_tex_hud_cap_111"),
        [CT_TOAD * 100 + 0]     = get_texture_info("omm_tex_hud_cap_200"),
        [CT_TOAD * 100 + 1]     = get_texture_info("omm_tex_hud_cap_201"),
        [CT_TOAD * 100 + 10]    = get_texture_info("omm_tex_hud_cap_210"),
        [CT_TOAD * 100 + 11]    = get_texture_info("omm_tex_hud_cap_211"),
        [CT_WALUIGI * 100 + 0]  = get_texture_info("omm_tex_hud_cap_300"),
        [CT_WALUIGI * 100 + 1]  = get_texture_info("omm_tex_hud_cap_301"),
        [CT_WALUIGI * 100 + 10] = get_texture_info("omm_tex_hud_cap_310"),
        [CT_WALUIGI * 100 + 11] = get_texture_info("omm_tex_hud_cap_311"),
        [CT_WARIO * 100 + 0]    = get_texture_info("omm_tex_hud_cap_400"),
        [CT_WARIO * 100 + 1]    = get_texture_info("omm_tex_hud_cap_401"),
        [CT_WARIO * 100 + 10]   = get_texture_info("omm_tex_hud_cap_410"),
        [CT_WARIO * 100 + 11]   = get_texture_info("omm_tex_hud_cap_411"),
        wing0                   = get_texture_info("omm_tex_hud_cap_wing0"),
        wing1                   = get_texture_info("omm_tex_hud_cap_wing1"),
    },
    sparkles = {
        [0] = get_texture_info("sparkles_seg4_texture_04029490"),
        [1] = get_texture_info("sparkles_seg4_texture_04028C90"),
        [2] = get_texture_info("sparkles_seg4_texture_04028490"),
        [3] = get_texture_info("sparkles_seg4_texture_04027C90"),
        [4] = get_texture_info("sparkles_seg4_texture_04027490"),
        [5] = get_texture_info("sparkles_seg4_texture_04029C90"),
    },
    camera = {
        camera = get_texture_info("omm_tex_hud_camera"),
        mode = {
            [OMM_CAMERA_MODE_8_DIR] = get_texture_info("omm_tex_hud_camera_8"),
            [OMM_CAMERA_MODE_16_DIR] = get_texture_info("omm_tex_hud_camera_16"),
            [OMM_CAMERA_MODE_INFINITE] = get_texture_info("omm_tex_hud_camera_inf"),
        },
        dist = {
            [-1] = get_texture_info("omm_tex_hud_camera_near"),
            [1] = get_texture_info("omm_tex_hud_camera_far"),
        },
    },
    stars = {
        [0]  = get_texture_info("omm_tex_hud_star"),
        [1]  = get_texture_info("omm_tex_hud_star_0"),
        [2]  = get_texture_info("omm_tex_hud_star_1"),
        [3]  = get_texture_info("omm_tex_hud_star_2"),
        [4]  = get_texture_info("omm_tex_hud_star_3"),
        [5]  = get_texture_info("omm_tex_hud_star_4"),
        [6]  = get_texture_info("omm_tex_hud_star_5"),
        [7]  = get_texture_info("omm_tex_hud_star_6"),
        [8]  = get_texture_info("omm_tex_hud_star_7"),
        [9]  = get_texture_info("omm_tex_hud_star_8"),
        [10] = get_texture_info("omm_tex_hud_star_9"),
        [11] = get_texture_info("omm_tex_hud_star_10"),
        [12] = get_texture_info("omm_tex_hud_star_11"),
        [13] = get_texture_info("omm_tex_hud_star_12"),
        [14] = get_texture_info("omm_tex_hud_star_13"),
        [15] = get_texture_info("omm_tex_hud_star_14"),
        [16] = get_texture_info("omm_tex_hud_star_15"),
        [17] = get_texture_info("omm_tex_hud_star_0"),
        classic = get_texture_info("texture_hud_char_star"),
    },
    radar = {
        arrow_up = get_texture_info("omm_tex_hud_arrow_up"),
        arrow_down = get_texture_info("omm_tex_hud_arrow_down"),

        -- Red coins
        {
            get_target = "omm_red_coins_radar_get_target",
            arrow = get_texture_info("omm_tex_hud_arrow_red"),
            color = { r = 0xFF, g = 0x00, b = 0x00 },
            [1] = {
                size = 1.0,
                count = 4,
                r = 0xFF, g = 0x00, b = 0x00,
                [0] = get_texture_info("coin_seg3_texture_03005780"),
                [1] = get_texture_info("coin_seg3_texture_03005F80"),
                [2] = get_texture_info("coin_seg3_texture_03006780"),
                [3] = get_texture_info("coin_seg3_texture_03006F80"),
            },
            [2] = {
                size = 1.25,
                count = 8,
                r = 0xFF, g = 0xFF, b = 0xFF,
                [0] = get_texture_info("gd_texture_red_star_0"),
                [1] = get_texture_info("gd_texture_red_star_1"),
                [2] = get_texture_info("gd_texture_red_star_2"),
                [3] = get_texture_info("gd_texture_red_star_3"),
                [4] = get_texture_info("gd_texture_red_star_4"),
                [5] = get_texture_info("gd_texture_red_star_5"),
                [6] = get_texture_info("gd_texture_red_star_6"),
                [7] = get_texture_info("gd_texture_red_star_7"),
            },
        },

        -- Purple coins
        omm_romhack_purple_coins_get_radar_data(),

        -- Secrets
        {
            get_target = "omm_secrets_radar_get_target",
            arrow = get_texture_info("omm_tex_hud_arrow_secret"),
            color = { r = 0x00, g = 0xFF, b = 0x00 },
            [1] = {
                size = 1.0,
                count = 1,
                r = 0xFF, g = 0xFF, b = 0xFF,
                [0] = get_texture_info("omm_tex_hud_secret"),
            },
            [2] = {
                size = 1.25,
                count = 8,
                r = 0x00, g = 0xFF, b = 0x00,
                [0] = get_texture_info("gd_texture_white_star_0"),
                [1] = get_texture_info("gd_texture_white_star_1"),
                [2] = get_texture_info("gd_texture_white_star_2"),
                [3] = get_texture_info("gd_texture_white_star_3"),
                [4] = get_texture_info("gd_texture_white_star_4"),
                [5] = get_texture_info("gd_texture_white_star_5"),
                [6] = get_texture_info("gd_texture_white_star_6"),
                [7] = get_texture_info("gd_texture_white_star_7"),
            },
        },

        -- Flipswitch panels
        omm_romhack_flipswitch_panel_get_radar_data(),

        -- Stars
        {
            get_target = "omm_stars_radar_get_target",
            arrow = get_texture_info("omm_tex_hud_arrow_star"),
            color = { r = 0xFF, g = 0xFF, b = 0x00 },
            [2] = {
                size = 1.25,
                count = 8,
                r = 0xFF, g = 0xFF, b = 0x00,
                [0] = get_texture_info("gd_texture_white_star_0"),
                [1] = get_texture_info("gd_texture_white_star_1"),
                [2] = get_texture_info("gd_texture_white_star_2"),
                [3] = get_texture_info("gd_texture_white_star_3"),
                [4] = get_texture_info("gd_texture_white_star_4"),
                [5] = get_texture_info("gd_texture_white_star_5"),
                [6] = get_texture_info("gd_texture_white_star_6"),
                [7] = get_texture_info("gd_texture_white_star_7"),
            },
        },
    },
    coin = get_texture_info("omm_tex_hud_coin"),
    dots = get_texture_info("omm_tex_hud_dots"),
}

local sOmmStarTexturesAndColors = {

-- Level-colored stars
colored = {
    [false] = {
        texture = 0,
        color = { r = 0x80, g = 0x80, b = 0x80 },
    },
    [true] = {
        texture = function (starColors, courseNum) return starColors[clamp(courseNum + 1, 1, 17)] + 1 end,
        color = { r = 0xFF, g = 0xFF, b = 0xFF },
    },
},

-- OMM stars with a fixed color
fixed = {
    [false] = {
        texture = 0,
        color = { r = 0x80, g = 0x80, b = 0x80 },
    },
    [true] = {
        texture = 0,
        color = function (color) return { r = (color >> 16) & 0xFF, g = (color >> 8) & 0xFF, b = (color >> 0) & 0xFF } end,
    },
},

-- Vanilla stars
classic = {
    [false] = {
        texture = "classic",
        color = { r = 0x80, g = 0x80, b = 0x80 },
    },
    [true] = {
        texture = "classic",
        color = { r = 0xFF, g = 0xFF, b = 0xFF },
    },
}
}

local sOmmHudTimers = {
    stars  = { alpha = 0x00, timer = -60, prev = 0, },
    lives  = { alpha = 0x00, timer = -60, prev = 0, },
    coins  = { alpha = 0x00, timer = -60, prev = 0, },
    power  = { alpha = 0x40, timer = -60, prev = 0, },
    camera = { alpha = 0x00, timer = -45, prev = 0, },
}

function omm_hud_render_texture(tex, x, y, w, h)
    djui_hud_render_texture(tex, x, y, w / tex.width, h / tex.height)
end

function omm_hud_render_texture_interp(tex, px, py, pw, ph, x, y, w, h)
    djui_hud_render_texture_interpolated(tex, px, py, pw / tex.width, ph / tex.height, x, y, w / tex.width, h / tex.height)
end

local function omm_hud_should_instant_fade_in(timer)
    local res = false
    if timer == "stars" then
        res = omm_mario_is_star_dancing(m0)
    elseif timer == "lives" then
        res = (sOmmHudTimers[timer].prev ~= hud_get_value(HUD_DISPLAY_LIVES))
        sOmmHudTimers[timer].prev = hud_get_value(HUD_DISPLAY_LIVES)
    elseif timer == "coins" then
        res = (sOmmHudTimers[timer].prev ~= hud_get_value(HUD_DISPLAY_COINS))
        sOmmHudTimers[timer].prev = hud_get_value(HUD_DISPLAY_COINS)
    elseif timer == "power" then
        res = (sOmmHudTimers[timer].prev ~= m0.health)
        sOmmHudTimers[timer].prev = m0.health
    elseif timer == "camera" then
        local status = (omm_camera_get_mode() << 4) + omm_camera_get_relative_dist_mode()
        res = (sOmmHudTimers[timer].prev ~= status)
        sOmmHudTimers[timer].prev = status
    end
    return res
end

local function omm_hud_should_start_fade_out()
    local mInput = m0.input
    return omm_data_get_setting_hud(m0) == OMM_SETTING_HUD_VANISHING and not omm_mario_is_idling(m0) and (
        (mInput & INPUT_ZERO_MOVEMENT) == 0 or
        (mInput & INPUT_NONZERO_ANALOG) ~= 0 or
        (mInput & INPUT_A_PRESSED) ~= 0 or
        (mInput & INPUT_A_DOWN) ~= 0 or
        (mInput & INPUT_B_PRESSED) ~= 0 or
        (mInput & INPUT_Z_DOWN) ~= 0 or
        (mInput & INPUT_Z_PRESSED) ~= 0)
end

local function omm_hud_update_timer_and_get_alpha(timer)

    -- Instant fade-in (star dance, coin collect, heal/damage)
    if omm_hud_should_instant_fade_in(timer) then
        sOmmHudTimers[timer].timer = -60

    -- Instant-fade in (pause)
    elseif is_game_paused() then
        sOmmHudTimers[timer].timer = -30

    -- Stay on screen
    elseif sOmmHudTimers[timer].timer < 0 then
        sOmmHudTimers[timer].timer = sOmmHudTimers[timer].timer + 1

    -- On screen
    elseif sOmmHudTimers[timer].timer == 0 then
        sOmmHudTimers[timer].timer = if_then_else(omm_hud_should_start_fade_out(), 1, 0)

    -- Fade-in
    elseif omm_mario_is_idling(m0) then
        sOmmHudTimers[timer].timer = sOmmHudTimers[timer].timer - 1

    -- Fade-out
    else
        sOmmHudTimers[timer].timer = math_min(sOmmHudTimers[timer].timer + 1, 15)
    end

    -- Alpha value
    return (0xFF - (0xFF - sOmmHudTimers[timer].alpha) * (clamp(sOmmHudTimers[timer].timer, 0, 10) / 10))
end

function omm_render_number(x, y, s, dx, r, g, b, a, number, digits, makeZerosTransparent)
    number = clamp(number, 0, 0x7FFFFFFF)
    digits = clamp(digits, 1, 15)
    local glyphs = {}
    for i = 1, digits do
        glyphs[i] = (number % 10)
        number = math_floor(number / 10)
    end
    local j = 0
    for i = digits, 1, -1 do
        local n = glyphs[i]
        j = math_max(j, n)
        local alpha = (a * (0xFF - 0xAA * if_then_else(makeZerosTransparent and ((digits == 1) or (i > 1)) and (j == 0), 1, 0))) / 0xFF
        djui_hud_set_color(r, g, b, alpha)
        omm_hud_render_texture(sOmmHudTex.numbers[n], x, y, s, s)
        x = x + dx
    end
end

local function omm_hud_get_star_texture_and_color_table(courseNum, collected)

    -- Level-colored stars
    local useColoredStars = omm_data_get_setting_color(m0) == OMM_SETTING_COLORED_STARS_ON
    local starColors = omm_get_game_data().coloredStarColors
    if useColoredStars and starColors ~= nil then
        return sOmmStarTexturesAndColors.colored[collected], { starColors, courseNum }, {}
    end

    -- OMM stars with a fixed color
    local color = omm_get_game_data().hudStarsColor
    if color ~= 0 then
        return sOmmStarTexturesAndColors.fixed[collected], {}, { color }
    end

    -- Vanilla stars
    return sOmmStarTexturesAndColors.classic[collected], {}, {}
end

local function omm_hud_get_star_texture(key, collected)
    if collected then
        return sOmmHudTex.stars[key]
    end

    -- Texture with outline for not collected
    local outline = tostring(key) .. "_outline"
    if sOmmHudTex.stars[outline] then
        return sOmmHudTex.stars[outline]
    end

    -- If it doesn't exist, create it
    sOmmHudTex.stars[outline] = omm_texture_create_outline(sOmmHudTex.stars[key], 4 / 128)
    return sOmmHudTex.stars[outline]
end

function omm_hud_get_star_texture_and_color(courseNum, collected)
    local t, textureArgs, colorArgs = omm_hud_get_star_texture_and_color_table(courseNum, collected)

    -- Texture
    local key = type(t.texture) == "function" and t.texture(table.unpack(textureArgs)) or t.texture
    local texture = omm_hud_get_star_texture(key, collected)

    -- Color
    local color = type(t.color) == "function" and t.color(table.unpack(colorArgs)) or t.color

    return texture, color.r, color.g, color.b
end

-----------------
-- Power meter --
-----------------

local sOmmHudHealth = 0x880
local sOmmHudPowerMeterBeat = { 2, 1, 0, 0, 0, 1, 2 }
local function omm_render_hud_power_meter(flags, sw)
    local shaking = (sOmmHudHealth - m0.health) >= 10
    sOmmHudHealth = approach_s32(sOmmHudHealth, m0.health, 0x880, 0x40)
    if (flags & HUD_DISPLAY_FLAGS_CAMERA_AND_POWER) ~= 0 then
        local a = omm_hud_update_timer_and_get_alpha("power")
        if a > 0 then
            local dx = b2n[shaking] * math_random(-6, 6)
            local dy = b2n[shaking] * math_random(-6, 6)
            local size = OMM_HUD_POWER_METER_SIZE * 3

            -- Segments
            local segments = clamp(math_floor(sOmmHudHealth >> 8), 0, 8)
            djui_hud_set_color(0xFF, 0xFF, 0xFF, a)
            omm_hud_render_texture(sOmmHudTex.power[segments],
                dx + sw - (OMM_HUD_MARGIN_RIGHT + size),
                dy + OMM_HUD_MARGIN_TOP,
                size, size
            )

            -- Heart
            local beat = 2
            if segments <= 2 then
                beat = sOmmHudPowerMeterBeat[1 + math_min(get_global_timer() % 30, 6)]
            end
            djui_hud_set_color(0xFF, 0x3F + beat * 0x60, 0x3F + beat * 0x60, a)
            omm_hud_render_texture(sOmmHudTex.power.heart,
                dx + sw - (OMM_HUD_MARGIN_RIGHT + size),
                dy + OMM_HUD_MARGIN_TOP,
                size, size
            )

            -- Health
            omm_render_number(
                dx + sw - (OMM_HUD_MARGIN_RIGHT + (size + OMM_HUD_POWER_METER_SIZE) / 2),
                dy + OMM_HUD_MARGIN_TOP + (size - OMM_HUD_POWER_METER_SIZE) / 1.7,
                OMM_HUD_POWER_METER_SIZE, OMM_HUD_NUMBER_OFFSET_X,
                0xFF, 0xFF, 0xFF, a,
                segments, 1, false
            )
        end
    end
end

-----------
-- Timer --
-----------

local function omm_render_hud_timer(flags, sw)
    if (flags & HUD_DISPLAY_FLAGS_TIMER) ~= 0 then
        local timer = hud_get_value(HUD_DISPLAY_TIMER)
        local timerX = (sw - 7 * OMM_HUD_NUMBER_OFFSET_X) / 2
        local timerY = OMM_HUD_MARGIN_TOP + OMM_HUD_OFFSET_Y / 2
        djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)

        -- Clock
        local clockW = (OMM_HUD_GLYPH_SIZE * 4) / 3
        local clockX = timerX - (clockW * 3) / 2
        local clockY = timerY - (clockW - OMM_HUD_GLYPH_SIZE) / 2
        omm_hud_render_texture(sOmmHudTex.timer.clock, clockX, clockY, clockW, clockW)

        -- Hand
        local rot = s16(-timer * 0x10000 / 30)
        djui_hud_set_rotation(rot, 0.5, 0.5)
        omm_hud_render_texture(sOmmHudTex.timer.hand, clockX, clockY, clockW, clockW)
        djui_hud_set_rotation(0, 0, 0)

        -- Timer
        local ms = 1000 * timer / 30
        local glyphs = {
            math_floor(ms / 600000) % 10,
            math_floor(ms / 60000) % 10,
            "m",
            math_floor(ms / 10000) % 6,
            math_floor(ms / 1000) % 10,
            "s",
            math_floor(ms / 100) % 10,
            math_floor(ms / 10) % 10,
        }
        local j = 0
        for i = 1, 8 do
            local glyph = glyphs[i]
            if type(glyph) == "number" then j = math_max(j, glyph) end
            djui_hud_set_color(0xFF, 0xFF, 0xFF, if_then_else(j == 0, 0x55, 0xFF))
            omm_hud_render_texture(sOmmHudTex.numbers[glyph], timerX, timerY, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
            timerX = timerX + OMM_HUD_NUMBER_OFFSET_X
        end
    end
end

-----------
-- Stars --
-----------

local function omm_render_hud_star_count(flags, y)
    if (flags & HUD_DISPLAY_FLAGS_STAR_COUNT) ~= 0 then
        local a = omm_hud_update_timer_and_get_alpha("stars")
        if a > 0 then
            local gameData = omm_get_game_data()
            local levelStars = omm_get_level_stars(np0.currLevelNum, np0.currAreaIndex)

            -- Level stars
            if gameData ~= nil and gameData.levelStars and not is_game_paused() and levelStars ~= nil then
                local dx = 0
                for star = 1, omm_stars_get_max_stars_per_level() do
                    if (levelStars[star] & (1 << np0.currAreaIndex)) ~= 0 then
                        local collected = omm_stars_is_collected(np0.currCourseNum, star)
                        local tex, r, g, b = omm_hud_get_star_texture_and_color(np0.currCourseNum, collected)
                        djui_hud_set_color(r, g, b, a * if_then_else(collected, 1, 0.5))
                        omm_hud_render_texture(tex, OMM_HUD_MARGIN_LEFT + dx, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
                        dx = dx + OMM_HUD_STAR_OFFSET_X
                    end
                end

            -- Global star counter
            else
                local tex, r, g, b = omm_hud_get_star_texture_and_color(COURSE_NONE, true)
                djui_hud_set_color(r, g, b, a)
                omm_hud_render_texture(tex, OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
                omm_render_number(OMM_HUD_VALUE_X, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_NUMBER_OFFSET_X, 0xFF, 0xFF, 0xFF, a, hud_get_value(HUD_DISPLAY_STARS), 3, true)
            end
            y = y + OMM_HUD_OFFSET_Y

            -- Personal star counters
            if _G.PersonalStarCounter ~= nil then
                local tex = omm_hud_get_star_texture_and_color(COURSE_NONE, true)

                -- This game star counter
                local starCounter = _G.PersonalStarCounter.get_star_counter()
                djui_hud_set_color(0xFF, 0x00, 0x00, a)
                omm_hud_render_texture(tex, OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
                omm_render_number(OMM_HUD_VALUE_X, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_NUMBER_OFFSET_X, 0xFF, 0xFF, 0xFF, a, starCounter, 3, true)
                y = y + OMM_HUD_OFFSET_Y

                -- Permanent star counter
                local totalStarCounter = _G.PersonalStarCounter.get_total_star_counter()
                djui_hud_set_color(0x00, 0xFF, 0x00, a)
                omm_hud_render_texture(tex, OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
                omm_render_number(OMM_HUD_VALUE_X, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_NUMBER_OFFSET_X, 0xFF, 0xFF, 0xFF, a, totalStarCounter, math_max(3, 1 + math_floor(math.log(totalStarCounter, 10))), true)
                y = y + OMM_HUD_OFFSET_Y
            end
        end
    end
    return y
end

-----------
-- Lives --
-----------

local function omm_render_hud_life_count(flags, y)
    if gOmmDisableFeatures.infiniteLives and (flags & HUD_DISPLAY_FLAGS_LIVES) ~= 0 then
        local a = omm_hud_update_timer_and_get_alpha("lives")
        if a > 0 then

            -- Life icon
            djui_hud_set_color(0xFF, 0xFF, 0xFF, a)
            local icon = _G.charSelect and _G.charSelect.character_get_life_icon(0) or m0.character.hudHeadTexture
            omm_hud_render_texture(icon, OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)

            -- Lives counter
            local lives = hud_get_value(HUD_DISPLAY_LIVES)
            omm_render_number(OMM_HUD_VALUE_X, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_NUMBER_OFFSET_X, 0xFF, 0xFF, 0xFF, a, lives, 3, true)
            return y + OMM_HUD_OFFSET_Y
        end
    end
    return y
end

-----------
-- Coins --
-----------

local function omm_render_hud_coin_count(flags, y)
    if (flags & HUD_DISPLAY_FLAGS_COIN_COUNT) ~= 0 then
        local a = omm_hud_update_timer_and_get_alpha("coins")
        if a > 0 then

            -- Coin counter
            local coins = hud_get_value(HUD_DISPLAY_COINS)
            djui_hud_set_color(0xFF, 0xFF, 0xFF, a)
            omm_hud_render_texture(sOmmHudTex.coin, OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
            omm_render_number(OMM_HUD_VALUE_X, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_NUMBER_OFFSET_X, 0xFF, 0xFF, 0xFF, a, coins, 3, true)

            -- Sparkle on coin collection
            if coins ~= 0 and sOmmHudTimers.coins.timer <= -60 + OMM_HUD_SPARKLE_FRAME_DURATION * 5 then
                local sparkle = math_floor((60 + sOmmHudTimers.coins.timer) / OMM_HUD_SPARKLE_FRAME_DURATION)
                omm_hud_render_texture(sOmmHudTex.sparkles[sparkle],
                    OMM_HUD_MARGIN_LEFT + OMM_HUD_SPARKLE_OFFSET,
                    y + OMM_HUD_SPARKLE_OFFSET,
                    OMM_HUD_SPARKLE_SIZE,
                    OMM_HUD_SPARKLE_SIZE
                )
            end
            return y + OMM_HUD_OFFSET_Y
        end
    end
    return y
end

----------
-- Caps --
----------

local function omm_render_hud_power_up(flags, y)
    if (flags & HUD_DISPLAY_FLAGS_STAR_COUNT) ~= 0 then
        if m0.capTimer > 0 then
            local type = m0.character.type
            local mFlags = m0.flags
            local cappy = if_then_else(omm_data_get_setting_cappy(m0) ~= OMM_SETTING_CAPPY_NONE, 1, 0)
            local wings = if_then_else((mFlags & MARIO_WING_CAP) ~= 0, 1, 0)
            local metal = if_then_else((mFlags & MARIO_METAL_CAP) ~= 0, 1, 0)
            local vanish = if_then_else((mFlags & MARIO_VANISH_CAP) ~= 0, 1, 0)

            -- Color
            djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF - 0x5F * vanish)

            -- Right wing
            if wings == 1 then
                omm_hud_render_texture(sOmmHudTex.caps.wing0, OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
            end

            -- Cap
            local index = type * 100 + metal * 10 + cappy * 1
            omm_hud_render_texture(sOmmHudTex.caps[index], OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)

            -- Left wing
            if wings == 1 then
                omm_hud_render_texture(sOmmHudTex.caps.wing1, OMM_HUD_MARGIN_LEFT, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
            end

            -- Cap timer
            omm_render_number(OMM_HUD_VALUE_X, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_NUMBER_OFFSET_X, 0xFF, 0xFF, 0xFF, 0xFF, math_floor((m0.capTimer + 29) / 30), 3, true)
            return y + OMM_HUD_OFFSET_Y
        end
    end
    return y
end

------------
-- Camera --
------------

local function omm_render_hud_camera(flags, sw)
    if (flags & HUD_DISPLAY_FLAG_CAMERA_AND_POWER) ~= 0 and omm_camera_is_available() then
        local a = omm_hud_update_timer_and_get_alpha("camera")
        if a > 0 then
            local x = sw - 3 * OMM_HUD_GLYPH_SIZE
            local y = (djui_hud_get_screen_height() - 12) - OMM_HUD_GLYPH_SIZE
            local dy = ((OMM_HUD_GLYPH_SIZE * 3) / 4)
            local ddy =  (OMM_HUD_GLYPH_SIZE / 4)

            -- Camera glyph
            djui_hud_set_color(0xFF, 0xFF, 0xFF, a)
            omm_hud_render_texture(sOmmHudTex.camera.camera, x, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)

            -- Mode glyph
            local mode = omm_camera_get_mode()
            omm_hud_render_texture(sOmmHudTex.camera.mode[mode], x + OMM_HUD_GLYPH_SIZE, y, OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)

            -- Arrow glyphs for zoom level
            local dist = omm_camera_get_relative_dist_mode()
            local zoom = math_abs(dist)
            local sign = if_then_else(dist > 0, 1, -1)
            for i = zoom, 1, -1 do
                omm_hud_render_texture(sOmmHudTex.camera.dist[sign], x, y + sign * (dy + ddy * i), OMM_HUD_GLYPH_SIZE, OMM_HUD_GLYPH_SIZE)
            end
        end
    end
end

------------
-- Radars --
------------

function omm_hud_radar_reset_star_spawner(starSpawner)
    starSpawner.spawner = nil
    starSpawner.index = nil
end

function omm_hud_radar_update_star_spawner(starSpawner, behaviorIds)
    for _, behaviorId in ipairs(behaviorIds) do
        starSpawner.spawner = obj_get_first_with_behavior_id(behaviorId)
        if starSpawner.spawner then
            break
        end
    end
    if starSpawner.spawner then
        starSpawner.index = starSpawner.spawner.oBehParams >> 24
    end
end

function omm_hud_radar_get_star_object(starSpawner, behaviorIds)
    if starSpawner.index then
        for _, behaviorId in ipairs(behaviorIds) do
            local starObj = obj_get_first_with_behavior_id(behaviorId)
            while starObj do
                if starObj.oBehParams >> 24 == starSpawner.index then
                    return starObj
                end
                starObj = obj_get_next_with_same_behavior_id(starObj)
            end
        end
    end
    return nil
end

---------------------
-- Red coins radar --
---------------------

local sOmmRedCoinStarSpawner = {}

function omm_red_coins_radar_get_target()

    -- Red coin star
    -- In some hacks, the red coin requirement is reduced, meaning the star
    -- can spawn before all red coins are collected
    -- In that case, the radar must prioritize the star over the remaining coins
    local redCoinStar = omm_hud_radar_get_star_object(sOmmRedCoinStarSpawner, { id_bhvStar, id_bhvStarSpawnCoordinates })
    if redCoinStar then
        return 2, redCoinStar.oPosX, redCoinStar.oPosY, redCoinStar.oPosZ
    end

    -- Nearest red coin
    local redCoin = obj_get_nearest_object_with_behavior_id(m0.marioObj, id_bhvRedCoin)
    if redCoin then
        return 1, redCoin.oPosX, redCoin.oPosY, redCoin.oPosZ
    end

    -- Red coin star spawner
    local redCoinStarSpawner = sOmmRedCoinStarSpawner.spawner
    if redCoinStarSpawner and redCoinStarSpawner.oAction == 0 then
        return 2, redCoinStarSpawner.oPosX, redCoinStarSpawner.oPosY, redCoinStarSpawner.oPosZ
    end

    -- Nothing found
    return 0, 0, 0, 0
end

-------------------
-- Secrets radar --
-------------------

local sOmmSecretStarSpawner = {}

function omm_secrets_radar_get_target()

    -- Secret star
    -- Prioritize the star if it's already spawned before all secrets are collected
    local secretStar = omm_hud_radar_get_star_object(sOmmSecretStarSpawner, { id_bhvStar, id_bhvStarSpawnCoordinates })
    if secretStar then
        return 2, secretStar.oPosX, secretStar.oPosY, secretStar.oPosZ
    end

    -- Nearest secret
    local secret = obj_get_nearest_object_with_behavior_id(m0.marioObj, id_bhvHiddenStarTrigger)
    if secret ~= nil then
        return 1, secret.oPosX, secret.oPosY, secret.oPosZ
    end

    -- Secret star spawner
    local secretStarSpawner = sOmmSecretStarSpawner.spawner
    if secretStarSpawner ~= nil and secretStarSpawner.oAction == 0 then
        return 2, secretStarSpawner.oPosX, secretStarSpawner.oPosY, secretStarSpawner.oPosZ
    end

    -- Nothing found
    return 0, 0, 0, 0
end

-----------------
-- Stars radar --
-----------------

local function omm_stars_radar_obj_is_star(obj)

    -- Not valid
    if not obj or obj.activeFlags == ACTIVE_FLAG_DEACTIVATED then
        return false
    end

    -- Not exclamation box
    if obj_has_behavior_id(obj, id_bhvExclamationBox) == 0 then
        return obj_is_star(obj)
    end

    -- Exclamation box already broken
    if obj.oAction ~= 2 then
        return false
    end

    local boxIndex = ((obj.oBehParams >> 16) & 0xFF)

    -- Support mods that override exclamation boxes
    if _G.CustomExclamationBox then
        for _, value in ipairs(_G.CustomExclamationBox.getContentsTable()) do
            if boxIndex == value[1] then
                return bhv_is_star(value[5])
            end
        end
        return false
    end

    -- Exclamation box behavior wasn't overriden
    for _, content in ipairs(get_exclamation_box_contents()) do
        if boxIndex == content.id then
            return bhv_is_star(content.behavior)
        end
    end

    return false
end

function omm_stars_radar_get_target()
    local stars = {
        [false] = { found = 0, x = 0, y = 0, z = 0, d = 100000 }, -- Not collected
        [true]  = { found = 0, x = 0, y = 0, z = 0, d = 100000 }, -- Collected
    }

    -- Spawned stars and exclamation boxes
    -- Prioritize stars that are not collected yet
    for _, objList in ipairs({ OBJ_LIST_GENACTOR, OBJ_LIST_LEVEL, OBJ_LIST_DEFAULT, OBJ_LIST_SURFACE }) do
        local obj = obj_get_first(objList)
        while obj ~= nil do
            if omm_stars_radar_obj_is_star(obj) then
                local dist = dist_between_objects(obj, m0.marioObj)
                local starNum = (obj.oBehParams >> 24) + 1
                local star = stars[omm_stars_is_collected(np0.currCourseNum, starNum)]
                if dist < star.d then
                    star.found = 2
                    star.x = obj.oPosX
                    star.y = obj.oPosY
                    star.z = obj.oPosZ
                    star.d = dist
                end
            end
            obj = obj_get_next(obj)
        end
    end

    -- Found?
    local star = stars[false].found ~= 0 and stars[false] or stars[true]
    return star.found, star.x, star.y, star.z
end

------------
-- Radars --
------------

local sOmmHudRadarCount = #sOmmHudTex.radar
local sOmmHudCurrentRadar = 0
local sOmmHudDisplayedRadar = -1
local sOmmHudRadarPrevAngle = 0
local sOmmHudRadarPrevX = 0
local sOmmHudRadarPrevY = 0
local sOmmHudRadarTimer = OMM_HUD_RADAR_TIMER_CYCLE_TOTAL

omm_hook_event(HOOK_ON_LEVEL_INIT, function ()
    omm_hud_radar_reset_star_spawner(sOmmRedCoinStarSpawner)
    omm_hud_radar_reset_star_spawner(sOmmSecretStarSpawner)

    sOmmHudCurrentRadar = 0
    sOmmHudDisplayedRadar = -1
    sOmmHudRadarPrevAngle = 0
    sOmmHudRadarPrevX = 0
    sOmmHudRadarPrevY = 0
    sOmmHudRadarTimer = OMM_HUD_RADAR_TIMER_CYCLE_TOTAL
end)

local function omm_render_hud_radar_get_target(radar)
    local radarData = sOmmHudTex.radar[radar + 1]
    if radarData then return _ENV[radarData.get_target]() end
    return 0, 0, 0, 0
end

local function omm_get_next_available_radar(currRadar)
    local radar = (currRadar + 1) % sOmmHudRadarCount
    for _ = 0, sOmmHudRadarCount - 1 do
        local type = omm_render_hud_radar_get_target(radar)
        if type ~= 0 then
            return radar
        end
        radar = (radar + 1) % sOmmHudRadarCount
    end
    return -1
end

local function omm_render_hud_radar(flags)

    -- Update star spawners
    omm_hud_radar_update_star_spawner(sOmmRedCoinStarSpawner, { id_bhvHiddenRedCoinStar, id_bhvBowserCourseRedCoinStar })
    omm_hud_radar_update_star_spawner(sOmmSecretStarSpawner, { id_bhvHiddenStar })

    local c = m0.area.camera
    if c and not is_game_paused() then

        -- Update current radar
        if (m0.controller.buttonPressed & omm_data_get_setting_buttons_radar(m0)) ~= 0 and sOmmHudDisplayedRadar ~= -1 then
            local r = omm_get_next_available_radar(sOmmHudDisplayedRadar)
            if r ~= -1 and r ~= sOmmHudDisplayedRadar then
                sOmmHudCurrentRadar = r
                play_sound(SOUND_MENU_CLICK_CHANGE_VIEW, mCamToObj)
            end
        end

        -- Render the first available radar, starting from the current one
        local prevRadar = sOmmHudDisplayedRadar
        sOmmHudDisplayedRadar = -1
        for i = 0, sOmmHudRadarCount - 1 do
            local radar = (sOmmHudCurrentRadar + i) % sOmmHudRadarCount
            local type, targetX, targetY, targetZ = omm_render_hud_radar_get_target(radar)
            if type ~= 0 then
                local radarData = sOmmHudTex.radar[radar + 1]

                -- Render icon
                local radarIcon = radarData[type]
                local radarIconSize = OMM_HUD_GLYPH_SIZE * radarIcon.size
                djui_hud_set_color(radarIcon.r, radarIcon.g, radarIcon.b, 0xFF)
                omm_hud_render_texture(
                    radarIcon[math_floor(get_global_timer() / 2) % radarIcon.count],
                    OMM_HUD_RADAR_X - radarIconSize / 2,
                    OMM_HUD_RADAR_Y - radarIconSize / 2,
                    radarIconSize, radarIconSize
                )

                -- Render height indicator
                if radar ~= prevRadar then
                    sOmmHudRadarTimer = OMM_HUD_RADAR_TIMER_CYCLE_TOTAL
                end
                local hdist = vec3f_dist({ x = m0.pos.x, y = 0, z = m0.pos.z }, { x = targetX, y = 0, z = targetZ })
                local ydist = targetY - m0.pos.y
                if sOmmHudRadarTimer > OMM_HUD_RADAR_TIMER_CYCLE_TOTAL and math.abs(ydist) > math.max(1000.0, hdist * 2) then
                    sOmmHudRadarTimer = 0
                end
                for k = 0, 2 do
                    local alpha = math.floor(0xFF * (
                        1.0 - math.abs(1.0 - relerp(sOmmHudRadarTimer,
                            k * OMM_HUD_RADAR_TIMER_CYCLE_NEXT,
                            k * OMM_HUD_RADAR_TIMER_CYCLE_NEXT + OMM_HUD_RADAR_TIMER_CYCLE_DURATION,
                            0.0, 2.0))
                    ))
                    local s = (6 + 2 * k) * OMM_HUD_GLYPH_SIZE / 10
                    local x = OMM_HUD_RADAR_X - (s / 2)
                    local y = OMM_HUD_RADAR_Y - (s / 2) - math.sign(ydist) * (8 + k * 3 + b2n[k == 2]) * OMM_HUD_GLYPH_SIZE / 10
                    djui_hud_set_color(radarData.color.r, radarData.color.g, radarData.color.b, alpha)
                    omm_hud_render_texture(
                        ydist < 0 and sOmmHudTex.radar.arrow_down or sOmmHudTex.radar.arrow_up,
                        x, y, s, s
                    )
                end
                sOmmHudRadarTimer = sOmmHudRadarTimer + 1

                -- Render arrow
                local angle = s16(atan2s(targetZ - m0.pos.z, targetX - m0.pos.x) - atan2s(m0.pos.z - c.pos.z, m0.pos.x - c.pos.x))
                local x = OMM_HUD_RADAR_X - OMM_HUD_RADAR_ARROW_SIZE / 2 + coss(angle + 0x4000) * OMM_HUD_RADAR_RADIUS
                local y = OMM_HUD_RADAR_Y - OMM_HUD_RADAR_ARROW_SIZE / 2 - sins(angle + 0x4000) * OMM_HUD_RADAR_RADIUS
                if radar ~= prevRadar then -- Skip interpolation if changing radars
                    sOmmHudRadarPrevAngle = angle
                    sOmmHudRadarPrevX = x
                    sOmmHudRadarPrevY = y
                end
                djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
                djui_hud_set_rotation_interpolated(sOmmHudRadarPrevAngle, 0.5, 0.5, angle, 0.5, 0.5)
                omm_hud_render_texture_interp(
                    radarData.arrow,
                    sOmmHudRadarPrevX, sOmmHudRadarPrevY, OMM_HUD_RADAR_ARROW_SIZE, OMM_HUD_RADAR_ARROW_SIZE,
                    x, y, OMM_HUD_RADAR_ARROW_SIZE, OMM_HUD_RADAR_ARROW_SIZE
                )
                djui_hud_set_rotation(0, 0, 0)
                sOmmHudRadarPrevAngle = angle
                sOmmHudRadarPrevX = x
                sOmmHudRadarPrevY = y
                sOmmHudDisplayedRadar = radar
                return
            end
        end
    end
end

-------------------
-- HUD constants --
-------------------

local OMM_SETTING_HUD_SIZE_TO_VALUE = {
    [OMM_SETTING_HUD_SIZE_SMALLEST] = 8,
    [OMM_SETTING_HUD_SIZE_SMALLER]  = 9,
    [OMM_SETTING_HUD_SIZE_SMALL]    = 10,
    [OMM_SETTING_HUD_SIZE_MEDIUM]   = 11,
    [OMM_SETTING_HUD_SIZE_LARGE]    = 12,
    [OMM_SETTING_HUD_SIZE_LARGER]   = 14,
    [OMM_SETTING_HUD_SIZE_LARGEST]  = 16,
}

local function omm_hud_update_constants()
    OMM_HUD_GLYPH_SIZE             = OMM_SETTING_HUD_SIZE_TO_VALUE[omm_data_get_setting_size(m0)] or 10
    OMM_HUD_MARGIN_LEFT            = OMM_HUD_GLYPH_SIZE * 1.2
    OMM_HUD_MARGIN_RIGHT           = OMM_HUD_GLYPH_SIZE * 1.2
    OMM_HUD_MARGIN_TOP             = OMM_HUD_GLYPH_SIZE * 1.2
    OMM_HUD_MARGIN_BOTTOM          = OMM_HUD_GLYPH_SIZE * 1.2
    OMM_HUD_NUMBER_OFFSET_X        = ((OMM_HUD_GLYPH_SIZE * 3) / 4)
    OMM_HUD_STAR_OFFSET_X          = ((OMM_HUD_GLYPH_SIZE * 9) / 8)
    OMM_HUD_OFFSET_Y               = ((OMM_HUD_GLYPH_SIZE * 5) / 4)
    OMM_HUD_VALUE_X                = (OMM_HUD_MARGIN_LEFT + ((OMM_HUD_GLYPH_SIZE * 5) / 4))
    OMM_HUD_SPARKLE_FRAME_DURATION = 2
    OMM_HUD_SPARKLE_SIZE           = OMM_HUD_GLYPH_SIZE * 1.8
    OMM_HUD_SPARKLE_OFFSET         = (OMM_HUD_GLYPH_SIZE - OMM_HUD_SPARKLE_SIZE) / 2
    OMM_HUD_POWER_METER_SIZE       = (OMM_HUD_GLYPH_SIZE * 0.8)
    OMM_HUD_RADAR_X                = OMM_HUD_GLYPH_SIZE * 3
    OMM_HUD_RADAR_Y                = 240 - OMM_HUD_GLYPH_SIZE * 2.7
    OMM_HUD_RADAR_ARROW_SIZE       = ((OMM_HUD_GLYPH_SIZE * 7) / 8)
    OMM_HUD_RADAR_RADIUS           = (((OMM_HUD_GLYPH_SIZE + OMM_HUD_RADAR_ARROW_SIZE) * 7) / 10)
end

---------
-- HUD --
---------

local sOmmHudRendering = false
local sOmmRomhackHudMode = false

local function hud_classic()
    if not sOmmRomhackHudMode then hud_show() end
    if _G.PersonalStarCounter ~= nil then
        _G.PersonalStarCounter.hide_star_counters(false)
    end
end

local function hud_none()
    hud_hide()
    if _G.PersonalStarCounter ~= nil then
        _G.PersonalStarCounter.hide_star_counters(true)
    end
end

local function hud_omm()
    sOmmHudRendering = true
    hud_none()
    local flags = hud_get_value(HUD_DISPLAY_FLAGS)
    if flags ~= HUD_DISPLAY_FLAGS_NONE then
        omm_hud_update_constants()
        djui_hud_set_resolution(RESOLUTION_N64)
        djui_hud_set_font(FONT_HUD)
        local sw = djui_hud_get_screen_width()
        omm_render_hud_power_meter(flags, sw)
        omm_render_hud_power_up(flags,
        omm_romhack_render_hud_purple_coin_count(flags,
        omm_render_hud_coin_count(flags,
        omm_render_hud_life_count(flags,
        omm_render_hud_star_count(flags, OMM_HUD_MARGIN_TOP)))))
        omm_render_hud_camera(flags, sw)
        omm_render_hud_radar(flags)
        omm_render_hud_timer(flags, sw)
    end
    sOmmHudRendering = false
end

local function omm_render_hud()
    local settingsHud = omm_data_get_setting_hud(m0)
    if settingsHud == OMM_SETTING_HUD_CLASSIC then hud_classic() end
    if settingsHud == OMM_SETTING_HUD_ODYSSEY then hud_omm() end
    if settingsHud == OMM_SETTING_HUD_VANISHING then hud_omm() end
    if settingsHud == OMM_SETTING_HUD_NONE then hud_none() end
end

omm_hook_event(HOOK_ON_HUD_RENDER_BEHIND, omm_render_hud)

-- Romhack custom HUD handling
if gOmmGameIsRomHack then
    local old_hud_hide = hud_hide
    local hasProcessedFirstHudHide = false

    -- Keep track of whether another mod is calling hud_hide()
    -- if other mods call this, it means they're going to render at the same time as us
    -- so disable OMM's HUD by default to assume the romhack's HUD is more useful for that romhack
    -- The user can re-enable OMM HUD if they want.
    -- Presets loaded at startup ignore this behavior.
    local function custom_hud_hide()
        old_hud_hide()

        if not gOmmIsNetworkLoaded then return end
        if sOmmHudRendering then return end
        if get_romhack_mod() ~= get_active_mod() then return end

        sOmmRomhackHudMode = true -- Enable safe mode to not mess with classic hud
        _G.hud_hide = old_hud_hide -- Restore hud_hide

        if hasProcessedFirstHudHide then return end
        hasProcessedFirstHudHide = true

        if not gOmmPresetLoaded then
            omm_data_set_setting(OMM_SETTING_HUD, OMM_SETTING_HUD_CLASSIC) -- Disable OMM HUD
        end
    end

    _G.hud_hide = custom_hud_hide -- Override hud_hide

    -- Seize control over the romhack's HUD
    local function func_disable(origFunc_f, ...)
        if not sOmmHudRendering and get_romhack_mod() == get_active_mod() and omm_data_get_setting_hud(m0) ~= OMM_SETTING_HUD_CLASSIC then
            return
        end
        origFunc_f(...)
    end
    override_functions(func_disable,

        -- Functions to override (only necessary ones that actually draw)
        "djui_hud_render_texture",
        "djui_hud_print_text",
        "hud_render_power_meter_interpolated"
    )
end
