# KDE Store listing — Vertical Clock

Copy-paste material for publishing at [store.kde.org](https://store.kde.org) as
**Gustavo Bessa**, KDE account `cyberbessa`. Everything below is the current text for
version **2.8**; update the version and the changelog on each release.

## What to upload

| Slot | File |
|---|---|
| Product file | `../vertical-clock.plasmoid` |
| Logo | `logo.png` (512×512) |
| Image 1 (main) | `styles-dark.png` |
| Image 2 | `styles-light.png` |

The `.plasmoid` is the whole product — the store serves it straight to *Add Widgets → Get New
Widgets → Download New Plasma Widgets*, and Plasma unpacks it without a build step.

**Category:** Plasma 6 → **Plasma 6 Clocks** (`store.kde.org/browse?cat=708`). Filing it under a
Plasma 5 category hides it from Plasma 6 users browsing in-place from the widget explorer.

**License:** MIT — matches `KPlugin.License` in `metadata.json` and the `LICENSE` file shipped
inside the package. The store's licence field has to agree with both.

---

## Title

```
Vertical Clock
```

## Summary

```
A clock built for vertical panels: eight styles, switchable in the settings.
```

## Description

```
Plasma's built-in digital clock treats a vertical panel as the exceptional case: it keeps HH:MM on
one line and shrinks the font until it fits the panel thickness. Vertical Clock treats vertical as
the main case.

EIGHT STYLES, switchable at any time from the widget's settings:

  Stacked — hierarchy: hour in a heavy weight over the minute in a light one, accent rule between
  Stacked — symmetric: hour over minute, same weight and size
  Blocks — two pills: each number in its own rounded pill
  Blocks — single pill: one pill wrapping hour and minute, date outside it
  Spine — time only: the whole time rotated 90 degrees, read like the spine of a book
  Spine — time and date: two rotated columns side by side, date at no cost in height
  Seven-segment — clean: elevator floor indicator, vector segments with chamfered ends
  Seven-segment — ghost: the same, with unlit segments faintly visible behind the lit ones

BUILT FOR NARROW PANELS

Every element rescales itself to the panel thickness instead of being clipped, so the same widget
works on a 32-pixel panel and a 80-pixel one.

The date is set one word per line. On a narrow panel the date is limited by width, not height:
"19 Aug" on a single line has to fit six glyphs across the panel and each one ends up tiny. Split
into "19" over "Aug", every line is two or three glyphs and scales up several times over in the
same space. A slider sets how large, from 20 to 80 percent of the digit height.

Seven-segment digits are drawn as vector shapes rather than set in a typeface, so their form is
exact at any panel thickness and does not depend on which fonts are installed.

ORNAMENTS, all optional

  Progress underline — a rule under the digits that fills as the current hour, or the whole day,
  goes by
  Separator hairline — sets the clock apart from the tray icons on a crowded panel
  Blinking separator dot — takes the accent rule's place in the stacked styles

SETTINGS

12 or 24 hour, seconds, date format, weekday, date size, pill colour (neutral, white, gray, black,
blue, orange, yellow), spine reading direction, the font, calendar week numbers and which day
starts the week.

THE CALENDAR POPUP

Clicking the clock opens Plasma's own month view — the same component the built-in digital clock
shows, with the same navigation, week numbers and keyboard handling. Week numbers and the first day
of the week are in the settings.

PUBLIC API ONLY

Other vertical-clock widgets fix the layout by copying Plasma's digital clock and patching its QML,
which makes them import org.kde.plasma.private.digitalclock — a private module with no API promise
between releases, and the reason those widgets stop loading after a Plasma update. This one imports
no private module at all. The calendar is reached through a loader, so even if that module ever
moves, the clock in the panel keeps working and only the popup is affected.

Colours come from the Plasma theme, so it follows light and dark without any configuration.

SOURCE

github.com/Cyberbessa/plasma-vertical-clock — MIT licensed. Issues and patches are welcome there.

REQUIRES Plasma 6.0 or newer.
```

## Tags

```
clock, plasma6, plasmoid, widget, panel, vertical, digital, seven-segment, time, date, breeze
```

## Changelog for 2.4

```
2.8 — First public release.
```

---

## Links

The form has fields for the project's own addresses. Both already point at the public mirror, and
match what `KPlugin.Website` and `KPlugin.BugReportUrl` carry inside the package:

| Field | Value |
|---|---|
| Homepage / source | `https://github.com/Cyberbessa/plasma-vertical-clock` |
| Bug tracker | `https://github.com/Cyberbessa/plasma-vertical-clock/issues` |

Nothing needs changing in the package once the store page exists — the store URL is not kept in the
metadata, so there is no second round of upload.

## Releasing a new version

Three numbers move together, and `build.sh` enforces the first two:

1. `KPlugin.Version` in `package/metadata.json`.
2. `widgetVersion` in `package/contents/ui/configGeneral.qml` — the settings page prints it, so a
   silently skipped upgrade is visible from the widget itself.
3. The version and the changelog on the store page.

Then `./build.sh`, upload the new `.plasmoid`, and push the mirror.

## About the images

`styles-dark.png` and `styles-light.png` are rendered from the production QML itself, offscreen,
at panel scale with Breeze colours — not mockups. Regenerating them needs a Qt 6 QML runtime and an
offscreen render; on a machine that already runs Plasma, taking fresh screenshots is simpler.

`logo.png` is rendered the same way from [`logo.qml`](logo.qml), its design source, which is the
widget's default style at logo scale: a vertical panel strip with the hour heavy over the minute
light and the accent rule between. Typography rather than the seven-segment face on purpose —
segments turn to mush below about 96 px because the gaps between them vanish, while these digits
still read at 32, and the store shows the logo small far more often than large. Editing the time,
the colours or the proportions is editing that file.

The widget keeps `"Icon": "clock"` in its metadata rather than shipping this logo as its icon. That
is the system's own clock icon, so the entry in Plasma's widget explorer matches whatever icon
theme is in use instead of dropping a coloured tile among monochrome Breeze glyphs.

A screenshot of the widget living in your own panel is worth adding as a third image, because it
shows the thing in context. Spectacle's rectangular-region capture over the panel does it:

```sh
spectacle --region --background --nonotify --output ~/Pictures/vertical-clock-panel.png
```
