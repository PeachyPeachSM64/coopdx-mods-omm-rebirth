----------------------
-- Settings presets --
----------------------

local sOmmPresets = {}
gOmmPresetLoaded = false

----------
-- Init --
----------

local function omm_presets_init()
    local modFs = mod_fs_get()
    if modFs then
        for i = 1, modFs.numFiles do
            local filename = modFs:get_filename(i - 1)
            if filename:sub(-4) == ".txt" then
                local file = modFs:get_file(filename)
                if file then
                    local preset = {}
                    file:set_text_mode(true)
                    file:rewind()
                    while not file:is_eof() do
                        local line = file:read_line()
                        if not line then break end
                        local sep = line:find("=")
                        if sep then
                            local setting = line:sub(1, sep - 1)
                            local index = tonumber(line:sub(sep + 1))
                            if index and gOmmSettings[setting] then
                                local value = omm_settings_index_to_value(setting, index)
                                if value then
                                    preset[setting] = { index = index, value = value }
                                end
                            end
                        end
                    end
                    preset.name = filename:sub(1, -5)
                    sOmmPresets[#sOmmPresets+1] = preset
                end
            end
        end
    end
    table.sort(sOmmPresets, function (l, r) return l.name < r.name end)
end

omm_hook_event(HOOK_ON_MODS_LOADED, omm_presets_init)

------------
-- Update --
------------

local function omm_presets_find(name)
    for i, preset in ipairs(sOmmPresets) do
        if preset.name == name then
            return preset, i
        end
    end
    return nil
end

function omm_presets_load(name)
    local preset = omm_presets_find(name)
    if preset then
        for setting, value in pairs(preset) do
            if setting ~= "name" then
                omm_data_set_setting(setting, value.value)
            end
        end
        return true
    end
    return false
end

function omm_presets_save(name)
    local modFs = mod_fs_get() or mod_fs_create()
    if modFs then
        local filename = name .. ".txt"
        local file = modFs:get_file(filename) or modFs:create_file(filename, true)
        if file then
            local preset = {}
            file:set_text_mode(true)
            file:rewind()
            file:erase(file.size)
            for setting, _ in pairs(gOmmSettings) do
                local value = omm_data_get_setting(0, setting)
                if value then
                    local index = omm_settings_value_to_index(setting, value)
                    if index then
                        file:write_line(setting .. "=" .. tostring(index))
                        preset[setting] = { index = index, value = value }
                    end
                end
            end
            preset.name = name
            local _, i = omm_presets_find(name)
            if i then
                sOmmPresets[i] = preset
            else
                sOmmPresets[#sOmmPresets+1] = preset
                table.sort(sOmmPresets, function (l, r) return l.name < r.name end)
            end
            modFs:save()
            return true
        end
    end
    return false
end

function omm_presets_delete(name)
    local preset, i = omm_presets_find(name)
    if preset then
        local modFs = mod_fs_get()
        if modFs then
            local filename = name .. ".txt"
            modFs:delete_file(filename)
            modFs:save()
        end
        table.remove(sOmmPresets, i)
        return true
    end
    return false
end

------------------
-- Presets menu --
------------------

function omm_presets_get_mod_name()

    -- Check rom-hack
    local romhack = get_romhack_mod()
    if romhack then
        return get_uncolored_string(romhack.name)
    end

    -- Check gamemode
    local gamemode = get_gamemode_mod()
    if gamemode then
        return get_uncolored_string(gamemode.name)
    end

    return nil
end

local function omm_presets_get_default_name()
    local presetName = omm_presets_get_mod_name()
    if presetName then
        return presetName
    end

    -- Generic name
    local modFs = mod_fs_get() or mod_fs_create()
    local presetIndex = 1
    while true do
        presetName = "Preset " .. tostring(presetIndex)
        local presetFilename = presetName .. ".txt"
        if not modFs:get_file(presetFilename) then
            return presetName
        end
        presetIndex = presetIndex + 1
    end
end

local function omm_presets_menu_save_current(opt)
    local name = omm_presets_get_default_name()
    if omm_presets_save(name) then
        djui_chat_message_create("\\#0e0\\Preset saved: \\#ddd\\" .. name .. "\\#ddd\\")
        return true, "regenerate_presets_menu"
    end
    return false
end

local function omm_presets_menu_load(opt)
    if omm_presets_load(opt.preset) then
        djui_chat_message_create("\\#08f\\Preset loaded: \\#ddd\\" .. opt.preset .. "\\#ddd\\")
        return true, ""
    end
    return false
end

local function omm_presets_menu_delete(opt)
    if omm_presets_delete(opt.preset) then
        djui_chat_message_create("\\#f80\\Preset deleted: \\#ddd\\" .. opt.preset .. "\\#ddd\\")
        return true, "regenerate_presets_menu"
    end
    return false
end

function omm_presets_get_menu_name()
    return "Presets  (" .. tostring(#sOmmPresets) .. ")"
end

function omm_presets_create_menu()
    local menu = {}

    -- List presets
    for _, preset in ipairs(sOmmPresets) do
        menu[#menu+1] = {
            name = preset.name,
            info = "",
            menu = {
                title = "PRESETS",
                preset = true,
                {
                    name = "Load preset",
                    info = "Load this preset.",
                    preset = preset.name,
                    button_f = omm_presets_menu_load,
                    render_f = omm_presets_menu_render,
                },
                {
                    name = "Delete preset",
                    info = "Delete this preset.",
                    preset = preset.name,
                    button_f = omm_presets_menu_delete,
                    render_f = omm_presets_menu_render,
                },
            },
        }
    end

    -- Save preset button
    menu[#menu+1] = {
        name = "Save preset",
        info = "Create a preset for the current settings.",
        button_f = omm_presets_menu_save_current,
    }

    menu.title = "PRESETS"
    return menu
end

function omm_presets_menu_render(opt)
    local preset = omm_presets_find(opt.preset)
    if not preset then return end

    local is_host = network_is_server()
    local screen_w = djui_hud_get_screen_width()

    -- Print background
    local bg_x = (screen_w - 208) / 2
    local bg_y = 78
    local bg_w = 208
    local bg_h = 130
    djui_hud_set_color(0x00, 0x00, 0x00, 0xA0)
    djui_hud_render_rect(bg_x, bg_y, bg_w, bg_h)

    -- Print preset settings
    local setting_x = bg_x + 6
    local setting_y = bg_y + 5
    local setting_i = 1
    for _, sopt in pairs(gOmmSettingsMenuOptions) do
        if sopt.setting and (not sopt.visible_f or sopt:visible_f()) then
            local value = preset[sopt.setting]
            if value then

                -- Setting name
                if (is_host or not omm_settings_is_host_only(sopt)) and gOmmSettingForceValues[sopt.setting] == nil then
                    djui_hud_set_color(0xFF, 0xFF, 0x80, 0xE0)
                else
                    djui_hud_set_color(0x80, 0x80, 0x80, 0xE0)
                end
                djui_hud_print_text(sopt.name, setting_x, setting_y, 0.3)

                -- Setting value
                local text, r, g, b
                if sopt.onoff then
                    if sopt.choices[value.index].value == OMM_SETTING_ON then
                        text, r, g, b = "On", 0x00, 0xC0, 0x00
                    else
                        text, r, g, b = "Off", 0xFF, 0x40, 0x00
                    end
                else
                    text, r, g, b = sopt.choices[value.index].name, 0xFF, 0xFF, 0xFF
                end
                local text_w = djui_hud_measure_text(text)
                if (is_host or not omm_settings_is_host_only(sopt)) and gOmmSettingForceValues[sopt.setting] == nil then
                    djui_hud_set_color(r, g, b, 0xE0)
                else
                    djui_hud_set_color(0x80, 0x80, 0x80, 0xE0)
                end
                djui_hud_print_text(text, setting_x + bg_w / 2 - 12 - text_w * 0.3, setting_y, 0.3)

                -- Next setting
                if setting_i % 12 == 0 then
                    setting_x = setting_x + bg_w / 2
                    setting_y = bg_y + 6
                else
                    setting_y = setting_y + 10
                end
                setting_i = setting_i + 1
            end
        end
    end
end
