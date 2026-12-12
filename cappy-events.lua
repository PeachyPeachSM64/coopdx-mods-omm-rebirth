-- A Cappy event is a "sync things now" event triggered by Mario or Cappy actions.
-- When received, the local game checks the whole value of the last event and compares it
-- with the received one. If they don't match, that means the received one is a new event.
--
-- An event fills specific Mario's object fields:
-- oUnk94 -> Event type
-- oUnkBC -> Target Id
-- oUnkC0 -> Timestamp
-- oUnk1A8 -> Behavior / Cappy throw strength
-- oHomeX -> Pos X
-- oHomeY -> Pos Y
-- oHomeZ -> Pos Z
-- oParentRelativePosX -> Vel X
-- oParentRelativePosY -> Vel Y
-- oParentRelativePosZ -> Vel Z

-- Local variables for globally defined variables and functions --
local math_max, if_then_else =
      math.max, if_then_else
------------------------------------------------------------------

-- Spawn event: triggered when a player press (X) to throw Cappy
function omm_cappy_send_event_spawn(m, cappy)
    local marioObj = m.marioObj
    if m.playerIndex ~= 0 or marioObj == nil then return end
    marioObj.oUnk94 = OMM_CAPPY_EVENT_SPAWN
    marioObj.oUnkBC = cappy.oAction
    marioObj.oUnkC0 = marioObj.oTimer
    marioObj.oUnk1A8 = cappy.oBehParams2ndByte
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_SPAWN] = marioObj.oTimer
end

local function omm_cappy_process_event_spawn(m, cappy)
    local marioObj = m.marioObj
    if marioObj == nil then return end
    if marioObj.oUnk94 ~= OMM_CAPPY_EVENT_SPAWN then return end
    if marioObj.oUnkBC ~= cappy.oAction then return end
    if marioObj.oUnkC0 == 0 then return end
    if marioObj.oUnkC0 == omm_data_get_cappy(m)[OMM_CAPPY_EVENT_SPAWN] then return end
    cappy.oBehParams2ndByte = marioObj.oUnk1A8
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_SPAWN] = marioObj.oUnkC0
    cappy.oSubAction = 1
    cappy.oTimer = if_then_else(cappy.oBehParams2ndByte < OMM_CAPPY_BHV_SPIN_GROUND, -4, 0)
    cappy.oCapUnkF8 = 0
    obj_set_angle(cappy, 0, m.faceAngle.y, 0)
end

-- Init event: triggered when Cappy timer reaches -1 (one frame before omm_cappy_init_behavior)
function omm_cappy_send_event_init(m, cappy)
    local marioObj = m.marioObj
    if m.playerIndex ~= 0 or marioObj == nil then return end
    marioObj.oUnk94 = OMM_CAPPY_EVENT_INIT
    marioObj.oUnkBC = cappy.oAction
    marioObj.oUnkC0 = marioObj.oTimer
    marioObj.oUnk1A8 = cappy.oDragStrength
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_INIT] = marioObj.oTimer
end

local function omm_cappy_process_event_init(m, cappy)
    local marioObj = m.marioObj
    if marioObj == nil then return end
    if marioObj.oUnk94 ~= OMM_CAPPY_EVENT_INIT then return end
    if marioObj.oUnkBC ~= cappy.oAction then return end
    if marioObj.oUnkC0 == 0 then return end
    if marioObj.oUnkC0 == omm_data_get_cappy(m)[OMM_CAPPY_EVENT_INIT] then return end
    cappy.oDragStrength = marioObj.oUnk1A8
    cappy.oTimer = 0
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_INIT] = marioObj.oUnkC0
end

-- Homing event: triggered when a player press a D-pad button to perform a homing attack
function omm_cappy_send_event_homing(m, cappy)
    local marioObj = m.marioObj
    if m.playerIndex ~= 0 or marioObj == nil then return end
    marioObj.oUnk94 = OMM_CAPPY_EVENT_HOMING
    marioObj.oUnkBC = cappy.oAction
    marioObj.oUnkC0 = marioObj.oTimer
    marioObj.oHomeX = cappy.oPosX
    marioObj.oHomeY = cappy.oPosY
    marioObj.oHomeZ = cappy.oPosZ
    marioObj.oParentRelativePosX = cappy.oVelX
    marioObj.oParentRelativePosY = cappy.oVelY
    marioObj.oParentRelativePosZ = cappy.oVelZ
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_HOMING] = marioObj.oTimer
end

local function omm_cappy_process_event_homing(m, cappy)
    local marioObj = m.marioObj
    if marioObj == nil then return end
    if marioObj.oUnk94 ~= OMM_CAPPY_EVENT_HOMING then return end
    if marioObj.oUnkBC ~= cappy.oAction then return end
    if marioObj.oUnkC0 == 0 then return end
    if marioObj.oUnkC0 == omm_data_get_cappy(m)[OMM_CAPPY_EVENT_HOMING] then return end
    cappy.oPosX = marioObj.oHomeX
    cappy.oPosY = marioObj.oHomeY
    cappy.oPosZ = marioObj.oHomeZ
    cappy.oVelX = marioObj.oParentRelativePosX
    cappy.oVelY = marioObj.oParentRelativePosY
    cappy.oVelZ = marioObj.oParentRelativePosZ
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_HOMING] = marioObj.oUnkC0
    cappy.oTimer = math_max(20, OMM_CAPPY_LIFETIME - OMM_CAPPY_HOMING_DURATION - 1)
    cappy.oCapUnkF8 = 2
end

-- Return event: triggered when a player's Cappy enters the state 'Return to Mario'
function omm_cappy_send_event_return(m, cappy)
    local marioObj = m.marioObj
    if m.playerIndex ~= 0 or marioObj == nil then return end
    marioObj.oUnk94 = OMM_CAPPY_EVENT_RETURN
    marioObj.oUnkBC = cappy.oAction
    marioObj.oUnkC0 = marioObj.oTimer
    marioObj.oHomeX = cappy.oPosX
    marioObj.oHomeY = cappy.oPosY
    marioObj.oHomeZ = cappy.oPosZ
end

local function omm_cappy_process_event_return(m, cappy)
    local marioObj = m.marioObj
    if marioObj == nil then return end
    if marioObj.oUnk94 ~= OMM_CAPPY_EVENT_RETURN then return end
    if marioObj.oUnkBC ~= cappy.oAction then return end
    if marioObj.oUnkC0 == 0 then return end
    if marioObj.oUnkC0 == omm_data_get_cappy(m)[OMM_CAPPY_EVENT_RETURN] then return end
    cappy.oPosX = marioObj.oHomeX
    cappy.oPosY = marioObj.oHomeY
    cappy.oPosZ = marioObj.oHomeZ
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_RETURN] = marioObj.oUnkC0
end

-- Unload event: triggered when a player's Cappy must be unloaded
function omm_cappy_send_event_unload(m, cappy)
    local marioObj = m.marioObj
    if m.playerIndex ~= 0 or marioObj == nil then return end
    marioObj.oUnk94 = OMM_CAPPY_EVENT_UNLOAD
    marioObj.oUnkBC = cappy.oAction
    marioObj.oUnkC0 = marioObj.oTimer
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_UNLOAD] = marioObj.oTimer
end

local function omm_cappy_process_event_unload(m, cappy)
    local marioObj = m.marioObj
    if marioObj == nil then return end
    if marioObj.oUnk94 ~= OMM_CAPPY_EVENT_UNLOAD then return end
    if marioObj.oUnkBC ~= cappy.oAction then return end
    if marioObj.oUnkC0 == 0 then return end
    if marioObj.oUnkC0 == omm_data_get_cappy(m)[OMM_CAPPY_EVENT_UNLOAD] then return end
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_UNLOAD] = marioObj.oUnkC0
    cappy.oSubAction = 0
end

-- Bounce event: triggered when a player bounces on a Cappy
function omm_cappy_send_event_bounce(m, cappy)
    local marioObj = m.marioObj
    if m.playerIndex ~= 0 or marioObj == nil then return end
    marioObj.oUnk94 = OMM_CAPPY_EVENT_BOUNCE
    marioObj.oUnkBC = cappy.oAction
    marioObj.oUnkC0 = marioObj.oTimer
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_BOUNCE] = marioObj.oTimer
end

local function omm_cappy_process_event_bounce(m, cappy)
    local marioObj = m.marioObj
    if marioObj == nil then return end
    if marioObj.oUnk94 ~= OMM_CAPPY_EVENT_BOUNCE then return end
    if marioObj.oUnkBC ~= cappy.oAction then return end
    if marioObj.oUnkC0 == 0 then return end
    if marioObj.oUnkC0 == omm_data_get_cappy(m)[OMM_CAPPY_EVENT_BOUNCE] then return end
    omm_data_get_cappy(m)[OMM_CAPPY_EVENT_BOUNCE] = marioObj.oUnkC0
    cappy.oSubAction = 0
end

-- Process events
function omm_cappy_process_events(m)
    local cappy = obj_get_first_with_behavior_id(bhvOmmCappy)
    while cappy ~= nil do
        omm_cappy_process_event_spawn (m, cappy)
        omm_cappy_process_event_init  (m, cappy)
        omm_cappy_process_event_homing(m, cappy)
        omm_cappy_process_event_return(m, cappy)
        omm_cappy_process_event_unload(m, cappy)
        omm_cappy_process_event_bounce(m, cappy)
        cappy = obj_get_next_with_same_behavior_id(cappy)
    end
end
