-- Local variables for globally defined variables and functions --
local math_random, math_floor, clamp, spawn_non_sync_object, obj_mark_for_deletion =
      math.random, math.floor, clamp, spawn_non_sync_object, obj_mark_for_deletion
local smlua_model_util_get_id = smlua_model_util_get_id
local obj_set_model_extended = obj_set_model_extended
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]

local sOmmStarObjects = {}

------------------
-- Star texture --
------------------

local G_TEXTURE_GEN = 0x00040000

local id_bhvDummyStar = hook_behavior(nil, OBJ_LIST_DEFAULT, true, nil, nil)

local sStarTextureGfx = nil
local sOmmStarTextureGfx = nil

-- First, spawn a dummy object with the star model
omm_hook_event(HOOK_ON_SYNC_VALID, function ()
    local dummyStar = spawn_non_sync_object(id_bhvDummyStar, E_MODEL_STAR, 0, 0, 0, nil)
    if dummyStar then
        dummyStar.header.gfx.skipInViewCheck = true
        obj_scale(dummyStar, 0)
    end
end)

-- Then, find the star texture after one round of geo processing
-- It is to ensure the geo switch nodes are properly set
omm_hook_event(HOOK_UPDATE, function ()
    if sStarTextureGfx == nil then
        local dummyStar = obj_get_first_with_behavior_id(id_bhvDummyStar)
        if dummyStar then
            geo_traverse_graph_node(dummyStar.header.gfx.sharedChild, function (node)
                if node.type == GRAPH_NODE_TYPE_DISPLAY_LIST then
                    local gfx = cast_graph_node(node).displayList
                    local texgen = false
                    gfx_parse(gfx, function(cmd, op)
                        if op == G_GEOMETRYMODE and (cmd.w1 & G_TEXTURE_GEN) ~= 0 then
                            texgen = true
                        elseif op == G_SETTIMG and texgen then
                            sStarTextureGfx = gfx_get_from_name("star_texture_gfx") or gfx_create("star_texture_gfx", 7)
                            gfx_copy(sStarTextureGfx, cmd, 7)
                            return true
                        end
                    end)
                end
                if sStarTextureGfx ~= nil then
                    return false
                end
                return true
            end)
            obj_mark_for_deletion(dummyStar)
        end
    end
end)

-- Finally, update all star models
omm_hook_event(HOOK_UPDATE, function ()
    if sStarTextureGfx ~= nil then
        for _, star in pairs(sOmmStarObjects) do
            local model = obj_get_model_id_extended(star.object)
            if model == E_MODEL_STAR or model == E_MODEL_TRANSPARENT_STAR then -- Make sure it's still a star
                obj_set_model_extended(star.object, star.model)
            end
        end
    end
end)

-- Remove object from star list when unloaded
omm_hook_event(HOOK_ON_OBJECT_UNLOAD, function (o)
    sOmmStarObjects[o._pointer] = nil
end)

-- Reset stuff on level init
omm_hook_event(HOOK_ON_LEVEL_INIT, function ()
    sOmmStarObjects = {}
    sStarTextureGfx = nil
    sOmmStarTextureGfx = nil
end)

----------------
-- Star model --
----------------

local sOmmStarModels = {
    [0x7A] = smlua_model_util_get_id("omm_geo_star_opaque"),      -- MODEL_STAR
    [0x79] = smlua_model_util_get_id("omm_geo_star_transparent"), -- MODEL_TRANSPARENT_STAR
}

local function on_set_star_model(o, modelID)
    if omm_data_get_setting_color(m0) == OMM_SETTING_COLORED_STARS_ON then
        if obj_has_behavior_id(o, id_bhvRedCoinStarMarker) ~= 0 then
            obj_mark_for_deletion(o)
        else
            local starModel = sOmmStarModels[modelID]
            if starModel ~= nil then
                if sStarTextureGfx ~= nil then
                    obj_set_model_extended(o, starModel)
                else
                    sOmmStarObjects[o._pointer] = {
                        object = o,
                        model = starModel
                    }
                end
            end
        end
    end
end

omm_hook_event(HOOK_OBJECT_SET_MODEL, on_set_star_model)

-----------------
-- Custom Star --
-----------------

local function set_vtx(vtx, x, y, tu, tv, a)
    vtx.x, vtx.y = x, y
    vtx.tu, vtx.tv = tu, tv
    vtx.r, vtx.g, vtx.b, vtx.a = 0xFF, 0xFF, 0XFF, a
    return vtx_get_next_vertex(vtx)
end

local function check_fake_star(o)
    return
        obj_get_first_with_behavior_id(id_bhvActSelector) ~= nil or -- Star select
    (
        not obj_is_star(o) and
        obj_has_behavior_id(o, id_bhvCelebrationStar) == 0 and
        obj_has_behavior_id(o, id_bhvOmmStarCelebration) == 0 and
        obj_has_behavior_id(o, id_bhvGrandStar) == 0 and
        obj_has_behavior_id(o, id_bhvUnlockDoorStar) == 0 and
        obj_has_behavior_id(o, id_bhvStaticObject) == 0 -- Ending cutscene grand star
    )
end

function omm_geo_star_body_update(node)
    if not sStarTextureGfx then return end

    local o = geo_get_current_object()

    -- On the star select screen, there is a delay before currCourseNum is updated
    -- During HOOK_OBJECT_SET_MODEL, currCourseNum is not updated yet, so the star color code must be here
    local colors = omm_get_game_data().coloredStarColors
    if colors then
        o.oAnimState = colors[clamp(np0.currCourseNum, 0, 16) + 1]
    else
        o.oAnimState = 17
    end

    local gfx = cast_graph_node(geo_traverse_by_path(node, {
        GRAPH_NODE_TYPE_SWITCH_CASE,
        { GRAPH_NODE_TYPE_DISPLAY_LIST, o.oAnimState + 1 },
    })).displayList

    -- Change star texture
    if o.oAnimState == 17 then
        gfx_copy(gfx, sStarTextureGfx, 7)
    end

    sOmmStarTextureGfx = gfx
end

---------------
-- Star glow --
---------------

local function omm_geo_star_glow_delete(data)
    if data.gfx then gfx_delete(data.gfx) end
    if data.vtx then vtx_delete(data.vtx) end
    if data.tri then gfx_delete(data.tri) end
end

local OmmGeoStarGlowStructure = {
    gfx = nil,
    vtx = nil,
    tri = nil,
    timer = 0,
    tu = { 0, 0 },
    tv = { 0, 0 },
    unload = omm_geo_star_glow_delete
}

function omm_geo_star_glow_update(node)
    if not sOmmStarTextureGfx then return end

    local scNode = cast_graph_node(node)
    local o = geo_get_current_object()

    -- Don't display the glow for "fake" stars
    if check_fake_star(o) then
        scNode.selectedCase = 1
        return
    end
    scNode.selectedCase = 0

    local data = geo_get_geo_data(o, "omm_geo_star_glow", OmmGeoStarGlowStructure)

    -- Init geo data
    if data.gfx == nil then
        local oid = tostring(o._pointer)
        local gfx = gfx_get_from_name("omm_star_glow_gfx")
        local len = gfx_get_length(gfx)
        local nvtx = OMM_STAR_GLOW_NUM_POINTS * 2 + 1
        data.gfx = gfx_create("omm_star_glow_gfx_" .. oid, len)
        data.vtx = vtx_create("omm_star_glow_vertices_" .. oid, nvtx * 2)
        data.tri = gfx_create("omm_star_glow_triangles_" .. oid, OMM_STAR_GLOW_NUM_POINTS * 2 + 1)
        gfx_copy(data.gfx, gfx, len)
        gfx_set_command(gfx_get_command(data.gfx, 11), "gsSPVertex(%v, %i, 0)", data.vtx, nvtx)
        gfx_set_command(gfx_get_command(data.gfx, 12), "gsSPDisplayList(%g)", data.tri)
        gfx_set_command(gfx_get_command(data.gfx, 13), "gsSPVertex(%v, %i, 0)", vtx_get_vertex(data.vtx, nvtx), nvtx)
        gfx_set_command(gfx_get_command(data.gfx, 14), "gsSPDisplayList(%g)", data.tri)

        -- Init vertices
        local vtx = data.vtx
        for i = 0, 1 do
            vtx = set_vtx(vtx, 0, 0, 0, 0, OMM_STAR_GLOW_ALPHA_IN)
            for j = 0, OMM_STAR_GLOW_NUM_POINTS - 1 do
                local a = (j * 0x10000) / OMM_STAR_GLOW_NUM_POINTS
                vtx = set_vtx(vtx, OMM_STAR_GLOW_RADIUS_IN * sins(a), OMM_STAR_GLOW_RADIUS_IN * coss(a), 0, 0, OMM_STAR_GLOW_ALPHA_IN)
            end
            for j = 0, OMM_STAR_GLOW_NUM_POINTS - 1 do
                local a = (j * 0x10000) / OMM_STAR_GLOW_NUM_POINTS
                vtx = set_vtx(vtx, OMM_STAR_GLOW_RADIUS_OUT * sins(a), OMM_STAR_GLOW_RADIUS_OUT * coss(a), 0, 0, OMM_STAR_GLOW_ALPHA_OUT)
            end
        end

        -- Init triangles
        local tri = data.tri
        for i = 1, OMM_STAR_GLOW_NUM_POINTS do
            local i2 = (i % OMM_STAR_GLOW_NUM_POINTS) + 1
            gfx_set_command(tri, "gsSP1Triangle(0, %i, %i, 0)", i, i2)
            tri = gfx_get_next_command(tri)
        end
        for i = 1, OMM_STAR_GLOW_NUM_POINTS do
            local i1 = i + OMM_STAR_GLOW_NUM_POINTS
            local i2 = (i % OMM_STAR_GLOW_NUM_POINTS) + 1
            local i3 = i2 + OMM_STAR_GLOW_NUM_POINTS
            gfx_set_command(tri, "gsSP2Triangles(%i, %i, %i, 0, %i, %i, %i, 0)", i, i1, i2, i2, i1, i3)
            tri = gfx_get_next_command(tri)
        end
        gfx_set_command(tri, "gsSPEndDisplayList()")

        -- Init colors
        data.tu[1] = math_floor(math_random() * 0x8000)
        data.tv[1] = math_floor(math_random() * 0x8000)
        data.timer = 0
    end

    local gfx = data.gfx
    local vtx = data.vtx

    -- Update glow and vertices
    if data.timer <= 0 then
        data.tu[2] = data.tu[1]
        data.tv[2] = data.tv[1]
        data.tu[1] = math_floor(math_random() * 0x8000)
        data.tv[1] = math_floor(math_random() * 0x8000)
        data.timer = OMM_STAR_GLOW_DURATION
    else
        data.timer = data.timer - 1
    end
    local t = data.timer / OMM_STAR_GLOW_DURATION
    for i = 0, 1 do
        local a = i == 1 and t or 1 - t
        for j = 0, OMM_STAR_GLOW_NUM_POINTS do -- inner points
            vtx.tu = data.tu[i + 1]
            vtx.tv = data.tv[i + 1]
            vtx.a = a * OMM_STAR_GLOW_ALPHA_IN
            vtx = vtx_get_next_vertex(vtx)
        end
        for j = 1, OMM_STAR_GLOW_NUM_POINTS do -- outer points
            vtx.tu = data.tu[i + 1]
            vtx.tv = data.tv[i + 1]
            vtx.a = a * OMM_STAR_GLOW_ALPHA_OUT
            vtx = vtx_get_next_vertex(vtx)
        end
    end

    -- Copy star texture
    gfx_copy(gfx_get_command(gfx, 3), sOmmStarTextureGfx, 7)

    -- Update graph node
    cast_graph_node(node.children).displayList = data.gfx
end

---------------
-- Star rays --
---------------

local function omm_geo_star_rays_delete(data)
    if data.gfx then gfx_delete(data.gfx) end
    if data.vtx then vtx_delete(data.vtx) end
    if data.tri then gfx_delete(data.tri) end
end

local OmmGeoStarRaysStructure = {
    gfx = nil,
    vtx = nil,
    tri = nil,
    rays = {},
    unload = omm_geo_star_rays_delete
}
for i = 1, OMM_STAR_NUM_RAYS do
    OmmGeoStarRaysStructure.rays[i] = {
        radius = 0,
        angle = 0,
        delta = 0,
        alpha = 0,
        duration = 0,
        timer = 0,
        tu = 0,
        tv = 0,
    }
end

function omm_geo_star_rays_update(node)
    if not sOmmStarTextureGfx then return end

    local scNode = cast_graph_node(node)
    local o = geo_get_current_object()

    -- Don't display the rays for "fake" stars
    if check_fake_star(o) then
        scNode.selectedCase = 1
        return
    end
    scNode.selectedCase = 0

    local data = geo_get_geo_data(o, "omm_geo_star_rays", OmmGeoStarRaysStructure)

    -- Init geo data
    if data.gfx == nil then
        local oid = tostring(o._pointer)
        local gfx = gfx_get_from_name("omm_star_rays_gfx")
        local len = gfx_get_length(gfx)
        data.gfx = gfx_create("omm_star_rays_gfx_" .. oid, len)
        data.vtx = vtx_create("omm_star_rays_vertices_" .. oid, OMM_STAR_NUM_RAYS * 3)
        data.tri = gfx_create("omm_star_rays_triangles_" .. oid, OMM_STAR_NUM_RAYS + 1)
        gfx_copy(data.gfx, gfx, len)
        gfx_set_command(gfx_get_command(data.gfx, 11), "gsSPVertex(%v, %i, 0)", data.vtx, OMM_STAR_NUM_RAYS * 3)
        gfx_set_command(gfx_get_command(data.gfx, 12), "gsSPDisplayList(%g)", data.tri)
    end

    local gfx = data.gfx
    local vtx = data.vtx
    local tri = data.tri

    -- Update rays, vertices and triangles
    for i = 1, OMM_STAR_NUM_RAYS do
        local ray = data.rays[i]
        if ray.timer <= 0 then
            local offset = (ray.duration == 0) and 1 or 0
            ray.radius = lerp(math_random(), OMM_STAR_RAY_RADIUS_MIN, OMM_STAR_RAY_RADIUS_MAX + 1)
            ray.angle = math_floor(math_random() * 0x10000)
            ray.delta = lerp(math_random(), OMM_STAR_RAY_DELTA_ANGLE_MIN, OMM_STAR_RAY_DELTA_ANGLE_MAX + 1)
            ray.alpha = lerp(math_random(), OMM_STAR_RAY_ALPHA_MIN, OMM_STAR_RAY_ALPHA_MAX + 1)
            ray.duration = lerp(math_random(), OMM_STAR_RAY_DURATION_MIN, OMM_STAR_RAY_DURATION_MAX + 1)
            ray.timer = ray.duration - (offset * (i - 1) * OMM_STAR_RAY_DURATION_MIN / OMM_STAR_NUM_RAYS)
            ray.tu = math_floor(math_random() * 0x8000)
            ray.tv = math_floor(math_random() * 0x8000)
        end
        ray.timer = ray.timer - 1
        if ray.duration ~= 0 then
            local t = invlerp(ray.timer, ray.duration, 0)
            local rad = ray.radius
            local a0 = ray.angle - ray.delta
            local a1 = ray.angle + ray.delta
            local a = ray.alpha * sins(0x8000 * t)
            vtx = set_vtx(vtx,              0,              0, ray.tu, ray.tv, a)
            vtx = set_vtx(vtx, rad * sins(a0), rad * coss(a0), ray.tu, ray.tv, 0)
            vtx = set_vtx(vtx, rad * sins(a1), rad * coss(a1), ray.tu, ray.tv, 0)
            gfx_set_command(tri, "gsSP1Triangle(%i, %i, %i, 0)", 3 * i - 3, 3 * i - 2, 3 * i - 1)
            tri = gfx_get_next_command(tri)
        end
    end
    gfx_set_command(tri, "gsSPEndDisplayList()")

    -- Copy star texture
    gfx_copy(gfx_get_command(gfx, 3), sOmmStarTextureGfx, 7)

    -- Update graph node
    cast_graph_node(node.children).displayList = data.gfx
end
