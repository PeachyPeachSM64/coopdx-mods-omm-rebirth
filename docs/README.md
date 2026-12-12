# OMM Rebirth API documentation


This document describes the capabilities of the OMM Rebirth API.

The following fields are defined when OMM Rebirth has finished loading.<br>
Always use the API inside hooks, as its full availability is ensured as soon as `HOOK_ON_MODS_LOADED` runs.

| Field | Description |
| --- | --- |
| `_G.OmmEnabled` | Always `true`. Check this value to know if the API is available or not. |
| `_G.OmmVersion` | OMM Rebirth version as a string, e.g. `Rebirth 2.0`. |
| `_G.OmmGame` | The game currently registered and loaded, e.g. `Super Mario 64`.<br>When an unregistered rom-hack is loaded, this value is `Rom-hack`. |
| `_G.OmmApi` | The entry point of the API functions. |

<br>

**Table of contents**

- [Cappy](#cappy)
  - [Constants](#constants)
  - [Behaviors](#behaviors)
- [Actions](#actions)
  - [Stationary](#stationary)
  - [Moving](#moving)
  - [Airborne](#airborne)
  - [Submerged](#submerged)
  - [Cutscene](#cutscene)
  - [Metal underwater](#metal-underwater)
- [Animations](#animations)
- [OMM Camera](#omm-camera)
  - [Camera modes](#camera-modes)
  - [Camera dist modes](#camera-dist-modes)
- [Settings](#settings)
  - [Moveset values](#moveset-values)
  - [Cappy values](#cappy-values)
  - [Player interactions values](#player-interactions-values)
  - [Damage values](#damage-values)
  - [Stars values](#stars-values)
  - [Power-up values](#power-up-values)
  - [Bubble values](#bubble-values)
  - [Anims values](#anims-values)
  - [HUD values](#hud-values)
  - [HUD sizes](#hud-sizes)
  - [Colored stars values](#colored-stars-values)
  - [Camera values](#camera-values)
- [Features](#features)
- [Level values](#level-values)
- [Register a rom-hack](#register-a-rom-hack)
- [Hooks](#hooks)


---

# Cappy


For each MarioState corresponds a Cappy object.<br>
Cappy can be retrieved by calling the function `_G.OmmApi.omm_cappy_get_object(m)`, where `m` is the MarioState.

Cappy uses regular object fields, which are described here:
| Field | Type | Description |
| --- | --- | --- |
| `oAction` | `integer` | Mario's global index + 1 |
| `oSubAction` | `integer` | Spawned (`1` = True, `0` = False) |
| `oTimer` | `integer` | Timer, can be negative, Cappy is invisible if negative |
| `oUnkBC` | `integer` | Timestamp |
| `oPosX`, `oPosY`, `oPosZ` | `number` | Position |
| `oVelX`, `oVelY`, `oVelZ` | `number` | Velocity |
| `oMoveAngleYaw` | `integer` | Direction |
| `oBehParams2ndByte` | `integer` | [Behavior](#behaviors) |
| `oCapUnkF4` | `integer` | Bounced (`1` = True, `0` = False) |
| `oCapUnkF8` | `integer` | Special state:<br>- `0`: None<br>- `1`: Interacted with Mario<br>- `2`: Homing attack |
| `oDragStrength` | `number` | Throw strength (ranges from `0` to `4`) |

<br>


### `omm_cappy_get_object`

**Function:** `_G.OmmApi.omm_cappy_get_object`

Returns the `cappy` object corresponding to the MarioState `m`.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `m` | `MarioState` | Mario state. |

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `cappy` | `Object\|nil` | Cappy object. |

**Usage:**

```lua
local cappy = _G.OmmApi.omm_cappy_get_object(m)
```

<br>


### `omm_cappy_find_target`

**Function:** `_G.OmmApi.omm_cappy_find_target`

Find and returns the nearest `target` object from position `origin` with a maximum distance of `distmax`, using MarioState `m`. Objects towards `direction` are more likely to be targeted.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `m` | `MarioState` | Mario state. |
| `origin` | `Vec3f` | Cappy's origin position. |
| `direction` | `Vec3f` | Targeting direction. If not zero, objects in the direction of that parameter are more likely to be targeted. |
| `distmax` | `number` | Maximum distance from Cappy. |

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `target` | `Object\|nil` | Target object. |

**Usage:**

```lua
local target = _G.OmmApi.omm_cappy_find_target(m, origin, direction, distmax)
```

<br>


### `omm_cappy_return_to_mario`

**Function:** `_G.OmmApi.omm_cappy_return_to_mario`

Using MarioState `m`, tells the `cappy` object to return to his Mario.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `m` | `MarioState` | Mario state. |
| `cappy` | `Object` | Cappy object. |

**Usage:**

```lua
_G.OmmApi.omm_cappy_return_to_mario(m, cappy)
```

<br>


### `omm_cappy_bounce_back`

**Function:** `_G.OmmApi.omm_cappy_bounce_back`

Using MarioState `m`, tells the `cappy` object to bounce back and return to his Mario.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `m` | `MarioState` | Mario state. |
| `cappy` | `Object` | Cappy object. |

**Usage:**

```lua
_G.OmmApi.omm_cappy_bounce_back(m, cappy)
```

<br>

## Constants


### `OMM_CAPPY_LIFETIME`

**Constant:** `OMM_CAPPY_LIFETIME`

Type: `integer`

Cappy's maximum life time.


<br>


### `OMM_CAPPY_HITBOX_RADIUS`

**Constant:** `OMM_CAPPY_HITBOX_RADIUS`

Type: `integer`

Cappy's hitbox radius.


<br>


### `OMM_CAPPY_HITBOX_HEIGHT`

**Constant:** `OMM_CAPPY_HITBOX_HEIGHT`

Type: `integer`

Cappy's hitbox height.


<br>


### `OMM_CAPPY_HITBOX_OFFSET`

**Constant:** `OMM_CAPPY_HITBOX_OFFSET`

Type: `integer`

Cappy's hitbox down offset.


<br>


### `OMM_CAPPY_WALL_RADIUS`

**Constant:** `OMM_CAPPY_WALL_RADIUS`

Type: `integer`

Cappy's wall hitbox radius.


<br>

## Behaviors


### `OMM_CAPPY_BHV_DEFAULT_GROUND`

**Constant:** `OMM_CAPPY_BHV_DEFAULT_GROUND`

Type: `integer`

Cappy's default behavior on ground.


<br>


### `OMM_CAPPY_BHV_DEFAULT_AIR`

**Constant:** `OMM_CAPPY_BHV_DEFAULT_AIR`

Type: `integer`

Cappy's default behavior airborne.


<br>


### `OMM_CAPPY_BHV_UPWARDS_GROUND`

**Constant:** `OMM_CAPPY_BHV_UPWARDS_GROUND`

Type: `integer`

Cappy's upward throw behavior on ground.


<br>


### `OMM_CAPPY_BHV_UPWARDS_AIR`

**Constant:** `OMM_CAPPY_BHV_UPWARDS_AIR`

Type: `integer`

Cappy's upward throw behavior airborne.


<br>


### `OMM_CAPPY_BHV_DOWNWARDS_GROUND`

**Constant:** `OMM_CAPPY_BHV_DOWNWARDS_GROUND`

Type: `integer`

Cappy's downward throw behavior on ground.


<br>


### `OMM_CAPPY_BHV_DOWNWARDS_AIR`

**Constant:** `OMM_CAPPY_BHV_DOWNWARDS_AIR`

Type: `integer`

Cappy's downward throw behavior airborne.


<br>


### `OMM_CAPPY_BHV_SPIN_GROUND`

**Constant:** `OMM_CAPPY_BHV_SPIN_GROUND`

Type: `integer`

Cappy's spin throw behavior on ground.


<br>


### `OMM_CAPPY_BHV_SPIN_AIR`

**Constant:** `OMM_CAPPY_BHV_SPIN_AIR`

Type: `integer`

Cappy's spin throw behavior airborne.


<br>


### `OMM_CAPPY_BHV_FLYING`

**Constant:** `OMM_CAPPY_BHV_FLYING`

Type: `integer`

Cappy's flying throw behavior with the wing cap.


<br>


---

# Actions

## Stationary


### `ACT_OMM_SPIN_GROUND`

**Constant:** `ACT_OMM_SPIN_GROUND`

Type: `integer`

Spin action on ground.


<br>


### `ACT_OMM_SPIN_POUND_LAND`

**Constant:** `ACT_OMM_SPIN_POUND_LAND`

Type: `integer`

Spin pound landing action.


<br>


### `ACT_OMM_FIRST_PERSON`

**Constant:** `ACT_OMM_FIRST_PERSON`

Type: `integer`

OMM camera first person action on ground.


<br>

## Moving


### `ACT_OMM_ROLL`

**Constant:** `ACT_OMM_ROLL`

Type: `integer`

Roll action on ground.


<br>


### `ACT_OMM_CAPPY_THROW_GROUND`

**Constant:** `ACT_OMM_CAPPY_THROW_GROUND`

Type: `integer`

Cappy throw action on ground.


<br>

## Airborne


### `ACT_OMM_GROUND_POUND_JUMP`

**Constant:** `ACT_OMM_GROUND_POUND_JUMP`

Type: `integer`

Ground pound jump action.


<br>


### `ACT_OMM_WALL_SLIDE`

**Constant:** `ACT_OMM_WALL_SLIDE`

Type: `integer`

Wall slide action.


<br>


### `ACT_OMM_ROLL_AIR`

**Constant:** `ACT_OMM_ROLL_AIR`

Type: `integer`

Roll action airborne.


<br>


### `ACT_OMM_SPIN_AIR`

**Constant:** `ACT_OMM_SPIN_AIR`

Type: `integer`

Spin action airborne.


<br>


### `ACT_OMM_SPIN_JUMP`

**Constant:** `ACT_OMM_SPIN_JUMP`

Type: `integer`

Spin jump action.


<br>


### `ACT_OMM_SPIN_POUND`

**Constant:** `ACT_OMM_SPIN_POUND`

Type: `integer`

Spin pound action.


<br>


### `ACT_OMM_MIDAIR_SPIN`

**Constant:** `ACT_OMM_MIDAIR_SPIN`

Type: `integer`

Mid-air spin action.


<br>


### `ACT_OMM_RAINBOW_SPIN`

**Constant:** `ACT_OMM_RAINBOW_SPIN`

Type: `integer`

Cappy rainbow spin action.


<br>


### `ACT_OMM_FLYING`

**Constant:** `ACT_OMM_FLYING`

Type: `integer`

Improved wing cap flying action.


<br>


### `ACT_OMM_CAPPY_THROW_AIRBORNE`

**Constant:** `ACT_OMM_CAPPY_THROW_AIRBORNE`

Type: `integer`

Cappy throw action airborne.


<br>


### `ACT_OMM_CAPPY_BOUNCE`

**Constant:** `ACT_OMM_CAPPY_BOUNCE`

Type: `integer`

Cappy bounce action.


<br>


### `ACT_OMM_CAPPY_VAULT`

**Constant:** `ACT_OMM_CAPPY_VAULT`

Type: `integer`

Cappy vault action.


<br>


### `ACT_OMM_AIR_KNOCKBACK`

**Constant:** `ACT_OMM_AIR_KNOCKBACK`

Type: `integer`

Odyssey air knockback action.


<br>

## Submerged


### `ACT_OMM_WATER_FIRST_PERSON`

**Constant:** `ACT_OMM_WATER_FIRST_PERSON`

Type: `integer`

OMM camera first person action underwater.


<br>


### `ACT_OMM_WATER_GROUND_POUND`

**Constant:** `ACT_OMM_WATER_GROUND_POUND`

Type: `integer`

Underwater ground pound action.


<br>


### `ACT_OMM_WATER_GROUND_POUND_LAND`

**Constant:** `ACT_OMM_WATER_GROUND_POUND_LAND`

Type: `integer`

Underwater ground pound landing action.


<br>


### `ACT_OMM_WATER_GROUND_POUND_JUMP`

**Constant:** `ACT_OMM_WATER_GROUND_POUND_JUMP`

Type: `integer`

Underwater ground pound jump action.


<br>


### `ACT_OMM_WATER_DASH`

**Constant:** `ACT_OMM_WATER_DASH`

Type: `integer`

Underwater dash action.


<br>


### `ACT_OMM_CAPPY_THROW_WATER`

**Constant:** `ACT_OMM_CAPPY_THROW_WATER`

Type: `integer`

Cappy throw action underwater.


<br>

## Cutscene


### `ACT_OMM_STAR_DANCE`

**Constant:** `ACT_OMM_STAR_DANCE`

Type: `integer`

Odyssey star dance action.


<br>


### `ACT_OMM_DEATH_DEFAULT`

**Constant:** `ACT_OMM_DEATH_DEFAULT`

Type: `integer`

Odyssey default death sequence action.


<br>


### `ACT_OMM_DEATH_WATER`

**Constant:** `ACT_OMM_DEATH_WATER`

Type: `integer`

Odyssey underwater death sequence action.


<br>


### `ACT_OMM_DEATH_FALL`

**Constant:** `ACT_OMM_DEATH_FALL`

Type: `integer`

Odyssey falling death sequence action.


<br>


### `ACT_OMM_DEATH_FROZEN`

**Constant:** `ACT_OMM_DEATH_FROZEN`

Type: `integer`

Odyssey frozen death sequence action.


<br>


### `ACT_OMM_DEATH_EATEN_BY_BUBBA`

**Constant:** `ACT_OMM_DEATH_EATEN_BY_BUBBA`

Type: `integer`

Odyssey eaten death sequence action.


<br>


### `ACT_OMM_DEATH_QUICKSAND`

**Constant:** `ACT_OMM_DEATH_QUICKSAND`

Type: `integer`

Odyssey quicksand death sequence action.


<br>


### `ACT_OMM_DEATH_SQUISHED`

**Constant:** `ACT_OMM_DEATH_SQUISHED`

Type: `integer`

Odyssey squished death sequence action.


<br>


### `ACT_OMM_TRANSITION_WF_TOWER`

**Constant:** `ACT_OMM_TRANSITION_WF_TOWER`

Type: `integer`

Whomp Fortress act transition action.


<br>


### `ACT_OMM_ENTER_WARP_PIPE`

**Constant:** `ACT_OMM_ENTER_WARP_PIPE`

Type: `integer`

Warp pipe transition action.


<br>

## Metal underwater


### `ACT_OMM_METAL_WATER_IDLE`

**Constant:** `ACT_OMM_METAL_WATER_IDLE`

Type: `integer`

Odyssey underwater metal idle action.


<br>


### `ACT_OMM_METAL_WATER_FIRST_PERSON`

**Constant:** `ACT_OMM_METAL_WATER_FIRST_PERSON`

Type: `integer`

OMM camera first person underwater metal action.


<br>


### `ACT_OMM_METAL_WATER_WALKING`

**Constant:** `ACT_OMM_METAL_WATER_WALKING`

Type: `integer`

Odyssey underwater metal walking action.


<br>


### `ACT_OMM_METAL_WATER_START_CROUCHING`

**Constant:** `ACT_OMM_METAL_WATER_START_CROUCHING`

Type: `integer`

Odyssey underwater metal start crouching action.


<br>


### `ACT_OMM_METAL_WATER_CROUCHING`

**Constant:** `ACT_OMM_METAL_WATER_CROUCHING`

Type: `integer`

Odyssey underwater metal crouching action.


<br>


### `ACT_OMM_METAL_WATER_STOP_CROUCHING`

**Constant:** `ACT_OMM_METAL_WATER_STOP_CROUCHING`

Type: `integer`

Odyssey underwater metal stop crounching action.


<br>


### `ACT_OMM_METAL_WATER_START_CRAWLING`

**Constant:** `ACT_OMM_METAL_WATER_START_CRAWLING`

Type: `integer`

Odyssey underwater metal start crawling action.


<br>


### `ACT_OMM_METAL_WATER_CRAWLING`

**Constant:** `ACT_OMM_METAL_WATER_CRAWLING`

Type: `integer`

Odyssey underwater metal crawling action.


<br>


### `ACT_OMM_METAL_WATER_STOP_CRAWLING`

**Constant:** `ACT_OMM_METAL_WATER_STOP_CRAWLING`

Type: `integer`

Odyssey underwater metal stop crawling action.


<br>


### `ACT_OMM_METAL_WATER_JUMP`

**Constant:** `ACT_OMM_METAL_WATER_JUMP`

Type: `integer`

Odyssey underwater metal jump action.


<br>


### `ACT_OMM_METAL_WATER_JUMP_LAND`

**Constant:** `ACT_OMM_METAL_WATER_JUMP_LAND`

Type: `integer`

Odyssey underwater metal jump landing action.


<br>


### `ACT_OMM_METAL_WATER_DOUBLE_JUMP`

**Constant:** `ACT_OMM_METAL_WATER_DOUBLE_JUMP`

Type: `integer`

Odyssey underwater metal double jump action.


<br>


### `ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND`

**Constant:** `ACT_OMM_METAL_WATER_DOUBLE_JUMP_LAND`

Type: `integer`

Odyssey underwater metal double jump landing action.


<br>


### `ACT_OMM_METAL_WATER_TRIPLE_JUMP`

**Constant:** `ACT_OMM_METAL_WATER_TRIPLE_JUMP`

Type: `integer`

Odyssey underwater metal triple jump action.


<br>


### `ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND`

**Constant:** `ACT_OMM_METAL_WATER_TRIPLE_JUMP_LAND`

Type: `integer`

Odyssey underwater metal triple jump landing action.


<br>


### `ACT_OMM_METAL_WATER_BACKFLIP`

**Constant:** `ACT_OMM_METAL_WATER_BACKFLIP`

Type: `integer`

Odyssey underwater metal backflip action.


<br>


### `ACT_OMM_METAL_WATER_BACKFLIP_LAND`

**Constant:** `ACT_OMM_METAL_WATER_BACKFLIP_LAND`

Type: `integer`

Odyssey underwater metal backflip landing action.


<br>


### `ACT_OMM_METAL_WATER_SIDE_FLIP`

**Constant:** `ACT_OMM_METAL_WATER_SIDE_FLIP`

Type: `integer`

Odyssey underwater metal side flip action.


<br>


### `ACT_OMM_METAL_WATER_SIDE_FLIP_LAND`

**Constant:** `ACT_OMM_METAL_WATER_SIDE_FLIP_LAND`

Type: `integer`

Odyssey underwater metal side flip landing action.


<br>


### `ACT_OMM_METAL_WATER_LONG_JUMP`

**Constant:** `ACT_OMM_METAL_WATER_LONG_JUMP`

Type: `integer`

Odyssey underwater metal long jump action.


<br>


### `ACT_OMM_METAL_WATER_LONG_JUMP_LAND`

**Constant:** `ACT_OMM_METAL_WATER_LONG_JUMP_LAND`

Type: `integer`

Odyssey underwater metal long jump landing action.


<br>


### `ACT_OMM_METAL_WATER_FREEFALL`

**Constant:** `ACT_OMM_METAL_WATER_FREEFALL`

Type: `integer`

Odyssey underwater metal freefall action.


<br>


### `ACT_OMM_METAL_WATER_FREEFALL_LAND`

**Constant:** `ACT_OMM_METAL_WATER_FREEFALL_LAND`

Type: `integer`

Odyssey underwater metal freefall landing action.


<br>


### `ACT_OMM_METAL_WATER_WALL_SLIDE`

**Constant:** `ACT_OMM_METAL_WATER_WALL_SLIDE`

Type: `integer`

Odyssey underwater metal wall slide action.


<br>


### `ACT_OMM_METAL_WATER_WALL_KICK_AIR`

**Constant:** `ACT_OMM_METAL_WATER_WALL_KICK_AIR`

Type: `integer`

Odyssey underwater metal wall kick action.


<br>


### `ACT_OMM_METAL_WATER_PUNCHING`

**Constant:** `ACT_OMM_METAL_WATER_PUNCHING`

Type: `integer`

Odyssey underwater metal punching action.


<br>


### `ACT_OMM_METAL_WATER_JUMP_KICK`

**Constant:** `ACT_OMM_METAL_WATER_JUMP_KICK`

Type: `integer`

Odyssey underwater metal jump kick action.


<br>


### `ACT_OMM_METAL_WATER_DIVE`

**Constant:** `ACT_OMM_METAL_WATER_DIVE`

Type: `integer`

Odyssey underwater metal dive action.


<br>


### `ACT_OMM_METAL_WATER_GROUND_POUND`

**Constant:** `ACT_OMM_METAL_WATER_GROUND_POUND`

Type: `integer`

Odyssey underwater metal ground pound action.


<br>


### `ACT_OMM_METAL_WATER_GROUND_POUND_LAND`

**Constant:** `ACT_OMM_METAL_WATER_GROUND_POUND_LAND`

Type: `integer`

Odyssey underwater metal ground pound landing action.


<br>


### `ACT_OMM_METAL_WATER_GROUND_POUND_LAND_STOP`

**Constant:** `ACT_OMM_METAL_WATER_GROUND_POUND_LAND_STOP`

Type: `integer`

Odyssey underwater metal ground pound landing stop action.


<br>


### `ACT_OMM_METAL_WATER_GROUND_POUND_JUMP`

**Constant:** `ACT_OMM_METAL_WATER_GROUND_POUND_JUMP`

Type: `integer`

Odyssey underwater metal ground pound jump action.


<br>


### `ACT_OMM_METAL_WATER_BACKWARD_GROUND_KB`

**Constant:** `ACT_OMM_METAL_WATER_BACKWARD_GROUND_KB`

Type: `integer`

Odyssey underwater metal ground knockback action.


<br>


### `ACT_OMM_METAL_WATER_BACKWARD_AIR_KB`

**Constant:** `ACT_OMM_METAL_WATER_BACKWARD_AIR_KB`

Type: `integer`

Odyssey underwater metal air knockback action.


<br>


### `ACT_OMM_METAL_WATER_SPIN_GROUND`

**Constant:** `ACT_OMM_METAL_WATER_SPIN_GROUND`

Type: `integer`

Odyssey underwater metal spin action on ground.


<br>


### `ACT_OMM_METAL_WATER_SPIN_AIR`

**Constant:** `ACT_OMM_METAL_WATER_SPIN_AIR`

Type: `integer`

Odyssey underwater metal spin action airborne.


<br>


### `ACT_OMM_METAL_WATER_SPIN_JUMP`

**Constant:** `ACT_OMM_METAL_WATER_SPIN_JUMP`

Type: `integer`

Odyssey underwater metal spin jump action.


<br>


### `ACT_OMM_METAL_WATER_SPIN_POUND`

**Constant:** `ACT_OMM_METAL_WATER_SPIN_POUND`

Type: `integer`

Odyssey underwater metal spin pound action.


<br>


### `ACT_OMM_METAL_WATER_SPIN_POUND_LAND`

**Constant:** `ACT_OMM_METAL_WATER_SPIN_POUND_LAND`

Type: `integer`

Odyssey underwater metal spin pound landing action.


<br>


### `ACT_OMM_METAL_WATER_CAPPY_THROW_GROUND`

**Constant:** `ACT_OMM_METAL_WATER_CAPPY_THROW_GROUND`

Type: `integer`

Odyssey underwater metal Cappy throw action on ground.


<br>


### `ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE`

**Constant:** `ACT_OMM_METAL_WATER_CAPPY_THROW_AIRBORNE`

Type: `integer`

Odyssey underwater metal Cappy throw action airborne.


<br>


### `ACT_OMM_METAL_WATER_CAPPY_BOUNCE`

**Constant:** `ACT_OMM_METAL_WATER_CAPPY_BOUNCE`

Type: `integer`

Odyssey underwater metal Cappy bounce action.


<br>


### `ACT_OMM_METAL_WATER_CAPPY_VAULT`

**Constant:** `ACT_OMM_METAL_WATER_CAPPY_VAULT`

Type: `integer`

Odyssey underwater metal Cappy vault action.


<br>


### `ACT_OMM_METAL_WATER_HOLD_IDLE`

**Constant:** `ACT_OMM_METAL_WATER_HOLD_IDLE`

Type: `integer`

Odyssey underwater metal hold idle action.


<br>


### `ACT_OMM_METAL_WATER_HOLD_WALKING`

**Constant:** `ACT_OMM_METAL_WATER_HOLD_WALKING`

Type: `integer`

Odyssey underwater metal hold walking action.


<br>


### `ACT_OMM_METAL_WATER_HOLD_JUMP`

**Constant:** `ACT_OMM_METAL_WATER_HOLD_JUMP`

Type: `integer`

Odyssey underwater metal hold jump.


<br>


### `ACT_OMM_METAL_WATER_HOLD_JUMP_LAND`

**Constant:** `ACT_OMM_METAL_WATER_HOLD_JUMP_LAND`

Type: `integer`

Odyssey underwater metal hold jump landing action.


<br>


### `ACT_OMM_METAL_WATER_HOLD_FREEFALL`

**Constant:** `ACT_OMM_METAL_WATER_HOLD_FREEFALL`

Type: `integer`

Odyssey underwater metal hold freefall action.


<br>


### `ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND`

**Constant:** `ACT_OMM_METAL_WATER_HOLD_FREEFALL_LAND`

Type: `integer`

Odyssey underwater metal hold freefall landing action.


<br>


---

# Animations


### `MARIO_ANIM_OMM_CAPPY_VAULT`

**Constant:** `MARIO_ANIM_OMM_CAPPY_VAULT`

Type: `integer`

Odyssey Cappy vault animation.


<br>


### `MARIO_ANIM_OMM_CAPPY_UP_THROW`

**Constant:** `MARIO_ANIM_OMM_CAPPY_UP_THROW`

Type: `integer`

Odyssey Cappy upward throw animation.


<br>


### `MARIO_ANIM_OMM_CAPPY_DOWN_THROW`

**Constant:** `MARIO_ANIM_OMM_CAPPY_DOWN_THROW`

Type: `integer`

Odyssey Cappy downward throw animation.


<br>


### `MARIO_ANIM_OMM_CAPPY_SPIN_THROW`

**Constant:** `MARIO_ANIM_OMM_CAPPY_SPIN_THROW`

Type: `integer`

Odyssey Cappy spin throw animation.


<br>


### `MARIO_ANIM_OMM_CAPPY_THROW`

**Constant:** `MARIO_ANIM_OMM_CAPPY_THROW`

Type: `integer`

Odyssey Cappy regular throw animation.


<br>


### `MARIO_ANIM_OMM_CAPPY_RAINBOW_SPIN`

**Constant:** `MARIO_ANIM_OMM_CAPPY_RAINBOW_SPIN`

Type: `integer`

Odyssey Cappy rainbow spin animation.


<br>


### `MARIO_ANIM_OMM_DROWN`

**Constant:** `MARIO_ANIM_OMM_DROWN`

Type: `integer`

Odyssey drowning animation.


<br>


### `MARIO_ANIM_OMM_DEATH`

**Constant:** `MARIO_ANIM_OMM_DEATH`

Type: `integer`

Odyssey default death animation.


<br>


### `MARIO_ANIM_OMM_FREEZE`

**Constant:** `MARIO_ANIM_OMM_FREEZE`

Type: `integer`

Odyssey freezing death animation.


<br>


### `MARIO_ANIM_OMM_STARDANCE`

**Constant:** `MARIO_ANIM_OMM_STARDANCE`

Type: `integer`

Odyssey star dance animation.


<br>


---

# OMM Camera


### `omm_camera_is_available`

**Function:** `_G.OmmApi.omm_camera_is_available`

Returns `true` if the OMM camera is available, `false` otherwise.

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `isAvailable` | `boolean` | Returns `true` if the OMM camera is available. |

**Usage:**

```lua
local isAvailable = _G.OmmApi.omm_camera_is_available()
```

<br>


### `omm_camera_get_intended_yaw`

**Function:** `_G.OmmApi.omm_camera_get_intended_yaw`

Returns the `intendedYaw` of MarioState `m`, accounting for the OMM camera.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `m` | `MarioState` | Mario state. |

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `intendedYaw` | `integer` | Intended yaw. |

**Usage:**

```lua
local intendedYaw = _G.OmmApi.omm_camera_get_intended_yaw(m)
```

<br>


### `omm_camera_get_mode`

**Function:** `_G.OmmApi.omm_camera_get_mode`

Returns the current `cameraMode` of the OMM camera. One of:
- `OMM_CAMERA_MODE_8_DIR`
- `OMM_CAMERA_MODE_16_DIR`
- `OMM_CAMERA_MODE_INFINITE`

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `cameraMode` | `integer` | OMM camera mode. |

**Usage:**

```lua
local cameraMode = _G.OmmApi.omm_camera_get_mode()
```

<br>


### `omm_camera_get_relative_dist_mode`

**Function:** `_G.OmmApi.omm_camera_get_relative_dist_mode`

Returns the current `relativeCameraDistMode` of the OMM camera. Value ranges from `-2` to `+3`.

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `relativeCameraDistMode` | `integer` | OMM camera relative dist mode. |

**Usage:**

```lua
local relativeCameraDistMode = _G.OmmApi.omm_camera_get_relative_dist_mode()
```

<br>


### `omm_camera_init`

**Function:** `_G.OmmApi.omm_camera_init`

Initialize the OMM camera.

**Usage:**

```lua
_G.OmmApi.omm_camera_init()
```

<br>

## Camera modes


### `OMM_CAMERA_MODE_8_DIR`

**Constant:** `OMM_CAMERA_MODE_8_DIR`

Type: `integer`

OMM camera 8-directions mode.


<br>


### `OMM_CAMERA_MODE_16_DIR`

**Constant:** `OMM_CAMERA_MODE_16_DIR`

Type: `integer`

OMM camera 16-directions mode.


<br>


### `OMM_CAMERA_MODE_INFINITE`

**Constant:** `OMM_CAMERA_MODE_INFINITE`

Type: `integer`

OMM camera free rotation mode.


<br>

## Camera dist modes


### `OMM_CAMERA_DIST_MODE_LOWEST`

**Constant:** `OMM_CAMERA_DIST_MODE_LOWEST`

Type: `integer`

OMM camera lowest distance mode.


<br>


### `OMM_CAMERA_DIST_MODE_LOW`

**Constant:** `OMM_CAMERA_DIST_MODE_LOW`

Type: `integer`

OMM camera low distance mode.


<br>


### `OMM_CAMERA_DIST_MODE_MEDIUM`

**Constant:** `OMM_CAMERA_DIST_MODE_MEDIUM`

Type: `integer`

OMM camera medium distance mode.


<br>


### `OMM_CAMERA_DIST_MODE_HIGH`

**Constant:** `OMM_CAMERA_DIST_MODE_HIGH`

Type: `integer`

OMM camera high distance mode.


<br>


### `OMM_CAMERA_DIST_MODE_HIGHER`

**Constant:** `OMM_CAMERA_DIST_MODE_HIGHER`

Type: `integer`

OMM camera higher distance mode.


<br>


### `OMM_CAMERA_DIST_MODE_HIGHEST`

**Constant:** `OMM_CAMERA_DIST_MODE_HIGHEST`

Type: `integer`

OMM camera highest distance mode.


<br>


---

# Settings


### `OMM_SETTING_MOVESET`

**Constant:** `OMM_SETTING_MOVESET`

Type: `string`

Moveset type.


<br>


### `OMM_SETTING_CAPPY`

**Constant:** `OMM_SETTING_CAPPY`

Type: `string`

Cappy behavior towards players.


<br>


### `OMM_SETTING_PLAYER`

**Constant:** `OMM_SETTING_PLAYER`

Type: `string`

Player interactions.


<br>


### `OMM_SETTING_DAMAGE`

**Constant:** `OMM_SETTING_DAMAGE`

Type: `string`

Cappy damage and knockback values.


<br>


### `OMM_SETTING_STARS`

**Constant:** `OMM_SETTING_STARS`

Type: `string`

Star collection.


<br>


### `OMM_SETTING_POWER_UPS`

**Constant:** `OMM_SETTING_POWER_UPS`

Type: `string`

Power-ups type.


<br>


### `OMM_SETTING_BUBBLE`

**Constant:** `OMM_SETTING_BUBBLE`

Type: `string`

Bubble availability.


<br>


### `OMM_SETTING_ANIMS`

**Constant:** `OMM_SETTING_ANIMS`

Type: `string`

Mario animations.


<br>


### `OMM_SETTING_HUD`

**Constant:** `OMM_SETTING_HUD`

Type: `string`

HUD behavior.


<br>


### `OMM_SETTING_HUD_SIZE`

**Constant:** `OMM_SETTING_HUD_SIZE`

Type: `string`

HUD size.


<br>


### `OMM_SETTING_COLORED_STARS`

**Constant:** `OMM_SETTING_COLORED_STARS`

Type: `string`

Colored stars.


<br>


### `OMM_SETTING_CAMERA`

**Constant:** `OMM_SETTING_CAMERA`

Type: `string`

OMM camera.


<br>


### `OMM_SETTING_BUTTON_CAPPY`

**Constant:** `OMM_SETTING_BUTTON_CAPPY`

Type: `string`

Cappy button.


<br>


### `OMM_SETTING_BUTTON_SPIN`

**Constant:** `OMM_SETTING_BUTTON_SPIN`

Type: `string`

Spin button.


<br>


### `OMM_SETTING_BUTTON_RADAR`

**Constant:** `OMM_SETTING_BUTTON_RADAR`

Type: `string`

Objects radar button.


<br>


### `OMM_SETTING_BUTTON_SETTINGS`

**Constant:** `OMM_SETTING_BUTTON_SETTINGS`

Type: `string`

Settings menu button.


<br>


### `OMM_SETTING_BUTTON_STARS`

**Constant:** `OMM_SETTING_BUTTON_STARS`

Type: `string`

Stars display button.


<br>


### `omm_get_setting`

**Function:** `_G.OmmApi.omm_get_setting`

Returns the value of the `setting` of MarioState `m`. `setting` must be one of:
- `OMM_SETTING_MOVESET`
- `OMM_SETTING_CAPPY`
- `OMM_SETTING_PLAYER`
- `OMM_SETTING_DAMAGE`
- `OMM_SETTING_STARS`
- `OMM_SETTING_POWER_UPS`
- `OMM_SETTING_BUBBLE`
- `OMM_SETTING_ANIMS`
- `OMM_SETTING_HUD`
- `OMM_SETTING_COLORED_STARS`
- `OMM_SETTING_CAMERA`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `m` | `MarioState` | Mario state. |
| `setting` | `string` | Setting name. |

**Usage:**

```lua
_G.OmmApi.omm_get_setting(m, setting)
```

<br>


### `omm_set_setting`

**Function:** `_G.OmmApi.omm_set_setting`

Sets the `value` of the `setting` for the local player. `setting` must be one of:
- `OMM_SETTING_MOVESET`
- `OMM_SETTING_CAPPY`
- `OMM_SETTING_PLAYER`
- `OMM_SETTING_DAMAGE`
- `OMM_SETTING_STARS`
- `OMM_SETTING_POWER_UPS`
- `OMM_SETTING_BUBBLE`
- `OMM_SETTING_ANIMS`
- `OMM_SETTING_HUD`
- `OMM_SETTING_COLORED_STARS`
- `OMM_SETTING_CAMERA`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `setting` | `string` | Setting name. |
| `value` | `integer` | Setting value. |

**Usage:**

```lua
_G.OmmApi.omm_set_setting(setting, value)
```

<br>


### `omm_force_setting`

**Function:** `_G.OmmApi.omm_force_setting`

Forces the `value` of the `setting` for all players. `setting` must be one of:
- `OMM_SETTING_MOVESET`
- `OMM_SETTING_CAPPY`
- `OMM_SETTING_PLAYER`
- `OMM_SETTING_DAMAGE`
- `OMM_SETTING_STARS`
- `OMM_SETTING_POWER_UPS`
- `OMM_SETTING_BUBBLE`
- `OMM_SETTING_ANIMS`
- `OMM_SETTING_HUD`
- `OMM_SETTING_COLORED_STARS`
- `OMM_SETTING_CAMERA`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `setting` | `string` | Setting name. |
| `value` | `integer\|nil` | Setting value. |

**Usage:**

```lua
_G.OmmApi.omm_force_setting(setting, value)
```

<br>


### `omm_get_forced_setting`

**Function:** `_G.OmmApi.omm_get_forced_setting`

Gets the forced value of the `setting` for all players. `setting` must be one of:
- `OMM_SETTING_MOVESET`
- `OMM_SETTING_CAPPY`
- `OMM_SETTING_PLAYER`
- `OMM_SETTING_DAMAGE`
- `OMM_SETTING_STARS`
- `OMM_SETTING_POWER_UPS`
- `OMM_SETTING_BUBBLE`
- `OMM_SETTING_ANIMS`
- `OMM_SETTING_HUD`
- `OMM_SETTING_COLORED_STARS`
- `OMM_SETTING_CAMERA`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `setting` | `string` | Setting name. |

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `settingValue` | `integer\|nil` | Setting value. |

**Usage:**

```lua
local settingValue = _G.OmmApi.omm_get_forced_setting(setting)
```

<br>

## Moveset values


### `OMM_SETTING_MOVESET_CLASSIC`

**Constant:** `OMM_SETTING_MOVESET_CLASSIC`

Type: `integer`

Classic SM64 moveset.


<br>


### `OMM_SETTING_MOVESET_ODYSSEY`

**Constant:** `OMM_SETTING_MOVESET_ODYSSEY`

Type: `integer`

Modern Odyssey moveset.


<br>

## Cappy values


### `OMM_SETTING_CAPPY_NONE`

**Constant:** `OMM_SETTING_CAPPY_NONE`

Type: `integer`

No Cappy.


<br>


### `OMM_SETTING_CAPPY_PLAYER`

**Constant:** `OMM_SETTING_CAPPY_PLAYER`

Type: `integer`

Cappy does not interact with other players.


<br>


### `OMM_SETTING_CAPPY_BOUNCE`

**Constant:** `OMM_SETTING_CAPPY_BOUNCE`

Type: `integer`

Cappy makes other players bounce.


<br>


### `OMM_SETTING_CAPPY_DAMAGE`

**Constant:** `OMM_SETTING_CAPPY_DAMAGE`

Type: `integer`

Cappy damages other players.


<br>

## Player interactions values


### `OMM_SETTING_PLAYER_NONE`

**Constant:** `OMM_SETTING_PLAYER_NONE`

Type: `integer`

No interaction between players.


<br>


### `OMM_SETTING_PLAYER_SOLID`

**Constant:** `OMM_SETTING_PLAYER_SOLID`

Type: `integer`

Players are solid but there is no friendly fire.


<br>


### `OMM_SETTING_PLAYER_PVP`

**Constant:** `OMM_SETTING_PLAYER_PVP`

Type: `integer`

Players can damage other players.


<br>

## Damage values


### `OMM_SETTING_DAMAGE_WEAK`

**Constant:** `OMM_SETTING_DAMAGE_WEAK`

Type: `integer`

Weak damage and knockback (1 damage per hit).


<br>


### `OMM_SETTING_DAMAGE_MEDIUM`

**Constant:** `OMM_SETTING_DAMAGE_MEDIUM`

Type: `integer`

Medium damage and knockback (2 damage per hit).


<br>


### `OMM_SETTING_DAMAGE_HIGH`

**Constant:** `OMM_SETTING_DAMAGE_HIGH`

Type: `integer`

High damage and knockback (3 damage per hit).


<br>

## Stars values


### `OMM_SETTING_STARS_CLASSIC`

**Constant:** `OMM_SETTING_STARS_CLASSIC`

Type: `integer`

Players leave the level after collecting a star.


<br>


### `OMM_SETTING_STARS_ODYSSEY`

**Constant:** `OMM_SETTING_STARS_ODYSSEY`

Type: `integer`

Players stay in the level after collecting a star.


<br>


### `OMM_SETTING_STARS_NON_STOP`

**Constant:** `OMM_SETTING_STARS_NON_STOP`

Type: `integer`

Players are not interrupted by the star collection cutscene.


<br>

## Power-up values


### `OMM_SETTING_POWER_UPS_CLASSIC`

**Constant:** `OMM_SETTING_POWER_UPS_CLASSIC`

Type: `integer`

Classic power-ups.


<br>


### `OMM_SETTING_POWER_UPS_IMPROVED`

**Constant:** `OMM_SETTING_POWER_UPS_IMPROVED`

Type: `integer`

Improved power-ups. Last longer and grant additional effects.


<br>

## Bubble values


### `OMM_SETTING_BUBBLE_ON`

**Constant:** `OMM_SETTING_BUBBLE_ON`

Type: `integer`

Bubbles on death are available.


<br>


### `OMM_SETTING_BUBBLE_OFF`

**Constant:** `OMM_SETTING_BUBBLE_OFF`

Type: `integer`

No bubble on death.


<br>

## Anims values


### `OMM_SETTING_ANIMS_ON`

**Constant:** `OMM_SETTING_ANIMS_ON`

Type: `integer`

Play custom animations for some actions.


<br>


### `OMM_SETTING_ANIMS_OFF`

**Constant:** `OMM_SETTING_ANIMS_OFF`

Type: `integer`

Never play custom animations.


<br>

## HUD values


### `OMM_SETTING_HUD_CLASSIC`

**Constant:** `OMM_SETTING_HUD_CLASSIC`

Type: `integer`

Classic HUD.


<br>


### `OMM_SETTING_HUD_ODYSSEY`

**Constant:** `OMM_SETTING_HUD_ODYSSEY`

Type: `integer`

Odyssey style HUD.


<br>


### `OMM_SETTING_HUD_VANISHING`

**Constant:** `OMM_SETTING_HUD_VANISHING`

Type: `integer`

Odyssey style HUD that vanishes when the player is moving.


<br>


### `OMM_SETTING_HUD_NONE`

**Constant:** `OMM_SETTING_HUD_NONE`

Type: `integer`

No HUD.


<br>

## HUD sizes


### `OMM_SETTING_HUD_SIZE_SMALLEST`

**Constant:** `OMM_SETTING_HUD_SIZE_SMALLEST`

Type: `integer`

Smallest HUD size.


<br>


### `OMM_SETTING_HUD_SIZE_SMALLER`

**Constant:** `OMM_SETTING_HUD_SIZE_SMALLER`

Type: `integer`

Smaller HUD size.


<br>


### `OMM_SETTING_HUD_SIZE_SMALL`

**Constant:** `OMM_SETTING_HUD_SIZE_SMALL`

Type: `integer`

Small HUD size.


<br>


### `OMM_SETTING_HUD_SIZE_MEDIUM`

**Constant:** `OMM_SETTING_HUD_SIZE_MEDIUM`

Type: `integer`

Medium HUD size.


<br>


### `OMM_SETTING_HUD_SIZE_LARGE`

**Constant:** `OMM_SETTING_HUD_SIZE_LARGE`

Type: `integer`

Large HUD size.


<br>


### `OMM_SETTING_HUD_SIZE_LARGER`

**Constant:** `OMM_SETTING_HUD_SIZE_LARGER`

Type: `integer`

Larger HUD size.


<br>


### `OMM_SETTING_HUD_SIZE_LARGEST`

**Constant:** `OMM_SETTING_HUD_SIZE_LARGEST`

Type: `integer`

Largest HUD size.


<br>

## Colored stars values


### `OMM_SETTING_COLORED_STARS_ON`

**Constant:** `OMM_SETTING_COLORED_STARS_ON`

Type: `integer`

Enable colored stars.


<br>


### `OMM_SETTING_COLORED_STARS_OFF`

**Constant:** `OMM_SETTING_COLORED_STARS_OFF`

Type: `integer`

Disable colored stars.


<br>

## Camera values


### `OMM_SETTING_CAMERA_ON`

**Constant:** `OMM_SETTING_CAMERA_ON`

Type: `integer`

Enable OMM camera.


<br>


### `OMM_SETTING_CAMERA_OFF`

**Constant:** `OMM_SETTING_CAMERA_OFF`

Type: `integer`

Disable OMM camera.


<br>


---

# Features


### `OMM_FEATURE_ODYSSEY_STAR_DANCE`

**Constant:** `OMM_FEATURE_ODYSSEY_STAR_DANCE`

Type: `string`

Play the Odyssey star dance when collecting a star.


<br>


### `OMM_FEATURE_ODYSSEY_DEATH`

**Constant:** `OMM_FEATURE_ODYSSEY_DEATH`

Type: `string`

Play the Odyssey death sequence when Mario dies.


<br>


### `OMM_FEATURE_INFINITE_LIVES`

**Constant:** `OMM_FEATURE_INFINITE_LIVES`

Type: `string`

Enable infinite lives, disabling Game Over.


<br>


### `OMM_FEATURE_LOST_COINS`

**Constant:** `OMM_FEATURE_LOST_COINS`

Type: `string`

Drop a maximum of 10 coins on death, that can be collected when returning to the level.


<br>


### `OMM_FEATURE_SPIN_SHORTCUT`

**Constant:** `OMM_FEATURE_SPIN_SHORTCUT`

Type: `string`

Hold the `(Y)` button to start spinning.


<br>


### `OMM_FEATURE_TRUE_NON_STOP`

**Constant:** `OMM_FEATURE_TRUE_NON_STOP`

Type: `string`

When available, makes all stars of a level collectable without having to change the current act.


<br>


### `OMM_FEATURE_STARS_DISPLAY`

**Constant:** `OMM_FEATURE_STARS_DISPLAY`

Type: `string`

Display stars per level. Access the global stars screen by holding the `[L]` trigger in the pause menu or using the command `/stars`.


<br>


### `OMM_FEATURE_POWER_UPS_GFX`

**Constant:** `OMM_FEATURE_POWER_UPS_GFX`

Type: `string`

Enable graphical effects on improved power-ups.


<br>


### `omm_disable_feature`

**Function:** `_G.OmmApi.omm_disable_feature`

Disables a `feature` for all players. `feature` must be one of:
- `OMM_FEATURE_ODYSSEY_STAR_DANCE`
- `OMM_FEATURE_ODYSSEY_DEATH`
- `OMM_FEATURE_INFINITE_LIVES`
- `OMM_FEATURE_LOST_COINS`
- `OMM_FEATURE_SPIN_SHORTCUT`
- `OMM_FEATURE_TRUE_NON_STOP`
- `OMM_FEATURE_STARS_DISPLAY`
- `OMM_FEATURE_POWER_UPS_GFX`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `feature` | `string` | Feature name. |
| `disable` | `boolean\|nil` | Set to `true` to disable the feature. |

**Usage:**

```lua
_G.OmmApi.omm_disable_feature(feature, disable)
```

<br>


### `omm_is_feature_disabled`

**Function:** `_G.OmmApi.omm_is_feature_disabled`

Returns `true` if a `feature` is disabled for all players. `feature` must be one of:
- `OMM_FEATURE_ODYSSEY_STAR_DANCE`
- `OMM_FEATURE_ODYSSEY_DEATH`
- `OMM_FEATURE_INFINITE_LIVES`
- `OMM_FEATURE_LOST_COINS`
- `OMM_FEATURE_SPIN_SHORTCUT`
- `OMM_FEATURE_TRUE_NON_STOP`
- `OMM_FEATURE_STARS_DISPLAY`
- `OMM_FEATURE_POWER_UPS_GFX`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `feature` | `string` | Feature name. |

**Return values:**

| Value | Type | Description |
| --- | --- | --- |
| `isFeatureDisabled` | `boolean\|nil` | Returns `true` if the feature is disabled. |

**Usage:**

```lua
local isFeatureDisabled = _G.OmmApi.omm_is_feature_disabled(feature)
```

<br>


---

# Level values


### `omm_lock_level_value`

**Function:** `_G.OmmApi.omm_lock_level_value`

Locks a Level value for all players. It will prevent OMM Rebirth from changing it. `value` must be the name of one of the [Level Values](https://github.com/coop-deluxe/sm64coopdx/blob/main/docs/lua/structs.md#LevelValues).

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `value` | `string` | Level value name. |
| `lock` | `boolean\|nil` | Set to `true` to lock a level value. |

**Usage:**

```lua
_G.OmmApi.omm_lock_level_value(value, lock)
```

<br>


---

# Register a rom-hack


### `OMM_WORLD_UPDATE_STARS_CLASSIC`

**Constant:** `OMM_WORLD_UPDATE_STARS_CLASSIC`

Type: `integer`

World update that runs only on Classic Star collection setting.


<br>


### `OMM_WORLD_UPDATE_STARS_ODYSSEY`

**Constant:** `OMM_WORLD_UPDATE_STARS_ODYSSEY`

Type: `integer`

World update that runs only on Odyssey Star collection setting.


<br>


### `OMM_WORLD_UPDATE_STARS_NON_STOP`

**Constant:** `OMM_WORLD_UPDATE_STARS_NON_STOP`

Type: `integer`

World update that runs only on Non-Stop Star collection setting.


<br>


### `OMM_WORLD_UPDATE_NOT_CLASSIC`

**Constant:** `OMM_WORLD_UPDATE_NOT_CLASSIC`

Type: `integer`

World update that runs only on Odyssey and Non-Stop Star collection settings.


<br>


### `OMM_WORLD_UPDATE_ALWAYS`

**Constant:** `OMM_WORLD_UPDATE_ALWAYS`

Type: `integer`

World update that always runs.


<br>


### `omm_register_game`

**Function:** `_G.OmmApi.omm_register_game`

Register a game using a `condition` and `callback` function.
To understand how to register properly a rom-hack, take a look at the `omm-z-game-*.lua` files:
- `omm-z-game-0.lua` -> **Super Mario 64**: True Non-Stop mode full support, OMM camera presets and fixes.
- `omm-z-game-1.lua` -> **Unregistered rom-hack**: Fallback for unregistered rom-hacks.
- `omm-z-game-gs.lua` -> **Super Mario 64: The Green Stars**: Disable stars in VCUTM, since it's not accessible.
- `omm-z-game-kbr2.lua` -> **King Boo's Revenge 2**: Change the default course for the PSS slide star.
- `omm-z-game-ldd.lua` -> **Lug's Delightful Dioramas**: Disable true Non-Stop mode to not break the "Story" mode.
- `omm-z-game-ms.lua` -> **Super Mario 64 Moonshine**: No Mips star in this hack.
- `omm-z-game-sm74.lua` -> **Super Mario 74 + EE**: Register each area separately (to differenciate Normal/Extreme edition).
- `omm-z-game-smsr.lua` -> **Super Mario Star Road**: Register custom star behaviors, true Non-Stop mode support.
- `omm-z-game-smtu.lua` -> **Super Mario 64: The Underworld**: Disable features that could break the original layout of this hack.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `name` | `string` | Game name. |
| `condition` | `fun():boolean` | Condition to register the game. |
| `callback` | `fun()` | Callback function that registers the game. |

**Usage:**

```lua
_G.OmmApi.omm_register_game(name, condition, callback)
```

<br>


### `omm_register_game_data`

**Function:** `_G.OmmApi.omm_register_game_data`

Register game data.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `areaIndex` | `integer` | Area index of the game data. Set to `-1`. Only **Super Mario 74** splits its game data between areas. |
| `numMips` | `integer` | Number of Mips stars in the game. |
| `slideLevelNum` | `LevelNum` | Level with the timed slide star, like PSS star 2. |
| `levelStars` | `boolean` | Set to `true` to display stars per level, `false` to always show the total star count. |
| `coloredStars` | `boolean` | *Deprecated* |
| `hudStarsColor` | `integer` | Hexadecimal `#RRGGBB` color of the HUD star display. |
| `levelExitDistance` | `number` | Maximum distance from the levels entry point used when exiting a level. |
| `coloredStarColors` | `table` | Table of 17 entries corresponding to individual course color indices. Each index ranges from `0` to `16`, and correspond to the following courses and colors:<br>- Course indices: `COURSE_NONE` to `COURSE_BITDW` (`COURSE_RR + 1`).<br>- Color indices: Yellow, Green, Gray, Pink, Cyan, Purple, Black, Red, Light Green, Blue, White, Turquoise, Brown, Gold, Orange, Magenta and Yellow (again). |

**Usage:**

```lua
_G.OmmApi.omm_register_game_data(areaIndex, numMips, slideLevelNum, levelStars, coloredStars, hudStarsColor, levelExitDistance, coloredStarColors)
```

<br>


### `omm_register_level_stars`

**Function:** `_G.OmmApi.omm_register_level_stars`

Register stars for the level `levelNum`. `starBits` is an hexadecimal sequence of `0` or `1` corresponding to the presence or absence of a star, starting from left. For example, `starBits = 0x1101101` means the level has 5 stars, corresponding to star numbers 1, 2, 4, 5 and 7.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `levelNum` | `LevelNum` | Level number. |
| `starBits` | `integer` | Stars in the level. |

**Usage:**

```lua
_G.OmmApi.omm_register_level_stars(levelNum, starBits)
```

<br>


### `omm_register_star_behavior`

**Function:** `_G.OmmApi.omm_register_star_behavior`

Register a star behavior from its `bhvId`, `name` and `nameCaps` (capital name). `condition` is a function that takes a `bhvParams` and returns a boolean. Only if the condition is fulfilled that the behavior is considered a star.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `bhvId` | `integer` | Behavior id. |
| `name` | `string` | Behavior name. |
| `nameCaps` | `string` | Behavior name (capital). |
| `condition` | `fun(bhvParams:integer):boolean` | Condition to fulfill to be a collectible star. |

**Usage:**

```lua
_G.OmmApi.omm_register_star_behavior(bhvId, name, nameCaps, condition)
```

<br>


### `omm_register_camera_init_preset`

**Function:** `_G.OmmApi.omm_register_camera_init_preset`

Register a camera init preset for the level `levelNum` in area `areaIndex`. `cameraDistMode` must be one of:
- `OMM_CAMERA_DIST_MODE_LOWEST`
- `OMM_CAMERA_DIST_MODE_LOW`
- `OMM_CAMERA_DIST_MODE_MEDIUM`
- `OMM_CAMERA_DIST_MODE_HIGH`
- `OMM_CAMERA_DIST_MODE_HIGHER`
- `OMM_CAMERA_DIST_MODE_HIGHEST`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `levelNum` | `LevelNum` | Level number. |
| `areaIndex` | `integer` | Area index. |
| `pitch` | `integer` | Camera initial pitch. SM64 angle. |
| `yaw` | `integer` | Camera initial yaw. SM64 angle. |
| `cameraDistMode` | `integer` | Camera initial dist mode. |

**Usage:**

```lua
_G.OmmApi.omm_register_camera_init_preset(levelNum, areaIndex, pitch, yaw, cameraDistMode)
```

<br>


### `omm_register_camera_no_collision_box`

**Function:** `_G.OmmApi.omm_register_camera_no_collision_box`

Register a camera no-collision box for the level `levelNum` in area `areaIndex`.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `levelNum` | `LevelNum` | Level number. |
| `areaIndex` | `integer` | Area index. |
| `xMin` | `number` | Bounding box X min. |
| `xMax` | `number` | Bounding box X max. |
| `yMin` | `number` | Bounding box Y min. |
| `yMax` | `number` | Bounding box Y max. |
| `zMin` | `number` | Bounding box Z min. |
| `zMax` | `number` | Bounding box Z max. |

**Usage:**

```lua
_G.OmmApi.omm_register_camera_no_collision_box(levelNum, areaIndex, xMin, xMax, yMin, yMax, zMin, zMax)
```

<br>


### `omm_register_warp_pipe`

**Function:** `_G.OmmApi.omm_register_warp_pipe`

Register a warp pipe for the level `levelNum` in area `areaIndex`.

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `levelNum` | `LevelNum` | Level number. |
| `id` | `integer` | Warp id. |
| `areaIndex` | `integer` | Area index. |
| `node` | `integer` | Warp node. |
| `dest` | `integer` | Destination id. |
| `x` | `number` | Warp pipe X position. |
| `y` | `number` | Warp pipe Y position. |
| `z` | `number` | Warp pipe Z position. |
| `pitch` | `integer` | Warp pipe pitch. |
| `yaw` | `integer` | Warp yaw pitch. |
| `roll` | `integer` | Warp roll pitch. |
| `exit` | `integer\|boolean` | Set to `true` if the pipe is only an exit pipe. |

**Usage:**

```lua
_G.OmmApi.omm_register_warp_pipe(levelNum, id, areaIndex, node, dest, x, y, z, pitch, yaw, roll, exit)
```

<br>


### `omm_register_world_update`

**Function:** `_G.OmmApi.omm_register_world_update`

Register a world update for the course `courseNum`. `worldUpdateFlags` must be one of:
- `OMM_WORLD_UPDATE_STARS_CLASSIC`
- `OMM_WORLD_UPDATE_STARS_ODYSSEY`
- `OMM_WORLD_UPDATE_STARS_NON_STOP`
- `OMM_WORLD_UPDATE_NOT_CLASSIC`
- `OMM_WORLD_UPDATE_ALWAYS`

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `courseNum` | `integer` | Course number. |
| `worldUpdateFlags` | `integer` | Update flags. |
| `update` | `fun()` | Update function. |

**Usage:**

```lua
_G.OmmApi.omm_register_world_update(courseNum, worldUpdateFlags, update)
```

<br>


---

# Hooks


Hooks allow to modify the behavior of some parts of OMM Rebirth code, enabling some level of customization depending on the mod's needs.<br>
Each mod can hook one function to each kind of hook, and can replace it at any time or even remove it by passing `nil` as the hook function parameter.

<u>Important note:</u> When a hooked function returns a non-`nil` value, it prevents all following functions from running, including the default OMM Rebirth function (which always runs last and if no hooked function returned). **Make sure to return a value (`true`, `false`) only when the hooked function does something!**

<br>


### `omm_hook_on_allow_cappy_object_interaction`

**Function:** `_G.OmmApi.omm_hook_on_allow_cappy_object_interaction`

Register a hook that's called when Cappy tries to process object interactions.<br>
*Example*: The following function allows Cappy interactions with Chain Chomps:
```lua
_G.OmmApi.omm_hook_on_allow_cappy_object_interaction(function (m, obj)
    if obj_has_behavior_id(obj, id_bhvChainChomp) == 1 then
        return true
    end
end)
```

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `func` | `fun(m: MarioState, obj: Object): boolean` | Function that takes a MarioState and the interacted object and returns `true` to allow the interaction. |


<br>


### `omm_hook_on_process_cappy_object_interaction`

**Function:** `_G.OmmApi.omm_hook_on_process_cappy_object_interaction`

Register a hook that's called when Cappy is processing object interactions.<br>
*Example*: The following function makes the Chain Chomp jump if Cappy interacts with it:
```lua
_G.OmmApi.omm_hook_on_process_cappy_object_interaction(function (m, cappy, obj)
    if obj_has_behavior_id(obj, id_bhvChainChomp) == 1 then
        obj.oSubAction = CHAIN_CHOMP_SUB_ACT_LUNGE
        obj.oChainChompMaxDistFromPivotPerChainPart = 900.0 / 5
        obj.oForwardVel = 0.0
        obj.oVelY = 100.0
        obj.oGravity = -4.0
        obj.oChainChompTargetPitch = -0x3000
        _G.OmmApi.omm_cappy_bounce_back(m, cappy)
        return true
    end
end)
```

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `func` | `fun(m: MarioState, cappy: Object, obj: Object): boolean` | Function that takes a MarioState, a Cappy object and the interacted object and returns `true` when the interaction is done. |


<br>


### `omm_hook_on_allow_cappy_mario_interaction`

**Function:** `_G.OmmApi.omm_hook_on_allow_cappy_mario_interaction`

Register a hook that's called when Cappy tries to process local Mario interactions.<br>
*Example*: The following function allows Mario to bounce on Cappy only if it's not from a Wario player:
```lua
_G.OmmApi.omm_hook_on_allow_cappy_mario_interaction(function (cappyPlayerIndex, cappySetting)
    local m = gMarioStates[cappyPlayerIndex]
    if cappySetting == OMM_SETTING_CAPPY_BOUNCE and m.character.type == CT_WARIO then
        return false
    end
end)
```

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `func` | `fun(cappyPlayerIndex: integer, cappySetting: integer): boolean` | Function that takes a Cappy player index and a Cappy setting and returns `true` to allow the interaction.<br>`cappySetting` is one of:<br>- `OMM_SETTING_CAPPY_NONE`<br>- `OMM_SETTING_CAPPY_PLAYER`<br>- `OMM_SETTING_CAPPY_BOUNCE`<br>- `OMM_SETTING_CAPPY_DAMAGE` |


<br>


### `omm_hook_on_process_cappy_mario_interaction`

**Function:** `_G.OmmApi.omm_hook_on_process_cappy_mario_interaction`

Register a hook that's called when Cappy is processing local Mario interactions.<br>
*Example*: The following function heals Mario if he bounces on a Luigi player's Cappy:
```lua
_G.OmmApi.omm_hook_on_process_cappy_mario_interaction(function (cappyPlayerIndex, cappySetting)
    local m = gMarioStates[cappyPlayerIndex]
    if cappySetting == OMM_SETTING_CAPPY_BOUNCE and m.character.type == CT_LUIGI then
        local m0 = gMarioStates[0]
        m0.healCounter = m0.healCounter + 4
    end
end)
```

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `func` | `fun(cappyPlayerIndex: integer, cappySetting: integer): boolean` | Function that takes a Cappy player index and a Cappy setting and returns `true` when the interaction is done.<br>`cappySetting` is one of:<br>- `OMM_SETTING_CAPPY_NONE`<br>- `OMM_SETTING_CAPPY_PLAYER`<br>- `OMM_SETTING_CAPPY_BOUNCE`<br>- `OMM_SETTING_CAPPY_DAMAGE` |


<br>


### `omm_hook_on_render_improved_wing_cap_gfx`

**Function:** `_G.OmmApi.omm_hook_on_render_improved_wing_cap_gfx`

Register a hook that's called when the improved wing cap gfx is about to be drawn.<br>
*Example*: The following function renders particles at Mario's hands position, leaving a trail as he flies:
```lua
_G.OmmApi.omm_hook_on_render_improved_wing_cap_gfx(function (m)
    local lhand = mario_get_hand_pos(m, true)
    local rhand = mario_get_hand_pos(m, false)
    spawn_non_sync_object(id_bhvSparkle, E_MODEL_SPARKLES_ANIMATION, lhand.x, lhand.y - 20, lhand.z, nil)
    spawn_non_sync_object(id_bhvSparkle, E_MODEL_SPARKLES_ANIMATION, rhand.x, rhand.y - 20, rhand.z, nil)
    return true
end)
```

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `func` | `fun(m: MarioState): boolean` | Function that takes a MarioState and returns `true` to render the effect. |


<br>


### `omm_hook_on_render_improved_metal_cap_gfx`

**Function:** `_G.OmmApi.omm_hook_on_render_improved_metal_cap_gfx`

Register a hook that's called when the improved metal cap gfx is about to be drawn.<br>
*Example*: The following function renders sparkles around Mario:
```lua
_G.OmmApi.omm_hook_on_render_improved_metal_cap_gfx(function (m)
    m.particleFlags = m.particleFlags | PARTICLE_SPARKLES
    return true
end)
```

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `func` | `fun(m: MarioState): boolean` | Function that takes a MarioState and returns `true` to render the effect. |


<br>


### `omm_hook_on_render_improved_vanish_cap_gfx`

**Function:** `_G.OmmApi.omm_hook_on_render_improved_vanish_cap_gfx`

Register a hook that's called when the improved vanish cap gfx is about to be drawn.<br>
*Example*: The following function renders mist particles behind Mario, depending on his speed:
```lua
_G.OmmApi.omm_hook_on_render_improved_metal_cap_gfx(function (m)
    local v = vec3f_length(m.vel)
    if v > 1 then
        local dt = math.floor(math.max(1, 50 / v))
        if m.marioObj.oTimer % dt == 0 then
            spawn_non_sync_object(bhvOmmVanishMist, E_MODEL_MIST, m.pos.x, m.pos.y + 80, m.pos.z, nil)
            return true
        end
    end
end)
```

**Parameters:**

| Parameter | Type | Description |
| --- | --- | --- |
| `func` | `fun(m: MarioState): boolean` | Function that takes a MarioState and returns `true` to render the effect. |


<br>

