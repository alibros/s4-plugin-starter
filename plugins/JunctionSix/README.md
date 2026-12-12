# JunctionSix · Euclidean drum machine

Choose the hit counts for Kick, Snare, Closed hat, Open hat, Rim and Metal on the first page. Set a count to zero to rest that lane. The pads still play. On the second page, rotate each pattern to the right, one sixteenth per step. The highlighted first hit carries its accent with it.

**Drums** controls the kick and snare lengths, **Hats** sets closed and open, and **Perc** sets rim and metal. A pair such as 7–16 loops the first voice every seven steps and the second every sixteen. The first sixteen choices shorten both together. The next two groups shorten either voice against a straight 16. The screen shows one complete cycle per row, its actual hits over steps and its rotation. Counts cap at the cycle length and turns wrap. Each cycle continues across bar lines.

Press **Fill** to decorate the next quarter note once. Either change of the triangle button triggers it. **Kit** selects one of four original kits. **Swing** delays alternate sixteenths. **Sound** recalls four combinations of punch, color and room. MIDI notes 36, 38, 42, 46, 37 and 51 play the six drums. Note 60 requests a fill.

## Save patterns from the browser

Choose a scene to edit. Drag a row left or right to rotate its pattern, or use the controls below. Changes stay with the scene in this tab. **Reset scene** restores only the selected pattern. **Export my drum patterns** writes the eight drum scenes to JUNCTION PATTERNS with the revised drum plug-in, a pre-routed clock on track 1 and the other three tracks free. The current scene is selected. Fill requests and the browser’s chain switch are temporary.

JunctionSix has its own device folder. Keep older drum plug-ins in place for projects saved with those versions.

## Follow the project

The JUNCTION GRID project includes the clock routing. With a separate install, select a spare track WAVE. Use a synced 1/4 square at full amount, with phase, offset, skew, fold and spread at zero. Set **Clock** on the second MATERIAL page to zero and map WAVE at full positive unipolar depth. Save the mapping in each scene. In KNOT choose Auto for pattern playback. For a second track, repeat the mapping on that track.

Each rising edge starts one quarter. The three subdivisions of the first quarter use the supplied project’s initial 120 BPM until a second edge supplies a measured interval. The sequence waits for further edges, so it stops advancing if the mapping is missing. Keyboard notes and drum pads can still be played. The browser models the project WAVE at 120 BPM.

## Saved values

The browser and the S4 use the same choice lists. A time or frequency displayed with ms or Hz is stored as a zero-based index into that list. The numeric percentage for Dry, where present, is already in the range 0–100.
