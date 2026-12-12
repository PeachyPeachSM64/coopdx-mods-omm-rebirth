--[[
    This is a helper file for traversing the graph.
    Some debugging functions are included, not intended for normal use.
]]

local sGntValueToString = {}

-- Get the name of a graph node type
local function graph_node_type_name(t)
    if sGntValueToString[t] then
        return sGntValueToString[t]
    end
    for k, v in pairs(_G) do
        if k:find("GRAPH_NODE_TYPE_") == 1 then
            sGntValueToString[v] = k
            if v == t then
                return k
            end
        end
    end
    if type(t) == "number" then
        return "GRAPH_NODE_TYPE_UNKNOWN_" .. t
    end
    return "nil"
end

--[[
Use the given path to traverse the graph
The path should be a table with graph node types
e.g. {
    GRAPH_NODE_TYPE_BILLBOARD,
    GRAPH_NODE_TYPE_START,
    GRAPH_NODE_TYPE_DISPLAY_LIST,
}
If there are multiple of a certain node type, you can specify which one to use:
{
    GRAPH_NODE_TYPE_BILLBOARD,
    GRAPH_NODE_TYPE_START,
    { GRAPH_NODE_TYPE_DISPLAY_LIST, 3},
}
]]
function geo_traverse_by_path(graphNode, path)
    local targetType = 1
    local targetCount = 0
    local stopNode = graphNode
    while graphNode do
        local isTable = type(path[targetType]) == "table"
        local types  = (isTable and path[targetType][1]) or path[targetType]
        local tCount = (isTable and path[targetType][2]) or 1
        if graphNode.type == types then targetCount = targetCount + 1 end
        if targetCount == tCount then
            targetType = targetType + 1
            if not path[targetType] then break end
            graphNode = graphNode.children
            if not graphNode then
                error("Error: path is incorrect (no child) while looking for type: " .. graph_node_type_name(types))
                return nil
            end
            stopNode = graphNode
            targetCount = 0
        else
            graphNode = graphNode.next
            if graphNode == stopNode then -- Avoid infinite loops
                error("Error: path is incorrect while looking for type: " .. graph_node_type_name(types))
                return nil
            end
            if not graphNode then
                error("Error: path is incorrect (no next) while looking for type: " .. graph_node_type_name(types))
                return nil
            end
        end
    end
    return graphNode
end

-- Traverse a graph node recursively.
-- If `ignoreSwitchCase` is true, traverse all children of a switch case node, not only the selected case.
-- `func` is called for each traversed node, return `true` to continue or `false` to stop.
---@param node GraphNode
---@param func function
---@param ignoreSwitchCase? boolean
function geo_traverse_graph_node(node, func, ignoreSwitchCase)
    local stopNode = node
    while node do
        if not func(node) then
            return false
        end
        if node.children then
            if not ignoreSwitchCase and node.type == GRAPH_NODE_TYPE_SWITCH_CASE then
                local selected = node.children
                local counter = cast_graph_node(node).selectedCase
                while counter > 0 do
                    selected = selected.next
                    counter = counter - 1
                end
                if not geo_traverse_graph_node(selected, func, ignoreSwitchCase) then
                    return false
                end
            elseif not geo_traverse_graph_node(node.children, func, ignoreSwitchCase) then
                return false
            end
        end
        node = node.next
        if node == stopNode then
            break
        end
    end
    return true
end

--------------
-- Geo data --
--------------

local sGeoData = {}

function geo_get_geo_data(o, name, structure)
    if sGeoData[o._pointer] == nil then
        sGeoData[o._pointer] = {}
    end
    local objdata = sGeoData[o._pointer]
    if objdata[name] == nil then
        objdata[name] = table.deepcopy(structure)
    end
    return objdata[name]
end

local function geo_delete_geo_data(optr)
    local objdata = sGeoData[optr]
    if objdata ~= nil then
        for name, data in pairs(objdata) do
            if type(data.unload) == 'function' then
                data.unload(data)
            end
        end
        sGeoData[optr] = nil
    end
end

omm_hook_event(HOOK_ON_OBJECT_UNLOAD, function (o)
    geo_delete_geo_data(o._pointer)
end, 100)

omm_hook_event(HOOK_ON_LEVEL_INIT, function ()
    for optr, _ in pairs(sGeoData) do
        geo_delete_geo_data(optr)
    end
end, 100)
