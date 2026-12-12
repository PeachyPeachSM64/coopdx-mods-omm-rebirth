--
-- Implementation of the API functions
-- Used to generate omm-z-api.lua
--

local sOmmRegisteredGames = {}
local sOmmApiHooks = {}

local lua_rawget = rawget
local lua_rawset = rawset

local function omm_api_get(t, k)
    local v = __OmmApi[k] or __OmmApi.OmmApi[k]
    if v ~= nil then return v end
    return lua_rawget(t, k)
end

local function omm_api_set(t, k, v)
    if __OmmApi[k] ~= nil or __OmmApi.OmmApi[k] ~= nil then
        error('Attempting to modify key `' .. k .. '` of read-only table')
    else
        lua_rawset(t, k, v)
    end
end

-- Backwards compatibility for old API
local OMM_API_OLD_TO_NEW_HOOKS = {
    omm_allow_cappy_object_interaction   = "omm_hook_on_allow_cappy_object_interaction",
    omm_resolve_cappy_object_interaction = "omm_hook_on_process_cappy_object_interaction",
    omm_allow_cappy_mario_interaction    = "omm_hook_on_allow_cappy_mario_interaction",
    omm_resolve_cappy_mario_interaction  = "omm_hook_on_process_cappy_mario_interaction",
}

function omm_api_create_table(api)
    local t = {}
    local mt = {
        __index = api,
        __newindex = function(_, k, v)
            local newHook = OMM_API_OLD_TO_NEW_HOOKS[k]
            if newHook ~= nil then
                if network_is_server() then
                    djui_chat_message_create('\\#fc0\\WARNING: Setting OMM Rebirth API hook `' .. k .. '` is deprecated, call `' .. newHook .. '` instead')
                end
                _G.OmmApi[newHook](v)
                return
            end
            error('Attempting to modify key `' .. k .. '` of read-only table')
        end,
        __metatable = false
    }
    setmetatable(t, mt)
    return t
end

function omm_api_expose_to_global_env()

    -- Override rawget and rawset to make sure the API is accessible anywhere and truly read-only
    _G.rawget = omm_api_get
    _G.rawset = omm_api_set

    -- Expose the API to global env and make it read-only
    local mt = {
        __index = omm_api_get,
        __newindex = omm_api_set,
        __metatable = false,
    }
    setmetatable(_G, mt)
end

function omm_api_call_hook(hook, default_f, ...)
    local hooked = sOmmApiHooks[hook] or {}
    for _, func_f in pairs(hooked) do
        local res = func_f(...)
        if res ~= nil then
            return res
        end
    end
    if type(default_f) == "function" then
        return default_f(...)
    end
    return default_f
end

local function omm_api_register_hook(hook, func)
    local index = get_active_mod().index
    if not sOmmApiHooks[hook] then
        sOmmApiHooks[hook] = {}
    end
    sOmmApiHooks[hook][index] = func
end

-----------------------
-- Register rom-hack --
-----------------------

---@api omm_register_game
---@section Register rom-hack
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
function omm_api_register_game(name, condition, callback)
    sOmmRegisteredGames[#sOmmRegisteredGames + 1] = { name = name, condition_f = condition, callback_f = callback, loaded = false }
end

---@api omm_register_game_data
---@section Register rom-hack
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
function omm_api_register_game_data(areaIndex, numMips, slideLevelNum, levelStars, coloredStars, hudStarsColor, levelExitDistance, coloredStarColors)
    omm_register_game_data(areaIndex, numMips, slideLevelNum, levelStars, coloredStars, hudStarsColor, levelExitDistance, coloredStarColors)
end

---@api omm_register_level_stars
---@section Register rom-hack
---@param levelNum LevelNum Level number.
---@param starBits integer Stars in the level.
---
---Register stars for the level `levelNum`. `starBits` is an hexadecimal sequence of `0` or `1` corresponding to the presence or absence of a star, starting from left. For example, `starBits = 0x1101101` means the level has 5 stars, corresponding to star numbers 1, 2, 4, 5 and 7.
function omm_api_register_level_stars(levelNum, starBits)
    omm_register_level_stars(levelNum, starBits)
end

---@api omm_register_star_behavior
---@section Register rom-hack
---@param bhvId integer Behavior id.
---@param name string Behavior name.
---@param nameCaps string Behavior name (capital).
---@param condition fun(bhvParams:integer):boolean Condition to fulfill to be a collectible star.
---
---Register a star behavior from its `bhvId`, `name` and `nameCaps` (capital name). `condition` is a function that takes a `bhvParams` and returns a boolean. Only if the condition is fulfilled that the behavior is considered a star.
function omm_api_register_star_behavior(bhvId, name, nameCaps, condition)
    omm_register_star_behavior(bhvId, name, nameCaps, condition)
end

---@api omm_register_camera_init_preset
---@section Register rom-hack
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
function omm_api_register_camera_init_preset(levelNum, areaIndex, pitch, yaw, cameraDistMode)
    omm_register_camera_init_preset(levelNum, areaIndex, pitch, yaw, cameraDistMode)
end

---@api omm_register_camera_no_collision_box
---@section Register rom-hack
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
function omm_api_register_camera_no_collision_box(levelNum, areaIndex, xMin, xMax, yMin, yMax, zMin, zMax)
    omm_register_camera_no_collision_box(levelNum, areaIndex, xMin, xMax, yMin, yMax, zMin, zMax)
end

---@api omm_register_warp_pipe
---@section Register rom-hack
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
function omm_api_register_warp_pipe(levelNum, id, areaIndex, node, dest, x, y, z, pitch, yaw, roll, exit)
    omm_register_warp_pipe(levelNum, id, areaIndex, node, dest, x, y, z, pitch, yaw, roll, exit)
end

---@api omm_register_world_update
---@section Register rom-hack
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
function omm_api_register_world_update(courseNum, worldUpdateFlags, update)
    omm_register_world_update(courseNum, worldUpdateFlags, update)
end

------------------------
-- Cappy interactions --
------------------------

---@api omm_hook_on_allow_cappy_object_interaction
---@section Hooks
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
function omm_api_hook_on_allow_cappy_object_interaction(func)
    omm_api_register_hook("omm_hook_on_allow_cappy_object_interaction", func)
end

---@api omm_hook_on_process_cappy_object_interaction
---@section Hooks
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
function omm_api_hook_on_process_cappy_object_interaction(func)
    omm_api_register_hook("omm_hook_on_process_cappy_object_interaction", func)
end

---@api omm_hook_on_allow_cappy_mario_interaction
---@section Hooks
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
function omm_api_hook_on_allow_cappy_mario_interaction(func)
    omm_api_register_hook("omm_hook_on_allow_cappy_mario_interaction", func)
end

---@api omm_hook_on_process_cappy_mario_interaction
---@section Hooks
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
function omm_api_hook_on_process_cappy_mario_interaction(func)
    omm_api_register_hook("omm_hook_on_process_cappy_mario_interaction", func)
end

------------------------
-- Improved power-ups --
------------------------

---@api omm_hook_on_render_improved_wing_cap_gfx
---@section Hooks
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
function omm_api_hook_on_render_improved_wing_cap_gfx(func)
    omm_api_register_hook("omm_hook_on_render_improved_wing_cap_gfx", func)
end

---@api omm_hook_on_render_improved_metal_cap_gfx
---@section Hooks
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
function omm_api_hook_on_render_improved_metal_cap_gfx(func)
    omm_api_register_hook("omm_hook_on_render_improved_metal_cap_gfx", func)
end

---@api omm_hook_on_render_improved_vanish_cap_gfx
---@section Hooks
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
function omm_api_hook_on_render_improved_vanish_cap_gfx(func)
    omm_api_register_hook("omm_hook_on_render_improved_vanish_cap_gfx", func)
end

--------------
-- Settings --
--------------

---@api omm_get_setting
---@section Settings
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
function omm_api_get_setting(m, setting)
    return omm_data_get_setting(m.playerIndex, setting)
end

---@api omm_set_setting
---@section Settings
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
function omm_api_set_setting(setting, value)
    return omm_data_set_setting(setting, value)
end

---@api omm_force_setting
---@section Settings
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
function omm_api_force_setting(setting, value)
    gOmmSettingForceValues[setting] = value
end

---@api omm_get_forced_setting
---@section Settings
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
function omm_api_get_forced_setting(setting)
    return gOmmSettingForceValues[setting]
end

--------------
-- Features --
--------------

---@api omm_disable_feature
---@section Features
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
function omm_api_disable_feature(feature, disable)
    gOmmDisableFeatures[feature] = disable
end

---@api omm_is_feature_disabled
---@section Features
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
function omm_api_is_feature_disabled(feature)
    return gOmmDisableFeatures[feature]
end

------------------
-- Level values --
------------------

---@api omm_lock_level_value
---@section Level values
---@param value string Level value name.
---@param lock boolean|nil Set to `true` to lock a level value.
---
---Locks a Level value for all players. It will prevent OMM Rebirth from changing it. `value` must be the name of one of the [Level Values](https://github.com/coop-deluxe/sm64coopdx/blob/main/docs/lua/structs.md#LevelValues).
function omm_api_lock_level_value(value, lock)
    gOmmLockLevelValues[value] = lock
end

----------------
-- Games Hook --
----------------

omm_hook_event(HOOK_UPDATE, function ()
    for _, game in ipairs(sOmmRegisteredGames) do
        if not game.loaded and game.condition_f() then
            omm_clear_game_data()
            omm_clear_level_stars()
            omm_clear_star_behaviors()
            omm_clear_camera_init_presets()
            omm_clear_camera_no_collision_boxes()
            omm_clear_warp_pipes()
            omm_clear_world_updates()
            game.callback_f()
            game.loaded = true
            __OmmApi.OmmGame = game.name
        end
    end
    gOmmGameIsUnsupportedRomHack = __OmmApi.OmmGame == "Rom-hack"
end, 100)
