-- Local variables for globally defined variables and functions --
local math_floor = math.floor
------------------------------------------------------------------

local np0 = gNetworkPlayers[0]

local sOmmGameData = {}

local function omm_game_check_star_colors(colors)
    if colors == nil then return nil end
    local outColors = {}

    -- If it has 17 elements, assume there is no indexing by COURSE:
    -- (Lua length operator starts at key 1 and counts the number of consecutive elements)
    if #colors == 17 then
        for i, color in ipairs(colors) do
            outColors[i] = clamp(type(color) == "number" and math_floor(color) or 0, 0, 16)
        end
        return outColors
    end

    -- Otherwise, loop through all COURSEs
    for i, courseNum in ipairs({ COURSE_NONE, COURSE_BOB, COURSE_WF, COURSE_JRB, COURSE_CCM, COURSE_BBH, COURSE_HMC, COURSE_LLL, COURSE_SSL, COURSE_DDD, COURSE_SL, COURSE_WDW, COURSE_TTM, COURSE_THI, COURSE_TTC, COURSE_RR, COURSE_BITDW }) do
        local color = colors[courseNum]
        outColors[i] = clamp(type(color) == "number" and math_floor(color) or 0, 0, 16)
    end
    return outColors
end

function omm_clear_game_data()
    sOmmGameData = {}
end

function omm_register_game_data(areaIndex, numMips, slideLevelNum, levelStars, coloredStars, hudStarsColor, levelExitDistance, coloredStarColors)
    sOmmGameData[areaIndex] = {
        areaSplit = (areaIndex ~= -1),
        numMips = numMips,
        slideLevelNum = slideLevelNum,
        levelStars = levelStars,
        -- coloredStars = coloredStars, -- deprecated, coloredStarColors is nil-checked instead
        hudStarsColor = hudStarsColor,
        levelExitDistance = levelExitDistance,
        coloredStarColors = omm_game_check_star_colors(coloredStarColors),
    }
end

function omm_get_game_data()
    if sOmmGameData[np0.currAreaIndex] ~= nil then
        return sOmmGameData[np0.currAreaIndex]
    end
    return sOmmGameData[-1]
end

-- Globally enabled Level values
-- Games can disable those by calling `omm_lock_level_value`
omm_hook_event(HOOK_UPDATE, function ()
    omm_set_level_values({
        previewBlueCoins = 1,
        respawnBlueCoinsSwitch = 1,
        visibleSecrets = 1,
        showStarNumber = 1,
        extendedPauseDisplay = 1,
        pauseExitAnywhere = 1,
    })
end)
