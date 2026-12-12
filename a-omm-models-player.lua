-- Local variables for globally defined variables and functions --
local obj_set_model_extended = obj_set_model_extended
------------------------------------------------------------------

local sOmmModels = {
    [OMM_HOOK_RENDER_MARIOS_CAP]                = E_MODEL_MARIOS_CAP,
    [OMM_HOOK_RENDER_MARIOS_WING_CAP]           = E_MODEL_MARIOS_WING_CAP,
    [OMM_HOOK_RENDER_MARIOS_METAL_CAP]          = E_MODEL_MARIOS_METAL_CAP,
    [OMM_HOOK_RENDER_MARIOS_WINGED_METAL_CAP]   = E_MODEL_MARIOS_WINGED_METAL_CAP,
    [OMM_HOOK_RENDER_LUIGIS_CAP]                = E_MODEL_LUIGIS_CAP,
    [OMM_HOOK_RENDER_LUIGIS_WING_CAP]           = E_MODEL_LUIGIS_WING_CAP,
    [OMM_HOOK_RENDER_LUIGIS_METAL_CAP]          = E_MODEL_LUIGIS_METAL_CAP,
    [OMM_HOOK_RENDER_LUIGIS_WINGED_METAL_CAP]   = E_MODEL_LUIGIS_WINGED_METAL_CAP,
    [OMM_HOOK_RENDER_TOADS_CAP]                 = E_MODEL_TOADS_CAP,
    [OMM_HOOK_RENDER_TOADS_WING_CAP]            = E_MODEL_TOADS_WING_CAP,
    [OMM_HOOK_RENDER_TOADS_METAL_CAP]           = E_MODEL_TOADS_METAL_CAP,
    [OMM_HOOK_RENDER_WALUIGIS_CAP]              = E_MODEL_WALUIGIS_CAP,
    [OMM_HOOK_RENDER_WALUIGIS_WING_CAP]         = E_MODEL_WALUIGIS_WING_CAP,
    [OMM_HOOK_RENDER_WALUIGIS_METAL_CAP]        = E_MODEL_WALUIGIS_METAL_CAP,
    [OMM_HOOK_RENDER_WALUIGIS_WINGED_METAL_CAP] = E_MODEL_WALUIGIS_WINGED_METAL_CAP,
    [OMM_HOOK_RENDER_WARIOS_CAP]                = E_MODEL_WARIOS_CAP,
    [OMM_HOOK_RENDER_WARIOS_WING_CAP]           = E_MODEL_WARIOS_WING_CAP,
    [OMM_HOOK_RENDER_WARIOS_METAL_CAP]          = E_MODEL_WARIOS_METAL_CAP,
    [OMM_HOOK_RENDER_WARIOS_WINGED_METAL_CAP]   = E_MODEL_WARIOS_WINGED_METAL_CAP,
}

local sOmmAnimations = {
    [MARIO_ANIM_OMM_CAPPY_VAULT]        = "anim_mario_omm_cappy_vault",
    [MARIO_ANIM_OMM_CAPPY_UP_THROW]     = "anim_mario_omm_cappy_up_throw",
    [MARIO_ANIM_OMM_CAPPY_DOWN_THROW]   = "anim_mario_omm_cappy_down_throw",
    [MARIO_ANIM_OMM_CAPPY_SPIN_THROW]   = "anim_mario_omm_cappy_spin_throw",
    [MARIO_ANIM_OMM_CAPPY_THROW]        = "anim_mario_omm_cappy_throw",
    [MARIO_ANIM_OMM_CAPPY_RAINBOW_SPIN] = "anim_mario_omm_cappy_rainbow_spin",
    [MARIO_ANIM_OMM_DROWN]              = "anim_mario_omm_drown",
    [MARIO_ANIM_OMM_DEATH]              = "anim_mario_omm_death",
    [MARIO_ANIM_OMM_FREEZE]             = "anim_mario_omm_freeze",
    [MARIO_ANIM_OMM_STARDANCE]          = "anim_mario_omm_star_dance",
}

local bhvMario = get_behavior_from_id(id_bhvMario)
local function omm_models_update(obj)

    -- Models
    local modelId = sOmmModels[obj.hookRender & OMM_HOOK_RENDER_MODEL_ID]
    if modelId ~= nil then
        obj_set_model_extended(obj, modelId)
    end

    -- Mario only
    if obj.behavior == bhvMario then
        local playerIndex = obj.oBehParams - 1
        local g = omm_data_get_mario({ playerIndex = playerIndex })
        local gfx = obj.header.gfx

        -- Apply gfx offset
        if g.gfxOffset.active then
            gfx.pos.x = gfx.pos.x + g.gfxOffset.x
            gfx.pos.y = gfx.pos.y + g.gfxOffset.y
            gfx.pos.z = gfx.pos.z + g.gfxOffset.z
            g.gfxOffset.active = false
        end

        -- Animations
        if (obj.hookRender & OMM_HOOK_RENDER_ANIMATIONS) ~= 0 then
            local animInfo = gfx.animInfo
            local animID = animInfo.animID
            local anim = sOmmAnimations[animID]
            if anim ~= nil then
                if anim ~= smlua_anim_util_get_current_animation_name(obj) then

                    -- Due to a bug in DynOS_Anim_Swap, if the last loaded animation has a DynOS custom replacement,
                    -- it will be swapped regardless if Mario's current animation is this one or not (for example,
                    -- if the current animation is being replaced by smlua_anim_util_set_animation)
                    -- To make sure it won't be swapped, let's load the A pose animation first (seriously, if a DynOS
                    -- model ever replaces this particular animation, it needs to be deleted immediately)
                    set_mario_animation(gMarioStates[playerIndex], MARIO_ANIM_A_POSE)
                    animInfo.animID = animID
                    animInfo.animFrame = 0
                    animInfo.animFrameAccelAssist = 0
                end
                smlua_anim_util_set_animation(obj, anim)
            end
        end

        -- Spawn sparkles
        omm_player_should_spawn_sparkles(playerIndex, gfx.pos)
    end
end

omm_hook_event(HOOK_ON_OBJECT_RENDER, omm_models_update)
