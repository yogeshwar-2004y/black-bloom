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
