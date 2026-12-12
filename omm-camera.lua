-- Local variables for globally defined variables and functions --
local math_min, math_max, math_floor, math_abs, math_sqrt, coss, sins, atan2s, vec3f_copy, vec3f_normalize, vec3f_rotate_zxy, b2n, if_then_else, clamp, relerp, s16 =
      math.min, math.max, math.floor, math.abs, math.sqrt, coss, sins, atan2s, vec3f_copy, vec3f_normalize, vec3f_rotate_zxy, b2n, if_then_else, clamp, relerp, s16
local omm_data_get_setting_camera, approach_s32, vec3f_dist, vec3f_set_dist_and_angle, collision_find_surface_on_ray, camera_config_is_free_cam_enabled, is_game_paused =
      omm_data_get_setting_camera, approach_s32, vec3f_dist, vec3f_set_dist_and_angle, collision_find_surface_on_ray, camera_config_is_free_cam_enabled, is_game_paused
------------------------------------------------------------------

local m0 = gMarioStates[0]
local np0 = gNetworkPlayers[0]
local ls = gLakituState
local m0PosForSound = m0.marioObj.header.gfx.cameraToObject

local sOverrideCameraModes = {
    [CAMERA_MODE_BEHIND_MARIO]      = true,
    [CAMERA_MODE_WATER_SURFACE]     = true,
    [CAMERA_MODE_RADIAL]            = true,
    [CAMERA_MODE_OUTWARD_RADIAL]    = true,
    [CAMERA_MODE_CLOSE]             = true,
    [CAMERA_MODE_SLIDE_HOOT]        = true,
    [CAMERA_MODE_PARALLEL_TRACKING] = true,
    [CAMERA_MODE_FIXED]             = true,
    [CAMERA_MODE_FREE_ROAM]         = true,
    [CAMERA_MODE_SPIRAL_STAIRS]     = true,
    [CAMERA_MODE_ROM_HACK]          = true,
    [CAMERA_MODE_8_DIRECTIONS]      = true,
    [CAMERA_MODE_BOSS_FIGHT]        = true,
}

local sOmmCameraDistances = {
    [OMM_CAMERA_DIST_MODE_LOWEST]   = 400,
    [OMM_CAMERA_DIST_MODE_LOW]      = 800,
    [OMM_CAMERA_DIST_MODE_MEDIUM]   = 1200,
    [OMM_CAMERA_DIST_MODE_HIGH]     = 1600,
    [OMM_CAMERA_DIST_MODE_HIGHER]   = 2000,
    [OMM_CAMERA_DIST_MODE_HIGHEST]  = 3000,
}

local sOmmCameraMode        = OMM_CAMERA_MODE_8_DIR
local sOmmCameraFpMode      = 0
local sOmmCameraFpEnabled   = true
local sOmmCameraFpTimer     = 0
local sOmmCameraPitch       = 0x0C00
local sOmmCameraPitchFp     = 0x0000
local sOmmCameraPitchTarget = 0x0C00
local sOmmCameraYaw         = 0x0000
local sOmmCameraYawTarget   = 0x0000
local sOmmCameraDistMode    = OMM_CAMERA_DIST_MODE_MEDIUM
local sOmmCameraDistance    = 0
local sOmmCameraPos         = { x = 0, y = 0, z = 0 }
local sOmmCameraFocus       = { x = 0, y = 0, z = 0 }

if not camera_set_checking_surfaces then
    camera_set_checking_surfaces = function (...) end
end

-------------
-- Presets --
-------------

local sOmmCameraInitPresets = {}

function omm_clear_camera_init_presets()
    sOmmCameraInitPresets = {}
end

function omm_register_camera_init_preset(levelNum, areaIndex, pitch, yaw, distMode)
    if sOmmCameraInitPresets[levelNum] == nil then sOmmCameraInitPresets[levelNum] = {} end
    sOmmCameraInitPresets[levelNum][areaIndex] = { pitch = pitch, yaw = yaw, distMode = distMode }
end

------------------
-- No-col boxes --
------------------

local sOmmCameraNoCollisionBoxes = {}

function omm_clear_camera_no_collision_boxes()
    sOmmCameraNoCollisionBoxes = {}
end

function omm_register_camera_no_collision_box(levelNum, areaIndex, xMin, xMax, yMin, yMax, zMin, zMax)
    if sOmmCameraNoCollisionBoxes[levelNum] == nil then sOmmCameraNoCollisionBoxes[levelNum] = {} end
    if sOmmCameraNoCollisionBoxes[levelNum][areaIndex] == nil then sOmmCameraNoCollisionBoxes[levelNum][areaIndex] = {} end
    sOmmCameraNoCollisionBoxes[levelNum][areaIndex][#sOmmCameraNoCollisionBoxes[levelNum][areaIndex] + 1] = { xMin = xMin, xMax = xMax, yMin = yMin, yMax = yMax, zMin = zMin, zMax = zMax }
end

-----------
-- Utils --
-----------

local function omm_camera_is_enabled()
    return omm_data_get_setting_camera(m0) == OMM_SETTING_CAMERA_ON
end

---@api omm_camera_is_available
---@section Camera
---@return boolean isAvailable Returns `true` if the OMM camera is available.
---
---Returns `true` if the OMM camera is available, `false` otherwise.
function omm_camera_is_available()
    return omm_camera_is_enabled() and not camera_config_is_free_cam_enabled() and ls.mode == CAMERA_MODE_NONE and m0.area.camera
end

local function omm_camera_get_delta_angle()
    if sOmmCameraMode == OMM_CAMERA_MODE_INFINITE then
        return 0x400
    end
    return 0x2000 / sOmmCameraMode
end

local function approach(value, target, inc)
    return target - approach_s32(s16(target - value), 0, inc, inc)
end

local function get_nearest_dir_angle(value)
    local va = value + 0x10000
    local da = omm_camera_get_delta_angle()
    local a0 = math_floor((va / da) + 0) * da
    local a1 = math_floor((va / da) + 1) * da
    local d0 = math_abs(va - a0)
    local d1 = math_abs(va - a1)
    if d0 == math_min(d0, d1) then return s16(a0) end
    return s16(a1)
end

---@api omm_camera_get_intended_yaw
---@section Camera
---@param m MarioState Mario state.
---@return integer intendedYaw Intended yaw.
---
---Returns the `intendedYaw` of MarioState `m`, accounting for the OMM camera.
function omm_camera_get_intended_yaw(m)
    if m.playerIndex == 0 and omm_camera_is_available() and m0.area.camera.cutscene == 0 then
        m0.area.camera.yaw = sOmmCameraYaw
        if m0.intendedMag <= 0 then return m0.faceAngle.y end
        return atan2s(-m0.controller.stickY, m0.controller.stickX) + sOmmCameraYaw
    end
    return m.intendedYaw
end

---@api omm_camera_get_mode
---@section Camera
---@return integer cameraMode OMM camera mode.
---
---Returns the current `cameraMode` of the OMM camera. One of:
---- `OMM_CAMERA_MODE_8_DIR`
---- `OMM_CAMERA_MODE_16_DIR`
---- `OMM_CAMERA_MODE_INFINITE`
function omm_camera_get_mode()
    return sOmmCameraMode
end

---@api omm_camera_get_relative_dist_mode
---@section Camera
---@return integer relativeCameraDistMode OMM camera relative dist mode.
---
---Returns the current `relativeCameraDistMode` of the OMM camera. Value ranges from `-2` to `+3`.
function omm_camera_get_relative_dist_mode()
    return sOmmCameraDistMode - OMM_CAMERA_DIST_MODE_MEDIUM
end

----------
-- Init --
----------

---@api omm_camera_init
---@section Camera
---
---Initialize the OMM camera.
function omm_camera_init()
    sOmmCameraPitch = 0x0C00
    sOmmCameraYaw = m0.faceAngle.y + 0x8000
    sOmmCameraDistMode = OMM_CAMERA_DIST_MODE_MEDIUM
    local levelCameraInitPreset = sOmmCameraInitPresets[np0.currLevelNum]
    if levelCameraInitPreset ~= nil then
        local cameraInitPreset = levelCameraInitPreset[np0.currAreaIndex]
        if cameraInitPreset ~= nil then
            sOmmCameraPitch = cameraInitPreset.pitch
            sOmmCameraYaw = cameraInitPreset.yaw
            sOmmCameraDistMode = cameraInitPreset.distMode
        end
    end
    sOmmCameraPitchTarget = sOmmCameraPitch
    sOmmCameraYawTarget = sOmmCameraYaw
    sOmmCameraDistance = sOmmCameraDistances[sOmmCameraDistMode]
    sOmmCameraFpMode = 0
    sOmmCameraPitchFp = 0
    sOmmCameraFpEnabled = true
    sOmmCameraFpTimer = 0
    camera_set_use_course_specific_settings(0)
end

---------------
-- Collision --
---------------

local function omm_camera_check_point_in_no_col_box(pos)
    local levelNoColBoxes = sOmmCameraNoCollisionBoxes[np0.currLevelNum]
    if levelNoColBoxes ~= nil then
        local noColBoxes = levelNoColBoxes[np0.currAreaIndex]
        if noColBoxes ~= nil then
            for i = 1, #noColBoxes do
                local noColBox = noColBoxes[i]
                if (noColBox.xMin < pos.x and pos.x < noColBox.xMax) and
                   (noColBox.yMin < pos.y and pos.y < noColBox.yMax) and
                   (noColBox.zMin < pos.z and pos.z < noColBox.zMax) then
                    return true
                end
            end
        end
    end
    return false
end

local function omm_camera_find_collisions_on_ray(origx, origy, origz, dirx, diry, dirz)
    local hits = { count = 0, hits = {} }
    local dv0 = math_sqrt(dirx^2 + diry^2 + dirz^2)
    local dv = dv0
    local ox, oy, oz = origx, origy, origz
    local dx, dy, dz = dirx, diry, dirz
    local nx, ny, nz = dx / dv, dy / dv, dz / dv
    while dv > 0 do
        local rii = collision_find_surface_on_ray(ox, oy, oz, dx, dy, dz)
        local surf = rii.surface
        if surf then
            local hitPos = rii.hitPos
            local hx, hy, hz = hitPos.x, hitPos.y, hitPos.z
            local hv0 = math_sqrt((hx - origx)^2 + (hy - origy)^2 + (hz - origz)^2)
            local hv = math_sqrt((hx - ox)^2 + (hy - oy)^2 + (hz - oz)^2)
            if nx * surf.normal.x + ny * surf.normal.y + nz * surf.normal.z <= 0 then
                hits.count = hits.count + 1
                hits.hits[hits.count] = {
                    pos = { x = hx, y = hy, z = hz },
                    normal = { x = surf.normal.x, y = surf.normal.y, z = surf.normal.z },
                    dist = hv0,
                    ratio = hv0 / dv0,
                }
            end
            ox = hx + nx
            oy = hy + ny
            oz = hz + nz
            dv = dv - hv - 1
            dx = nx * dv
            dy = ny * dv
            dz = nz * dv
        else break end
    end
    return hits
end

local function omm_camera_check_hit(hit, hits)
    if hits.count ~= -1 then
        for i = 1, hits.count do
            if hits.hits[i].ratio - hit.ratio < 0.15 then
                return true
            end
        end
        return false
    end
    return true
end

local function omm_camera_check_perp_hit(orig, focus)
    return omm_camera_find_collisions_on_ray(focus.x, focus.y, focus.z, orig.x - focus.x, orig.y - focus.y, orig.z - focus.z).count ~= 0
end

local function omm_camera_process_collisions(isFlyingOrSwimming)
    local fx, fy, fz = sOmmCameraFocus.x, sOmmCameraFocus.y, sOmmCameraFocus.z
    local px, py, pz = sOmmCameraPos.x, sOmmCameraPos.y, sOmmCameraPos.z
    local dx, dy, dz = (px - fx), (py - fy), (pz - fz)

    -- Find all collisions in a straight line
    local hits = omm_camera_find_collisions_on_ray(fx, fy, fz, dx, dy, dz)
    if hits.count ~= 0 then

        -- Find collisions left and right to know if hits are against a thin wall
        local origLR = { { x = 0, y = 0, z = 0 }, { x = 0, y = 0, z = 0 } }
        local hitsLR = {}
        for i = 1, 2 do
            local sign = 3 - 2 * i
            local camDirXZRot = { x = -sign * dz, y = 0, z = sign * dx }
            vec3f_normalize(camDirXZRot)
            vec3f_set(origLR[i], fx + 111 * camDirXZRot.x, fy, fz + 111 * camDirXZRot.z)
            hitsLR[i] = omm_camera_find_collisions_on_ray(origLR[i].x, origLR[i].y, origLR[i].z, dx, dy, dz)
        end

        -- Find collisions above the focus to know if hits are against a fence or a small object
        local hitsAboveFocus = { count = -1 }
        if py > fy then
            local y = math_min(find_ceil_height(fx, fy, fz) - 10, (py + fy) / 2)
            hitsAboveFocus = omm_camera_find_collisions_on_ray(fx, y, fz, dx, (py - y), dz)
        end

        -- Check for hits and apply collision
        -- Checks (in that order):
        -- - Not in a no collision box
        -- - Both left hit AND right hit, OR ONE of the perpendicular hit
        -- - Hit above focus
        for i = 1, hits.count do
            local hit = hits.hits[i]
            if (not omm_camera_check_point_in_no_col_box(hit.pos) and ((
                omm_camera_check_hit(hit, hitsLR[1]) and
                omm_camera_check_hit(hit, hitsLR[2])) or
                omm_camera_check_perp_hit(origLR[1], sOmmCameraFocus) or
                omm_camera_check_perp_hit(origLR[2], sOmmCameraFocus)) and
                omm_camera_check_hit(hit, hitsAboveFocus))
            then
                sOmmCameraPos.x = hit.pos.x + 8 * hit.normal.x
                sOmmCameraPos.y = hit.pos.y + 8 * hit.normal.y
                sOmmCameraPos.z = hit.pos.z + 8 * hit.normal.z
                return
            end
        end
    end
end

------------------
-- First person --
------------------

local function omm_camera_exit_first_person(c, resetCamera)
    if sOmmCameraFpMode == 1 then
        sOmmCameraFpMode = 0

        -- Move camera yaw to match first person cam as much as possible
        sOmmCameraYaw = m0.faceAngle.y + 0x8000
        if m0.action & ACT_FLAG_SWIMMING ~= 0 or sOmmCameraMode == OMM_CAMERA_MODE_INFINITE then
            sOmmCameraYawTarget = sOmmCameraYaw
        else
            sOmmCameraYawTarget = get_nearest_dir_angle(sOmmCameraYaw)
        end

        update_mario_sound_and_camera(m0)
        seq_player_unlower_volume(SEQ_PLAYER_LEVEL, 60)
        if resetCamera then reset_camera(c) end

        if m0.action & ACT_FLAG_METAL_WATER ~= 0 then
            omm_mario_set_action(m0, ACT_OMM_METAL_WATER_IDLE, 0, 0xFFFF)
        elseif m0.action & ACT_FLAG_SWIMMING ~= 0 then
            omm_mario_set_action(m0, ACT_WATER_IDLE, 0, 0xFFFF)
        else
            omm_mario_set_action(m0, ACT_IDLE, 0, 0xFFFF)
        end
    end
end

local function omm_camera_update_first_person_mode()

    -- Pitch (from -89 deg to +89 deg)
    sOmmCameraPitchFp = sOmmCameraPitchFp - s16(m0.controller.stickY * 10)
    sOmmCameraPitchFp = clamp(sOmmCameraPitchFp, -0x3C00, 0x3C00)

    -- Yaw
    m0.faceAngle.y = m0.faceAngle.y - s16(m0.controller.stickX * 10)

    -- Pos
    local pcs = m0.statusForCamera
    local height = 0.75 * math_max(m0.marioObj.hitboxHeight, 160)
    local marioPos = { x = pcs.pos.x, y = pcs.pos.y + height, z = pcs.pos.z }
    vec3f_set_dist_and_angle(marioPos, sOmmCameraPos, 50, sOmmCameraPitchFp, m0.faceAngle.y + 0x8000)

    -- Focus
    sOmmCameraFocus.x = marioPos.x
    sOmmCameraFocus.y = marioPos.y
    sOmmCameraFocus.z = marioPos.z

    -- Update action
    seq_player_lower_volume(SEQ_PLAYER_LEVEL, 60, 40)
    if m0.action & ACT_FLAG_METAL_WATER ~= 0 then
        m0.vel.y = 0
        omm_mario_set_action(m0, ACT_OMM_METAL_WATER_FIRST_PERSON, 0, 0)
    elseif m0.action & ACT_FLAG_SWIMMING ~= 0 then
        omm_mario_set_action(m0, ACT_OMM_WATER_FIRST_PERSON, 0, 0)
        m0.faceAngle.x = -sOmmCameraPitchFp
    elseif m0.action ~= ACT_OMM_FIRST_PERSON then
        omm_mario_set_action(m0, ACT_OMM_FIRST_PERSON, 0, 0xFFFF)
    end

    -- TOTWC entrance
    if (m0.floor ~= nil and
        m0.floor.type == SURFACE_LOOK_UP_WARP and
        hud_get_value(HUD_DISPLAY_STARS) >= gLevelValues.wingCapLookUpReq and
        sOmmCameraPitchFp <= -0x1800 and (
        m0.faceAngle.y < -0x6FFF or
        m0.faceAngle.y >= 0x7000)
    ) then
        level_trigger_warp(m0, WARP_OP_LOOK_UP)
    end
end

------------
-- Inputs --
------------

local function omm_camera_set_angles_from_mario_angles()
    local pcs = m0.statusForCamera
    local swimming = (m0.action & ACT_FLAG_SWIMMING) ~= 0

    -- Pitch
    if swimming then
        sOmmCameraPitch = (-m0.faceAngle.y * 0.75 * ((pcs.pos.y < m0.waterLevel - 100.0) and 1 or 0)) + 0xC00
    end

    -- Yaw
    if swimming or sOmmCameraMode == OMM_CAMERA_MODE_INFINITE then
        sOmmCameraYaw = m0.faceAngle.y + 0x8000
        sOmmCameraYawTarget = sOmmCameraYaw
    end
end

local function omm_camera_process_inputs(c)
    local isGamePaused = is_game_paused()
    local controller = m0.controller
    local buttonDown = controller.buttonDown

    if sOmmCameraFpMode == 0 and not isGamePaused then
        local buttonPressed = controller.buttonPressed
        local da = omm_camera_get_delta_angle()
        local dirx = if_then_else(camera_config_is_x_inverted(), -1, 1)

        -- Camera rotation - C-left/right
        if sOmmCameraMode == OMM_CAMERA_MODE_INFINITE then
            local extStickXAbs = math_abs(controller.extStickX)
            local extStickYAbs = math_abs(controller.extStickY)
            sOmmCameraYawTarget = sOmmCameraYawTarget + (da * dirx * clamp(
                (b2n[extStickYAbs < 50] * b2n[extStickXAbs > extStickYAbs] * (controller.extStickX / 127)) +
                (b2n[controller.extStickX == 0] * (
                    b2n[(buttonDown & R_CBUTTONS) ~= 0] -
                    b2n[(buttonDown & L_CBUTTONS) ~= 0]
                )),
                -1, 1
            ))
        elseif (buttonPressed & R_CBUTTONS) ~= 0 then
            play_sound(SOUND_MENU_CAMERA_TURN, m0PosForSound)
            sOmmCameraYawTarget = sOmmCameraYawTarget + da * dirx
        elseif (buttonPressed & L_CBUTTONS) ~= 0 then
            play_sound(SOUND_MENU_CAMERA_TURN, m0PosForSound)
            sOmmCameraYawTarget = sOmmCameraYawTarget - da * dirx
        end

        -- Zooms-in - C-up
        if (buttonPressed & U_CBUTTONS) ~= 0 then
            if sOmmCameraDistMode > OMM_CAMERA_DIST_MODE_LOWEST then
                play_sound(SOUND_MENU_CAMERA_ZOOM_IN, m0PosForSound)
                sOmmCameraDistMode = sOmmCameraDistMode - 1
            else
                play_sound(SOUND_MENU_CAMERA_BUZZ, m0PosForSound)
            end
        end

        -- Zooms-out - C-down
        if (buttonPressed & D_CBUTTONS) ~= 0 then
            if sOmmCameraDistMode < OMM_CAMERA_DIST_MODE_HIGHEST then
                play_sound(SOUND_MENU_CAMERA_ZOOM_OUT, m0PosForSound)
                sOmmCameraDistMode = sOmmCameraDistMode + 1
            else
                play_sound(SOUND_MENU_CAMERA_BUZZ, m0PosForSound)
            end
        end
    end

    -- Modes - R button
    local allowFp = (omm_mario_allow_first_person(m0) and not isGamePaused) and 1 or 0
    if (buttonDown & R_TRIG) ~= 0 then
        sOmmCameraFpTimer = sOmmCameraFpTimer + 1
    else
        if not sOmmCameraFpEnabled and sOmmCameraFpTimer > 0 and sOmmCameraFpTimer <= OMM_CAMERA_MODE_MAX_FRAMES and not isGamePaused then
            play_sound(SOUND_MENU_CLICK_CHANGE_VIEW, m0PosForSound)
            sOmmCameraMode = 1 + (sOmmCameraMode % OMM_CAMERA_MODE_COUNT)
        end
        omm_camera_exit_first_person(c, false)
        sOmmCameraFpEnabled = false
        sOmmCameraFpTimer = 0
    end

    -- First person mode (hold R for 6 frames)
    if sOmmCameraFpMode == 1 then
        if allowFp == 0 then
            omm_camera_set_angles_from_mario_angles()
            seq_player_unlower_volume(SEQ_PLAYER_LEVEL, 60)
        end
        sOmmCameraFpMode = sOmmCameraFpMode & allowFp
        sOmmCameraPitchFp = sOmmCameraPitchFp * allowFp
    elseif allowFp == 1 and sOmmCameraFpTimer >= OMM_CAMERA_FP_MIN_FRAMES then
        seq_player_lower_volume(SEQ_PLAYER_LEVEL, 60, 40)
        sOmmCameraFpMode = 1
        sOmmCameraFpEnabled = true
        sOmmCameraPitchFp = 0
    else
        sOmmCameraPitchFp = 0
    end
end

------------
-- Update --
------------

local function omm_camera_calc_y_offsets()
    local floorHeight = m0.floorHeight
    if (m0.action & ACT_FLAG_METAL_WATER) == 0 then
        floorHeight = math_max(floorHeight, m0.waterLevel)
    end
    local pcs = m0.statusForCamera
    local offsetY = floorHeight - pcs.pos.y
    local posOffsetY = clamp(offsetY * 1.0, -200, 200)
    local focOffsetY = clamp(offsetY * 0.9, -200, 200)
    return posOffsetY, focOffsetY
end

local function omm_camera_is_slide()

    -- Flat floor is no slide
    if m0.floor == nil or m0.floor.normal.y > 0.999 then
        return false
    end

    -- Slide level
    if np0.currLevelNum == omm_get_game_data().slideLevelNum then
        return true
    end

    -- Slide terrain
    if m0.area ~= nil and (m0.area.terrainType & TERRAIN_MASK) == TERRAIN_SLIDE then
        return true
    end

    -- Racing penguin
    if obj_get_first_with_behavior_id_and_field_s32(id_bhvRacingPenguin, oAction_index, RACING_PENGUIN_ACT_RACE) ~= nil then
        return true
    end

    -- Not a slide
    return false
end

local function vec2f_dot(a, b)
    return a.x * b.x + a.y * b.y
end

local function vec2f_mul(dest, a)
    dest.x = dest.x * a
    dest.y = dest.y * a
    return dest
end

local function vec2f_normalize(dest)
    local mag2 = dest.x * dest.x + dest.y * dest.y
    if mag2 ~= 0 then
        local invsqrt = 1 / math_sqrt(mag2)
        vec2f_mul(dest, invsqrt)
    end
    return dest
end

local function omm_camera_get_slide_pitch(yaw)
    if m0.floor then
        local floorXZ = { x = m0.floor.normal.x, y = m0.floor.normal.z }
        local camXZ = { x = sins(yaw), y = coss(yaw) }
        local dotFloorCam = vec2f_dot(vec2f_normalize(floorXZ), vec2f_normalize(camXZ))
        return math_abs(math.acos(m0.floor.normal.y) / math.pi) * 0x5000 * dotFloorCam
    end
    return 0
end

local sWasFlyingSwimmingSliding = 0
local function omm_camera_update_angles_from_state(pitchTarget)
    local mAction = m0.action
    local pcs = m0.statusForCamera

    -- Flying
    if (mAction & ACT_FLAG_FLYING) == ACT_FLAG_FLYING or mAction == ACT_SHOT_FROM_CANNON then
        sOmmCameraPitch = approach(sOmmCameraPitch, (-m0.faceAngle.x * 0.75) + 0xC00, math_max(m0.forwardVel, 4) * 0x40)
        sOmmCameraYaw = approach(sOmmCameraYaw, m0.faceAngle.y + 0x8000, math_max(m0.forwardVel, 4) * 0x80)
        sOmmCameraYawTarget = sOmmCameraYaw
        sWasFlyingSwimmingSliding = 1
        return true
    end

    -- Swimming
    if (mAction & ACT_FLAG_SWIMMING) ~= 0 then
        sOmmCameraPitch = approach(sOmmCameraPitch, (-m0.faceAngle.x * 0.75 * (pcs.pos.y < m0.waterLevel - 100 and 1 or 0)) + 0xC00, 0x300)
        sOmmCameraYaw = approach(sOmmCameraYaw, m0.faceAngle.y + 0x8000, 0x400)
        sOmmCameraYawTarget = sOmmCameraYaw
        sWasFlyingSwimmingSliding = 2
        return true
    end

    -- Sliding
    if ((omm_camera_is_slide() or sWasFlyingSwimmingSliding == 3) and (
        (mAction & ACT_FLAG_BUTT_OR_STOMACH_SLIDE) ~= 0 or
        (mAction == ACT_DIVE_SLIDE) or
        (mAction == ACT_CROUCH_SLIDE) or
        (mAction == ACT_SLIDE_KICK_SLIDE) or
        (mAction == ACT_BUTT_SLIDE) or
        (mAction == ACT_STOMACH_SLIDE) or
        (mAction == ACT_HOLD_BUTT_SLIDE) or
        (mAction == ACT_HOLD_STOMACH_SLIDE) or
        (mAction == ACT_OMM_ROLL))
    ) then
        sOmmCameraYaw = approach(sOmmCameraYaw, m0.faceAngle.y + 0x8000, math_max(m0.forwardVel, 4) * 0x80)
        sOmmCameraPitch = approach(sOmmCameraPitch, pitchTarget + omm_camera_get_slide_pitch(sOmmCameraYaw + 0x8000), 0x400)
        sOmmCameraYawTarget = sOmmCameraYaw
        sWasFlyingSwimmingSliding = 3
        return false
    end

    -- Airborne after swimming or flying
    if sWasFlyingSwimmingSliding ~= 0 and (mAction & ACT_FLAG_AIR) ~= 0 then
        sOmmCameraPitch = approach(sOmmCameraPitch, pitchTarget, 0x400)
        sOmmCameraYaw = approach(sOmmCameraYaw, sOmmCameraYawTarget, 0x800)
        return false
    end

    -- Default
    if sOmmCameraMode ~= OMM_CAMERA_MODE_INFINITE then sOmmCameraYawTarget = get_nearest_dir_angle(sOmmCameraYawTarget) end
    sOmmCameraYaw = approach(sOmmCameraYaw, sOmmCameraYawTarget, 0x800)
    if omm_mario_is_riding_shell(m0) then pitchTarget = pitchTarget + omm_camera_get_slide_pitch(sOmmCameraYaw + 0x8000) end
    sOmmCameraPitch = approach(sOmmCameraPitch, pitchTarget, 0x400)
    sWasFlyingSwimmingSliding = 0
    return false
end

local function omm_camera_update_transform()
    local focHeight = 120
    local posOffsetY = 0
    local focOffsetY = 0
    local distTarget = sOmmCameraDistances[sOmmCameraDistMode]
    local pitchTarget = sOmmCameraPitchTarget

    -- Compute Y offsets on ground and airborne
    if (m0.action & ACT_FLAG_SWIMMING) == 0 then
        posOffsetY, focOffsetY = omm_camera_calc_y_offsets()
    end

    -- Bowser fight camera
    -- The distance is increased and the pitch is set to be high enough to show the whole arena
    local bowser = obj_get_first_with_behavior_id(id_bhvBowser)
    if bowser ~= nil and obj_has_model_extended(bowser, E_MODEL_NONE) == 0 then
        pitchTarget = 0x1800
        distTarget = distTarget * 2.5
    end

    -- Ceil-hanging
    -- Move the camera from above Mario to below Mario
    if m0.action == ACT_START_HANGING or m0.action == ACT_HANGING or m0.action == ACT_HANG_MOVING then
        pitchTarget = -pitchTarget / 2
        posOffsetY = 0
        focOffsetY = 0
        focHeight = focHeight - 50
    end

    -- Angles
    local isFlyingOrSwimming = omm_camera_update_angles_from_state(pitchTarget)

    -- Focus
    local pcs = m0.statusForCamera
    sOmmCameraFocus.x = pcs.pos.x
    sOmmCameraFocus.y = pcs.pos.y + focHeight
    sOmmCameraFocus.z = pcs.pos.z

    -- Position
    sOmmCameraDistance = approach(sOmmCameraDistance, distTarget, 0x80)
    local v = { x = 0, y = 0, z = sOmmCameraDistance }
    v = vec3f_rotate_zxy(v, { x = -(sOmmCameraPitch + ls.shakeMagnitude.x), y =  (sOmmCameraYaw + ls.shakeMagnitude.y), z = 0 })
    sOmmCameraPos.x = sOmmCameraFocus.x + v.x
    sOmmCameraPos.y = sOmmCameraFocus.y + v.y + posOffsetY
    sOmmCameraPos.z = sOmmCameraFocus.z + v.z

    -- Collisions
    camera_set_checking_surfaces(true)
    omm_camera_process_collisions(isFlyingOrSwimming)
    camera_set_checking_surfaces(false)

    -- Offset
    sOmmCameraFocus.y = sOmmCameraFocus.y + focOffsetY
end

local function omm_camera_apply(c)

    -- Position
    vec3f_copy(c.pos, sOmmCameraPos)
    vec3f_copy(ls.pos, sOmmCameraPos)
    vec3f_copy(ls.goalPos, sOmmCameraPos)

    -- Focus
    vec3f_copy(c.focus, sOmmCameraFocus)
    vec3f_copy(ls.focus, sOmmCameraFocus)
    vec3f_copy(ls.goalFocus, sOmmCameraFocus)

    -- Angle
    c.yaw = sOmmCameraYaw
    ls.yaw = sOmmCameraYaw
end

local function omm_camera_update(m)
    if m.playerIndex ~= 0 then return end
    if camera_config_is_free_cam_enabled() then return end

    -- Get camera
    local c = m0.area.camera
    if c == nil then return end

    -- If turned off, restore camera mode
    local mode = c.mode
    if not omm_camera_is_enabled() then
        omm_camera_exit_first_person(c, true)
        if mode == CAMERA_MODE_NONE then
            set_camera_mode(c, CAMERA_MODE_OUTWARD_RADIAL, 0)
        end
        return
    end

    -- Disable Lakitu
    if sOverrideCameraModes[mode] ~= nil or m0.action == ACT_SHOT_FROM_CANNON then
        ls.mode = CAMERA_MODE_NONE
        mode = CAMERA_MODE_NONE
    end

    -- Update OMM cam outside of cutscenes
    if c.cutscene == 0 and mode == CAMERA_MODE_NONE then
        omm_camera_process_inputs(c)
        if sOmmCameraFpMode ~= 0 then omm_camera_update_first_person_mode()
        else omm_camera_update_transform() end
        omm_camera_apply(c)

        -- Keep angles in s16 range
        sOmmCameraPitch = s16(sOmmCameraPitch)
        sOmmCameraPitchFp = s16(sOmmCameraPitchFp)
        sOmmCameraPitchTarget = s16(sOmmCameraPitchTarget)
        sOmmCameraYaw = s16(sOmmCameraYaw)
        sOmmCameraYawTarget = s16(sOmmCameraYawTarget)

        -- Mario transparency
        -- If Mario gets too close to the camera, make him progressively transparent
        local dist = vec3f_dist(ls.focus, ls.pos)
        if dist < 200 then
            local marioBodyState = m0.marioBodyState
            local alpha = math_floor(relerp(dist, 100, 200, 0x00, 0xFF))
            marioBodyState.modelState = marioBodyState.modelState & ~0xFF
            marioBodyState.modelState = marioBodyState.modelState | (0x100 | alpha)
        end

        -- Disable door camera events
        local pcs = m0.statusForCamera
        if pcs.cameraEvent == CAM_EVENT_DOOR then pcs.cameraEvent = 0 end

        -- Fix Lakitu's camera position
        if c.cutscene == 0 and c.mode ~= CAMERA_MODE_C_UP and c.mode ~= CAMERA_MODE_NEWCAM then
            vec3f_copy(gLakituState.pos, gLakituState.curPos)
        end
    end
end

local function omm_camera_on_set_camera_mode(_, mode, _)
    if mode == CAMERA_MODE_NONE or camera_config_is_free_cam_enabled() or not omm_camera_is_enabled() then
        return true
    end
    if sOverrideCameraModes[mode] ~= nil or m0.action == ACT_SHOT_FROM_CANNON then
        ls.mode = CAMERA_MODE_NONE
        return false
    end
end

local function omm_camera_on_change_camera_angle(angle)
    if angle == CAM_ANGLE_MARIO and not camera_config_is_free_cam_enabled() and omm_camera_is_enabled() then
        return false
    end
end

omm_hook_event(HOOK_ON_LEVEL_INIT, omm_camera_init)
omm_hook_event(HOOK_MARIO_UPDATE, omm_camera_update)
omm_hook_event(HOOK_ON_SET_CAMERA_MODE, omm_camera_on_set_camera_mode)
omm_hook_event(HOOK_ON_CHANGE_CAMERA_ANGLE, omm_camera_on_change_camera_angle)
