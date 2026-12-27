# Mountain refinement · 0.6.1

The player reported harsh continuous wind or music. Replaced the 19-second breeze with an original temporary 62-second sheltered meadow ambience using a three-second overlap, bass reduction, treble smoothing and a 0.48 pre-encode peak cap. The two music files remain unchanged. Mountain-only six-band EQ attenuates sub-bass, upper mids and treble. The effects are removed on exit. Water and underground ambience gains are 0.36, other beds 0.43. Reduced stone mechanism and heavy attack playback gain. Music, SFX, ambience, master and haptic preferences remain independent.

The measured gate ambience peak changed from 0.092 to 0.057. Combined step, bridge, mechanism, boss and sword samples produced nonzero levels on all four buses with master peaks below 0.32. These measurements do not substitute for listening on player hardware.

# Mountain audio · 0.6.0

Original temporary generated audio in assets/audio/mountain. heights.ogg and heart.ogg are 59-second exploration and Guardian loops. breeze.ogg and grotto.ogg are 19-second ambience beds. grind.ogg and toll.ogg are five-second stone cues. Stereo Vorbis at 32 kHz. Looping assets have a one-second end-to-start blend baked in, with runtime looping from zero. Existing chapter themes and natural beds fill the remaining zones. Transitions use 2.4 seconds between zones and two seconds on boss entry. Existing bus controls, saved levels and independent haptics remain. mix6 captured nonzero signal after wrap and only one active music track. Listening and final loudness approval remain open.

# Phase 5.1 expedition

Original temporary instrumental music and effects generated for Black Bloom with Sound. Two 150-second suites supply ten 29-second Vorbis loops after one-second seam blends. In travel order they are departure, highway, wild, crossing, strand, sail, maw, refuge, ascent and summit under assets/audio/journey. Surf and squall blend with earlier canopy, grove and waterfall beds. Roar and crack are one-shots. Music changes over 3.2 seconds and beds over 2.4 seconds, with a brief hush before the creature surfaces. Independent buses and haptics remain intact. Longer arrangements, dedicated clothing and character reaction sounds, and a listening review remain open.

# Phase 4 zone transitions • 0.4.2

Ten profiles now blend background, light, mist, music gain and camera reveal settings. Two ambience players crossfade in three seconds. The shared exploration score continues at its existing playback position across zones. The original five music players remain bounded. Returning from combat fades over four seconds. The main-menu and encounter crossfades retain their earlier timings.

Raft creaks, surface-dependent timber steps and spatial water are integrated with the existing temporary audio. No new music recording was added. User buses, mute settings and event-driven vibration remain independent. The previous bass reduction and 88 Hz filter remain active.

# Phase 4 forest mix

Original temporary project audio. The existing 90-second forest_exploration.ogg was rendered again with tools/score/render.cpp after reducing sustained bass and low string gain. An 88 Hz, 12 dB/octave high-pass filter on Music also affects the other themes. Five reusable players use two-second crossfades. Stalker proximity switches to combat inside 400 units and releases beyond 600 or on defeat. Area gain changes smoothly against the forest bed.

The new tools/score/wild.cpp source supplies falls and canopy loops plus 14 one-shots. A listener follows the hero. Five pooled Ambience voices use distance attenuation, randomized pitch and a shared 330 ms interval. The river and canopy have separate spatial loops. Fruit and checkpoint cues use SFX. Master, Music, SFX and Ambience default to 80%, 45%, 70% and 35% and retain user settings. Haptics use discrete gameplay events only. All 46 Ogg resources ship inside the pack.

# Phase 2.2 • Original temporary audio

All 18 stereo Vorbis files under assets/audio are original temporary project audio. The offline score and sound design use synthesized instruments and noise. No external recording, sample pack or third-party composition is used. No third-party music credit is required. These arrangements still need listening review and production orchestration.

| Scene | File relative to assets/audio | Duration | Arrangement |
|---|---|---:|---|
| Title | music/main_menu_theme.ogg | 64 s | 60 BPM, sparse plucked answers and breathy lead |
| Movement Test | music/forest_exploration.ogg | 90 s | 64 BPM, layered bowed lines, drone, flute and light drum accents |
| Combat Test | music/combat_theme.ogg | 68.571 s | 112 BPM, lower strings, driving plucks and hand drums |
| Both levels | ambience/forest_ambience.ogg | 36 s | Wind, insects and bird calls |

The score shares a returning D pedal and related flute phrases. Notes and reflections wrap across the render boundary. Godot loops the full tracks at offset zero. Fourteen one-shots in sfx/ cover footsteps, jump, landing, sword_swing_1 through sword_swing_3, sword_impact, straw, finish, menu_select, menu_confirm, pause, resume and leaves. Each uses the .ogg extension. See [the controls](controls.md).

## Runtime

Soundscape loads the imported streams once. Music has one reusable player per theme. A two-second sine crossfade starts at the current gains, cancels any prior transition and stops inactive players on completion. The yard represents the combat encounter in this build. Entering the same scene type keeps playback running. Pausing freezes gameplay while the score and ambient bed continue. Eight SFX voices handle transients. A Master limiter guards peaks. Haptic requests remain independent of audio gain and playback.

Fresh profiles use Master 80%, Music 45%, SFX 70% and Ambience 35%. Each bus mutes at zero. Audio Settings updates gains immediately and persists them with vibration strength in user://mix.cfg. Existing saved levels take precedence. The vibration toggle uses user://controls.cfg. [Settings capture](refinement/bb-Settings22.png)

## Rebuilding the temporary material

The app only needs the imported resources. For optional regeneration, set VORBIS_OGG, VORBIS_VORBIS and VORBIS_VORBISENC to the local shared libraries for libogg, libvorbis and libvorbisenc respectively. From the repository root on a 64-bit Mac run the following with a C++17 compiler and Python 3. Regeneration replaces the project OGGs. Keep the 32 kHz stereo PCM scratch output outside the project.

```sh
scratch=$(mktemp -d)
mkdir -p "$scratch/music" "$scratch/ambience" "$scratch/sfx"
clang++ -O3 -std=c++17 tools/score/render.cpp -o "$scratch/render"
(cd "$scratch" && ./render)
python3 tools/score/encode.py "$scratch"
"$GODOT" --headless --editor --quit
```

For production replacements, retain the path and loop contract or update Soundscape and the duration checks together. Review full repeats on speakers and headphones, check mono balance and confirm the hit transients remain clear. Rebuild and rerun the packaged mix test.

## Phase 3 additions

The total is now 30 original temporary OGG assets. The same offline renderer adds guardian.ogg (80 seconds, 108 BPM) and corruption.ogg (63.529 seconds, 136 BPM) in music/. Low strings, compound metre, drums and a returning flute response intensify at half health. Both loop in full and use the same two-second crossfade. The Stalker uses the forest bed. Victory returns to forest. Previous themes and saved settings are preserved.

New sfx/ one-shots are alert for detection, lunge for lunges, rush and sweep, wound for injury, wither for Stalker defeat, awaken for Guardian entrance, slam for ground impact, bark for a Guardian hit, rupture for transformation, release for victory and evade for dodge. All are synthesized for this project without external recordings. Pass phase3 to the compiled renderer in a fresh scratch directory to render only the additions.
