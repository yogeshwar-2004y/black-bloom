# Direction review • Regression report | 27 December 2026

**Automated baseline • PASS. Production acceptance • FAIL.** Branch feature/phase-6-1-quality-remediation, commit 09927178e8c8fd68e885fc7ebef63a5b3469eb75, clean at intake. Documentation is separate from runtime. No engine changes, new game builds or release exports in this review.

## Executed on the Mac

Godot 4.8.stable.official.6b1d9928d, freshly imported Git archive, isolated home. Both runners exited 0. No ERROR or WARNING lines in the captured import and suite stdout. Counts below are lines reporting PASS, including repeat runs.

| Runner | Invocations | Passing lines | Result |
|---|---:|---:|---|
| 20 suites × 30 fixed | 20 | 654 | PASS |
| Same × 60 fixed | 20 | 654 | PASS |
| Same × 120 fixed | 20 | 654 | PASS |
| Archive init, complete, ended, retry | 4 | 69 | PASS |
| Mix checks | 4 | 58 | PASS |
| verify_refinement total | 68 | 2,089 | PASS |
| Separate quality61b at fixed 60 | 1 | 10 | PASS |

[Per-run totals](EVIDENCE/results.txt) and [additional output](EVIDENCE/safety.txt). The review ZIP also contains the 68 stdout logs under raw/ plus the import trace. Temporary log paths in original output refer to this run only.

- Trail, combat, input, feedback, Guardian and journey suites exercise movement, combo and simulated device paths. Wood, crossing, travel and river_journey exercise the later traversal and transport. Watch, Chola and accept cover guard and court flow. Expedition and shipwreck exercise the pair and waves. Mountain, mountain_keys, spacing, poses and families cover both input paths, boss, companion and presentation checks.
- Ended relaunch recovered 34 HP and victory. Checks cover both skills, 110 maximum, pearl and solved sluices. Guardian replay restored 210 boss HP. Restart and rejection of malformed slots passed. The archive runner deliberately damages disposable generations at /tmp/bloom61-relaunch.0 and .1. Never point it at a player save.
- Supplemental checks cover interruption idempotence, queued input clearing, frozen progress, resume, manual pause, keyboard resume, distinct symbols, wrong input, accepted river and solution. A script-driven interruption does not establish real window presentation behavior.

## Reproduction

Run from the checkout containing the audited commit, with GODOT set to that exact executable. Use a dedicated test machine or account with no concurrent archive runner. The guard below stops if a prior fixture exists. Preserve old logs separately.

```sh
set -eu
rev=09927178e8c8fd68e885fc7ebef63a5b3469eb75
"$GODOT" --version
for f in /tmp/bloom61-relaunch.0 /tmp/bloom61-relaunch.1; do
  test ! -e "$f" || exit 2
done
r=$(mktemp -d /tmp/bloom-direction.XXXXXX)
mkdir -p "$r/game" "$r/home" "$r/logs"
git archive "$rev" | tar -x -C "$r/game"
cd "$r/game"
export HOME="$r/home"
"$GODOT" --headless --editor --import --log-file "$r/logs/import.log" >"$r/logs/import.txt" 2>&1
sh tests/verify_refinement.sh >"$r/logs/results.txt" 2>&1
"$GODOT" --headless --script tests/quality61b.gd --fixed-fps 60 --log-file "$r/logs/safety.log" >"$r/logs/safety.txt" 2>&1
awk 'NR>1 {n+=$2} END {print NR-1,n}' "$r/logs/results.txt"
grep -c ' PASS' "$r/logs/safety.txt"
```

To regenerate the inventory from the project root use python3 docs/direction/inventory.py. It reads the pinned revision, excluding the new direction folder.

## Independent gates

| Evidence | Result | Next check |
|---|---|---|
| Current live motion, edges, full playthrough and matched Stage D pictures | NOT VERIFIED | Capture each benchmark on the same build pair. Test minimum and optional paths. |
| Current physical Xbox controller | NOT VERIFIED | Record model and connection. Test both movement methods, A jump, X combo and hold, B dodge, Y interact, dialogue, Menu, focus, disconnect, reconnect, prompts, switching and rumble enabled and disabled. Repeat with PlayStation when available. |
| New listening pass | NOT VERIFIED | Preserve earlier positive mountain review. Recheck cross-chapter joins and mute on speakers and headphones after integration. |
| Frame delivery | NOT VERIFIED | Existing 6.1B acceptance records a 12.9 s warm gap and incomplete cold probes. Historical 1.91 s remains separate. Fixed stepping offers no FPS evidence. |
| Earlier runtime diagnostic | FAIL | Reproduce self_list.h condition under debugger with visibility events, scene entry, memory, render callbacks and shutdown synchronized. |
| Release | NOT VERIFIED | Earlier matching templates missing and development wrapper unsigned. Recheck before separate release export. |

Follow [Acceptance](../quality61b/Acceptance.md), [controller procedure](../quality61b/Controller.md) and [export gate](../quality61b/Release.md). After design approval, Stage D establishes matched frames. Stage E changes one phase at a time, builds, captures and reruns tests. Stage F integrates separately approved narrative edits. Stage G requires an uninterrupted graphical review from Chera through the current ending. Preserve 6.1 and the original baseline throughout.
