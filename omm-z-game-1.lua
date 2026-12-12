_G.OmmApi.omm_register_game("Rom-hack", function () return gOmmGameIsRomHack end, function ()

---------------
-- Game data --
---------------

_G.OmmApi.omm_register_game_data(-1, 2, LEVEL_PSS, true, false, 0, 250, nil)

-----------------
-- Level stars --
-----------------

--------------------
-- Star behaviors --
--------------------

if bhvFlipswitch_Panel_StarSpawn_MOP then
    _G.OmmApi.omm_register_star_behavior(bhvFlipswitch_Panel_StarSpawn_MOP, "Flipswitch Panel Star", "FLIPSWITCH PANEL STAR", function (bhvParams) return true end)
end
if bhvPurpleCoinStar then
    _G.OmmApi.omm_register_star_behavior(bhvPurpleCoinStar, "Purple Coins Star", "PURPLE COINS STAR", function (bhvParams) return true end)
end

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
