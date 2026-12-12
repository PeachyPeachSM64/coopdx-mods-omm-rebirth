-- Local variables for globally defined variables and functions --
local math_floor = math.floor
local smlua_model_util_get_id = smlua_model_util_get_id
------------------------------------------------------------------

local E_MODEL_ORANGE_NUMBER = smlua_model_util_get_id("omm_geo_number")
local E_MODEL_ORANGE_NUMBER_B = smlua_model_util_get_id("omm_geo_number_b")

local sOmmNumberParams = {
    { min =   0, max =   9, div =   1 },
    { min =  10, max =  99, div =  10 },
    { min =  10, max =  99, div =   1 },
    { min = 100, max = 999, div = 100 },
    { min = 100, max = 999, div =  10 },
    { min = 100, max = 999, div =   1 },
}

local function omm_number_get_value()
    local obj = geo_get_current_object()
    if not obj then return 0 end
    return obj.oBehParams2ndByte
end

function omm_geo_number_switch_digit(node)
    local number = omm_number_get_value()
    local switchCase = cast_graph_node(node)

    local paramIndex = switchCase.parameter + 1
    if paramIndex >= 1 and paramIndex <= #sOmmNumberParams then
        local p = sOmmNumberParams[paramIndex]
        if number >= p.min and number <= p.max then
            switchCase.selectedCase = math_floor(number / p.div) % 10
        else
            switchCase.selectedCase = 10
        end
    else
        switchCase.selectedCase = 10
    end
end

local function on_set_number_model(o, modelID)
    if modelID == 0xDB then -- MODEL_NUMBER
        if obj_has_behavior_id(o, id_bhvBlueCoinNumber) ~= 0 then
            obj_set_model_extended(o, E_MODEL_ORANGE_NUMBER_B)
        else
            obj_set_model_extended(o, E_MODEL_ORANGE_NUMBER)
        end
    end
end

omm_hook_event(HOOK_OBJECT_SET_MODEL, on_set_number_model)
