wristband is the look of "So I went to", a diary for live nights: concerts, comedy, festivals, theatre. You log a night, you get a band. The interface is a small late-nineties desktop made of cream plastic on a lavender screen, and the bands are the only loud things on it.

## The idea

A real wristband is the proof you keep on for too long. Everything follows from that.

- **The band is the hero.** Every logged night is a `Band`. Windows, bars and buttons stay cream and black so the bands carry the colour.
- **Old computer, new manners.** Windows, title bars, a taskbar, a disk map of your year. But one thumb, one column, 44px targets and no nested windows.
- **Made, not decorated.** Edges are lines and bevels. Pictures are dots of ink. If an effect could not be drawn with square pixels, leave it out.

## Words

- Speak to one person, plainly: "You are offline. Your band is on this phone and will post when you are back."
- The phrase **So I went to** opens the log flow and the share card. Use it exactly, followed by the act or an ellipsis. Never use it as a slogan elsewhere.
- Buttons are verbs: "Log last night", "Print my band", "I went", "Keep draft". Never OK, Submit or Yes.
- Call the thing a **band**, the event a **show**, the person's own log a **night**. Never ticket, stub, entry or post.
- Sentence case everywhere. Capitals only for dates on bands ("SAT 12 DEC") and small print on the stage frame.
- Errors say what is wrong: "That day does not exist."
- Dry is good, cute is not. No exclamation marks, no emoji, no jokes in errors. `2026.DSK` is as far as the computer joke goes.

## Colour

- `canvas` is the desktop. Windows sit on it; text rarely does.
- `surface` is cream plastic: bars, tabs, keys. `content` is the inside of a window.
- `accent` marks one action per screen. If the page has its own `primary` button, the taskbar's Log turns `quiet`. Text on it is `on-accent`, black in both themes, never white.
- `title-active` marks the one window waiting for an answer. Every other title bar is `title`.
- `music`, `comedy`, `festival` and `theatre` fill bands, swatches and photo tones. Each always has its word beside it, because colours alone look alike to some people.
- Pink is music, lavender is the app. Never use `accent` for a band.
- `danger` is for destructive buttons only. `liked` is for a filled heart only.
- Day is for planning, Night is for the venue. Bands, the stage frame and dithered photos look the same in both.
- No gradients or blur. The only see-through colour is `scrim`, the flat dark layer under a Sheet.

## Type

Three faces, three jobs.

| Face | Styles | Job |
| --- | --- | --- |
| ChiKareGo2 | `pixel-48` `pixel-32` `pixel-16` | The machine talking: buttons, titles, act names, numbers |
| Departure Mono | `label-14` `label-11` | Facts: venues, dates, labels, settings, small print |
| Redaction 50 | `wordmark` `title` `note` `value` | The person talking: names, typed answers, notes and full reviews. A serif cut into pixels |

- ChiKareGo2 is drawn on a 16px grid. Use 16, 32 and 48, nothing between.
- Redaction 50 is drawn on a 20px grid. Use 20 and 40, nothing between, and no letter spacing.
- ChiKareGo2 covers Western European letters only. If a name has one letter it lacks, set the whole name in Departure Mono; if that lacks it too, use the phone's own font. Never mix faces inside a word.
- Long reviews stay in `note`: left-aligned, a blank line between paragraphs. In the feed, show three lines; the rest is on the night's own page.
- There are no bold or italic styles. For emphasis, change the face or the size.
- App text grows with the phone's text size. Text printed on a share card does not.
- Screen titles use `title`, 20px. The act or the list name is the loudest text on its page, at `pixel-32`. Only the wordmark is 40px in the app.
- The wordmark is lowercase "wristband" in `wordmark`. There is no separate logo.

## Shape and depth

- Every object has a 1px `outline`.
- The heavier 2px edge below (`edge`) and the bevel (`raised`) mean "press me". Keys, chips and bands have them. Windows, fields, the pass and the stage frame are flat.
- Pressing moves an object down 2px and swaps `raised` for `sunk`.
- Only dialogs and menus float, on `pop`, which is hard and offset.
- Corners are nearly square: `radius-band`, `radius-control`, `radius-window`. No pills.
- Keyboard focus is a solid 2px `focus-ring` with a 2px gap.

## Layout

- One column. `space-4` at the screen edge, `space-4` or `space-6` between windows.
- App bar on top, taskbar at the bottom, windows between.
- Two nights fit on Home without scrolling.
- People fill in the thing itself, the `Slip` or the `Pass`, not a form about it. Labels sit above, answers on a dashed line.
- A screen has at most one `StageFrame`, one large `Band`, one `primary` button and one `active` window.

## Pictures

- Every photo goes through `DitherPhoto`: three inks, 4 × 4 dither, 2px dots, or 1px in small pictures.
- The real photo shows in one place only, the night's own page, in a `NightPhoto`, and only if its owner turned it on for that night. It is off by default. Otherwise it stays on the phone.
- With no photo, the component paints one of three or four scenes for the category, always the same one for the same show. Never use stock photos, tour posters or venue logos.

## Motion

- Presses are instant. Nothing eases, bounces or fades by default.
- Things move in steps, as if redrawn: a new band feeds out in 8 steps over 400ms, progress fills a block at a time.
- One vibration when the band finishes printing, and none elsewhere.
- With reduced motion, the band appears whole.

## Icons

- **Icons** are one-colour 24px pixel icons from Pixelarticons, for actions. They take the text colour.
- **Objects** are coloured 16 × 16 drawings made for this system, for places and things: tabs, categories, dialogs, empty states.
- Draw icons at 24 or 48, objects at 32, 48 or 64. Any other size blurs the pixels.

## Credits to ship

ChiKareGo2 by Giles Booth is Creative Commons Attribution, so the app's About screen must name it. Departure Mono and Redaction 50 are under the SIL Open Font License; Pixelarticons is MIT. Include their licence texts there too.
