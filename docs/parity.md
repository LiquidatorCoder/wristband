# Parity with the approved design

Written by `tool/parity_report.dart` from the results of `example/test/parity_test.dart`. Do not edit it by hand.

Every component and every screen is drawn by Flutter 3.50.1 at 1x, 2x and 3x, by day and by night, and compared pixel by pixel with its picture in `design/reference/`. That makes 276 pictures. They are drawn on **Windows**, the one system for these pictures, because letter edges differ between systems.

## How to read the tables

- **Texts moved**: each text is also compared after shifting it one and two pixels in every direction. It counts as moved if any shift fits better than no shift. This catches a wrong position, a wrong line break and a wrong size. The number is over all six pictures; "of" gives the texts in one picture.
- **Day and Night columns**: the share of the whole picture that differs outside the letters by any amount, even one step of 255. In brackets is the largest difference of one colour channel, out of 255. "exact" means that no pixel outside the letters differs.
- **Letter edges**: the share of all pixels that differ inside the boxes of the texts. These are the soft edge pixels of letters, which Flutter and Chrome draw differently. The brief allows them.

No threshold was raised to make an item pass. The test has no tolerance of its own: it fails when a text moves, or when an item differs in more pixels or by a larger step than the numbers recorded in `example/test/parity_baseline.json`, which are the numbers below. Inside the letters it also limits the strongly different pixels, so a missing text or a wrong colour or face fails too.

## Components

| Item | Texts moved | Day 1x | 2x | 3x | Night 1x | 2x | 3x | Letter edges | Why it is not exact |
|---|---|---|---|---|---|---|---|---|---|
| Band | 0 of 32 | 0.08% (32) | 0.04% (29) | 0.03% (60) | 0.16% (18) | 0.08% (29) | 0.06% (35) | 1.53% | Corners, and the round edge of the holes and their half shadow. |
| BandStack | 0 of 21 | 0.03% (4) | 0.02% (27) | 0.01% (27) | 0.04% (4) | 0.02% (27) | 0.01% (27) | 0.71% | Corners, and the round edge of the holes. |
| YearGrid | 0 of 12 | 0.01% (2) | <0.01% (3) | <0.01% (1) | 0.02% (3) | 0.01% (2) | <0.01% (3) | 0.37% | Only the softened pixels of rounded corners and one-colour-step blends. |
| Pass | 0 of 6 | 0.11% (5) | 0.05% (66) | 0.03% (73) | 0.14% (3) | 0.07% (35) | 0.05% (42) | 0.50% | Corners, and the rounded slot for the strap. |
| FacePicker | no text | 0.42% (3) | 0.20% (27) | 0.12% (62) | 0.63% (3) | 0.31% (17) | 0.22% (38) | none | Corners of the keys. |
| Stats | 0 of 6 | exact | exact | exact | exact | exact | exact | 0.79% | Exact outside the letters. |
| Slip | 0 of 9 | 0.08% (4) | 0.04% (26) | 0.02% (68) | 0.10% (4) | 0.05% (26) | 0.04% (37) | 0.59% | Corners, the round edge of the holes and the two round cut-outs. |
| NightCard | 0 of 8 | 0.05% (30) | 0.02% (27) | 0.02% (39) | 0.10% (7) | 0.05% (27) | 0.04% (37) | 0.71% | Corners, and the round edge of the holes. |
| ShareCard | 0 of 20 | 0.10% (5) | 0.10% (29) | 0.10% (29) | 0.10% (5) | 0.10% (29) | 0.10% (29) | 0.73% | The half-transparent shadow on the tape is rounded differently by one to a few steps, and the slanted torn edge is softened differently. |
| DitherPhoto | no text | exact | exact | exact | exact | exact | exact | none | Exact outside the letters. |
| NightPhoto | 0 of 1 | 30.23% (35) | 30.04% (39) | 30.05% (38) | 30.24% (22) | 30.05% (22) | 30.06% (26) | 0.05% | The planned exception: the stand-in photo has random grain. Its frame, key and layout match. |
| StageFrame | 0 of 4 | 0.04% (12) | 0.02% (15) | 0.01% (17) | 0.04% (12) | 0.02% (15) | 0.01% (17) | 0.25% | Corners of the frame and the picture. |
| Window | 0 of 12 | 0.37% (2) | 0.34% (8) | 0.33% (21) | 0.47% (3) | 0.43% (3) | 0.41% (14) | 1.56% | Corners, and the half-transparent grooves: the browser dithers them by one step. |
| AppBar | 0 of 1 | 0.56% (2) | 0.47% (2) | 0.46% (8) | 0.80% (2) | 0.72% (3) | 0.67% (4) | 0.53% | The half-transparent grooves, by one step, and key corners. |
| Dialog | 0 of 4 | 0.24% (2) | 0.22% (40) | 0.21% (56) | 1.29% (3) | 1.25% (20) | 1.24% (21) | 0.75% | Corners, grooves, and at night the half-transparent shadow, by one step. |
| Sheet | 0 of 9 | 0.16% (2) | 0.15% (25) | 0.14% (8) | 12.65% (3) | 12.61% (42) | 12.60% (5) | 0.49% | Corners. At night the dark layer over the page is one step of 255 off, because the browser rounds it differently. |
| TabBar | 0 of 6 | 0.06% (2) | 0.02% (2) | 0.02% (8) | 0.09% (2) | 0.05% (2) | 0.03% (3) | 0.56% | Only the softened pixels of rounded corners and one-colour-step blends. |
| ListRow | 0 of 8 | 0.01% (2) | <0.01% (8) | <0.01% (1) | 0.03% (3) | 0.02% (2) | 0.01% (3) | 0.86% | Only the softened pixels of rounded corners and one-colour-step blends. |
| ScrollPane | 0 of 6 | 0.03% (4) | <0.01% (8) | <0.01% (2) | 0.04% (3) | 0.02% (4) | 0.01% (4) | 0.31% | Only the softened pixels of rounded corners and one-colour-step blends. |
| Button | 0 of 5 | 0.34% (13) | 0.14% (18) | 0.11% (57) | 0.47% (8) | 0.22% (11) | 0.17% (34) | 0.90% | Corners of the keys. |
| IconButton | no text | 0.27% (2) | 0.12% (2) | 0.08% (7) | 0.43% (3) | 0.22% (3) | 0.15% (5) | none | Corners of the keys. |
| Segmented | 0 of 3 | 0.16% (68) | 0.06% (26) | 0.04% (27) | 0.18% (41) | 0.09% (15) | 0.06% (17) | 0.23% | Corners. The browser also softens the square joints between the keys. |
| Toggle | 0 of 4 | 0.11% (1) | 0.06% (1) | 0.04% (1) | 0.15% (2) | 0.08% (2) | 0.05% (2) | 1.11% | Only the softened pixels of rounded corners and one-colour-step blends. |
| Checkbox | 0 of 2 | 0.02% (1) | 0.01% (1) | <0.01% (2) | 0.03% (3) | 0.01% (2) | 0.01% (2) | 0.54% | Only the softened pixels of rounded corners and one-colour-step blends. |
| Chip | 0 of 5 | 0.12% (1) | 0.09% (1) | 0.04% (7) | 0.39% (3) | 0.22% (2) | 0.13% (5) | 1.23% | Only the softened pixels of rounded corners and one-colour-step blends. |
| Field | 0 of 12 | 0.16% (5) | 0.07% (2) | 0.04% (2) | 0.17% (4) | 0.08% (2) | 0.05% (2) | 1.04% | Only the softened pixels of rounded corners and one-colour-step blends. |
| StarRating | no text | exact | exact | exact | exact | exact | exact | none | Exact outside the letters. |
| RatingBars | 0 of 4 | exact | exact | exact | exact | exact | exact | 0.40% | Exact outside the letters. |
| BlockProgress | 0 of 1 | exact | exact | exact | exact | exact | exact | 0.44% | Exact outside the letters. |
| Avatar | no text | 0.08% (3) | 0.04% (28) | 0.02% (26) | 0.11% (3) | 0.05% (17) | 0.04% (16) | none | Corners of the frames. |
| AvatarRow | 0 of 1 | exact | exact | exact | exact | exact | exact | 0.10% | Exact outside the letters. |
| Grille | 0 of 1 | exact | exact | <0.01% (13) | 1.10% (1) | 0.69% (1) | 0.55% (12) | 0.10% | The round edge of the dots. |
| Icon | no text | exact | exact | exact | exact | exact | exact | none | Exact outside the letters. |
| Sprite | no text | exact | exact | exact | exact | exact | exact | none | Exact outside the letters. |

## Screens

| Item | Texts moved | Day 1x | 2x | 3x | Night 1x | 2x | 3x | Letter edges | Why it is not exact |
|---|---|---|---|---|---|---|---|---|---|
| welcome | 0 of 12 | 0.40% (248) | 0.32% (248) | 0.19% (248) | 0.50% (148) | 0.40% (148) | 0.38% (148) | 1.37% | The same small differences as its components, plus the softened corners of the phone's frame. The approved picture is also missing the bottom border row of the phone; see "The pictures" below. |
| make-your-pass | 0 of 12 | 0.63% (248) | 0.46% (248) | 0.38% (248) | 0.81% (148) | 0.59% (148) | 0.51% (148) | 0.76% | The same small differences as its components, plus the softened corners of the phone's frame. The approved picture is also missing the bottom border row of the phone; see "The pictures" below. |
| home | 0 of 24 | 0.35% (52) | 0.21% (27) | 0.18% (85) | 0.52% (8) | 0.33% (27) | 0.25% (50) | 1.69% | The same small differences as its components, plus the softened corners of the phone's frame. |
| explore | 0 of 25 | 0.43% (52) | 0.30% (22) | 0.26% (57) | 0.64% (12) | 0.47% (15) | 0.38% (29) | 1.29% | The same small differences as its components, plus the softened corners of the phone's frame. |
| show | 0 of 17 | 0.41% (52) | 0.27% (22) | 0.23% (85) | 0.57% (12) | 0.40% (15) | 0.33% (50) | 0.75% | The same small differences as its components, plus the softened corners of the phone's frame. |
| pick-a-show | 0 of 23 | 0.43% (52) | 0.28% (22) | 0.24% (52) | 0.57% (5) | 0.37% (8) | 0.29% (28) | 1.81% | The same small differences as its components, plus the softened corners of the phone's frame. At night the dark layer is one step off, as in Sheet. |
| log-a-night | 0 of 15 | 0.48% (248) | 0.34% (248) | 0.30% (248) | 0.63% (148) | 0.45% (148) | 0.39% (148) | 1.31% | The same small differences as its components, plus the softened corners of the phone's frame. The approved picture is also missing the bottom border row of the phone; see "The pictures" below. |
| printed-band | 0 of 15 | 2.98% (248) | 2.03% (248) | 1.36% (248) | 3.10% (153) | 2.14% (160) | 1.50% (218) | 1.07% | The same small differences as its components, plus the softened corners of the phone's frame. The approved picture is also missing the bottom border row of the phone; see "The pictures" below. The share card is shown at 0.76 of its size, where the browser smooths thin lines and checks in its own way. |
| one-night | 0 of 18 | 18.86% (248) | 18.66% (248) | 18.65% (248) | 18.98% (148) | 18.75% (148) | 18.71% (148) | 1.65% | The random grain of the stand-in photo, as in NightPhoto. The same small differences as its components, plus the softened corners of the phone's frame. The approved picture is also missing the bottom border row of the phone; see "The pictures" below. |
| you | 0 of 36 | 0.48% (52) | 0.34% (27) | 0.30% (74) | 0.67% (5) | 0.48% (27) | 0.41% (37) | 1.57% | The same small differences as its components, plus the softened corners of the phone's frame. |
| year | 0 of 28 | 0.41% (67) | 0.30% (22) | 0.25% (35) | 0.59% (41) | 0.44% (5) | 0.38% (14) | 0.93% | The same small differences as its components, plus the softened corners of the phone's frame. |
| list | 0 of 35 | 0.49% (248) | 0.38% (248) | 0.35% (248) | 0.62% (148) | 0.49% (148) | 0.44% (148) | 1.75% | The same small differences as its components, plus the softened corners of the phone's frame. The approved picture is also missing the bottom border row of the phone; see "The pictures" below. |

## The reasons in more detail

- **Rounded corners and circles.** Both programs soften the pixels that a curve crosses, with slightly different arithmetic. The curve itself is in the same place.
- **Half-transparent colours.** Grooves, dark layers and some shadows are blended. Chrome rounds or dithers the result by about one step of 255.
- **DitherPhoto, Sprite, Icon, StarRating, RatingBars, Stats, BlockProgress and AvatarRow** have no differing pixel outside the letters. The dots, faces, barcodes and objects inside the other items match dot for dot too.

## Changed after the first approval

On 23 December 2026 two things in the design were changed because they were hard to see, and the pictures were made again. All other pictures came out the same, byte for byte.

- **The record** (`WbSprites.disc`) has a grey rim, so it no longer disappears on black.
- **Tabs that are not open** have muted labels, so the open one stands out.

These states have no approved picture: a switch and a tick box that are switched off, a band that is held down, and a night card with a photo but no note.

## Where the sources disagreed

The picture won each time, as the brief says.

- **The pictures.** Pictures of the screens without a tab bar (welcome, make your pass, log a night, printed band, one night and list) lack the last border row at the bottom of the phone. The live page in Chrome does draw it, so this is a fault of the picture. The package draws the border.
- **The ellipsis.** The written rule sets a whole text in Departure Mono when ChiKareGo2 lacks a letter. The pictures keep ChiKareGo2 and take only the sign "…" from another font. The package applies the rule to letters and numbers, not to signs.
- **The app bar** is 61px high alone and 60px on pages that are longer than the phone, where the web layout squeezes it by 1px. The component is 61px. The example screens squeeze it to match.
- **Text that starts on a fraction of a pixel** in the pictures stays there sideways. Baselines are always on whole pixels.
- **Letter edges in the pictures** look wider than Chrome on Windows draws them, so they were probably made on another system.
