-- Local variables for globally defined variables and functions --
local math_max, math_floor, math_sqrt, coss, b2n, if_then_else, clamp =
      math.max, math.floor, math.sqrt, coss, b2n, if_then_else, clamp
local pairs = pairs
local play_sound = play_sound
local network_is_server = network_is_server
local djui_hud_set_resolution = djui_hud_set_resolution
local djui_hud_set_font = djui_hud_set_font
local djui_hud_set_color = djui_hud_set_color
local djui_hud_get_screen_width = djui_hud_get_screen_width
local djui_hud_measure_text = djui_hud_measure_text
local djui_hud_print_text = djui_hud_print_text
local djui_hud_render_rect = djui_hud_render_rect
------------------------------------------------------------------

local m0 = gMarioStates[0]

-----------
-- Menus --
-----------

local function omm_settings_menu_get_button_choices(buttonsAllowed, infoFormat)
    local choices = {}
    for _, button in ipairs(buttonsAllowed) do
        choices[#choices+1] = {
            value = button,
            name = BUTTON_STRINGS[button].name,
            info = infoFormat:format(BUTTON_STRINGS[button].info),
        }
    end
    return choices
end

local sOmmSettingsButtonsMenu = {
title = "BUTTONS",
{
    name    = "Cappy",
    onoff   = false,
    setting = OMM_SETTING_BUTTON_CAPPY,
    choices = omm_settings_menu_get_button_choices(ALL_BUTTONS, "Throw Cappy with the %s."),
},
{
    name    = "Spin",
    onoff   = false,
    setting = OMM_SETTING_BUTTON_SPIN,
    choices = omm_settings_menu_get_button_choices(ALL_BUTTONS, "Make Mario spin with the %s."),
},
{
    name    = "Objects radar",
    onoff   = false,
    setting = OMM_SETTING_BUTTON_RADAR,
    choices = omm_settings_menu_get_button_choices(ALL_BUTTONS, "Cycle through the objects radars with the %s."),
},
{
    name    = "Settings menu",
    onoff   = false,
    setting = OMM_SETTING_BUTTON_SETTINGS,
    choices = omm_settings_menu_get_button_choices(ALL_BUTTONS, "Open the Settings menu with the %s."),
},
{
    name    = "Stars display",
    onoff   = false,
    setting = OMM_SETTING_BUTTON_STARS,
    choices = omm_settings_menu_get_button_choices(ALL_BUTTONS, "Display level stars by holding the %s."),
},
}

local sOmmSettingsMainMenu = {
{
    name    = "Moveset",
    onoff   = false,
    setting = OMM_SETTING_MOVESET,
    choices = {
        { value = OMM_SETTING_MOVESET_CLASSIC, name = "Classic", info = "Play with the classic SM64 moveset." },
        { value = OMM_SETTING_MOVESET_ODYSSEY, name = "Odyssey", info = "Play with the Odyssey moveset." },
    },
},
{
    name    = "Cappy",
    onoff   = false,
    setting = OMM_SETTING_CAPPY,
    choices = {
        { value = OMM_SETTING_CAPPY_NONE,   name = "None",   info = "You can't throw Cappy." },
        { value = OMM_SETTING_CAPPY_PLAYER, name = "Player", info = "Only you can interact with your Cappy." },
        { value = OMM_SETTING_CAPPY_BOUNCE, name = "Bounce", info = "Other players can bounce on your Cappy." },
        { value = OMM_SETTING_CAPPY_DAMAGE, name = "Damage", info = "You can damage other players with your Cappy." },
    },
},
{
    name    = "Player interaction",
    onoff   = false,
    setting = OMM_SETTING_PLAYER,
    choices = {
        { value = OMM_SETTING_PLAYER_NONE,  name = "None",  info = "Players don't interact with each other." },
        { value = OMM_SETTING_PLAYER_SOLID, name = "Solid", info = "Players can interact or attack each other." },
        { value = OMM_SETTING_PLAYER_PVP,   name = "PvP",   info = "Players can interact or attack each other. Knockback is slightly increased and attacks deal damage." },
    },
},
{
    name    = "Damage",
    onoff   = false,
    setting = OMM_SETTING_DAMAGE,
    choices = {
        { value = OMM_SETTING_DAMAGE_WEAK,   range = {                                       max = OMM_SETTING_DAMAGE_MEDIUM - 10 }, name = "Weak",   info = "Weak knockback. If Cappy setting is set to 'Damage', Cappy deals 1 damage to other players." },
        { value = OMM_SETTING_DAMAGE_MEDIUM, range = { min = OMM_SETTING_DAMAGE_MEDIUM - 10, max = OMM_SETTING_DAMAGE_HIGH - 20   }, name = "Medium", info = "Medium knockback. If Cappy setting is set to 'Damage', Cappy deals 2 damage to other players." },
        { value = OMM_SETTING_DAMAGE_HIGH,   range = { min = OMM_SETTING_DAMAGE_HIGH - 20                                         }, name = "High",   info = "High knockback. If Cappy setting is set to 'Damage', Cappy deals 3 damage to other players." },
    },
},
{
    name    = "Stars",
    onoff   = false,
    setting = OMM_SETTING_STARS,
    choices = {
        { value = OMM_SETTING_STARS_CLASSIC,  name = "Classic",  info = "Players leave the level after dying or collecting a star." },
        { value = OMM_SETTING_STARS_ODYSSEY,  name = "Odyssey",  info = "Dying warps players back to the start of the level. Players stay in the level after collecting a star." },
        { value = OMM_SETTING_STARS_NON_STOP, name = "Non-Stop", info = "Dying warps players back to the start of the level. Collecting a star doesn't stop players." },
    },
},
{
    name    = "Power-ups",
    onoff   = false,
    setting = OMM_SETTING_POWER_UPS,
    choices = {
        { value = OMM_SETTING_POWER_UPS_CLASSIC,  name = "Classic",  info = "Play with the classic Wing, Vanish and Metal caps." },
        { value = OMM_SETTING_POWER_UPS_IMPROVED, name = "Improved", info = "Play with more powerful versions of the Wing, Vanish and Metal caps." },
    },
},
{
    name    = "Bubble on death",
    onoff   = true,
    setting = OMM_SETTING_BUBBLE,
    choices = {
        { value = OMM_SETTING_BUBBLE_OFF, info = "Dying puts the player back at the start of the level or ejects them from it." },
        { value = OMM_SETTING_BUBBLE_ON,  info = "Dying puts the player in a bubble. Other players can pop the bubble to heal the player." },
    },
},
{
    name    = "SMO Animations",
    onoff   = true,
    setting = OMM_SETTING_ANIMS,
    choices = {
        { value = OMM_SETTING_ANIMS_OFF, info = "Only use Super Mario 64 animations." },
        { value = OMM_SETTING_ANIMS_ON,  info = "Replace some of the player's animations by Super Mario Odyssey animations." },
    },
},
{
    name    = "HUD",
    onoff   = false,
    setting = OMM_SETTING_HUD,
    choices = {
        { value = OMM_SETTING_HUD_CLASSIC,   name = "Classic",   info = "Classic Super Mario 64 HUD." },
        { value = OMM_SETTING_HUD_ODYSSEY,   name = "Odyssey",   info = "Modern HUD inspired by Super Mario Odyssey." },
        { value = OMM_SETTING_HUD_VANISHING, name = "Vanishing", info = "Modern HUD inspired by Super Mario Odyssey. Fade out while Mario is moving." },
        { value = OMM_SETTING_HUD_NONE,      name = "None",      info = "Hide all HUD elements." },
    },
},
{
    name    = "HUD Size",
    onoff   = false,
    setting = OMM_SETTING_HUD_SIZE,
    choices = {
        { value = OMM_SETTING_HUD_SIZE_SMALLEST, name = "Smallest", info = "Smallest HUD size." },
        { value = OMM_SETTING_HUD_SIZE_SMALLER,  name = "Smaller",  info = "Smaller HUD size." },
        { value = OMM_SETTING_HUD_SIZE_SMALL,    name = "Small",    info = "Small HUD size." },
        { value = OMM_SETTING_HUD_SIZE_MEDIUM,   name = "Medium",   info = "Medium HUD size." },
        { value = OMM_SETTING_HUD_SIZE_LARGE,    name = "Large",    info = "Large HUD size." },
        { value = OMM_SETTING_HUD_SIZE_LARGER,   name = "Larger",   info = "Larger HUD size." },
        { value = OMM_SETTING_HUD_SIZE_LARGEST,  name = "Largest",  info = "Largest HUD size." },
    },
},
{
    name    = "Colored Stars",
    onoff   = true,
    setting = OMM_SETTING_COLORED_STARS,
    choices = {
        { value = OMM_SETTING_COLORED_STARS_OFF, info = "All stars are regular stars." },
        { value = OMM_SETTING_COLORED_STARS_ON,  info = "Each level gets its own glowing colored star." },
    },
},
{
    name    = "Camera",
    onoff   = true,
    setting = OMM_SETTING_CAMERA,
    choices = {
        { value = OMM_SETTING_CAMERA_OFF, info = "Keep the Super Mario 64 Lakitu camera." },
        { value = OMM_SETTING_CAMERA_ON,  info = "Replace the Lakitu camera by a modern game camera designed to be more comfortable." },
    },
},
{
    name    = "Sparklies",
    host    = false,
    onoff   = true,
    choices = {
        { value = OMM_SETTING_OFF, info = "Hide contributor Sparklies." },
        { value = OMM_SETTING_ON, info = "Spawn contributor Sparklies." },
    },
    visible_f = function (self)
        return gOmmIsContributor
    end,
    get_f = function (self)
        if not gOmmIsContributor then return 0 end
        return b2n[gOmmSparklyShow]
    end,
    set_f = function (self, i)
        if not gOmmIsContributor then return end
        gOmmSparklyShow = i == 2
        omm_apply_contributor_id()
    end,
},
{
    name = "Buttons",
    info = "Configure custom controls.",
    menu = sOmmSettingsButtonsMenu
},
{
    name = omm_presets_get_menu_name(),
    info = "Save, load or delete custom settings presets.",
    menu = omm_presets_create_menu()
},
}

-------------
-- Options --
-------------

local function omm_settings_flatten(menu)
    local settings = {}
    for _, opt in ipairs(menu) do
        if opt.menu then
            local subsettings = omm_settings_flatten(opt.menu)
            for _, subsetting in ipairs(subsettings) do
                settings[#settings+1] = subsetting
            end
        elseif not opt.button_f then
            settings[#settings+1] = opt
        end
    end
    return settings
end

gOmmSettingsMenuOptions = omm_settings_flatten(sOmmSettingsMainMenu)

-- Save/load indices instead of values
-- Better for bounds checking

local function omm_settings_get_opt(setting)
    for _, opt in pairs(gOmmSettingsMenuOptions) do
        if opt.setting == setting then
            return opt
        end
    end
    return nil
end

local function omm_settings_get_index(opt, value)
    for i, choice in pairs(opt.choices) do -- Make sure the value is valid
        if (choice.value == value or (choice.range ~= nil and
            (choice.range.min == nil or value >= choice.range.min) and
            (choice.range.max == nil or value < choice.range.max))
        ) then
            return i
        end
    end
    return nil
end

function omm_settings_value_to_index(setting, value)
    local opt = omm_settings_get_opt(setting)
    if opt then
        return omm_settings_get_index(opt, value)
    end
    return nil
end

function omm_settings_index_to_value(setting, index)
    local opt = omm_settings_get_opt(setting)
    if opt and index >= 1 and index <= #opt.choices then
        return opt.choices[index].value
    end
    return nil
end

-----------
-- Utils --
-----------

local function omm_settings_print(opt, i, showInfo)
    local msg = "\\#FFFF80\\OMM: " .. opt.name .. "\\#FFFFFF\\"
    if opt.onoff then
        if opt.choices[i].value == OMM_SETTING_ON then
            msg = msg .. " is \\#00C000\\enabled\\#FFFFFF\\."
        else
            msg = msg .. " is \\#FF4000\\disabled\\#FFFFFF\\."
        end
    else
        msg = msg .. " is set to \\#00C0FF\\" .. opt.choices[i].name .. "\\#FFFFFF\\."
        if showInfo and opt.choices[i].info ~= nil then
            msg = msg .. "\n" .. opt.choices[i].info
        end
    end
    djui_chat_message_create(msg)
end

function omm_settings_is_host_only(opt)
    if opt.host ~= nil then return opt.host end
    return opt.setting and gOmmSettings[opt.setting].host or false
end

local function omm_settings_get_server_setting(opt)
    if opt.server ~= nil then return opt.server end
    return opt.setting and gOmmSettings[opt.setting].server or nil
end

local function omm_settings_set(opt, i)
    if omm_settings_is_host_only(opt) and not network_is_server() then
        djui_chat_message_create("OMM " .. opt.name .. ": \\#FF8000\\Only the host can change this setting.")
        return
    end
    local choice = opt.choices[i]
    omm_data_set_setting(opt.setting, choice.value)
    if not omm_settings_get_server_setting(opt) then
        mod_storage_save(opt.setting, tostring(i))
        omm_settings_print(opt, i, true)
    end
end

local function omm_settings_on_change(opt, oldValue, newValue)
    if oldValue ~= newValue then
        omm_data_set_setting(opt.setting, newValue) -- Needed for syncing the server settings
        omm_settings_print(opt, omm_settings_get_index(opt, newValue), true)
    end
end

local function omm_settings_load(m)
    gOmmIsNetworkLoaded = true
    if not m or m.playerIndex == 0 then

        -- Load settings from mod storage
        for _, opt in pairs(gOmmSettingsMenuOptions) do

            -- Don't load server settings
            if opt.setting and not omm_settings_get_server_setting(opt) then

                -- Don't load host only settings if player is not the host
                if network_is_server() or not omm_settings_is_host_only(opt) then
                    local i = tonumber(mod_storage_load(opt.setting))
                    if i ~= nil and i >= 1 and i <= #opt.choices then
                        omm_data_set_setting(opt.setting, opt.choices[i].value)
                    end
                end
            end
        end

        -- Try to load preset
        local presetName = omm_presets_get_mod_name()
        if presetName and omm_presets_load(presetName) then
            djui_chat_message_create("\\#08f\\Preset loaded: \\#ddd\\" .. presetName .. "\\#ddd\\")
            play_sound(OMM_MENU_SOUND_DONE, gGlobalSoundSource)
            gOmmPresetLoaded = true
        end
    end
end

local function omm_settings_update()

    -- Force settings if needed
    for setting, value in pairs(gOmmSettingForceValues) do
        if omm_data_get_setting(0, setting) ~= value then
            omm_data_set_setting(setting, value)
        end
    end

    -- Sync OMM host settings with server settings
    if network_is_server() then
        for _, opt in pairs(gOmmSettingsMenuOptions) do
            local serverSetting = omm_settings_get_server_setting(opt)
            if serverSetting ~= nil then
                omm_data_set_setting(opt.setting, gServerSettings[serverSetting])
            end
        end
    end
end

-- load settings at the right time
if network_is_server() then
    omm_hook_event(HOOK_ON_PLAYER_CONNECTED, omm_settings_load)
else
    omm_hook_event(HOOK_JOINED_GAME, omm_settings_load)
end

omm_hook_event(HOOK_UPDATE, omm_settings_update)

-----------
-- Hooks --
-----------

for _, opt in pairs(gOmmSettingsMenuOptions) do
    if opt.setting and omm_settings_is_host_only(opt) then
        hook_on_sync_table_change(gGlobalSyncTable, "ommSetting_" .. opt.setting, opt, omm_settings_on_change)
    end
end

----------
-- Menu --
----------

local sOmmSettingsCurrMenu = nil
local sOmmSettingsMenuIndex = 0

local function omm_settings_refresh_menu()

    -- Recreate the Presets menu
    local presetsMenu = sOmmSettingsMainMenu[#sOmmSettingsMainMenu]
    presetsMenu.name = omm_presets_get_menu_name()
    presetsMenu.menu = omm_presets_create_menu()
    presetsMenu.menu.prevMenu = sOmmSettingsMainMenu
    presetsMenu.menu.prevIndex = #sOmmSettingsMainMenu - 1

    -- No need to recreate gOmmSettingsMenuOptions,
    -- presets are not settings
end

function omm_settings_menu_toggle()
    if omm_menu_open("settings") then
        omm_settings_refresh_menu()
        for _, opt in pairs(gOmmSettingsMenuOptions) do
            if not opt.visible_f or opt:visible_f() then
                local value = opt.get_f and opt:get_f() or omm_data_get_setting(0, opt.setting)
                local i = omm_settings_get_index(opt, value)
                if i ~= nil then
                    opt.currChoice = i
                    opt.prevChoice = i
                else
                    opt.currChoice = 1
                    opt.prevChoice = 0
                end
                opt.numChoices = if_then_else(opt.onoff, 2, #opt.choices)
            end
        end
        sOmmSettingsCurrMenu = sOmmSettingsMainMenu
        sOmmSettingsCurrMenu.prevMenu = nil
        omm_menu_get_inputs() -- Consume inputs for this frame
        gOmmMenuInputs = 0
        play_sound(OMM_MENU_SOUND_MOVE, gGlobalSoundSource)
    else
        if sOmmSettingsCurrMenu ~= nil then
            for _, opt in pairs(gOmmSettingsMenuOptions) do
                if opt.currChoice ~= opt.prevChoice then
                    (opt.set_f or omm_settings_set)(opt, opt.currChoice)
                end
            end
            m0.controller.buttonDown = (B_BUTTON | START_BUTTON) -- To not punch/pause when exiting the menu
            play_sound(OMM_MENU_SOUND_DONE, gGlobalSoundSource)
        end
        sOmmSettingsCurrMenu = nil
    end
    sOmmSettingsMenuIndex = 0
    return true
end

local function omm_settings_menu_count(menu)
    local count = 0
    for _, opt in ipairs(menu) do
        if not opt.visible_f or opt:visible_f() then
            count = count + 1
        end
    end
    return count
end

local function omm_settings_menu_get(menu, index)
    for _, opt in ipairs(menu) do
        if not opt.visible_f or opt:visible_f() then
            if index == 0 then
                return opt
            end
            index = index - 1
        end
    end
end

local function omm_settings_menu_update()
    if omm_menu_is_open("settings") then
        if not sOmmSettingsCurrMenu then return end

        local is_host = network_is_server()

        -- Process inputs
        local inputs = gOmmMenuInputs

        -- Quit
        if is_game_paused() or inputs & START_BUTTON ~= 0 then
            omm_settings_menu_toggle()
            return

        -- Previous menu
        elseif inputs & B_BUTTON ~= 0 then
            if not sOmmSettingsCurrMenu.prevMenu then
                omm_settings_menu_toggle()
                return
            end
            sOmmSettingsMenuIndex = sOmmSettingsCurrMenu.prevIndex
            sOmmSettingsCurrMenu = sOmmSettingsCurrMenu.prevMenu
            play_sound(OMM_MENU_SOUND_MOVE, gGlobalSoundSource)

        -- Previous setting
        elseif inputs & OMM_MENU_INPUT_UP ~= 0 then
            local count = omm_settings_menu_count(sOmmSettingsCurrMenu)
            sOmmSettingsMenuIndex = (sOmmSettingsMenuIndex + count - 1) % count
            play_sound(OMM_MENU_SOUND_MOVE, gGlobalSoundSource)

        -- Next setting
        elseif inputs & OMM_MENU_INPUT_DOWN ~= 0 then
            local count = omm_settings_menu_count(sOmmSettingsCurrMenu)
            sOmmSettingsMenuIndex = (sOmmSettingsMenuIndex + 1) % count
            play_sound(OMM_MENU_SOUND_MOVE, gGlobalSoundSource)

        -- Previous value
        elseif inputs & OMM_MENU_INPUT_LEFT ~= 0 then
            local opt = omm_settings_menu_get(sOmmSettingsCurrMenu, sOmmSettingsMenuIndex)
            if opt.menu or opt.button_f then
                -- do nothing
            elseif (is_host or not omm_settings_is_host_only(opt)) and gOmmSettingForceValues[opt.setting] == nil then
                opt.currChoice = 1 + (opt.currChoice + opt.numChoices - 2) % opt.numChoices
                play_sound(OMM_MENU_SOUND_MOVE, gGlobalSoundSource)
            else
                play_sound(OMM_MENU_SOUND_NOPE, gGlobalSoundSource)
            end

        -- Next menu/value
        elseif (inputs & (OMM_MENU_INPUT_RIGHT | A_BUTTON)) ~= 0 then
            local opt = omm_settings_menu_get(sOmmSettingsCurrMenu, sOmmSettingsMenuIndex)
            if opt.button_f then
                if inputs & A_BUTTON ~= 0 then
                    local res, action = opt:button_f()
                    if res then

                        -- Recreate Presets menu
                        if action == "regenerate_presets_menu" then
                            local isPreset = sOmmSettingsCurrMenu.preset
                            omm_settings_refresh_menu()

                            -- Update pointer to previous menu
                            if isPreset then
                                sOmmSettingsCurrMenu.prevMenu = sOmmSettingsMainMenu[#sOmmSettingsMainMenu].menu
                            end
                        end

                        -- Go back to previous menu or quit
                        if not sOmmSettingsCurrMenu.prevMenu then
                            omm_settings_menu_toggle()
                            return
                        end
                        sOmmSettingsMenuIndex = sOmmSettingsCurrMenu.prevIndex
                        sOmmSettingsCurrMenu = sOmmSettingsCurrMenu.prevMenu
                        play_sound(OMM_MENU_SOUND_DONE, gGlobalSoundSource)
                    else
                        play_sound(OMM_MENU_SOUND_NOPE, gGlobalSoundSource)
                    end
                end
            elseif opt.menu then
                opt.menu.prevMenu = sOmmSettingsCurrMenu
                opt.menu.prevIndex = sOmmSettingsMenuIndex
                sOmmSettingsCurrMenu = opt.menu
                sOmmSettingsMenuIndex = 0
                play_sound(OMM_MENU_SOUND_MOVE, gGlobalSoundSource)
            elseif (is_host or not omm_settings_is_host_only(opt)) and gOmmSettingForceValues[opt.setting] == nil then
                opt.currChoice = 1 + (opt.currChoice % opt.numChoices)
                play_sound(OMM_MENU_SOUND_MOVE, gGlobalSoundSource)
            else
                play_sound(OMM_MENU_SOUND_NOPE, gGlobalSoundSource)
            end
        end

        local count = omm_settings_menu_count(sOmmSettingsCurrMenu)
        local curr = omm_settings_menu_get(sOmmSettingsCurrMenu, sOmmSettingsMenuIndex)

        -- Top index
        local half_lines = math_floor(OMM_MENU_MAX_LINES / 2)
        local max_index = math_max(0, count - OMM_MENU_MAX_LINES)
        local top_index = clamp(sOmmSettingsMenuIndex - half_lines, 0, max_index)

        -- Render
        djui_hud_set_resolution(RESOLUTION_N64)
        local screen_w = djui_hud_get_screen_width()
        local settings_h = 162
        local offset_y = (settings_h - 10) / (OMM_MENU_MAX_LINES - 1)

        -- Background
        djui_hud_set_color(0x00, 0x00, 0x00, 0xC0)
        djui_hud_render_rect(-1, -1, screen_w + 3, 242)

        -- OMM Settings
        djui_hud_set_font(FONT_HUD)
        djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
        local title_text = "OMM SETTINGS" .. (sOmmSettingsCurrMenu.title and (" - " .. sOmmSettingsCurrMenu.title) or "")
        local title_x = (screen_w - djui_hud_measure_text(title_text)) / 2
        local title_y = (((240 - settings_h) / 2) - 16) / 2
        djui_hud_print_text(title_text, title_x, title_y, 1)

        -- Display version
        djui_hud_set_font(FONT_NORMAL)
        local version_text_w = djui_hud_measure_text(OMM_COOP_VERSION_TEXT) * 0.25
        local version_text_x = screen_w - version_text_w - 10
        djui_hud_print_text_with_shadow(OMM_COOP_VERSION_TEXT, version_text_x, 8, 0.25)

        -- Scroll bar
        if count > OMM_MENU_MAX_LINES then
            local sb1_x = (screen_w + 240) / 2
            local sb1_y = (240 - settings_h - (offset_y - 10) / 2) / 2
            local sb1_w = 6
            local sb1_h = settings_h + (offset_y / 2)
            djui_hud_set_color(0x60, 0x60, 0x60, 0xC0)
            djui_hud_render_rect(sb1_x, sb1_y, sb1_w, sb1_h)
            local sb2_w = 4
            local sb2_h = math_floor((sb1_h - 2) / math_sqrt(max_index + 1))
            local sb2_x = sb1_x + 1
            local sb2_y = sb1_y + 1 + math_floor((sb1_h - 2 - sb2_h) * (top_index / max_index))
            djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
            djui_hud_render_rect(sb2_x, sb2_y, sb2_w, sb2_h)
        end

        -- Selected setting
        local box_x = (screen_w - 208) / 2
        local box_y = (240 - settings_h - (offset_y - 10) / 2) / 2 + (sOmmSettingsMenuIndex - top_index) * offset_y
        local box_w = 208
        local box_h = offset_y
        local box_a = 0x20 + ((coss(m0.marioObj.oTimer * 0x800) + 1) * 0x20)
        if (is_host or not omm_settings_is_host_only(curr)) and gOmmSettingForceValues[curr.setting] == nil then
            djui_hud_set_color(0x00, 0xFF, 0xFF, box_a)
        else
            djui_hud_set_color(0xC0, 0xC0, 0xC0, box_a)
        end
        djui_hud_render_rect(box_x, box_y, box_w, box_h)

        -- Settings names
        djui_hud_set_font(FONT_NORMAL)
        local settings_x = (screen_w - 200) / 2
        local settings_y = (240 - settings_h) / 2
        local settings_i = 0
        for _, opt in ipairs(sOmmSettingsCurrMenu) do
            if not opt.visible_f or opt:visible_f() then
                if settings_i >= top_index and settings_i < top_index + OMM_MENU_MAX_LINES then
                    djui_hud_set_color(0x00, 0x00, 0x00, 0xFF)
                    djui_hud_print_text(opt.name, settings_x + 1, settings_y + 1, 0.4)
                    if (is_host or not omm_settings_is_host_only(opt)) and gOmmSettingForceValues[opt.setting] == nil then
                        djui_hud_set_color(0xFF, 0xFF, 0x80, 0xFF)
                    else
                        djui_hud_set_color(0x80, 0x80, 0x80, 0xFF)
                    end
                    djui_hud_print_text(opt.name, settings_x, settings_y, 0.4)
                    settings_y = settings_y + offset_y
                end
                settings_i = settings_i + 1
            end
        end

        -- Settings values
        djui_hud_set_font(FONT_NORMAL)
        local values_x = (screen_w + 200) / 2
        local values_y = (240 - settings_h) / 2
        for i, opt in ipairs(sOmmSettingsCurrMenu) do
            if not opt.visible_f or opt:visible_f() then
                if (i - 1) >= top_index and (i - 1) < top_index + OMM_MENU_MAX_LINES then
                    local j = i - top_index
                    local text, r, g, b
                    if opt.menu or opt.button_f then
                        text, r, g, b = "", 0xFF, 0xFF, 0xFF
                    elseif opt.onoff then
                        if opt.choices[opt.currChoice].value == OMM_SETTING_ON then
                            text, r, g, b = "On", 0x00, 0xC0, 0x00
                        else
                            text, r, g, b = "Off", 0xFF, 0x40, 0x00
                        end
                    else
                        text, r, g, b = opt.choices[opt.currChoice].name, 0xFF, 0xFF, 0xFF
                    end
                    local text_w = djui_hud_measure_text(text)
                    djui_hud_set_color(0x00, 0x00, 0x00, 0xFF)
                    djui_hud_print_text(text, values_x - text_w * 0.4 + 1, values_y + (j - 1) * offset_y + 1, 0.4)
                    if opt.menu or opt.button_f or ((is_host or not omm_settings_is_host_only(opt)) and gOmmSettingForceValues[opt.setting] == nil) then
                        djui_hud_set_color(r, g, b, 0xFF)
                    else
                        djui_hud_set_color(0x80, 0x80, 0x80, 0xFF)
                    end
                    djui_hud_print_text(text, values_x - text_w * 0.4, values_y + (j - 1) * offset_y, 0.4)
                end
            end
        end

        -- Settings value info
        local info_text = curr.info or curr.choices[curr.currChoice].info
        if info_text ~= nil then
            if omm_settings_is_host_only(curr) then
                info_text = "[HOST ONLY]  " .. info_text
            end
            local info_text_w = djui_hud_measure_text(info_text) * 0.3
            local info_text_x = (screen_w - info_text_w) / 2
            djui_hud_set_color(0x00, 0x00, 0x00, 0xC0)
            djui_hud_render_rect(-1, 222, screen_w + 3, 18)
            djui_hud_set_color(0xE0, 0xE0, 0xE0, 0xFF)
            djui_hud_print_text(info_text, info_text_x, 226, 0.3)
            if omm_settings_is_host_only(curr) then
                djui_hud_set_color(0xFF, 0x80, 0x00, 0xFF)
                djui_hud_print_text("[HOST ONLY]", info_text_x, 226, 0.3)
            end
        end

        -- Custom render
        if curr.render_f then
            curr:render_f()
        end
    end
end

local function omm_settings_menu_toggle_during_pause()
    if omm_menu_can_open() and not omm_menu_is_open(nil) and m0.controller and (m0.controller.buttonPressed & omm_data_get_setting_buttons_settings(m0)) ~= 0 then
        game_unpause()
        omm_settings_menu_toggle()
    end
end

omm_hook_event(HOOK_ON_HUD_RENDER, omm_settings_menu_update)
omm_hook_event(HOOK_UPDATE, omm_settings_menu_toggle_during_pause)
