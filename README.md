# OMM Rebirth

### sm64coopdx version required: `v1.5.1`

### Contributors:
- PeachyPeach
- Isaac
- Prince Frizzy

### Play testers:
- JokerFactor
- Mr.Needlemouse
- ColbyRayz! (found a lot of bugs)

### Changelogs

## v2.0 (2026/12/12)
**sm64coopdx version required: `v1.5.1`**

- Updated some things to be like OMM v8:
    - Update underwater moveset
    - Updated arrow textures
    - Added infinite camera rotation mode
    - Added improved first person camera mode
    - Added star radar
    - Added radar height indicator to know if Mario is below or above the target
    - Reduced hud element sizes (todo: OMM v8 lets you choose the size of elements)
    - Added improved star spawn cutscenes, but with a bug fix for spawning under a low ceiling
    - Updated OMM Stars menu to include a global coin counter, and adjusted menu format
    - Added v8 camera no collision boxes for vanilla SM64
    - Added dialog skipping features, auto skips level entry dialog, press B to skip any other dialog
    - Updated star dance animation for SMO anims
    - Updated water movement:
        - Added water plunge cancels, with a bonus cancel, hold B while diving to water dash
        - Updated metal water movement
    - Added top of pole cancel by pressing Z
    - Added higher gp jumps, and triple jumps where height depends on speed
    - Improved roll animation
    - Allowed triggering water diamonds with Cappy
    - Mario can bounce on Cappy at water surface
    - Faster hanging actions and corrected hanging height
    - Added Metal water hold actions, and allows Cappy to grab objects when underwater
    - Refresh Cappy bounce on star dance
- Added a custom timer instead of using Mario's object timer for animating elements
- Added custom star color orders, so romhacks can choose star colors per level
- Made hud radar arrows interpolated
- Automatically disable OMM hud for custom huds that don't check for OMM
- Added custom blue coin switch numbers that are actually blue
- Fixed air kicking the correct way this time, using the HOOK_ON_INTERACTIONS hook
- Fixed a critical bug from 1.4 where many objects could allow entering hands free
- Fixed a softlock on death in cap levels where the music should play cap music on entry
- Fixed camera collision detection by using SM64's camera surface detection modes
- Allowed hitting wiggler with Cappy
- Made OMM pipes solid while exiting the pipe
- Allow hanging on a ceiling from a wallkick
- Fixed fake ledge grabs
- Fixed killing large Goombas with Cappy
- Fixed intangible lost coins
- Enhanced star detection system that works with "unsupported" romhacks, with high accuracy
    - This has support for romhacks that use the eighth star mod
    - Automatically detects the slide star
    - Automatically detects how many stars Mips can give
- Added animated star rays via the new display list manipulation features from coop
- Brought back OMM style star and red coin numbers, without overriding the texture entirely
- With romhacks where colored stars are disabled, an outline was added to the stars in the OMM stars menu
- Added buttons binds when the game is paused to give quick access to the menus:
    - Press the `X` button to open the OMM Settings menu
    - Hold the `L` button to show the levels stars
- Added settings presets
- Added HUD size setting

## v1.4 (2024/09/06)
**sm64coopdx version required: `v1.0.0`**

- Fixed button presses in the pause menu
- Fixed shell music being toggled by other players
- Allowed ledge grabs out of normal kicks (accurate to ex-omm)
- Fixed air kicking walls
- Made the OMM camera respect SURFACE_FLAG_NO_CAM_COLLISION
- Removed forced OMM number textures
- Exposed a few OMM camera functions
- Reset cap music on fake level reset
- Fixed script errors caused by a recent coop update patch
- Added sparklies for ColbyRayz

## v1.3 (2024/05/02)
**sm64ex-coop version required: `v36`**

- Fixed a bug with holding L on the pause menu to open the OMM stars menu
- Fixed a bug where star radars would not show another star radar if a different radar was active while the star spawned
- Replaced vanilla orange number textures with OMM's number textures (coopdx only)
- Added regular OMM's custom shell swimming
- Added regular OMM's improved cap durations for metal and vanish cap
- Added a vertical wind cancel after 15 frames of not being in wind
- Added spin cancel to airborne cappy throw
- Fixed OMM warp pipes not updating warp position upon death
- Fixed JRB ship not resetting sunken state on level change
- Cappy is no longer updated during warp transitions to prevent bugs caused by Cappy interacting with objects during warps

## v1.2 (2023/11/27)
**sm64ex-coop version required: `v36`**

- sm64ex-coop v36 compatibility
- Added a bunch of object fixes from regular OMM
- Removed Cappy despawn on player connect/disconnect
- Hold L during pause to show the stars display
- New features made possible by v36:
    - Fixed Mirror Mario's shadow while rolling
    - Spawn Mario's particles in the mirror
    - Added a fake Cappy for the mirror
    - OMM menus now render above SM64 transitions

## v1.1 (2023/07/22)
**sm64ex-coop version required: `beta 35`**

- Toggle for Odyssey Moveset
- Toggle for Improved Power-ups
- Lost coins are now calculated on player's local coin counter instead of shared global counter
- Reduced maximum number of lost coins dropped per death from 20 to 10
- A bunch of bug fixes and enhancements
- Pasta Castle compatibility
- Rom-hack support for "Super Mario 64: The Underworld"

## v1.0 (2023/05/03)
**sm64ex-coop version required: `beta 35`**

- Initial release
