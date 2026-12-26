# Quiet movement

Chola attaches stealth.gd to the existing hero before physics. A held trigger or Ctrl on the ground selects the cautious walk at 42% speed and reduces the step cue to 0.08. Noise radius falls from 158 to 26 units. Jump and dodge raise it to 215, sword bursts to 350. Sneaking reduces visual accumulation to 38%. Interact, dodge and attack remain available.

Perception casts from the guard eye to the upper body against solids and layer 16 scenery. Pillars and vegetation block the ray without blocking movement. Noise uses the same occlusion test. Guards do not hear through these obstacles. Staying in front of a guard will eventually raise the alarm even while sneaking.
