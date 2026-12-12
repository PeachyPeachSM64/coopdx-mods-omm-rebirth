
---------------------------------
-- THIS FILE IS AUTO-GENERATED --
---- DO NOT EDIT IT MANUALLY ----
---------------------------------

local HOOK_RETURNS_ON_NON_NIL = {
    [HOOK_UPDATE] = false,
    [HOOK_MARIO_UPDATE] = false,
    [HOOK_BEFORE_MARIO_UPDATE] = false,
    [HOOK_ON_SET_MARIO_ACTION] = false,
    [HOOK_BEFORE_PHYS_STEP] = true,
    [HOOK_ALLOW_PVP_ATTACK] = false,
    [HOOK_ON_PVP_ATTACK] = false,
    [HOOK_ON_PLAYER_CONNECTED] = false,
    [HOOK_ON_PLAYER_DISCONNECTED] = false,
    [HOOK_ON_HUD_RENDER] = false,
    [HOOK_ALLOW_INTERACT] = false,
    [HOOK_ON_INTERACT] = false,
    [HOOK_ON_LEVEL_INIT] = false,
    [HOOK_ON_WARP] = false,
    [HOOK_ON_SYNC_VALID] = false,
    [HOOK_ON_OBJECT_UNLOAD] = false,
    [HOOK_ON_SYNC_OBJECT_UNLOAD] = false,
    [HOOK_ON_PAUSE_EXIT] = false,
    [HOOK_GET_STAR_COLLECTION_DIALOG] = true,
    [HOOK_ON_SET_CAMERA_MODE] = false,
    [HOOK_ON_OBJECT_RENDER] = false,
    [HOOK_ON_DEATH] = false,
    [HOOK_ON_PACKET_RECEIVE] = false,
    [HOOK_USE_ACT_SELECT] = true,
    [HOOK_ON_CHANGE_CAMERA_ANGLE] = false,
    [HOOK_ON_SCREEN_TRANSITION] = false,
    [HOOK_ALLOW_HAZARD_SURFACE] = false,
    [HOOK_ON_CHAT_MESSAGE] = false,
    [HOOK_OBJECT_SET_MODEL] = false,
    [HOOK_CHARACTER_SOUND] = true,
    [HOOK_BEFORE_SET_MARIO_ACTION] = false,
    [HOOK_JOINED_GAME] = false,
    [HOOK_ON_OBJECT_ANIM_UPDATE] = false,
    [HOOK_ON_DIALOG] = false,
    [HOOK_ON_EXIT] = false,
    [HOOK_DIALOG_SOUND] = true,
    [HOOK_ON_HUD_RENDER_BEHIND] = false,
    [HOOK_ON_COLLIDE_LEVEL_BOUNDS] = false,
    [HOOK_MIRROR_MARIO_RENDER] = false,
    [HOOK_MARIO_OVERRIDE_PHYS_STEP_DEFACTO_SPEED] = true,
    [HOOK_ON_OBJECT_LOAD] = false,
    [HOOK_ON_PLAY_SOUND] = true,
    [HOOK_ON_SEQ_LOAD] = true,
    [HOOK_ON_ATTACK_OBJECT] = false,
    [HOOK_ON_LANGUAGE_CHANGED] = false,
    [HOOK_ON_MODS_LOADED] = false,
    [HOOK_ON_NAMETAGS_RENDER] = false,
    [HOOK_ON_DJUI_THEME_CHANGED] = false,
    [HOOK_ON_GEO_PROCESS] = false,
    [HOOK_BEFORE_GEO_PROCESS] = false,
    [HOOK_ON_GEO_PROCESS_CHILDREN] = false,
    [HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS] = false,
    [HOOK_ON_INTERACTIONS] = false,
    [HOOK_ALLOW_FORCE_WATER_ACTION] = false,
    [HOOK_BEFORE_WARP] = true,
    [HOOK_ON_INSTANT_WARP] = false,
    [HOOK_MARIO_OVERRIDE_FLOOR_CLASS] = true,
    [HOOK_ON_ADD_SURFACE] = false,
    [HOOK_ON_CLEAR_AREAS] = false,
    [HOOK_ON_PACKET_BYTESTRING_RECEIVE] = false,
    [HOOK_ON_FIND_WALL_COLLISION] = false,
    [HOOK_ON_FIND_CEIL] = false,
    [HOOK_ON_FIND_FLOOR] = false,
    [HOOK_ON_FIND_WATER_LEVEL] = false,
    [HOOK_ON_FIND_POISON_GAS_LEVEL] = false,
    [HOOK_ON_FIND_SURFACE_ON_RAY] = false,
    [HOOK_ON_DYNOS_PACK_TOGGLED] = false,
    [HOOK_BEFORE_PLAY_MODE_UPDATE] = false,
    [HOOK_ON_PLAY_MODE_UPDATE] = false
}

local sOmmHooks = {}

function omm_hook_event(eventType, func_f, priority)
    if not sOmmHooks[eventType] then sOmmHooks[eventType] = {} end
    priority = math.floor(priority or 0) - (#sOmmHooks[eventType] / 256.0) -- preserve insertion order for equal priorities
    table.insert(sOmmHooks[eventType], { priority = priority, func_f = func_f })
    table.sort(sOmmHooks[eventType], function (l, r) return l.priority > r.priority end)
end

function omm_hook_behavior(id, override, init_f, loop_f)
    hook_behavior(id,
        get_object_list_from_behavior(get_behavior_from_id(id)), -- Automatically get the correct object list
        override, init_f, loop_f,
        "bhvOmm" .. get_behavior_name_from_id(id):sub(4) -- Give the behavior a consistent behavior name (for example, bhvGoomba will become bhvOmmGoomba)
    )
end

local function omm_hook_call_events(eventType, ...)
    local hooks = sOmmHooks[eventType]
    if hooks then
        local ret = nil
        for i = 1, #hooks do
            ret = hooks[i].func_f(...)
            if ret ~= nil and HOOK_RETURNS_ON_NON_NIL[eventType] then
                return ret
            end
        end
        return ret
    end
end

-- Register all hook types
hook_event(HOOK_ON_MODS_LOADED, function ()
for eventType = 0, HOOK_MAX - 1 do
    hook_event(eventType, function (...)
        return omm_hook_call_events(eventType, ...)
    end)
end
end)
