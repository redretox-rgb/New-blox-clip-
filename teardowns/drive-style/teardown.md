# "Ricks video" folder: 5 animated story Shorts, style teardown

Source: Google Drive folder "Ricks video" (5 files, downloaded 2026-12-04). One creator style, 1 channel name visible in a filename ("Ricks Clips").
Format: vertical 9:16 Shorts, 30 fps, 59-65 s each. 4 are 1080x1920, "Railroads" is 720x1280.
Performance: not in the files (no view counts), so nothing here claims what performs best.
Analysed: 2026-12-04, reverse-video skill + an every-frame pass. **9,330 of 9,335 frames analysed by script (99.95%)** and every frame viewed on 79 contact sheets of 120 consecutive frames (4 s each). Frame-by-frame notes: `frame-notes/01..05-*.md`.

| # | Video | Length | Work folder |
|---|---|---|---|
| 1 | How Mine Salting Worked | 61.1 s | `work/mine-salting` |
| 2 | Why Perfect Railroads Don't Work | 65.3 s | `work/railroads` |
| 3 | The Ancient Jar That Warned an Empire | 64.8 s | `work/ancient-jar` |
| 4 | (youtube-0m6G8pDtzNs) It's impossible to get fired in Japan | 60.6 s | `work/v0m6G8pDtzNs` |
| 5 | (youtube-aD73kaL_PtY) The tree beside an empty road | 59.5 s | `work/vaD73kaL_PtY` |

All five count as "the last 5": the folder holds exactly five videos.

## The style in one paragraph

A one-minute "how did that weird thing happen" story, told by one fast male narrator who never pauses, over a tense music bed. It's drawn as cheap-looking flat 2D cartoon faces (dot eyes, line mouths, round heads, stick limbs) placed inside rich, cinematic 3D sets lit like a film. The camera is almost always moving: orbits, push-ins, fly-throughs. Most scene changes aren't cuts. They're camera moves, characters walking through the lens, or quick cross-dissolves. One white word at a time sits at 70% of the frame height for the whole video. Every claim the narrator makes is shown literally on screen the moment it's said, often as a sight gag or a sign with the joke written on it. The light and colour change with the story's mood: warm when things are fine, cold or night when danger comes, and the brightest shot is the payoff. It opens on the strange action as a fact, gets mocked, turns, and ends on the explanation with the last word. No call to action.

**What defines it**, ranked by how much each changes the feel:
1. **The narration formula**: strange act stated in the first 3 s, then "You see," backstory, mockery, a time-skip turn, a reversal, and the mechanism explained. Talking 98-100% of the time at 201-227 wpm (measured).
2. **Flat 2D faces in a lit 3D world** (seen in every frame). The cheap faces make it funny and the film lighting makes it feel premium.
3. **One word per caption, centred at 70.5% height**, white with a thick black outline, held 0.25-0.37 s, appearing ~0.13 s *before* the word (measured, all 5).
4. **Continuous camera motion with "invisible" transitions**: 40-72% of frames have camera movement (measured). Cross-dissolves of 3-12 frames, body wipes and push-past-face moves replace most cuts (seen).
5. **Literal visualisation of every phrase**: a sign, a prop, a sight gag or a diagram each time (seen ~6-10 per video).
6. **Lighting that tells the story clock**: warm, then cold or night, then the payoff at the brightest moment (measured per-frame luma and warmth, seen).

## Hard numbers

From `measures.json` for each video, `compare.md`, and the every-frame pass (`work/<id>/perframe/events.json`).

| Metric | 1 Mine | 2 Rail | 3 Jar | 4 Japan | 5 Tree | Read |
|---|---|---|---|---|---|---|
| Length (s) | 61.1 | 65.3 | 64.8 | 60.6 | 59.5 | STEADY ~60-65 |
| Words / wpm while talking | 231 / 227 | 218 / 201 | 234 / 217 | 224 / 226 | 218 / 221 | STEADY |
| Talking (% of time) | 99.8 | 99.7 | 99.9 | 98.4 | 99.4 | STEADY |
| Longest pause (s) | 0.26 | 0 | ~0.3 | 0.42 | 0.28 | STEADY: no pause ≥0.5 s |
| First word | 0.0 s | 0.0 s | 0.0 s | 0.0 s | 0.0 s | STEADY |
| Words in first 3 s | 12 | 9 | 13 | 10 | 11 | STEADY |
| Words / sentence | 12.2 | 11.5 | 11.1 | 14.0 | 15.6 | ~11-16 |
| "you" per 100 words | 0.9 | 2.8 | 0.9 | **8.9** | 0.9 | 4 is 2nd person |
| Detected cuts / min | 24.5 | 6.4 | 15.7 | 22.8 | 21.2 | VARIES (see §2) |
| Camera moving (% frames) | 54.5 | 65.2 | 58.8 | 71.6 | 39.7 | always high |
| Caption words / hold | 1 / 0.25 s | 1 / 0.37 s | 1 / 0.37 s | 1 / 0.30 s | 1 / 0.30 s | STEADY |
| Caption centre y / height | 70.5% / 4.3% | 70.5% / 4.4% | 70.5% / 4.4% | 70.5% / 4.5% | 70.4% / 4.3% | STEADY |
| Caption vs voice | -0.10 s | -0.13 s | -0.18 s | -0.14 s | -0.14 s | leads the word |
| Median luma (0-1) | 0.39 | 0.45 | 0.40 | 0.55 | 0.47 | mid, never dark overall |
| Median black / white point | 0.09 / 0.92 | 0.13 / 0.89 | 0.12 / 0.90 | 0.10 / 0.85 | 0.13 / 0.88 | lifted blacks |
| Median saturation | 0.57 | 0.48 | 0.41 | 0.40 | 0.28 | VARIES by world |
| Median warmth (R-B) | +0.26 | +0.12 | +0.13 | **-0.14** | +0.05 | warm, except 4 |
| Shadow tint (Lab a,b) | +9,+8 brown | +19,-4 magenta | +13,-5 magenta | +16,-24 blue-violet | 0,+2 neutral | never grey-black |
| Loudness | -14.1 LUFS | -14.1 | -14.1 | -14.1 | -14.0 | STEADY |
| Music bed under voice | -16.8 dB | -20.0 dB | -21.5 dB | -22.6 dB | -18.6 dB | STEADY ~-20 dB |
| Added SFX (confident) | 8 | 1 | 3 | 4 | 12 | sparse |

## 1. Script and structure

Archetype: **story-explainer** ("strange true-ish phenomenon, told as a mini-story, explained at the end"). It's a hybrid of in-media-res story and myth-bust.

### Beat map (the same skeleton in all 5)

| Time (typical) | Beat | What it does | On screen | Device |
|---|---|---|---|---|
| 0.0-3.5 s | **Strange act** | One sentence stating an odd action as a fact. Subject + weird verb + object. | The act itself, at frame 0 (shotgun loaded with gold; rails being sawn; a ball in a dragon's mouth; an ejector seat; a tree planted) | curiosity gap, result-first |
| 3-10 s | **"You see,"** | Backstory and stakes in 2-3 sentences. "You see" appears in all 5 (mine 9.2 s, rail 3.4 s, jar 7.4 s, tree 4.2 s; Japan holds it for the reveal at 49.6 s). | Wide establishing shot that literally shows the stake (deep canyon, huge army, empty road) | context + stakes |
| 10-25 s | **Mockery / opposition** | Someone important laughs or calls it stupid. The hero holds firm. | Laugh cycle, purple angry face, a headline prop | underdog, open loop |
| 20-40 s | **Escalation, 2-3 steps** | Each step one sentence; "Then…", "So…", "But…". Things get worse for the hero or better for the rival. | One sight gag per step (calendar pages tear off, a counter flips 7→0, the hat flies off) | rule of three |
| ~35-45 s | **Time-skip turn** | "Next morning", "Then summer comes", "Then one night", "One Monday", "The second his cruiser's fixed". | Cross-dissolve + a big lighting change (day→night, cold→hot) | pattern interrupt |
| 40-55 s | **Reversal / catastrophe** | The world proves the hero right, or the system wins. | Biggest effect of the video: explosion, earthquake ruins, crash, empty desk | payoff |
| last 10-15 s | **Mechanism** | Plain explanation of why it works (thermal expansion, pendulum seismometer, target fixation, labour law). Sometimes after a spoken question ("So how does this keep happening?"). | 3D diagram views: inside the jar, rock strata, rails turning thermal colours, a POV windscreen with a sign naming the concept | explainer |
| last word | **End** | The video ends on the final word, with a 0.4-0.5 s hold. | Last image = the proof (gold vein, fireball, fault line, a lonely window, the car meeting the stump) | loop-friendly, no CTA |

**Hook anatomy (0-3 s)**: visual = the act already happening at frame 0 (seen in all 5). Spoken = the act stated flatly, 9-13 words in 3 s (measured). Text = the caption starts on word 1 at 0.0 s. First camera event: the camera pushes in or a cut lands by 0.9 s in 3 of 5 (measured first cut 0.87 s, 0.83 s, 0.13 s); videos 2 and 5 use a continuous move instead. Promise = unspoken: "why would anyone do that?"

**0-15 s**: the stake is always shown big (a scale reveal): the canyon "so deep you can't see the bottom" plus a lamp falling into it; the army filling the road; the road "dead straight for miles" from an aerial (seen).

**Retention devices** (seen and measured):
- **Open loop held for ~40 s**: the strange act is only explained in the last 10-15 s.
- **Mockery line in a character's voice** at 15-25 s ("You're wrecking my railroad!"-type outburst). The narrator does the voice himself (one voice, heard).
- **One spoken question per video** (measured 1-2), placed as a re-hook: either the sidekick's confused line early or "So how does this keep happening?" before the mechanism.
- **Music drop**: in video 5 the music stops for ~1 s at 16 s and 31 s, right on the punchlines (heard). The others keep the bed continuous.
- **No dead air**: no pause over 0.5 s in any video (measured).

**Language**: present-tense narration ("he loads", "his buddy watches") (seen in the transcripts), short declarative sentences of 11-16 words, almost no "I" (0-1.3 per 100 words). Concrete specifics replace numbers: "a finger-wide gap", "a coin… a sheet of paper", "as thick as your arm, 10 feet past" (paraphrase). Casual connectors: "So", "But", "Then", "Meanwhile", "Still". Video 4 is the exception: second person throughout ("Imagine your boss walks you past your desk…" type), "you" 8.9 per 100 words.

**CTA**: none in any video. No subscribe, no comment prompt, no end card (seen, last frames).

**The formula** (new words, not theirs):
1. **[Strange act, 0-3 s]** "She buried a piano in her front yard, keys up."
2. **[You see + stakes, 3-10 s]** "You see, the town holds a flood every spring, and whatever's left standing gets the prize."
3. **[Mockery, 10-20 s]** "The mayor laughs so hard he drops his hat. 'You're planting furniture now?'"
4. **[Escalation x2-3, 20-38 s]** "So she buries a second one. Then a third. The neighbours start charging people to look."
5. **[Time-skip turn, ~38 s]** "Then the rain comes."
6. **[Reversal, 40-50 s]** "Every house on the street floats away, except hers, pinned down by four tonnes of piano."
7. **[Mechanism, last 10-15 s]** "Wet soil turns to soup, but heavy, wide objects spread the load and act like anchors…"
8. **[End on the last word.]** No outro.

Closest known format: the "untold story / why X works" explainer Short, told as a fable with a twist. It's new compared with most explainer Shorts in that it never addresses the viewer (except video 4) and never asks for a follow.

## 2. Pacing

- **Detected cut rate varies (6.4-24.5/min), but scene changes are steady at roughly every 2-3 s.** The cut detector undercounts this style: in video 2 it found 7 cuts, but the every-frame pass shows ~10 cross-dissolves, ~8 foreground or body wipes and several camera flights to new locations (seen, `frame-notes/02-railroads.md`). Video 3 has only 2 hard cuts and ~22 dissolves. Treat "a new picture every ~2.5 s" as the rule, and "a hard cut" as only one of four ways to get it.
- **Cuts land on word starts**: 74-100% of detected cuts fall within ±0.12 s of a word start (measured). Picture changes follow the voice, not the music (on-beat cuts are near chance: 28% vs 17% expected in video 1, measured).
- **Information rate**: one new literal visual per sentence. Sentences are ~3.3 s at 220 wpm with 12 words, which matches the 2.4-3.6 s mean shot length in videos 1, 3, 4, 5 (measured).
- **Shot length**: mostly 1.5-5 s. 9-35% of shots are under 1 s (quick inserts and macros), and the long holds (5-7.5 s) are dialogue or reaction beats (measured, seen).
- **Pacing map**: `img/<id>_pacing_map.png`. Speech rate is flat across tenths (e.g. 193-211 wpm in video 2, measured). The rhythm comes from the picture, not from the voice speeding up or slowing down.

## 3. Shots, framing and layouts

| Composition | Share (approx., seen) | Used for | Example |
|---|---|---|---|
| Wide or medium of the character in a full 3D set, centred | ~40% | narration, acting, dialogue holds | mine 0:36-0:43 (rich guy laughing) |
| Establishing aerial or scale-reveal wide | ~10% | stakes, location, "for miles" | rail 0:04-0:08 canyon flight; tree 0:05-0:08 |
| Macro insert of the key object | ~15% | the mechanism or the proof | gold flake in the pan; frog's mouth; rail gap |
| Prop-text close-up (sign, newspaper, calendar, phone UI) | ~10% | carrying the joke or the stat | "MILLIONAIRE DUE TOMORROW"; "DAYS SINCE LAST CRASH 7"; "Inbox (0)" |
| Two-shot (status contrast) | ~10% | conflict | the boss with a purple face vs the calm engineer |
| Diagram or cutaway view | ~5-10% (end) | the explanation | inside the jar; rock strata; thermal rails |
| POV / over-the-shoulder | video 4, 5 | "you" scripts, target fixation | windscreen with wipers; phone in hand |

- **Characters**: round white heads, dot or ring eyes, simple line mouths and eyebrows, stick limbs, simple costumes. They're animated by **swapping 2D face parts on every word** (mouth shapes, brows, wide "O" eyes, closed-line eyes), plus squash-and-stretch on laughs and falls (seen). There's no lip sync detail beyond open/closed shapes.
- **Face size**: medium shots dominate (measured face height "medium" in 4 of 5). Faces are centred horizontally, with the eyeline at ~42-52% of frame height (measured), so they sit above the 70% caption line with no overlap.
- **Lens**: wide-angle, low camera (rails and roads as leading lines to a vanishing point), faces bulge when close (seen in rail and Japan). High angles and dutch angles (~30°) when the world is "wrong" (Japan "paradise" shot, empty desk) (seen).
- **Safe zones**: captions at 70% height clear the bottom ~20% UI zone (measured). Faces sit at 40-50%.

## 4. Editing

**Transition inventory** (every-frame pass, durations in frames at 30 fps):

| Transition | Count across 5 (seen) | Frames | When |
|---|---|---|---|
| Cross-dissolve | ~60 (rail ~10, jar ~22, Japan ~25, mine 4, tree ~5) | 3-12, typical 5-8 | time skips, location changes, insert↔reaction; often a match on shape (round frog mouth→round cup, round in-tray→clock) |
| Hard cut on a word start | ~60 (mostly mine and tree) | 0 | punchlines, action beats |
| Body or foreground wipe (a character, train, cart or crowd passes the lens) | ~25 | 4-12 | turning the camera to a new subject without a cut |
| Push past a face onto an object | ~8 | 6-10 | narrator names the object ("the shotgun", "the dragon head") |
| Camera flight to a new location | ~10 | 30-150 | stakes and geography (canyon, desert, city facade) |
| Smoke or dust full-frame wipe | 3 | 8-12 | explosions, train smoke |
| Zoom through an object | 2 | ~10 | into a mailbox icon (Japan), into the sheriff's pupil to a POV (tree) |
| Exposure flash | 6 | 1-3 | gunshot, impacts, fireball (measured flash spikes) |

- **Zoom language**: no editing punch-ins to speak of (0-4% of cuts measured). All zooms are 3D camera dolly moves. At the 90th percentile the camera scales 1.5-2.8% per frame (measured `abs_zoom_pct_per_frame.p90`) during fast push-ins, with an ease-in shape (accelerating into the subject, strips `img/strip_*`).
- **Strip evidence**: the "Next morning" dissolve in video 1 runs 16 frames of motion, back-loaded (`img/strip_dissolve_mine_18.75s.jpg`). The jar dusk→night dissolve lasts ~8 frames while the camera keeps pushing (`img/strip_dissolve_jar_32.9s.jpg`).
- **Pattern interrupts**: one anime-style 2D overlay per video at most: speed lines (jar, 0:04.6, ~10 frames), shockwave ring plus radial light rays (tree 0:32), lightning-slash axe chops (tree 0:31) (seen).

## 5. Motion graphics and animation

| Element | Trigger | Entrance | Frames @30 | Easing | Hold | Exit | Evidence |
|---|---|---|---|---|---|---|---|
| Caption word | each spoken word | hard cut on (no scale or fade) | 0 | none | 0.25-0.37 s (measured) | replaced by the next word | `img/strip_caption_mine_2.15s.jpg` |
| Face swap (mouth, brows, eyes) | each syllable or emotion beat | hard swap | 0-1 | none | per word | swap | every sheet |
| Sweat drop, steam puffs, Z's, sparkle glints | emotion beats | pop on | ~3-6 | ease-out | 0.3-1 s | pop off | jar 0:04.7, rail 0:17, Japan 0:03.8 |
| Manga speed lines | shouted word ("run!") | snap on + camera push | ~10 | ease-in | ~0.3 s | cut | `img/strip_speedlines_jar_4.6s.jpg` |
| Face colour fill (anger) | "his face goes purple" | fills bottom to top | ~6 | linear | ~3 s | reverse fill | rail 0:17.2 |
| Thermal false-colour on metal | "heat" beats | gradient steel→blue→purple→magenta→yellow | ~45 | linear | holds | — | rail 0:38-0:40, 0:50 |
| Neon sign with chasing bulbs | "giant flashing arrow" | scale pop | ~6 | ease-out | rest of video | — | tree 0:13 |
| Counter flip | stat changes (7→0, calendar pages) | flip or tear-off | ~6-8 per page | ease-in | — | — | tree 0:11.3; Japan 0:28.8 |
| Money or sparkle particles | wealth beats | burst | ~10-30 | ease-out | — | fall off | mine 0:44; tree 0:21 |

At 30 fps these are snappy: pops in 3-6 frames, dissolves 5-8 frames, no overshoot springs on text (seen).

## 6. Typography and captions

**Captions** (all 5 identical, measured and seen in `img/text_crops.jpg`):
- Font: heavy rounded geometric sans, sentence case. Closest free match **Montserrat ExtraBold or Black** (or Poppins Bold); a match, not confirmed.
- Fill white `#FAFAF9` to `#FCFCFD`, a thick black outline `#0B0509` (~6-8 px at 1080 wide) and a soft dark drop shadow down-right (seen).
- Size: cap height ~59-62 px at 1080 wide (4.3-4.5% of frame height, measured). Centre y **70.5%**. One line, one word (65-80% single words; "the gold", "His buddy" pairs are rare, measured).
- Timing: on screen 98-100% of the video; each word appears **0.10-0.18 s before it's spoken** (93-99% lead the voice, measured) and holds 0.25-0.37 s.
- Punctuation is kept in the caption ("road,", "mine.", "again?") (seen).
- No highlight colour, no emoji, no animation.

**Other type**: only diegetic, inside the 3D world: signs, newspapers, calendars, phone UIs, labels. Fonts vary per prop: slab and western display for signs ("SHERIFF'S OFFICE", "TREE TOWING"), a condensed highway sans for "TARGET FIXATION" (seen). No titles or lower thirds.

## 7. Colour, lighting, contrast and shadows

This is the most deliberate layer of the style. All of it was measured per frame (`perframe.csv`) and seen on every sheet.

**Contrast and tonal range**
- Mid-key overall: median luma 0.39-0.55, and the darkest video still averages 0.39 (measured).
- **Lifted blacks**: median black point 0.09-0.13 (the 2nd-percentile luma). Deep shadow (<5% luma) covers only 0.16-0.57% of the frame (measured). Nothing is crushed, and characters stay readable even at night.
- **Bright whites, little clipping**: white point 0.85-0.92 with only ~0.26% of pixels clipped (measured). Highlights are specular glints on metal, lamps and neon.
- Global contrast (luma std) is steady at 0.18-0.21 across all 5 (measured). The style holds contrast constant and changes **colour and brightness** instead.

**Shadows**
- Soft, coloured shadows, never neutral grey-black: brown in mine interiors, magenta-purple in rail and jar, blue-violet in Japan (measured shadow tint a/b). Only the photoreal tree video has neutral shadows.
- Exteriors use a hard sun with crisp cast shadows (the long diagonal shadow on the cliff face, the tree's shadow across the wheat) (seen). Interiors use soft falloff from practical lamps.
- Vignetting comes from the light, not from a filter: the centre is 0.07-0.12 brighter than the edges (measured), produced by spotlights and lamp pools rather than an overlay (seen: mine 0:00 single-lamp cone).

**Lighting design**
- **Practical-lit interiors**: lanterns, candles, ceiling bulbs and dashboard glow are the key light. Warm ~2700 K, volumetric haze and god rays, dust motes (seen: mine open, jar palace, Japan lamp).
- **Effects light the scene**: muzzle flash, fuse sparks, explosions, neon and headlights all cast light on characters and sets. 1-3 frame exposure spikes are measured (mine 0:01.97, rail 1:04.3).
- **Emissive payoff objects**: the gold vein glows and lights the rich guy's face; the fault line glows yellow-white; the neon arrow lights the dusk (seen).
- **Spotlight isolation for an idea**: in tree 0:52-0:54 everything drops to near-black except the sheriff's lit face ("eyes lock onto it") (seen). The darkest frames in the set.

**Colour as the story clock** (seen, confirmed by per-second luma and warmth in `perframe/timeline.md`):
- Video 1: dark spotlight, warm interiors, bright exterior, darkest beat (the magnifier), bright explosion, brightest gold reveal.
- Video 2: blue and orange complementary midday, warm station, hot orange summer, pink sunset, white-orange fireball.
- Video 3: warm candle palace, cool balcony, pink sunset silhouette, golden hill, **blue moonlit danger**, milky dawn ruins, gold x-ray diagram.
- Video 4: cold blue office (the system) with one warm element for comfort (a yellow sunbeam, a single warm window at night, the lamp inside the room in the final shot).
- Video 5: flat midday, neon dusk, bright day, grey shop, night fog with warm neon and headlights.

**Palette roles**: warm accent (gold, orange, red neon) against a cooler ground (blue sky, blue carpet, violet night). Complementary orange/blue in 4 of 5 (measured palettes `img/<id>_palette.jpg`). Saturation varies with the world: 0.57 storybook-rich in mine, 0.28 near-photoreal in tree (measured).

**Texture**: clean CG with no grain, no chromatic aberration and no film emulation. Atmosphere comes from 3D haze or fog, not from overlays (seen).

## 8. Sound

- **Voice**: one male narrator for all characters' lines (heard: AudioSet "Male speech" in all 5). Close mic, compressed (crest ~9.2-9.3 dB), warm low end (+9.6 dB low vs 1 kHz) (measured). Mix -14.0 to -14.1 LUFS, true peak about -2 dBFS (measured).
- **Music**: a continuous bed for 93-100% of each video (heard), ~17-23 dB under the voice (measured). CLAP calls it "tense suspense" (0.55-0.77) in videos 1-4 and **phonk** (0.65) in video 5 (heard; model scores, not certain). No ducking needed because the voice never stops. Video 5's bed drops out for ~1 s at 0:16 and 0:31, both punchlines (heard).
- **SFX**: sparse, 1-12 confident added effects per video (heard). Kinds: impacts on gunshots and crashes, coin or ding sounds on money and reveals, a record scratch, a boing. Many effect candidates turned out to be part of the music (16-35 per video, heard). They mark physical gags and payoffs, not every cut.
- Cuts don't follow the beat: on-beat cuts sit close to chance (measured).

## 9. Packaging

- Titles in the filenames: "How Mine Salting Worked", "Why Perfect Railroads Don't Work", "The Ancient Jar That Warned an Empire". The pattern is **How/Why + [ordinary thing] + [paradox]**, or **The [object] That [surprising verb] [big thing]**.
- First frame = the strange act with caption word 1 already on screen (all 5, seen). That frame works as the cover.
- Performance data, descriptions and hashtags weren't in the folder.

## 10. Why it works

Load-bearing (cut these and the format breaks), with the reasoning marked as inference:
- **The open loop plus the late mechanism** (inferred): the strange act raises "why?" at 0 s and the answer comes at ~45-55 s, so the whole minute is spent waiting for it.
- **Non-stop narration at ~220 wpm with one-word captions** (measured): there's never a gap to swipe in, and the single word pulls the eye to one spot.
- **Literal visuals for every line** (seen): the picture confirms each sentence within ~0.1 s, which makes a dense script easy to follow with the sound off.
- **Lighting changes at the turn** (seen): the day-to-night or warm-to-cold switch tells the viewer "act 3" without words.

Taste (swappable): the specific art style of the faces, the font, the tense bed vs phonk, the exact palettes.

## 11. Recreate it

The project here (`docs/GAME_DESIGN.md`) is a Roblox game. No brand guide or video style rules were found in the repo, so there are no clashes to list. If you make these videos inside Roblox Studio scenes, the plan below still applies; only the 3D tool changes.

| Element | Build with | Exists today? | Settings from this teardown | Effort |
|---|---|---|---|---|
| Script | A fill-in template (the formula in §1) | new | 215-235 words for 60 s; strange act ≤ 13 words; "You see," by 4-10 s; 1 mockery line in a character voice; 2-3 escalations; time-skip turn at ~60-70%; mechanism in the last 10-15 s; end on the last word; no CTA | cheap |
| Voice | Your own voice or a TTS narrator | yes | ~220 wpm, cut every breath (no gap >0.3 s), compress, -14 LUFS mix, one voice does all characters | cheap |
| 3D sets and camera | Blender (Eevee) or Roblox Studio + a camera plugin; or Unreal | yes | wide lens (18-24 mm equiv.), low camera, always moving: slow push 0.3-1%/frame, fast push 2-3%/frame with ease-in; orbits; fly-throughs between locations | heavy |
| Characters | Simple 3D bodies + 2D face textures swapped per frame (Blender image-sequence texture; Roblox Decal swap) | yes | swap mouth or brows on every word; squash/stretch on laughs (~25-frame cycle) | medium |
| Lighting | Blender/Unreal lights + volumetrics | yes | warm practicals ~2700 K as key; haze; lifted blacks (black point ~0.10-0.13); coloured shadows (magenta, brown or blue, never grey); change the time of day at the turn; the payoff = the brightest, most saturated shot; effects emit light | medium |
| Transitions | CapCut, Premiere or DaVinci | yes | cross-dissolve 5-8 frames for time or place changes; hard cut on the word start for punchlines; plan body wipes and push-past-face moves in the 3D camera, not in the edit; 1-3 frame white flash on impacts | cheap |
| Captions | CapCut auto-captions (1 word per caption) or a Remotion caption component | yes | Montserrat ExtraBold (match), sentence case, white, ~7 px black stroke + soft drop shadow, cap height ~60 px at 1080 wide, centre y 70.5%, 1 word, show 4 frames (~0.13 s) before the word, hard cut on/off, keep punctuation | cheap |
| Prop-text jokes | Text on 3D planes or decals | yes | one sign, newspaper, calendar or phone screen per 10-15 s carrying the joke or the stat | medium |
| 2D overlays | After Effects or CapCut stickers | yes | at most 1-2 per video: speed lines (~10 frames), sweat drops, Z's, sparkle glints, a shockwave ring | cheap |
| Music | Royalty-free "tense suspense" or phonk bed | yes | ~-20 dB under the voice, continuous; optional 1 s drop on 1-2 punchlines | cheap |
| SFX | Any SFX library | yes | 3-12 per video: impacts, coin or ding, record scratch, boing, only on physical gags and payoffs | cheap |

**Shoot notes**: there's no live footage. Everything is rendered. Budget one 3D set per 10-15 s of story (4-6 sets per video), each with one lighting state, plus 1-2 macro props for the mechanism. Render at 1080x1920, 30 fps.

**Suggested first test**: script one 60 s story with the formula, record the voice at 220 wpm, and build only **two sets** (a warm "before" and a cold or night "after") with one moving camera each. Add the one-word captions and a tense bed. If the format holds attention with just two sets, scale up to the full set count.

## 12. Confidence and open questions

- **Measured**: all timing, speech, caption, loudness and per-frame lighting numbers (99.95% of frames).
- **Heard** (model judgements): music style and mood, SFX names, voice type.
- **Seen**: every frame, on 120-frame contact sheets (notes with frame numbers in `frame-notes/`).
- **Inferred**: why it works; font match; colour temperatures in Kelvin.
- **Couldn't check**: views and retention (none in the files), so no claim says which video performs best. The 3D software they use is unknown: it reads like a game engine or Blender with toon faces. The dissolve and wipe counts are from eyeballing every frame, so they're approximate (±10%). The automatic cut counts undercount this style and are an upper bound only for hard cuts.

Files: `teardown.md` (this), `style.json`, `frame-notes/`, `img/`. Working data (not committed, contains their videos and words): `work/` including `work/transcripts.md` (all 5 full transcripts with shot markers), `work/<id>/summary.md`, `work/<id>/perframe/perframe.csv` (one row per frame), `work/compare.md`.
