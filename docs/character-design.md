# Phase 4 scale review • 0.4.2

The approved character textures, proportions, foot pivots and hand coordinates are preserved. Figure's uniform visual scale changes from 1.18 to 1.70. The 150-unit source cell rendered at 0.56 gives a roughly 143-pixel canvas at the new scale, or 19.8% of the 720-pixel viewport. The visible silhouette occupies less than the canvas and varies with pose. Normal-zoom captures show the hero beside the Stalker, deer, bird and Guardian. The Stalker sprite canvas changes from 115 to 140 pixels and the Guardian from 285 to 325 pixels. Wildlife dimensions are unchanged.

The player body remains 28 × 72 and the attack query remains 52 × 30. Movement, damage, health, combo timing and haptic profiles remain shared. The sword and trail are drawn inside Figure around the existing hand coordinates, so they enlarge with the artwork. Dedicated production attack poses remain an animation review item.

Movement-course and combat-yard camera edge offsets increase to leave room for the larger outward swings. The camera zoom stays unchanged. The comparison below holds position, camera and the other entities fixed while changing only the hero's visual scale.

![Before](travel/bb-ScaleBefore42.png)
![After](travel/bb-ScaleAfter42.png)

Reproduce this view with tests/presentation.gd using the graphical Godot runtime. This is a temporary inspection setup using the actual actor scenes.

# Arulvendan • Phase 2.2

![Front, profile, back and blade](Arulvendan.png)

A village protector in a dark teal shoulder wrap carries a forked vermilion scarf. The scarf trails behind the high knot, so facing stays legible when his sword is at rest. A gold leaf clasp, armlet, ochre sash, pleated ivory dhoti, dark leggings and strapped sandals carry the Chera-inspired visual language. This is a fantasy design with further cultural review pending.

| Palette role | Working color |
|---|---|
| Skin | #9C532E |
| Wrap | #173638 |
| Dhoti | #F3D7A7 |
| Scarf | #C83B1C |
| Metal | #CE9139 |
| Hair and leather | #30201B |

The sword uses a rising single edge, engraved gold vine, lotus guard, wrapped teal grip and red pommel. A separate texture lets the grip follow each pose. The profile sheets are generated original illustrations with manually specified registration. Production cleanup still needs review of individual fingers, scarf edges, color consistency and easing between extreme poses.

## Phase 2.2 scale review

Figure changed from (1.00, 1.00) to (1.18, 1.18). Facing mirrors the horizontal basis. All sheets, the blade, the frame-specific grip, the contact shadow and the trail share the original foot origin. The 0.56 sheet conversion stays intact. No individual offsets or artwork changed. The 28 × 72 body still ends at the foot origin and the 52 × 30 attack rectangle remains a sibling branch. The visible tip can extend beyond the damage region.

The camera shifts horizontally near the outer walls for outward swings. The yard health display now sits beside the heading and the player draws in front of the target. Review the following full viewport captures. Each pair freezes a single simulation pose in the refined build, renders the previous scale and restores the new scale without moving the camera or actor.

| Pose | Previous 1.00 | Refined 1.18 |
|---|---|---|
| Forest at 1× | [Before](refinement/bb-ForestBefore.png) | [After](refinement/bb-ForestAfter.png) |
| Run at 1× | [Before](refinement/bb-RunBefore.png) | [After](refinement/bb-RunAfter.png) |
| Leap at 1× | [Before](refinement/bb-LeapBefore.png) | [After](refinement/bb-LeapAfter.png) |
| Quick at 1.6× | [Before](refinement/bb-QuickBefore.png) | [After](refinement/bb-QuickAfter.png) |
| Reverse at 1.6× | [Before](refinement/bb-ReverseBefore.png) | [After](refinement/bb-ReverseAfter.png) |
| Finish at 1.6× | [Before](refinement/bb-FinishBefore.png) | [After](refinement/bb-FinishAfter.png) |
