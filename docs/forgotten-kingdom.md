# The Forgotten Kingdom · 0.6.0

This fictional mountain court, its star seal and its water oath are fantasy inspired by ancient Tamilakam. They are not a claim about Pandya or Chola history.

## Route

The Queen’s Journey previously stopped after the keepers’ dialogue. Interact again at the gate to cross. The title shortcut starts with both traversal skills. Use Y / Triangle / E to read the buried seal. Advance with A / Cross / Enter. Stand still to hear the Queen. Dodge with B / Circle / Shift and attack with X / Square / J.

1. Cross Mountain Gate and ascend Forgotten Pass. Jump the two lips. Watch for the wolf’s retreat.
2. At the Abandoned Village, climb the hanging roots and move right to the loft for kiln glass (+10 health). Walk beneath it to find the channel inscription. The kiln keeper remembers the evacuation.
3. Leap the broken deck at Waterfall Ravine. Ride the stone or double jump. The Queen can use the lower roots.
4. In the Ancient Temple, move out of the falling rock marker. Turn River, Star, Flower in that order. A mistake clears the lights and resets progress. The solved door is checkpointed.
5. Stop at the Sacred Forest spring for a private conversation. Pass the wolf and face the Ruined Fortress sentinel. Keep moving past the falling stones on Cursed Mountain.
6. At Mountain Sanctum, dodge through the fist or jump the heel. Jump the expanding Fault rings. Leave the fixed Starfall column before impact. Attack during recovery. Investigate the bloom after the Guardian falls. Dawn concludes the chapter. Pause to return to the menu.

## Implementation and replacement notes

- scenes/levels/mountain.tscn hosts the existing player, pause and camera. scripts/mountain/region.gd coordinates the nine zones, soundtrack, dialogue, companion targets and in-memory recovery. terrain.gd builds floors, bridge instances, wildlife and a moving stone. sluice.gd owns the door, sequence and timed rock drops. memory.gd holds the keeper, memories and bloom.
- vista.gd and hud.gd draw the layered landscape and prompts. Temporary generated illustrations under assets/mountain include pass, seal, detail, lands0–3, foes and guardian. Replace landscape plates in top/bottom pairs with the same midpoint. Keep the gate split at its center, atlas crops in vista and icon, and the 1280 × 720 landing lines. dawn.gdshader adds shafts and mist. The approved traveler sheets and foot pivots are unchanged.
- scenes/enemies/mountain_warden.tscn derives behavior from the existing creature via warden.gd. icon.gd presents anticipation, impact, stagger tint, collapse and danger ranges. Wolf, sentinel and Guardian have 36, 68 and 210 HP. The Guardian changes at 140 and 70 HP. The Queen retreats from danger, waits at the controls and remains outside the duel. She never deals automatic damage.
- Production review needs articulated enemy walk and attack frames, additional Queen climbing and gesture frames, painted surface variety and improved waterfall motion. Preserve silhouettes, current damage timing, collision boundaries and prompt contrast when replacing artwork.

## Mac gameplay captures

[Gate](mountain/Threshold.png) · [Pass](mountain/Pass.png) · [Loft](mountain/Loft.png) · [Bridge](mountain/Bridge.png) · [Temple](mountain/Temple.png) · [Spring](mountain/Spring.png) · [Sentinel](mountain/WardenHammer.png) · [Fault](mountain/WardenFault.png) · [Starfall](mountain/WardenStarfall.png) · [Heart](mountain/Heart.png) · [Dawn](mountain/Dawn.png)
