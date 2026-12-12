
---------------------------------
-- THIS FILE IS AUTO-GENERATED --
---- DO NOT EDIT IT MANUALLY ----
---------------------------------

omm_hook_event(HOOK_ON_MODS_LOADED, function ()
if not _G.Arena then return end

-- arena-flag.lua
id_bhvArenaFlag = _G['bhvArenaCustom001']
oArenaFlagAtBase_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'u32'
oArenaFlagHeldByGlobal_index = OBJECT_CUSTOM_FIELDS_START + 0x01 -- 'u32'
oArenaFlagTeam_index = OBJECT_CUSTOM_FIELDS_START + 0x02 -- 'u32'

-- arena-item-held.lua
id_bhvArenaItemHeld = _G['bhvArenaCustom002']
oArenaItemHeldOwner_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'u32'
oArenaItemHeldType_index = OBJECT_CUSTOM_FIELDS_START + 0x01 -- 'u32'

-- arena-item.lua
id_bhvArenaItem = _G['bhvArenaCustom003']
oArenaItemTouched_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'u32'
oArenaItemType_index = OBJECT_CUSTOM_FIELDS_START + 0x01 -- 'u32'

-- arena-koth-point.lua
id_bhvArenaKoth = _G['bhvArenaCustom004']
id_bhvArenaKothActive = _G['bhvArenaCustom005']

-- arena-ladder.lua
id_bhvArenaLadder = _G['bhvArenaCustom006']

-- arena-proj-bobomb.lua
id_bhvArenaBobomb = _G['bhvArenaCustom007']
oArenaBobombGlobalOwner_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'u32'

-- arena-proj-cannon-ball.lua
id_bhvArenaCannonBall = _G['bhvArenaCustom008']
oArenaCannonBallDamages_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'u32'
oArenaCannonBallGlobalOwner_index = OBJECT_CUSTOM_FIELDS_START + 0x01 -- 'u32'
oArenaCannonBallSize_index = OBJECT_CUSTOM_FIELDS_START + 0x02 -- 'f32'

-- arena-proj-flame.lua
id_bhvArenaChildFlame = _G['bhvArenaCustom009']
id_bhvArenaFlame = _G['bhvArenaCustom010']
oArenaFlameGlobalOwner_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'u32'

-- arena-skybox.lua
id_bhvSkybox = _G['bhvArenaCustom011']

-- arena-sparkle.lua
id_bhvArenaSparkle = _G['bhvArenaCustom012']
oArenaSparkleOffsetX_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'f32'
oArenaSparkleOffsetY_index = OBJECT_CUSTOM_FIELDS_START + 0x01 -- 'f32'
oArenaSparkleOffsetZ_index = OBJECT_CUSTOM_FIELDS_START + 0x02 -- 'f32'
oArenaSparkleOwner_index = OBJECT_CUSTOM_FIELDS_START + 0x03 -- 'u32'
oArenaSparkleSize_index = OBJECT_CUSTOM_FIELDS_START + 0x04 -- 'f32'

-- arena-spawn.lua
id_bhvArenaSpawn = _G['bhvArenaCustom013']

-- arena-spring.lua
id_bhvArenaSpringChild = _G['id_bhvArenaSpringChild']
id_bhvArenaSpring = _G['id_bhvArenaSpring']
oArenaSpringSprung_index = OBJECT_CUSTOM_FIELDS_START + 0x00 -- 'u32'

-- arena-utils.lua
id_bhvDebugPos = _G['bhvArenaCustom014']

end)
