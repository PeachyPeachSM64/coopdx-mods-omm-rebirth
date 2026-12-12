-- Local variables for globally defined variables and functions --
local math_max, math_abs, math_sqrt, coss, sins, vec3f_normalize, vec3f_dot, vec3f_mul, vec3f_length, if_then_else =
      math.max, math.abs, math.sqrt, coss, sins, vec3f_normalize, vec3f_dot, vec3f_mul, vec3f_length, if_then_else
------------------------------------------------------------------

local m0 = gMarioStates[0]

--------------
-- Wing cap --
--------------

local function omm_mario_render_wing_cap_gfx(m)
    local lhand = mario_get_hand_pos(m, true)
    local rhand = mario_get_hand_pos(m, false)
    spawn_non_sync_object(id_bhvSparkle, E_MODEL_SPARKLES_ANIMATION, lhand.x, lhand.y - 20, lhand.z, nil)
    spawn_non_sync_object(id_bhvSparkle, E_MODEL_SPARKLES_ANIMATION, rhand.x, rhand.y - 20, rhand.z, nil)
end

local function omm_mario_update_wing_cap(m)
    if is_player_active(m) and not gOmmDisableFeatures.powerupsGfx and omm_data_get_setting_powerups(m) == OMM_SETTING_POWER_UPS_IMPROVED and (m.flags & MARIO_WING_CAP) ~= 0 and m.action == ACT_OMM_FLYING and m.actionState >= 1 then
        omm_api_call_hook("omm_hook_on_render_improved_wing_cap_gfx", omm_mario_render_wing_cap_gfx, m)
    end
end

omm_hook_event(HOOK_MARIO_UPDATE, omm_mario_update_wing_cap)

---------------
-- Metal cap --
---------------

local function omm_mario_push_away_object(m, obj)
    local dm = obj.hitboxRadius + m.marioObj.hitboxRadius
    local dx = obj.oPosX - m.pos.x
    local dz = obj.oPosZ - m.pos.z
    local dv = math_sqrt(dx^2 + dz^2)
    if dv > 0 and dv < dm then
        obj.oPosX = obj.oPosX + (dx * dm) / dv
        obj.oPosZ = obj.oPosZ + (dz * dm) / dv
    end
    return false
end

local function omm_mario_destroy_or_push_away_object(m, obj)
    if obj_destroy(obj) then return false end
    return omm_mario_push_away_object(m, obj)
end

local function omm_mario_check_metal_cap_interactions(m, obj, type)
    if m.playerIndex == 0 and omm_data_get_setting_powerups(m) == OMM_SETTING_POWER_UPS_IMPROVED and (m.flags & MARIO_METAL_CAP) ~= 0 then
        if type == INTERACT_GRABBABLE and (obj.oInteractionSubtype & INT_SUBTYPE_GRABS_MARIO) ~= 0 then return omm_mario_push_away_object(m0, obj) end
        if type == INTERACT_DAMAGE then return omm_mario_destroy_or_push_away_object(m0, obj) end
        if type == INTERACT_SPINY_WALKING then return omm_mario_destroy_or_push_away_object(m0, obj) end
        if type == INTERACT_MR_BLIZZARD then return omm_mario_destroy_or_push_away_object(m0, obj) end
        if type == INTERACT_CLAM_OR_BUBBA then return omm_mario_push_away_object(m0, obj) end
        if type == INTERACT_STRONG_WIND then return false end
        if type == INTERACT_FLAME then return false end
        if type == INTERACT_TORNADO then return false end
        if type == INTERACT_WHIRLPOOL then return false end
        if type == INTERACT_SHOCK then return false end
    end
end

local function omm_mario_render_metal_cap_gfx(m)
    m.particleFlags = m.particleFlags | PARTICLE_SPARKLES
end

local function omm_mario_update_metal_cap(m)
    if omm_data_get_setting_powerups(m) == OMM_SETTING_POWER_UPS_IMPROVED and (m.flags & MARIO_METAL_CAP) ~= 0 then
        if not gOmmDisableFeatures.powerupsGfx then
            omm_api_call_hook("omm_hook_on_render_improved_metal_cap_gfx", omm_mario_render_metal_cap_gfx, m)
        end

        -- Cannot die, unless already dead
        m.hurtCounter = 0
        if m.health > 0xFF then
            m.health = math_max(m.health, 0x180)
        end

        -- Prevent from sinking into quicksands, but can't protect against instant quicksands
        if m.action ~= ACT_QUICKSAND_DEATH and m.action ~= ACT_OMM_DEATH_QUICKSAND then
            m.quicksandDepth = 0
        end

        -- Destroy objects that try to turn Mario into a pancake
        local marioObj = m.marioObj
        if m.action == ACT_SQUISHED and marioObj.header.gfx.scale.y < 0.1 and
            m.ceil ~= nil and m.ceil.object ~= nil and m.ceil.object.activeFlags ~= 0 then
            obj_destroy(m.ceil.object)
            obj_scale(marioObj, 1)
            m.squishTimer = 0
            m.input = m.input & ~INPUT_SQUISHED
            omm_mario_set_action(m, ACT_IDLE, 0, 0)
        end

        -- Destroy objects Mario is ground-pounding on
        if omm_mario_is_ground_pound_landing(m) and m.floor ~= nil and m.floor.object ~= nil and m.floor.object.activeFlags ~= 0 then
            if obj_destroy(m.floor.object) then
                if m.action == ACT_GROUND_POUND_LAND or m.action == ACT_OMM_SPIN_POUND_LAND then omm_mario_set_action(m, ACT_FREEFALL, 0, 0) end
                if m.action == ACT_OMM_METAL_WATER_GROUND_POUND_LAND then omm_mario_set_action(m, ACT_OMM_METAL_WATER_FREEFALL, 0, 0) end
            end
        end
    end
end

omm_hook_event(HOOK_ALLOW_INTERACT, omm_mario_check_metal_cap_interactions)
omm_hook_event(HOOK_MARIO_UPDATE, omm_mario_update_metal_cap)

----------------
-- Vanish cap --
----------------

local function omm_bhv_vanish_mist_init(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.header.gfx.node.flags = o.header.gfx.node.flags | GRAPH_RENDER_BILLBOARD
end

local function omm_bhv_vanish_mist_loop(o)
    local t = 1 - (o.oTimer / 15)
    obj_scale(o, 2 * t)
    o.oOpacity = 160 * t
    if o.oTimer >= 15 then obj_mark_for_deletion(o) end
end

hook_behavior(nil, OBJ_LIST_UNIMPORTANT, false, omm_bhv_vanish_mist_init, omm_bhv_vanish_mist_loop, "bhvOmmVanishMist")

local function omm_mario_check_vanish_cap_step()
    local submerged = (m0.action & ACT_GROUP_MASK) == ACT_GROUP_SUBMERGED
    local xOffset = if_then_else(submerged, 120, 60) * sins(m0.faceAngle.y)
    local yOffset = if_then_else(submerged,  10, 60)
    local zOffset = if_then_else(submerged, 120, 60) * coss(m0.faceAngle.y)
    local maxDist = 5 * math_max(m0.controller.stickMag / 2, math_abs(m0.forwardVel))

    -- If Mario is about to collide with a wall, try to teleport him to the other side
    if maxDist > 50 then

        -- Find wall in front of Mario (exclude Vanish cap walls)
        local wall = collision_find_surface_on_ray(m0.pos.x + xOffset, m0.pos.y + yOffset, m0.pos.z + zOffset, m0.vel.x, m0.vel.y, m0.vel.z)
        if wall.surface ~= nil and wall.surface.type ~= SURFACE_VANISH_CAP_WALLS and math_abs(wall.surface.normal.y) < 0.01 then
            local dir = { x = wall.surface.normal.x, y = 0, z = wall.surface.normal.z }
            vec3f_normalize(dir)
            vec3f_mul(dir, maxDist)

            -- Find wall from the other side (exclude Vanish cap walls)
            local pos = { x = wall.hitPos.x - dir.x, y = wall.hitPos.y - dir.y, z = wall.hitPos.z - dir.z }
            local wall2 = collision_find_surface_on_ray(pos.x, pos.y, pos.z, dir.x, dir.y, dir.z)
            if wall2.surface ~= nil and wall2.surface.type ~= SURFACE_VANISH_CAP_WALLS and math_abs(wall2.surface.normal.y) < 0.01 then
                vec3f_normalize(dir)

                -- Don't teleport if the two walls are the same
                local dot = vec3f_dot(dir, wall2.surface.normal)
                if dot < 0.9 then
                    local push = { x = wall2.surface.normal.x, y = 0, z = wall2.surface.normal.z }
                    vec3f_normalize(push)
                    vec3f_mul(push, if_then_else(submerged, 110, 50))
                    m0.pos.x = wall2.hitPos.x + push.x
                    m0.pos.y = wall2.hitPos.y - yOffset
                    m0.pos.z = wall2.hitPos.z + push.z
                    play_sound(SOUND_ACTION_TELEPORT, m0.marioObj.header.gfx.cameraToObject)
                    m0.wall = nil
                end
            end
        end
    end
end

local function omm_mario_render_vanish_cap_gfx(m)
    local v = vec3f_length(m.vel)
    if v > 1 then
        local dt = math.floor(math.max(1, 50 / v))
        if m.marioObj.oTimer % dt == 0 then
            spawn_non_sync_object(bhvOmmVanishMist, E_MODEL_MIST, m.pos.x, m.pos.y + 80, m.pos.z, nil)
        end
    end
end

local function omm_mario_update_vanish_cap(m)
    if omm_data_get_setting_powerups(m) == OMM_SETTING_POWER_UPS_IMPROVED and (m.flags & MARIO_VANISH_CAP) ~= 0 then
        if m.playerIndex == 0 then
            omm_mario_check_vanish_cap_step()
        end
        if not gOmmDisableFeatures.powerupsGfx then
            omm_api_call_hook("omm_hook_on_render_improved_vanish_cap_gfx", omm_mario_render_vanish_cap_gfx, m)
        end
    end
end

omm_hook_event(HOOK_BEFORE_MARIO_UPDATE, omm_mario_update_vanish_cap)

----------------------------
-- Improved cap durations --
----------------------------

omm_hook_event(HOOK_ALLOW_INTERACT, function (m, _, interactType)
    if interactType == INTERACT_CAP then
        if omm_data_get_setting_powerups(m) == OMM_SETTING_POWER_UPS_IMPROVED then
            omm_set_level_values({
                wingCapDuration   = 1800, -- 60 seconds
                metalCapDuration  =  900, -- 30 seconds
                vanishCapDuration = 1200, -- 40 seconds
            })
        else
            omm_unset_level_values({
                "wingCapDuration",
                "metalCapDuration",
                "vanishCapDuration",
            })
        end
    end
end)
