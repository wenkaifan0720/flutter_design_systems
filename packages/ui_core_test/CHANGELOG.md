## 2.19.0

### Added

- `phone_money_fields.dart` with `testPhoneAndMoneyFields` checks a phone field and a money field: how a country and a currency are chosen in a
  window and on a phone, what a screen reader hears, Arabic, large text and forms, and that both are as high as a text field. It needs
  ui_core 3.30.0.
- `testDataGrid` checks that a grid without rows says "No rows", and "No results" after a search.
- `testDataGrid` takes `totalsRule`, for a design system whose line above the totals is heavier than 1.
- `testDataGrid` takes `rowsAreLines`, for a design system whose rows are lines of text without rules between them. It finds the grid's own words in
  capitals and in lower case too.
- `page_state.dart` with `testPageKeepsState` checks that a page keeps what is typed in it when its window gets wider or narrower, as when a tablet
  is turned.
- `schedule.dart` with `testSchedule` checks a calendar of events drawn with `RawSchedule`: what opens a day and what has no room, an event of 15
  minutes, events that are moved, made longer and made anew, one that is selected, a server that is slow or fails, and the room in a window, on a
  tablet and on a phone, with large text and from right to left. It needs ui_core 3.30.0.

### Fixed

- `flutter build web` no longer stops in some apps with "The compiler crashed: RangeError".

## 2.18.0

### Added

- `data_grid.dart` with `testDataGrid` checks what a design system draws round a `RawDataGrid`: rows on their way and ones that failed, cells that
  people change, check boxes, groups, trees, sums, menus and large text. It needs ui_core 3.29.0.
- `contents.dart` with `testContents` checks the list of a page's headings: where it stands on a computer and on a phone, that it marks what is read
  and goes there by mouse, finger and keys, what a screen reader hears, and that large text has room. It needs ui_core 3.29.0.
- `period_pickers.dart` with `testPeriodPickers` checks date pickers that take whole weeks, months, quarters or years: what
  a press gives, the way from the days to the years, the keyboard, and the room on a phone with large text. Its
  `testTimeRangePicker` does the same for a picker of a range of times. Both need ui_core 3.29.0. For a calendar like that
  of Windows, whose arrows choose at once and whose month opens a menu, set `hasWiderPages` and `opensByTab` to false.
- `values_heard.dart` with `testValuesHeard` finds the charts, rings and other widgets whose value a screen reader on a Mac doesn't hear, such
  as one that says "Storage" and not "70%", and a check box that doesn't say it is mixed. `lostValues` lists them for the screen of any
  test. It needs ui_core 3.29.0.
- `testNamedDateRanges` has `besideTitle`, to set to false where the names beside the days don't begin on the line of the month's title.
- `reader_tree.dart` with `ReaderTreeBinding` stands over a whole test and fails it where a screen reader on a Mac would lose the page, as it did
  after a `RawPopover` had faded out before ui_core 3.28.0. For a binding of your own there is the mixin `ReaderTree`.

### Changed

- `testTypedLetters` wants the same letter typed twice to stay on the first item that starts with it on a Mac, as in the menus of macOS, and to go on to
  the next on other systems. A menu made with `RawPopover` does so from ui_core 3.29.0 on; for one of your own set `RawTypeToFind.inMenu`.

### Fixed

- `DesignTapTargetGuideline` takes the two times of a `RawTimeRangeField` as one field, as it does a day with its time.
- `DesignFocusMarkCheck` takes a ring round a control and what stands beside it, such as a tag and its cross, as whole. It
  said that the ring was cut.
- `DesignFieldSemanticsCheck` checks a `RawTimeRangeField` too: that a screen reader hears its name once.

## 2.17.0

### Added

- `opens_heard.dart` with `testOpensHeard` checks that a screen reader hears the name of a dialog, a sheet or a popover
  as it opens, and that on a computer the focus goes into it.
- `arrows_heard.dart` with `testArrowsHeard` checks that it hears the row that the arrow keys go to in a menu, a select,
  a combobox and a command palette, and the one that Enter takes while one types.
- `error_heard.dart` with `testErrorHeard` checks that it hears the error of a field as it comes and as it changes, and
  that the field stays the same one meanwhile. All three need ui_core 3.28.0.
- `testErrorHeard` has `errorWidgets` for fields whose error is a widget of the app's: a screen reader has to find it once, whether it is a `Text` or not.

### Changed

- `testNavigationKeys` also tests a rail and a sidebar with nine destinations on a phone held sideways, in normal and
  in large text: nothing may run over or lie under the notch, and the last destination has to be reached with a
  finger, with the keyboard and with a screen reader.
- `testSelectKeys` also checks that a finger takes an option of a select, and that the page under the open list hears nothing of it.

### Fixed

- The checks no longer take a tab or an item of a menu for a button in a test for macOS, Windows or Linux, where ui_core 3.28.0 makes them
  buttons for a screen reader as well.
- `testFieldMenu` no longer leaves its clipboard to the tests after it.

## 2.16.0

### Added

- `testClosing` has `typed` for a list that opens by typing, such as that of a mentions field: what to type after the
  tap, by the name of the part.
- `pull_mark.dart` with `testPullMark` checks that the mark of a pull to refresh keeps its shape in the little room it has
  as the pull begins.
- `testBesideSheet` in `sheet.dart` checks that a sheet at the bottom is as large as it is drawn: in a wide window a
  press beside it closes it, and a drag there doesn't move it; on a phone it closes when it is pulled down by more than
  half of its height. It needs ui_core 3.26.0.

### Changed

- `testOpenAndClosed` also checks that a button doesn't say that it is open and that it is selected too.

## 2.15.0

### Added

- `enter_in_field.dart` with `testEnterKeepsField` checks that a combobox or a tag input keeps the focus and the
  keyboard after Enter.
- `click_focus.dart` with `testClickHidesFocus` checks that Tab shows the focus on a control and that a click takes all
  of it away.
- `testClosing` has `moves`: with it each part has to open with a movement too, for a design system whose menus move.
- `held_keys.dart` with `testHeldKeys` checks that a button, a switch or a row acts once however long Space or Enter is
  held, and that a number field, a slider or a button that repeats on purpose goes on. It needs ui_core 3.25.0.

### Changed

- `testClosing` takes about half the time. What it asks is the same.

## 2.14.0

### Added

- `testFieldHeight` also tests that the texts of all fields start on one line, in both text directions. A field with
  an icon before its text or called `… with a tag` is left out. `ownStart` names those that start elsewhere on
  purpose.
- `testFieldHeight` has `lists`. Name the fields there that open a list of options, and it tests that the options start
  where the text of the field does.
- `escape.dart` with `testEscapeCloses` checks that Escape closes a menu, a select, a popover or a date field, whether a
  finger, a mouse or a key opened it, and that the button that opened it has the focus then.
- `slider_keys.dart` with `testSliderKeys` checks that a slider takes the arrow keys, Page Up, Page Down, Home and End.
- `toolbar_keys.dart` with `testToolbarKeys` checks that the keyboard reaches every control in a toolbar, also beside a
  text field or a slider. It needs ui_core 3.24.0.
- `testFieldOpensAgain` in `escape.dart` checks that a press on a combobox or a tag input opens its list again after
  Escape.
- `no_english_left.dart` with `testNoEnglishLeft`: in Spanish, Arabic, Chinese and German no text from a design
  system's own code is left in English, shown or read out, also in what a button opens. `englishLeft` returns the texts
  that are, for a page of your own.
- `testTextsTranslated` in the same library: every text of a design system's `…Localizations` has a translation, and
  its own table has each of them in all 30 languages of ui_core, with the same placeholders.
- `page_keys.dart` with `testPageKeys` checks that Page Up, Page Down, Home and End scroll a page of a design system, that
  Space still presses the focused button, and that nothing scrolls under a dialog. It needs ui_core 3.24.0.
- `menu_tab.dart` with `testTabLeavesMenu` checks that Tab closes an open menu or select and goes on to the control
  after its button, and that Shift+Tab goes back to the button. It needs ui_core 3.24.0.
- `typed_letters.dart` with `testTypedLetters` checks that a letter typed in a menu goes to the item that starts with it,
  and `testTreeLetters` that a letter typed in a tree goes to the row that does.
- `switch_drag.dart` with `testSwitchDrag` checks that a finger and a mouse push the thumb of a switch, and that a tap
  still turns it. `testSwitchRowDrag` does the same in a row with a switch at its end. They need ui_core 3.24.0.
- `closing.dart` with `testClosing` checks that a menu, a popover or a dialog that opens with a movement also closes with
  one, and that it doesn't stand still before it goes. It needs ui_core 3.24.0.
- `tag_input.dart` with `testTagInput` checks that a finger and a mouse hit the button that removes a tag and don't
  remove the tag beside it, and that a screen reader says which tag it removes. It also checks that for a screen reader
  the text is no higher under several lines of tags than without a tag.
- `row_actions.dart` with `testRowMoves` and `testSwipeActions` checks that a screen reader can move a row and take its
  swipe actions, and hears the row's name with them, and that a finger, a mouse and a trackpad slide the row aside.
  `testRowMoves` also checks that Escape puts back a row that a finger holds, which needs ui_core 3.24.0.
- `testEscapeClearsSearch` in `escape.dart` checks that Escape clears a search field, which keeps the focus, and closes
  the dialog round it only when there is nothing to clear. It needs ui_core 3.24.0.
- `testSliderEscape` in `slider_keys.dart` checks that Escape takes back the drag of a slider. It needs ui_core 3.24.0.
- `month_swipe.dart` with `testMonthSwipe` checks that a finger's throw turns the month of a calendar, in both text
  directions, and that a short pull or a mouse doesn't. It also checks that Page Down and Page Up turn the month. It
  needs ui_core 3.24.0.
- `field_menu.dart` with `testFieldMenu` checks that a right click opens the menu of a text field, and that on Windows the
  Menu key and Shift with F10 do, where the arrow keys and Enter choose and Escape leaves the selection. It needs ui_core
  3.24.0.
- `table_rows.dart` with `testTableRows` checks that a click with Shift, Control or Command chooses rows in a data table,
  and that Page Up, Page Down, Home and End move the focus in a long one, with the focused row in view. It needs ui_core
  3.24.0.
- `reading_order.dart` with `testBarReadFirst` checks that a screen reader reads the title and the buttons of an app bar
  before the page, on a phone, a tablet and a computer.
- `progress_bar.dart` with `testProgressBars` checks that a screen reader hears the name of a progress bar and how far
  the work is, and that in a browser it is a progress bar there too. A button or a row with a bar in it must stay a
  button. It needs ui_core 3.24.0.
- `navigation_keys.dart` with `testNavigationKeys` checks that Tab reaches a navigation bar, a rail or a sidebar once, that
  the arrow keys move between its destinations, that Enter opens one, and that a screen reader hears tabs. It needs ui_core
  3.24.0.
- `list_keys.dart` with `testListKeys` checks that a list or a sidebar with a selection takes a click, the arrow keys and
  a typed letter as the lists of a desktop do. `RawListSelection` of ui_core 3.24.0 passes it. Set `arrowsSelect` to false
  for a list in which these keys only move.
- `loops_rest.dart` with `testLoopsRest` checks that a spinner, a progress bar without a value and a skeleton ask for no
  frames while they are scrolled away, in a tab that doesn't show or on a page under another, and that they are where
  they would be when they come back.
- `open_closed.dart` with `testOpenAndClosed` checks that a button that opens something, such as a select or a date
  field, says for a screen reader whether that is open, and `testFieldOpenAndClosed` the same of the text field of a
  combobox or a tag input. They need ui_core 3.24.0.
- `text_leading.dart` with `testLeading` checks that every text style with a height has `TextLeadingDistribution.even`,
  an app's own too, and that a text field is as high without a hint as with one. With both leading distributions Flutter
  shows the same words now higher and now lower, by what was shown first. `TextLeadings` finds such styles on pages of
  your own; `englishLeft` calls `onShown` for each part it shows, so one walk does for both.
- `menu_roles.dart` with `testMenuRoles` checks that a screen reader in a browser finds a menu with its items, without a
  browser. It needs ui_core 3.24.0.
- `testToast` has `showWithoutAction`. With it, the test also checks that a toast without an action has as much room
  after its text as before its icon or its text.
- `testOneTextChanged` in `no_english_left.dart`: an app can change one text of a design system and keeps all others in
  the user's language. It needs ui_core 3.24.0.

### Changed

- `testFieldHeight` also checks that a screen reader finds a text field as high as it is drawn. `border` says how thick
  the border is that it may leave out: 2 pixels, unless you give another number. A tag input passes with ui_core 3.24.0.
- `testSelectKeys` also checks that a letter typed in a select goes to the option that starts with it.
- `DesignFieldSemanticsCheck` also checks date and time fields: a screen reader must reach the day, the month, the year
  and the calendar button one by one.
- `testPageKeyboard` also checks that Tab goes through a long page to its end before it goes to what is below it. If it
  fails, put a `FocusTraversalGroup` with a `RawReadingOrderTraversalPolicy` (ui_core 3.24.0) round the pages of the app.
- `testRowMoves` also finds a handle in a list whose rows don't make room, and is red where a finger pulls the list out
  of its place.
- `testSelectKeys` also checks the closed select: Down, Up and Alt with Down open it at its value, a typed letter at the
  option that starts with it, and Alt with Up takes the option in the open list. It needs ui_core 3.24.0.
- `testTooltip` also checks that a tooltip stays while the mouse is on it, that Escape closes it, and that a button
  under it gets its click and shows its own tooltip. If that fails, set `ignorePointer` on the `RawTooltip` in a
  `RawTooltipPlacement`. It needs ui_core 3.24.0.

### Fixed

- `DesignBlurCheck`, `DesignEdgeShapeCheck`, `testRoundEnds` and `shaderScreens` leave no layer behind of a widget that
  adds one while it paints. A test that looks for leaks failed there.

## 2.13.0

### Added

- `even_gaps.dart` has two tests. `testCrumbGaps` checks that the arrows of a breadcrumb are in the middle between two
  steps, however short, and that a tap beside a short step reaches it. `testTypedGaps` checks that a time and a date
  have no gaps between their digits, and that their fields are as high as a text field. They need ui_core 3.22.0.
- `message_in_view.dart` with `testMessageInView` checks that a message field at the bottom of a page stays in view as
  it grows, together with its send button, on a phone and on a computer. If it fails, put a `RawWholeInView` (ui_core
  3.22.0) round the field.
- `DesignTapTargetGuideline` in `guidelines.dart` is Flutter's `MinimumTapTargetGuideline` for screens with date and
  time fields too: it checks the size of the whole field, not of its parts.
- `testRowCorners` in `select_beside_combobox.dart` checks that the highlight of the first and the last row stays inside
  the corners of a list, a menu and a command palette. Run it with the roundest theme that your design system has.
- `shader_pixels.dart` with `shaderScreens` counts how many pixels your own fragment shaders draw for a page, as a
  multiple of the window. A high number is slow on a phone.
- `select_keys.dart` with `testSelectKeys` checks that the arrow keys start from the selected option of a select,
  whether it was opened with a click, with Enter or with Space.
- `drawn.dart` with `readDrawnHole` reads from a picture the outline that a shadow, a glow or a focus ring goes round.
  Use it to test that a ring follows the corners of its component.
- `DesignBlurCheck.mostOnWeb` limits how many blurs may be on the screen in a browser, where the blurred shadow of a
  small shape is slow. Without it they are not counted. `paintSoftShadow`, `RawBoxDecoration` and `RawShapeDecoration`
  of ui_core 3.22.0 draw the same shadows without a blur. With it the check also reports a widget that makes its
  `Vertices` again when it only moves.
- `testSheetOverBar` in `sheet.dart` checks that on a phone a sheet and an action sheet cover the navigation bar, that
  their content keeps clear of the home indicator, and that nothing shows through or disappears while a finger drags
  one.
- `testWholeNumbers` in `whole_numbers.dart` checks that a number field shows its whole number, with one, two and four
  digits, also at 200 % text size.
- `field_height.dart` with `testFieldHeight` checks that a text field, a search field, a select, a tag input and a date
  field have the same height, also with a button or a tag in them, on a touch screen and with a mouse, and at 200 % text
  size. It also checks the space round a button in a field. `onEdge` names the fields whose button is joined to their
  edge, and `faces` the widgets that draw a button's surface if its edges are soft.

### Changed

- `DesignEdgeShapeCheck` reports a highlight that reaches out of the corners of its card, for the mouse, a press and the
  focus. `testSelectBesideCombobox` does so for the first and the last row of a list, a menu and a command palette, and
  also checks that a press on a combobox's arrow opens its list.

### Fixed

- `DesignLabelCheck` and `DesignFaceInsetCheck` ignore a `CustomPaint` that draws nothing that can be seen, such as the
  one round the scale of a `RawRulerPicker` in ui_core 3.22.0.
- The checks no longer look at what a render object lays out but doesn't paint, such as a button that has no room in a
  `RawToolbarOverflow`.

## 2.12.0

### Added

- `select_beside_combobox.dart` with `testSelectBesideCombobox`: the open list of a combobox marks its value, the
  pointer's row and the keys' row as the list of a select does, and hangs as far from its field, over it and under it. So
  does a tag input's. In a menu and a command palette one row at most is marked. It needs ui_core 3.21.0.
- `field_line.dart` with `testFieldLine`: one line of words stands in the middle of its field, and what stands beside it
  on that line has the same middle, within half a pixel, at 200 % text size too, and at a finger's sizes as at a
  pointer's. With more lines, what stands at the end of a message field keeps to the last one, or to the first
  (`endOnFirstLine`).
- `states_read.dart` with `testStatesRead`: every word and sign of a part can be read against what is under it, at rest,
  with the keyboard's focus, chosen, under the pointer and held, and so in the list it opens. In each theme you give it.
  `unreadStates` tells what can't be read, for a test of your own.
- `loadFontManifest(package: …)` loads the families of the package whose tests run under the names its text styles use.
  Without it a design system's own tests drew its words in the test's letters.
- `DesignTabRoundCheck` goes through a page with Tab and names where it is caught: at a control that takes the focus
  back, or in a part that sends it round. It names a control that has the focus out of view, too.
- `DesignFocusMarkCheck` goes through a page with Tab and reads the pixels of each control with the focus and without. It
  names one whose mark can't be seen (less than a 2 px line along its shorter side in 3:1), and a ring that is cut at a
  side by the list it is in or the row beside it.
- `round_ends.dart` with `testRoundEnds`: a corner scale's `fullMaxRadius` is the most a round end reaches, in every
  control that is a pill or a circle by the scale's full step, and what is round by nature, a switch or a radio button,
  stays as it is. It reads the corners a part draws.
- `DesignEdgeShapeCheck` goes through a page with Tab and names a line or a fill at a control's edge that hasn't the
  control's own corners: its focus ring, an error's line, what a pointer or a finger brings. Outside a corner the right
  radius is `RawCornerBorder.outsetRadius`. It needs ui_core 3.21.0.
- `testStatusBarTap` in `status_bar.dart`: a tap on an iPhone's status bar leads a design system's page to its top, and
  nothing does so on Android or on a computer. `testSheetPlace` holds that it leads what is in a sheet to its top. It
  needs ui_core 3.21.0.

## 2.11.0

### Added

- `page_time.dart` with `testPageTime`: with less motion a page is there, and gone, within 100 ms. The setting is an
  iPhone's, which leaves the times of a route as they are.
- `testTooltip` tests that a tooltip goes as a page opens over it, a menu or a dialog, while the mouse still rests on its
  button. It needs ui_core 3.20.0.
- `panel_theme.dart` with `testPanelTheme`: an open dialog, sheet or menu follows the app's theme when it changes, and
  one opened from a part of the page with a theme of its own keeps that. It goes by what is drawn, so it finds a copy of
  the theme, the page's text style taken along and a part's own colours alike.
- `DesignBlurCheck` names what draws a blur whose sigma is 0.5 or less. Impeller takes it for no blur, and then blurs it
  the long way, in passes of its own, in every frame. One such shadow under each of seven keys took more than half of
  their page's time on the raster thread; 0.51 looks the same.

## 2.10.0

### Added

- `sheet.dart` with `testSheetPlace`: a sheet rises from the foot of a narrow window and stands in the middle of a wide
  one. Escape and a press beside it close it and the focus goes back, a long one scrolls on a phone on its side, and a
  text field in it keeps its words, its cursor and the keyboard as the window's width changes. It needs ui_core 3.19.0.
  `testActionSheetPlace` holds the place of a sheet of actions.
- `followEndCell` for `testSmallParts`: the button back to the newest row stands on the nearest cell of a design system's
  grid.

### Changed

- `testLargeParts` holds what a slide to confirm fills: it goes to the knob's far side at every point of the way and
  is the whole track at the end, while it works and once it is done, in both directions. `slideFillInset` is for a
  fill that stands in from the track's edge, and null where nothing is filled; `slideKnobLikeTrack` for a knob with
  the track's own colour in it.

## 2.9.0

### Added

- `named_date_ranges.dart` with `testNamedDateRanges`: the ranges with a name of a date range picker, "Last 7 days",
  stand beside the days or over them, choose both days with one press, are marked, answer the keyboard and fit a phone.
  `offMiddle` is for a calendar whose days stand nearer to one side.
- `key_signs.dart` with `testKeySigns`: whatever shows ⌘ and its like has a font for them in a browser, in the design
  system's own typefaces and in an app's.
- `toast.dart` with `testToast`: a toast is as wide as its words and its action need, on a phone and on a computer, and a
  long one wraps its words at the greatest width.
- `text_actions.dart` with `answerTextActions`, for a package's `flutter_test_config.dart`: a page with a text field is
  let go once its test is over. Flutter kept every one to the end of the file: 4.6 GB for a file of 480 tests, now 0.8.
- `hint.dart` with `testHint`: a hint too long for an empty text field stays inside it, in fields that grow with their
  text too.

### Changed

- `testTooltip` checks more: an icon button's tooltip shows once, for the keyboard's focus too, and a screen reader
  hears the name once. `iconButtonShowsName` for a button that shows its name by itself, and `menu` for a menu on such
  a button, whose tooltip has to go as the menu opens. It needs ui_core 3.18.0.
- `testAvatarGroup` checks that a group is as wide as it asks for, and takes a group built on a `Wrap`.

## 2.8.1

### Fixed

- `DesignListContentCheck` is right with Flutter 3.52 too, where a list builds ahead by a share of its height: it said that
  a dialog or a sheet nearly as high as the screen builds every row. Its lists say themselves how far they build ahead.

## 2.8.0

### Added

- `figures.dart` with `testFigures`: it draws a design system's parts in Arabic and checks that the figures they write
  themselves are in the reader's digits, and that a number field and a one-time code can be typed in them.
- `page_keyboard.dart` with `testPageKeyboard`: a field at the foot of a page, and the page's footer, stand over a
  phone's keyboard, with a tab bar under the page and without, and the field keeps the focus and the text as the
  keyboard comes and goes. `testSheetKeyboard`: a bottom sheet with a long form keeps clear of the status bar, at rest
  and over the keyboard.
- `swipe_back.dart` with `testSwipeBack`: an iPhone's swipe from the screen's start edge takes a page back, the page
  under the finger, on the device and where `RawPlatformScope` says the app stands on one.
- `action_sheet.dart` with `testActionSheet`: an action sheet with more actions than fit ends under a phone's status bar
  and scrolls, and its last row and its Cancel keep clear of the home bar, in text of 100 % and 200 %. `testMenuSheet`
  does the same for a select whose choices come up as a sheet.
- `tooltip.dart` with `testTooltip`: a tooltip shows while a mouse rests on its child, with a message, with a rich
  message and round a button of the same name, and goes when the mouse leaves.

### Changed

- `testLargeParts` checks more of a slide to confirm: its tap targets and mouse cursors (`DesignTapTargetCheck`,
  `DesignCursorCheck`, `DesignDragCursorCheck`), and that a press on its track shows. It needs ui_core 3.17.0.
- `testLargeParts` checks more of a board: the counts over its columns are in the reader's digits in Arabic, and a card
  that scrolls out stays inside the column's round corners.

### Fixed

- `DesignDragCursorCheck` drags a part that moves one way only, such as a slide's knob, that way and along its track. It
  dragged a knob as tall as it is wide up and down.

## 2.7.0

### Added

- `package:ui_core_test/large_parts.dart`: `testLargeParts` runs the parts a design system draws on
  `RawSlideToConfirm`, `RawHoldToConfirm`, `RawMentions`, `RawThumbnail`, `RawBoard` and `RawPartsMeter`, its text
  fields with a suggestion and its table with rows that open, by mouse, finger and keyboard, right to left, in text of
  200 % on a narrow phone and under Reduce Motion. Asks for ui_core 3.16.0.

## 2.6.0

### Added

- `package:ui_core_test/small_parts.dart`: `testSmallParts` runs a design system's small parts for change (those it
  draws on `RawSwap`, `RawAnimatedRows`, `RawCounter`, `RawArrivingText`, `RawFollowEnd`, `RawWorkMark`, `RawCodeBlock`
  and `RawSoundBars`) through what its drawing can take away: six states of work told apart without colour, rows that
  form in their own place, a card, a panel or a list's row that keeps what it holds, its text field's text and focus
  included, as it comes and moves, words in the app's language, text of 200 % on a narrow phone, right to left, nothing
  moving under Reduce Motion, an app's own typeface kept by its name, a part that fills the width it is given, and a
  focus that shows and is brought into view. Asks for the ui_core that has these parts.
- `avatar_group.dart` with `testAvatarGroup`: in a row of overlapping avatars no face covers a letter of its
  neighbour, at several sizes and text sizes and in both directions, and the count at the end reads "+2" in both.
- `status_bar.dart` with `testStatusBar`: over an app's pages the phone's status bar gets signs that read, in light
  and dark, on iOS and Android, whatever mode the phone is in, and a page's own choice wins.

### Fixed

- The check that Tab brings what it reaches into view begins in the page's own scope. In a bare app it could take the
  focus out of the page first and then say that Tab reaches no control.

## 2.5.0

### Added

- `DesignKeyboardCheck`: whether each open overlay (a dialog, a sheet, a popover, a command palette) can be used with
  the on-screen keyboard up. For each text field in it the check gives it the focus, raises a keyboard `height` high,
  and reads whether the line being typed stands whole over it, whether the field keeps the focus, and whether every
  other control shows whole once it is scrolled to: `in a dialog "Rename": a button "Save" shows 0 of its 40 px over
  the keyboard once it is scrolled to`.
- `DesignListContentCheck`: whether a dialog, a sheet, a popover or a side sheet can hold a list, wherever an app gives
  the content. It opens the overlay with a `ListView`, one of a set width, a grouped list, a column with an `Expanded`
  list, one with a `Flexible` list and a shrink-wrapped list, and reads whether each is laid out without an error,
  builds no more rows than a screen holds, and scrolls to its last row, with the on-screen keyboard down and up.
- `DesignPaletteFieldCheck`: whether the field of an open command palette stays where it is while the reader types each
  of `queries` in it, and clears it: `in a popup "Commands": the text field moves 52 px down as "zzzz" is typed`.
- `DesignFocusInViewCheck`: whether Tab, and Shift and Tab, bring the control they go to into view on a page that has
  been scrolled away from the focus, through the design system's own parts too, and leave the page where it is when the
  control was in sight: `Tab to a button "Row 3" leaves it out of view (0 of its 40 px show)`.
- `DesignFontFamilyCheck`: whether an app's own font families reach the text of a screen as the app names them. A
  `TextStyle` made with `package:` keeps that package when another style is laid over it, and puts it before the new
  style's family and fallbacks, so under a design system whose text styles are made so an app's `Inter` becomes
  `packages/my_design/Inter` and the text is drawn in another font: `the text "Oat loaf" is set in
  packages/my_design/Inter, not in Inter`. `families` names the ones the screen's own styles give; one that no text is
  set in is a problem too.
- `DesignFillWidthCheck`: whether a part without a width fills the width it is given: a placeholder for text still
  loading, a progress bar, a slider, a text field, a divider. It lays the part out in a `Column` from its start, in one
  that stretches it, in a `ListView`, in an `Expanded` and, for a part with a width `ofItsOwn`, in a `Row`, and reads
  how wide it stands and whether it draws anything: `in a Column from its start: 0 wide where there is room for 360`. Of
  several `lines` of text the last is to be 60% as wide.

### Changed

- `DesignContrastCheck.sweep` and `DesignToneCheck` say "light mode" and "dark mode" in their reports, not "day" and
  "night".

## 2.4.0

### Added

- `DesignPageDotsCheck`: each dot of a row of page dots (a carousel's, a paged view's) against the background it is
  drawn on, failing under 3:1, the contrast WCAG 2 holds the graphics a control needs to (1.4.11): a dot that isn't the
  current page shows no mark of its state, so only its own drawing tells a page is there. `dots` names the design
  system's page dots widget; each row's background is the commonest colour in its box, each dot a run of pixels apart
  from it, read as the colour that stands out most over at least a line a pixel wide and four long: `page dot 3 of 5:
  #c8c8c8 on #ffffff reads 1.66:1`.

## 2.3.0

### Added

- `DesignContrastLevels.controls`: `DesignContrastCheck` reads each checkbox, radio and switch at rest (unchecked, not
  chosen, at off, and enabled) against the background round it, the contrast WCAG 2 holds to 3:1 (1.4.11):
  `a checkbox "Remember me" at rest: #767676 on #ffffff reads 4.54:1`. A control at rest shows no mark of its state,
  so only its own drawing tells it is there, and the check read only text and icons: a checkbox drawn in its card's
  own colour passed it. Each reading is an advisory, and a problem under `controls`; one that draws nothing reads 1:1.
  It is read as the colour of its drawing that stands out most from the background (over at least a line a pixel wide
  and four long, outside its words), at three times its size at least, so a thin line covers whole pixels. Left out: a
  control that wears its words or its icon at its middle (a segment, a chip, a toggle button), which they tell; one
  whose own focus can't be taken (a disabled `RawRadio`); and one over a background of many colours.

## 2.2.2

### Fixed

- `DesignClipCheck` (and `DesignOverlayCheck`, which reads with it) no longer counts a line's letter spacing past
  its last glyph as text. A glyph's letter spacing follows it on its right, and a left-to-right paragraph sets its
  line half its spacing to the right, so every letter-spaced line was reported cut by half its spacing (a `Text`
  with `letterSpacing: 2.2`, "cut at their right by 1.1 px") where nothing is drawn. A clip that cuts into the last
  glyph itself is still named, by how far it cuts into the glyph.

## 2.2.1

### Fixed

- `DesignControlNodesCheck` reads each control where a pointer reaches it, not at its centre. A sheet's barrier,
  its centre under the sheet's panel, was read through a control on the panel and reported as one node with it.

## 2.2.0

A pre-release of 2.2.0, so design systems can move to its names first. A design that passed 2.1 passes it, but
for the tap target fix below.

### Added

- **`tester.runDesignCheck(check)` and `hasNoDesignProblems`**: a test runs a check on its tester and expects a report
  with no problems; a mismatch lists them. `at:` checks one part of the screen. The 19 checks whose only input is the
  screen are `DesignCheck`s; the radio group, field nodes, navigation and tone checks keep their `check` calls.
- `DesignReport.isClean`.
- `DesignCheckError` is a `TestFailure`, so a failed `verify()` reads as a failed expectation.
- `faces` on `DesignLabelCheck`, `DesignFaceInsetCheck`, `DesignOverlayCheck` and `DesignClipCheck`: the widget
  types that draw a face their pixels may not show (glass, a face drawn by its shadows). They replace ui_core's
  `RawKeylineFace` marker, which ui_core 3.1 deprecates; the checks read the marker until ui_core 4.0.

### Deprecated

Each has its new name beside it until 3.0.0, and `dart fix --apply` makes the change
(`test_fixes/check_names.dart`).

- `look` is `label` on every check, `DesignReport` and `DesignCheckError`: it names what a check reads (a design
  system, a screen, a part) and may be left out. A report with no label heads its lines "2 problem(s)".
- `DesignReport.isAligned` is `isClean`, and `DesignPalette.briefs` is `DesignPalette.common`.

### Fixed

- `DesignTapTargetCheck` reads the `RawTapTargetScope` round each control. Run from a screen's root, it held the
  controls under a scope declared lower down (in `MaterialApp.builder`, or a design system's app) to
  `RawTapTargets.fallback`'s 40 × 40, and passed controls it should have named.
- `DesignTapTargetCheck` measures a control whose node is a container's (a list item's index, a merge round a tile) by
  the box that declares its tap: it named a stock Material `TextField` padded in a `ListView`, whose node is the
  list item's.

### Changed

- The README opens with a Material screen; the example is a settings screen and its tests.
- Older entries in this file are shorter.

## 2.1.1

- Takes ui_core 3.0 as well as 2.x (`ui_core: ">=2.0.0 <4.0.0"`): the checks read nothing ui_core 3.0 moved out.

## 2.1.0

- **`DesignDragCursorCheck`**: each part a mouse drags says so and holds it for the whole drag, as `RawRangeSlider` and
  `RawReorderableList` do. A slider's track shows the click cursor and its thumb grabs; a handle, a wheel or a knob
  grabs (a divider or a colour area may show its own cursor); a drag from a thumb, a track or a handle shows grabbing
  (or that cursor) after every move and every frame until the drop, so a cursor that flickers as a quick hand passes
  the thumb fails; an off slider shows the arrow. It drags with a mouse of its own:
  `await check(screen, sendEventToBinding: tester.sendEventToBinding, pump: tester.pump)`.

## 2.0.0

ui_core_test 2.0 takes ui_core 2.0.0. Its checks test what is wrong in any design, and a look runs them on its own
defaults and presets; none is a limit on an app, and nothing in ui_core reads them. Contrast is measured, failing only
under the levels a test passes, and any check runs over named variants of a screen.

### Moving from 1.x

Each break, and what to write instead. `dart fix --apply` makes the ones marked "dart fix" (`lib/fix_data.yaml`;
`test_fixes/` holds each, before and after).

- **`DesignAlignmentReport` is `DesignReport`, `DesignAlignmentError` is `DesignCheckError` and
  `DesignAlignmentTheme` is `DesignThemeWrap`**: most checks report more than alignment. `DesignCheckError`'s
  message heads its lines with the look's name alone ("Mine: 2 problem(s)"). dart fix.
- **`DesignContrastCheck` holds no levels of its own.** `wordsFloor`, `iconsFloor`, `hintFloor`, `wordsBar`,
  `largeWordsBar` and `iconsBar` are removed (dart fix drops them). It measures: `advisories` lists every word and
  icon it reads, with its colours and ratio, and `verify` fails only under the levels a test passes as
  `failUnder: DesignContrastLevels(...)` (none by default), and on words drawn in the test's own font, whose ratio
  can't be read. A test that held a screen to 1.x's faults passes them:
  `failUnder: DesignContrastLevels(words: 2.6, largeWords: 2.6, icons: 1.9, hints: 1.7)`. Its lines no longer compare
  with Material's or Cupertino's colours.
- **`contrastFloorGuideline` is removed.** Flutter's `textContrastGuideline` holds text to WCAG's level as a
  guideline, or a test runs `DesignContrastCheck` with its own levels. dart fix can't remove a use of it.

### Added

- **`DesignSweep`**: any check over named variants of a screen (a look's style presets, palettes, densities, text
  scale 2, right to left). `show` puts the screen in each variant; `run(check)` returns one report, each line headed
  with its variant's name.
- **`DesignContrastLevels`** (words, large words, icons, hints): the levels a test passes to
  `DesignContrastCheck.failUnder`. Large words left unset are held to the words' level, a hint to the level of words
  its size, and icons to none.

## 1.0.1

- README: names every check that is not a guideline (ten of them), and leaves the release history to this file.

## 1.0.0

- **Needs ui_core 1.0.0.** The first stable release: from here a check that fails a design it passed before
  waits for 2.0.0 (the README's "Versions and what counts as breaking").
- **Added `loadFontManifest`**, which loads every font family in the package's FontManifest.json, for the checks that
  read pixels: `setUpAll(loadFontManifest)`.
- `DesignCursorCheck` names the region it read, not the field round it: a field's label, whose tap focuses the field,
  is "the label of the field "Due" (a tap on it focuses the field)", and another tap region in a field is "a tap region
  "…" in the field "…"". Only the words change.
- `DesignFieldWordsCheck` reads the words drawn anywhere under a `RawInputDecorator` as that field's. A date field's help
  and error, read with the field, were named as standing apart from the nearest text field, since a date field's
  control is no text field; words that do stand apart are named with the field they are drawn in.
- `DesignContrastCheck` skips words an overlay drawn after them covers (an open popover or menu over the page): they were
  read against the overlay's colours, and failed.
- `DesignRadioGroupCheck` says when `before` is a focus node no `Focus` holds: it failed with "a second Tab stays in
  the group", which sent the reader to the group. Its documentation shows how to find the previous control's node.
- README: what each check is made with and run with, the font loader, and samples that show their imports.

## 0.7.0

- **Breaking:** needs ui_core 0.9.0.
- **Breaking:** `DesignDocsCheck`, `DesignReadmeCheck` and `DesignExampleDepsCheck` are no longer in ui_core_test. They
  held a package to the release rules of the repository ui_core_test comes from (its docs' words, its README's install
  line and code, an example that resolves from pub.dev alone), not what is wrong in any design, so they moved to that
  repository's own tooling. `DesignToneCheck` and `DesignToneSet` stay. A test that ran one of the three can copy it
  from 0.6.3 (`lib/src/checks/package_check.dart`, under this package's BSD licence) into its own test support.
- The README now states what counts as breaking for a checks package. A check that fails a design it passed before
  is a breaking change: from 0.7.0 on, a new or stricter rule lands behind an opt-in that is off by default (or as an
  advisory, which `verify` does not fail) and becomes the default only in a major (before 1.0.0, a minor). A check that
  stops failing a design it failed wrongly is a patch.
- The docs' examples name no particular design (`look: 'Mine'`), and every reference in the docs resolves
  (`comment_references` is on).

## 0.6.3

- `DesignFaceInsetCheck` reads a round painted face to its box's edge where its rim blends into the page: initials well
  inside a ball lit only a little off its page were named as close to its top.

## 0.6.2

- `DesignFaceInsetCheck` skips a face read from its pixels that a scroll cuts (an avatar half past a list's foot), and
  reads it once it comes into view; its initials were named as close to an edge that is only the cut.

## 0.6.1

- `DesignControlNodesCheck` reads a control inside another's press, such as a share button inside a row's `RawButton`,
  and names the two as one node. A row with `RawButton(mergeSemantics: false)` (ui_core 0.8.1) passes.

## 0.6.0

- **Breaking:** needs ui_core 0.8.0.
- New checks: `DesignControlNodesCheck` (also `controlNodesGuideline`), `DesignNavigationCheck`, `DesignToneCheck`, and
  `DesignDocsCheck`, `DesignReadmeCheck` and `DesignExampleDepsCheck` (moved out in 0.7.0).
- `DesignFieldSemanticsCheck` names a field's one control, named as the field, beside the label's own words as reading
  the label twice.

## 0.5.3

- `DesignFaceInsetCheck` reads a face its own painter draws only a little off its page to the edges of its box, not to
  the stronger ink on it, and reads only a face the screen shows whole.
- A decoration of a design system's own that draws nothing (a clear press or focus surface) is no control's face.

## 0.5.2

- `DesignFaceInsetCheck` reads a painted face to its rim: a rim shaded toward the page was read short, so a label well
  inside the face was named as close to its edge.

## 0.5.1

- `DesignContrastCheck` reads the words and icons a screen draws on what is drawn under them: faults under what Material
  and Cupertino draw (words 2.6:1, icons 1.9:1, hints 1.7:1), and WCAG 2's levels as advisories.
- `DesignContrastCheck.sweep` reads a screen in five common palettes, by day and by night, and `contrastFloorGuideline`
  offers the faults as a guideline. 2.0.0 replaced the fixed levels with `failUnder`.

## 0.5.0

- **Breaking:** needs ui_core 0.7.0, and `DesignTapTargetCheck`'s touch floor where no `RawTapTargetScope` declares one
  is 40 by 40 (was 44).
- `DesignFaceInsetCheck`: a filled or outlined face keeps its label's ink at least 4 px inside its edges, the least
  Material's buttons, chips and segments keep.
- `DesignLabelCheck` names a one-line label drawn at the top of a box taller than its line, and
  `DesignDialogActionsCheck` reads the dialog's own actions over a page that says the same words.

## 0.4.0

- **Breaking:** needs ui_core 0.6.0. The messages and docs name ui_core 0.6.0's `Raw…` types; the checks keep their
  names.

## 0.3.0

- **Breaking:** needs ui_core 0.5.0.
- New checks: `DesignOverlayCheck` (an open overlay shows whole), `DesignOverflowCheck` (no row or column holds more
  than it has room for), `DesignDialogActionsCheck` and `DesignFieldWordsCheck`; `overlayGuideline` and
  `overflowGuideline` in `guidelines.dart`.
- False faults fixed: `DesignClipCheck` read the space a wrapped line broke at as cut, `DesignRadioGroupCheck` read a
  sheet's group as the page's, and `DesignListSideCheck` held every popover to 200 px below, not its own placement.

## 0.2.1

- New checks: `DesignTooltipNodeCheck` (a tooltip is on its control's node), `DesignListSideCheck` (an open list opens
  below its field while the room below holds it) and `DesignFieldNodesCheck` (a text field keeps its nodes as it is
  typed in); `tooltipNodeGuideline` and `listSideGuideline` in `guidelines.dart`.

## 0.2.0

- **Breaking:** needs ui_core 0.4.0. `DesignRadioGroupCheck` checks any group of radios,
  Flutter's `RadioGroup` with `RawRadio` and ui_core's `RadioGroupKeyboardFix` among them.
- **Breaking:** the layout review leaves this package, which keeps the checks of what is wrong in any design. The
  alignment matrix and its sheet (`DesignAlignmentMatrix`, `DesignAlignmentRow`, `DesignAlignmentEntry`,
  `DesignAlignmentBuilder`, `DesignInlineControl`, `DesignAlignmentSheet`), `DesignTextEntryCheck` and
  `DesignTextEntryBuilder`, `DesignKeylineCheck` and `DesignKeylineSheet`, `DesignRowCheck`, `DesignWidthCheck`,
  `DesignWidthLimit` and `DesignWidthKind`, `DesignSpacingCheck` and `DesignFieldPartsCheck` hold a look's own grid and
  taste; they are no longer published. A test that used one keeps it from the design systems repository.
- `DesignTextFieldNameCheck`: each text field on a screen says a name (a label, a hint or a tooltip) on its own node,
  so a screen reader does not read it as "text field" alone. It reads the semantics tree.
- `package:ui_core_test/guidelines.dart` offers the behaviour checks as Flutter accessibility guidelines, beside
  `androidTapTargetGuideline`: `await expectLater(tester, meetsGuideline(checkableRoleGuideline))`, with
  `fieldSemanticsGuideline`, `textFieldNameGuideline`, `tapTargetReachGuideline`, `cursorGuideline` and
  `labelPlacementGuideline`. The package now depends on flutter_test for them; its main library imports none of it.
- Each check's documentation says whether it reads layout boxes and the semantics tree, or the drawn pixels.

## 0.1.4

- `DesignRowCheck` reads the edge of a raised face that matches its background from its cast light and shadow.
- The package metadata links to the design systems documentation.

## 0.1.3

- `DesignRowCheck` gives an edge's offset "as laid out" from the faces' boxes, not their painted ink, and beside a
  bevelled face, whose painted edge it cannot read, holds the row as laid out only.
- `DesignFieldSemanticsCheck` reads a date or time field's segment, a node that steps and takes a tap, as one control:
  a typed date inside a `DesignField` no longer fails.
- `DesignFieldSemanticsCheck` takes a button's own name (a search field's Search) as the button's, not as a reading of
  the field's label. A node that merges several controls is still read line by line.
- `DesignRadioGroupCheck`: a group of radios is one tab stop that lands on the chosen radio, and its arrow keys move
  to the next radio that can be chosen, round the group, and choose it (Left and Right swapped right to left), as
  Flutter's `RadioGroup` does.
- `DesignCheckableCheck`: each checkbox, radio and switch on a screen says what it is: a node that says it is checked
  or toggled does not also say it is a button, and a radio says whether it is checked.

## 0.1.2

- `DesignFieldPartsCheck` holds a field's own parts: each segment of a date or time field keeps its text at least
  4 px from its frame on both sides, and a date field's segments or frame match the height of the button that opens
  its picker, as a stepper's buttons match its field's, within 1 px.
- `DesignFieldSemanticsCheck` holds each control inside a `DesignField` to a node of its own: two controls that a
  tap through the semantics tree reaches as one node fail, as do a stepper's button under a node that takes the tap in
  its place and a field label read more than once.
- List width checks now accept an equally wide field and menu when their painted edges fall between pixels.
- List width checks measure a menu by its painted surface when it draws a frame inside a fill that barely differs
  from the page, instead of by the frame.

## 0.1.1

- Selected-tab fills are measured against the visible tab face, including when a larger touch target surrounds it.
- List width checks follow transparent repaint layers to the page behind the field and its options.
- Row checks measure outlined and bevelled controls against their background and distinguish controls in separate windows.
- Rows on the same surface reuse the captured image and background measurements.

## 0.1.0

The checks a design system's tests run, moved out of ui_core 0.2.1's `package:ui_core/alignment.dart` into a package
of their own, which a design system takes as a dev dependency. Supports ui_core ^0.3.0.

### Moving from ui_core 0.2

- Add `ui_core_test: ^0.1.0` to `dev_dependencies` (and to a gallery example's `dependencies` when a page of it shows
  `DesignKeylineSheet` or `DesignAlignmentSheet`).
- Change `import 'package:ui_core/alignment.dart';` to `import 'package:ui_core_test/ui_core_test.dart';`. Every name
  is as it was: `DesignAlignmentMatrix`, `DesignAlignmentRow`, `DesignAlignmentEntry`, `DesignAlignmentBuilder`,
  `DesignAlignmentTheme`, `DesignInlineControl`, `DesignAlignmentSheet`, `DesignTextEntryCheck`,
  `DesignTextEntryBuilder`, `DesignKeylineCheck`, `DesignKeylineSheet`, `DesignLabelCheck`, `DesignRowCheck`,
  `DesignWidthCheck`, `DesignWidthLimit`, `DesignWidthKind`, `DesignWordBreakCheck`, `DesignClipCheck`,
  `DesignTapTargetCheck`, `DesignCursorCheck`, `DesignShadowClipCheck`, `DesignSpacingCheck`,
  `DesignAlignmentReport` and `DesignAlignmentError`.
- `package:ui_core/alignment.dart` also passed on `DesignSpacing`, `DesignSpacingScope`, `DesignInput`,
  `DesignTapTargets` and `DesignTapTargetScope`; this package does not. They are ui_core's, in
  `package:ui_core/ui_core.dart`, which a look's barrel passes on.

### Fixed since ui_core 0.2.1's checks

- `DesignRowCheck` leaves out a control another surface covers, wholly or in part: a window in front of it, a later
  layer of a `Stack` or an `Overlay`. Where a pointer at its middle, or at the middle of an edge, reaches something
  painted after it that fills there, what is drawn is that surface, not the control's outline. A row left with one
  control is not held. What takes the pointer in front and paints nothing (a barrier with no colour) is no cover.
- `DesignWidthCheck.checkList` reads a list's edges against the page under it. A list drawn in a repaint boundary of
  its own size (a `DesignAnchoredOverlay`'s surface) holds nothing of the page round it in its own pixels, so the
  check took the list's own colour for its ground and a frame line inside the list for its edge (a light list read
  5 px narrower than its field, 2.5 px in on each side).
- `DesignRowCheck` reads a face a look paints itself to every pixel a person tells from the ground, as its outline
  is read (`contrastFloor`). A raised face by night (Retro Platinum: a pale top and left rim, a black bottom and right
  one, on a dialog of #2e2f36) has bottom and right bands within 64 a channel of the dialog, so read by colour it
  stopped 1.3 px short there: its bottom read above its neighbour's, its capitals below the row's line.
- `DesignRowCheck` reads a row drawn in a layer of its own, clear where it stands (a section in a repaint boundary
  over the page), in the layer round it, where what lies under it is drawn too. Read against the clear pixels, taken
  as black, the same black edges were no edge (Retro Platinum's Buttons page by night).
- `DesignWidthCheck.checkList` reads a field drawn in a repaint boundary its own size (a padded `ListView`'s child)
  against the page round it. In its own image nothing of the page is round it, so a field whose rule is its edge had
  that rule read as ground: the field 2 px in on each side as drawn, and its list "2 px out past" it.
- `DesignWidthCheck` leaves out a modal barrier. A dialog's or a sheet's barrier that a tap dismisses is named for a
  screen reader ('Dismiss') and takes taps, so in an app drawn in a repaint boundary it was read as a button as wide as
  the barrier, with no content to need it.
- Every check runs from a navigator (or anything round an `Overlay`) with pages under the top one. A page under an
  opaque route is offstage: never laid out when it was built there, so `DesignCursorCheck` and the others asserted
  "RenderBox was not laid out" on its first transform. The checks read only what is painted: a box never laid out is
  passed by with what it holds, and an overlay's offstage entries too.
- `DesignLabelCheck` reads a label's capitals from the ground under its words, the row of its box nearest the face's
  colour. A chip lit a little on one side of its words (Frosted's chosen filter chip, a sheen 10 a channel lighter
  than its face) stood out by more than a sixteenth of its words' ink in every row, so the capitals read from the
  top of the line box: 30.1 device px high where `DesignCapCenter` gave 25.2, by where the chip stood.
