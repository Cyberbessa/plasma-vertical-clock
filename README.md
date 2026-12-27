# Vertical Clock

A KDE Plasma 6 clock built for **vertical panels**. Plasma's own digital clock treats a side panel
as the exceptional case — it keeps `HH:MM` on one line and shrinks the font until it fits the panel
thickness. This one treats vertical as the main case, in eight styles you switch from the widget's
settings, and clicking it opens Plasma's month view just like the built-in clock.

![The eight styles, dark](store/styles-dark.png)

![The eight styles, light](store/styles-light.png)

Licensed MIT. Requires **Plasma 6.0 or newer**.

## Install

Download `vertical-clock.plasmoid` from this repository, then:

```sh
kpackagetool6 --type Plasma/Applet --install vertical-clock.plasmoid
```

Or, in Plasma: right-click the panel → **Add Widgets** → **Get New Widgets** → **Install Widget
From Local File** → point at the `.plasmoid`.

Either way it then shows up in the widget list as *Vertical Clock*; drag it onto the panel.
Switching style is right-click on the widget → **Configure Vertical Clock**.

**For an upgrade, use the command line.** The graphical installer routinely does nothing at all
when the applet is already installed, and says nothing about it — the dialog closes as if it had
worked:

```sh
kpackagetool6 --type Plasma/Applet --upgrade vertical-clock.plasmoid \
  && systemctl --user restart plasma-plasmashell.service
```

The settings page prints the running version at the bottom, so a silently skipped upgrade is
visible from the widget itself. To check without opening it:

```sh
grep -o '"Version"[^,]*' ~/.local/share/plasma/plasmoids/com.cyberbessa.verticalclock/metadata.json
```

## Why a widget of its own

The vertical-clock forks that exist fix the layout by copying `org.kde.plasma.digitalclock` and
patching its QML — which is why they import `org.kde.plasma.private.digitalclock`. That module is
**private**: it carries no API promise across Plasma releases, and it is what makes those widgets
stop loading after an update.

This one imports no `org.kde.plasma.private.*`. The clock is built on `plasmoid`, `core`,
`components` and `kirigami` — public API, stable across 6.x.

## The calendar popup

Clicking the clock opens **Plasma's own month view** — the same component the built-in digital
clock shows, with the same navigation, week numbers and keyboard handling. Week numbers and the
first day of the week are in the settings, under the same names and defaults the built-in clock
uses.

It comes from `org.kde.plasma.workspace.calendar`. That module is public — it is packaged and
shipped on its own, and carries no `private` in its name — but it belongs to plasma-workspace
rather than to the frameworks, so it is a notch less settled than `kirigami` or `components`.

Which is why it is reached through a `Loader`, in `CalendarPopup.qml`, instead of being imported
from `main.qml`. Behind a Loader a failed import fails alone: the clock in the panel keeps
working and only the popup comes up empty, with a line saying which module is missing. Imported
from `main.qml` it would take the whole widget down with it.

Opening it is the widget's own job. Plasma does not expand a compact representation that ignores
the mouse, so the clock is a `MouseArea` that toggles `expanded` — and it captures that state on
*press*, not on click: Plasma closes an open popup the moment the button goes down, so reading
`expanded` inside `onClicked` would find it already false and reopen what you meant to close.

**Calendar events** are optional and off by default. The *Calendar events* settings page lists the
same plugins the built-in clock uses — holidays, astronomical events, and, with `kdepim-addons`
installed, PIM events from calendar accounts such as CalDAV or Nextcloud. Enabling one marks the
days that have events and lists the selected day's events beside the month. Plugins with
settings of their own get a page in the same dialog once enabled and applied. All of it goes
through `org.kde.plasma.workspace.calendar`; nothing private is involved.

What the popup deliberately leaves out is the extra time-zone clocks. Those are the part of the
built-in clock that does need `org.kde.plasma.private.digitalclock`.

## The eight styles

| Style | What it is |
|---|---|
| **Stacked · hierarchy** | **default** — hour in a heavy weight over the minute in a light one, accent rule between them |
| Stacked · symmetric | hour over minute, same weight and same size |
| Blocks · two pills | each number in its own rounded pill |
| Blocks · single pill | one pill wrapping hour and minute; the date sits outside it |
| Spine · time only | `HH:MM` rotated 90°, like the spine of a book — the style that spends the least panel height |
| Spine · time and date | two rotated columns side by side; fits the date at no cost in height |
| Seven-segment · clean | vector segments, elevator-indicator shape, only the lit ones |
| Seven-segment · with ghost segments | the same, with the unlit segments faintly visible, the way a physical LED panel looks |

The seven-segment digits are drawn as **vector shapes**, not set in a typeface: each segment is a
chamfered hexagon on a canvas. That bevel where segments meet is what makes the shape read as a
real display, and drawing it means the form is exact at any panel thickness instead of depending
on which fonts happen to be installed. The colour is the theme's text colour — white on a dark
panel, and still legible if the theme is switched to a light one.

In the **clean** variant a `1` is shifted to the middle of its cell. A seven-segment `1` lights
only the two right-hand segments, and without the ghost grid behind it there is nothing to show
that the cell is wider than the digit — so it reads as hanging off the right edge. Only `1` is
treated this way: centring digits in general would make them slide sideways as the time changes,
and in the **ghost** variant the unlit grid already shows where the cell is, so the canonical
position is the correct one there.

The **spine** styles have a reading direction of their own: by default they rotate clockwise and
read top to bottom. *Spine reads top to bottom* flips it — and the two columns swap sides with it,
because under a clockwise rotation the column that reads as the first line is the right-hand one.

The **blocks** styles take a pill colour: *neutral* (default) derives from the theme's own text
colour at low alpha, so it reads as a tint of the panel rather than a colour of its own. White,
gray, black, blue, orange and yellow are solid; on those the digits switch to near-black or
near-white by the pill's luminance, so they never disappear into the fill.

## What else is configurable

- **Date, on by default**, in the `d MMM` format (`19 Aug`). The field takes any Qt pattern:
  `d` day, `MMM` short month, `MMMM` full month, `yy` year.
- **Date size**, 20–80% of the digit height. The date is set **one word per line**, which is what
  makes it legible on a narrow panel: `19 Aug` on a single line has to fit six glyphs across the
  panel width, so each one ends up tiny; stacked as `19` over `Aug` every line is two or three
  glyphs and scales up several times over in the same space.
- **Weekday**, separate from the date — with both on, it takes a line of its own above.
- **Seconds**, off. Turning them on switches the tick from 1 min to 1 s, which wakes the CPU sixty
  times as often, and on a narrow panel it crowds the layout. They are here for completeness.
- **24-hour**, on. In 12-hour mode a small `AM`/`PM` appears below the minute.
- **Progress underline** — a rule under the digits that fills left to right as the current hour,
  or the whole day, goes by.
- **Separator hairline above the clock** — sets it apart from the tray icons on a busy panel.
- **Blinking separator dot** — **stacked styles only**, where it takes the accent rule's place
  between the hour and the minute. The other styles have no gap in which a dot would read as a
  separator rather than as a stray mark, so the setting is greyed out while they are selected.

Both of the first two get **noticeably more clearance under the seven-segment styles**. Segments
run to the very edge of their cell, with none of the empty ascender-and-descender band a line of
text carries along, so the margin that reads as breathing room under type reads as crowding
there.
- **Font** — the theme's by default; the list offers the system fonts.
- **Week numbers** in the calendar popup, and **which day starts the week** — follow the system
  locale, or force Sunday, Monday or Saturday.

## How the text fits any panel thickness

This is the problem that defines the widget, and the answer has two parts.

- **`fontSizeMode: Text.Fit` with `font.pixelSize: 1024`.** The high pixelSize is a starting
  point, not a final size: `Fit` only scales down, never up. The text then follows the panel
  thickness instead of being clipped. It is the same technique the upstream clock uses.
- **An invisible probe measures before anything is drawn** (`Metrics.qml`, `ProbeText.qml`). On a
  vertical panel the widget has to state how much height it needs *before* it exists, and that
  depends on the width the panel handed it. The probe is an invisible label whose geometry Qt lays
  out all the same — the height the widget asks for comes from there.

The probe's sample is `"00"` on purpose. Pinning the height to two fixed digits keeps the size
steady when `11` becomes `08`, instead of the clock jumping size every minute.

The spine styles size their font against a box **28% taller** than the column. `Text.VerticalFit`
fits the whole line box — ascender through descender — while digits only occupy about 72% of that
band, so fitting against the column directly leaves the glyphs well short of filling it. The extra
band is empty space above and below the digits, so it costs no width.

The tick is a `Timer` that **reschedules itself on every fire** with the exact interval left until
the next rollover, rather than a repeating 1000 ms `Timer`. It does not drift, and it
resynchronises after suspend on its own: the first tick after waking already lands on the correct
rollover.

## Build from source

```bash
./build.sh
```

Validates `metadata.json` and rewrites `vertical-clock.plasmoid`. The zip runs from inside
`package/`, not from outside: Plasma's installer requires `metadata.json` at the **root**
of the archive, and zipping the folder would produce a package it refuses without saying why.

## Troubleshooting

- **Reinstalled and nothing changed.** Check the running version first — the settings page shows
  it at the bottom, or read it from the installed `metadata.json` with the command above. If it is
  still the old number, the graphical installer skipped the upgrade silently; use
  `kpackagetool6 --upgrade`. If `kpackagetool6` refuses too, the package version is not higher than
  the installed one: bump `KPlugin.Version` in `metadata.json` and run `./build.sh` again.
- **The version went up and the old layout is still there.** That is the QML cache. Clear it and
  restart the shell: `rm -rf ~/.cache/plasmashell/qmlcache && systemctl --user restart
  plasma-plasmashell.service`.
- **Nothing works and you want a clean slate.** Remove and install rather than upgrade:
  `kpackagetool6 --type Plasma/Applet --remove com.cyberbessa.verticalclock` then
  `--install ~/Downloads/vertical-clock.plasmoid`. The widget has to be re-added to the panel
  afterwards.
- **The widget shows up blank on the panel.** A QML error — nothing surfaces in the panel's log.
  Run `plasmawindowed com.cyberbessa.verticalclock` in a terminal: it opens the widget in a window
  and prints the error.
- **The clock works but the popup is empty.** The message in it names the missing QML module,
  `org.kde.plasma.workspace.calendar`. On a normal Plasma install it is already there; on a
  trimmed one, install the package that provides it (`qml6-module-org-kde-plasma-workspace-calendar`
  on Debian-family, part of `plasma-workspace` elsewhere).
- **It does not appear in the widget list at all.** Check that `metadata.json` landed at the root
  of the zip: `unzip -l vertical-clock.plasmoid | grep metadata`.
- **Two clocks in the widget list.** An earlier build used the plugin id
  `com.cyberbessa.relogiovertical`. Remove it with
  `kpackagetool6 --type Plasma/Applet --remove com.cyberbessa.relogiovertical`.

## Publishing

The widget is published on the [KDE Store](https://store.kde.org) by **Gustavo Bessa**, KDE account
`cyberbessa`, under the **MIT** licence. Everything the upload form asks for — title, summary,
description, tags, category, changelog — is written out ready to paste in
[`store/LISTING.md`](store/LISTING.md), along with the two images.

`store/styles-dark.png` and `store/styles-light.png` are rendered from the production QML itself,
offscreen at panel scale with Breeze colours. They are not mockups: the geometry is whatever the
widget actually produces. `store/logo.png` comes from `store/logo.qml`, its design source — the
default style drawn at logo scale.

Three things have to agree on every release, and `build.sh` enforces the last two:
`KPlugin.Version` in `metadata.json`, `widgetVersion` in `contents/ui/configGeneral.qml`, and the
version on the store page.

## What is in here

| Path | What it is |
|---|---|
| `package/` | the plasmoid source — `metadata.json`, `LICENSE`, `contents/` |
| `build.sh` | zips `package/` into the installable `.plasmoid`, validating the metadata first |
| `vertical-clock.plasmoid` | the built artefact, committed so installing needs no build step |
| `store/` | listing copy, logo and images for [store.kde.org](https://store.kde.org) |

Installed, the package lands in `~/.local/share/plasma/plasmoids/com.cyberbessa.verticalclock/`.
Plasma's installer unpacks it there; nothing is copied by hand.

> Requires **Plasma 6.0 or newer** — the widget is a `PlasmoidItem`, a type that does not exist in
> Plasma 5. The calendar popup additionally wants `org.kde.plasma.workspace.calendar`, which ships
> with plasma-workspace; without it the clock still works and only the popup comes up empty.
