-- Local variables for globally defined variables and functions --
local spawn_non_sync_object = spawn_non_sync_object
------------------------------------------------------------------

local MIRROR_X = 4331.53 -- This is hardcoded in coop

local sParticleTypes = {
    { particleFlag = PARTICLE_DUST,                 activeParticleFlag = ACTIVE_PARTICLE_DUST,                 model = E_MODEL_MIST,                 behavior = id_bhvMistParticleSpawner     },
    { particleFlag = PARTICLE_VERTICAL_STAR,        activeParticleFlag = ACTIVE_PARTICLE_V_STAR,               model = E_MODEL_NONE,                 behavior = id_bhvVertStarParticleSpawner },
    { particleFlag = PARTICLE_HORIZONTAL_STAR,      activeParticleFlag = ACTIVE_PARTICLE_H_STAR,               model = E_MODEL_NONE,                 behavior = id_bhvHorStarParticleSpawner  },
    { particleFlag = PARTICLE_SPARKLES,             activeParticleFlag = ACTIVE_PARTICLE_SPARKLES,             model = E_MODEL_SPARKLES,             behavior = id_bhvSparkleParticleSpawner  },
    { particleFlag = PARTICLE_BUBBLE,               activeParticleFlag = ACTIVE_PARTICLE_BUBBLE,               model = E_MODEL_BUBBLE,               behavior = id_bhvBubbleParticleSpawner   },
    { particleFlag = PARTICLE_WATER_SPLASH,         activeParticleFlag = ACTIVE_PARTICLE_WATER_SPLASH,         model = E_MODEL_WATER_SPLASH,         behavior = id_bhvWaterSplash             },
    { particleFlag = PARTICLE_IDLE_WATER_WAVE,      activeParticleFlag = ACTIVE_PARTICLE_IDLE_WATER_WAVE,      model = E_MODEL_IDLE_WATER_WAVE,      behavior = id_bhvIdleWaterWave           },
    { particleFlag = PARTICLE_PLUNGE_BUBBLE,        activeParticleFlag = ACTIVE_PARTICLE_PLUNGE_BUBBLE,        model = E_MODEL_WHITE_PARTICLE_SMALL, behavior = id_bhvPlungeBubble            },
    { particleFlag = PARTICLE_WAVE_TRAIL,           activeParticleFlag = ACTIVE_PARTICLE_WAVE_TRAIL,           model = E_MODEL_WAVE_TRAIL,           behavior = id_bhvWaveTrail               },
    { particleFlag = PARTICLE_FIRE,                 activeParticleFlag = ACTIVE_PARTICLE_FIRE,                 model = E_MODEL_RED_FLAME,            behavior = id_bhvFireParticleSpawner     },
    { particleFlag = PARTICLE_SHALLOW_WATER_WAVE,   activeParticleFlag = ACTIVE_PARTICLE_SHALLOW_WATER_WAVE,   model = E_MODEL_NONE,                 behavior = id_bhvShallowWaterWave        },
    { particleFlag = PARTICLE_SHALLOW_WATER_SPLASH, activeParticleFlag = ACTIVE_PARTICLE_SHALLOW_WATER_SPLASH, model = E_MODEL_NONE,                 behavior = id_bhvShallowWaterSplash      },
    { particleFlag = PARTICLE_LEAF,                 activeParticleFlag = ACTIVE_PARTICLE_LEAF,                 model = E_MODEL_NONE,                 behavior = id_bhvLeafParticleSpawner     },
    { particleFlag = PARTICLE_SNOW,                 activeParticleFlag = ACTIVE_PARTICLE_SNOW,                 model = E_MODEL_NONE,                 behavior = id_bhvSnowParticleSpawner     },
    { particleFlag = PARTICLE_BREATH,               activeParticleFlag = ACTIVE_PARTICLE_BREATH,               model = E_MODEL_NONE,                 behavior = id_bhvBreathParticleSpawner   },
    { particleFlag = PARTICLE_DIRT,                 activeParticleFlag = ACTIVE_PARTICLE_DIRT,                 model = E_MODEL_NONE,                 behavior = id_bhvDirtParticleSpawner     },
    { particleFlag = PARTICLE_MIST_CIRCLE,          activeParticleFlag = ACTIVE_PARTICLE_MIST_CIRCLE,          model = E_MODEL_NONE,                 behavior = id_bhvMistCircParticleSpawner },
    { particleFlag = PARTICLE_TRIANGLE,             activeParticleFlag = ACTIVE_PARTICLE_TRIANGLE,             model = E_MODEL_NONE,                 behavior = id_bhvTriangleParticleSpawner },
}

local function bhv_omm_mirror_cappy_init(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.header.gfx.node.flags = o.header.gfx.node.flags | GRAPH_RENDER_INVISIBLE
end

local function bhv_omm_mirror_cappy_loop(o)
    local m = gMarioStates[o.oAction]
    local cappy = omm_cappy_get_object(m)
    if cappy and cappy.oAction ~= 0 then
        o.oPosX = (MIRROR_X - cappy.oPosX) + MIRROR_X
        o.oPosY = cappy.oPosY
        o.oPosZ = cappy.oPosZ
        omm_cappy_update_gfx(m, o, cappy.oSubAction == 1 and cappy.oTimer >= 0)
    end
end

local id_bhvOmmMirrorCappy = hook_behavior(nil, OBJ_LIST_SPAWNER, true, bhv_omm_mirror_cappy_init, bhv_omm_mirror_cappy_loop, "bhvOmmMirrorCappy")

local function on_mirror_mario_render(mirrorMario, playerIndex)
    local np = gNetworkPlayers[playerIndex]
    if np.connected then
        local m = gMarioStates[playerIndex]
        local g = omm_data_get_mario(m)
        local gfx = m.marioObj.header.gfx
        local mirrorMarioObjPos = mirrorMario.pos

        -- Fix position
        mirrorMarioObjPos.x = (MIRROR_X - gfx.pos.x) + MIRROR_X
        mirrorMarioObjPos.y = gfx.pos.y
        mirrorMarioObjPos.z = gfx.pos.z

        -- Fix shadow position
        mirrorMario.disableAutomaticShadowPos = gfx.disableAutomaticShadowPos
        vec3f_copy(mirrorMario.shadowPos, mirrorMarioObjPos)

        -- Apply gfx offset
        if g.gfxOffset.active then
            mirrorMarioObjPos.x = mirrorMarioObjPos.x - g.gfxOffset.x
            mirrorMarioObjPos.y = mirrorMarioObjPos.y + g.gfxOffset.y
            mirrorMarioObjPos.z = mirrorMarioObjPos.z + g.gfxOffset.z
        end

        -- Spawn sparkles
        omm_player_should_spawn_sparkles(playerIndex, mirrorMarioObjPos)

        -- Spawn particles
        for _, particle in pairs(sParticleTypes) do
            if (m.particleFlags & particle.particleFlag) ~= 0 then
                spawn_non_sync_object(particle.behavior, particle.model, (MIRROR_X - m.marioObj.oPosX) + MIRROR_X, m.marioObj.oPosY, m.marioObj.oPosZ, nil)
            end
        end

        -- Mirror cappy
        local mirrorCappy = obj_get_first_with_behavior_id_and_field_s32(id_bhvOmmMirrorCappy, oAction_index, playerIndex)
        if not mirrorCappy then
            mirrorCappy = spawn_non_sync_object(id_bhvOmmMirrorCappy, E_MODEL_NONE, 0, 0, 0, nil)
            if mirrorCappy then
                mirrorCappy.oAction = playerIndex
                mirrorCappy.globalPlayerIndex = network_global_index_from_local(playerIndex)
            end
        end
    end
end

omm_hook_event(HOOK_MIRROR_MARIO_RENDER, on_mirror_mario_render)
