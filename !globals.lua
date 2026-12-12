--
-- Some notes about gGlobalSyncTable and gPlayerSyncTable.
--
-- Anyone can write to gGlobalSyncTable, not only the host.
-- Once a write is performed, the change is propagated to all players.
--
-- The same applies to gPlayerSyncTable. Anyone can write to any gPlayerSyncTable index,
-- AND it updates in every player, even if you write to a remote player gPlayerSyncTable.
-- Which means you can actually override the gPlayerSyncTable[0] value of a remote player. Bad.
-- That's why a mod should only write to gPlayerSyncTable[0]. Each player writes its own stuff.
-- No more stupid desyncs this way.
--
-- Additionally, writing to sync tables doesn't propagate during mod initialization.
-- That's the (only) way to initialize the sync tables fields.
-- And we should do that. If not initialized, all remote sync tables fields appear as nil,
-- until a change is synced for that field (i.e. when someone writes to a sync table).
--

------------------
-- OMM Settings --
------------------

gOmmSettings = {
    [OMM_SETTING_MOVESET] = {
        host = false,
        default = OMM_SETTING_MOVESET_DEFAULT,
    },
    [OMM_SETTING_CAPPY] = {
        host = false,
        default = OMM_SETTING_CAPPY_DEFAULT,
    },
    [OMM_SETTING_PLAYER] = {
        host = true,
        server = "playerInteractions",
        default = gServerSettings.playerInteractions,
    },
    [OMM_SETTING_DAMAGE] = {
        host = true,
        server = "playerKnockbackStrength",
        default = gServerSettings.playerKnockbackStrength,
    },
    [OMM_SETTING_STARS] = {
        host = true,
        server = "stayInLevelAfterStar",
        default = gServerSettings.stayInLevelAfterStar,
    },
    [OMM_SETTING_POWER_UPS] = {
        host = true,
        default = OMM_SETTING_POWER_UPS_DEFAULT,
    },
    [OMM_SETTING_BUBBLE] = {
        host = true,
        server = "bubbleDeath",
        default = gServerSettings.bubbleDeath,
    },
    [OMM_SETTING_ANIMS] = {
        host = false,
        default = OMM_SETTING_ANIMS_DEFAULT,
    },
    [OMM_SETTING_HUD] = {
        host = false,
        default = OMM_SETTING_HUD_DEFAULT,
    },
    [OMM_SETTING_HUD_SIZE] = {
        host = false,
        default = OMM_SETTING_HUD_SIZE_MEDIUM,
    },
    [OMM_SETTING_COLORED_STARS] = {
        host = false,
        default = OMM_SETTING_COLORED_STARS_DEFAULT,
    },
    [OMM_SETTING_CAMERA] = {
        host = false,
        default = OMM_SETTING_CAMERA_DEFAULT,
    },
    [OMM_SETTING_BUTTON_CAPPY] = {
        host = false,
        default = X_BUTTON,
    },
    [OMM_SETTING_BUTTON_SPIN] = {
        host = false,
        default = Y_BUTTON,
    },
    [OMM_SETTING_BUTTON_RADAR] = {
        host = false,
        default = L_TRIG,
    },
    [OMM_SETTING_BUTTON_SETTINGS] = {
        host = false,
        default = X_BUTTON,
    },
    [OMM_SETTING_BUTTON_STARS] = {
        host = false,
        default = L_TRIG,
    },
}

function omm_data_get_setting(playerIndex, setting)
    local s = gOmmSettings[setting]
    if s then
        if s.host then
            return gGlobalSyncTable["ommSetting_" .. setting]
        end
        return gPlayerSyncTable[playerIndex]["ommSetting_" .. setting]
    end
    return nil
end

function omm_data_set_setting(setting, value)
    local s = gOmmSettings[setting]
    if s then
        if s.host then
            gGlobalSyncTable["ommSetting_" .. setting] = value
            if s.server then
                gServerSettings[s.server] = value
            end
        else
            gPlayerSyncTable[0]["ommSetting_" .. setting] = value
        end
    end
end

local function omm_data_init_setting(playerIndex, setting)
    local s = gOmmSettings[setting]
    if s then
        if s.host then
            gGlobalSyncTable["ommSetting_" .. setting] = s.default
            if s.server then
                gServerSettings[s.server] = s.default
            end
        else
            gPlayerSyncTable[playerIndex]["ommSetting_" .. setting] = s.default
        end
    end
end

--------------
-- OMM Data --
--------------

local sOmmData = {}
for i = 0, (MAX_PLAYERS - 1) do
    -- Data
    sOmmData[i] = {
        mario = {
            wallSlideHeight       = gLevelValues.cellHeightLimit,
            wallSlideJumped       = 0,
            wallSlideAngle        = 0,
            spinYaw               = 0,
            spinTimer             = 0,
            spinBufferTimer       = 0,
            spinNumHitCheckpoints = 0,
            spinCheckpoint        = -1,
            spinDirection         = 0,
            midairSpinTimer       = 0,
            midairSpinCounter     = 0,
            airCombo              = 0,
            metalJumpTimer        = 0,
            metalJumpNext         = 0,
            metalPunch            = 0,
            starDanceCourse       = 0,
            starDanceLevel        = 0,
            starDanceArea         = 0,
            starDanceStar         = 0,
            starDanceTimer        = 0,
            starDanceStarBhvId    = 0,
            gfxOffset             = { x = 0, y = 0, z = 0, active = false },
            warpEntry             = { x = 0, y = 0, z = 0, yaw = 0, action = 0, actionArg = 0, level = 0, area = 0, active = false },
            warpDeath             = { x = 0, y = 0, z = 0 },
            warpPipe              = { exiting = false, id = 0, area = 0 },
        },
        cappy = {
            [OMM_CAPPY_EVENT_SPAWN]  = 0,
            [OMM_CAPPY_EVENT_INIT]   = 0,
            [OMM_CAPPY_EVENT_HOMING] = 0,
            [OMM_CAPPY_EVENT_RETURN] = 0,
            [OMM_CAPPY_EVENT_UNLOAD] = 0,
            [OMM_CAPPY_EVENT_BOUNCE] = 0,
        },
    }

    -- Init settings
    for setting, _ in pairs(gOmmSettings) do
        omm_data_init_setting(i, setting)
    end

    -- Cappy stuff
    local marioObj = gMarioStates[i].marioObj
    if marioObj ~= nil then marioObj.oUnk94 = 0 end
end

----------------
-- Misc stuff --
----------------

gOmmIsNetworkLoaded    = false
gOmmMarioHandOpenState = MARIO_HAND_OPEN
gOmmSettingForceValues = {}
gOmmDisableFeatures    = {}
gOmmLockLevelValues    = {}

------------------
-- Level values --
------------------

local sOverriddenLevelValues = {}

function omm_set_level_values(valuesTable)
    for value, override in pairs(valuesTable) do
        if not gOmmLockLevelValues[value] then
            if sOverriddenLevelValues[value] == nil then
                sOverriddenLevelValues[value] = gLevelValues[value]
            end
            gLevelValues[value] = override
        end
    end
end

function omm_unset_level_values(valuesList)
    for _, value in ipairs(valuesList) do
        if sOverriddenLevelValues[value] ~= nil then
            gLevelValues[value] = sOverriddenLevelValues[value]
            sOverriddenLevelValues[value] = nil
        end
    end
end

-------------
-- Getters --
-------------

function omm_data_get_mario(m)
    return sOmmData[m.playerIndex].mario
end

function omm_data_get_cappy(m)
    return sOmmData[m.playerIndex].cappy
end

-- Create settings getters
for setting, _ in pairs(gOmmSettings) do
    _ENV["omm_data_get_setting_" .. setting] = function (m)
        return omm_data_get_setting(m.playerIndex, setting)
    end
end

---------------
-- Shortcuts --
---------------

function omm_is_odyssey_moveset(m)
    return omm_data_get_setting_moveset(m) == OMM_SETTING_MOVESET_ODYSSEY
end
