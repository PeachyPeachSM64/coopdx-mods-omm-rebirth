gOmmMenuInputs = 0

local OMM_MENU_PAUSE_TEXT_SETTINGS = "Press the %s to open the OMM Settings menu."
local OMM_MENU_PAUSE_TEXT_STARS = "Hold the %s to show the levels stars."

local sOmmMenuInputDown = 0
local sOmmMenuInputHold = false
local sOmmMenuInputTimer = 0
local sOmmMenuOpen = {}

local m0 = gMarioStates[0]

function omm_menu_can_open()
    return is_game_paused() and not djui_hud_is_pause_menu_created() and m0.action ~= ACT_EXIT_LAND_SAVE_DIALOG
end

function omm_menu_is_open(menu)
    if menu then
        if sOmmMenuOpen[menu] ~= nil then
            return sOmmMenuOpen[menu]
        end
        return false
    end
    for _, open in pairs(sOmmMenuOpen) do
        if open then return true end
    end
    return false
end

function omm_menu_open(menu, ignorePause)
    if not ignorePause and is_game_paused() then return false end
    for i, open in pairs(sOmmMenuOpen) do
        if open then
            if i == menu then
                sOmmMenuOpen[menu] = false
            end
            return false
        end
    end
    sOmmMenuOpen[menu] = true
    return true
end

-- Called by omm_mario_action_cancel in 'mario-hooks-cancel.lua' during HOOK_BEFORE_MARIO_UPDATE
function omm_menu_get_inputs()
    if not is_game_paused() and omm_menu_is_open(nil) then
        local mController = gMarioStates[0].controller
        local inputU = (mController.stickY >  60) or (mController.buttonDown & U_JPAD) ~= 0
        local inputD = (mController.stickY < -60) or (mController.buttonDown & D_JPAD) ~= 0
        local inputL = (mController.stickX < -60) or (mController.buttonDown & L_JPAD) ~= 0
        local inputR = (mController.stickX >  60) or (mController.buttonDown & R_JPAD) ~= 0
        local inputs = mController.buttonDown & (mController.buttonDown ~ sOmmMenuInputDown)

        -- Store inputs as a number for later use
        sOmmMenuInputDown = mController.buttonDown
        sOmmMenuInputTimer = sOmmMenuInputTimer - 1
        if not inputU and not inputD and not inputL and not inputR then
            sOmmMenuInputHold = false
            sOmmMenuInputTimer = 0
        elseif sOmmMenuInputTimer <= 0 then
            inputs = inputs + if_then_else(inputU, OMM_MENU_INPUT_UP, 0)
            inputs = inputs + if_then_else(inputD, OMM_MENU_INPUT_DOWN, 0)
            inputs = inputs + if_then_else(inputL, OMM_MENU_INPUT_LEFT, 0)
            inputs = inputs + if_then_else(inputR, OMM_MENU_INPUT_RIGHT, 0)
            if not sOmmMenuInputHold then
                sOmmMenuInputTimer = 10
                sOmmMenuInputHold = true
            else
                sOmmMenuInputTimer = 3
            end
        end
        gOmmMenuInputs = inputs

        -- Disable Mario controls
        mController.rawStickX = 0
        mController.rawStickY = 0
        mController.stickX = 0
        mController.stickY = 0
        mController.stickMag = 0
        mController.buttonPressed = 0
        mController.buttonDown = 0
        mController.extStickX = 0
        mController.extStickY = 0
    else
        gOmmMenuInputs = 0
        sOmmMenuInputDown = 0
        sOmmMenuInputHold = false
        sOmmMenuInputTimer = 0
    end
end

local function omm_menu_on_hud_render()
    if omm_menu_can_open() then
        djui_hud_set_resolution(RESOLUTION_N64)
        djui_hud_set_font(FONT_NORMAL)
        djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)

        local screen_w = djui_hud_get_screen_width()
        local screen_h = djui_hud_get_screen_height()
        local text_size = 0.25
        local pause_texts = { string.format(OMM_MENU_PAUSE_TEXT_SETTINGS, BUTTON_STRINGS[omm_data_get_setting_buttons_settings(m0)].info) }
        if not gOmmDisableFeatures.starsDisplay and omm_get_game_data().levelStars then
            pause_texts[#pause_texts+1] = string.format(OMM_MENU_PAUSE_TEXT_STARS, BUTTON_STRINGS[omm_data_get_setting_buttons_stars(m0)].info)
        end

        for i, text in ipairs(pause_texts) do
            local text_x = (screen_w - text_size * djui_hud_measure_text(text)) / 2
            local text_y = (screen_h - 8 - (32 * text_size) * (#pause_texts - i + 1))

            djui_hud_print_text(text, text_x, text_y, text_size)
        end
    end
end

omm_hook_event(HOOK_ON_HUD_RENDER, omm_menu_on_hud_render)
