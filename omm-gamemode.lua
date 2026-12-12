-- Local variables for globally defined variables and functions --
local gNetworkPlayers = gNetworkPlayers
------------------------------------------------------------------

local sOmmGamemodeUpdates = {}

local function omm_gamemode_register_update(update_f)
    sOmmGamemodeUpdates[#sOmmGamemodeUpdates + 1] = update_f
end

local function omm_gamemode_run_updates()
    for _, update_f in ipairs(sOmmGamemodeUpdates) do
        update_f()
    end
end

omm_hook_event(HOOK_UPDATE, omm_gamemode_run_updates)
omm_hook_event(HOOK_ON_MODS_LOADED, function ()

-----------
-- Arena --
-----------

if _G.Arena ~= nil then
    omm_gamemode_register_update(omm_arena_update)
end

-------------------
-- Hide and Seek --
-------------------

-- Proper way
if _G.HideAndSeek ~= nil then

    -- Turn hider into seeker on contact
    local function omm_hns_resolve_cappy_mario_interaction(cappyPlayerIndex, cappySetting)
        if _G.HideAndSeek.is_player_seeker(cappyPlayerIndex) and not _G.HideAndSeek.is_player_seeker(0) then
            _G.HideAndSeek.set_player_seeker(0, true)
        end
    end

    omm_gamemode_register_update(function ()
        _G.OmmApi.omm_hook_on_process_cappy_mario_interaction(omm_hns_resolve_cappy_mario_interaction)
    end)
    gOmmSparklyShow = false

-- Hacky way
elseif is_mod_active("Hide and Seek", "hide-and-seek") then

local function omm_hns_is_seeker(playerIndex)
    return gNetworkPlayers[playerIndex].description == "seeker"
end

local function omm_hns_is_hider(playerIndex)
    return gNetworkPlayers[playerIndex].description == "hider"
end

-- Turn hider into seeker on contact (must insta-kill, no other way to tag)
local function omm_hns_resolve_cappy_mario_interaction(cappyPlayerIndex, cappySetting)
    if omm_hns_is_seeker(cappyPlayerIndex) and omm_hns_is_hider(0) then
        gMarioStates[0].health = 0xFF
        gMarioStates[0].healCounter = 0
    end
end

    omm_gamemode_register_update(function ()
        _G.OmmApi.omm_hook_on_process_cappy_mario_interaction(omm_hns_resolve_cappy_mario_interaction)
    end)
    gOmmSparklyShow = false
end

-----------
-- Flood --
-----------

if is_mod_active("Flood", "flood") then
    omm_gamemode_register_update(function ()
        _G.OmmApi.omm_force_setting(OMM_SETTING_STARS, OMM_SETTING_STARS_NON_STOP)
        _G.OmmApi.omm_force_setting(OMM_SETTING_BUBBLE, OMM_SETTING_BUBBLE_OFF)
        _G.OmmApi.omm_force_setting(OMM_SETTING_HUD, OMM_SETTING_HUD_NONE)
        _G.OmmApi.omm_force_setting(OMM_SETTING_HUD_SIZE, OMM_SETTING_HUD_SIZE_MEDIUM)
        _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_STAR_DANCE, true)
        _G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_DEATH, true)
        _G.OmmApi.omm_disable_feature(OMM_FEATURE_TRUE_NON_STOP, true)
        _G.OmmApi.omm_disable_feature(OMM_FEATURE_STARS_DISPLAY, true)
    end)
end

end)
