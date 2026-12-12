-- This file is made for IDE auto-completion.
-- Do not include it in source code!

---@param m MarioState Mario state.
---@return Object|nil cappy Cappy object.
---
---Returns the `cappy` object corresponding to the MarioState `m`.
_G.OmmApi.omm_cappy_get_object = function (m)
    -- ...
end

---@param m MarioState Mario state.
---@param origin Vec3f Cappy's origin position.
---@param direction Vec3f Targeting direction. If not zero, objects in the direction of that parameter are more likely to be targeted.
---@param distmax number Maximum distance from Cappy.
---@return Object|nil target Target object.
---
---Find and returns the nearest `target` object from position `origin` with a maximum distance of `distmax`, using MarioState `m`. Objects towards `direction` are more likely to be targeted.
_G.OmmApi.omm_cappy_find_target = function (m, origin, direction, distmax)
    -- ...
end

---@param m MarioState Mario state.
---@param cappy Object Cappy object.
---
---Using MarioState `m`, tells the `cappy` object to return to his Mario.
_G.OmmApi.omm_cappy_return_to_mario = function (m, cappy)
    -- ...
end

---@param m MarioState Mario state.
---@param cappy Object Cappy object.
---
---Using MarioState `m`, tells the `cappy` object to bounce back and return to his Mario.
_G.OmmApi.omm_cappy_bounce_back = function (m, cappy)
    -- ...
end

---@param name string Game name.
---@param condition fun():boolean Condition to register the game.
---@param callback fun() Callback function that registers the game.
---
---Register a game using a `condition` and `callback` function.
---To understand how to register properly a rom-hack, take a look at the `omm-z-game-*.lua` files:
---- `omm-z-game-0.lua` -> **Super Mario 64**: True Non-Stop mode full support, OMM camera presets and fixes.
---- `omm-z-game-1.lua` -> **Unregistered rom-hack**: Fallback for unregistered rom-hacks.
---- `omm-z-game-gs.lua` -> **Super Mario 64: The Green Stars**: Disable stars in VCUTM, since it's not accessible.
---- `omm-z-game-kbr2.lua` -> **King Boo's Revenge 2**: Change the default course for the PSS slide star.
---- `omm-z-game-ldd.lua` -> **Lug's Delightful Dioramas**: Disable true Non-Stop mode to not break the "Story" mode.
---- `omm-z-game-ms.lua` -> **Super Mario 64 Moonshine**: No Mips star in this hack.
---- `omm-z-game-sm74.lua` -> **Super Mario 74 + EE**: Register each area separately (to differenciate Normal/Extreme edition).
---- `omm-z-game-smsr.lua` -> **Super Mario Star Road**: Register custom star behaviors, true Non-Stop mode support.
---- `omm-z-game-smtu.lua` -> **Super Mario 64: The Underworld**: Disable features that could break the original layout of this hack.
_G.OmmApi.omm_register_game = function (name, condition, callback)
    -- ...
end

---@param areaIndex integer Area index of the game data. Set to `-1`. Only **Super Mario 74** splits its game data between areas.
---@param numMips integer Number of Mips stars in the game.
---@param slideLevelNum LevelNum Level with the timed slide star, like PSS star 2.
---@param levelStars boolean Set to `true` to display stars per level, `false` to always show the total star count.
---@param coloredStars boolean *Deprecated*
---@param hudStarsColor integer Hexadecimal `#RRGGBB` color of the HUD star display.
---@param levelExitDistance number Maximum distance from the levels entry point used when exiting a level.
---@param coloredStarColors table Table of 17 entries corresponding to individual course color indices. Each index ranges from `0` to `16`, and correspond to the following courses and colors:<br>- Course indices: `COURSE_NONE` to `COURSE_BITDW` (`COURSE_RR + 1`).<br>- Color indices: Yellow, Green, Gray, Pink, Cyan, Purple, Black, Red, Light Green, Blue, White, Turquoise, Brown, Gold, Orange, Magenta and Yellow (again).
---
---Register game data.
_G.OmmApi.omm_register_game_data = function (areaIndex, numMips, slideLevelNum, levelStars, coloredStars, hudStarsColor, levelExitDistance, coloredStarColors)
    -- ...
end

---@param levelNum LevelNum Level number.
---@param starBits integer Stars in the level.
---
---Register stars for the level `levelNum`. `starBits` is an hexadecimal sequence of `0` or `1` corresponding to the presence or absence of a star, starting from left. For example, `starBits = 0x1101101` means the level has 5 stars, corresponding to star numbers 1, 2, 4, 5 and 7.
_G.OmmApi.omm_register_level_stars = function (levelNum, starBits)
    -- ...
end

---@param bhvId integer Behavior id.
---@param name string Behavior name.
---@param nameCaps string Behavior name (capital).
---@param condition fun(bhvParams:integer):boolean Condition to fulfill to be a collectible star.
---
---Register a star behavior from its `bhvId`, `name` and `nameCaps` (capital name). `condition` is a function that takes a `bhvParams` and returns a boolean. Only if the condition is fulfilled that the behavior is considered a star.
_G.OmmApi.omm_register_star_behavior = function (bhvId, name, nameCaps, condition)
    -- ...
end

---@param levelNum LevelNum Level number.
---@param areaIndex integer Area index.
---@param pitch integer Camera initial pitch. SM64 angle.
---@param yaw integer Camera initial yaw. SM64 angle.
---@param cameraDistMode integer Camera initial dist mode.
---
---Register a camera init preset for the level `levelNum` in area `areaIndex`. `cameraDistMode` must be one of:
---- `OMM_CAMERA_DIST_MODE_LOWEST`
---- `OMM_CAMERA_DIST_MODE_LOW`
---- `OMM_CAMERA_DIST_MODE_MEDIUM`
---- `OMM_CAMERA_DIST_MODE_HIGH`
---- `OMM_CAMERA_DIST_MODE_HIGHER`
---- `OMM_CAMERA_DIST_MODE_HIGHEST`
_G.OmmApi.omm_register_camera_init_preset = function (levelNum, areaIndex, pitch, yaw, cameraDistMode)
    -- ...
end

---@param levelNum LevelNum Level number.
---@param areaIndex integer Area index.
---@param xMin number Bounding box X min.
---@param xMax number Bounding box X max.
---@param yMin number Bounding box Y min.
---@param yMax number Bounding box Y max.
---@param zMin number Bounding box Z min.
---@param zMax number Bounding box Z max.
---
---Register a camera no-collision box for the level `levelNum` in area `areaIndex`.
_G.OmmApi.omm_register_camera_no_collision_box = function (levelNum, areaIndex, xMin, xMax, yMin, yMax, zMin, zMax)
    -- ...
end

---@param levelNum LevelNum Level number.
---@param id integer Warp id.
---@param areaIndex integer Area index.
---@param node integer Warp node.
---@param dest integer Destination id.
---@param x number Warp pipe X position.
---@param y number Warp pipe Y position.
---@param z number Warp pipe Z position.
---@param pitch integer Warp pipe pitch.
---@param yaw integer Warp yaw pitch.
---@param roll integer Warp roll pitch.
---@param exit integer|boolean Set to `true` if the pipe is only an exit pipe.
---
---Register a warp pipe for the level `levelNum` in area `areaIndex`.
_G.OmmApi.omm_register_warp_pipe = function (levelNum, id, areaIndex, node, dest, x, y, z, pitch, yaw, roll, exit)
    -- ...
end

---@param courseNum integer Course number.
---@param worldUpdateFlags integer Update flags.
---@param update fun() Update function.
---
---Register a world update for the course `courseNum`. `worldUpdateFlags` must be one of:
---- `OMM_WORLD_UPDATE_STARS_CLASSIC`
---- `OMM_WORLD_UPDATE_STARS_ODYSSEY`
---- `OMM_WORLD_UPDATE_STARS_NON_STOP`
---- `OMM_WORLD_UPDATE_NOT_CLASSIC`
---- `OMM_WORLD_UPDATE_ALWAYS`
_G.OmmApi.omm_register_world_update = function (courseNum, worldUpdateFlags, update)
    -- ...
end

---@param func fun(m: MarioState, obj: Object): boolean Function that takes a MarioState and the interacted object and returns `true` to allow the interaction.
---
---Register a hook that's called when Cappy tries to process object interactions.<br>
---*Example*: The following function allows Cappy interactions with Chain Chomps:
---```lua
---_G.OmmApi.omm_hook_on_allow_cappy_object_interaction(function (m, obj)
---    if obj_has_behavior_id(obj, id_bhvChainChomp) == 1 then
---        return true
---    end
---end)
---```
_G.OmmApi.omm_hook_on_allow_cappy_object_interaction = function (func)
    -- ...
end

---@param func fun(m: MarioState, cappy: Object, obj: Object): boolean Function that takes a MarioState, a Cappy object and the interacted object and returns `true` when the interaction is done.
---
---Register a hook that's called when Cappy is processing object interactions.<br>
---*Example*: The following function makes the Chain Chomp jump if Cappy interacts with it:
---```lua
---_G.OmmApi.omm_hook_on_process_cappy_object_interaction(function (m, cappy, obj)
---    if obj_has_behavior_id(obj, id_bhvChainChomp) == 1 then
---        obj.oSubAction = CHAIN_CHOMP_SUB_ACT_LUNGE
---        obj.oChainChompMaxDistFromPivotPerChainPart = 900.0 / 5
---        obj.oForwardVel = 0.0
---        obj.oVelY = 100.0
---        obj.oGravity = -4.0
---        obj.oChainChompTargetPitch = -0x3000
---        _G.OmmApi.omm_cappy_bounce_back(m, cappy)
---        return true
---    end
---end)
---```
_G.OmmApi.omm_hook_on_process_cappy_object_interaction = function (func)
    -- ...
end

---@param func fun(cappyPlayerIndex: integer, cappySetting: integer): boolean Function that takes a Cappy player index and a Cappy setting and returns `true` to allow the interaction.<br>`cappySetting` is one of:<br>- `OMM_SETTING_CAPPY_NONE`<br>- `OMM_SETTING_CAPPY_PLAYER`<br>- `OMM_SETTING_CAPPY_BOUNCE`<br>- `OMM_SETTING_CAPPY_DAMAGE`
---
---Register a hook that's called when Cappy tries to process local Mario interactions.<br>
---*Example*: The following function allows Mario to bounce on Cappy only if it's not from a Wario player:
---```lua
---_G.OmmApi.omm_hook_on_allow_cappy_mario_interaction(function (cappyPlayerIndex, cappySetting)
---    local m = gMarioStates[cappyPlayerIndex]
---    if cappySetting == OMM_SETTING_CAPPY_BOUNCE and m.character.type == CT_WARIO then
---        return false
---    end
---end)
---```
_G.OmmApi.omm_hook_on_allow_cappy_mario_interaction = function (func)
    -- ...
end

---@param func fun(cappyPlayerIndex: integer, cappySetting: integer): boolean Function that takes a Cappy player index and a Cappy setting and returns `true` when the interaction is done.<br>`cappySetting` is one of:<br>- `OMM_SETTING_CAPPY_NONE`<br>- `OMM_SETTING_CAPPY_PLAYER`<br>- `OMM_SETTING_CAPPY_BOUNCE`<br>- `OMM_SETTING_CAPPY_DAMAGE`
---
---Register a hook that's called when Cappy is processing local Mario interactions.<br>
---*Example*: The following function heals Mario if he bounces on a Luigi player's Cappy:
---```lua
---_G.OmmApi.omm_hook_on_process_cappy_mario_interaction(function (cappyPlayerIndex, cappySetting)
---    local m = gMarioStates[cappyPlayerIndex]
---    if cappySetting == OMM_SETTING_CAPPY_BOUNCE and m.character.type == CT_LUIGI then
---        local m0 = gMarioStates[0]
---        m0.healCounter = m0.healCounter + 4
---    end
---end)
---```
_G.OmmApi.omm_hook_on_process_cappy_mario_interaction = function (func)
    -- ...
end

---@param func fun(m: MarioState): boolean Function that takes a MarioState and returns `true` to render the effect.
---
---Register a hook that's called when the improved wing cap gfx is about to be drawn.<br>
---*Example*: The following function renders particles at Mario's hands position, leaving a trail as he flies:
---```lua
---_G.OmmApi.omm_hook_on_render_improved_wing_cap_gfx(function (m)
---    local lhand = mario_get_hand_pos(m, true)
---    local rhand = mario_get_hand_pos(m, false)
---    spawn_non_sync_object(id_bhvSparkle, E_MODEL_SPARKLES_ANIMATION, lhand.x, lhand.y - 20, lhand.z, nil)
---    spawn_non_sync_object(id_bhvSparkle, E_MODEL_SPARKLES_ANIMATION, rhand.x, rhand.y - 20, rhand.z, nil)
---    return true
---end)
---```
_G.OmmApi.omm_hook_on_render_improved_wing_cap_gfx = function (func)
    -- ...
end

---@param func fun(m: MarioState): boolean Function that takes a MarioState and returns `true` to render the effect.
---
---Register a hook that's called when the improved metal cap gfx is about to be drawn.<br>
---*Example*: The following function renders sparkles around Mario:
---```lua
---_G.OmmApi.omm_hook_on_render_improved_metal_cap_gfx(function (m)
---    m.particleFlags = m.particleFlags | PARTICLE_SPARKLES
---    return true
---end)
---```
_G.OmmApi.omm_hook_on_render_improved_metal_cap_gfx = function (func)
    -- ...
end

---@param func fun(m: MarioState): boolean Function that takes a MarioState and returns `true` to render the effect.
---
---Register a hook that's called when the improved vanish cap gfx is about to be drawn.<br>
---*Example*: The following function renders mist particles behind Mario, depending on his speed:
---```lua
---_G.OmmApi.omm_hook_on_render_improved_metal_cap_gfx(function (m)
---    local v = vec3f_length(m.vel)
---    if v > 1 then
---        local dt = math.floor(math.max(1, 50 / v))
---        if m.marioObj.oTimer % dt == 0 then
---            spawn_non_sync_object(bhvOmmVanishMist, E_MODEL_MIST, m.pos.x, m.pos.y + 80, m.pos.z, nil)
---            return true
---        end
---    end
---end)
---```
_G.OmmApi.omm_hook_on_render_improved_vanish_cap_gfx = function (func)
    -- ...
end

---@param m MarioState Mario state.
---@param setting string Setting name.
---
---Returns the value of the `setting` of MarioState `m`. `setting` must be one of:
---- `OMM_SETTING_MOVESET`
---- `OMM_SETTING_CAPPY`
---- `OMM_SETTING_PLAYER`
---- `OMM_SETTING_DAMAGE`
---- `OMM_SETTING_STARS`
---- `OMM_SETTING_POWER_UPS`
---- `OMM_SETTING_BUBBLE`
---- `OMM_SETTING_ANIMS`
---- `OMM_SETTING_HUD`
---- `OMM_SETTING_COLORED_STARS`
---- `OMM_SETTING_CAMERA`
_G.OmmApi.omm_get_setting = function (m, setting)
    -- ...
end

---@param setting string Setting name.
---@param value integer Setting value.
---
---Sets the `value` of the `setting` for the local player. `setting` must be one of:
---- `OMM_SETTING_MOVESET`
---- `OMM_SETTING_CAPPY`
---- `OMM_SETTING_PLAYER`
---- `OMM_SETTING_DAMAGE`
---- `OMM_SETTING_STARS`
---- `OMM_SETTING_POWER_UPS`
---- `OMM_SETTING_BUBBLE`
---- `OMM_SETTING_ANIMS`
---- `OMM_SETTING_HUD`
---- `OMM_SETTING_COLORED_STARS`
---- `OMM_SETTING_CAMERA`
_G.OmmApi.omm_set_setting = function (setting, value)
    -- ...
end

---@param setting string Setting name.
---@param value integer|nil Setting value.
---
---Forces the `value` of the `setting` for all players. `setting` must be one of:
---- `OMM_SETTING_MOVESET`
---- `OMM_SETTING_CAPPY`
---- `OMM_SETTING_PLAYER`
---- `OMM_SETTING_DAMAGE`
---- `OMM_SETTING_STARS`
---- `OMM_SETTING_POWER_UPS`
---- `OMM_SETTING_BUBBLE`
---- `OMM_SETTING_ANIMS`
---- `OMM_SETTING_HUD`
---- `OMM_SETTING_COLORED_STARS`
---- `OMM_SETTING_CAMERA`
_G.OmmApi.omm_force_setting = function (setting, value)
    -- ...
end

---@param setting string Setting name.
---@return integer|nil settingValue Setting value.
---
---Gets the forced value of the `setting` for all players. `setting` must be one of:
---- `OMM_SETTING_MOVESET`
---- `OMM_SETTING_CAPPY`
---- `OMM_SETTING_PLAYER`
---- `OMM_SETTING_DAMAGE`
---- `OMM_SETTING_STARS`
---- `OMM_SETTING_POWER_UPS`
---- `OMM_SETTING_BUBBLE`
---- `OMM_SETTING_ANIMS`
---- `OMM_SETTING_HUD`
---- `OMM_SETTING_COLORED_STARS`
---- `OMM_SETTING_CAMERA`
_G.OmmApi.omm_get_forced_setting = function (setting)
    -- ...
end

---@param feature string Feature name.
---@param disable boolean|nil Set to `true` to disable the feature.
---
---Disables a `feature` for all players. `feature` must be one of:
---- `OMM_FEATURE_ODYSSEY_STAR_DANCE`
---- `OMM_FEATURE_ODYSSEY_DEATH`
---- `OMM_FEATURE_INFINITE_LIVES`
---- `OMM_FEATURE_LOST_COINS`
---- `OMM_FEATURE_SPIN_SHORTCUT`
---- `OMM_FEATURE_TRUE_NON_STOP`
---- `OMM_FEATURE_STARS_DISPLAY`
---- `OMM_FEATURE_POWER_UPS_GFX`
_G.OmmApi.omm_disable_feature = function (feature, disable)
    -- ...
end

---@param feature string Feature name.
---@return boolean|nil isFeatureDisabled Returns `true` if the feature is disabled.
---
---Returns `true` if a `feature` is disabled for all players. `feature` must be one of:
---- `OMM_FEATURE_ODYSSEY_STAR_DANCE`
---- `OMM_FEATURE_ODYSSEY_DEATH`
---- `OMM_FEATURE_INFINITE_LIVES`
---- `OMM_FEATURE_LOST_COINS`
---- `OMM_FEATURE_SPIN_SHORTCUT`
---- `OMM_FEATURE_TRUE_NON_STOP`
---- `OMM_FEATURE_STARS_DISPLAY`
---- `OMM_FEATURE_POWER_UPS_GFX`
_G.OmmApi.omm_is_feature_disabled = function (feature)
    -- ...
end

---@param value string Level value name.
---@param lock boolean|nil Set to `true` to lock a level value.
---
---Locks a Level value for all players. It will prevent OMM Rebirth from changing it. `value` must be the name of one of the [Level Values](https://github.com/coop-deluxe/sm64coopdx/blob/main/docs/lua/structs.md#LevelValues).
_G.OmmApi.omm_lock_level_value = function (value, lock)
    -- ...
end

---@return boolean isAvailable Returns `true` if the OMM camera is available.
---
---Returns `true` if the OMM camera is available, `false` otherwise.
_G.OmmApi.omm_camera_is_available = function ()
    -- ...
end

---@param m MarioState Mario state.
---@return integer intendedYaw Intended yaw.
---
---Returns the `intendedYaw` of MarioState `m`, accounting for the OMM camera.
_G.OmmApi.omm_camera_get_intended_yaw = function (m)
    -- ...
end

---@return integer cameraMode OMM camera mode.
---
---Returns the current `cameraMode` of the OMM camera. One of:
---- `OMM_CAMERA_MODE_8_DIR`
---- `OMM_CAMERA_MODE_16_DIR`
---- `OMM_CAMERA_MODE_INFINITE`
_G.OmmApi.omm_camera_get_mode = function ()
    -- ...
end

---@return integer relativeCameraDistMode OMM camera relative dist mode.
---
---Returns the current `relativeCameraDistMode` of the OMM camera. Value ranges from `-2` to `+3`.
_G.OmmApi.omm_camera_get_relative_dist_mode = function ()
    -- ...
end

---
---Initialize the OMM camera.
_G.OmmApi.omm_camera_init = function ()
    -- ...
end

