-- Local variables for globally defined variables and functions --
local math_random, math_sqrt, math_floor, clamp, obj_scale_random, spawn_non_sync_object, obj_mark_for_deletion =
      math.random, math.sqrt, math.floor, clamp, obj_scale_random, spawn_non_sync_object, obj_mark_for_deletion
local smlua_model_util_get_id = smlua_model_util_get_id
------------------------------------------------------------------

local sOmmSparkleModelIds = {
    [OMM_CONTRIBUTOR_PEACHY_PEACH]  = smlua_model_util_get_id("omm_geo_sparkly_star_pink_gold_sparkle"),
    [OMM_CONTRIBUTOR_PRINCE_FRIZZY] = smlua_model_util_get_id("omm_geo_sparkly_star_red_sparkle"),
    [OMM_CONTRIBUTOR_JOKER_FACTOR]  = smlua_model_util_get_id("omm_geo_sparkly_star_purple_sparkle"),
    [OMM_CONTRIBUTOR_ISAAC]         = smlua_model_util_get_id("omm_geo_sparkly_star_blue_sparkle"),
    [OMM_CONTRIBUTOR_MYSTER_D]      = smlua_model_util_get_id("omm_geo_sparkly_star_green_sparkle"),
}

local function bhv_omm_sparkly_star_sparkle_init(o)
    local vx = 10 * (math_random() - 0.5)
    local vy = 10 * (math_random() - 0.5)
    local vz = 10 * (math_random() - 0.5)
    o.oVelX = vx
    o.oVelY = vy
    o.oVelZ = vz
    local dv = math_sqrt((vx * vx) + (vy * vy) + (vz * vz))
    if dv ~= 0 then
        o.oPosX = o.oPosX + 30 * (vx / dv)
        o.oPosY = o.oPosY + 30 * (vy / dv)
        o.oPosZ = o.oPosZ + 30 * (vz / dv)
    end
    obj_scale_random(o, 0.4, 0.4)
    o.activeFlags = o.activeFlags | ACTIVE_FLAG_INITIATED_TIME_STOP
    o.oAnimState = math_random(1, 2)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.header.gfx.node.flags = o.header.gfx.node.flags | GRAPH_RENDER_BILLBOARD
    o.header.gfx.node.flags = o.header.gfx.node.flags & ~GRAPH_RENDER_INVISIBLE
end

local function bhv_omm_sparkly_star_sparkle_update(o)
    o.oPosX = o.oPosX + o.oVelX
    o.oPosY = o.oPosY + o.oVelY
    o.oPosZ = o.oPosZ + o.oVelZ
    o.oAnimState = o.oAnimState + 1
    if o.oTimer > 30 then obj_mark_for_deletion(o) end
end

local id_bhvOmmSparklyStarSparklePlayer = hook_behavior(nil, OBJ_LIST_UNIMPORTANT, true, bhv_omm_sparkly_star_sparkle_init, bhv_omm_sparkly_star_sparkle_update, "bhvOmmSparklyStarSparklePlayer")

function omm_player_should_spawn_sparkles(playerIndex, pos)
    local np = gNetworkPlayers[playerIndex]
    local m = gMarioStates[playerIndex]
    local marioObj = m.marioObj
    if np.connected and is_player_active(m) and (marioObj.header.gfx.node.flags & GRAPH_RENDER_INVISIBLE) == 0 then
        local id = omm_get_contributor_id(playerIndex)
        if id ~= nil then
            local modelId = sOmmSparkleModelIds[id]
            if modelId ~= nil and marioObj.oTimer % (3 - math_floor(clamp(vec3f_length(m.vel) / 25, 0, 2))) == 0 then
                spawn_non_sync_object(id_bhvOmmSparklyStarSparklePlayer, modelId, pos.x, pos.y + 60, pos.z, function (sparkle)
                    sparkle.header.gfx.node.flags = sparkle.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
                end)
            end
        end
    end
end
