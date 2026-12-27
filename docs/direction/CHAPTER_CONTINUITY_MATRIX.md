# Continuity matrix • The path of the water

Read matching rows across both tables. E = existing event, P = proposal requiring approval, O = optional existing evidence. Relative chronology avoids promising an exact journey length. The proposed same-day relief dispatch and later deliveries keep the delay consequential.

| Cut | End of preceding beat | What is known and to whom | Next objective | Why here and how they travel |
|---|---|---|---|---|
| 0 → 1 • evening to morning | P Light splits over a race course and well | Arulvendan sees the shadow. Only the audience glimpses a double reflection. | Find help for the sick | At Chera the priest keeps the account. Walk from yard to temple on the existing entrance plate. |
| 1 → 2 • departure | P Priest lends cup and map. E Outskirts hint | Both believe the flower will cure the village. He withholds his mistake. | Get beyond the forest | The marked path follows water. Continue east in the same Living scene across river by spans or raft. |
| 2a → 2b • climb | E Six ability fruits, seal, vine and upper path lead to Lotus Sanctum | Hero can reach the outlet. P Stain breaks at a root. | Pass the Forest Guardian | The shrine guards the road. Interact by the exit to enter the older Phase 3 arena. |
| 2 → 3 • first act break | E Victory and road button. P Twin marks revealed | Hero sees a threatened downstream branch. He recognizes the tiger alone. | Warn the Chola court | Take the Chola road from results to the border. Follow the tiger standard to the sentry. |
| 3a → 3b • before dusk | E Sentry, Malli, fort, gardens and physician | Physician recognizes priest. Queen hears an unverified claim. P She requests a clean local sample. | Test the garden cistern | Walk west from hall to high tank, then east to the same audience. |
| 3 → 4 • relief begins | E Sample matches. Queen lifts restrictions by audience and joins after proof. | Both know two waters carry threads. P Physician sends relief to Chera too. | Trace the shared supply | Open the lotus gate east, then interact again to take the road. Physician retains authority. |
| 4a → 4b • river and sea | E Shared crossing and blank map. P Mooring marks identify coastal route. | Queen can steer. He learns her private life if they speak. | Reach the keepers' stair | Pole through reeds together, board at the pearl coast. P Cliff conceals the inland channel. |
| 4 → 5 • following dawn | E Five waves survived, scarf offered, promises exchanged | Both have chosen a future beyond the mission. Neither knows what the court lost. | Read the mark | Climb from the unknown shore. Talk together then interact again at the gate. Read the entrance separately. |
| 5a → 5b • ascent | E Paired fins identified. Sluices open. O Keeper, tally, channel, gallery | They recognize a Pandya site. Optional evidence links Chola service to it. | Reach the living bed | Leave the temple through the spring, fortress and falling rock. These defend the water source. |
| 5 → 6 • second act break | E Victory, examine heart, dawn. P Seed falls afterward | Pair know the flower filters the river and a second bed exists. Only audience knows of second star. | Restore the palace bed | P Retrace service route in an ellipse. Enter through the lotus passage she knows. |
| 6 → 7 • last dispatch | P Queen diverts garden reserve. Hero plants sole seed. | They see the fragment and understand the second surge. The public learns of the neglected duty. | Keep water running and send relief | P Stay under the cistern for the first flush. Physician sends drops west by the border road. |
| 7 → credits • weeks later | P Recovery and race | Sister learns the truth. Both courts' surviving communities know the care schedule. | Keep the promise | P Return to Chera, then share work at court. Match sandals at tree to doorway. |

| Cut | New danger | Relationship movement | Question answered | Question carried forward |
|---|---|---|---|---|
| 0 → 1 | Full pots unsafe | Sibling rivalry becomes care | Who needs him first? His sister. | What fell? |
| 1 → 2 | Failing stores, broken crossing | Neighbour entrusted with a task | Why leave? The account points uphill. | Can he get there in time? |
| 2a → 2b | Root sweep | Confidence gives way to curiosity | What blocks him? An active guardian. | Why guard a drain? |
| 2 → 3 | Watch expects theft | Private rescuer chooses public duty | Is it local? A second supply is exposed. | Will Chola believe him? |
| 3a → 3b | Proof may fail | Suspicion becomes conditional trust | Who can vouch for him? Physician. | Is palace water affected? |
| 3 → 4 | Sealed channel costs water | Witnesses become allies | Yes, the same threads appear. | Where do the channels meet? |
| 4a → 4b | Ocean predator | Each relies on the other's skill | How to continue beyond map? By boat. | Will both reach shore? |
| 4 → 5 | Silent gate and wolf | Partners choose ordinary days | Both survive. Duty alone no longer binds them. | What did the chronicles omit? |
| 5a → 5b | Defenders and collapse | Optional confession deepens intimacy | Who built this? The lost court, with help. | What must stay alive? |
| 5 → 6 | Second intake wakes | Each asks the other to act | Why leave the flower? It cleans the springs. | Can one seed serve two needs? |
| 6 → 7 | Sister may die before germination | Queen risks standing, hero trusts others | What was lost? Shared maintenance. | Did the rider reach her? |
| 7 → credits | Future neglect | Love becomes shared routine | Relief reached her. Both promises kept. | No unresolved rescue. Care remains daily work. |

## Custody, knowledge and minimal edits

| Source | Constraint or conflict | Proposed treatment |
|---|---|---|
| ui/menu.gd, combat/encounter.gd, wood/forest.gd | Movement and Combat are independent tests. Encounter Test can duplicate the forest. Living exits at (10360, −555) within 130. | Route Begin through Living. Preserve all shortcuts under Practice or Chapters. No second Stalker requirement. |
| wood/path.gd, zones.gd | Outer Dark Forest and Stalker Clearing differ from internal OUTER_FOREST and WILDLIFE_CLEARING. | Keep IDs, use path display names in all player copy. Four lotus seeds give +5 each. Never count them as the sacred seed. |
| wood/forest.gd, ui/menu.gd | Eight lamp locations. Run metadata carries wind, root and reward counts. Title clears forest_run. | No persistent bag or full-campaign Continue implied. No change to session respawn or ability defaults on direct entry. |
| chola/kingdom.gd 197–221, quest.gd | “Take my seal east” precedes handing it to physician. Trust follows stages, both choices converge. | Replace only first order with “Go east in my name.” Clarify witness sample with “Rinse the cup here. Draw from the high garden tank yourself.” Leave seal with physician. No item flag. |
| journey/story.gd, expedition.gd | Blank river map, sea detour. Voyage stores x and seen at ship and shore in memory. | Put coastal direction in mandatory wood or departure exchange. Preserve departure, wood, shore and gate barriers. Never require road, river, coast or ridge talk. |
| mountain/region.gd, memory.gd | Wet tally and evacuation memory coexist. Woman in crown unidentified. | Let a keeper still maintain the tally. Do not date evacuation by ink or assign the crown to mother or grandmother. Mother kept lamps. Grandmother sealed oath. |
| mountain/gallery.gd, sluice.gd | Upper lamps independent of lower sluices. Pearl promises a return. | East, west, middle niche only for pearl. Lower River, Star, Flower always sufficient. No pearl means no return line. Preserve loft glass +10 separately. |
| mountain/archive.gd, memory.gd | Mountain v1 stores two generations. 3 loft, 4 keeper, 5 rest, 6 channel, 7 pearl, 9 puzzle, 10160 victory and 12 heart are distinct. | Do not repurpose flags. Preserve chapter replay, Guardian replay and recovery. A later continuation requires separately reviewed migration. Never infer seed ownership from victory. |
| mountain/memory.gd 12 | Audience learns second star. Speaker promises a seed without collecting it. | Stage the drop after the existing ending only if approved. Explain the root rule again in mandatory relief imagery. No dependency on optional text. |

## Continuity tests for story integration

Run minimum path with zero seeds and no optional speech, then full discoveries, both audience responses, every chapter shortcut, cancelled dialogue and re-entry, ship loss, Continue before and after puzzle, victory before heart, ended replay and rollback from damaged newest generation. Confirm no actor refers to an unseen confession, missing pearl or uncollected seed. No proposed story state may be written into v1.
