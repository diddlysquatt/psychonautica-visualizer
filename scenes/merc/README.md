# BOOMB0X (`merc`)

An old-school hip-hop cartoon sound system: a wall (or parade, ring mandala, tunnel) of ink-outlined little fantasy music machines, every one playing its own frequency band, so the whole wall is a giant level meter. Most tiles are machines on one metal chassis; the rest are the original characters (speaker cabinets, cassettes, records on sleeves, boomboxes, VU amps, chrome music notes, mixers, pad sequencers, synths). No faces on the gear; the only characters with shades are the music notes.

## The machines
Fourteen kinds, each with a live display or working parts:
- the six display decks: sequencer / meter bridge, oscilloscope, reel display, patch bay, knob bank (each with transport keys);
- drum machine (LCD spectrum, eight rubber pads), turntable (platter, tone arm, pitch fader, start button), DAW screen (five lanes of coloured clips scrolling under a playhead);
- from Native quality up also: twin VU meter bridge, reel-to-reel, speaker stack, modular rack (knob grid, jack field, patch cables), sampler (waveform screen, jog wheel), real knobs on the machines that have them, and spray tags.

The machines are built like hardware rather than toys (26 Nov): cases in a deeper, slightly muted anodised tone of their colour with a fine brushed grain, a crisp reflected horizon across the upper case, tight corners and a thin ink line, a machined chamfer on the case edge (lit on the top and left, dark on the bottom and right), an engraved faceplate seam, cross-head screws in the corners, displays behind glass (a crisp diagonal reflection and a lit hairline on the bezel), a crisp engraved scope graticule, machined transport keys with a lit top edge. The characters' bodies take the same deeper tone and a reflected horizon on their lacquer; the VU amp and synth knobs are rubber skirts with metal caps and a lit index mark.

Every machine carries a strip of eight LEDs along its top edge; half wear a small enamel badge (star, lightning bolt, crown or record badge, polished metal rim, set square); from Native up some carry a spray tag in fat bubble letters along the foot. The ring formation's centre is a giant coaxial monitor: pleated cone, chrome phase plug with spun rings and a gold crown badge (jewels on its band), chrome bolts on the trim ring (Native up).

## How it moves with the music
- Spectrum: each tile lights and moves with its own band (bass on the left and air on the right in the wall; inner rings, rows or spokes in the other formations). Every band also jumps on its own onsets.
- Sub / bass: THE THROW. Every bass onset throws every machine and character a step out of the wall (it grows, its contact shadow opens under it, its chip's bevel stands out) and drops it back within the beat; every speaker cone, the speaker-stack woofer and the giant monitor's surround punch with it, and a ring rides out across the monitor's cone. The level also swells the cones, drives the reel-to-reel bar meters and barrels the wall toward the viewer.
- Mids: THE SCREENS. Every mid onset lights the content of every display up (sequencer bars, scope traces, reel displays, patch leads, knob banks, DAW clips, drum-machine LCDs, sampler waveforms) and steps it on: the sequencer playheads jump three columns, the scope traces jump a quarter wave, the reel displays jog, the knob banks flick, and the next transport key along lights as if pressed. The level rides the VU needles (VU amps and the twin VU bridge), the turntable's pitch fader, the oscilloscopes and the mixer faders.
- Highs / hats: THE GLINTS. On each hat half the machines (a new half every sixteenth) catch the light on their case chamfer and half the chips flick a white-hot hairline along their top / left edge; the LED strip on every machine fires (a pattern that changes every sixteenth), with the speaker-stack horn dome, the jewel LEDs in the tile corners and the tweeters.
- The band levels read the engine's level after the Audio sensitivity dial as well as the raw level (at the default dial they are the same), so turning sensitivity up now reaches the meters, cones and needles.
- Kick: a shockwave ring runs out across the wall, every cone pumps, a bright ring rides out over the giant monitor's cone, the drum machine's kick pad and the start buttons light, the crown pops.
- Snare: everyone hops, a flash travels through the wall, the records and turntables scratch, every other snare a colour step sweeps outward from the centre.
- Vocals: the notes' mouths sing.
- Builds: every row scrolls further and faster.
- Drop, strong arrival or new section: THE TRICK. A wave runs out from the centre and every machine spins round once, flips like a card, or jumps with a twist, landing back on its rest pose (about 0.9 s). Drops also bring a new formation (wall, parade, rings round the giant monitor, tunnel) and palette; often a giant boombox or a stadium wave follows.

## Nov 26 audit
- A 25 Nov edit restyled the machines (gunmetal, chrome and gold trim, new palettes), replaced the crown with a mastering scope, made the rows glide instead of step, replaced THE TRICK with a gold light wave and softened every beat move.
- Restored: the whole scene as it was on 22 Nov (the crown, the rows stepping on the beat, the chase punch, the march, the kick squash, the snare hop, THE TRICK, the 22 Nov machines and palettes). A first pass that kept the 25 Nov machine styling with the 22 Nov moves still compiled about 1.2 s slower than 22 Nov (6.5-6.8 s against 5.4 s back to back), so that styling and the gold light wave were dropped too.

## Nov 26 pass (owner: "make them look slightly less like a children's toy ... don't go changing too much"; and more answer to bass, mids and hats)
- Each band got its own beat move from the machines' own parts: THE THROW (bass), THE SCREENS (mids), THE GLINTS (hats); see the music map above. Kick, snare, the crown, the beat steps and THE TRICK are untouched.
- The bass throw fires on bass onsets measured against their own recent peak, so on a dense mix with a sustained sub it still fires on the bass notes' attacks, and it has its own rhythm rather than repeating every kick.
- The machines moved a step toward real hi-fi hardware (see "The machines" above). The layout, formations, camera, palettes and what the boxes do are unchanged.
- Not brought back: the 25 Nov model's waveform screen (a CRT scope in the giant monitor). It replaced the crown, its halos were added light (washout), it showed only in the RINGS formation, and a raw waveform jitters from frame to frame (no trigger), which fights the stepped motion.

## Framings (Auto Show)
- far (`0.25`): the tile backgrounds join into one giant mosaic picture (a patch station, a bullseye, a heart or a sunburst).
- home (`0.45`): the wall of machines, each readable.
- close (`0.8`): single machines and their working parts.
- Kaleidoscope: off in the Auto Show (`k.p: 0`; the owner said BOOMB0X does not need it).

## Cost
Flat 2D drawing, cheap per frame. Direct3D 11 (RTX 5060, check tool, compile + first draw): base tier about 5.3 to 5.6 s on a quiet machine (was 3.8 s before the new machines); Native about 11 s in a direct link test (Native no longer supersamples, which had doubled its compile; Cinema and up still do). 26 Nov, back to back with the 22 Nov version on a busy machine: HD 0 6.4 / 7.0 s before, 7.1 / 7.5 s after (about +0.6 s); HD 1 11.6 / 13.7 s before, 13.0 / 14.3 s after (within the noise, perhaps +1 s). The phone tier carries nine machine kinds to stay in budget; the other five, the knobs and the spray tags are Native-only.

## Known weak points
- The base tier (Auto / High, phones) shows nine of the fourteen machine kinds; the twin VU bridge, reel-to-reel, speaker stack, modular rack and sampler need Native.
- The trick has been judged on stills and the test track, not yet watched with real music.
- The spray tags are abstract bubble letters, not words.
- White keys, pads and lamp glints raise the share of pale pixels a little (about 1.4%).
- The characters (speaker cabinets, cassettes, VU amps, synths, mixers) are still the more toy-like half of the wall: flat lacquered bodies with chunky shapes. The machines got most of the 26 Nov hardware detail.
- On the check track, kick and snare read about 2 points lower than on 22 Nov (52 to 50, 72.5 to 70) with the same kick and snare code: the bright paper sticker edges and flat bright case edges that moved with every hit are now metal rims and chamfers.

## Files
`scene.glsl` (shader), `helpers.js` (JavaScript helpers), `entry.js` (the scene object), `scene.json` (name, credits, Auto Show rows).
