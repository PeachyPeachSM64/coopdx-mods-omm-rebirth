-------------------
-- Chat commands --
-------------------

local function split_msg(msg)
    local args = {}
    local arg = ""
    local quote = nil
    for c in msg:gmatch(".") do
        if c == '"' or c == "'" then
            if not quote then
                quote = c
            elseif quote == c then
                quote = nil
            else
                arg = arg .. c
            end
        elseif not quote and c:match("%s") then
            if #arg > 0 then
                args[#args+1] = arg
                arg = ""
            end
        else
            arg = arg .. c
        end
    end
    if #arg > 0 then
        args[#args+1] = arg
    end
    return args
end

local function get_command_list(commands)
    local cmdlist = "help"
    for _, cmd in ipairs(commands) do
        cmdlist = cmdlist .. "|" .. cmd.name
    end
    return cmdlist
end

local function get_command_desc(commands)
    local cmddesc = "\\#0ff\\help\\#ddd\\: Display this help message.\n"
    for _, cmd in ipairs(commands) do
        cmddesc = cmddesc .. "\\#0ff\\" .. cmd.name .. "\\#ddd\\: " .. cmd.desc .. "\n"
    end
    return cmddesc
end

local function omm_commands_help(args)
    djui_chat_message_create(string.format([[
/omm \#0ff\[%s]\#ddd\

%s
For individual command help, run \#ff0\/omm <cmd> help\#ddd\.
]],
        get_command_list(args),
        get_command_desc(args)
    ))
    return true
end

local function omm_commands_settings(args)
    return #args == 1 and omm_settings_menu_toggle() or false
end

local function omm_commands_stars(args)
    return #args == 1 and omm_stars_menu_toggle() or false
end

local function omm_commands_load(args)
    if #args ~= 2 or args[2] == "help" or #args[2] == 0 then
        return false
    end
    if omm_presets_load(args[2]) then
        djui_chat_message_create("\\#08f\\Preset loaded: \\#ddd\\" .. args[2] .. "\\#ddd\\")
        play_sound(OMM_MENU_SOUND_DONE, gGlobalSoundSource)
    else
        djui_chat_message_create("\\#e00\\Preset \\#ddd\\" .. args[2] .. "\\#e00\\ doesn't exist or is invalid.\\#ddd\\")
        play_sound(OMM_MENU_SOUND_NOPE, gGlobalSoundSource)
    end
    return true
end

local function omm_commands_save(args)
    if #args ~= 2 or args[2] == "help" or #args[2] == 0 then
        return false
    end
    if omm_presets_save(args[2]) then
        djui_chat_message_create("\\#0e0\\Preset saved: \\#ddd\\" .. args[2] .. "\\#ddd\\")
        play_sound(OMM_MENU_SOUND_DONE, gGlobalSoundSource)
    else
        djui_chat_message_create("\\#e00\\Preset \\#ddd\\" .. args[2] .. "\\#e00\\ cannot be saved: " .. tostring(mod_fs_get_last_error()) .. "\\#ddd\\")
        play_sound(OMM_MENU_SOUND_NOPE, gGlobalSoundSource)
    end
    return true
end

local function omm_commands_delete(args)
    if #args ~= 2 or args[2] == "help" or #args[2] == 0 then
        return false
    end
    if omm_presets_delete(args[2]) then
        djui_chat_message_create("\\#f80\\Preset deleted: \\#ddd\\" .. args[2] .. "\\#ddd\\")
        play_sound(OMM_MENU_SOUND_DONE, gGlobalSoundSource)
    else
        djui_chat_message_create("\\#e00\\Preset \\#ddd\\" .. args[2] .. "\\#e00\\ doesn't exist or is invalid.\\#ddd\\")
        play_sound(OMM_MENU_SOUND_NOPE, gGlobalSoundSource)
    end
    return true
end

local OMM_COMMANDS = {
{
    name = "settings",
    func = omm_commands_settings,
    desc = "Open the menu to configure settings.",
    help = [[
/omm \#0ff\settings\#ddd\

Open the menu to configure settings.
]],
},
{
    name = "stars",
    func = omm_commands_stars,
    desc = "Display level stars.",
    help = [[
/omm \#0ff\stars\#ddd\

Display level stars.
]],
},
{
    name = "load",
    func = omm_commands_load,
    desc = "Load a settings preset.",
    help = [[
/omm \#0ff\load\#ddd\ \#f0f\[name]\#ddd\

Load the settings preset `name` if it exists.
]],
},
{
    name = "save",
    func = omm_commands_save,
    desc = "Save the current settings as a preset.",
    help = [[
/omm \#0ff\save\#ddd\ \#f0f\[name]\#ddd\

Save the current settings as the preset `name`.
]],
},
{
    name = "delete",
    func = omm_commands_delete,
    desc = "Delete a settings preset.",
    help = [[
/omm \#0ff\delete\#ddd\ \#f0f\[name]\#ddd\

Delete the settings preset `name` if it exists.
]],
},
}

local function omm_on_chat_command(msg)
    local args = split_msg(msg)
    local arg1 = args[1]
    local arg2 = args[2]
    for _, cmd in ipairs(OMM_COMMANDS) do
        if arg1 == cmd.name then
            if arg2 == "help" or not cmd.func(args) then
                djui_chat_message_create(cmd.help)
            end
            return true
        end
    end
    omm_commands_help(OMM_COMMANDS)
    return true
end

hook_chat_command("omm", "\\#0ff\\[" .. get_command_list(OMM_COMMANDS) .. "]\\#ddd\\", omm_on_chat_command)
