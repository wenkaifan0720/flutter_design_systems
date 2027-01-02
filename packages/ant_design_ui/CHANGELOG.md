## 1.9.0

### Added

- `AntPhoneField` takes a phone number of any country, written as people there write it. The country is a select joined to the field, as in Ant
  Design's form for a registration. It opens all countries with a search field, and on a phone they are in a popup. `countries` are those to choose
  from, if not all, and `topCountries` come first.
- `AntMoneyField` takes an amount with the sign of its currency, where the language has it. With several `currencies` the sign is a select.
- `AntPhoneFormField` and `AntMoneyFormField` are both in a Flutter `Form`. All four need ui_core 3.30.0.
- **`AntSchedule` shows events by days and hours**: a day, a week, a month and a year drawn as Ant Design's Calendar, an agenda, or people
  beside each other. The events are of any type of your app. Two selects go to a year and a month, and joined buttons have the views. On a
  phone three days stand in place of the week, a month has dots with the events of a day below, and the title opens wheels. With
  `onCreate` people draw a new event over free time, and with `onMove` they drag one to another time or make it longer.
  `AntScheduleEvent` draws one in a `hue`, a `status` or a colour of your own, with a dashed border while it isn't certain.

### Fixed

- A data grid without rows opens no menu to copy nothing.
- A data grid whose server finds nothing says "No results". It said "No data".
- A page in an `AntLayout` keeps what is typed in it when its window goes from a phone's width to a wider one or back,
  as when a tablet is turned. It began anew.
- The button of an `AntAlert` goes below its title where there is too little room for both, as with large text on a phone. It
  squeezed the title to a letter in a line.

## 1.8.0

### Added

- `AntDevice` says which components an app has: `desktop`, `tablet` or `mobile`. Set `device` on `AntApp`, on an
  `AntHost` or in `AntThemeData`. `AntDevice.adaptive(context)` asks the device, so that a narrow window on a computer
  keeps the computer's components and a phone held sideways the phone's. Without it nothing changes: under 600 wide they
  are the phone's.
- **`AntDataGrid` is a table of thousands of rows**, with cells that people select, copy and change, check boxes, groups with totals, trees, pinned
  columns with Ant Design's shadow and rows that a server loads. `size` and `bordered` are as in Ant Design's Table.
- `AntDevice.tablet` has Ant Design's components in its large size, for a finger: controls 40 high, and words of 16 in
  fields and buttons. On a computer that is used with a finger, such as a till, `tablet` and `mobile` give a mouse the
  same room to press.
- `AntAnchor` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a phone a button above the page
  opens the list.
- `AntDatePicker`, `AntDateRangePicker` and `AntCalendar` take whole weeks, months, quarters or years with `unit`, such as
  the month of an invoice or the week of a timesheet. On a phone a month, a quarter or a year is chosen on wheels.
  `firstWeekday` sets the first day of the week, and `showWeekNumbers` shows the number of each week.
- `AntTimeRangePicker` takes a start and an end, such as opening hours, also over midnight. People type the times or choose
  them in columns, where OK goes from the start to the end.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.
- **`AntFilterEditor` lets people put conditions together**, such as "Due date: before Friday" or "Hours: more than 2", to
  see only the rows they ask for. Each condition is a label as in the LightFilter of ProComponents, which opens in a
  popover, or in a sheet on a phone. `AntFilterEditor.panel` shows them open below each other, with groups of which all
  or any count. Your app gets a `RawFilterGroup`, tests its rows with it or reads it for a query. It needs ui_core 3.29.0.

### Changed

- `AntFormFactor`, `formFactor` and `AntThemeData.at` are deprecated for `AntDevice` and `device`. They go in 2.0.
- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- An `AntLayout` with the phone's components in a window 600 wide or more shows its `sider` and its `header` if it has
  no `navBar` and no `tabBar`. It showed neither.
- On a Mac, VoiceOver reads the value of `AntSteps` after the name, such as "Payment, done". It read the name alone.

## 1.7.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- An `AntTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A submenu of an `AntDropdown` has its own width in a narrow window too, and lies over its menu where there is no room
  beside it. It was squeezed into what was left there. It needs ui_core 3.28.0.
- On a phone held sideways an `AntSider` keeps its places clear of the notch, which lay over them, and grows by as
  much. The page beside it no longer leaves room for the notch a second time.
- On a phone, OK closes the wheels of an `AntDatePicker` and an `AntTimePicker`. They stayed open, though the value was
  taken.

## 1.6.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `ant-design-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The first toast makes room for the second with a movement. It jumped.
- With `dialogFrom: null`, a press beside the sheet of `showAntActionSheet` in a wide window closes it. It did nothing,
  and a drag there moved the sheet. It needs ui_core 3.26.0.

## 1.5.0

### Changed

- A letter in the open menu of an `AntDropdown` or an `AntMenu` goes to the next item that begins with it, as in the
  list of an `AntSelect`.

### Fixed

- A button, a switch, a row of a list and everything else that changes its colour goes straight from the one to the
  other. Between a transparent grey and a colour it turned dark grey for a moment. The icon of a button changes with its
  text; it had the new colour at once, and white on white it couldn't be seen.
- Enter in an `AntAutoComplete` or an `AntMultiSelect` chooses an option and leaves the focus in the field, so that you
  can type the next one. The field lost the focus and the keyboard.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 1.4.0

### Added

- A finger or a mouse can push the knob of an `AntSwitch` to the other side. Letting go past the middle turns it, and so
  does a quick push. A tap turns it as before.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- On a closed `AntSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts with
  it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag an `AntSlider` or `AntRangeSlider` puts it back where the drag began. It needs ui_core 3.24.0.
- An `AntMenu` in an `AntSider` is collapsed when the sider is. Give `collapsed` only to a menu that differs from its
  sider.
- The arrow keys, Home and End move between the tabs of an `AntTabBar` without opening one, Enter opens the one with the
  focus, and a screen reader hears its position, as in an `AntLayout` with `branches`. The arrow keys opened a tab
  before. It needs ui_core 3.24.0.

### Fixed

- In an `AntToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before, it
  left the toolbar.
- The `backgroundColor` in an `AntActionSheet`'s style colours its actions and Cancel too. It coloured only the space
  behind `extra`.
- A `sideColor` alone in the style of an `AntSlideToConfirm` or an `AntSegmented` colours its border. Only `side` did.
- The `iconColor` in an `AntSpin`'s style colours the spinner. It had no effect.
- An `AntSwitch` without texts is as wide as its track. In a column or in the middle of a page it was as wide as the
  page.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- On a phone a finger hits the cross of a tag in an `AntMultiSelect` over 40 x 24 px, and a mouse hits it over 24 x 24.
  It was 18 x 18.
- The lists of `AntAutoComplete`, `AntMultiSelect` and `AntMentions` close with the movement of Ant Design's select.
  They were gone at once.
- Escape held down in an `AntSearch` clears it and no more. It also closed the dialog round it.
- An `AntTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `richMessage`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a button that loads, an active progress bar and a skeleton rest while they are out of sight, which saves
  battery: scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they
  would be.
- A screen reader says on the text field of an `AntAutoComplete` or an `AntMultiSelect` whether its list is open.
- A screen reader says whether an `AntPopover` is open, on the button that opens it.
- A screen reader says whether the menu of an `AntDropdown` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 1.3.0

### Added

- `AntStatisticGroup`: put it round `AntStatistic`s that are beside each other, and their numbers have the same size.
- The skill `ant-design-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- The package exports `RawMenuEntry`, `RawOverlayAnchor`, `RawToastController` and `RawTypeface` now, so you don't have
  to import ui_core for them.

### Changed

- The first visit to an app in a browser has shorter pauses.

### Fixed

- The space between the steps of an `AntBreadcrumb` is even now, also beside a short one.
- A button in an `AntInput` made the field up to 18 px higher. Now it doesn't. An `AntButton` there is a small one, 24
  high in a field of 32, with the same space above, below and after it: 4 px, and 12 on a phone.
- At 200 % text size an `AntMultiSelect` is as high as an `AntInput`. It was 2 px higher.
- On a phone an `AntInputNumber` cut off a number with five digits. Now it gets wider if its number needs it.
- On a phone the spinner over a picture that `AntUploadPictures` is sending could hardly be seen: it was grey on dark
  grey, and black with high contrast. Now it is white.
- With reduced motion the spinner on a phone looked like a small dash. Now it is two thirds of a circle.

## 1.2.0

### Added

- `AntCorners.fullMaxRadius`: the most a round end's corner may be, on a round button, a floating button, a badge and the
  keys over a picture. Null, as the makers have it, is half their height. Under 24 the corners with a number of their
  own, a key's cap, the ends of a code's field, shrink alike.
- `AntCorners.copyWith`.

### Fixed

- The rows of an open list have no ring, as Ant Design's own: the row that Enter takes is filled, as the one under the
  pointer is, and it is one row. An `AntAutoComplete`, an `AntMultiSelect` and an `AntMentions` drew a blue ring round it
  and filled a second one under the pointer; an `AntSelect` drew the ring after an arrow key.
- In an `AntDropdown` one row at most is filled or ringed, the last one the pointer or an arrow key went to.
- The arrow of an `AntTooltip` points at its control where the edge of the screen moved the box aside, and in the
  placements at one end of the control. It stood in the middle of the box.
- What is clear is as even with a shadow as without: on an `AntSurface` whose `fill` lets the page through, its shadows
  showed inside the box.
- The calendar's and the clock's button at the end of an `AntDatePicker`, `AntDateRangePicker` and `AntTimePicker` shows its
  own ring alone when Tab reaches it. The field had its blue edge round it as well.
- The pointer lights the edge of the one box of an `AntOtp` that it is on. All of them lit up.
- The first row of an `AntCommandPalette` keeps off the line under the search by as much as the rows keep off the sides.
  It touched the line.
- Under a finger the button of an `AntSearch` stands on the field's line. It hung 4 px lower.
- Round a square piece the ring of the focus, the wave of a press and the band of an open field are square. Their corners were
  round.
- A tooltip's line stands in the middle of its box on a phone. It stood 3 px above it.
- The chosen one of an `AntRadioGroup.buttons` keeps its whole line while another is pressed.
- The icon buttons and short choices of an `AntCompact` and of an `AntRadioGroup.buttons` touch under a finger too. They
  stood 7 px apart, with the square ends of a joined row.
- The focus ring round the first card of a column in an `AntBoard` is whole while the column scrolls. Its top was cut.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 1.1.0

### Changed

- `AntSider.dark` and `AntMenu.dark` may be left out. The side's ground then says whether its words are white: the
  theme's `AntColors.sider`, or the one of its style. A menu in it is as dark as the side and stands on its ground. A
  theme with a light `sider` had white words on it unless every side and every menu said `dark: false`. A menu that
  gave no `dark` in a dark side was a white box in it; give `dark: false` for that one.
- What stands in an `AntSider`'s `header` and `footer` has the colour of the menu's words, unless it has one of its
  own.

### Fixed

- Under an open name of a dark `AntMenu`, and at the foot of an `AntSider` that can be drawn in, the ground is a darker
  and a lighter step of the theme's `sider`. Both were deep blue on a side of any colour.
- An `AntCollapse` on a phone has a style's `side` all round it, with its corners. It showed as two strokes, one over
  it and one under it.
- The button in a phone's message has the colour of the words over it, its line too. It took `AntColors.onSolid`, dark
  on the dark notice where the main button has dark words, and the line of the theme's `buttonStyle`.
- A field with `AntFieldVariant.borderless` has no box whatever the theme's `inputStyle` or `selectStyle` says: no
  line, no ground, no shadow and no room at its edge. A `side` in the theme drew a box round it, on a phone too. The
  words, the icons and the least height still come from the theme.
- A field with `AntFieldVariant.underlined` has the theme's `side` as the line under it and none round it. It had a
  thin line on all four sides, and so had every such field that is off.
- The calendar's button in an `AntDatePicker`, an `AntDateRangePicker` and an `AntTimePicker` no longer takes the
  ground, the line and the shadow of the theme's `inputStyle`; they are the field's alone.
- On a phone a screen reader hears which `AntDropdownItem` is `checked`: its row in the sheet is said to be selected. It
  was only bold.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `AntLayout.branches`: each place of an app keeps the pages opened in it. One list of places gives the bar at a phone's
  foot and the menu at a computer's side. On a computer an opened page has a way back at its head, unless it has an
  `AntNavBar` or an `AntBreadcrumb`; `showBack` turns it off.

### Fixed

- A collapsed `AntMenu` shows an `AntBadge` given as `extra` on the icon, and a screen reader hears it. It showed only
  in the open menu.
- An `AntTooltip` goes at once as a menu or a dialog opens over its page, also when a screen reader pressed the button.
- The hand no longer shows over an arrow of an `AntCarousel` that leads nowhere and is not there to see.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `AntPagination.count` | `pageCount` |
| `AntSegment.showsLabel` | `showLabel` |
| `AntKbd(label: '⌘K')` | `AntKbd('⌘K')` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `antDeep`, `RenderAntSurface` | not in the library any more: they had no use outside |

## 0.2.0

### Added

- A skill for coding agents, `ant-design-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Ant Design, and a checklist. `dart run skills@ get --skill ant-design-ui-screens` puts it in your
  app.

### Changed

- In a window from 600 wide an action sheet stands in the middle; Ant Design has one on phones only. On a phone it
  rises from the foot as before. `dialogFrom` on `showAntActionSheet` sets the width; null keeps it at the foot of
  every window.

### Fixed

- A style's `side` and `shadows` are drawn: the width of the line round a button, a field, a card, a menu or a dialog,
  and shadows of your own. Both had no effect. In a theme they leave out text and link buttons and the fields without a
  box.
- What fills `AntHoldToConfirm` while it is held stays inside the line round the button. It lay over the line, and the
  red of a delete turned pale.
- `package:ant_design_ui/ant_design_ui.dart` exports ui_core's `RawTapTargetScope` and `RawTapTargets`, which the README
  and the docs tell a page to use. It had to import ui_core for them.
- An `AntDropdown` opens at a control wider than 360: it threw, and no list came. The list is 360 wide there.

## 0.1.0

The first release: Ant Design's parts for the computer and for the phone, in light, dark and compact.
