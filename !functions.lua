-- Local variables for globally defined variables and functions --
local math_floor, vec3f_normalize, vec3f_dif =
      math.floor, vec3f_normalize, vec3f_dif
local string_find = string.find
local string_lower = string.lower
------------------------------------------------------------------

b2n = { [true] = 1, [false] = 0 }
n2b = { [1] = true, [0] = false }

function if_then_else(cond, if_true, if_false)
    if cond then return if_true end
    return if_false
end

function clamp(x, a, b)
    if x < a then return a end
    if x > b then return b end
    return x
end

function lerp(t, a, b)
    return a + (b - a) * t
end

function invlerp(x, a, b)
    return clamp((x - a) / (b - a), 0.0, 1.0)
end

function relerp(x, a, b, c, d)
    return lerp(invlerp(x, a, b), c, d)
end

function s16(x)
    x = (math_floor(x) & 0xFFFF)
    if x >= 32768 then return x - 65536 end
    return x
end

function u16(x)
    x = (math_floor(x) & 0xFFFF)
    if x < 0 then return x + 65536 end
    return x
end

function level_is_main_course(levelNum)
    return levelNum == LEVEL_BOB or
           levelNum == LEVEL_WF or
           levelNum == LEVEL_JRB or
           levelNum == LEVEL_CCM or
           levelNum == LEVEL_BBH or
           levelNum == LEVEL_HMC or
           levelNum == LEVEL_LLL or
           levelNum == LEVEL_SSL or
           levelNum == LEVEL_DDD or
           levelNum == LEVEL_SL or
           levelNum == LEVEL_WDW or
           levelNum == LEVEL_TTM or
           levelNum == LEVEL_THI or
           levelNum == LEVEL_TTC or
           levelNum == LEVEL_RR
end

function mario_anim_clamp(animInfo, a, b)
    local frame = animInfo.animFrame
    if frame < a then
        animInfo.animFrame = a
        animInfo.animFrameAccelAssist = (a << 16)
    end
    if frame > b then
        animInfo.animFrame = b
        animInfo.animFrameAccelAssist = (b << 16)
    end
end

function mario_anim_set_frame(animInfo, frame)
    animInfo.animFrame = frame
    animInfo.animFrameAccelAssist = (frame << 16)
end

function mario_anim_reset(animInfo)
    animInfo.animID = -1
end

function mario_play_sound(m, sound)
    play_sound(sound, m.marioObj.header.gfx.cameraToObject)
end

function mario_get_hand_pos(m, left)
    local mscale = m.marioObj.header.gfx.scale
    local fpos = gVec3fZero()
    local hpos = gVec3fZero()
    get_mario_anim_part_pos(m, left and MARIO_ANIM_PART_LEFT_FOREARM or MARIO_ANIM_PART_RIGHT_FOREARM, fpos)
    get_mario_anim_part_pos(m, left and MARIO_ANIM_PART_LEFT_HAND or MARIO_ANIM_PART_RIGHT_HAND, hpos)
    local dpos = vec3f_normalize(vec3f_dif(gVec3fZero(), hpos, fpos))
    return {
        x = hpos.x + dpos.x * mscale.x * 15,
        y = hpos.y + dpos.y * mscale.y * 15,
        z = hpos.z + dpos.z * mscale.z * 15
    }
end

function for_each_object_with_behavior(behavior, func_f)
    local obj = obj_get_first_with_behavior_id(behavior)
    while obj ~= nil do
        func_f(obj)
        obj = obj_get_next_with_same_behavior_id(obj)
    end
end

function get_uncolored_string(str)
    local s = ""
    local ignore = false
    for c in str:gmatch(".") do
        if c == "\\" then ignore = not ignore
        elseif not ignore then s = s .. c end
    end
    return s
end

function string_contains_no_case_no_color(str1, str2)
    return str1 ~= nil and str2 ~= nil and string_find(string_lower(get_uncolored_string(str1)), string_lower(get_uncolored_string(str2)), 1, true) ~= nil
end

function djui_hud_print_text_with_shadow(message, x, y, scale)
    djui_hud_set_color(0, 0, 0, 0xFF)
    djui_hud_print_text(message, x + 1, y + 1, scale)
    djui_hud_set_color(0xFF, 0xFF, 0xFF, 0xFF)
    djui_hud_print_text(message, x, y, scale)
end

-- network_send_object can throw an error if the object is not a valid sync object
function omm_sync_object(obj, reliable)
    if (obj.coopFlags & COOP_OBJ_FLAG_NON_SYNC) == 0 and obj.oSyncID > 0 then
        network_send_object(obj, reliable)
    end
end

function SEQUENCE_ARGS(priority, seqId)
    return ((priority << 8) | seqId)
end

function override_functions(func, ...)
    for i = 1, select("#", ...) do
        local funcName = select(i, ...)
        local ogFunc = _G[funcName]

        -- Replace the function
        _G[funcName] = function (...)
            func(ogFunc, ...) -- Call the callback with a reference to the original function
        end
    end
end
