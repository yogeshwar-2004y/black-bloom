# Phase 5.1

The Chola door and title shortcut load scenes/levels/expedition.tscn. In scripts/journey, expedition coordinates camera, terrain, checkpoints and audio. Queen uses a separate CharacterBody2D. Vessel provides two authored AnimatableBody2D routes. Beast drives attack timing and survival. Story records completed conversations and uses the existing dialogue signal. Horizon blends plates and Overlay reuses Chola dialogue drawing. The pause layer owns dialogue input. Pause changes are deferred. A self-list diagnostic recurred in the standalone session. See [chapter guide](queens-journey.md).

# Phase 5 additions

The menu routes the forest victory or direct chapter selection to scenes/levels/chola.tscn. scripts/chola/kingdom.gd builds the level, registers zone audio, attaches traversal and stealth, and coordinates Quest and Dialogue signals. Sky and HUD are CanvasLayers. Actor draws the NPCs and guard presentation. Guard inherits Creature and queries Perception. The pause layer consumes conversation input while the tree is paused. Soundscape lazily adds six reusable music players. The audio and control settings continue to use the existing persistence paths.

[World](chola-world-design.md) · [Guard AI](guard-ai.md) · [Stealth](stealth-system.md) · [Dialogue](dialogue-system.md) · [Trust](queen-relationship.md) · [Missions](quest-system.md) · [Audio](chola-audio.md)

# Phase 1 architecture

The 1280 × 720 canvas keeps its aspect ratio. The title scene and forest level share the environment scene. The title and pause scenes use scripts/ui/menu.gd. Switching scenes frees the old level. Pause processes while the scene tree is paused and clears pause before switching scenes.

The player scene owns a CharacterBody2D with a 28 × 72 rectangle centered 36 pixels above the foot pivot and a Figure with an AnimationPlayer. Layer 1 is solid terrain, layer 2 is the player, whose mask reads layer 1. The terrain script defines horizontal runs of 32 px tiles with one rectangle per run to avoid internal seams. Vertical faces are solid. There are no slopes.

At 60 physics ticks per second the controller accelerates toward the input target, brakes without input, accepts grounded jumps and integrates gravity. After move_and_slide it selects IDLE or RUN from actual floor velocity, otherwise JUMP or FALL from vertical velocity. Only Figure flips. Its state_changed subscription can be replaced by a sprite adapter. Future combat, dodge and health components can attach to the body and observe state changes. Future checkpoints, pickups and enemy contacts belong in separate level nodes.

The level owns a bounded 3584 × 864 Camera2D targeting the player with a 150 px upward offset and smoothing speed 7. The forest uses three screen-space layers offset by fractions of camera displacement, plus a static sky and animated fireflies.

Scenes compose nodes. Scripts separate player, camera, terrain, forest and UI behavior. Assets and resources reserve locations for future artwork and data. Tests hold the input replay and macOS packager. Builds are local outputs. Docs include screenshots and test evidence.

## Phase 2

Combat Test opens scenes/levels/phase_2_combat_test.tscn. This bounded yard uses a fixed camera, the existing forest and pause scenes, a reusable player and scenes/combat/training_dummy.tscn. Movement Test still opens the original, unmodified trail. The player calls CombatController before moving and cancels an active strike on losing the floor. Figure pauses its locomotion clip until combat releases it. See combat-system.md for the physics and signal contracts.

## Controller-first input

The Controls autoload in scripts/input/controls.gd extends project.godot actions with device-independent bindings. Settings update InputMap, save a ConfigFile and notify the UI. The persistent pause or title layer tracks intentional input even while paused. It handles menu actions before gameplay. The player consumes a pending unhandled jump on the next physics step, so confirming Resume cannot trigger a jump. Combat still accepts non-echo presses with one buffered follow-up. On hit, Controls checks the active device and user preference before requesting a short pulse. Keep hardware identifiers and prompt selection inside Controls. The tests inject Godot events and isolate settings from player preferences.

## Phase 3

The two phase_3 level scenes instance the existing player, forest and pause layer, a fixed 1280 × 720 camera, a static floor and walls and one creature. The player owns separate health and dodge nodes. Layer 1 is terrain, 2 player, 3 sword, 4 target hurtbox and 5 player health. Creature bodies collide with terrain alone. The sword queries layer 4. Enemy attacks use explicit local distance tests against the player and the shared damage API. All fighters share the same parent coordinate system.

Creature handles physics and transitions. Portrait renders the active state. The encounter listens for impacts and owns HUD, hit pause, scene progression and completion. The shared menu presents Retry and Main Menu using the existing input actions. No additional autoload is needed. See [Stalker](enemy-ai.md), [health](player-health.md), [dodge](dodge-system.md), [Guardian](forest-guardian.md) and [timings](boss-combat.md).
