_G.OmmApi.omm_register_game("Super Mario 64: The Underworld", function () return is_mod_active("The Underworld", "underworld") end, function ()

gLevelValues.showStarNumber = 0

---------------
-- Game data --
---------------

_G.OmmApi.omm_register_game_data(-1, 0, LEVEL_PSS, false, false, 0, 250, nil)
_G.OmmApi.omm_force_setting(OMM_SETTING_STARS, OMM_SETTING_STARS_NON_STOP)
_G.OmmApi.omm_force_setting(OMM_SETTING_HUD, OMM_SETTING_HUD_CLASSIC)
_G.OmmApi.omm_force_setting(OMM_SETTING_HUD_SIZE, OMM_SETTING_HUD_SIZE_MEDIUM)
_G.OmmApi.omm_force_setting(OMM_SETTING_CAMERA, OMM_SETTING_CAMERA_OFF)
_G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_STAR_DANCE, true)
_G.OmmApi.omm_disable_feature(OMM_FEATURE_ODYSSEY_DEATH, true)
_G.OmmApi.omm_disable_feature(OMM_FEATURE_INFINITE_LIVES, true) -- The [redacted] doesn't despawn properly if Mario has infinite lives
_G.OmmApi.omm_disable_feature(OMM_FEATURE_LOST_COINS, true)
_G.OmmApi.omm_disable_feature(OMM_FEATURE_TRUE_NON_STOP, true)
_G.OmmApi.omm_disable_feature(OMM_FEATURE_STARS_DISPLAY, true)
_G.OmmApi.omm_lock_level_value("showStarNumber", true)

-----------------
-- Level stars --
-----------------

--------------------
-- Star behaviors --
--------------------

--------------------
-- Camera presets --
--------------------

-------------------------
-- Camera no-col boxes --
-------------------------

----------------
-- Warp pipes --
----------------

-------------------
-- Non-Stop mode --
-------------------

end)
