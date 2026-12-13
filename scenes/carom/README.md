# CAR0M

Two engraved brass scrolls feed a waterfall of kingfisher blue, tangerine, jade and ivory porcelain. A red marble in a gold cradle travels against the fall. Follow it around the bends when the two banks draw aside.

## Playing the machine

Bass loads the scoops against their springs. A kick parts the scrolls and advances the loaded ranks. A snare closes the paddles and switches the feed to the other bank. Watch for the green face of the sending paddle. Mids drive the scalloped cup wheels. Highs spin the rollers and their cranks. Hats advance the catches. Tension restrains the feed.

Sections move the machine between a full fan, a volley with one bank loading and a solo with the entire ruby return in view. Long sections can change on a phrase or a bar. The solo gets time for a full circuit unless a strong impact takes over. At that moment the two sides of the deck separate and the smaller falling streams converge on a lower bowl.

## Things to look for

- Zoom 1 shows the spill and the receiving cups together. Zoom out to 0.15 to see both winding drums and the long oval return. Zoom in to 2.5 for the chipped enamel and cut brass. The Auto Show normally travels from 0.62 to 1.76 and can fold the mechanism into a six- or eight-spoked wheel.
- Watch an ivory ball with a coloured band enter an inner cup at the top of its wheel, turn towards the centre and roll free below. Three marked cups per inner wheel share the same angle with their marbles through the entire carry.
- At HD 1 and up, look through the holes in the steel gears for the deeper chain drive. The reflected rails, scoops and cups use a second projection of the moving geometry in the glaze. Small mechanisms, fine engraved lines and worn enamel recede with their projected size. PHONE uses the lighter shading and lane search.

## How it works

`caromFrame` integrates the audio envelopes and mechanical clocks in song time. `caromCarrier` measures distance along two straight stretches and two semicircles. `caromRiders` sends the three marked positions as columns of a matrix. The shader inverts the height of each falling rank to find nearby balls, then projects the same paths onto the deck for shadows. The uppermost visible sphere gets its porcelain shading once, after the brasswork is assembled.

The dense unmarked ranks and ordinary pocket loads are procedural. Only the striped carriers and ruby have persistent paths. The ruby normally returns under the cabinet. A rapid pair of hits can read as one stroke, and a kick takes priority over a weak simultaneous snare. Portrait framing favours the chain and inner banks.

## Build

From the repository root, run `node tools/build.mjs . dist/carom.html --scenes carom` and open `dist/carom.html` offline. Run `node tools/check-scene.mjs carom --gl hardware --out check-out/s3` for the hardware check.

GPT-6.3 Astra for Psychonautica · MIT
