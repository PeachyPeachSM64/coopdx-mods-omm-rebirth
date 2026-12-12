-- Local variables for globally defined variables and functions --
local coss, b2n, if_then_else =
      coss, b2n, if_then_else
local play_sound = play_sound
local djui_hud_set_resolution = djui_hud_set_resolution
local djui_hud_set_font = djui_hud_set_font
local djui_hud_set_color = djui_hud_set_color
local djui_hud_get_screen_width = djui_hud_get_screen_width
local djui_hud_measure_text = djui_hud_measure_text
local djui_hud_print_text = djui_hud_print_text
local djui_hud_render_rect = djui_hud_render_rect
local omm_hud_render_texture = omm_hud_render_texture
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]
local mCamToObj = m0.marioObj.header.gfx.cameraToObject

local sOmmStarsMenuLayout = {
    { { type = 1, course = COURSE_BOB, level = LEVEL_BOB }, { type = 1, course = COURSE_BITDW,    level = LEVEL_BITDW  } },
    { { type = 1, course = COURSE_WF,  level = LEVEL_WF  }, { type = 1, course = COURSE_BITFS,    level = LEVEL_BITFS  } },
    { { type = 1, course = COURSE_JRB, level = LEVEL_JRB }, { type = 1, course = COURSE_BITS,     level = LEVEL_BITS   } },
    { { type = 1, course = COURSE_CCM, level = LEVEL_CCM }, { type = 0                                                 } },
    { { type = 1, course = COURSE_BBH, level = LEVEL_BBH }, { type = 1, course = COURSE_TOTWC,    level = LEVEL_TOTWC  } },
    { { type = 1, course = COURSE_HMC, level = LEVEL_HMC }, { type = 1, course = COURSE_COTMC,    level = LEVEL_COTMC  } },
    { { type = 1, course = COURSE_LLL, level = LEVEL_LLL }, { type = 1, course = COURSE_VCUTM,    level = LEVEL_VCUTM  } },
    { { type = 1, course = COURSE_SSL, level = LEVEL_SSL }, { type = 0                                                 } },
    { { type = 1, course = COURSE_DDD, level = LEVEL_DDD }, { type = 1, course = COURSE_PSS,      level = LEVEL_PSS    } },
    { { type = 1, course = COURSE_SL,  level = LEVEL_SL  }, { type = 1, course = COURSE_SA,       level = LEVEL_SA     } },
    { { type = 1, course = COURSE_WDW, level = LEVEL_WDW }, { type = 1, course = COURSE_WMOTR,    level = LEVEL_WMOTR  } },
    { { type = 1, course = COURSE_TTM, level = LEVEL_TTM }, { type = 0                                                 } },
    { { type = 1, course = COURSE_THI, level = LEVEL_THI }, { type = 1, course = COURSE_CAKE_END, level = LEVEL_ENDING } },
    { { type = 1, course = COURSE_TTC, level = LEVEL_TTC }, { type = 1, course = COURSE_NONE,     level = LEVEL_NONE   } },
    { { type = 1, course = COURSE_RR,  level = LEVEL_RR  }, { type = 2                                                 } },
}

local sOmmStarsMenuTex = {
    wing   = get_texture_info("omm_tex_cap_w"),
    metal  = get_texture_info("omm_tex_cap_m"),
    vanish = get_texture_info("omm_tex_cap_v"),
    key    = get_texture_info("omm_tex_key"),
    slash  = get_texture_info("omm_tex_hud_slash"),
    coin   = get_texture_info("omm_tex_hud_coin"),
}

----------
-- Menu --
----------

local sOmmStarsMenuOpen = OMM_STARS_MENU_CLOSED

function omm_stars_menu_toggle()
    if gOmmDisableFeatures.starsDisplay or not omm_get_game_data().levelStars then
        djui_chat_message_create("\\#FF4000\\Stars display is not available.\\#FFFFFF\\")
        return true
    end
    if omm_menu_open("stars") then
        sOmmStarsMenuOpen = OMM_STARS_MENU_OPEN
        play_sound(OMM_MENU_SOUND_MOVE, mCamToObj)
    elseif sOmmStarsMenuOpen ~= OMM_STARS_MENU_CLOSED then
        sOmmStarsMenuOpen = OMM_STARS_MENU_CLOSED
        m0.controller.buttonDown = (A_BUTTON | B_BUTTON | START_BUTTON) -- To not punch/pause when exiting the menu
        play_sound(OMM_MENU_SOUND_DONE, mCamToObj)
    end
    return true
end

local function omm_stars_menu_save_file_get_total_coin_score(fileIndex)
    local coinCount = 0
    for courseIndex = COURSE_NONE - 1, COURSE_CAKE_END - 1 do
        coinCount = coinCount + save_file_get_course_coin_score(fileIndex, courseIndex)
    end
    return coinCount
end

local function omm_stars_menu_render_stars(x, y, stars, course, areaIndex, numStars, maxStars)
    for star = 1, omm_stars_get_max_stars_per_level() do
        if (stars[star] & (1 << areaIndex)) ~= 0 then
            local collected = omm_stars_is_collected(course, star)
            local tex, r, g, b = omm_hud_get_star_texture_and_color(course, collected)
            djui_hud_set_color(r, g, b, 0xFF)
            omm_hud_render_texture(tex, x, y, 8, 8)
            numStars = numStars + b2n[collected]
            maxStars = maxStars + 1
            x = x + 8
        end
    end
    return numStars, maxStars, x
end

local function omm_stars_menu_render_flag(x, y, flag)
    local i = 0xFF * b2n[(save_file_get_flags() & flag) ~= 0]
    djui_hud_set_color(i, i, i, 0xFF)
    if flag == SAVE_FLAG_HAVE_WING_CAP then
        omm_hud_render_texture(sOmmStarsMenuTex.wing, x, y, 8, 8)
    elseif flag == SAVE_FLAG_HAVE_METAL_CAP then
        omm_hud_render_texture(sOmmStarsMenuTex.metal, x, y, 8, 8)
    elseif flag == SAVE_FLAG_HAVE_VANISH_CAP then
        omm_hud_render_texture(sOmmStarsMenuTex.vanish, x, y, 8, 8)
    elseif flag == (SAVE_FLAG_HAVE_KEY_1 | SAVE_FLAG_UNLOCKED_BASEMENT_DOOR) or flag == (SAVE_FLAG_HAVE_KEY_2 | SAVE_FLAG_UNLOCKED_UPSTAIRS_DOOR) then
        omm_hud_render_texture(sOmmStarsMenuTex.key, x, y, 8, 8)
    end
    djui_hud_set_font(FONT_NORMAL)
end

local function omm_stars_menu_render_line(x, y, layout)
    local areaIndex = np0.currAreaIndex
    local numStars, maxStars = 0, 0

    -- Stars
    if layout.type == 1 then
        local stars = omm_get_level_stars(layout.level, areaIndex)
        if stars ~= nil then

            -- Display a box to highlight the current course
            if layout.course == np0.currCourseNum then
                local box_a = 0x20 + ((coss(m0.marioObj.oTimer * 0x800) + 1) * 0x20)
                djui_hud_set_color(0xFF, 0xFF, 0x40, box_a)
                djui_hud_render_rect(x - 2, y - 2, 144 + ((omm_stars_get_max_stars_per_level() - 7) * 8), 12)
            end

            -- Display course name and stars
            local text = if_then_else(layout.course == COURSE_NONE, "CASTLE STARS", get_level_name_ascii(layout.course, layout.level, areaIndex, 1))
            djui_hud_set_color(0x00, 0x00, 0x00, 0xFF)
            djui_hud_print_text(text, x + 1, y + 1, 0.25)
            djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
            djui_hud_print_text(text, x, y, 0.25)
            numStars, maxStars, x = omm_stars_menu_render_stars(x + 84, y, stars, layout.course, areaIndex, numStars, maxStars)
        end

    -- Caps and Bowser keys
    elseif layout.type == 2 then
        local text = "CAPS AND BOWSER KEYS"
        djui_hud_set_color(0x00, 0x00, 0x00, 0xFF)
        djui_hud_print_text(text, x + 1, y + 1, 0.25)
        djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
        djui_hud_print_text(text, x, y, 0.25)
        omm_stars_menu_render_flag(x + 84, y, SAVE_FLAG_HAVE_WING_CAP)
        omm_stars_menu_render_flag(x + 92, y, SAVE_FLAG_HAVE_METAL_CAP)
        omm_stars_menu_render_flag(x + 100, y, SAVE_FLAG_HAVE_VANISH_CAP)
        omm_stars_menu_render_flag(x + 108, y, SAVE_FLAG_HAVE_KEY_1 | SAVE_FLAG_UNLOCKED_BASEMENT_DOOR)
        omm_stars_menu_render_flag(x + 116, y, SAVE_FLAG_HAVE_KEY_2 | SAVE_FLAG_UNLOCKED_UPSTAIRS_DOOR)
    end

    return numStars, maxStars
end

local function omm_stars_menu_update()
    if omm_menu_is_open("stars") then

        -- Process inputs
        local inputs = gOmmMenuInputs
        if (inputs & (A_BUTTON | B_BUTTON | START_BUTTON)) ~= 0 then -- Quit
            omm_stars_menu_toggle()
            return
        end

        -- Render
        djui_hud_set_resolution(RESOLUTION_N64)
        local screen_w = djui_hud_get_screen_width()
        local settings_h = 176

        -- Background
        djui_hud_set_color(0x00, 0x00, 0x00, 0xE0)
        djui_hud_render_rect(-1, -1, screen_w + 3, 242)

        -- OMM stars
        djui_hud_set_font(FONT_HUD)
        djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
        local title_text = "OMM STARS"
        local title_x = (screen_w - djui_hud_measure_text(title_text)) / 2
        local title_y = (((250 - settings_h) / 2) - 16) / 2
        djui_hud_print_text(title_text, title_x, title_y, 1)

        -- Courses and stars
        local numStars, maxStars = 0, 0
        djui_hud_set_font(FONT_NORMAL)
        for i, line in ipairs(sOmmStarsMenuLayout) do
            for j, column in ipairs(line) do
                local x = (screen_w / 2 - 152) + 164 * (j - 1)
                local y = (262 - settings_h) / 2 + 12 * (i - 1)
                local n, m = omm_stars_menu_render_line(x, y, column)
                numStars = numStars + n
                maxStars = maxStars + m
            end
        end
        maxStars = omm_level_stars_all_parsed()

        -- Set up stars and coins counters
        local counterY = title_y + 10
        djui_hud_set_font(FONT_HUD)

        -- Star counter
        local starsX = screen_w / 2 - 90
        local starTex, r, g, b = omm_hud_get_star_texture_and_color(COURSE_NONE, true)
        djui_hud_set_color(r, g, b, 0xFF)
        omm_hud_render_texture(starTex, starsX - 66, counterY, 16, 16)
        djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
        omm_render_number(starsX - 46, counterY, 16, 12, 0xFF, 0xFF, 0xFF, 0xFF, numStars, 3, true)
        omm_hud_render_texture(sOmmStarsMenuTex.slash, starsX - 8, counterY + 6, 10, 10)
        omm_render_number(starsX, counterY + 6, 10, 8, 0xFF, 0xFF, 0xFF, 0xFF, maxStars, 3, true)

        -- Coin counter
        local coinsX = screen_w / 2 + 70
        omm_hud_render_texture(sOmmStarsMenuTex.coin, coinsX, counterY, 16, 16)
        omm_render_number(coinsX + 18, counterY, 16, 12, 0xFF, 0xFF, 0xFF, 0xFF, omm_stars_menu_save_file_get_total_coin_score(get_current_save_file_num() - 1), 5, true)
    end
end

local function omm_stars_menu_toggle_during_pause()
    if omm_menu_can_open() and m0.controller and not gOmmDisableFeatures.starsDisplay and omm_get_game_data().levelStars then
        local ldown = (m0.controller.buttonDown & omm_data_get_setting_buttons_stars(m0)) ~= 0
        if omm_menu_is_open("stars") ~= ldown then
            if omm_menu_open("stars", true) then
                sOmmStarsMenuOpen = OMM_STARS_MENU_PAUSE
            elseif sOmmStarsMenuOpen ~= OMM_STARS_MENU_CLOSED then
                sOmmStarsMenuOpen = OMM_STARS_MENU_CLOSED
            end
        end
    elseif sOmmStarsMenuOpen == OMM_STARS_MENU_PAUSE and not omm_menu_open("stars", true) then
        sOmmStarsMenuOpen = OMM_STARS_MENU_CLOSED
    end
end

omm_hook_event(HOOK_ON_HUD_RENDER, omm_stars_menu_update)
omm_hook_event(HOOK_UPDATE, omm_stars_menu_toggle_during_pause)
