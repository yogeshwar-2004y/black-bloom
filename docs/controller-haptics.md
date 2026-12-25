# Haptic feedback • macOS / Godot 4.8

Haptics listens to device changes and receives contact events from CombatController. It confirms that the active device is connected and Input.has_joy_vibration reports support before sending a motor request. Keyboard and mouse input remove the active gamepad selection. The diagnostic requested signal describes intent only. The game continues silently on unsupported devices.

| Event | Weak | Strong | Duration |
|---|---:|---:|---:|
| Quick contact | 0.22 | 0.10 | 45 ms |
| Reverse contact | 0.20 | 0.50 | 100 ms |
| Finisher | 0.42 | 0.90 | 115 ms |
| Follow-up after a 55 ms gap | 0.32 | 0.56 | 58 ms |
| Landing above 480 px/s | 0.10 | 0.20 | 55 ms |

The user reported little distinction between the first PS4 test pulses. The revised profiles use stronger duration contrast and a delayed second beat. The revision still needs tactile sign-off. An intensity multiplier defaults to 80%. Pause, loss of focus, device changes, disable, exit and new pulses stop or replace outstanding feedback. Hurt and environment profiles are available for future events. A miss never requests a combat pulse.

Retest from a fresh launch with the PS4 pad. Strike on three timed Square presses against a fresh dummy, then repeat facing away. Disable vibration, restore it, vary intensity and pause during the finishing hit. Repeat with a second device and unplug the active controller. Record device, OS, tactile result and any missed pulses.
