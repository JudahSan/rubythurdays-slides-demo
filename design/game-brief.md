# Game Brief: Bango Bie Riders

## In your words
"the current game is a presentation and a sample game made with dragon ruby. the game is too basic for the next target audience and code is too jumbled up. i want to idead of more refined game and hooks up well with the presentation and is playable in large and small viewport. preferable one with many levels or one level that gets increasingly hard, we will also levelete asseets that are free from kenny"

Picked: Bango Bie Riders (vertical shmup).

After play: "it's good, dragon looks sideways though, the home menu design has too much going on, the slides too, a minimulistic 2d artistic style is better with multiple levels now, the current level was too easy"

**Pitch:** Ride a dragon across Kenya's skies, from the savannah to the Nairobi skyline, blasting through waves and bosses on any screen from phone to projector. *(guessed)*

**Genre:** Vertical-scrolling shoot-'em-up, stage-based. *(guessed)*

**Controls:** Arrows/WASD to fly with Space to fire and Shift for a special. Gamepad uses the stick, A and B. On touch, drag anywhere to fly and fire is automatic. *(guessed)*

**Question:** Does a 3–5 minute stage of waves plus a boss feel tight and readable both on a phone held upright and on a projector? *(guessed)*

**Hooks:** Kenyan landmarks as stages. The game is also a live teaching tool: a slide can jump straight into a stage, and a mod panel changes values like speed, fire rate and spawn rate in front of the audience. *(guessed)*

**Intent:**

## Look and references
- Look: minimal and flat around the game (ink background, off-white text, one accent per stage, text menus); crisp 16-bit pixel art from Kenney's packs in the field, with layered parallax land below (golden savannah, red Rift Valley, Mt Kenya's snow, a dusk city skyline). Each stage gets its own palette and bullets are high-contrast so they're easy to read. *(guessed)* Kenney has no dragon sprite, so the player dragon needs a recoloured Kenney creature or one custom sprite. *(guessed)*
- References: classic vertical shmups for wave patterns, and roguelite "pick 1 of 3" upgrade screens. *(guessed)*
- View: 2D, top-down · Camera: fixed and auto-scrolling. In landscape the play area is a centred column with the HUD at the sides; in portrait it fills the screen with the HUD at the top. *(guessed)*

## First minute
The title screen leads into Stage 1, Savannah. Light enemies fly in straight lines so the player learns to move and fire. At about 0:30 a formation arrives that fires back, and at 0:50 a mini-wave gives the first upgrade pickup. *(guessed)*

## Challenge
Enemy fire starts at about 0:30 of Stage 1. Each stage adds a new enemy pattern, and each boss has 2–3 phases. Losing all 3 lives sends you back to the start of the stage, and your upgrades stay. Later stages add faster bullets, more enemies at once and some enemy fire that aims at you. *(guessed)*

## Core loop
- Survive the waves and destroy enemies to score and charge your special
- Beat the stage boss
- Pick 1 of 3 upgrades and move on to a harder stage

## Goal & fail state
- Win: clear all 4 stages and their bosses, then chase a better score on each stage.
- Fail: losing all 3 lives ends the run and restarts the current stage.

## Features
- [x] Flight and shooting that feel tight, with one input layer for keyboard, gamepad and touch, and layouts that fit landscape and portrait
- [x] Waves defined in data files, with 4–5 enemy types and their movement patterns
- [x] 4 stages (Savannah, Rift Valley, Mt Kenya, Nairobi) that get harder, each with a boss
- [ ] An upgrade screen between stages (pick 1 of 3)
- [ ] A mod panel that changes game values live during a talk
- [ ] Links with the slides: a slide can launch a stage, or a demo that shows one system
- [x] Saved best score and progress for each stage

## Your systems
- levels / increasing difficulty · in the slice
- presentation tie-in · thin stand-in
- large and small viewport · in the slice

## Keep
- the game overall *(you said "it's good")*

## Avoid
- Busy screens: glows, scanlines, starfields, bubbles, bevelled buttons ("too much going on"). Menus, slides and HUD stay flat and minimal.
- A sideways dragon: the player sprite is top-down.
- A stage that is too easy.
- The current tangled code structure. The rewrite separates scenes, systems, data and input.
- Non-Kenney assets wherever Kenney has a fit (the dragon may be the one exception)

## Out of scope
- Multiplayer, online leaderboards, story cutscenes, an endless mode, more than 4 stages, monetisation

## Build order
1. Restructure the code and build the input and viewport layer, then flight and shooting in one Stage 1 wave on both phone and desktop (the riskiest part)
2. Waves from data files and the enemy types, then the Stage 1 boss
3. Stages 2–4 and their bosses, with the difficulty tuning
4. The upgrade screen
5. The mod panel and the slide links
6. Saving, then polish

---
**Kill condition:** if movement still feels cramped or bullets are hard to read on a phone after two rounds of tuning, drop to a horizontal layout or a single endless stage. *(guessed)*

**Who it's for / what they feel:** developers and students at your next talk, who should feel that "this is a real game, and I can see how it's built." *(guessed)*

**Games you love / don't:** *(not given)*
