-- Local variables for globally defined variables and functions --
local string_format = string.format
local djui_popup_create = djui_popup_create
------------------------------------------------------------------

local function not_compatible(message, lines)
    djui_popup_create(message, lines)
    hook_behavior = function () return 0 end
    hook_chat_command = function () end
    hook_event = function () end
    hook_mario_action = function () end
    hook_on_sync_table_change = function () end
    omm_hook_event = function () end
    omm_hook_behavior = function () end
end

function is_mod_active(name, path)
    for _, mod in pairs(gActiveMods) do
        if string_contains_no_case_no_color(mod.name, name) or string_contains_no_case_no_color(mod.relativePath, path) then
            return true
        end
    end
    return false
end

local function is_category_active(name)
    for _, mod in pairs(gActiveMods) do
        if string_contains_no_case_no_color(mod.incompatible, name) then
            return true
        end
    end
    return false
end

local function is_romhack_active()
    return is_category_active("romhack")
end

function get_gamemode_mod()
    for _, mod in pairs(gActiveMods) do
        if string_contains_no_case_no_color(mod.incompatible, "gamemode") or
            string_contains_no_case_no_color(mod.category, "gamemode") then
            return mod
        end
    end
end

function get_romhack_mod()
    for _, mod in pairs(gActiveMods) do
        if string_contains_no_case_no_color(mod.incompatible, "romhack") or
            string_contains_no_case_no_color(mod.category, "romhack") then
            return mod
        end
    end
end

-------------------
-- Check version --
-------------------

if SM64COOPDX_VERSION then

    -- sm64coopdx
    if SM64COOPDX_VERSION < SUPPORTED_SM64COOPDX_VERSION then
        not_compatible(string_format(
            "\\#FFA000\\%s\\#FF0000\\ does not support\n"..
            "your version of sm64coopdx.\n"..
            "\n"..
            "Your version: \\#FFC000\\%s\\#FF0000\\\n"..
            "Required version: \\#FFC000\\%s\\#FFFFFF\\",
            OMM_COOP_VERSION_TEXT,
            SM64COOPDX_VERSION,
            SUPPORTED_SM64COOPDX_VERSION
        ), 6)
    end
else

    -- sm64ex-coop
    not_compatible(string_format(
        "\\#FFA000\\%s\\#FF0000\\ no longer support sm64ex-coop.\n"..
        "\n"..
        "Please update to sm64coopdx.",
        OMM_COOP_VERSION_TEXT
    ), 5)
end

----------------
-- Check mods --
----------------

local sOmmIncompatibleMods = {
    { name = "Faster Swimming", path = "faster-swimming" },
    { name = "Custom Swimming", path = "custom-swimming" },
}
for _, mod in ipairs(sOmmIncompatibleMods) do
    if is_mod_active(mod.name, mod.path) then
        not_compatible(string_format("\\#FF0000\\%s is not compatible\nwith: \\#FFC000\\%s\\#FFFFFF\\", OMM_COOP_VERSION_TEXT, mod.name), 4)
    end
end

-- Pasta Castle
if is_mod_active("Pasta Castle", "pasta_castle") then
    omm_hook_event(HOOK_UPDATE, function()
        if _G.pcCharacter ~= nil and _G.pcCharacter ~= "Mario" then
            _G.OmmApi.omm_force_setting(OMM_SETTING_MOVESET, OMM_SETTING_MOVESET_CLASSIC)
            _G.OmmApi.omm_force_setting(OMM_SETTING_CAPPY, OMM_SETTING_CAPPY_NONE)
            _G.OmmApi.omm_force_setting(OMM_SETTING_POWER_UPS, OMM_SETTING_POWER_UPS_CLASSIC)
            _G.OmmApi.omm_force_setting(OMM_SETTING_ANIMS, OMM_SETTING_ANIMS_OFF)
            _G.OmmApi.omm_force_setting(OMM_SETTING_HUD, OMM_SETTING_HUD_NONE)
            _G.OmmApi.omm_force_setting(OMM_SETTING_HUD_SIZE, OMM_SETTING_HUD_SIZE_MEDIUM)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_STAR_DANCE, true)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_DEATH, true)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_INFINITE_LIVES, true)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_LOST_COINS, true)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_SPIN_SHORTCUT, true)
        else
            _G.OmmApi.omm_force_setting(OMM_SETTING_MOVESET, nil)
            _G.OmmApi.omm_force_setting(OMM_SETTING_CAPPY, nil)
            _G.OmmApi.omm_force_setting(OMM_SETTING_POWER_UPS, nil)
            _G.OmmApi.omm_force_setting(OMM_SETTING_ANIMS, nil)
            _G.OmmApi.omm_force_setting(OMM_SETTING_HUD, nil)
            _G.OmmApi.omm_force_setting(OMM_SETTING_HUD_SIZE, nil)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_STAR_DANCE, nil)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_DEATH, nil)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_INFINITE_LIVES, nil)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_LOST_COINS, nil)
            _G.OmmApi.omm_disable_feature(OMM_FEATURE_SPIN_SHORTCUT, nil)
        end
    end)
end

--------------
-- Rom-Hack --
--------------

gOmmGameIsRomHack = is_romhack_active()
