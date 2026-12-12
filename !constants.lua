OMM_COOP_VERSION = "Rebirth 2.0"
OMM_COOP_VERSION_TEXT = "OMM " .. OMM_COOP_VERSION
SUPPORTED_SM64COOPDX_VERSION = "v1.5.1"

---------------------
-- Mario constants --
---------------------

OMM_MARIO_WALL_SLIDE_JUMP_ANGLE_MAX         = 0x1000
OMM_MARIO_HANG_MAX_SPEED                    = 16.0
OMM_MARIO_ROLL_MIN_SPEED                    = 30.0
OMM_MARIO_ROLL_MAX_SPEED                    = 120.0
OMM_MARIO_ROLL_DECEL                        = 1.5
OMM_MARIO_ROLL_YAW_VEL                      = 0x180
OMM_MARIO_SPIN_DURATION                     = 30
OMM_MARIO_SPIN_BUFFER_DURATION              = 6
OMM_MARIO_SPIN_MIN_HIT_CHECKPOINTS          = 5
OMM_MARIO_WATER_SURFACE_OFFSET              = 80
OMM_MARIO_WATER_JUMP_SURFACE_OFFSET         = 81.5
OMM_MARIO_WATER_PARTICLES_SURFACE_OFFSET    = 130
OMM_MARIO_WATER_SHELL_MAX_SPEED             = 60
OMM_MARIO_WATER_DASH_MAX_SPEED              = 56
OMM_MARIO_WATER_SUPER_JUMP_SPEED_THRESHOLD  = 40
OMM_MARIO_WATER_SUPER_JUMP_FRAMES           = 3
OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED     = 28
OMM_MARIO_METAL_WATER_LONG_JUMP_MIN_VEL     = OMM_MARIO_METAL_WATER_MAX_WALKING_SPEED / 4
OMM_MARIO_MAX_LOST_COINS                    = 10

---------------------
-- Cappy constants --
---------------------

---@api OMM_CAPPY_LIFETIME
---@section Cappy constants
---@type integer
---
---Cappy's maximum life time.
OMM_CAPPY_LIFETIME                          = 120
OMM_CAPPY_RETURN_VEL                        = 120
OMM_CAPPY_SLOWDOWN_FACTOR                   = 1.03
OMM_CAPPY_SLOWDOWN_POWER                    = 0.5

---@api OMM_CAPPY_HITBOX_RADIUS
---@section Cappy constants
---@type integer
---
---Cappy's hitbox radius.
OMM_CAPPY_HITBOX_RADIUS                     = 88

---@api OMM_CAPPY_HITBOX_HEIGHT
---@section Cappy constants
---@type integer
---
---Cappy's hitbox height.
OMM_CAPPY_HITBOX_HEIGHT                     = 128

---@api OMM_CAPPY_HITBOX_OFFSET
---@section Cappy constants
---@type integer
---
---Cappy's hitbox down offset.
OMM_CAPPY_HITBOX_OFFSET                     = 48

---@api OMM_CAPPY_WALL_RADIUS
---@section Cappy constants
---@type integer
---
---Cappy's wall hitbox radius.
OMM_CAPPY_WALL_RADIUS                       = 56
OMM_CAPPY_GFX_SCALE_X                       = 1.2
OMM_CAPPY_GFX_SCALE_Y                       = 1.1
OMM_CAPPY_GFX_SCALE_Z                       = 1.2
OMM_CAPPY_GFX_ANGLE_VEL                     = 0x2000
OMM_CAPPY_GFX_VANISH_ALPHA                  = 0x80
OMM_CAPPY_HOMING_VELOCITY                   = 90
OMM_CAPPY_HOMING_VELOCITY_COIN              = 105
OMM_CAPPY_HOMING_VELOCITY_SPIN              = 120
OMM_CAPPY_HOMING_DURATION                   = 5
OMM_CAPPY_HOMING_RANGE_MULT                 = 1.2
OMM_CAPPY_NUM_STEPS                         = 4

-------------------
-- Default throw --
-------------------

---@api OMM_CAPPY_BHV_DEFAULT_GROUND
---@section Cappy behaviors
---@type integer
---
---Cappy's default behavior on ground.
OMM_CAPPY_BHV_DEFAULT_GROUND                = 0

---@api OMM_CAPPY_BHV_DEFAULT_AIR
---@section Cappy behaviors
---@type integer
---
---Cappy's default behavior airborne.
OMM_CAPPY_BHV_DEFAULT_AIR                   = 1
OMM_CAPPY_BHV_DEFAULT_OFFSET                = 50
OMM_CAPPY_BHV_DEFAULT_VEL                   = 144
OMM_CAPPY_BHV_DEFAULT_CALL_BACK_START       = 10

-------------------
-- Upwards throw --
-------------------

---@api OMM_CAPPY_BHV_UPWARDS_GROUND
---@section Cappy behaviors
---@type integer
---
---Cappy's upward throw behavior on ground.
OMM_CAPPY_BHV_UPWARDS_GROUND                = 2

---@api OMM_CAPPY_BHV_UPWARDS_AIR
---@section Cappy behaviors
---@type integer
---
---Cappy's upward throw behavior airborne.
OMM_CAPPY_BHV_UPWARDS_AIR                   = 3
OMM_CAPPY_BHV_UPWARDS_OFFSET                = 40
OMM_CAPPY_BHV_UPWARDS_VEL                   = 80
OMM_CAPPY_BHV_UPWARDS_CALL_BACK_START       = 10

---------------------
-- Downwards throw --
---------------------

---@api OMM_CAPPY_BHV_DOWNWARDS_GROUND
---@section Cappy behaviors
---@type integer
---
---Cappy's downward throw behavior on ground.
OMM_CAPPY_BHV_DOWNWARDS_GROUND              = 4

---@api OMM_CAPPY_BHV_DOWNWARDS_AIR
---@section Cappy behaviors
---@type integer
---
---Cappy's downward throw behavior airborne.
OMM_CAPPY_BHV_DOWNWARDS_AIR                 = 5
OMM_CAPPY_BHV_DOWNWARDS_OFFSET              = 40
OMM_CAPPY_BHV_DOWNWARDS_VEL                 = 100
OMM_CAPPY_BHV_DOWNWARDS_CALL_BACK_START     = 10

----------------
-- Spin throw --
----------------

---@api OMM_CAPPY_BHV_SPIN_GROUND
---@section Cappy behaviors
---@type integer
---
---Cappy's spin throw behavior on ground.
OMM_CAPPY_BHV_SPIN_GROUND                   = 6

---@api OMM_CAPPY_BHV_SPIN_AIR
---@section Cappy behaviors
---@type integer
---
---Cappy's spin throw behavior airborne.
OMM_CAPPY_BHV_SPIN_AIR                      = 7
OMM_CAPPY_BHV_SPIN_OFFSET                   = 60
OMM_CAPPY_BHV_SPIN_RADIUS_MAX               = 240
OMM_CAPPY_BHV_SPIN_RADIUS_GROWTH            = 16
OMM_CAPPY_BHV_SPIN_ANGLE_VEL                = 0x1000
OMM_CAPPY_BHV_SPIN_CALL_BACK_START          = 16

------------------
-- Flying throw --
------------------

---@api OMM_CAPPY_BHV_FLYING
---@section Cappy behaviors
---@type integer
---
---Cappy's flying throw behavior with the wing cap.
OMM_CAPPY_BHV_FLYING                        = 8
OMM_CAPPY_BHV_FLYING_OFFSET                 = 30
OMM_CAPPY_BHV_FLYING_RADIUS_MAX             = 180
OMM_CAPPY_BHV_FLYING_RADIUS_GROWTH          = 12
OMM_CAPPY_BHV_FLYING_ANGLE_VEL              = 0x1000
OMM_CAPPY_BHV_FLYING_CALL_BACK_START        = 16

------------------------------
-- Cappy collision handlers --
------------------------------

OMM_CAPPY_COL_WALL_DEFAULT                  = 1
OMM_CAPPY_COL_WALL_FULL_STOP                = 2
OMM_CAPPY_COL_FLOOR_CHANGE_BEHAVIOR         = 1

------------
-- Events --
------------

OMM_CAPPY_EVENT_SPAWN                       = 1
OMM_CAPPY_EVENT_INIT                        = 2
OMM_CAPPY_EVENT_HOMING                      = 3
OMM_CAPPY_EVENT_RETURN                      = 4
OMM_CAPPY_EVENT_UNLOAD                      = 5
OMM_CAPPY_EVENT_BOUNCE                      = 6

------------------------
-- Stationary actions --
------------------------

---@api ACT_OMM_SPIN_GROUND
---@section Stationary actions
---@type integer
---
---Spin action on ground.
ACT_OMM_SPIN_GROUND                         = allocate_mario_action(ACT_GROUP_STATIONARY | ACT_FLAG_STATIONARY)

---@api ACT_OMM_SPIN_POUND_LAND
---@section Stationary actions
---@type integer
---
---Spin pound landing action.
ACT_OMM_SPIN_POUND_LAND                     = allocate_mario_action(ACT_GROUP_STATIONARY | ACT_FLAG_STATIONARY)

---@api ACT_OMM_FIRST_PERSON
---@section Stationary actions
---@type integer
---
---OMM camera first person action on ground.
ACT_OMM_FIRST_PERSON                        = allocate_mario_action(ACT_GROUP_STATIONARY | ACT_FLAG_STATIONARY | ACT_FLAG_ALLOW_FIRST_PERSON | ACT_FLAG_PAUSE_EXIT)

--------------------
-- Moving actions --
--------------------

---@api ACT_OMM_ROLL
---@section Moving actions
---@type integer
---
---Roll action on ground.
ACT_OMM_ROLL                                = allocate_mario_action(ACT_GROUP_MOVING | ACT_FLAG_MOVING | ACT_FLAG_SHORT_HITBOX)

---@api ACT_OMM_CAPPY_THROW_GROUND
---@section Moving actions
---@type integer
---
---Cappy throw action on ground.
ACT_OMM_CAPPY_THROW_GROUND                  = allocate_mario_action(ACT_GROUP_MOVING | ACT_FLAG_MOVING)

----------------------
-- Airborne actions --
----------------------

---@api ACT_OMM_GROUND_POUND_JUMP
---@section Airborne actions
---@type integer
---
---Ground pound jump action.
ACT_OMM_GROUND_POUND_JUMP                   = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_WALL_SLIDE
---@section Airborne actions
---@type integer
---
---Wall slide action.
ACT_OMM_WALL_SLIDE                          = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR)

---@api ACT_OMM_ROLL_AIR
---@section Airborne actions
---@type integer
---
---Roll action airborne.
ACT_OMM_ROLL_AIR                            = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_SHORT_HITBOX)

---@api ACT_OMM_SPIN_AIR
---@section Airborne actions
---@type integer
---
---Spin action airborne.
ACT_OMM_SPIN_AIR                            = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_SPIN_JUMP
---@section Airborne actions
---@type integer
---
---Spin jump action.
ACT_OMM_SPIN_JUMP                           = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_SPIN_POUND
---@section Airborne actions
---@type integer
---
---Spin pound action.
ACT_OMM_SPIN_POUND                          = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ATTACKING)

---@api ACT_OMM_MIDAIR_SPIN
---@section Airborne actions
---@type integer
---
---Mid-air spin action.
ACT_OMM_MIDAIR_SPIN                         = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_RAINBOW_SPIN
---@section Airborne actions
---@type integer
---
---Cappy rainbow spin action.
ACT_OMM_RAINBOW_SPIN                        = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_ATTACKING)

---@api ACT_OMM_FLYING
---@section Airborne actions
---@type integer
---
---Improved wing cap flying action.
ACT_OMM_FLYING                              = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_FLYING)

---@api ACT_OMM_CAPPY_THROW_AIRBORNE
---@section Airborne actions
---@type integer
---
---Cappy throw action airborne.
ACT_OMM_CAPPY_THROW_AIRBORNE                = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR)

---@api ACT_OMM_CAPPY_BOUNCE
---@section Airborne actions
---@type integer
---
---Cappy bounce action.
ACT_OMM_CAPPY_BOUNCE                        = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_CAPPY_VAULT
---@section Airborne actions
---@type integer
---
---Cappy vault action.
ACT_OMM_CAPPY_VAULT                         = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_AIR_KNOCKBACK
---@section Airborne actions
---@type integer
---
---Odyssey air knockback action.
ACT_OMM_AIR_KNOCKBACK                       = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_INVULNERABLE | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

-----------------------
-- Submerged actions --
-----------------------

---@api ACT_OMM_WATER_FIRST_PERSON
---@section Submerged actions
---@type integer
---
---OMM camera first person action underwater.
ACT_OMM_WATER_FIRST_PERSON                  = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_STATIONARY | ACT_FLAG_SWIMMING)

---@api ACT_OMM_WATER_GROUND_POUND
---@section Submerged actions
---@type integer
---
---Underwater ground pound action.
ACT_OMM_WATER_GROUND_POUND                  = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING)

---@api ACT_OMM_WATER_GROUND_POUND_LAND
---@section Submerged actions
---@type integer
---
---Underwater ground pound landing action.
ACT_OMM_WATER_GROUND_POUND_LAND             = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_INVULNERABLE) -- not ACT_FLAG_SWIMMING, so Mario can interact with underwater objects

---@api ACT_OMM_WATER_GROUND_POUND_JUMP
---@section Submerged actions
---@type integer
---
---Underwater ground pound jump action.
ACT_OMM_WATER_GROUND_POUND_JUMP             = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING)

---@api ACT_OMM_WATER_DASH
---@section Submerged actions
---@type integer
---
---Underwater dash action.
ACT_OMM_WATER_DASH                          = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING)

---@api ACT_OMM_CAPPY_THROW_WATER
---@section Submerged actions
---@type integer
---
---Cappy throw action underwater.
ACT_OMM_CAPPY_THROW_WATER                   = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING)

----------------------
-- Cutscene actions --
----------------------

---@api ACT_OMM_STAR_DANCE
---@section Cutscene actions
---@type integer
---
---Odyssey star dance action.
ACT_OMM_STAR_DANCE                          = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_STATIONARY | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_DEATH_DEFAULT
---@section Cutscene actions
---@type integer
---
---Odyssey default death sequence action.
ACT_OMM_DEATH_DEFAULT                       = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_STATIONARY | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_DEATH_WATER
---@section Cutscene actions
---@type integer
---
---Odyssey underwater death sequence action.
ACT_OMM_DEATH_WATER                         = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_SWIMMING | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_DEATH_FALL
---@section Cutscene actions
---@type integer
---
---Odyssey falling death sequence action.
ACT_OMM_DEATH_FALL                          = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_AIR | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_DEATH_FROZEN
---@section Cutscene actions
---@type integer
---
---Odyssey frozen death sequence action.
ACT_OMM_DEATH_FROZEN                        = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_SWIMMING | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_DEATH_EATEN_BY_BUBBA
---@section Cutscene actions
---@type integer
---
---Odyssey eaten death sequence action.
ACT_OMM_DEATH_EATEN_BY_BUBBA                = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_STATIONARY | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_DEATH_QUICKSAND
---@section Cutscene actions
---@type integer
---
---Odyssey quicksand death sequence action.
ACT_OMM_DEATH_QUICKSAND                     = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_STATIONARY | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_DEATH_SQUISHED
---@section Cutscene actions
---@type integer
---
---Odyssey squished death sequence action.
ACT_OMM_DEATH_SQUISHED                      = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_STATIONARY | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_TRANSITION_WF_TOWER
---@section Cutscene actions
---@type integer
---
---Whomp Fortress act transition action.
ACT_OMM_TRANSITION_WF_TOWER                 = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_STATIONARY | ACT_FLAG_INTANGIBLE)

---@api ACT_OMM_ENTER_WARP_PIPE
---@section Cutscene actions
---@type integer
---
---Warp pipe transition action.
ACT_OMM_ENTER_WARP_PIPE                     = allocate_mario_action(ACT_GROUP_CUTSCENE | ACT_FLAG_STATIONARY | ACT_FLAG_INTANGIBLE)

------------------------------
-- Metal underwater actions --
------------------------------

---@api ACT_OMM_METAL_WATER_IDLE
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal idle action.
ACT_OMM_METAL_WATER_IDLE                    = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_IDLE | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_FIRST_PERSON
---@section Metal underwater actions
---@type integer
---
---OMM camera first person underwater metal action.
ACT_OMM_METAL_WATER_FIRST_PERSON            = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_STATIONARY | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_WALKING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal walking action.
ACT_OMM_METAL_WATER_WALKING                 = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_MOVING)

---@api ACT_OMM_METAL_WATER_START_CROUCHING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal start crouching action.
ACT_OMM_METAL_WATER_START_CROUCHING         = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_SHORT_HITBOX | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_CROUCHING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal crouching action.
ACT_OMM_METAL_WATER_CROUCHING               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_SHORT_HITBOX | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_STOP_CROUCHING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal stop crounching action.
ACT_OMM_METAL_WATER_STOP_CROUCHING          = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_SHORT_HITBOX | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_START_CRAWLING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal start crawling action.
ACT_OMM_METAL_WATER_START_CRAWLING          = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_SHORT_HITBOX | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_CRAWLING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal crawling action.
ACT_OMM_METAL_WATER_CRAWLING                = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_SHORT_HITBOX | ACT_FLAG_MOVING)

---@api ACT_OMM_METAL_WATER_STOP_CRAWLING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal stop crawling action.
ACT_OMM_METAL_WATER_STOP_CRAWLING           = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_SHORT_HITBOX | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_JUMP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal jump action.
ACT_OMM_METAL_WATER_JUMP                    = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_JUMP_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal jump landing action.
ACT_OMM_METAL_WATER_JUMP_LAND               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_DOUBLE_JUMP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal double jump action.
ACT_OMM_METAL_WATER_DOUBLE_JUMP             = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal double jump landing action.
ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND        = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_TRIPLE_JUMP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal triple jump action.
ACT_OMM_METAL_WATER_TRIPLE_JUMP             = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal triple jump landing action.
ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND        = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_BACKFLIP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal backflip action.
ACT_OMM_METAL_WATER_BACKFLIP                = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_BACKFLIP_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal backflip landing action.
ACT_OMM_METAL_WATER_BACKFLIP_LAND           = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_SIDE_FLIP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal side flip action.
ACT_OMM_METAL_WATER_SIDE_FLIP               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_SIDE_FLIP_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal side flip landing action.
ACT_OMM_METAL_WATER_SIDE_FLIP_LAND          = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_LONG_JUMP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal long jump action.
ACT_OMM_METAL_WATER_LONG_JUMP               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_LONG_JUMP_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal long jump landing action.
ACT_OMM_METAL_WATER_LONG_JUMP_LAND          = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_FREEFALL
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal freefall action.
ACT_OMM_METAL_WATER_FREEFALL                = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_FREEFALL_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal freefall landing action.
ACT_OMM_METAL_WATER_FREEFALL_LAND           = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_WALL_SLIDE
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal wall slide action.
ACT_OMM_METAL_WATER_WALL_SLIDE              = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_WALL_KICK_AIR
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal wall kick action.
ACT_OMM_METAL_WATER_WALL_KICK_AIR           = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_PUNCHING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal punching action.
ACT_OMM_METAL_WATER_PUNCHING                = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_ATTACKING)

---@api ACT_OMM_METAL_WATER_JUMP_KICK
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal jump kick action.
ACT_OMM_METAL_WATER_JUMP_KICK               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR | ACT_FLAG_ATTACKING)

---@api ACT_OMM_METAL_WATER_DIVE
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal dive action.
ACT_OMM_METAL_WATER_DIVE                    = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR | ACT_FLAG_DIVING | ACT_FLAG_ATTACKING)

---@api ACT_OMM_METAL_WATER_GROUND_POUND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal ground pound action.
ACT_OMM_METAL_WATER_GROUND_POUND            = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR | ACT_FLAG_ATTACKING)

---@api ACT_OMM_METAL_WATER_GROUND_POUND_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal ground pound landing action.
ACT_OMM_METAL_WATER_GROUND_POUND_LAND       = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_ATTACKING)

---@api ACT_OMM_METAL_WATER_GROUND_POUND_LAND_STOP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal ground pound landing stop action.
ACT_OMM_METAL_WATER_GROUND_POUND_LAND_STOP  = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER)

---@api ACT_OMM_METAL_WATER_GROUND_POUND_JUMP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal ground pound jump action.
ACT_OMM_METAL_WATER_GROUND_POUND_JUMP       = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_BACKWARD_GROUND_KB
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal ground knockback action.
ACT_OMM_METAL_WATER_BACKWARD_GROUND_KB      = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_INVULNERABLE)

---@api ACT_OMM_METAL_WATER_BACKWARD_AIR_KB
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal air knockback action.
ACT_OMM_METAL_WATER_BACKWARD_AIR_KB         = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR | ACT_FLAG_INVULNERABLE)

---@api ACT_OMM_METAL_WATER_SPIN_GROUND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal spin action on ground.
ACT_OMM_METAL_WATER_SPIN_GROUND             = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_STATIONARY)

---@api ACT_OMM_METAL_WATER_SPIN_AIR
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal spin action airborne.
ACT_OMM_METAL_WATER_SPIN_AIR                = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_METAL_WATER_SPIN_JUMP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal spin jump action.
ACT_OMM_METAL_WATER_SPIN_JUMP               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

---@api ACT_OMM_METAL_WATER_SPIN_POUND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal spin pound action.
ACT_OMM_METAL_WATER_SPIN_POUND              = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR | ACT_FLAG_ATTACKING)

---@api ACT_OMM_METAL_WATER_SPIN_POUND_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal spin pound landing action.
ACT_OMM_METAL_WATER_SPIN_POUND_LAND         = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_STATIONARY)

---@api ACT_OMM_METAL_WATER_CAPPY_THROW_GROUND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal Cappy throw action on ground.
ACT_OMM_METAL_WATER_CAPPY_THROW_GROUND      = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_MOVING)

---@api ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal Cappy throw action airborne.
ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE    = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_CAPPY_BOUNCE
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal Cappy bounce action.
ACT_OMM_METAL_WATER_CAPPY_BOUNCE            = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_CAPPY_VAULT
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal Cappy vault action.
ACT_OMM_METAL_WATER_CAPPY_VAULT             = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_HOLD_IDLE
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal hold idle action.
ACT_OMM_METAL_WATER_HOLD_IDLE               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_HOLD_WALKING
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal hold walking action.
ACT_OMM_METAL_WATER_HOLD_WALKING            = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_MOVING)

---@api ACT_OMM_METAL_WATER_HOLD_JUMP
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal hold jump.
ACT_OMM_METAL_WATER_HOLD_JUMP               = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_HOLD_JUMP_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal hold jump landing action.
ACT_OMM_METAL_WATER_HOLD_JUMP_LAND          = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_STATIONARY | ACT_FLAG_PAUSE_EXIT)

---@api ACT_OMM_METAL_WATER_HOLD_FREEFALL
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal hold freefall action.
ACT_OMM_METAL_WATER_HOLD_FREEFALL           = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_AIR)

---@api ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND
---@section Metal underwater actions
---@type integer
---
---Odyssey underwater metal hold freefall landing action.
ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND      = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_METAL_WATER | ACT_FLAG_STATIONARY | ACT_FLAG_PAUSE_EXIT)

------------
-- Models --
------------

OMM_HOOK_RENDER_MARIO                       = 0x40
OMM_HOOK_RENDER_MARIOS_CAP                  = 0x41
OMM_HOOK_RENDER_MARIOS_WING_CAP             = 0x42
OMM_HOOK_RENDER_MARIOS_METAL_CAP            = 0x43
OMM_HOOK_RENDER_MARIOS_WINGED_METAL_CAP     = 0x44
OMM_HOOK_RENDER_LUIGI                       = 0x45
OMM_HOOK_RENDER_LUIGIS_CAP                  = 0x46
OMM_HOOK_RENDER_LUIGIS_WING_CAP             = 0x47
OMM_HOOK_RENDER_LUIGIS_METAL_CAP            = 0x48
OMM_HOOK_RENDER_LUIGIS_WINGED_METAL_CAP     = 0x49
OMM_HOOK_RENDER_TOAD                        = 0x4A
OMM_HOOK_RENDER_TOADS_CAP                   = 0x4B
OMM_HOOK_RENDER_TOADS_WING_CAP              = 0x4C
OMM_HOOK_RENDER_TOADS_METAL_CAP             = 0x4D
OMM_HOOK_RENDER_TOADS_WING_CAP              = 0x4E
OMM_HOOK_RENDER_WALUIGI                     = 0x4F
OMM_HOOK_RENDER_WALUIGIS_CAP                = 0x50
OMM_HOOK_RENDER_WALUIGIS_WING_CAP           = 0x51
OMM_HOOK_RENDER_WALUIGIS_METAL_CAP          = 0x52
OMM_HOOK_RENDER_WALUIGIS_WINGED_METAL_CAP   = 0x53
OMM_HOOK_RENDER_WARIO                       = 0x54
OMM_HOOK_RENDER_WARIOS_CAP                  = 0x55
OMM_HOOK_RENDER_WARIOS_WING_CAP             = 0x56
OMM_HOOK_RENDER_WARIOS_METAL_CAP            = 0x57
OMM_HOOK_RENDER_WARIOS_WINGED_METAL_CAP     = 0x58
OMM_HOOK_RENDER_MODEL_ID                    = 0x7F
OMM_HOOK_RENDER_ANIMATIONS                  = 0x80

------------------
-- Contributors --
------------------

OMM_CONTRIBUTOR_NONE                        = 0x00
OMM_CONTRIBUTOR_PEACHY_PEACH                = 0xC1
OMM_CONTRIBUTOR_ISAAC                       = 0xC2
OMM_CONTRIBUTOR_PRINCE_FRIZZY               = 0xC3
OMM_CONTRIBUTOR_MYSTER_D                    = 0xC4
OMM_CONTRIBUTOR_JOKER_FACTOR                = 0xC5

----------------
-- Animations --
----------------

MARIO_ANIM_OMM_MIN                          = 0xF0

---@api MARIO_ANIM_OMM_CAPPY_VAULT
---@section Animations
---@type integer
---
---Odyssey Cappy vault animation.
MARIO_ANIM_OMM_CAPPY_VAULT                  = MARIO_ANIM_OMM_MIN + 1

---@api MARIO_ANIM_OMM_CAPPY_UP_THROW
---@section Animations
---@type integer
---
---Odyssey Cappy upward throw animation.
MARIO_ANIM_OMM_CAPPY_UP_THROW               = MARIO_ANIM_OMM_MIN + 2

---@api MARIO_ANIM_OMM_CAPPY_DOWN_THROW
---@section Animations
---@type integer
---
---Odyssey Cappy downward throw animation.
MARIO_ANIM_OMM_CAPPY_DOWN_THROW             = MARIO_ANIM_OMM_MIN + 3

---@api MARIO_ANIM_OMM_CAPPY_SPIN_THROW
---@section Animations
---@type integer
---
---Odyssey Cappy spin throw animation.
MARIO_ANIM_OMM_CAPPY_SPIN_THROW             = MARIO_ANIM_OMM_MIN + 4

---@api MARIO_ANIM_OMM_CAPPY_THROW
---@section Animations
---@type integer
---
---Odyssey Cappy regular throw animation.
MARIO_ANIM_OMM_CAPPY_THROW                  = MARIO_ANIM_OMM_MIN + 5

---@api MARIO_ANIM_OMM_CAPPY_RAINBOW_SPIN
---@section Animations
---@type integer
---
---Odyssey Cappy rainbow spin animation.
MARIO_ANIM_OMM_CAPPY_RAINBOW_SPIN           = MARIO_ANIM_OMM_MIN + 6

---@api MARIO_ANIM_OMM_DROWN
---@section Animations
---@type integer
---
---Odyssey drowning animation.
MARIO_ANIM_OMM_DROWN                        = MARIO_ANIM_OMM_MIN + 7

---@api MARIO_ANIM_OMM_DEATH
---@section Animations
---@type integer
---
---Odyssey default death animation.
MARIO_ANIM_OMM_DEATH                        = MARIO_ANIM_OMM_MIN + 8

---@api MARIO_ANIM_OMM_FREEZE
---@section Animations
---@type integer
---
---Odyssey freezing death animation.
MARIO_ANIM_OMM_FREEZE                       = MARIO_ANIM_OMM_MIN + 9

---@api MARIO_ANIM_OMM_STARDANCE
---@section Animations
---@type integer
---
---Odyssey star dance animation.
MARIO_ANIM_OMM_STARDANCE                    = MARIO_ANIM_OMM_MIN + 10

------------
-- Camera --
------------

---@api OMM_CAMERA_MODE_8_DIR
---@section Camera modes
---@type integer
---
---OMM camera 8-directions mode.
OMM_CAMERA_MODE_8_DIR                       = 1

---@api OMM_CAMERA_MODE_16_DIR
---@section Camera modes
---@type integer
---
---OMM camera 16-directions mode.
OMM_CAMERA_MODE_16_DIR                      = 2

---@api OMM_CAMERA_MODE_INFINITE
---@section Camera modes
---@type integer
---
---OMM camera free rotation mode.
OMM_CAMERA_MODE_INFINITE                    = 3
OMM_CAMERA_MODE_COUNT                       = 3

---@api OMM_CAMERA_DIST_MODE_LOWEST
---@section Camera dist modes
---@type integer
---
---OMM camera lowest distance mode.
OMM_CAMERA_DIST_MODE_LOWEST                 = 1

---@api OMM_CAMERA_DIST_MODE_LOW
---@section Camera dist modes
---@type integer
---
---OMM camera low distance mode.
OMM_CAMERA_DIST_MODE_LOW                    = 2

---@api OMM_CAMERA_DIST_MODE_MEDIUM
---@section Camera dist modes
---@type integer
---
---OMM camera medium distance mode.
OMM_CAMERA_DIST_MODE_MEDIUM                 = 3

---@api OMM_CAMERA_DIST_MODE_HIGH
---@section Camera dist modes
---@type integer
---
---OMM camera high distance mode.
OMM_CAMERA_DIST_MODE_HIGH                   = 4

---@api OMM_CAMERA_DIST_MODE_HIGHER
---@section Camera dist modes
---@type integer
---
---OMM camera higher distance mode.
OMM_CAMERA_DIST_MODE_HIGHER                 = 5

---@api OMM_CAMERA_DIST_MODE_HIGHEST
---@section Camera dist modes
---@type integer
---
---OMM camera highest distance mode.
OMM_CAMERA_DIST_MODE_HIGHEST                = 6
OMM_CAMERA_MODE_MAX_FRAMES                  = 15
OMM_CAMERA_FP_MIN_FRAMES                    = 6

--------------
-- Settings --
--------------

OMM_SETTING_ON                              = 1
OMM_SETTING_OFF                             = 0

---@api OMM_SETTING_MOVESET
---@section Settings
---@type string
---
---Moveset type.
OMM_SETTING_MOVESET                         = "moveset"

---@api OMM_SETTING_MOVESET_CLASSIC
---@section Settings Moveset values
---@type integer
---
---Classic SM64 moveset.
OMM_SETTING_MOVESET_CLASSIC                 = 0

---@api OMM_SETTING_MOVESET_ODYSSEY
---@section Settings Moveset values
---@type integer
---
---Modern Odyssey moveset.
OMM_SETTING_MOVESET_ODYSSEY                 = 1

---@api OMM_SETTING_CAPPY
---@section Settings
---@type string
---
---Cappy behavior towards players.
OMM_SETTING_CAPPY                           = "cappy"

---@api OMM_SETTING_CAPPY_NONE
---@section Settings Cappy values
---@type integer
---
---No Cappy.
OMM_SETTING_CAPPY_NONE                      = 0

---@api OMM_SETTING_CAPPY_PLAYER
---@section Settings Cappy values
---@type integer
---
---Cappy does not interact with other players.
OMM_SETTING_CAPPY_PLAYER                    = 1

---@api OMM_SETTING_CAPPY_BOUNCE
---@section Settings Cappy values
---@type integer
---
---Cappy makes other players bounce.
OMM_SETTING_CAPPY_BOUNCE                    = 2

---@api OMM_SETTING_CAPPY_DAMAGE
---@section Settings Cappy values
---@type integer
---
---Cappy damages other players.
OMM_SETTING_CAPPY_DAMAGE                    = 3

---@api OMM_SETTING_PLAYER
---@section Settings
---@type string
---
---Player interactions.
OMM_SETTING_PLAYER                          = "player"

---@api OMM_SETTING_PLAYER_NONE
---@section Settings Player interactions values
---@type integer
---
---No interaction between players.
OMM_SETTING_PLAYER_NONE                     = PLAYER_INTERACTIONS_NONE

---@api OMM_SETTING_PLAYER_SOLID
---@section Settings Player interactions values
---@type integer
---
---Players are solid but there is no friendly fire.
OMM_SETTING_PLAYER_SOLID                    = PLAYER_INTERACTIONS_SOLID

---@api OMM_SETTING_PLAYER_PVP
---@section Settings Player interactions values
---@type integer
---
---Players can damage other players.
OMM_SETTING_PLAYER_PVP                      = PLAYER_INTERACTIONS_PVP

---@api OMM_SETTING_DAMAGE
---@section Settings
---@type string
---
---Cappy damage and knockback values.
OMM_SETTING_DAMAGE                          = "damage"

---@api OMM_SETTING_DAMAGE_WEAK
---@section Settings Damage values
---@type integer
---
---Weak damage and knockback (1 damage per hit).
OMM_SETTING_DAMAGE_WEAK                     = 10

---@api OMM_SETTING_DAMAGE_MEDIUM
---@section Settings Damage values
---@type integer
---
---Medium damage and knockback (2 damage per hit).
OMM_SETTING_DAMAGE_MEDIUM                   = 25

---@api OMM_SETTING_DAMAGE_HIGH
---@section Settings Damage values
---@type integer
---
---High damage and knockback (3 damage per hit).
OMM_SETTING_DAMAGE_HIGH                     = 60

---@api OMM_SETTING_STARS
---@section Settings
---@type string
---
---Star collection.
OMM_SETTING_STARS                           = "stars"

---@api OMM_SETTING_STARS_CLASSIC
---@section Settings Stars values
---@type integer
---
---Players leave the level after collecting a star.
OMM_SETTING_STARS_CLASSIC                   = 0

---@api OMM_SETTING_STARS_ODYSSEY
---@section Settings Stars values
---@type integer
---
---Players stay in the level after collecting a star.
OMM_SETTING_STARS_ODYSSEY                   = 1

---@api OMM_SETTING_STARS_NON_STOP
---@section Settings Stars values
---@type integer
---
---Players are not interrupted by the star collection cutscene.
OMM_SETTING_STARS_NON_STOP                  = 2

---@api OMM_SETTING_POWER_UPS
---@section Settings
---@type string
---
---Power-ups type.
OMM_SETTING_POWER_UPS                       = "powerups"

---@api OMM_SETTING_POWER_UPS_CLASSIC
---@section Settings Power-up values
---@type integer
---
---Classic power-ups.
OMM_SETTING_POWER_UPS_CLASSIC               = 0

---@api OMM_SETTING_POWER_UPS_IMPROVED
---@section Settings Power-up values
---@type integer
---
---Improved power-ups. Last longer and grant additional effects.
OMM_SETTING_POWER_UPS_IMPROVED              = 1

---@api OMM_SETTING_BUBBLE
---@section Settings
---@type string
---
---Bubble availability.
OMM_SETTING_BUBBLE                          = "bubble"

---@api OMM_SETTING_BUBBLE_ON
---@section Settings Bubble values
---@type integer
---
---Bubbles on death are available.
OMM_SETTING_BUBBLE_ON                       = OMM_SETTING_ON

---@api OMM_SETTING_BUBBLE_OFF
---@section Settings Bubble values
---@type integer
---
---No bubble on death.
OMM_SETTING_BUBBLE_OFF                      = OMM_SETTING_OFF

---@api OMM_SETTING_ANIMS
---@section Settings
---@type string
---
---Mario animations.
OMM_SETTING_ANIMS                           = "anims"

---@api OMM_SETTING_ANIMS_ON
---@section Settings Anims values
---@type integer
---
---Play custom animations for some actions.
OMM_SETTING_ANIMS_ON                        = OMM_SETTING_ON

---@api OMM_SETTING_ANIMS_OFF
---@section Settings Anims values
---@type integer
---
---Never play custom animations.
OMM_SETTING_ANIMS_OFF                       = OMM_SETTING_OFF

---@api OMM_SETTING_HUD
---@section Settings
---@type string
---
---HUD behavior.
OMM_SETTING_HUD                             = "hud"

---@api OMM_SETTING_HUD_CLASSIC
---@section Settings HUD values
---@type integer
---
---Classic HUD.
OMM_SETTING_HUD_CLASSIC                     = 0

---@api OMM_SETTING_HUD_ODYSSEY
---@section Settings HUD values
---@type integer
---
---Odyssey style HUD.
OMM_SETTING_HUD_ODYSSEY                     = 1

---@api OMM_SETTING_HUD_VANISHING
---@section Settings HUD values
---@type integer
---
---Odyssey style HUD that vanishes when the player is moving.
OMM_SETTING_HUD_VANISHING                   = 2

---@api OMM_SETTING_HUD_NONE
---@section Settings HUD values
---@type integer
---
---No HUD.
OMM_SETTING_HUD_NONE                        = 3

---@api OMM_SETTING_HUD_SIZE
---@section Settings
---@type string
---
---HUD size.
OMM_SETTING_HUD_SIZE                        = "size"

---@api OMM_SETTING_HUD_SIZE_SMALLEST
---@section Settings HUD sizes
---@type integer
---
---Smallest HUD size.
OMM_SETTING_HUD_SIZE_SMALLEST               = 0

---@api OMM_SETTING_HUD_SIZE_SMALLER
---@section Settings HUD sizes
---@type integer
---
---Smaller HUD size.
OMM_SETTING_HUD_SIZE_SMALLER                = 1

---@api OMM_SETTING_HUD_SIZE_SMALL
---@section Settings HUD sizes
---@type integer
---
---Small HUD size.
OMM_SETTING_HUD_SIZE_SMALL                  = 2

---@api OMM_SETTING_HUD_SIZE_MEDIUM
---@section Settings HUD sizes
---@type integer
---
---Medium HUD size.
OMM_SETTING_HUD_SIZE_MEDIUM                 = 3

---@api OMM_SETTING_HUD_SIZE_LARGE
---@section Settings HUD sizes
---@type integer
---
---Large HUD size.
OMM_SETTING_HUD_SIZE_LARGE                  = 4

---@api OMM_SETTING_HUD_SIZE_LARGER
---@section Settings HUD sizes
---@type integer
---
---Larger HUD size.
OMM_SETTING_HUD_SIZE_LARGER                 = 5

---@api OMM_SETTING_HUD_SIZE_LARGEST
---@section Settings HUD sizes
---@type integer
---
---Largest HUD size.
OMM_SETTING_HUD_SIZE_LARGEST                = 6

---@api OMM_SETTING_COLORED_STARS
---@section Settings
---@type string
---
---Colored stars.
OMM_SETTING_COLORED_STARS                   = "color"

---@api OMM_SETTING_COLORED_STARS_ON
---@section Settings Colored stars values
---@type integer
---
---Enable colored stars.
OMM_SETTING_COLORED_STARS_ON                = OMM_SETTING_ON

---@api OMM_SETTING_COLORED_STARS_OFF
---@section Settings Colored stars values
---@type integer
---
---Disable colored stars.
OMM_SETTING_COLORED_STARS_OFF               = OMM_SETTING_OFF

---@api OMM_SETTING_CAMERA
---@section Settings
---@type string
---
---OMM camera.
OMM_SETTING_CAMERA                          = "camera"

---@api OMM_SETTING_CAMERA_ON
---@section Settings Camera values
---@type integer
---
---Enable OMM camera.
OMM_SETTING_CAMERA_ON                       = OMM_SETTING_ON

---@api OMM_SETTING_CAMERA_OFF
---@section Settings Camera values
---@type integer
---
---Disable OMM camera.
OMM_SETTING_CAMERA_OFF                      = OMM_SETTING_OFF

---@api OMM_SETTING_BUTTON_CAPPY
---@section Settings
---@type string
---
---Cappy button.
OMM_SETTING_BUTTON_CAPPY                    = "buttons_cappy"

---@api OMM_SETTING_BUTTON_SPIN
---@section Settings
---@type string
---
---Spin button.
OMM_SETTING_BUTTON_SPIN                     = "buttons_spin"

---@api OMM_SETTING_BUTTON_RADAR
---@section Settings
---@type string
---
---Objects radar button.
OMM_SETTING_BUTTON_RADAR                    = "buttons_radar"

---@api OMM_SETTING_BUTTON_SETTINGS
---@section Settings
---@type string
---
---Settings menu button.
OMM_SETTING_BUTTON_SETTINGS                 = "buttons_settings"

---@api OMM_SETTING_BUTTON_STARS
---@section Settings
---@type string
---
---Stars display button.
OMM_SETTING_BUTTON_STARS                    = "buttons_stars"

--------------
-- Features --
--------------

---@api OMM_FEATURE_ODYSSEY_STAR_DANCE
---@section Features
---@type string
---
---Play the Odyssey star dance when collecting a star.
OMM_FEATURE_ODYSSEY_STAR_DANCE              = "odysseyStarDance"

---@api OMM_FEATURE_ODYSSEY_DEATH
---@section Features
---@type string
---
---Play the Odyssey death sequence when Mario dies.
OMM_FEATURE_ODYSSEY_DEATH                   = "odysseyDeath"

---@api OMM_FEATURE_INFINITE_LIVES
---@section Features
---@type string
---
---Enable infinite lives, disabling Game Over.
OMM_FEATURE_INFINITE_LIVES                  = "infiniteLives"

---@api OMM_FEATURE_LOST_COINS
---@section Features
---@type string
---
---Drop a maximum of 10 coins on death, that can be collected when returning to the level.
OMM_FEATURE_LOST_COINS                      = "lostCoins"

---@api OMM_FEATURE_SPIN_SHORTCUT
---@section Features
---@type string
---
---Hold the `(Y)` button to start spinning.
OMM_FEATURE_SPIN_SHORTCUT                   = "spinShortcut"

---@api OMM_FEATURE_TRUE_NON_STOP
---@section Features
---@type string
---
---When available, makes all stars of a level collectable without having to change the current act.
OMM_FEATURE_TRUE_NON_STOP                   = "trueNonStop"

---@api OMM_FEATURE_STARS_DISPLAY
---@section Features
---@type string
---
---Display stars per level. Access the global stars screen by holding the `[L]` trigger in the pause menu or using the command `/stars`.
OMM_FEATURE_STARS_DISPLAY                   = "starsDisplay"

---@api OMM_FEATURE_POWER_UPS_GFX
---@section Features
---@type string
---
---Enable graphical effects on improved power-ups.
OMM_FEATURE_POWER_UPS_GFX                   = "powerupsGfx"

-------------------
-- World updates --
-------------------

---@api OMM_WORLD_UPDATE_STARS_CLASSIC
---@section Register rom-hack
---@type integer
---
---World update that runs only on Classic Star collection setting.
OMM_WORLD_UPDATE_STARS_CLASSIC              = (1 << OMM_SETTING_STARS_CLASSIC)

---@api OMM_WORLD_UPDATE_STARS_ODYSSEY
---@section Register rom-hack
---@type integer
---
---World update that runs only on Odyssey Star collection setting.
OMM_WORLD_UPDATE_STARS_ODYSSEY              = (1 << OMM_SETTING_STARS_ODYSSEY)

---@api OMM_WORLD_UPDATE_STARS_NON_STOP
---@section Register rom-hack
---@type integer
---
---World update that runs only on Non-Stop Star collection setting.
OMM_WORLD_UPDATE_STARS_NON_STOP             = (1 << OMM_SETTING_STARS_NON_STOP)

---@api OMM_WORLD_UPDATE_NOT_CLASSIC
---@section Register rom-hack
---@type integer
---
---World update that runs only on Odyssey and Non-Stop Star collection settings.
OMM_WORLD_UPDATE_NOT_CLASSIC                = (OMM_WORLD_UPDATE_STARS_ODYSSEY | OMM_WORLD_UPDATE_STARS_NON_STOP)

---@api OMM_WORLD_UPDATE_ALWAYS
---@section Register rom-hack
---@type integer
---
---World update that always runs.
OMM_WORLD_UPDATE_ALWAYS                     = (OMM_WORLD_UPDATE_STARS_CLASSIC | OMM_WORLD_UPDATE_STARS_ODYSSEY | OMM_WORLD_UPDATE_STARS_NON_STOP)

-----------
-- Menus --
-----------

OMM_MENU_INPUT_UP                           = 0x80000
OMM_MENU_INPUT_DOWN                         = 0x40000
OMM_MENU_INPUT_LEFT                         = 0x10000
OMM_MENU_INPUT_RIGHT                        = 0x20000
OMM_MENU_SOUND_MOVE                         = (SOUND_MENU_CHANGE_SELECT | 0xFF00)
OMM_MENU_SOUND_NOPE                         = (SOUND_MENU_CAMERA_BUZZ | 0xFF00)
OMM_MENU_SOUND_DONE                         = (SOUND_MENU_MARIO_CASTLE_WARP2 | 0xFF00)
OMM_MENU_MAX_LINES                          = 9

----------------------
-- Star menu states --
----------------------

OMM_STARS_MENU_CLOSED                       = 0
OMM_STARS_MENU_OPEN                         = 1
OMM_STARS_MENU_PAUSE                        = 2

------------------
-- Event sounds --
------------------

OMM_SOUND_EVENT_DEATH_MARIO                 = audio_sample_load("sound/omm_sound_event_death_mario_1.ogg")
OMM_SOUND_EVENT_DEATH_MARIO_WATER           = audio_sample_load("sound/omm_sound_event_death_mario_2.ogg")
OMM_SOUND_EVENT_DEATH_MARIO_FALL            = audio_sample_load("sound/omm_sound_event_death_mario_3.ogg")
OMM_SOUND_EVENT_DEATH_LUIGI                 = audio_sample_load("sound/omm_sound_event_death_luigi_1.ogg")
OMM_SOUND_EVENT_DEATH_LUIGI_WATER           = audio_sample_load("sound/omm_sound_event_death_luigi_2.ogg")
OMM_SOUND_EVENT_DEATH_LUIGI_FALL            = audio_sample_load("sound/omm_sound_event_death_luigi_3.ogg")
OMM_SOUND_EVENT_DEATH_WARIO                 = audio_sample_load("sound/omm_sound_event_death_wario_1.ogg")
OMM_SOUND_EVENT_DEATH_WARIO_WATER           = audio_sample_load("sound/omm_sound_event_death_wario_2.ogg")
OMM_SOUND_EVENT_DEATH_WARIO_FALL            = audio_sample_load("sound/omm_sound_event_death_wario_3.ogg")

-------------------
-- Effect sounds --
-------------------

OMM_SOUND_EFFECT_MIDAIR_SPIN                = audio_sample_load("sound/omm_sound_effect_midair_spin.ogg")

----------------------
-- Default settings --
----------------------
--- Stars: Odyssey or Non-Stop
--- Moveset: Odyssey
--- Cappy: Bounce
--- Power-ups: Improved
--- Anims: On
--- HUD: Vanishing
--- Colored Stars: On
--- Camera: On

gServerSettings.stayInLevelAfterStar        = math.max(OMM_SETTING_STARS_ODYSSEY, gServerSettings.stayInLevelAfterStar)
OMM_SETTING_MOVESET_DEFAULT                 = OMM_SETTING_MOVESET_ODYSSEY
OMM_SETTING_CAPPY_DEFAULT                   = OMM_SETTING_CAPPY_BOUNCE
OMM_SETTING_POWER_UPS_DEFAULT               = OMM_SETTING_POWER_UPS_IMPROVED
OMM_SETTING_ANIMS_DEFAULT                   = OMM_SETTING_ANIMS_ON
OMM_SETTING_HUD_DEFAULT                     = OMM_SETTING_HUD_VANISHING
OMM_SETTING_COLORED_STARS_DEFAULT           = OMM_SETTING_COLORED_STARS_ON
OMM_SETTING_CAMERA_DEFAULT                  = OMM_SETTING_CAMERA_ON

---------------
-- Star glow --
---------------

OMM_STAR_GLOW_RADIUS_IN                     = 32
OMM_STAR_GLOW_RADIUS_OUT                    = 128
OMM_STAR_GLOW_ALPHA_IN                      = 0xDC
OMM_STAR_GLOW_ALPHA_OUT                     = 0x00
OMM_STAR_GLOW_NUM_POINTS                    = 16
OMM_STAR_GLOW_DURATION                      = 15

---------------
-- Star rays --
---------------

OMM_STAR_NUM_RAYS                           = 6
OMM_STAR_RAY_RADIUS_MIN                     = 150
OMM_STAR_RAY_RADIUS_MAX                     = 240
OMM_STAR_RAY_DELTA_ANGLE_MIN                = 0x0200
OMM_STAR_RAY_DELTA_ANGLE_MAX                = 0x0800
OMM_STAR_RAY_ALPHA_MIN                      = 0x80
OMM_STAR_RAY_ALPHA_MAX                      = 0xFF
OMM_STAR_RAY_DURATION_MIN                   = 24
OMM_STAR_RAY_DURATION_MAX                   = 48
