## 0.3.1

- Backlit is discontinued and gets no new versions. This one is 0.3.0 with a README that says so; it goes on working
  with ui_core 3.

## 0.3.0

- `namedRanges` on `BacklitCalendar.range` and `BacklitDateRangePicker`: ranges to choose by their names, "Last 7
  days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `BacklitSlider.semanticFormatterCallback`: what a screen reader says for a value. It heard “38%” of a week's 20 hours.
- A screen reader hears the name of any control once where its `BacklitTooltip` says the same, not only an icon
  button's.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A `BacklitTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- On a phone `BacklitCalendar` is as wide as the page. It left room at one side.
- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- `BacklitMenu.align` and `BacklitPopover.align`: at the end of a page they can
  end where their button does. They always began with it, and ran on past the page's edge.
- Under a mouse a tab of a `BacklitTabBar`, a segment of a `BacklitSegmentedButton` and a place of a
  `BacklitNavigationBar` or a `BacklitNavigationRail` shows its name in full ink, and no panel comes under it.
- `BacklitTable` stays as wide as its place while its words fit. With little room to spare, its last column was cut.

## 0.2.0

- `BacklitSlideToConfirm` and `BacklitHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may
  take its time and may fail: the part shows both.
- `BacklitMentions` round a text field: people after @, commands after /, each one piece of the text with light at its
  rim.
- `BacklitThumbnail` and `showBacklitImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `BacklitBoard`: columns of cards that move with a mouse, a finger or the keyboard. The card in the hand has a lamp
  behind it.
- `BacklitThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `BacklitTextField`: how the text could go on, quieter than what is typed.
- `BacklitDataTable.detailBuilder`: rows that open to show more under them.
- `BacklitMeter.parts`: a meter of several parts, each in its own colour, the one picked full of light.
- The chosen part of a segmented button keeps its light where it is under a pointer.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `BacklitScaffold` ends at the top of a phone's keyboard, so a field at its foot stays in sight. An app that
  padded the page for the keyboard itself has the room twice until it takes that out.
- An iPhone's swipe from the screen's start edge goes back from a `BacklitPageRoute`.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.

## 0.1.0

The first release of Backlit: buttons and panels in front of a wall with a lamp behind them, and fields, sliders and
switches as openings with the light inside.

- `BacklitApp` and `BacklitThemeData`, light and dark, with Hanken Grotesk for words and Overpass Mono for code.
- Light round what matters: the main action, the chosen place and what is running. A press pushes a panel to the wall, and
  its light gets narrow and bright.
- `BacklitEffects` turns the light down, or off, for the app, for one kind of component or for a single one.
  `BacklitLamps` holds its colours: six pairs of lamps, or your own.
- 109 parts on ui_core's behaviours, among them charts, date and time pickers, a command palette, and the small parts for
  chats and agents. Each has a page with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
