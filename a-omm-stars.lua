-- Local variables for globally defined variables and functions --
local if_then_else = if_then_else
local level_script_parse = level_script_parse
local pairs, ipairs = pairs, ipairs
------------------------------------------------------------------

local STAR_SEVEN = { [-1] = "Star 7", [1] = "STAR 7" }

local np0 = gNetworkPlayers[0]

-------------------
-- Star counters --
-------------------

-- Account for a mod that allows for 8 stars per level
function omm_stars_get_max_stars_per_level()
    return _G.EighthStar and 8 or 7
end

function omm_stars_is_collected(courseNum, starNum)
    if starNum < 1 or starNum > omm_stars_get_max_stars_per_level() then
        return false
    end

    local currSaveFileIndex = get_current_save_file_num() - 1
    if starNum < 8 then
        return (save_file_get_star_flags(currSaveFileIndex, courseNum - 1) & (1 << (starNum - 1))) ~= 0
    end

    -- EighthStar code
    if _G.EighthStar and starNum == 8 then

        -- For the Castle, check the moat drained flag
        if courseNum == COURSE_NONE then
            return (save_file_get_flags() & SAVE_FLAG_MOAT_DRAINED) ~= 0
        end

        -- For the other courses, check the cannon flag
        return save_file_is_cannon_unlocked(currSaveFileIndex, courseNum - 1) ~= 0
    end

    return false
end

--------------------
-- Star behaviors --
--------------------

local sOmmSm64StarBehaviors = {
    [id_bhvStar]                    = function (bhvParams) return true end,
    [id_bhvSpawnedStar]             = function (bhvParams) return true end, -- For exclamation boxes
    [id_bhvHiddenStar]              = function (bhvParams) return true end,
    [id_bhvHiddenRedCoinStar]       = function (bhvParams) return true end,
    [id_bhvBowserCourseRedCoinStar] = function (bhvParams) return true end,
    [id_bhvKingBobomb]              = function (bhvParams) return true end,
    [id_bhvKoopa]                   = function (bhvParams) return (bhvParams & 0x00FF0000) ~= 0 end,
    [id_bhvWhompKingBoss]           = function (bhvParams) return true end,
    [id_bhvUnagi]                   = function (bhvParams) return (bhvParams & 0x00010000) ~= 0 end,
    [id_bhvTreasureChestsJrb]       = function (bhvParams) return true end,
    [id_bhvCcmTouchedStarSpawn]     = function (bhvParams) return true end,
    [id_bhvTuxiesMother]            = function (bhvParams) return true end,
    [id_bhvRacingPenguin]           = function (bhvParams) return true end,
    [id_bhvSnowmansHead]            = function (bhvParams) return true end,
    [id_bhvGhostHuntBigBoo]         = function (bhvParams) return true end,
    [id_bhvMerryGoRoundBooManager]  = function (bhvParams) return true end,
    [id_bhvBalconyBigBoo]           = function (bhvParams) return true end,
    [id_bhvMrI]                     = function (bhvParams) return (bhvParams & 0x00FF0000) ~= 0 end,
    [id_bhvBigBully]                = function (bhvParams) return true end,
    [id_bhvBigBullyWithMinions]     = function (bhvParams) return true end,
    [id_bhvKlepto]                  = function (bhvParams) return (bhvParams & 0x00FF0000) ~= 0 end,
    [id_bhvEyerokBoss]              = function (bhvParams) return true end,
    [id_bhvTreasureChests]          = function (bhvParams) return true end,
    [id_bhvMantaRay]                = function (bhvParams) return true end,
    [id_bhvJetStreamRingSpawner]    = function (bhvParams) return true end,
    [id_bhvBigChillBully]           = function (bhvParams) return true end,
    [id_bhvUkikiCage]               = function (bhvParams) return true end,
    [id_bhvWigglerHead]             = function (bhvParams) return true end,
    [id_bhvFirePiranhaPlant]        = function (bhvParams) return (bhvParams & 0x00FF0000) ~= 0 end,
}

local sOmmStarBehaviors = {}

function omm_clear_star_behaviors()
    sOmmStarBehaviors = {}
end

function omm_register_star_behavior(bhvId, name, nameCaps, condition)
    sOmmStarBehaviors[bhvId] = { [-1] = name, [1] = nameCaps, condition_f = (condition or function (bhvParams) return true end) }
end

function omm_get_star_name(courseNum, starNum, starBhvId, charCase)

    -- Custom star name
    local starBehavior = sOmmStarBehaviors[starBhvId]
    if starBehavior ~= nil then
        local starName = starBehavior[charCase]
        if starName ~= nil then
            return starName
        end
    end

    -- 7th star of a main course that's not a coins star
    -- Better than displaying "0 coins star"
    if starNum == 7 and course_is_main_course(courseNum) and gLevelValues.coinsRequiredForCoinStar == 0 then
        return STAR_SEVEN[charCase]
    end

    -- Regular star
    return get_star_name_ascii(courseNum, starNum, charCase)
end

-----------------
-- Parse level --
-----------------

local ALL_AREAS = ((1 << MAX_AREAS) - 1)

local sOmmLevelStars = {}
local sOmmLevelNum = 0
local sOmmAreaBit = 0

local sOmmMipsLevel = -1
local sOmmMipsArea  = -1

function omm_clear_level_stars()
    sOmmLevelStars = {}
end

function omm_register_level_stars(levelNum, starBits)
    sOmmLevelStars[levelNum] = { 0, 0, 0, 0, 0, 0, 0, 0 }
    local levelStars = sOmmLevelStars[levelNum]
    local maxStars = omm_stars_get_max_stars_per_level()
    for i = 1, maxStars do
        local star = (starBits >> (4 * (maxStars - i))) & 0xF
        levelStars[i] = if_then_else(star ~= 0, ALL_AREAS, 0)
    end
end

local function omm_set_level_star_area_bit(starIndex)
    if starIndex < 0 or starIndex >= omm_stars_get_max_stars_per_level() then return end
    local levelStars = sOmmLevelStars[sOmmLevelNum]
    levelStars[1 + starIndex] = levelStars[1 + starIndex] | sOmmAreaBit
end

local function omm_level_stars_handle_exclamation_box_bhv(bhvParams)
    local starIndex = ((bhvParams >> 24) & 0xFF)
    local boxIndex  = ((bhvParams >> 16) & 0xFF)

    -- Support mods that override exclamation boxes
    if _G.CustomExclamationBox then
        for _, value in ipairs(_G.CustomExclamationBox.getContentsTable()) do
            if boxIndex == value[1] then
                omm_level_stars_process_object(value[5], (starIndex | value[3]) << 24)
                return
            end
        end
        return
    end

    -- Exclamation box behavior wasn't overriden
    for _, content in ipairs(get_exclamation_box_contents()) do
        if boxIndex == content.id then
            omm_level_stars_process_object(content.behavior, (starIndex | content.firstByte) << 24)
            return
        end
    end
end

function omm_level_stars_process_object(bhvId, bhvParams)

    -- Common star behaviors
    local starBehavior_f = sOmmSm64StarBehaviors[bhvId]
    if starBehavior_f ~= nil and starBehavior_f(bhvParams) then
        local starIndex = ((bhvParams >> 24) & 0xFF)
        omm_set_level_star_area_bit(starIndex)
        return true
    end

    -- Registered star behaviors
    local starBehavior = sOmmStarBehaviors[bhvId]
    if starBehavior ~= nil and starBehavior.condition_f(bhvParams) then
        local starIndex = ((bhvParams >> 24) & 0xFF)
        omm_set_level_star_area_bit(starIndex)
        return true
    end

    -- Exclamation boxes
    if bhvId == id_bhvExclamationBox then
        omm_level_stars_handle_exclamation_box_bhv(bhvParams)
        return true
    end

    -- Toads
    if bhvId == id_bhvToadMessage then
        local dialogId = ((bhvParams >> 24) & 0xFF)
        if dialogId == gBehaviorValues.dialogs.ToadStar1Dialog then omm_set_level_star_area_bit(0) end
        if dialogId == gBehaviorValues.dialogs.ToadStar2Dialog then omm_set_level_star_area_bit(1) end
        if dialogId == gBehaviorValues.dialogs.ToadStar3Dialog then omm_set_level_star_area_bit(2) end
        return true
    end

    -- Mips
    if bhvId == id_bhvMips then
        sOmmMipsLevel = sOmmLevelNum
        sOmmMipsArea = sOmmAreaBit
        if not gOmmGameIsUnsupportedRomHack then
            for i = 1, omm_get_game_data().numMips do
                omm_set_level_star_area_bit(2 + i)
            end
        end
        return true
    end

    return false
end

local function omm_init_level_stars(areaIndex, bhvData, macroBhvIds, macroBhvArgs, macroBhvModels)

    -- AREA
    if areaIndex ~= nil then

        -- If this is not a supported romhack, search for the slide star
        if gOmmGameIsUnsupportedRomHack then
            local collision = smlua_collision_util_get_level_collision(sOmmLevelNum, areaIndex)
            if collision then
                local foundSurfaceTypes = smlua_collision_util_find_surface_types(collision)
                if foundSurfaceTypes then
                    local validSurfaces = 0
                    for _, surfaceType in pairs(foundSurfaceTypes) do
                        if surfaceType == SURFACE_TIMER_START or surfaceType == SURFACE_TIMER_END then validSurfaces = validSurfaces + 1 end
                    end

                    -- Found the star
                    if validSurfaces > 1 then
                        sOmmLevelStars[sOmmLevelNum][1 + gLevelValues.pssSlideStarIndex] = ALL_AREAS
                    end
                end
            end
        end

        sOmmAreaBit = if_then_else(omm_get_game_data().areaSplit, 1 << areaIndex, ALL_AREAS)
        return
    end

    -- OBJECT
    if bhvData ~= nil then
        omm_level_stars_process_object(bhvData.behavior, bhvData.behaviorArg)
        return
    end

    -- MACRO
    if macroBhvIds ~= nil and macroBhvArgs ~= nil then
        local i = 0
        while macroBhvIds[i] ~= nil do
            if macroBhvIds[i] == id_bhvExclamationBox then
                omm_level_stars_handle_exclamation_box_bhv(macroBhvArgs[i])
            end
            i = i + 1
        end
        return
    end
end

local function omm_fix_level_stars()
    local levelStars = sOmmLevelStars[sOmmLevelNum]

    -- Main courses
    if level_is_main_course(sOmmLevelNum) then

        -- 100 coins star
        -- Set the star only if the level has at least one star
        if gLevelValues.coinsRequiredForCoinStar > 0 then
            for i = 1, omm_stars_get_max_stars_per_level() do
                if levelStars[i] ~= 0 then
                    levelStars[7] = ALL_AREAS
                    break
                end
            end
        end

        -- Fill the blanks between stars
        -- Due to the presence of the star select screen, we can assume that
        -- a course cannot have missing stars before its last star
        local lastStarIndex = 0
        for i = 6, 1, -1 do
            if levelStars[i] ~= 0 then
                lastStarIndex = i
            elseif i <= lastStarIndex then
                levelStars[i] = ALL_AREAS
            end
        end
    end

    -- Slide course: 2nd star
    if not gOmmGameIsUnsupportedRomHack and sOmmLevelNum == omm_get_game_data().slideLevelNum then
        levelStars[1 + gLevelValues.pssSlideStarIndex] = ALL_AREAS
    end
end

-----------------
-- Level stars --
-----------------

local sOmmLevelsToParse = {
    [LEVEL_BOB]              = { LEVEL_BOB },
    [LEVEL_WF]               = { LEVEL_WF },
    [LEVEL_JRB]              = { LEVEL_JRB },
    [LEVEL_CCM]              = { LEVEL_CCM },
    [LEVEL_BBH]              = { LEVEL_BBH },
    [LEVEL_HMC]              = { LEVEL_HMC },
    [LEVEL_LLL]              = { LEVEL_LLL },
    [LEVEL_SSL]              = { LEVEL_SSL },
    [LEVEL_DDD]              = { LEVEL_DDD },
    [LEVEL_SL]               = { LEVEL_SL },
    [LEVEL_WDW]              = { LEVEL_WDW },
    [LEVEL_TTM]              = { LEVEL_TTM },
    [LEVEL_THI]              = { LEVEL_THI },
    [LEVEL_TTC]              = { LEVEL_TTC },
    [LEVEL_RR]               = { LEVEL_RR },
    [LEVEL_BITDW]            = { LEVEL_BITDW },
    [LEVEL_BITFS]            = { LEVEL_BITFS },
    [LEVEL_BITS]             = { LEVEL_BITS },
    [LEVEL_PSS]              = { LEVEL_PSS },
    [LEVEL_COTMC]            = { LEVEL_COTMC },
    [LEVEL_TOTWC]            = { LEVEL_TOTWC },
    [LEVEL_VCUTM]            = { LEVEL_VCUTM },
    [LEVEL_WMOTR]            = { LEVEL_WMOTR },
    [LEVEL_SA]               = { LEVEL_SA },
    [LEVEL_ENDING]           = { LEVEL_ENDING },
    [LEVEL_CASTLE]           = { LEVEL_CASTLE },
    [LEVEL_CASTLE_GROUNDS]   = { LEVEL_CASTLE_GROUNDS },
    [LEVEL_CASTLE_COURTYARD] = { LEVEL_CASTLE_COURTYARD },
    [LEVEL_NONE]             = { LEVEL_CASTLE, LEVEL_CASTLE_GROUNDS, LEVEL_CASTLE_COURTYARD }, -- Castle stars
}

-- Hash set of castle levels
local sOmmCastleLevels = {}
for _, levelNum in pairs(sOmmLevelsToParse[LEVEL_NONE]) do
    sOmmCastleLevels[levelNum] = true
end

function omm_get_level_stars(levelNum, areaIndex)

    -- If not filled, parse level script to register stars (once per level)
    -- Skip vanilla levels if it's a romhack
    if sOmmLevelStars[levelNum] == nil then
        sOmmLevelStars[levelNum] = { 0, 0, 0, 0, 0, 0, 0, 0 }
        sOmmLevelNum = levelNum
        sOmmAreaBit = 0
        local levels = sOmmLevelsToParse[levelNum]
        if levels ~= nil then
            for _, level in ipairs(levels) do
                if not gOmmGameIsRomHack or not level_is_vanilla_level(level) then
                    level_script_parse(level, omm_init_level_stars)
                    omm_fix_level_stars()
                end
            end
        end
    end

    -- Return the stars only if there is at least one star in the level
    local levelStars = sOmmLevelStars[levelNum]
    for i = 1, omm_stars_get_max_stars_per_level() do
        if (levelStars[i] & (1 << areaIndex)) ~= 0 then
            return levelStars
        end
    end

    -- Otherwise return nil
    return nil
end

-- After everything is parsed, complete the final count
local sOmmStarsFinalStarCount = -1
local sOmmStarsLastCheckedArea = -1
function omm_level_stars_all_parsed()
    if sOmmStarsFinalStarCount ~= -1 and sOmmStarsLastCheckedArea == np0.currAreaIndex then
        return sOmmStarsFinalStarCount
    end
    sOmmStarsFinalStarCount = 0
    sOmmStarsLastCheckedArea = np0.currAreaIndex

    local areaBit = if_then_else(omm_get_game_data().areaSplit, 1 << np0.currAreaIndex, ALL_AREAS)

    -- Count stars
    for levelNum, _ in pairs(sOmmLevelsToParse) do
        if sOmmCastleLevels[levelNum] == nil then -- Make sure to not count castle stars multiple times
            local levelStars = omm_get_level_stars(levelNum, sOmmStarsLastCheckedArea)
            if levelStars ~= nil then
                for _, star in ipairs(levelStars) do
                    if star & areaBit ~= 0 then
                        sOmmStarsFinalStarCount = sOmmStarsFinalStarCount + 1
                    end
                end
            end
        end
    end

    if sOmmMipsLevel == -1 then return sOmmStarsFinalStarCount end

    -- For some romhacks, Mips could be the last star to get, so we
    -- count Mips stars after we know about all the other stars.
    -- If Mips 1 has a higher requirement than Mips 2 we'll catch that in the loop.
    local mipsLevel = sOmmLevelStars[sOmmMipsLevel]
    local starAdded = false
    repeat -- This is like a do-while loop from C, it will always run at least once
        starAdded = false
        if mipsLevel[4] & sOmmMipsArea == 0 and gBehaviorValues.MipsStar1Requirement <= sOmmStarsFinalStarCount then
            mipsLevel[4] = mipsLevel[4] | sOmmMipsArea
            sOmmStarsFinalStarCount = sOmmStarsFinalStarCount + 1
            starAdded = true
        end
        if mipsLevel[5] & sOmmMipsArea == 0 and gBehaviorValues.MipsStar2Requirement <= sOmmStarsFinalStarCount then
            mipsLevel[5] = mipsLevel[5] | sOmmMipsArea
            sOmmStarsFinalStarCount = sOmmStarsFinalStarCount + 1
            starAdded = true
        end
    until not starAdded

    return sOmmStarsFinalStarCount
end
