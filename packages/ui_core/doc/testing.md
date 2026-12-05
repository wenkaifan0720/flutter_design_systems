# Testing a design system

Add `ui_core_test` to your test dependencies to check rendered screens for what is wrong in any design: roles and
names, radio groups, tap targets, cursors, labels centred on their visible boxes, clipped text, cut shadows,
contrast, and the room a label keeps from its box's edges. A box that blends into its background (one the colour of
the page, a pane of glass) shows no edge in the pixels: pass the widget types that draw such boxes to the checks'
`faces:`, and they read those widgets' bounds instead. [ui_core_test on pub.dev](https://pub.dev/packages/ui_core_test)

## Lining controls up

Controls that share a line drift apart in ways no one control's test sees: two controls of "the same size" a few
pixels apart, a label a pixel low, a field that shrinks on desktop. ui_core_test's label check finds a label off its
box's centre from the drawn pixels (its README says how it reads a screen). What keeps a line straight:
- one control height per size and density, taken by every control that can share a line;
- content centred in a box of that height, rather than padding added to a line height;
- even leading (`TextLeadingDistribution.even`) on control labels, so a label's line box is centred on its glyphs;
- a row that centres its controls, never one aligned to the bottom or the top;
- one density, the design system's, on every platform;
- a text entry that is an `EditableText` (as the text field recipe builds it) inside the design system's own box, its
  one line centred by alignment, and its icons, counter, help and error the design system's own widgets.

Good to know: a design system drawn with material_ui pins its theme's `ThemeData.visualDensity`, which is compact on desktop
unless the theme says otherwise (tests run as Android, so no test sees it). A Material `TextField` in such a design system is
validated by the design system's own `FormField`, never a `TextFormField`, which builds a decoration even when given
none, and its decoration is null or collapsed with `contentPadding`, `constraints`, `isDense` and
`visualDensity` all set: a decoration field left unset is filled from the platform and the host theme.

`RawControlBox` is that box for a control, its content centred and its text given even leading.
`RawTextEntryBox` is the same for a text entry: one line centred, several starting where one stands, the hint on
the typed text's baseline. Both paint nothing.

A label centred by its line box still looks off: the box is the font's ascent and descent, not its capitals, and the
engine puts the baseline on a whole pixel, so the capitals land a pixel or two from the middle, by a different amount
in each typeface and size. `RawCapCenter` wraps a one-line label, keeps its size, and draws it so that its
capitals' middle, where the engine will draw it, is its box's middle: whatever centres the box (a row, a button's
visible box, a tab, a title bar) then centres the capitals, within half a device pixel (an engine that hints the font, such
as FreeType, also snaps the capitals' top to the pixel grid, which can add up to half a pixel). It takes the
typeface's cap height as
a fraction of its font size (`capHeightFactor`, the font's OS/2 cap height over its units per em). An icon beside
the label is not moved. Around a one-line text entry (an `EditableText`, a `TextField`, or a `RawTextEntryBox`) it does the same for the typed
text and the hint, and the caret, the selection and taps move with them.

What the eye compares in a row is the capitals: a 13 px button label and a 14 px field's text look level when their
capitals' middles are, whatever their baselines. A design system whose labels and entries are wrapped in
`RawCapCenter` holds them on a row's centre line to half a device pixel.

A card's contents drift the same way across rows: a title at 16, rows' text at 26, a checkbox at 22, a chevron that
stops short of the switches above it. A keyline is the line what starts a row (or ends one) sits on. A keyline review of your own reads every card's keylines
on a screen, finding the card and section widgets by type; no check in ui_core_test reads keylines. ui_core 3.1
deprecates the `RawKeylineRegion` and `RawKeylineFace` markers, which no check read and which did nothing at run
time.
