# Tests for a design system

These libraries hold ready tests for widgets that every design system draws itself. Call one from a test's `main` with
your app and your widgets; its documentation says what it takes. Most run with text at 100 % and at 200 %, and at the
sizes for a finger and for a mouse.

| Library | Call | What it tests |
|---|---|---|
| `small_parts.dart` | `testSmallParts` | Swaps, animated rows, counters, arriving text, work marks, code blocks and sound bars: the six states of a mark differ without colour, texts are in the app's language, and nothing moves with Reduce Motion. |
| `large_parts.dart` | `testLargeParts` | Confirming by a slide or a hold, mentions, the image viewer, the board, suggested text, a table's rows that open and a meter with several colours. Where nothing fills behind the knob of a slide, set `slideFillInset: null`. |
| `data_grid.dart` | `testDataGrid` | In a data grid people see rows on their way and can load them again, change cells, select rows with check boxes, choose columns and open groups and trees, with a finger, a mouse, the keyboard and a screen reader, and no sum is cut off. |
| `avatar_group.dart` | `testAvatarGroup` | No avatar covers a letter of its neighbour. |
| `status_bar.dart` | `testStatusBar`, `testStatusBarTap` | The phone's status bar can be read over the page in light and dark mode, and a tap on an iPhone's takes the page to its top. |
| `reading_order.dart` | `testBarReadFirst` | A screen reader reads the title and the buttons of an app bar before the page, on a phone, a tablet and a computer. |
| `page_keyboard.dart` | `testPageKeyboard`, `testSheetKeyboard` | A field at the bottom of a page or a sheet, and the page's footer, stay above the on-screen keyboard. Tab goes through a long page before it goes to the footer. |
| `contents.dart` | `testContents` | The list of a page's headings stands beside a wide page and opens from a button above a narrow one, with the page's edges. It marks what is read and goes there by mouse, finger and keys, a screen reader hears links, and large text has room. |
| `phone_money_fields.dart` | `testPhoneAndMoneyFields` | In a phone field a country is found by its name and the focus goes back to the number, and in a money field another currency is chosen, by mouse, finger and keys. Both are as high as a text field, a screen reader hears names and not codes, and the sign stands where the language has it. |
| `sheet.dart` | `testSheetPlace`, `testActionSheetPlace`, `testBesideSheet`, `testSheetOverBar` | A sheet comes from the bottom of a narrow window and opens in the middle of a wide one. Escape and a press beside it close it, also at the bottom of a wide window, and a field in it keeps its text as the width changes. On a phone it covers the navigation bar. |
| `swipe_back.dart` | `testSwipeBack` | An iPhone's swipe from the edge takes a page back, and a page that may not be left stays. |
| `page_time.dart` | `testPageTime` | With Reduce Motion a page comes and goes within 100 ms. |
| `action_sheet.dart` | `testActionSheet`, `testMenuSheet` | A sheet with more actions than fit scrolls, below the status bar and above the home indicator. |
| `tooltip.dart` | `testTooltip` | A tooltip shows while the mouse is on its child or on itself, goes on Escape, and leaves a button under it its click and its own tooltip. |
| `select_beside_combobox.dart` | `testSelectBesideCombobox` | A combobox and a tag input mark their rows as the select does, and a menu marks one row at most. |
| `select_keys.dart` | `testSelectKeys` | The arrow keys start at a select's value, and a letter goes to the option that starts with it, however its list was opened. On the closed select the arrow keys and a letter open the list, and Alt with Up takes the option and closes it. |
| `enter_in_field.dart` | `testEnterKeepsField` | A combobox and a tag input keep the focus and the keyboard after Enter. |
| `click_focus.dart` | `testClickHidesFocus` | Tab shows the focus on radio buttons, segments and other controls, and a click leaves nothing of it. |
| `escape.dart` | `testEscapeCloses` | Escape closes a menu, a select, a popover and a date field, whether a finger, a mouse or a key opened it, and the button that opened it has the focus. |
| `escape.dart` | `testEscapeClearsSearch` | Escape clears a search field, which keeps the focus, and with nothing to clear it closes the dialog round the field. |
| `escape.dart` | `testFieldOpensAgain` | A press on a combobox or a tag input opens its list again after Escape, with a finger and with a mouse. |
| `open_closed.dart` | `testOpenAndClosed` | A button that opens a select, a date field or another list says that it is closed, that it is open, and that it is closed again after Escape. |
| `open_closed.dart` | `testFieldOpenAndClosed` | The text field of a combobox or a tag input says the same of its list. |
| `menu_roles.dart` | `testMenuRoles` | In a browser a screen reader finds a menu and its items, not a row of buttons. The test runs without a browser. |
| `opens_heard.dart` | `testOpensHeard` | A screen reader hears the name of a dialog, a sheet or a popover as it opens, and on a computer the focus goes into it. |
| `arrows_heard.dart` | `testArrowsHeard` | A screen reader hears the row that the arrow keys go to in a menu, a select, a combobox and a command palette, and the one that Enter takes while one types. |
| `error_heard.dart` | `testErrorHeard` | A screen reader hears the error of a field as it comes and as it changes, and stays in the field meanwhile. |
| `values_heard.dart` | `testValuesHeard` | On a Mac a screen reader hears the value of what is no control, such as the "70%" of a ring, and that a check box is mixed. |
| `reader_tree.dart` | `ReaderTreeBinding` | On a Mac a screen reader still finds the page after a menu, a select or a popover has closed. It stands over any test of yours that opens and closes something, as its binding. |
| `menu_tab.dart` | `testTabLeavesMenu` | Tab closes an open menu or select and goes on to the control after its button, and Shift+Tab goes back to the button. |
| `page_keys.dart` | `testPageKeys` | Page Up, Page Down, Home and End scroll a page, also with a button focused, and on iOS the arrow keys. Space presses the button, and nothing scrolls under a dialog. |
| `typed_letters.dart` | `testTypedLetters`, `testTreeLetters` | A letter typed in a menu goes to the item that starts with it, and one typed in a tree to the row. |
| `list_keys.dart` | `testListKeys` | In a list or sidebar with a selection a click gives it the keyboard, Up and Down select, a letter goes to a row, and Tab leaves it. |
| `held_keys.dart` | `testHeldKeys` | A button, a checkbox, a switch or a row acts once however long Space or Enter is held. A stepper, a number field, a slider and a button that repeats on purpose go on. |
| `slider_keys.dart` | `testSliderKeys` | A slider takes the arrow keys, Page Up, Page Down, Home and End. |
| `slider_keys.dart` | `testSliderEscape` | Escape takes back the drag of a slider: its value is again what it was, `onChangeEnd` hears it once, and the pointer moves nothing more. |
| `progress_bar.dart` | `testProgressBars` | A screen reader hears a progress bar's name and how far the work is, and in a browser it is a progress bar there too. A button with a bar in it stays a button. |
| `row_actions.dart` | `testRowMoves`, `testSwipeActions` | A screen reader can move a row and take its swipe actions, and hears the row's name with them. Escape puts back a row that a finger holds. |
| `month_swipe.dart` | `testMonthSwipe` | A finger's throw turns the month of a calendar, right to left the other way, and a mouse turns nothing. |
| `switch_drag.dart` | `testSwitchDrag`, `testSwitchRowDrag` | A finger and a mouse push the thumb of a switch past the middle or with a throw, right to left the other way, and a tap still turns it; also in a row with a switch at its end. |
| `toolbar_keys.dart` | `testToolbarKeys` | The keyboard reaches every control in a toolbar, also beside a text field or a slider. |
| `closing.dart` | `testClosing` | A menu, a popover or a dialog that opens with a movement closes with one too, and doesn't stand still before it goes. |
| `tag_input.dart` | `testTagInput` | In a tag input a finger and a mouse hit the button that removes a tag and don't remove the tag beside it, and a screen reader says which tag it removes. For a screen reader the text is no higher under several lines of tags. |
| `loops_rest.dart` | `testLoopsRest` | A spinner, a skeleton and what else moves without an end rest while they are scrolled away, in a tab that doesn't show or on a page under another. |
| `field_line.dart` | `testFieldLine` | A line of text is in the middle of its field, and a button beside it has the same middle. |
| `field_height.dart` | `testFieldHeight` | Text field, search field, select, tag input and date field have the same height, for a screen reader too. |
| `whole_numbers.dart` | `testWholeNumbers` | A number field shows its whole number, however narrow it is. |
| `even_gaps.dart` | `testCrumbGaps`, `testTypedGaps` | The arrows of a breadcrumb, the colon of a time and the strokes of a date are in the middle of their gaps. |
| `message_in_view.dart` | `testMessageInView` | A message field stays in view with its send button as it grows. |
| `states_read.dart` | `testStatesRead` | Rows, selects, menus and tabs can be read in every state, in light, dark and high contrast. |
| `panel_theme.dart` | `testPanelTheme` | An open dialog, sheet or menu follows the app from light to dark. |
| `round_ends.dart` | `testRoundEnds` | No control is rounder than the corner scale's `fullMaxRadius`. |
| `toast.dart` | `testToast` | A toast is as wide as its text and its action, and long text wraps. Without an action it has as much room after its text as before it. |
| `hint.dart` | `testHint` | A hint that is too long stays inside its field. |
| `no_english_left.dart` | `testNoEnglishLeft`, `testTextsTranslated`, `testOneTextChanged` | In another language no text from your own code is left in English, shown or read out, also in what a button opens. Every text of your `…Localizations` has a translation. An app can change one of them and keeps all others in the user's language. |
| `text_leading.dart` | `testLeading` | All texts share the height of their line in one way, an app's own too, or the same words stand now higher and now lower. A text field is as high without a hint as with one. |
| `figures.dart` | `testFigures` | Numbers are in the reader's digits, and a number field takes them. |
| `key_signs.dart` | `testKeySigns` | The signs of a keyboard, such as ⌘ and ⇧, have a typeface in a browser, also in an app with a typeface of its own. |
| `named_date_ranges.dart` | `testNamedDateRanges` | The ranges with a name in a date range picker, such as "Last 7 days": one press chooses both days, and the chosen one is marked. |

Import each by its name, as in `package:ui_core_test/sheet.dart`.

## Tools

- `readDrawnHole` in `drawn.dart` gives the outline that a shadow, a glow or a focus ring is drawn round, to test that
  it follows a control's corners.
- `shaderScreens` in `shader_pixels.dart` says how many times over a window's pixels go through your own fragment
  shaders when a page is painted once.
- `answerTextActions()` in `text_actions.dart`, called in `test/flutter_test_config.dart`, lets a page with a text field
  go once its test is over. Without it Flutter keeps all of them to the end of the file, which can take gigabytes.
