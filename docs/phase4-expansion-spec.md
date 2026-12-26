# BLACK BLOOM — PHASE 4 EXPANSION
## CONNECTED TRAVEL, BRIDGES, RAFTS, TRANSITIONS AND CHARACTER SCALE

This is a mandatory extension to the Phase 4: The Living Dark Forest development specification.

All requirements below must be implemented as part of Phase 4.

Do not treat them as optional visual enhancements.

## 1. CONNECTED WORLD DESIGN

The Dark Forest must feel like one continuous explorable world.

The player should travel naturally between:

1. Chera village outskirts.
2. River crossing.
3. Ancient forest shrine.
4. Outer forest.
5. Wildlife region.
6. Windfruit grove.
7. Vertical forest.
8. Rootfruit grotto.
9. Deep forest.
10. Lotus Sanctum.

Do not make the player feel as though they are navigating unrelated test rooms.

Use natural transitions, connected paths, landmarks and environmental storytelling.

Prefer connected scenes or carefully managed scene transitions that preserve player position, world continuity and audio state.

Avoid unnecessary loading screens.

If loading is necessary, hide it behind an appropriate camera transition, environmental wipe or brief cinematic transition.

## 2. BRIDGE SYSTEM

Implement multiple traversable bridge types.

Required:

A. Wooden rope bridge.

B. Suspension bridge.

C. Ancient stone bridge.

D. Partially broken wooden bridge.

E. Natural root bridge.

### Wooden rope bridge behaviour

- Individual visible timber planks.
- Rope supports.
- Slight movement or sway.
- Subtle reactions to player footsteps.
- Correct player collision.
- Natural visual connection to both banks.
- Appropriate water or valley depth underneath.

The bridge must feel slightly flexible without making platforming unreliable.

The collision surface must remain stable and predictable.

### Broken bridges

Use missing planks and broken sections to create jumping challenges.

Include alternative routes or collectibles where appropriate.

Ensure the player can correctly judge gap distance.

Do not create invisible collision surfaces that do not match the artwork.

### Bridge audio

Include subtle:
- Wooden creaking.
- Rope movement.
- Footstep changes on timber.
- Wind movement.
- Water below.
- Occasional plank sounds.

Avoid repeating the same creak continuously.

## 3. WOODEN RAFT SYSTEM

Create a reusable interactive wooden raft.

The raft must provide a genuine gameplay traversal experience.

### Visual requirements

- Original timber construction.
- Visible wooden planks.
- Rope or binding details.
- Natural water interaction.
- Subtle floating and bobbing.
- Slight rotation or movement caused by water.
- Appropriate shadows and reflections where supported.

### Gameplay

The player must be able to:

1. Discover the raft near a riverbank.
2. Board the raft.
3. Stand safely on it.
4. Activate its travel mechanism using the interact action.
5. Travel across the river.
6. Remain grounded on the moving raft.
7. Dismount safely at the destination.
8. Continue exploring on the other riverbank.

Use a controlled, authored travel path with natural variation rather than unpredictable physics that makes the raft difficult to use.

The raft should be carried by a believable river current.

If steering is implemented, use accessible controller input and keyboard alternatives.

Do not make steering mandatory if it complicates the experience unnecessarily.

Use stable moving-platform logic so the player follows raft velocity without sliding off or becoming stuck.

The raft must have correct collision, boarding and dismount behaviour.

### Water interaction

Add:
- Subtle wake.
- Water ripples.
- Current movement.
- Splash effects when appropriate.
- Water ambience.
- Raft timber sounds.
- Appropriate transition in river audio.

The player should feel the difference between standing on solid ground and travelling on a raft.

## 4. TRAVEL AND CAMERA PRESENTATION

Make the journey visually engaging.

Use:
- Camera look-ahead where suitable.
- Gradual camera reveals.
- Environmental composition.
- Foreground and background depth.
- Natural landmarks.
- Waterfall reveals.
- Distant forest silhouettes.
- Ancient structures.
- Vertical scenery.

At important area boundaries, use a brief, controlled camera pan or framing adjustment to reveal the next landscape.

Do not make ordinary movement uncomfortable with excessive camera movement.

Keep the player visible and the playable area understandable.

Avoid abrupt camera snapping between areas.

Do not sacrifice platforming precision for cinematic camera movement.

## 5. DISTINCT ENVIRONMENT TRANSITIONS

Every major environment must have a recognizable visual and audio identity.

Create an environment-zone system.

Each zone should define:

- Zone ID.
- Visual background set.
- Lighting parameters.
- Atmospheric effect settings.
- Ambience track.
- Music track or music state.
- Reverb or audio mix where appropriate.
- Transition duration.

Suggested environment profiles:

CHERA_OUTSKIRTS:
Warm, open, green and inhabited.
Village ambience and distant natural sounds.

RIVER_CROSSING:
Open water, river reflections and wet stone.
Flowing water, birds and gentle exploration music.

ANCIENT_SHRINE:
Aged stone, roots, carved architecture and shafts of light.
Wind, faint bells and mysterious atmospheric music.

OUTER_FOREST:
Dense vegetation, mist, canopy and wildlife.
Birds, insects, leaves and forest exploration music.

VERTICAL_FOREST:
Large trees, elevated scenery and open canopy views.
Wind, branch creaks and distant wildlife.

DEEP_FOREST:
Dark vegetation, unusual plants and evidence of Black Bloom.
Lower, more mysterious musical atmosphere.

LOTUS_SANCTUM:
Ancient structure with corrupted natural energy.
Distinct encounter music and environmental tension.

## 6. AUDIO TRANSITION SYSTEM

Use a zone-based audio transition system.

When the player enters a new environment zone:

1. Detect the zone.
2. Identify its target music and ambience.
3. Crossfade the previous music.
4. Introduce the new ambience.
5. Fade distant environmental effects appropriately.
6. Avoid duplicate music players.
7. Preserve the user's audio settings.
8. Continue sound effects without interruption.

Suggested starting crossfade times:

- Music: 3–5 seconds.
- Ambience: 2–4 seconds.
- Environmental effects: 1–3 seconds.

Tune these values to the experience.

The player must feel the atmosphere changing even before the new location is fully visible.

Do not start a completely new music file abruptly at each boundary.

Where appropriate, use musical stems, short transitions or common motifs to maintain continuity.

### Audio quality requirements

Remove unpleasant:
- Sub-bass rumble.
- Repetitive buzzing.
- Artificial vibrating tones.
- Harsh high-frequency noise.
- Excessive pulsing.
- Unnecessary volume spikes.

The audio should create atmosphere, not fatigue.

Avoid continuous vibration-like sounds in the music.

Controller haptics must remain independent and triggered only by meaningful gameplay events.

## 7. CHARACTER AND MOVABLE ENTITY SCALE

Use the relative on-screen proportions of premium hand-drawn Metroidvania games as a visual readability reference.

Hollow Knight: Silksong may be used as a reference for character prominence and scale only.

Do not copy any character, animation, sprite, design, map or visual asset.

At the project's 1280 × 720 base viewport, use these starting visual targets:

- Arulvendan: approximately 17–20% of viewport height.
- Standard moving humanoid enemies: approximately 13–19%.
- Small wildlife: approximately 5–12%.
- Medium creatures: approximately 12–22%.
- Major bosses: approximately 35–55%.

Treat these as visual-design targets, not fixed physics dimensions.

Inspect the actual game at the normal gameplay camera zoom.

Make the hero and moving characters readable without overwhelming the environment.

### Scaling implementation

- Use visual sprite scaling or artwork adjustments.
- Preserve character proportions.
- Preserve animation alignment.
- Preserve foot pivots.
- Recalculate visual offsets where required.
- Keep sword positioning aligned with the hand.
- Keep attack hitboxes aligned with the intended attack.
- Adjust collision geometry separately and only where justified.
- Do not scale the entire player physics body blindly.
- Keep character scale consistent across connected environments.
- Ensure different character types have believable proportions relative to one another.

Create a character-scale reference sheet or scene demonstrating Arulvendan, the Stalker, wildlife and a representative boss together.

Take screenshots at the normal game camera zoom.

If Arulvendan already has a suitable size, retain it instead of applying another unnecessary scale increase.

## 8. PLATFORM AND TERRAIN VARIETY

Include all previously specified terrain types:

- Natural ground.
- Uneven rock formations.
- Mossy stone.
- Thick roots.
- Narrow branches.
- Fallen logs.
- Crumbling platforms.
- Moving platforms.
- Bounce mushrooms.
- Hanging vines.
- Stepping stones.
- Wooden bridges.
- Root bridges.
- Stone bridges.

Make sure each terrain design has matching collision and visual geometry.

Vary platforming sections instead of repeating identical jump gaps.

## 9. TESTING

Add the following tests.

### Bridge tests

BR01 — Player walks onto wooden bridge.
BR02 — Bridge collision supports player.
BR03 — Bridge sway does not destabilize movement.
BR04 — Broken bridge gap is readable.
BR05 — Player can jump across broken bridge.
BR06 — Root bridge collision works.

### Raft tests

RA01 — Raft is discoverable.
RA02 — Player can board.
RA03 — Player follows raft movement.
RA04 — Interact activates raft travel.
RA05 — Current carries raft along its path.
RA06 — Player remains stable.
RA07 — Player can dismount at destination.
RA08 — Restart resets raft correctly.

### Transition tests

TR01 — Chera to river visual transition.
TR02 — River to shrine visual transition.
TR03 — Shrine to outer forest visual transition.
TR04 — Outer to vertical forest transition.
TR05 — Deep forest to Lotus Sanctum transition.
TR06 — Music crossfade works.
TR07 — Ambience crossfade works.
TR08 — No duplicate music players.
TR09 — No abrupt audio discontinuity.
TR10 — Camera remains stable during transitions.

### Character scale tests

CS01 — Hero scale verified at normal camera zoom.
CS02 — Stalker scale verified against hero.
CS03 — Wildlife scale verified against hero.
CS04 — Boss scale verified against hero.
CS05 — Character feet remain aligned.
CS06 — Sword and hitboxes remain aligned.
CS07 — Moving characters remain visible and readable.

Perform manual playtesting using the physical controller.

Run earlier phase regression suites as well.

## 10. ACCEPTANCE CRITERIA

Phase 4 is not complete unless:

- Bridges are physically traversable.
- Wooden raft is usable.
- Raft journey works without player slipping or detaching unexpectedly.
- Connected environments feel visually different.
- Audio changes gradually with location.
- Character scale is reviewed and consistent.
- The player can understand where they are travelling.
- Controller journey is comfortable.
- Keyboard journey remains supported.
- Previous enemy and boss encounters continue to work.
- All test results are documented.

Do not claim features are complete based only on scene screenshots.

Test the actual playable route.

Stop after Phase 4 and wait for approval before Phase 5.

The permanent requirements in ../AGENTS.md also apply to every development prompt and implementation of this specification.


# Black Bloom permanent development requirements

Apply this entire file to every phase, system, level, task and review. Include these requirements in every subsequent Black Bloom development prompt. If the recipient cannot read the repository, paste this file into the prompt. Keep this file with the project across branches. Preserve existing gameplay and testing history.

## Visual direction

Create an original premium illustrated dark-fantasy world influenced by ancient Tamilakam. Research and reflect the architecture, temples, landscapes, flora, clothing, jewelry and weapons of the relevant region. Avoid 8-bit or 16-bit styling, pixelated sprites, generic arcade interfaces, empty backgrounds, unlit scenes and visibly repetitive tiling. Never treat primitive placeholder shapes as final art.

Plan detailed painterly characters, fluid animation, layered compositions, appropriate dynamic lighting and shadows, atmospheric particles, mist, dust, moving foliage, detailed terrain and architecture, original weapon trails and combat effects, considered typography and polished menus. Design cinematic transitions and boss introductions when relevant. Preserve silhouettes, landing edges, attacks and input readability. Use temporary art during implementation only. Label it, define its replacement contract and document the production art, animation and integration work for each feature. Rendering placeholders cannot pass visual sign-off.

## Controller-first interaction

Physical controllers are primary. Support PlayStation, Xbox and compatible gamepads where the OS and Godot expose them. Maintain equivalent keyboard and mouse paths. Use configurable abstract InputMap actions. Keep device codes in the input layer and tests, outside gameplay scripts.

| Action | Gamepad | Keyboard or mouse |
|---|---|---|
| move_left / move_right | Left stick or D-pad | A / D or arrows |
| jump | South | Space |
| attack | West | J or left click |
| dodge | East when implemented | Shift |
| interact | North | E |
| pause | Start, Menu or Options | Escape |
| confirm | South in menus | Enter |
| cancel | East in menus | Escape |

Every screen and setting, including restart, must work without a mouse. Provide visible focus, D-pad and analog navigation, bounded repeat, confirm, cancel, correct contextual button labels, automatic device switching, hot-plug, disconnect handling and configurable dead zones. Maintain input settings and optional vibration with a user toggle where supported. Prioritize comfortable reach during combat, one action per intentional press, reliable buffering and responsive rapid sequences. Never auto-repeat attacks on hold.

## Verification and quality gate

Every phase requires controller-specific tests and full regressions after changes. Exercise device detection, connection, disconnection, reconnection in play, both movement methods, jump, attack, combo timing, dodge when available, all menus, settings, pause, resume, restart, input switching and prompts. Run tests/trail.gd, tests/combat.gd and tests/controller.gd at fixed 30, 60 and 120 FPS with 60 Hz physics. Test supported physical hardware when available. Record device, method, results, limitations and user-reported observations separately. Never infer hardware verification from synthetic input. Keyboard success alone cannot pass controller review. Keep controller and production visual sign-off independent. Do not start a new phase without user direction.
