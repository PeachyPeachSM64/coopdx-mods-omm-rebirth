_G.OmmApi.omm_register_game("Super Mario 64: The Green Stars", function () return is_mod_active("The Green Stars", "green-stars") end, function ()

---------------
-- Game data --
---------------

_G.OmmApi.omm_register_game_data(-1, 2, LEVEL_PSS, true, true, 0, 250, { 0, 1, 13, 3, 4, 2, 5, 14, 8, 9, 7, 11, 12, 6, 10, 15, 16 })

-----------------
-- Level stars --
-----------------

_G.OmmApi.omm_register_level_stars(LEVEL_VCUTM, 0x0000000)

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
