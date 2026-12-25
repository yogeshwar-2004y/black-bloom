# Player health

Health extends the sword damage receiver. The 28 × 72 area shares the unchanged body shape on layer 5. Enemy attacks compare position and elevation in encounter coordinates and call take_damage once per attack. Only accepted hits interrupt a combo. The player receives a horizontal impulse, hurt pulse, wound sound, visual reaction, 0.18 s stun and 0.95 s flashing immunity. Starting maximum is 100 HP.

At zero, disable jump, dodge and sword input, fall and fade, then present Fallen. Retry reloads the current scene with fresh health, state, timers, particles and hitboxes. A boss retry begins at the entrance with 170 HP. Main Menu returns to title. No save file is involved.
