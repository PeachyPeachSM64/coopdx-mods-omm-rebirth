_G.OmmApi.omm_register_game("Super Mario 74 (+EE)", function () return is_mod_active("Super Mario 74 (+EE)", nil) end, function ()

---------------
-- Game data --
---------------

_G.OmmApi.omm_register_game_data(1, 2, LEVEL_PSS, true, true, 0, 150, { 0, 1, 4, 3, 2, 5, 6, 10, 8, 14, 11, 9, 12, 7, 13, 15, 16 })
_G.OmmApi.omm_register_game_data(2, 2, LEVEL_PSS, true, true, 0, 150, { 0, 14, 2, 3, 5, 9, 6, 10, 1, 7, 4, 11, 12, 13, 8, 15, 16 })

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
