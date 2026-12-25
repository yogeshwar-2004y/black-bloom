# Living Forest • 0.4.1

Choose **Living Forest** in BlackBloom41.app. **Encounter Test** still starts the isolated Stalker and Guardian sequence. The original combat yard and movement course remain separate.

![Chera temple](phase4/bb-Chera40.png)

## Route

1. Leave the Chera temple and light the lamp before the broken bridge. Jump across the log and the two mossy stones. Higher branches above the water lead to an optional seed.
2. Look for blue fruits along the shrine floor, above the next step and on the upper branch beyond it. The third Windfruit grants a second jump. Press Jump again near the crest. A new ground jump arms the ability once.
3. Defeat the Stalker in the clearing to release the thorn seal. Double jump up the bluff. Missing blue fruit can still be reached by going left.
4. Collect amber Rootfruit on the bluff, on the cracked platform after the moving stone and near the grotto lamp. Leave the cracked stone within 0.68 seconds. It grows back. The third fruit grants Wall Grip.
5. Land on the red cap and steer right. From the ledge, use Interact beside the vine. Hold right at the top for the automatic leap. Jump releases early. If you missed fruit, backtrack before climbing.
6. Double jump against the golden roots. Press Jump a third time to kick left onto the high branch. Steer left after the kick, then double jump right. Only marked walls support grip. The 1.12 second grip includes a short slide. Touch ground before reusing the same wall.
7. Cross the high stones and use Interact at the large lamp to face the two-phase Guardian. The four optional upper-route seeds each add five maximum HP. The Sanctum inherits abilities and bonus HP on entry and retry.

![Crossing](phase4/bb-River40.png)
![Shrine](phase4/bb-Shrine40.png)
![Clearing](phase4/bb-Wood40.png)
![Vine](phase4/bb-Vine40.png)
![Golden roots](phase4/bb-Wall40.png)
![Sanctum entrance](phase4/bb-Gate40.png)

## Session and implementation

Eight lamps activate in forward order. Set refill_at_lamp on the forest scene to control healing on activation. Falling, death and Restart Level restore health at the latest lamp, retain pickups and reset moving blocks. The Stalker returns until the first lamp beyond the seal. Returning to title or closing the app ends this run. There is no disk save for progression.

The forest scene uses scripts/wood/path.gd for ten named stretches, floor runs and pickup coordinates. Ledge owns moving and crumbling physics. Traversal owns the 110 ms jump buffer, grip timer and wall push. The existing hero, sword, body and 1.18 visual multiplier remain shared. The boss uses the original arena. Only a forest entry sets session data for that arena.

## Art handoff

The seven illustrated PNGs under assets/wood are original temporary project assets. Preserve the ground anchors, normalized crop cells in art.gd and four-by-four wildlife atlas. Replace key poses with detailed in-betweens for ear flicks, head turns, hoof contact, wing folding, langur grips and landings. Give the seed its own silhouette in place of the miniature lamp. Add dedicated scarf, hand and sword frames to the existing gust, wall slide and kick sequences. Keep the existing foot pivot, combat windows and collision surfaces. Further polish includes painted terrain variants, animated waterfall sheets, rooted branch supports, contact shadows and checking the shrine motifs with a Tamilakam art reviewer.

The distant plates dissolve by camera position. Foreground leaves, trees, mist and light move independently. Water uses moving surface highlights and spray. Wildlife follows bounded local paths and stops updating beyond 1,000 world units. Check new art at gameplay zoom with controller prompts visible. Keep the gap edges, enemy windups and hidden upper routes legible.
