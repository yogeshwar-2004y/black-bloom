# Black Bloom • One journey

## Audit before implementation

The isolated feature/unified-campaign worktree starts at 975f70e4495a4dc959d1b0f3905e74c602c167ed. Stage E and the uncommitted Stage D/D.1 records and driver edits stay in the original checkout. The earlier planning documents in docs/direction distinguish proposals from shipped events. The new brief supersedes the proposed chapter shortcuts and the old location of planting.

The title (scenes/main/title.tscn and scripts/ui/menu.gd) exposed movement, combat, encounter and region entry points. Movement, the sword yard and the standalone Grove encounter are developer fixtures. Living already has the Stalker. Its Chera hint did not dramatize the illness. The forest exit set forest_run in memory. Sanctum victory offered a Chola button. Chola used an ordered ten-state quest, a seal barrier and a lotus gate. The expedition kept a temporary voyage checkpoint with dialogue flags. Mountain used retry6, two validated disk generations, world flags, a companion and a post-victory heart interaction.

**Playable boundary** — Warden defeat writes 10160. It takes a separate completed examination of the heart to write 12, reveal dawn and establish the second bed. A plan to carry a seed is spoken. No seed has entered the player's possession. There is no return scene, planting, cure or final ending.

## Route contract

All paths below are relative to scenes/levels except the title. The first narrative beat shares the existing Chera environment. Solid edges describe the target playable route through dawn. Dotted edges describe proposals only.

```mermaid
flowchart TD
  T["main/title.tscn"] -->|New| W["Chera well • opening"]
  T -->|Resume| S["Validated saved location"]
  W -->|Leave home| F["phase_4_living_forest.tscn"]
  F -->|Lotus gate| G["phase_3_boss_arena.tscn"]
  G -->|Victory and water clue| C["chola.tscn"]
  C -->|Evidence and opened passage| J["expedition.tscn"]
  J -->|Shore and gate promise| M["mountain.tscn"]
  M -->|Examine the heart| D["Dawn"]
  D -.-> P["Future • palace bed"]
  P -.-> H["Future • Chera well"]
```

Resume dispatches to exactly one saved location, including an unfinished opening or road exchange. A completed exchange commits the next safe entry. Death, cancellation and reload never count as completing a conversation. Only the ordered handoffs advance the world. A checkpoint restores safe ground with the Queen beside the player where appropriate. Combat animation, moving-platform positions, alert meters and transient dialogue pages reset.

## Menu and storage design

PLAY GAME starts on the first empty slot if no valid save exists. With progress it offers Resume, New Game and Back. SAVE THE GAME opens the slot list. Show location, elapsed time where known and progress in words. Loading a named save resumes that journey. A new game uses a free slot or requires explicit replacement confirmation. Cancel is the default in destructive prompts. Input and audio settings remain on pause. During play allow an explicit confirmed checkpoint write. Automatic checkpoint rotation belongs to the active journey only.

The old user://mountain-v1.0 and .1 contain a JSON line, SHA-256 line and increasing generation. Archive validates anchor, region, HP, abilities and permitted flags. Preserve these bytes and surface the newest valid generation as a separate legacy entry. Resume into an independent campaign copy without fabricating forest discoveries, conversations or historic playtime. Never silently fall back to the old mountain on a fresh journey. New slots need independent generations, integrity and semantic checks, rollback on interrupted writes and protection for unreadable slots. Save objective milestones and inventory at safe boundaries. Do not restore a dead hero, an unboarded ship at sea or an open door without its prerequisite.

## Delivery sequence

1. Isolate the worktree and audit story, saves and existing tests. Record future requirements before touching implementation.
2. Implement validated per-journey state and the title, then add the mandatory opening, Guardian handoff and region checkpoints. Retain old developer fixtures outside player navigation.
3. Verify both input methods, legacy saves, rollback, fresh and existing slots, companion recovery and the heart-to-dawn boundary. Keep graphical, hardware and performance evidence distinct.
4. Review the two future designs in [Continuity](CONTINUITY.md) before building any return scenes. The campaign must still stop at dawn in this delivery.
