# Phase 1 architecture

The 1280 × 720 canvas keeps its aspect ratio. The title scene and forest level share the environment scene. The title and pause scenes use scripts/ui/menu.gd. Switching scenes frees the old level. Pause processes while the scene tree is paused and clears pause before switching scenes.

The player scene owns a CharacterBody2D with a 28 × 72 rectangle centered 36 pixels above the foot pivot and a Figure with an AnimationPlayer. Layer 1 is solid terrain, layer 2 is the player, whose mask reads layer 1. The terrain script defines horizontal runs of 32 px tiles with one rectangle per run to avoid internal seams. Vertical faces are solid. There are no slopes.

At 60 physics ticks per second the controller accelerates toward the input target, brakes without input, accepts grounded jumps and integrates gravity. After move_and_slide it selects IDLE or RUN from actual floor velocity, otherwise JUMP or FALL from vertical velocity. Only Figure flips. Its state_changed subscription can be replaced by a sprite adapter. Future combat, dodge and health components can attach to the body and observe state changes. Future checkpoints, pickups and enemy contacts belong in separate level nodes.

The level owns a bounded 3584 × 864 Camera2D targeting the player with a 150 px upward offset and smoothing speed 7. The forest uses three screen-space layers offset by fractions of camera displacement, plus a static sky and animated fireflies.

Scenes compose nodes. Scripts separate player, camera, terrain, forest and UI behavior. Assets and resources reserve locations for future artwork and data. Tests hold the input replay and macOS packager. Builds are local outputs. Docs include screenshots and test evidence.
