-- Local variables for globally defined variables and functions --
local omm_data_get_setting_anims = omm_data_get_setting_anims
------------------------------------------------------------------

local sOmmHookRenderIds = {
    [CT_MARIO] = {
        OMM_HOOK_RENDER_MARIO,
        OMM_HOOK_RENDER_MARIOS_CAP,
        OMM_HOOK_RENDER_MARIOS_WING_CAP,
        OMM_HOOK_RENDER_MARIOS_METAL_CAP,
        OMM_HOOK_RENDER_MARIOS_WINGED_METAL_CAP,
    },
    [CT_LUIGI] = {
        OMM_HOOK_RENDER_LUIGI,
        OMM_HOOK_RENDER_LUIGIS_CAP,
        OMM_HOOK_RENDER_LUIGIS_WING_CAP,
        OMM_HOOK_RENDER_LUIGIS_METAL_CAP,
        OMM_HOOK_RENDER_LUIGIS_WINGED_METAL_CAP,
    },
    [CT_TOAD] = {
        OMM_HOOK_RENDER_TOAD,
        OMM_HOOK_RENDER_TOADS_CAP,
        OMM_HOOK_RENDER_TOADS_WING_CAP,
        OMM_HOOK_RENDER_TOADS_METAL_CAP,
        OMM_HOOK_RENDER_TOADS_WING_CAP,
    },
    [CT_WALUIGI] = {
        OMM_HOOK_RENDER_WALUIGI,
        OMM_HOOK_RENDER_WALUIGIS_CAP,
        OMM_HOOK_RENDER_WALUIGIS_WING_CAP,
        OMM_HOOK_RENDER_WALUIGIS_METAL_CAP,
        OMM_HOOK_RENDER_WALUIGIS_WINGED_METAL_CAP,
    },
    [CT_WARIO] = {
        OMM_HOOK_RENDER_WARIO,
        OMM_HOOK_RENDER_WARIOS_CAP,
        OMM_HOOK_RENDER_WARIOS_WING_CAP,
        OMM_HOOK_RENDER_WARIOS_METAL_CAP,
        OMM_HOOK_RENDER_WARIOS_WINGED_METAL_CAP,
    },
}

function omm_model_get_hook_render_id(playerIndex, charType, objType)
    local settingAnims = omm_data_get_setting_anims({ playerIndex = playerIndex })
    if settingAnims == OMM_SETTING_ANIMS_ON then
        return sOmmHookRenderIds[charType][objType] | OMM_HOOK_RENDER_ANIMATIONS
    end
    return sOmmHookRenderIds[charType][objType]
end
