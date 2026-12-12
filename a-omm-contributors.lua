-- Local variables for globally defined variables and functions --
------------------------------------------------------------------

local sOmmContributors = {
    ["PeachyPeach"]  = OMM_CONTRIBUTOR_PEACHY_PEACH,
    ["Isaac"]        = OMM_CONTRIBUTOR_ISAAC,
    ["Isaac0"]       = OMM_CONTRIBUTOR_ISAAC,
    ["PrinceFrizzy"] = OMM_CONTRIBUTOR_PRINCE_FRIZZY,
    ["djoslin0"]     = OMM_CONTRIBUTOR_MYSTER_D,
    ["MysterD"]      = OMM_CONTRIBUTOR_MYSTER_D,
    ["JokerFactor"]  = OMM_CONTRIBUTOR_JOKER_FACTOR,
}

local sOmmMyContributorId = sOmmContributors[mod_storage_load("omm-sparkly") or mod_storage_load("sparkly")]

gOmmIsContributor = sOmmMyContributorId ~= nil
gOmmSparklyShow = sOmmMyContributorId ~= nil

function omm_apply_contributor_id()
    if not gOmmIsContributor then return end
    gPlayerSyncTable[0].ommContributorId = gOmmSparklyShow and sOmmMyContributorId or nil
end

function omm_get_contributor_id(playerIndex)
    if playerIndex == 0 then
        if not gOmmSparklyShow then return nil end
        gPlayerSyncTable[0].ommContributorId = sOmmMyContributorId
        return sOmmMyContributorId
    end
    return gPlayerSyncTable[playerIndex].ommContributorId
end
