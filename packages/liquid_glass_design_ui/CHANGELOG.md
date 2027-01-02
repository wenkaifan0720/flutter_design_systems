## 1.11.1

- **Fixed: on Android and Linux the top of a letter or digit of a `GlassText` could be cut off** by a pixel or two while the text was changing, and
  all the time with the glass off. It was seen in fonts such as Inter.

## 1.11.0

- **`GlassText` makes glass of words and numbers.** On a large clock over a photograph one digit flows into the next. Tabular figures keep
  the others still. With Reduce Motion the new time is there at once.
- **`GlassSilhouette` makes glass of a symbol, a logo or a drawing.** Give it a new `value` as the drawing changes and play can flow into pause.
  In one `GlassGroup` the signs and words turn light or dark together.
- **Changed: in the middle of an iPad a `GlassSheet` without `heights` is opaque**, as Apple's is, also one only as high as what lies on it. With `heights` it
  stays glass up to the full height, and along the foot of a phone and with a Mac's sizes nothing changes.
- **New: `opaque` on `GlassSheet` and `showGlassSheet`**: true is opaque at every height, false is glass at every one.
- **Changed: a `GlassInspector` lies over its page where that would keep less than 320 points beside it**, as on an upright iPad with its sidebar shown. The page
  stays as it is and gets darker, a small title that the inspector would cut goes meanwhile, and a tap on the page calls `onOpenChanged` with false. Before, the page was squeezed to 234 points. With a Mac's sizes the page
  makes room as before.
- **Fixed: a page with a `GlassInspector` has Show Sidebar in its bar** once the sidebar of its `GlassSplitView` is hidden, as any other page. On an iPad nothing
  brought the sidebar back.
- **Fixed: `flutter build web` no longer stops in some apps with "The compiler crashed: RangeError"** in `pickers.dart`.
- **New: `minIcon` and `maxIcon` on `GlassSlider`**, for a picture at each end of its line, as an iPhone has a quiet and a loud speaker. They are as large as
  the page's words, and a tap on them does nothing. Upright the one for the most is on top.
- **New: `altStep` on `GlassSlider`**: how far an arrow key goes on a Mac while Option is held, such as 1 where the step is 10.
- **A `GlassTabBar.strip` shows the badge of a tab**, as an iPad's: a `GlassBadge` round the tab's `icon` stands at the end of its name there, and a screen reader
  says it after the name. The strip left it out with the icon, so that nobody saw or heard how many there were. No tab gets wider for it.
- **Changed: a full swipe of a `GlassSwipeRow` takes a little more than half of the row**, .54 of its width, as on an iPhone and an iPad. It took three quarters,
  which on an iPad's wide row was 600 points. Where several actions take most of that room, it runs from 40 points past them on. With a Mac's sizes it
  stays at three quarters.
- **Changed: with a Mac's sizes Return gives an alert's suggested answer**, wherever the keyboard is in it. Return chooses the answer marked
  `isDefaultAction` even when it is red. `GlassConfirmationDialog` used to ignore that mark. If you set both `isDestructiveAction` and
  `isDefaultAction` on Delete, remove `isDefaultAction` to keep Return from deleting. With no mark, the first answer that is neither red nor
  Cancel is filled with the accent and Return chooses it. With only red answers and Cancel and no mark, Return does nothing. Tab goes from
  answer to answer now and the arrows don't. Space presses the one the keyboard is on.
- **A chosen row has a ring in the accent, too, while a right click has its menu open**, as on a Mac. Only a row that wasn't chosen had it. Round a row
  that is filled with the accent it is thinner and stands a little off the fill.
- **A `GlassToolbarSearch` at the end of a Mac's bar gives way in a narrow window**, as on a Mac: to the title, which keeps 160 points, and to the other
  buttons, down to 160 points. Where there is less it is a round button, and a click opens it to a field; empty, a click elsewhere or Escape closes
  that. It kept its width, and the title was cut short. Put it last in `trailing`.
- **Changed: two fingers on a trackpad pull a list only a little past its end with a Mac's sizes**, as on a Mac: 14 points for 200, instead of 90, which is
  an iPhone's. Let go, it is back twice as soon.
- **Pull to refresh is a Mac's with a Mac's sizes** (macOS 27 has it too): over a `GlassRefreshControl` the list comes along with two fingers for 69
  points, then only a little, and refreshes at 105. A mouse can't pull, nor can a trackpad in a browser: give the page a button or a menu row with
  Command-R that calls `GlassRefreshControlState.refresh`.
- **Two quick clicks on Back go back two pages with a Mac's sizes**, as on a Mac. The second one was lost while the page was still on its way.
- **Escape gives up what a `GlassDraggable` carries**, as on a Mac: it goes back to its place and `onDraggableCanceled` is called. Escape did nothing, and the
  target under the pointer still got it.
- **Changed: menus with a Mac's sizes do what a Mac's do under a mouse and the keys**, as measured beside AppKit's own. A submenu comes a quarter of a
  second after its row is lit, so that none flashes up as the pointer goes down past it; a click or the arrow opens it at once. Pressed on one row and let
  go on another, that one is chosen; let go beside the menu, it closes. The arrows stop at the first and the last row instead of going round, Page Up and
  Page Down go there, and Escape in a submenu closes all of the menu, not the submenu alone.
- **Changed: an alert always gets its answer.** Where none of the answers is a Cancel, Escape now leaves the alert open, on every device with keys, as on
  a Mac. It closed the alert, and `showGlassAlert` ended with null. Give the answer that Escape should choose `cancel: true`. Android's back still
  closes such an alert, with null, and so does Escape where no answer can be given, as all are disabled.
- **Digits can be typed into the wheels of a time with a finger**, as on an iPhone: a tap on the chosen hour or minute brings a number keyboard, and 845 is 8:45.
  It is in `GlassDateWheel` and in the small glass that a time of `GlassDatePicker` opens.
- **On an iPad a finger that is still down opens a submenu and goes on into it**, in a menu and in a context menu: held on a row with a submenu for a moment it opens
  beside the row, and letting go on one of its rows chooses that. It opened only once the finger lifted, and another tap chose.
- **With very large text a finger on a tab or a button of a bar shows it large in the middle of the screen**, as on an iPhone: its picture and its name on a grey
  square, from the first accessibility size of text on. It goes along with the finger to the next tab, and letting go chooses as always. A button that opens a
  menu does so as the finger lifts there. Nothing changes at other sizes of text, for a mouse or for a screen reader.
- **At the accessibility sizes of text a `GlassListRow` with a picture has more room for its words**, as Apple's rows: the picture stands beside the title's first line,
  and a subtitle, a value and a control that goes under the title start at the card's edge under both. All of it stood beside the picture, which was in the middle of
  the row. A title's word that would break beside the picture goes under it.
- **A `GlassCalendar` is as wide as Apple's in every room**: 399 points at most, in the middle of a wider one, where it took all of it, as on an iPad; names of stretches
  stand beside it there. On an iPhone its weeks are as far apart as its days beside each other, so that it is some 20 points less high there. With a Mac's sizes nothing changes. There is
  nothing to set for a wider one, as Apple's has nothing: a calendar across the whole page is built from `ui_core`'s `RawCalendarDatePicker`.
- **A second quick tap no longer runs a row that nobody has seen.** Tapped twice, a menu's button opened the menu and could choose what was just coming under the finger,
  or close it again. Until what opens can be read a tap does nothing now, in a menu, a submenu, a `GlassContextMenu`, a `GlassMenuPicker`, a bar's ··· and a `GlassPopover`, and
  the second tap of a double tap doesn't close a menu. A finger that stays down and goes on to a row chooses it as before. With a Mac's sizes
  a menu is there at once, and a second click on its button closes it, as a Mac's. iOS's own menus run the row at once; ours wait on purpose.
- **An alert, a `GlassConfirmationDialog` and a `GlassPopover` take no tap until they have come**, .46 s after they begin to, as long as an iPhone's and an iPad's alert: no
  answer is given and a tap beside them closes nothing. A double tap opened an alert and cancelled it at once. With a Mac's sizes it is the time of a
  double tap, .3 s.
- **On an iPad a `GlassContextMenu` opens sooner**, as Apple's: a finger held for .35 s opens it, where that took .42 s as on an iPhone, and what is held lifts about
  .15 s earlier. Let go between the two it was a tap.
- **`GlassEditMenu` is 500 points wide at most on an iPad**, as Apple's; the rest is behind its chevron. It went on to the edges of the screen.
- **A page goes back under a finger from where it is empty, too**: a page with little on it was heard only on its words and at the screen's edge. So does a
  `GlassPageRoute` with a `from` that isn't there, or under Reduce Motion.
- **A place of a sidebar and a row of a middle column are chosen by a finger that goes along on them**, as a list's rows: lifted on the same row it counts, past its edge it
  doesn't. After 18 points of way it was lost.
- **A menu with a Mac's sizes that is taller than the window goes on by itself** with the pointer at its upper or lower edge, where an arrow shows that
  there is more, as a Mac's. It had a scroll bar, and the wheel alone turned it.
- **A double click on the edge of a Mac's sidebar makes it as wide as its longest row**, as a Mac's does, between the least and the largest width. It
  gave back the width the app had set; a sidebar that is no `GlassSidebar` still gets that one.
- **Page Up and Page Down take a slider with a Mac's sizes to its ends**, as AppKit's. They went by a tenth.
- **VoiceOver on a Mac reads how far a `GlassProgressBar` and a `GlassGauge` are, where one is in `GlassStepProgress` and `GlassPageDots`, and the number
  of a `GlassBadge`**, after the name: "Copying, 40%". It read the name alone. A `GlassCheckbox` that is mixed says so.
- **A badge or a dot on a place of a `GlassSidebar` is read by a screen reader**, after the name, as on a tab, a button and a row: "Today, 3 questions". It was drawn
  there and never read.
- **A `GlassSplitView` keeps what is typed in its page as its window goes under 600 points wide and back**, such as an app beside another on an iPad: the
  text in a field with its caret, what is open there, and where the page and the list beside it were scrolled to. Both began anew, with tabs, with two columns
  and with three.

## 1.9.0

- **New: `onPressed` on `GlassMenu` and `GlassBarItem.menu`**, for a button that does one thing when it is tapped and has a menu for the rest: a new note,
  and held, a new list or a new folder. The finger that holds it goes on to a row and chooses it by letting go. A mouse opens the menu by resting on the
  button or with its second button, the keyboard with the arrow down, and a screen reader has it among the button's actions.
- **New: `mixed` on `GlassMenuItem`** for a row that stands for several that are not all the same, as Bold does for words of which some are. A short line
  stands in the place of the check, and a screen reader hears it mixed. It is in every menu, a Mac's too, but for the system's own menu bar there.
- **A Mac's menu shows a row's second line** (`GlassMenuItem.subtitle`): in 11 points under the label, the row 12 higher, as an NSMenuItem's.
  It left the line out, for a screen reader too.
- **New: `GlassBarItem.isDefaultAction`.** Return presses that button of a bar wherever the keyboard is in its sheet or popover, as a sheet's Done on a
  Mac and on an iPad with a keyboard, also while it is in the bar's menu. As with `GlassButton.isDefaultAction`, a field of several lines keeps Return.
- **Return doesn't press the button of a page that another one lies over**, in a sheet with pages of its own. It pressed the Done of the page under it.
- **A `GlassConfirmationDialog` opened by a key starts on its first answer that isn't red**, or on none. Return pressed twice chose the first one, a
  Delete too.
- **A plain list's headings stay with a Mac's sizes too**, as in a list on a Mac: under a bar, and without one at the top of the list. The next
  heading goes in under the one that stands and then takes its place.
- **With a Mac's design a `GlassSplitView` hides its sidebar by itself in a window too narrow for all its columns**, and shows it again with the room,
  as a Mac's does. It went by whether the window was wider than high: a page beside a list could be 156 points wide, and a large window higher than
  wide had no sidebar. One hidden by hand stays hidden. On an iPad the page of a narrow window keeps at least 320 points too.
- **The keys bring no row under a heading that stands**: with an arrow up or Shift-Tab, on an iPad as well, the row went in under it.
- **A field goes on by itself while a finger holds a knob of its marked words, or the cursor, past its edge**, as on an iPhone: through a long
  text, or a line wider than its field, in one pull. It stood still under a finger that rested, and ran ahead under one that trembled.
- **A finger that rests on the scroll indicator takes it**, as on an iPhone: it gets thicker and the list goes with it, through a long list in one pull.
  Before, no finger could take it.
- **The words of a `GlassSegmentedControl` with too many places can be read.** They got smaller until the longest one fitted, twelve months on a phone to
  3 points. Now they go down to 11 points, 10 with a Mac's sizes, and what is still too long ends in an ellipsis, as on an iPhone.
- **A field of an app that looks like an iPhone's or an iPad's keeps its cursor in a browser** as it gets the keyboard back, from a page that was opened
  out of a search, say. All its words were marked, and the next letter replaced them.
- **VoiceOver on a Mac still finds the page after a `GlassUnfold` has closed**, or a menu with an iPad's sizes. After the first one the page was gone
  for it.
- **VoiceOver on a Mac comes to the buttons in a field**: the one that shows a password, one you put at the end of a `GlassTextField`, and what goes
  with a message in the field of a `GlassComposer`. A Mac's text field passes on nothing that is in it, so there the words stand beside them.
- **A screen reader in a browser hears whether a row of a `GlassContextMenu` is checked**, as in a menu out of a button. It heard a row like any other.
- **With a Mac's design Back has its menu of the pages before beside another button too**, such as Forward in the same group. It had it only alone.
- **A screen reader has the menu of Back among its actions**, as "Show menu". It was only on a long press, which VoiceOver doesn't have.
- **An open menu folds back into its button under an alert that comes by itself**, as on an iPhone. It was gone in one frame.
- **A chart with a `valueFormat` writes a negative number as one without does**, and as Apple's charts do: with a hyphen in English and German, with a
  longer minus in Swedish. It had the longer one in every language.
- **A screen reader stays on a field as its error comes**, and hears the error once. The field was a new one to it then. An error of
  `GlassOtpField` is announced on an iPhone and a Mac too; only Android told it.
- **In the command palette a screen reader hears the command that Return runs** as one types, after the number of results.
- **A page in a `GlassUnfold` is called by its `semanticLabel` as it opens**, as a sheet is. Only a menu in it was.
- **A sheet that `showGlassSheet` opens by a key starts with the keyboard on its first control**, as `GlassSheet` does.

## 1.8.0

- **With a Mac's design an app goes calm while another window is in use**, as a Mac's own do. Buttons in the accent or another colour are as plain
  ones, where they aren't of glass (`GlassSettings.glass`); those of glass keep their colour. A switch, a slider, a progress bar, a chip, what is on
  in a toggle group, marked words and a chosen row or place turn grey. A bar's title and signs go to half strength, and a name the app puts at the
  bar's start with them. Links, words and icons in the accent, and the colours an app gives a switch or a slider, stay. It is so by itself on macOS;
  Windows, Linux and the web don't change.
- **New: `windowActive` on `GlassApp` and `GlassHost`** tells it yourself: for each window of an app with several, or for a web page that should do it too.
- With a Mac's design a chosen row of a list without the keyboard is in a Mac's grey, a little stronger than before.
- **With a Mac's design a mouse drags the scroll indicator**, and a click beside it goes on by a page, also in an app that presents itself as iOS's with
  `RawPlatformScope`. It had an iPhone's indicator there, which nothing takes hold of.
- **A knob of marked words goes under a bar with its line**, in a field and in a `GlassSelectionArea`, as on an iPhone. It lay on the bar as the page
  scrolled.
- **On a folding phone held like a book a `GlassSheet` stands in one half of the screen**, the one where reading starts, as Apple's does, also one that
  `showGlassSheet` opens; `anchorPoint` chooses the other. It lay across the fold. Half open on a table it goes over the fold, as before, and keeps
  to one half only where a hinge hides a strip of the screen. Flutter doesn't tell of an iPhone's fold yet, so this is for Android for now.
- **A popover, a menu and a context menu stand in the half of what they point at**, and on a table over the fold or under it, as the menus of Apple's
  Photos do. They lay across the fold.
- **An alert stands in the trailing half of the book there**, as Apple's does. On a table it is in the upper one, as before.
- **With a Mac's design a calendar is used as a Mac's.** A click on the month's name did open an iPhone's wheels; the name is words alone now, and
  the month changes at once. An arrow turns on the press and goes on while it is held, by a year with Option and by ten with Command. In
  `GlassCalendar.range` the mouse chooses days by a drag over them, and a click with Shift moves the end.
- **With a Mac's design a `GlassSheet` stays where it is under the mouse and the trackpad**, as on a Mac. It could be pulled down and away, went along
  with a drag over what lies on it, and grew a little under a press. A finger on a screen still pulls it.
- **On Windows glass follows the system's "Transparency effects"**, as on an iPhone and a Mac it follows Reduce Transparency: with them off it
  lets through only a hint of the page. A change is taken up when the app gets the keyboard back. `GlassScope.reduceTransparency` goes before it,
  as everywhere.
- **An app on Windows shows its first page sooner.** It waited for all of the shaders; now it waits for those the page is drawn with, as on an iPhone and
  a Mac, and the others load one by one while nobody does anything.
- **Tinted glass has a small shader of its own while nobody touches it.** The large one for touched glass drew it. A frame costs less, and a first page with a
  tinted button doesn't wait for the large one. Nothing looks different.
- **Alt by itself takes the keyboard to a `GlassMenuBar` and back on Windows and Linux**, where the bar is drawn in the window, as in other
  apps there. F10 did already.
- **The command palette writes its commands' keys as the system does**, "Ctrl Shift N" on Windows, Linux and Android, and a screen reader hears them so.
  They were a Mac's signs, ⇧⌘N, everywhere.
- **A list on a sheet, a wheel and a page that came out of a card run on when the finger rests for a moment before it leaves**, as on an iPhone and as
  every other page did already. They stopped dead there, in a busy browser most of all.
- **New: Back, held, opens a menu of the pages before**, as on an iPhone and an iPad, the nearest first, each by the title in its bar. With a Mac's design
  a mouse that is held on it opens it, as Safari's, and a right click. One of them chosen, those over it go together, and a page that asks before it is
  left (`PopScope`) still asks. A tap goes back as before. Give `GlassBarItem.back` `pagesBefore: false` where it does something other than go back to
  the page before.
- A menu whose row opens a page, or leaves the one it is on, folds back into its button while the pages slide, over both, as Apple's. It was gone in one
  frame and left an empty capsule in the bar for a moment.
- While a menu folds back the page can go: Android's back pressed then was lost.
- **The keyboard goes along to the page or the alert that a menu's row opens.** It stayed on the page before, out of sight.
- **A press on a menu that is still opening chooses the row it is on.** The rows go a little past their place as it opens; a finger or a mouse that rested near
  the edge of one chose the next, or nothing. On a slow phone, where a picture stands for longer, it happened more easily.
- **A finger that rests on segments, a switch or a slider's knob for a moment keeps hold of it when it goes on down the page**, as on an iPhone. The
  page scrolled and nothing was chosen.
- **F3 and Shift+F3 go to the next and the previous match in a `GlassFindBar`** on Windows and Linux, beside Ctrl+G.
- **Escape closes a field's menu alone**, with a keyboard at an iPad or a phone. In a `GlassSearchField` it took what had been typed away with it.
- **A screen reader is told more.** The error that comes under a field is read at once; only a second one was. With a Mac's design the arrow keys in a menu
  go from name to name, and were silent. The command palette says how many commands it found and which one the arrows mark. A sheet and a popover
  are read by their name as they open. A search field keeps its name once something is typed, and the grabber of a row that can be moved says so as the keys
  come to it.
- A section's footer is read after the rows, and no longer as the name of all of them. The question over radio buttons names their group.
- In an app on a Mac, Windows and Linux an item of a menu is a button to a screen reader, which can press it. It was plain text there.

## 1.7.0

- **New: `GlassDevice.mobile` and `.desktop` choose whose design the parts have**, a phone's or a Mac's: `device:` of `GlassApp` and `GlassHost` for
  an app, `GlassDeviceScope` for a part of it, and `GlassDevice.of(context)` tells your own widgets. An app that sets none looks as before.
- **What opens from a part with a device of its own has that device too**: a sheet, the menu of `showGlassMenu`, the command palette, the image
  viewer, a field's menu and what is dragged. They had the app's; an alert had the part's already.
- `GlassSizes` is deprecated and does what it did until 2.0.0. `dart fix --apply` writes `GlassDeviceScope` for it; for `GlassSizes.isDesktopOf(context)`
  write `GlassDevice.of(context) == GlassDevice.desktop`.
- **`RawPlatformScope` comes with the package**, for a preview of an iPhone on a computer: round it with the phone's platform and a `MediaQuery` of
  its size.
- **New: `GlassCustomizableGroup`, a toolbar that each person arranges**, as in a Mac's apps. Command and a drag move a tool along the bar or out of
  it, a right click takes it out or opens the palette of all tools, and the palette has them as a list too, for the keys and a screen reader. On an
  iPad the ··· menu opens it. Your app saves the order from `onOrderChanged` and gives it back as `order`.
- **New: `GlassSelectionArea`, words on a page that can be marked and copied**, across several texts. A finger marks with the knobs, the magnifier and the
  menu of a field, a mouse as it is pulled, and Command-C copies. Each text is copied on a line of its own. The page scrolls as before, the swipes
  of a list stay, and buttons and links in it answer. What a control says isn't marked. On iOS the menu has Look Up and Search Web too, and Share
  on an iPhone. While a finger rests near the edge of the page, or a mouse past it, the page scrolls on and what comes is marked as well.
- **People hide and show the columns of a `GlassTable`**, as in Apple's tables. With a Mac's sizes a right click on the titles opens a menu with the
  columns, ticked where they show, "Hide" for the one that was clicked, and Show All; with an iPad's sizes ··· after the titles does, as in Files. On a
  title that has the keyboard Shift+F10 or the menu key opens it, and a screen reader has it as an action. The other columns share the room of one that
  goes and give it back. **Every table with `onLayoutChanged` has the menu now**: `hideable: false` on a `GlassTableColumn` keeps one in the table,
  and on all of them there is no menu. `startsHidden` leaves a column out until somebody shows it, and `layout.withColumn('size', shown: false)`
  hides one from your own code. A `GlassTableLayout` saved before reads as it did.
- **A finger beside a button presses it**, as on an iPhone: up to 18 points outside its shape, 12 above and below and 10 beside where it stands in a row
  that can be tapped itself, and the nearer one of two. That is a `GlassButton`, a `GlassChip`, a `GlassUnfold` and a `GlassLink` on a line of its
  own. Menus, pickers and split buttons don't, as on an iPhone, nor does a button in a bar, where the glass is shared out already. An iPad's trackpad
  presses one up to 15 points off; with a Mac's sizes nothing beside a button does. No layout changes, and a drag from there still scrolls. Something
  of your app's own that takes taps, close to a button, keeps those that land on it. A test that taps just beside a button and expects nothing now
  presses it.
- **While cards in a grid are chosen, a finger goes sideways over them to choose each that it comes to**, as in Photos on an iPhone: in a
  `RawListSelection` with `grid` and `editing`. A card that it leaves again is as it was. Up and down it scrolls the page as before, and near the bars
  the page scrolls under it. Meanwhile the page is swiped back from its edge alone.
- **Marked words are as on iOS 27 and macOS 27.** The knobs are your accent itself, where they were a darker blue, and the wash under the words is a fifth
  of it, in dark mode a third; with a Mac's sizes it is a Mac's. It was the same quarter of the accent everywhere.
- **A tap beside a `GlassNavigationBar`'s title takes the page to its top without the bar's `controller`, too**, on a phone and a tablet: where the
  page scrolls by its `PrimaryScrollController`, as a `ListView` without a controller does there. In a split view it is the list under that bar alone. A tap
  on the title's own words does the same.
- **With a Mac's sizes the chosen place of a `GlassSidebar`, and the chosen row of a list in a `GlassSplitView`, stays in the accent for as long as it
  has the keyboard**, as on a Mac. It turned grey as a menu opened, and stayed so after a click had shut it, while the arrow keys still moved it. In
  a sidebar of tabs it was grey after a click too. A click on a button or a menu leaves the keyboard where it is; Tab and a field take it.
- **With a Mac's sizes a `GlassListRow` has a ring in the accent while its `GlassContextMenu` is open by a right click**, as on a Mac, so that one
  sees which row the menu is for. A chosen row has none.
- **With a Mac's sizes a row of a `GlassReorderableSection` keeps its size while a mouse carries it.** It grew a little, as under a finger. In a
  part of a page with sizes of its own it also took the other ones as long as it was carried.
- **A `GlassDraggable` that was let go is a part of its page again as soon as it is back in its place.** It stayed on top for a second, over a page
  that came meanwhile, too.
- **The command palette's keyboard begins with a capital**, as that of a `GlassSearchField` does and the searches of Apple's apps. Both have a
  `textCapitalization` now: `TextCapitalization.none` gives what was there.
- **Arabic words are whole in a `GlassTabBar.strip` at large text sizes**, in an app with a font of its own: at twice the size the strip had 41 points
  for a line of 44. In a `GlassSlideToConfirm` they stand in its middle; they were up to 6 points lower.
- **Grey Arabic words in a list have one grey**, as on an iPhone. In Chrome and Safari they had a darker spot wherever two letters join, most of all in
  a section's bold header. In a page from right to left a list's headers, footers, subtitles and values are opaque now, in the colour they had; on
  the page itself, where `GlassApp` has its `pageColor`.

## 1.6.1

- **Fixed: on Windows an app with Liquid Glass ended before its window came.** Direct3D, through which Flutter draws there, needed up to 7
  seconds to compile one of our shaders and failed over the one for glass in groups. They are written anew: on a computer without a graphics
  card each now takes less than a second, and the window is there after about 4. Glass looks the same as before, pixel for pixel. An app that
  turned Impeller off on Windows for this can turn it on again.

## 1.6.0

- **Several rows are chosen by drawing a finger along their circles**, as in Mail on an iPhone. Put the list in a `RawListSelection` with
  `editing` and each row in a `RawListSelectionItem`, which both come with this package now: while it is edited a `GlassListRow` moves its words
  aside for a circle, a tap turns a row over, and a finger along the circles does so with each row it comes to, back again too. Near the bars
  the list scrolls on. Two fingers on the rows begin it where your app gives `onEditingChanged`. A `GlassSwipeRow` answers no swipe meanwhile.
- **A `GlassRefreshControl` and a `GlassListIndex` under a `GlassBarRoom` know its bar by themselves.** Without an `edgeOffset` the spinner stood
  behind the bar. For lists of your own, `RawScrollPadding` of `ui_core` says how much the bar covers.
- **A row that is put in order in a `GlassReorderableSection` scrolls its page before the finger is under a bar**, at the pace of iOS's lists. It did
  only at the edge of the screen.
- **New: `GlassSelectionFrame`, the frame that a mouse draws round cards to choose them**, as on a Mac. Give it to the `frameBuilder` of a
  `RawListSelection` round your grid: each card is chosen as the frame touches it, Shift and Command turn cards over, and near a bar
  the page scrolls on. With its `grid` the arrow keys go to the card above, below and beside.
- **New: a plain list, `GlassListStyle.plain`**, as iOS's Mail and Contacts have it: rows from one side of the page to the other on white, black in
  the dark, where a `GlassList` or a `GlassSliverListSection` had cards alone. Set it as the `style` of either; a `GlassReorderableSection` and
  a `GlassSwipeRow` in the list follow. A chosen row is grey on a phone and in the accent on an iPad.
  Under a `GlassBarRoom` the header of the section that shows stays under the bar until the next one pushes it out, and the bar's edge
  reaches round it, with a line under it. With a Mac's sizes the headers go along with their rows: we haven't compared that with a Mac yet.
- Two chosen rows beside each other have no lighter hairline between them any more where a row ends between two pixels.
- **Under a large title with a search that stays, the page has no edge until the title has gone**, as on iOS. It came with the first scroll.
- **New: people change the columns of a `GlassTable`.** With `onLayoutChanged` they make one wider or narrower and move it, as in Apple's
  apps: with a Mac's sizes by the line after a title and by the title itself, on an iPad by a grip and by a title that is held first. A double click
  on the line fits a column to its words. On a title that has the keyboard, Option with the left or right arrow moves the column and Shift with
  them changes its width; a screen reader has the same as actions, and Escape puts back what is held. The other columns keep their widths, and
  where there is no room for all, the table scrolls sideways, on a desktop with a bar. Your app keeps the `GlassTableLayout` and can save it
  as JSON. A `GlassTableColumn` has a `width`, a `minWidth` and a `maxWidth`, and `resizable` and `movable` hold one in place.
- **New: `GlassSegmentedControl.tooltips` and `menus`**, by the keys of its `children`. A tooltip says what a segment is for, to a pointer that rests
  on it and to a screen reader. With a Mac's sizes a segment can have a menu besides what it stands for, as AppKit's: a small arrow after its words
  says so, a click still chooses the segment, and a press that is held opens the menu under it. A secondary click and the arrow down open it too.
- **New: `GlassMenuItem.alternate`**, what a row of a desktop's menu is while Option is held, Alt on other systems, as Close Window is Close All
  Windows in a Mac's menus: its name, its shortcut and what it does change in their place.
- **New: `GlassSlider.axis`.** Upright the slider has its largest value at the top and its marks beside the line, as a Mac's, and is as high as it is
  given room.
- **A control is as high with Arabic words as with English ones**, also in an app with a font of its own: a medium `GlassButton` was 50 points
  high in place of 34 and a large one 66 in place of 50, a `GlassSegmentedControl` and a `GlassToggleGroup` 39 in place of 32, and 28 with a
  Mac's sizes. A `GlassTag`, a `GlassBreadcrumb`, a `GlassSplitButton`, a `GlassHoldToConfirm`, a `GlassMenuPicker` and the rows of a menu grew,
  too. With Thai words it was up to three points.
- **A card in a `GlassContextMenu` stays in sight while a finger holds it, also after the menu had no items for a while**, as when several cards
  are picked. With a Mac's sizes it was gone until the menu opened.
- **A field that an on-screen keyboard would cover is scrolled over it**, in any list on a `GlassApp` or a `GlassHost`, as on an iPhone, and the
  list's last row can be scrolled over the keyboard too. Both stayed behind the keyboard unless the app left room for it. Room that your app leaves
  by itself counts, so nothing is left twice, and you can take yours out. A page that doesn't scroll stays as it is.
  On a sheet that goes up for the keyboard the last field stood partly behind it until the first letter; it is over it at once. A keyboard that
  only a part of your page is told of, as a phone's drawn in its frame, moves nothing round that part.
- **A `GlassTextField` for plain words begins each sentence with a capital**, as an iPhone's fields do. One for mail and web addresses, numbers, a
  password or the name of an account doesn't, as its `keyboardType`, `obscureText` and `autofillHints` say. Your own `textCapitalization`
  goes: `TextCapitalization.none` gives what was there.
- **On an iPhone and an iPad a field of one line has the keyboard's grey Return**, where it was a blue Done. It ends typing as before. Your own
  `textInputAction` goes.
- **The magnifier over a field's words is a drop of clear glass**, on a phone and a tablet: it comes out of the line as a finger holds the caret or
  pulls a handle, stands over the finger and shows the words there a quarter larger, and sinks back as the finger lets go. It was a small one
  with a blue ring that made nothing larger. With Reduce Transparency it is a plain one, and with Reduce Motion it fades in its place.
- An empty field with an Arabic or a Thai hint is as high as with words in it, in an app with a font of its own. It was up to a point higher and
  got lower with the first letter.
- **What has gone under a `GlassNavigationBar` is out of reach there**, as on an iPhone, an iPad and a Mac. A tap beside its title opened the row under
  it, which is hardly seen there. Now it takes the page to its top, as Apple's does and as a tap on the status bar; that needs the bar's `controller`
  or a `GlassBarRoom`. With a Mac's sizes a click there does nothing. A drag or a wheel that begins on the bar doesn't scroll the page any more.
- **A card of a `GlassBoard` with `menuOf` is there once as a finger takes it along.** Where the finger went on before the menu was open, a second one
  stayed in the card's place for some .4 s.
- **The hint of a `GlassTextField` and of the command palette goes with the first letter**, as an iPhone's does. For a frame or two it stood under it.
- **Tab passes a row that is on its way out of a `GlassListSection` or a `GlassSliverListSection`**, and a row that had the keyboard gives it up
  as it goes. Until it was gone it could still be reached, and Tab went back to it.

## 1.5.3

- **In a browser a `GlassTabBar` with an `accessory`, or one that gets small as the page scrolls, hears every tap and slide on its tabs.** After a change
  of tab the next one that began on the chosen tab was not heard, and neither was a quick tap back to the tab before.
- **All of a tab bar's glass chooses a tab**, up to its rim and round its ends, as on an iPhone: a `GlassTabBar` along the bottom, a strip and a
  rail, and the pages of a `GlassPagination`. A tap within 4 points of the edge did nothing.
- **A tap anywhere on a search field begins to write**, on its lens and at both ends too, as on an iPhone and a Mac; with a Mac's sizes a click there
  marks the words in it. The search of a bar, of a tab bar and of a find bar does the same. Before, only the words took it.

## 1.5.2

- **Every place on the glass of a `GlassButtonGroup` presses a button**, the nearest one, as on Apple's bars. Between two buttons and along the edge of
  their glass a tap or a click did nothing. With a Mac's sizes a press also holds to the end of the glass.
- **With a Mac's sizes the knob of a `GlassSlider` and a `GlassRangeSlider` goes with the mouse point for point and stays where it is let go of**, as a
  Mac's. It set off 7 points late, stayed behind, and let go of in motion it ran on. Under a finger they are as before.
- **With a Mac's sizes a `GlassSwitch` turns also when the mouse moves a little during the click**, as a Mac's. Moved by more than a point it stayed as
  it was.
- **With a Mac's sizes the one or two answers of an alert with `onHelp` go from side to side however short its words are.** With a title and a message
  of a line each they ended before the alert's edge.
- **A `GlassTabBar` that is covered by a page while its accessory comes or goes, or while it gets small, is as it should be when it is seen again.** It
  stood still half way and went on then.
- **The glass of a `GlassTabBar`'s `accessory` fades in and out with what lies on it.** It was there whole at once where the bar was still swollen under
  the finger that chose the tab, which is nearly always: glass that touches other glass has one strength with it. Glass that is there in part touches
  none now, in a `GlassToolbarSearch` too.

## 1.5.1

- **With an iPad's sizes the second button of a mouse or a trackpad opens the menu of a button**, as on an iPad: of a `GlassMenu`, of a
  `GlassBarItem.menu` in a bar and of a `GlassSplitButton`, there on its words too. It did nothing. In a browser it does so where your app has turned
  the browser's own menu off, with `BrowserContextMenu.disableContextMenu`.
- **A `GlassTabBar` whose `accessory`, `search` or `shrinksOnScroll` changes with the tab moves its mark to the new tab**, as a bar does that
  always has the same. Its tabs were made anew and the mark stood at the new one at once. The accessory fades in and out where it stands, as Apple's
  does, and the bar's height goes along; until it has faded, the widget you gave is still there. Two or three tabs get wider and narrower on the way.
- **Over an inspector the buttons of a `GlassNavigationBar` are at their places at once when one of them comes or goes.** For one picture they stood
  as far off as that button is wide.
- **`GlassScrollEdgeStyle.hard` with a Mac's sizes is a Mac's own**: a bar you give it lets a sixth of what scrolls under it show through, where it let
  half, under the page's own colour, so that words under the bar are hardly seen. It was an iPhone's.
- **In dark mode a bar with a Mac's sizes is a little lighter than its page**, as a Mac's, where it was nearly black. In light mode it looks as
  before.
- **`GlassScrollEdgeStyle.soft` with a Mac's sizes is what a bar has by itself there**, as on a Mac: an even veil down to the bar's foot. It thinned out
  past it, as an iPhone's.
- Edges on a phone and an iPad look as before.
- **With an iPad's sizes a long click opens a `GlassContextMenu`**, as a finger that rests there does and as on an iPad: what is held lifts, and the
  pointer can go on to a row. It counted as a click. A right click still shows the menu alone at the pointer.
- **The initials in a `GlassAvatar` and a `GlassAvatarGroup` are larger**, as large in their circle as those of Apple's Contacts: 18.6 points in a circle
  of 40, where they were 13.6, and 12 in a group. In a group they stand in the middle of what the next circle leaves of theirs, all in one size, the
  largest at which every pair fits. In a circle under 18 points the first letter stands alone, and in a large circle they are lighter.

## 1.5.0

- **With a Mac's sizes the system's blue is a Mac's own, #007AFF in light and dark mode**, for every part and for `GlassScope.accentOf`: a switch, a
  slider, a checkbox, a menu's marked row, buttons, links and progress. It was an iPhone's lighter blue in most of them and a paler one in menus and
  checkboxes. White words read better on it. An accent of your own stays as you give it, and a phone and an iPad look as before.
- **With a Mac's sizes a `GlassLink` is in the blue of a Mac's links**, #0068DA in light and #419CFF in dark mode.
- **New: `GlassScope.accentWordsOf`**, the accent for words: as `accentOf`, but with a Mac's sizes the lighter blue of links on dark glass, where the
  other is hard to read. The chosen tab of a strip or a rail and the commands on glass take it.
- **A tab's name keeps its size however long it is**, in a `GlassTabBar` along the bottom, in a strip and on a rail. A long one was made smaller until
  all of it fitted, down to 2 or 3 points. Now, as on an iPhone, its letters are set a little closer, and what has no room then is cut off with an
  ellipsis; a strip's name is at most 200 wide, as on an iPad. With a Mac's sizes a mouse that rests on a cut name shows all of it, and a screen
  reader reads all of it everywhere.
- **A sheet's grabber says how high the sheet stands in words**, "Half screen", as Apple's, or "Full screen", in the app's language. A screen
  reader heard "50%" and "100%". Of another height it still says the share.
- **A colour has a name for a screen reader**: "Light blue" and then its code, "#87CEEB", where it heard the code alone, in the colour picker's grid,
  among saved colours, on a `GlassColorWell` and under the eyedropper. 22 plain names, in the app's language. A test of your app that finds a
  colour by its code finds it as the button's `semanticValue` now, no longer as its label.
- **New: `onDontAskAgainChanged`, `dontAskAgainLabel` and `onHelp` on `GlassAlert` and `showGlassAlert`.** The first puts a checkbox above the answers,
  "Don't ask again" in the app's language or in words of your own, and tells your app when it is ticked. With `onHelp` an alert with a Mac's sizes has a
  round question mark in its corner. Both stand where a Mac's alert has them.
- **With a Mac's sizes a `GlassConfirmationDialog` is an alert in the middle of the window**, as a Mac's is, and always has a Cancel: beside a single
  action, under several, in your words or in the app's language. It came out of the button that asked, with no Cancel. A phone's and an iPad's are as
  they were. For actions on one thing of the page, at that thing, there is `GlassMenu`.
- **An alert is as large as the page that asks**, where that page has a `GlassSizes` of its own, further in than the app's navigator: with a Mac's sizes
  there, `showGlassAlert` showed an iPhone's alert.
- **An alert's message is easier to read.** On an iPhone and an iPad its grey is darker in light mode and lighter in dark mode, 4.5 to 1 on the glass
  and more, where it was about 3 to 1; a `GlassConfirmationDialog`'s too. With a Mac's sizes it is in the same ink as the title, as a Mac's.
- **With a Mac's sizes an alert looks more like a Mac's**: a title and a message that take a line each stand in the middle, and an answer that destroys
  something lies on a red wash.
- **With Increase Contrast the red words of an answer that destroys something can be read**, in an alert and in a `GlassConfirmationDialog`: deeper in
  light mode, paler in dark mode, 4.5 to 1 on the answer's fill and more, where they had 2 to 5.
- **A long menu with checks opens at its top**, as Apple's. It opened with the first checked row in the middle, so that with larger text its first
  rows were out of sight. A `GlassMenuPicker` still opens at its choice.
- **On an iPad a long `GlassContextMenu` opened with the second button is as high as one opened with a finger**, 520 points at most, and its rows
  scroll, as Apple's. It took the whole height of the screen.
- **Let go of with its large title half gone, a page goes on until the title is gone or back until it is whole**, whichever is nearer, as Apple's
  does. It stayed where the finger left it. On an iPhone and an iPad this holds for a page that is only a little longer than the screen too, which
  then keeps some room at its foot. What an app, a screen reader or a mouse's wheel scrolls stays where it is put.
- **A list that is given another `controller` while it is on the screen still knows the large title over it**, for how far it gives and where it
  comes to rest. It knew only the title over its first one.
- **On an iPad the rows beside an index of letters end where the letters begin**, as in Apple's lists. They went on under the letters' strip.
- **New: `GlassDraggable.enabled`.** With `false` nothing carries it off, as while rows are being chosen, and what it shows goes on from what it was.
- The checkmark of a `GlassCheckCircle` is as thin and small as in iOS's lists; ours was a third bolder and a quarter wider.
- A thing in a `GlassContextMenu` that got its rows later is now carried off out of that menu, too. The hold opened the menu and took the thing
  along behind it.
- **On an iPad a place of a `GlassSidebar` goes faint while it is pressed**, at once, as in Apple's sidebars. Only the sidebar of a tab bar did so, and
  a little late.
- **With a search that stays (`searchStays`) a `GlassNavigationBar` keeps the page's own colour**, as Apple's: over a grouped list it stays grey, and
  black in dark mode, and what scrolls under it thins out behind the field. It turned white, with a line at its foot. Without such a search the
  bar turns all but white over that grey, as Apple's does, and nothing changes there. A bar in a `GlassBarRoom` finds the page's colour by itself;
  give it as `scrollEdgeColor` where a picture or a part of your own fills the page. A `scrollEdgeStyle` you give stays as you give it.
- **While the search under a title is open, the page is veiled under the status bar alone**, as Apple's, and goes on as it is behind the field.

## 1.4.0

- **New: `GlassNavigationBar.titleMenu` and `rename`.** The title opens a menu with what can be done with the document or the project it names, and
  a disc after it says so, as on iOS. With a `GlassRename` the menu starts with Rename, which puts a field in the title's place.
- **New: `GlassMenuItem.icons`, a few actions side by side in a menu**, as Copy, Share and Print at the top of Apple's. Two or three have their
  labels under them, four stand without, and of more the rest are rows under them. With a Mac's sizes all of them stand in one line, and a mouse
  that rests on one shows its label.
- **New: `GlassMenuItem.heading`**, small and grey over a group of rows. The line that sets the group apart comes with it.
- **New: `GlassMenuItem.closeOnActivate`.** With `false` the menu stays open after a row is chosen, for a check that one may want to try out or
  several to set at once. A `GlassMenu`, a `GlassContextMenu` and a `GlassMenuBar` now show the rows your app gives them while they are open;
  they kept those they had opened with. For `showGlassMenu` there is a new `itemBuilder`, which it asks again after such a row.
  On an iPhone and an iPad all of this is laid out as Apple's. For a Mac's sizes the heights are Apple's, but we haven't seen such a menu on a
  Mac's screen: its colours and what its keys do are ours.
- **On an iPad a mouse and a trackpad open a menu as they press**, as in Apple's apps: a `GlassMenu`, the menu of a bar's button and of a
  `GlassSplitButton`, and with the second button a `GlassContextMenu`. Kept down, moved on to a row and let go there, it chooses that row; a
  click leaves the menu open. It opened only as the button was let go. A finger opens it as before.
- **A screen reader hears where Back goes**: "Letters, Back" on a page that was opened from Letters, by the title in that page's
  `GlassNavigationBar`, as Apple's Back is named. It said "Back" alone, and still does where the page before has no title. A `semanticLabel` of
  your own is read as you give it.
- **With a Mac's sizes a bar's button without words shows its `semanticLabel` to a mouse that rests on it**, as a Mac's toolbar names its
  buttons: the buttons of a `GlassButtonGroup`, a `GlassToggleGroup` and a sidebar's head. There was no way to give one a tooltip.
- **On a Mac the keyboard goes back to the field it was in** once a menu or a popover opened with the mouse has closed. It stayed on the button.
- **On a desktop a mouse that rests on a switch or a slider marks nothing**, as on a Mac. The knob greyed a little.
- **A field in an alert has the keyboard as the alert opens**, as Apple's has. It did only with `autofocus: true`.
- **Right Arrow opens a `GlassDisclosure` and Left Arrow shuts it**, as a Mac's outline rows.
- **On a Mac and an iPad Option opens a folder of a `GlassTree` with all that is in it**, with an arrow key or a click on its chevron, and closes
  it so.
- **In a browser two fingers on a trackpad open a `GlassSwipeRow`**, as they do in an app and in Apple's lists. The row stayed shut, and the
  browser could go back a page.
- **On an iPad a mouse does what it does in Apple's apps.** Slid from one answer of an alert to another, it chooses the one it is let go on. A
  `GlassButton` still counts 25 points past its edge. A click on the line of a `GlassSlider` moves nothing, only the knob does. A wheel, or two
  fingers on a trackpad, beside an open menu or popover scrolls the page and closes it. On a Mac all of this is as it was.
- **A mouse drags a row of a `GlassReorderableSection` from anywhere on it**, as in a list on a Mac or an iPad, not by its grabber alone.
- **On a Mac a `GlassContextMenu` opens as the right button comes down**, and held and moved on to a row it chooses that one, as a Mac's. It
  opened as the button was let go. **A click with Control opens it too**, and a field's menu; it pressed what was under it.
- **With a Mac's sizes a menu closes as a Mac's.** The row chosen blinks once and the menu fades where it is, after Escape and a click beside it
  at once. It was gone from one frame to the next. What the row does still happens at once, and the page is in use while the menu fades.
- **The second line of a menu's row has its grey from the first moment.** It was too dark while the menu opened, in the dark too dim, and jumped to
  its right grey as the menu came to rest.
- A click on a `GlassDraggable` no longer lifts it. With a mouse it was carried off as soon as the button came down; now the pointer has to go three
  points first, as on a Mac.
- On an iPad two fingers on a trackpad take a page back from 550 points a second on, as on Apple's; it was 750, as for a finger.
- **A dark `GlassSheet` over a bright page that isn't dimmed (`undimmedUpTo`) is as dark as Apple's.** It got lighter with the page: over white it
  was a mid grey, a good deal lighter than a menu or a popover there. Over a dimmed page a sheet looks as before.
- **What is wrong with a plain field, the row of a card, keeps its room to the card's lower edge.** The words touched it.
- **What is wrong with a `GlassMenuPicker`, a `GlassDatePicker` or a `GlassNumberField` at the end of a `GlassListRow` stands under the row**, as wide
  as the row, and nothing in the row moves as it comes. It pushed the control aside and touched the row's line.
- **In Chrome on a computer, too, an app has its shaders ready beside a spinner or a work mark that never rests**, as since 1.2.0 in Safari. On a
  page with one the first menu stood still for about half a second, measured on a Mac. In a browser on Android nothing changes.
- **Space or Return held down presses a button, a checkbox or a row once**, as on a Mac. It pressed it again with each repeat of the key, so that a
  form could be sent ten times, and held on the button of a menu it opened the menu and chose its first row. The arrow keys go on while they are held.
- **New: the sections of a `GlassSidebar` and a `GlassListSection` fold under their heading**, as in Apple's Mail, Files and Notes. Give a section
  `expanded` and `onExpansionChanged`: a press anywhere on the heading, Return, the arrow keys or a screen reader folds it, and the app keeps
  which are shut. A sidebar's heading now goes on to a second line at the largest sizes of text, where it was cut off.
- **New: an index of letters at the side of a long list**, as beside an iPhone's contacts. Give the sections of a `GlassList` an `indexLabel`, or put
  a `GlassListIndex` round a `CustomScrollView` whose `GlassSliverListSection`s have one. A touch on a letter shows its section at once, however far
  away, and a finger that slides along the letters goes from section to section. It stands above the keyboard, a screen reader steps through it,
  and with a Mac's sizes there is none, as on a Mac. On an iPad the letters stand as far apart as on Apple's.
- **A `GlassNavigationBar` with `large: true` shows its small title as soon as the page stands under the small bar**, as Apple's: 10 points
  sooner on a phone. A page that came to rest there kept the large title over the Back button. The two titles also fade as Apple's do, the large
  one twice as fast as before.
- **New: `GlassCalendar.multiple`**, for several single days: a tap chooses one more, another on it lets it go. Each has a disc of its own, also beside
  another, as in SwiftUI's MultiDatePicker.
- **New: `GlassTabBar.more`, for an app with more than five places.** With a `GlassMoreTab` a phone's bar shows the first four tabs and More, or with a
  search the first three, search and More, as an iPhone's. The page More opens is your app's own: a list of the other tabs, which begin at
  `GlassTabBar.shownOf`. The same list of tabs serves a `GlassTabBar.strip`. Without `more` every tab is in the bar, as before.
- **New: `GlassButton.repeats`.** Held by a finger, a mouse, Space or Enter, the button does its action again and again, as SwiftUI's
  `buttonRepeatBehavior(.enabled)`: after half a second, and quicker the longer it is held. A tap still does it once.
- **A held `GlassStepper` gets quicker once more**, as Apple's: after the twentieth step it takes twenty a second. It stayed at ten.
- **With a Mac's sizes words that are cut off show whole while a mouse rests on them**, in their place, as in a Mac's lists: in the rows and headings
  of a `GlassTable`, a `GlassListRow`, a `GlassSidebar`, a `GlassColumnList` and a `GlassTree`. Where your app has put a tooltip round them
  there is only that one.
- **With a Mac's sizes the chosen place of a sidebar is in a Mac's blue**, in the dark above all, where it was an iPad's much brighter one and white
  words were hard to read on it. An app's own accent is as you give it. The chosen row of a `GlassTable`, a list and a `GlassTree` has the deeper blue
  of a Mac's lists; it was reckoned from the iPhone's.
- On the accent, the subtitle, the value, the badge and the chevron of a chosen `GlassListRow` are white at .8, as in an iPad's own lists. The
  words were a little paler, the chevron all white.
- **A calendar stays on the month it was paged to when the app builds.** With a `selectableDayPredicate` written in place, `GlassCalendar` went back to
  the chosen day's month each time, and one for a stretch of days did as its last day was chosen.
- **A button whose words change with what was chosen in its `GlassMenu` or `GlassUnfold`, as a filter's, has room for them at once.** Where the
  app set the new words only while the menu went back, they were laid out in the old button's width: longer ones didn't fit, and the glass was
  as wide as before until the menu had closed.
- **A search opened in the tab bar before any other tab was chosen goes back to the tab the app started on.** It went back to the first.
- **On an iPhone and an iPad one line of words stands on the same pixel as Apple's**, in a button, a bar, a field and a segmented control. It could
  be a pixel too high or too low there, as Flutter draws letters up to half a point beside the baseline it tells.
- **A wide control at the end of a `GlassListRow`, such as a date or a menu picker, goes under the title where a word of the title would break in
  two beside it**, as Apple's does at the accessibility text sizes. Before, the title broke or the row ran over its edge. A switch stays at the
  end. A `GlassDatePicker` too narrow for its day draws it smaller instead of cutting it off.
- **The `badge` of a `GlassListRow` goes under the title, too, where a word of the title would break in two beside it**, as "Lent out" beside
  "Wheelbarrow" at twice the text size on a small phone. Apple's own badge stays there and the word breaks. A switch or an icon stays at the
  end, as Apple's.
- **New: the skill has a page on forms and one on components of your own**, each with a whole example. The second says how a control the package
  doesn't have is made of its glass and answers a finger, a mouse and the keys as the others do.

## 1.3.0

- In a menu and a menu bar of a Mac, the same letter typed again goes to the next item that starts with it.
- **In a browser an app that awaits `loadGlass()` starts after three seconds at most.** Where the connection hung it waited for a shader for as
  long as that took. Until the shaders are there glass is a plain fill, as under a `GlassHost`.
- **A segmented control chooses the segment the press is let go on**, as on a Mac and an iPhone. Pressed on one and dragged to another, it chose
  none.
- **With a Mac's sizes a stepper held with the mouse steps as a Mac's**: at once, again after half a second, then ten times a second.
- **With a Mac's sizes a switch pressed with the mouse and let go beside it stays as it was.** It turned.
- **On a Mac and an iPad Command-Period closes a sheet, a popover and a menu and cancels an alert**, as Escape does.
- **In an alert and a confirmation dialog a finger can slide from one answer to another.** The one under it lights up and is chosen where the
  finger lifts, as on an iPhone. It chose none.
- **With one row of a list swiped open, a swipe on another row opens that one at once.** The first swipe only closed the open row.
- **A finger on the knob of a `GlassSlider` or a `GlassRangeSlider` keeps it.** Pulled up or down quickly, it scrolled the page instead.
- **With a Mac's sizes a field keeps the keyboard, as a Mac's does.** A click on an empty place took it away, and so did Return. Now Return
  chooses all the words of a field of one line, unless your `onSubmitted` goes on to something else. At such a click a `GlassNumberField` tells
  its number and a `GlassComboBox` closes its list. If a click beside a field is to end it in your app, put an `Actions` for
  `EditableTextTapOutsideIntent` above it.
- **With a Mac's sizes a `GlassTagInput` goes on taking letters after its first tag.** The cursor blinked on, and what one typed went nowhere.
- **In a `GlassToolbar` the keyboard reaches the button after a search field or a slider.** Tab goes on to it. Before,
  it left the toolbar.
- **A page scrolls at once when it is pulled beside an open menu or popover**, and the menu closes with that same pull, as on an iPhone. It took a
  tap to close it first. With an iPad's sizes a held part's menu does so too.
- **`GlassRefreshControl` goes by the height of its list**, as iOS's: the refresh starts once the list is a fifth of its height down, and the
  spokes come in on the way there. It took 335 points of finger everywhere, too many on a phone on its side and too few on an iPad.
- **As the page scrolls while a menu folds back, the glass goes along, into its button where that is by then**, as on an iPhone. It went to
  where the button had been. A `GlassPopover` that comes out of the glass of a bar does the same.
- **What `showGlassMenu` opens from becomes the menu on an iPhone and an iPad**, as the button of a `GlassMenu` does. It stayed on the page
  under the menu. Now it isn't there while the menu is out, and is back as the menu folds in, also where the page has scrolled meanwhile. This
  goes for buttons with and without glass, and for whatever you put in a `GlassSource`. A Mac's menu leaves its button where it is.
- **A menu or a popover opens from a bar's button that lies over a `GlassInspector`.** In a debug build it threw "The paint transform cannot be
  reliably computed because of RenderFollowerLayer(s)".
- **A page opened while a bar's menu still folds up turns the bar's buttons into its own**, as any other does. They stood still, with an error in
  the console.
- **A page with a spinner on it draws far fewer frames.** A `GlassSpinner`, the spinner of a pull to refresh and the cursor of a `GlassOtpField`
  move in steps, but asked for every frame between them too. Now they ask for one a step, 20 a second or fewer. In a browser, which draws the
  whole page and its glass again for each frame, a `GlassWorkMark` of its usual size takes 30 a second, and one out of sight none.
- **With a Mac's sizes a click beside an open `GlassPopover` closes it and does what it does there**, as on a Mac: on another button it presses
  that button. It only closed the popover.
- **With a Mac's sizes a click beside a `GlassSheet` leaves the sheet open**, as on a Mac, so give it a button that closes it. Escape and
  Command-Period still close it, and with `dismissible: true` a click beside it does as well.
- **New: `GlassButton.isDefaultAction`.** Return presses that button wherever the keyboard is in its sheet or popover, also in a field, as
  the default button on a Mac and on an iPad with a keyboard. Where Return starts a line in the field it does that. A field with an
  `onSubmitted` of its own keeps Return, and in a browser on a phone or a tablet every field does, where the return key of the keyboard on the
  screen can't be told from a real one.
- **In an alert with a field Return calls the field's `onSubmitted` before it presses the default answer**, and a `GlassNumberField` tells its
  number. In a browser `onSubmitted` came after the answer, elsewhere not at all. In a field of several lines Return starts a line.
- **With a Mac's sizes a second Escape leaves a `GlassSearchField`**, after the first has cleared it.
- **A pushed page goes back under a finger from anywhere on it**, as on iOS 26 and later, not from its edge alone. A row that swipes, a slider or
  a list that scrolls sideways keeps its finger, a slider also beside its knob. On an iPad the page now leaves from 200 points on, not from half
  the screen, and a finger that a browser takes for a way back of its own leaves the page where it was.
- **A page gives under a finger however short it is**, as on iOS: what scrolls on the controller of a `GlassNavigationBar` or a `GlassFollowEnd`.
  It stood still unless it was given `AlwaysScrollableScrollPhysics`.
- **A list's row that is lifted by its `GlassContextMenu` takes the colour of its card along.** Its words lay on the dim alone.
- **A screen reader finds a row, a card or a button in a `GlassContextMenu` as one thing**, with the menu's rows as its actions. It found the row
  without a menu, and beside it something without a name that had one.
- **New: `GlassButton.onGlass`**, a button that lies on a pane of your own, without glass of its own. It has the pane's colour, can be chosen
  (`selected`), and with a `diameter` the main one of several can be larger.
- **New: `GlassButtonGroup.from` and `shown`.** A group of buttons can come out of another piece of glass and go back into it, as a
  `GlassButton` could: a round button opens into a row of tools.
- **New: `GlassUnfold.pane`**, glass with buttons on it that opens into a larger pane while the page beside it stays in use, as a
  pill that becomes a player. It closes with a button of yours, with Escape and with a swipe, and has a popover's corners.
- **New: `GlassTextStyles`**, Apple's text styles from large title to caption, a phone's or a Mac's.
- **New: `RawHoldRegion`** tells when a button is held and let go, for a voice message that is recorded while a finger is down.
- **An icon in a `DefaultGlassTextTone` is as faint as the words beside it.** It stayed in the full colour.
- **`Glass` that isn't shown keeps the keyboard out too.** Tab still went to the buttons on it.
- **A `GlassTooltip` stays while the mouse is on it or on the short way to it**, so that someone who magnifies the screen can read it to its end.
  It went as the mouse left the control. A press, a wheel and a hover still reach what lies under it, and over another control with a tooltip
  that one's shows instead.
- **A `GlassSource` has a layer of its own only while something has grown out of it**, so that a list may have one in every row. Put a
  `RepaintBoundary` round what moves by itself in a card, such as a video: the page round the card is painted with it otherwise.
- **Glass that has no width or no height for a moment doesn't stop the page any more.** In a `GlassGroup`, coming out of other glass, it threw
  "Matrix4 entries must be finite".
- **What a `GlassContextMenu` holds can always be seen on its way back.** It was gone for a moment under Reduce Motion, where a scroll, a turned
  screen or a new page had closed the menu, and as a page came back that another tab had hidden with the menu open.
- **The keyboard's ring goes into a menu with the button that the menu grows out of, and comes home with it.** It stood alone in the empty
  place as the menu folded back.
- **After Escape the keyboard is on the button of the menu that it closed**, also where a finger had opened it and nothing had the keyboard
  before. It was nowhere.
- **A pushed page goes back under a finger, or two on a trackpad, from anywhere on it**, as on iOS 26 and later, not from its edge alone. A row that swipes, a slider or
  a list that scrolls sideways keeps its finger, a slider also beside its knob. On an iPad the page now leaves from 200 points on, not from half
  the screen, and a finger that a browser takes for a way back of its own leaves the page where it was.
- Two fingers on a trackpad take a page that grew out of a card or a button (`GlassPageRoute.from`) back from where it is. It jumped, by as far
  as the pointer was from where it had last been pressed.
- **Page Up, Page Down, Home and End scroll the page, and in a browser Space and the arrow keys too**, on every page under a `GlassHost` or a
  `GlassApp`, also in a `GlassSplitView`. Before, they did nothing until a control had been used. A field, a slider and a list keep the keys they
  use, and nothing scrolls under a menu, a popover, a sheet or an alert. Put `RawPageKeys(enabled: false)` of ui_core round your app to turn it off.
- **With a Mac's sizes and on an iPad the one chosen row of a `GlassTable` has no ring on its accent**, as in a sidebar: the accent says where the
  keyboard is. Where several rows are chosen the ring shows which one the keys go on from.
- **New: `GlassListRow.focusNode`**, so that the rows of a list of your own can stand in ui_core's `RawListSelection`, where the arrow keys choose.
- **In a `GlassSidebar` and a `GlassColumnList` the arrow keys choose**, as in a Mac's and an iPad's lists: Up and Down the row above or below,
  Option with them the first or the last, a letter one that starts with it. Tab comes to the list once, at the chosen row, and a click of the
  mouse gives it the keyboard. The arrows moved a ring, and Return chose. `onChanged` is called for every arrow.
- **With a Mac's sizes the edge of a `GlassSplitView`'s sidebar can be dragged**, by the mouse, a finger or the arrow keys. It stops at
  `minSidebarWidth` and `maxSidebarWidth` (144 and 400), dragged well past the least it folds away, and a double click gives back
  `sidebarWidth` (220, as until now). `onSidebarWidthChanged` tells the app, so that it can keep the width.
- **New in `GlassTable`: `selected`, `onSelectionChanged` and `multipleSelection`**, for rows chosen as in a Mac's table: Tab comes to the rows once,
  arrows and letters choose, Shift chooses up to a row, Command adds one or takes it away, Command-A chooses all. With
  `GlassTableRow.onActivate` Return and a double click open a row; where rows can't be chosen a click does, and the arrows only move the
  keyboard. In a table with `onSelectChanged` on its rows Tab now comes to the rows once too, and the arrows go on from the chosen one.
- **A `GlassMenuPicker` has the keys of a closed select**, on a Mac and with a keyboard on an iPad or an iPhone. Down, Up and Alt with Down open
  its menu, and a letter opens it at the option that starts with it. In the open menu Alt with Up chooses the option the keys are on. On an
  iPad and an iPhone the keys now start on its value, not on the first option. It needs ui_core 3.24.0.
- **A screen reader reads a `GlassNavigationBar` before its page**, Back first, then the title, then the buttons at the end. On an iPad and a Mac it
  read the page first, and on a phone the title last. In a browser the keyboard also stays in a list as a page opens beside it.
- **Glass whose words come or go apart from it is drawn once.** With toned words on it, its shadow and its rim were nearly twice as dark
  meanwhile, as on the search field of a title.
- **The calendar and the wheels of a compact `GlassDatePicker` open and close as Apple's**: they fold out of the middle of their capsule and
  back into it, their foot cutting them off, and closing takes a third of a second instead of a sixth.
- **A search under the title of a bar in a `GlassBarRoom` goes in as the page is scrolled, also without a `controller`**, and under a large title
  it is hidden until the page is pulled down. Without a controller it was always there; `searchStays: true` keeps it so.
- **In a `GlassBarRoom` the bar finds the page's list by itself**, so `GlassNavigationBar.controller` can stay away: the soft edge comes as the
  page goes under the bar, a large title goes up with it, the bar hides, and a tap on the status bar takes the list to its top. Without a
  controller the edge was there from the start, and nothing followed the page.
- **A menu closed while it is still opening goes back as the drop it is**, on its button all the way, as on an iPhone. It turned into a small
  square for a moment, away from its button, and its words came out more strongly before they went.
- **A page can grow out of what stands over a tab bar, and goes back into it**, as a player of what is playing on an iPhone: give the
  `accessory` of a `GlassTabBar` a key and name it in `GlassPageRoute.from`. The glass goes along and draws together on its way.
- **`showGlassSheet` with `from` grows out of what that names, and goes back into it.** It came up from the foot of the screen; only a
  `GlassSheet` round the page did it. Out of what stands over a tab bar a low sheet comes as a drop, as on an iPhone.
- **As a sheet goes back into what it came out of, its glass sets off with what lies on it.** It followed two frames later.
- **What `showGlassSheet` or `showGlassMenu` brings up goes all the way back also when it is closed while it still opens.** It was gone half-way,
  and a sheet that came out of something darkened the page all at once first.
- **On an iPhone and an iPad a bar's buttons turn into others as your page changes them**: Select becomes Done on its glass, a group beside it
  comes out of that glass or goes into it, the words of a `GlassBarStatus` change through each other, and the title glides to its new place.
  They stood there at once. Nothing to do in your app; with no animations they still do.
- **A menu whose row changes the bar folds into what takes its button's place**, as Select in a ··· menu, into Done. The menu was gone at once.
- **What lies on a button that other glass comes out of blurs once on the way, as Apple's does.** Tapped with a finger, a button that stood just
  within its `GlassGroup`'s reach was sharp again for a moment half-way, which looked like a flash.
- **An icon that becomes another one on a bar's button turns into it by itself**, as SF Symbols replace each other. It took a `GlassSwap`.
- **New: `GlassDraggable`**, Flutter's `Draggable` with an iPhone's hold, look and way back: held for half a second it comes off the page, let go
  where nothing takes it, it goes back to its place. In a `GlassContextMenu` the hold opens the menu, and as the finger goes on, the menu
  closes and the thing goes along. A mouse carries it off at once. Near the edge of a list the list moves on under it, as fast as on an iPhone.
- **New: `GlassBoard.menuOf`** gives the cards of a board a menu. A held card opens it, and as the finger goes on, the menu closes and the card
  goes along, as a row in a list does. A right click, Shift+F10 and the menu key open it too, and a screen reader has an action for each row.
- **The colour picker's sheet leaves room under its swatch in a browser too.** Without a safe area the sheet's round corner cut it.
- **On a phone held sideways a `GlassColorWell` opens a sheet with the picker in two columns**, as on an iPhone, and keeps it open as the phone is
  turned. It opened a popover of which half could be seen.
- **New: `GlassSegmentedControl.disabledChildren`**, the segments nobody can choose now. They are grey, and a finger slides past them.
- **A page goes on when the finger has stood still for a moment before it lifts**, up to .13 s, and as far as without that. It stopped dead
  after .04 s, which a browser on a busy phone often takes between the last move and the lift.
- **A `GlassContextMenu` opens when the finger goes after .43 s**, as on an iPhone. From there to half a second it was a tap.
- **A short pull takes a page back only when it is a throw**, of 750 points a second as on an iPhone and an iPad. At 300 a page went back that
  one had only touched sideways.
- **Something carried over a list that moves on is taken by what comes under the finger.** It had to be moved once more there.
- **A screen reader outlines a heading where its words are**: a page's title, those of a list, a board and a sidebar. The outline went round the
  whole page or section.
- **VoiceOver finds a last thing beside an open popover or sheet that closes it**, as on an iPhone. Only the two-finger scrub did.
- **In a bar a menu opens under a finger that rests .18 s on its button**, as on an iPhone, where only what scrolls waits longer to see whether
  the touch is a scroll. It took .33 s there too.
- **A hold in a text field without the keyboard puts the cursor where the finger is**, as on an iPhone. It marked the word, and the next letter
  replaced it.
- **The same word stands at the same height in every part.** Where one of your texts or a row had the same words as a table or an alert, one of
  them could be drawn a point lower, whichever came second. Every line now shares its height evenly above and below its letters, as Apple's
  do. This goes for your own texts under a `GlassHost` too: one with a `height` may stand up to two points higher or lower in its line. A
  style that sets its own `leadingDistribution` keeps it.
- **A tooltip's words, a code field's digits and the second line of a menu's row stand where Apple's do**, and in a browser the words of a
  table with a Mac's sizes too.
- **On a phone and an iPad a large title and the `subtitle` under it stand where Apple's do**, seven points lower. The bar is as high as before, so nothing
  under it moves. On an iPad the two threw an error in a debug build.
- **With larger text a large title grows as Apple's**, up to 60 points at the accessibility sizes, and its `subtitle` to 40. They stopped at 42
  and 13.6. The bar grows with them: `GlassNavigationBar.largeHeightOf` tells by how much.
- **With `titleInRow` a large title over a `subtitle` is 22 points, as Apple's**, so that both fit the row of the buttons. It was 34. A title
  alone still is. A title too long for the row is drawn smaller and the subtitle keeps its size. With larger text both grow by four points at the
  most.
- **In a browser a screen reader hears which row of a menu is checked**, also on an iPhone and an iPad: the value of a `GlassMenuPicker` and a
  `GlassMenuItem` with `checked`. It heard the names alone.
- **A tap beside the words of a row turns a wheel to it**, as on an iPhone: in a `GlassPicker`, a `GlassDateWheel` and a wheel of times. Only the
  words took the tap.
- **`GlassSwapStyle.blur` is for all that lies on a pane of glass**, such as a pill that says something longer: the old blurs away as the new
  clears, and the pane goes over to the new size. With `GlassSwapStyle.fade` both could be read over each other for a moment, and the first
  letters were cut off.

## 1.2.0

- **In a browser, above all on an iPhone, the first menu, sheet, page and tab open without a long pause.** The page stood still for seconds
  there, as a browser prepares a shader when something is first drawn with it. The package needs far fewer shaders now and has them prepared
  while nobody touches the page. In Safari, and in every browser on an iPhone, the page goes on moving meanwhile.
- **Beside something that never rests, the package no longer looks for a quiet moment without end.** In a browser it prepares its shaders while
  nothing moves, and asked for that 20 times a second for as long as a page showed a spinner. Now it asks once a second after a minute, and
  not at all after ten.
- **In a phone's browser a page scrolls and a sheet follows the finger more smoothly.** The outline of a card, the round corners of a sheet and
  some shadows were painted by the processor in every frame. Now the graphics chip draws them. What lies in a card or a sheet has plain round
  corners in a browser, less than half a point off on a card.
- **A page with much on it no longer fails with "Maximum call stack size exceeded"** as it first appears in an iPhone's browser.
- **Memory no longer grows while a page scrolls or animates in a browser.** In an app built with Flutter 3.50 it grew by some 3 MB a second.
- **Glass paints only as far as its shadow can be seen**, on every platform: about half the pixels of a button.
- **A button keeps the keyboard, and a press goes on, as its `GlassBadge` comes or goes.** The button was built anew when a count began or
  ended. In a place of a given size it is also as large with a badge as without.
- **With a Mac's sizes cards, lists and boards show on the white page of an app that gives no `pageColor`.** They were white on it.
- **A toast that came out of a button fades as it goes.** When its time was up it was gone from one frame to the next. One that is told to go
  while it still comes out of its button goes back into it.
- **The Paste menu of a text field no longer stays on the screen.** If a finger beside the field was lifted within the frame in which the menu
  went, the menu's glass stayed over every page, most often in a slow browser. It goes now, also as that finger scrolls. As on iOS, a menu
  that is open goes for good when you scroll the page.
- **New: `GlassLinearGradient`, `GlassRadialGradient`, `GlassSweepGradient`, `GlassRoundedSuperellipseBorder` and `GlassClipRSuperellipse`**,
  for gradients, boxes and pictures of your own. They have the parameters of Flutter's classes without `Glass` in the name. With them an
  iPhone's browser pauses much less and scrolls more smoothly. Outside a browser they are Flutter's own.

## 1.1.0

- **A form in a `GlassList` goes on under an iPhone's keyboard**, in a `GlassSheet` and on a page that ends at the keyboard: its rows shine through
  the keyboard's glass and between its round corners. They stopped there in a line. The field one types in and the last row come over the
  keyboard, as before. A `GlassTable` and a `GlassColumnList` do the same.
- **New: `GlassList.shrinkWrap`**, for a sheet that is no higher than the form on it.
- **New: `RawStatGroup`** round `GlassStat`s that stand beside each other draws their figures in one size. Each shrank to its own tile, so the
  longer figure was the smaller one.
- **New: the skill has a page on painting a widget of your own**, a chart or a dial say, that looks like the package's:
  `liquid-glass-design-ui-screens`.
- **On a sheet a `GlassList` has the sheet's ground.** On a grouped one short of its full height the glass shows between the cards, and in the
  dark the list was black on the sheet's grey.
- **A `GlassSheet` that all but reaches its full height is as at that**, opaque and as wide as the screen, as an iPhone's, by itself or raised by the
  keyboard. It stayed glass, set in from the sides.
- **A `GlassSheet`'s height given as a share is as high as SwiftUI's `.fraction`**: a share of the room above the safe area, which lies under it.
  Such a sheet stands a little higher on a phone, a low one more than a high one, and a little lower in a window without a safe area.
- **The keyboard raises a sheet of several heights that has no full one**, at its highest. Its content was squeezed over the keyboard.
- **The hint of a `GlassComposer` is one line**, cut short where it is too long. At a large size of text it took two, and a short message stood
  over an empty line.
- **A row on a colour or a picture of its own is cut to the card's round corners**, first or last in a `GlassListSection`, a
  `GlassSliverListSection` or a `GlassDisclosure`. Its corners stood out of the card. The separator under it lets the colour through; it was
  a light grey line.
- **A Mac's `GlassMenuPicker` opened with a click goes on from its value** at the first press of Up or Down, as it does opened with Return.
  Down went to the first option and Up to the last.
- **A menu that `showGlassMenu` opens folds back into its widget as it closes**, as a `GlassMenu`'s does. It was gone at once.
- **A `GlassTagInput` has its ring as Tab comes from a tag to the words**, as it does in a browser with a screen reader on. It had only its caret
  there on a phone and an iPad.
- **Right to left a field's words and its hint begin at its edge**, in line with what stands over it. Both began 3 px further in.
- The `semanticLabel` of a `GlassSidebarItem`, a `GlassColumnItem` and a `GlassListRow` is said in place of the row's
  words, as documented. The words and the count were said after it once more.
- **The example of `GlassEditMenu` compiles.**

## 1.0.1

- **Words on clear glass can be read with Reduce Transparency and Increase Contrast**, which make it dark on a light page too: on the button of a
  `GlassMenu` and a `GlassMenuPicker`, on a `GlassUnfold` and on a tip of a `GlassTour` they were black there. A `GlassSheet` of clear glass is
  regular glass then.
- **So they can where clear glass is off** (`GlassSettings(glass: false)`): on a button, a tab bar, a search field, a one-time code, a split button
  and words in a toolbar they were black on dark grey in light mode.
- **A `GlassButtonGroup` of clear glass without its glass shows its words with Increase Contrast.** They were white on a white page.
- **A tap on an iPhone's status bar takes the list in front to its top**: a page's list that has no controller, the one that is a
  `GlassNavigationBar`'s `controller`, and, while a `GlassSheet` is open, the list on it.
- **A `GlassPopover` from a button in a bar grows out of the button's glass and lies over it**, as a menu does. It hung under the button by a
  tail. On a page it points at its button as before.
- **The answers of a `GlassConfirmationDialog` that opens out of a bar's button are right from the start.** They were almost black until it was
  open.
- **A picture before a row's words keeps its proportions** in menus, sidebars, trees, command palettes and suggestions. A square one was
  squashed.
- **A Mac's menu opened with a click marks no row** until the pointer or a key goes to one, also with a screen reader on and from a button
  that shows a `GlassContextMenu`.
- **On an iPad** the sidebar of tabs that lies over the page is lighter in light mode, ends in a clean edge without a shadow on the page, Hide
  Sidebar ends where its places do, and a place in it goes faint under a finger. In the sidebar of a `GlassSplitView` the chosen place is
  named heavier, and the headings and counts are plain grey. A `GlassConfirmationDialog` is wider, a form sheet's shadow is lighter, and page
  dots, the word in a search field in a bar and a menu from a bar are as Apple's.
- **Segments that are as wide as their words, and tabs along the top, are as wide as Apple's.**
- **The half of a `GlassStepper` under a finger shows on a photograph too.**
- **A `GlassTextField` with a Mac's sizes is the white box the fields beside it are.** It was a grey capsule there among a password, a combo box and
  a date in their boxes. One with a `fieldStyle` of its own keeps it, and in a bar it is as high as the keys, as before.
- **The keyboard's ring on a row lies within the row**, with a Mac's sizes: in a list, a table, a sidebar and a `GlassTabBar.rail` it lay on the
  rows beside it, or was cut off by them. In a `GlassBreadcrumb` it touches neither the word nor the chevron, on a `GlassLink` and a `GlassHoverCard`
  not the words, and on a `GlassFileDrop` it takes the place of the dashes.
- **On an iPhone and an iPad the ring lies on nothing a part draws at its edge**: the lines of a `GlassRulerPicker`, the parts of a
  `GlassMeter.parts`, the eye of a password, the words of a link. On a `GlassPicker` it is as wide as the band under the chosen row.
- **The line of a `GlassStepProgress` goes from circle to circle** whatever the steps are called: it stopped where a name under it began. A step's
  number stands in the middle of its circle.
- **A word narrower than its button in a bar stands in its middle**, a B for bold for one: in a `GlassButtonGroup` it stood some points towards the
  start, off the middle of the mark that shows it is on.
- **`GlassPageDots` can be reached with the keyboard while a screen reader is on**, on the web too, and show it.
- **A `GlassTree` on a section's card** has room over its first and under its last row with a Mac's sizes. The chosen row's colour ended at the
  card's edge.
- **Tab goes on from a `GlassSearchField` with an `onClose`**, to its round button and past it. The button went away as the focus came to it
  and gave the focus back, so that Tab never left the field.

## 1.0.0

From this version on nothing is renamed or removed before 2.0. It needs ui_core 3.20.

### Moving from 0.6

Raise the constraint to `^1.0.0` and run `dart fix --apply`: it writes these new names into your code.

| Before | Now |
| --- | --- |
| `destructive` of a `GlassMenuItem`, `GlassCommand`, `GlassAlertAction`, `GlassSwipeAction` and `GlassEditMenuItem` | `isDestructiveAction` |
| `preferred` of a `GlassAlertAction` | `isDefaultAction` |
| `onSelected` of a `GlassMenuItem` and a `GlassCommand` | `onPressed` |
| `error` of `GlassPasswordField` and `GlassOtpField` | `errorText` |
| `selectable` of `GlassCalendar` and `GlassDatePicker` | `selectableDayPredicate` |
| `use24HourFormat` of `GlassCalendar`, `GlassDatePicker` and `GlassDateWheel` | `alwaysUse24HourFormat` |
| `GlassDateWheelMode` | `GlassDatePickerMode` |
| `GlassRuler` and its `major` | `GlassRulerPicker` and `majorEvery` |
| `color` of `GlassApp` and `GlassHost`, the page's | `pageColor` |
| `card` and `shade` of `GlassSheet` | `cardSize` and `barrierColor` |
| `desktopRows` of `GlassSidebar` | gone: put a `GlassSizes.desktop` or `GlassSizes.touch` round the split view where you set it |

Four things are left to you:

- `GlassSplitView.tabs` has no `content` any more. The tab with a list has a page of both:

  ```dart
  detail: GlassSplitPage(content: list, detail: page),
  ```

- The settings of `Glass`, `GlassGroup`, `GlassMenu`, `GlassPopover`, `GlassSearchField` and `GlassUnfold` that were marked internal are
  gone. Take them out where you set one.
- A page has the app's page colour under it now. An app that draws a picture behind all its pages, in `GlassApp.builder` for one, gives
  `GlassApp` a clear `pageColor`, `Color(0x00000000)`, and the picture shows through them as before.
- `GlassScatterChart.onSelected` hands over a `RawChartPointRef`, with the `series` and the `index` it had before. Change the type where you
  wrote it out.

### New

- **`showGlassSheet` brings up a sheet from code** and returns what it was closed with. `showGlassAlert` returns the answer now too: give a
  `GlassAlertAction` a `value`.
- **`showGlassMenu` opens a menu out of any widget**, for one that a shortcut or a key of your own opens, and completes once it closes.
- **`GlassButton.plain` is a button without glass**, for words or a sign inside a page, such as "Show all" over a list.
- **`errorText` says what is wrong under a field**: `GlassTextField`, `GlassNumberField`, `GlassComboBox`, `GlassTagInput`,
  `GlassDatePicker` and `GlassMenuPicker`. A screen reader hears the words as they come, and the field as invalid.
- **`GlassCommand.section` puts the commands of a palette under headings**, also while one types.
- **`GlassApp` takes what other Flutter apps do**: `onGenerateTitle`, `localeResolutionCallback` and `localeListResolutionCallback`,
  `scrollBehavior`, `onGenerateInitialRoutes`, `onNavigationNotification`, `showPerformanceOverlay` and `showSemanticsDebugger`; and
  `GlassApp.router` a router in parts. `GlassHost.scrollBehavior` is new too.
- **`pageColor` of `GlassPageRoute` and `GlassPage`** gives one page a colour of its own, such as the grey under grouped lists.
- **`copyWith`** for `GlassStyle`, `GlassOptics` and `GlassFeel`.
- **A skill for coding agents**, `liquid-glass-design-ui-screens`: which part to use for what, a page to start from, what makes a screen Liquid
  Glass, and a checklist. The README says how to add it to your app.

### Changed

Look at these in your app after the update.

- **Words stand where an iPhone and an iPad have them** in buttons, segments, bars and fields, and those are as high as theirs, a point more
  or less than before. A line of Chinese, Japanese or Arabic no longer makes a button higher.
- **A few more sizes are Apple's now**: the rows of a wheel and of a calendar that opens from a date, a `GlassPopover` with one line of words,
  the room between the words and the answers of an alert and a confirmation dialog, and that round a narrow sign in a bar (see
  `GlassBarItem.icon`).
- **Clear glass stays light under white words**, as Apple's does. In dark mode it got darker under them over a bright picture. Where white
  words lie over one, lay a dark layer between the picture and the glass, black at 35 percent as Apple's guidelines ask.
- **The command palette is a panel on an iPad and a Mac**, at most 480 points high however long the window is, and keeps its height while one
  types. On a phone it is as before.
- **With Reduce Motion a page comes in from the side and goes back there**, as on an iPhone, and only the buttons of its bars fade. It faded in
  whole. Without animations it is there at once.

### Fixed

- **A page that comes in covers the one before it**, also where it has no background of its own: the app's page colour comes with it. The old page
  showed through until the new one stood still.
- **A page of cards takes far less work to draw as it scrolls.** The soft shadow under a `GlassCard` and under a search field in a page was
  blurred anew in every frame. Parts that can fade, such as a disclosure or a menu picker, have a layer of their own only while they do.
- **A page with a field on it scrolls much faster on phones like the Pixel.** The grey of a `GlassSearchField`'s placeholder where it isn't glass
  (`GlassSettings(glass: false)`), and of a filled `GlassTextField` on a page or a card, took a copy of the screen in every frame. It looks as
  before. For a filled field straight on the page, tell the page's colour with `GlassApp.pageColor`.
- **A finger that slides along a tab bar or a segmented control chooses what it is over when it lets go**, as on an iPhone, wherever it took
  hold. It could end on one tab and get the one beside it.
- **A menu in a bar opens under a finger that rests on its button**, as on an iPhone, and the finger goes on to a row and chooses it by letting
  go. So does the menu of a `GlassSplitButton`. They opened only once the finger left.
- **A sheet stays with the finger that pulls it**, on the way up past the middle and down from the full height, and one that fills the screen
  no longer grows as it is touched.
- **A wheel let go of gently stays at the row it stands at.** A slow flick carried it several rows further.
- **A slider keeps up with a value that the app moves**, such as a song's place. Its knob came after it on a spring.
- **What lies on glass stands out from it over any page**, by the same step as on an iPhone: the answers of an alert and a confirmation dialog, a
  card on a sheet or in a sidebar, and on a sheet or a popover a grey button without glass (`GlassSettings(glass: false)`). They were too pale
  over some pages.
- **A sheet, an alert, a command palette and a menu that a function opens look like the page that opened them**: they have the brightness,
  accent and style of the `GlassHost` round it. They had the app's. And on a page with a `Navigator` of its own they turn dark with the app
  while they are open.
- **A field's placeholder stands where the words will**, also with a `textAlign` of the end or the middle. It stood at the start.
- **A chart of nothing but zeros starts at zero**, such as a week with no entries yet. It ran from -1 to 1. A line whose `includesZero` is false
  still has room on both sides.
- **The action of a toast stands on the line of its message**, in Arabic too, and whatever the size of an `actionWidget`.
- A button in the app's accent that is off keeps a trace of its colour.
- A `GlassSwitch` loses its colour as fast as an iPhone's, and the light on the close button of a search goes out as the search closes.
- A confirmation dialog stands as far from the edge of the screen as an iPhone's.
- An iPhone's Reduce Motion reaches `GlassComposer`, `GlassPasswordField`, `GlassComboBox` and `GlassTagInput` too.
- Where a device shows no animations, the title of a `GlassTable`'s column has its colour back at once as you let go of it.
- The buttons of a `GlassRadioGroup` follow its `brightness`, not only its question.

## 0.6.2

- **The glass on a held tab is whole in every `GlassTabBar`.** A bar with a `search`, with an `accessory` or one that `shrinksOnScroll` cut it
  flat at the bar's edges. Now it stands over them as in any other bar, also while the bar shrinks under the finger.
- **A `GlassBadge` on a tab stays a whole circle** while the tab is held and while the glass passes over it, and keeps its place as on an
  iPhone while the sign and the name grow. It grew with them into the rim of the glass, which bent it, and with `GlassStyle.ice` its top was
  cut off.
- **On an iPhone and an iPad the words beside a `GlassCheckbox` and a `GlassRadio`, and the question of a `GlassRadioGroup`, are as large as
  the words round them**: 17 points at the regular size, where they were a Mac's 13. The box and the circle grow with them, from 16 to 22
  points, and a chosen one has the page's accent and not a Mac's blue. With a Mac's sizes nothing changes, and `GlassSizes.desktop` round
  them keeps those anywhere.
- **The buttons of a `GlassRadioGroup` go under its question where they don't fit beside it**, and side by side they go on in another line.
  They ran out of the page before.

## 0.6.1

- **`GlassStyle.soapBubble` is as clear as Apple's glass wherever words lie on it.** A sheet, a menu, a popover and an alert let less of the
  page through than with the default style, and in dark mode over a bright page a button or a bar showed a dark plate that ended inside its
  rim. Words on it have the default style's colours now. A `GlassStyle` of your own without `GlassOptics.milk` gets this too.
- **With a Mac's sizes a `GlassSheet` stands in the middle of the window**, whatever its height, as a Mac's sheet does. A low one stood too far
  down, most of all in a high window.

## 0.6.0

It needs ui_core 3.18.

- **With a Mac's sizes cards look as in a Mac's window**: a `GlassListSection`, a `GlassCard` and a `GlassBoard`'s cards are a light grey on a
  white page and a step lighter than a window's dark grey in dark mode, where they were an iPhone's and all but vanished. On a page you make
  grey they are white. Tell the page's colour with `GlassHost.color` or `GlassApp.color`, `Color(0xFF1E1E1E)` for a Mac's dark window.
- **With a Mac's sizes a list's card is a form of the Mac's**: its rows are 38 points high, and a `GlassSwitch` in one is the small switch of a
  Mac's settings, 36 by 16. Lists in a column, sidebars and tables keep their rows of 32, and a switch outside a card its size.
- **A toast is as wide as its words need and stands in the middle of the page**: up to its greatest width it stretched before, with a hole
  between two short words and Undo, and beside a `GlassSplitView`'s sidebar or a `GlassInspector` it stood in the middle of the window.
- **Words beside a `GlassCheckCircle` begin where they do beside a picture** in a `GlassListRow`, on an iPhone and an iPad: they stood 12
  points further in, as the circle's room for a finger pushed them.
- **`GlassComposer.margin` sets the room round the composer**: with `EdgeInsets.zero` on a page that has its margin already, the field begins
  and ends where the messages do. Without it the composer keeps Messages' room from the sides of the screen, as before.
- **Five examples in the API docs compile again**: `GlassTour`, `GlassStepProgress`, `GlassTimeline` and its entry, and `GlassRefreshControl`
  used names that are gone.
- **A `GlassBoard`'s cards show on a grey page**: on a grouped list's grey they had the page's own colour on an iPhone and an iPad.
- **A calendar offers stretches of days by their names**: with `GlassCalendar.range(namedRanges:)` "Last 7 days" or "This month" is one tap away,
  and the one with the days chosen is marked. The names stand beside the days where there is room, and in a row over them on a phone.
- **`GlassTabBar.onChosenAgain` tells when the chosen tab is pressed once more**: bring its page back to the top, or to its first page.
- **A screen reader hears a control's name once** where its `GlassTooltip` says the same: in a browser it heard it twice. While a tooltip shows,
  its words are no longer on the page a second time.
- **A screen reader reaches a menu that opens on a sheet or in a popover**: a `GlassMenu` or `GlassMenuPicker` there opened, but its rows
  weren't heard and couldn't be chosen. And once a menu closes, the page is heard again at once, not only after the glass has gone back.
- **A badge on the chosen tab stays whole when the tab bar shrinks to a circle.** The circle's edge cut it off.
- **In a browser ⌘, ⇧, ⌥ and ⌃ show from the start**, in your own typeface and in a code block too. They were empty boxes until the browser had
  fetched a font for them.

## 0.5.0

It needs ui_core 3.17.

- **A mouse doesn't pull a page back from its edge**: a `GlassPageRoute` goes back under a finger, a pen or a trackpad there, and for a mouse
  it has the back button. If your app lets a mouse drag its lists (`ScrollBehavior.dragDevices`), it takes the page back too.
- **A tab bar stays in its place as a page comes over its own, as an iPhone's does**: it no longer slides away with its page. It fades where it
  stands, and on the way back it is there from the first moment, over both pages and ready for a tap, under a finger too. An opened page that has
  the bar as well keeps it still. To keep one bar on all pages, lay it over a `Navigator` of theirs; `GlassTabBar` shows how.
- **What a page opens goes over a tab bar that lies over its `Navigator`**, as on an iPhone: a menu, a popover, a confirmation, a sheet, a tooltip,
  an alert and the command palette. They lay under the bar before. They keep the look, the reading direction and the text size of their page. An
  alert and the palette are in the outermost `Navigator` then, so what you put in an alert's `content` finds only what your app provides above
  that one.
- **On a Mac a right-click in a field or on words that can be selected opens a Mac's menu at the pointer** (`GlassEditMenu`), the one a
  context menu opens, with the rows AppKit gives the same text. Look Up, Search Web, Cut Copy Paste and Share stand in groups of their
  own; Cut, Copy and Paste are always there, grey where they can do nothing; words that can only be selected have Copy alone, and a field
  of hidden words has Cut, Copy, Paste, Delete and Select All. The rows are words alone, as from macOS 27 on. Elsewhere Select All is left out, as AppKit leaves it out. Arrows, Return
  and Escape go through it, and the field keeps its focus and its selection.
- It goes by the parts' sizes (`GlassSizes`), as the other parts do, not by the platform: an app that presents as an iPhone at a Mac's
  sizes got an iPhone's capsule. A finger keeps the capsule. On an iPad a mouse opens the whole menu at once at the pointer, as iPadOS
  makes its edit menu a context menu for a secondary click; on an iPhone a mouse is a finger.
- **With a Mac's sizes a page's bar stands in a low or a narrow window as in any other.** It had the room a phone on its side keeps over its
  buttons, 14 points further down, and in a sidebar's head too; in the image viewer its title lay on the picture.
- In a Mac's menus the words, the check and the keys stand a little lower in their rows, as in Apple's, whatever the typeface.
- **Off glass (`GlassSettings(glass: false)`) a button has Apple's own face, `.bordered` or `.borderedProminent`.** On an iPhone and an iPad a
  light grey, dark in dark mode, with its words in the accent; on a Mac a grey with near-black or near-white words; in a colour of its own
  that colour with white words. Held and off as Apple's. It had the colours of glass with Reduce Transparency. Apple's grey lets the page
  through; this one is opaque, so that its words read over a photograph too, and has the tone Apple's has where it lies: on a card, on a
  list's card, in a sidebar and on a page of the colour you give a `GlassHost`. With Reduce Transparency alone a button keeps the face it
  had.
- **Off glass a button on a Mac's page has the size and the corners of Apple's there too**: a small, a medium and a large one are 20, 24 and
  28 points high, the first two with slightly round corners. A round button is drawn smaller than the room it takes, on an iPhone as well;
  the whole room still answers. On glass, in a bar and with a `shape` or a `diameter` of your own they stay as they are.
- Off glass a button in a colour of its own, in a bar too, is as deep as that colour: it was made deeper before. Someone who asks for more
  contrast still gets the deeper tone.
- **A finger slid off a bar's button lets go 25 points past its edge**, as Apple's bar buttons do, in a sidebar's head too; a page's buttons
  keep 70, and a mouse lets go where it leaves the button.
- **A `GlassToolbarSearch` on a phone opens as one with the keyboard**, and so does the page with it: it calls `onOpenChanged` as the keyboard sets
  off, no more than a moment after the tap. The page set off first before, and stood still on its way while the phone brought its keyboard up.
- **A finger that goes on past the end of a long menu chooses nothing.** Lifted beyond the menu's edge it chose a row that was scrolled out of
  sight.
- Small glass that moves over a page at rest keeps no picture of the places it has been.
- **Tab brings what it goes to into view, whichever way the page was scrolled away from it.** After a turn of the wheel the keyboard could be on a
  control above the view, out of sight.
- **The time and the battery at the top of an iPhone can be read on a dark page of a phone in light mode**, and the other way round: the app tells
  iOS which mode its page is in. An `AnnotatedRegion` of your own keeps the last word.
- **Figures the parts write themselves stand in the reader's digits everywhere**, as in Arabic: the rest of an avatar group, a colour picker's
  values, and what a screen reader hears of a gauge, a progress bar, a stepper and a ruler. Dates, times, codes and numbers can be typed in those
  digits, and counts have their marks: 1,284.

### Seven larger parts

Each has an iPhone's or an iPad's form and a Mac's, and works with a finger, a mouse, the keyboard and a screen reader.

- **`GlassSlideToConfirm` and `GlassHoldToConfirm` are for a step that should not happen by accident:** a payment, ending something for everyone. A
  knob of glass is slid to the end of its track, as an iPhone's alarm is stopped, or a button is held until it is full. `onConfirm` may take its time:
  the part shows the work, then a check, or goes back where it fails.
- **`GlassThumbnail` and `showGlassImageViewer` open a picture out of its small one,** as Photos does: turn, zoom, pull it away. The bars are glass
  and go at a tap; your own buttons stand at the foot on a phone and in the bar at the top elsewhere.
- **`GlassMentions` finds people after an @ and commands after a /** in a text field. The list opens at that line, and what is chosen stands in the text
  as one piece in the accent.
- **A text field can say how the text could go on:** `suggestion` on `GlassTextField` and `GlassComposer`, in Apple's grey for predictions. Tab takes it, and
  a finger has a small key behind the words.
- **`GlassMeter.parts` is a meter with several colours,** as an iPhone's storage: point at a part or its name to see how much it takes.
- **Rows of a `GlassTable` can open:** give a row a `detail`, `expanded` and `onExpansionChanged`. The arrow opens it, and so do the arrow keys.
- **`GlassBoard` shows columns of cards that move,** as Reminders shows a list as columns: drag a card, or pick it up with Space and move it with the
  arrow keys.

### Small parts for chats and agents

Each works in any app, alone, and with a finger, a mouse and the keyboard. Only the way back of a followed list is of glass; the others are content.

- **`GlassSwap` turns one thing into another where it stands:** "Copy" into "Copied" by crossing, as SwiftUI changes a text, the letters they share
  as dark as before; with `.symbol` one icon into the next, the old one shrinking to half its size and the new one growing from there, as SF Symbols
  replace each other. What stands beside it follows its width.
- **`GlassCounter` rolls a number to its new value,** as SwiftUI's numeric text does: only the digits that change, the first of them first, up when it
  grows and down when it falls. A unit changes as a whole, and "15 h 45 m" begins at the right where sentences do. `stagger` is how much later each
  digit sets out than the one before it.
- **`GlassAnimatedRows` lets rows come, go and change places** as its list changes, on the spring of iOS's lists: a new row fades in where it will
  stand while the rows under it glide down off it. With `background`, the colour of the card they lie on, a row that changes places covers those
  it passes.
- **`GlassFollowEnd` keeps a list at its newest row** until the reader scrolls away, and then shows a round key of glass that leads back, with the number of
  new rows on it where the app counts them. With `keepInView` a long answer doesn't push its question out of the view; `alignment` puts the key at
  a side.
- **`GlassArrivingText` shows text that comes in pieces,** each word clearing out of a blur where it stands.
- **`GlassWorkMark` says where a piece of work stands:** waiting, at work, needing its reader, paused, done or failed, each with a shape of its own.
- **`GlassCodeBlock` shows code and, with `.lines`, a change to review:** added rows on green with a plus, removed ones on red with a minus, and a key
  that copies what is left. Lines wider than it are a stop for Tab and scroll with the arrow keys.
- **`GlassSoundBars` shows sound as bars,** played, with a place to play from, or as it is recorded.

## 0.4.2

- Memory no longer grows while a page scrolls or animates.

## 0.4.1

- **A large title can stand in the row of the buttons**, as in the App Store and Music on an iPhone: `titleInRow: true` beside `large: true` on
  a `GlassNavigationBar`. The page starts a title's height further up. Once the page leaves its top the large title fades where it stands and
  the small one comes in the middle, or at the start beside three buttons. A title too long for the room before the buttons gets smaller, and
  is cut short after that.
- `GlassStat` takes a `padding`, as `GlassCard` does.
- A menu with a red row takes that row along as it closes: its name no longer stands on the page for a moment after the menu has gone.
- The chosen tab keeps the accent, or the colour you give it, over any page, as an iPhone's does: it no longer gets darker or lighter over a photo, unless someone asks for more contrast.
- White words lie on the accent itself, as Apple's, where it was made darker for them: a `GlassToggleGroup`'s, a chosen row of a `GlassTree`, the send key of a `GlassComposer`. A phone's tags and suggestions, a Mac's menus and their shortcuts have Apple's own tones too. More contrast still makes them darker.
- A slider and a range slider run on from a slow throw too, and when the finger rests a moment before it leaves, as an iPhone's do.
- The menu of a bar's button lies over the bar, as an iPhone's: level with the button at the top of the screen, down to the safe area's edge at the foot, and a little past the button at its side.
- **The field of a `GlassSearchTab.field` goes up with the keyboard by itself**, 8 points over it and from one side of the screen to the other. The bar stays at the foot, so the tabs are there again as soon as the search is closed. If your app lifts the bar with the keyboard, take that out for this look. Where it stays in, or your page ends at the keyboard, the bar sees that it has moved and the field stays in its row: it isn't lifted twice.
- **What scrolls under a bar at the top looks as it does on an iPhone**: its colours spread over the band and out to the sides of the screen, its words melt away, and the band ends with a fine line. Less of the page is drawn for it than before.
- **A bar button's icon that is a picture and still has to load as its page opens for the first time** joins the others as soon as it is there. Until now its place stayed empty until the page change was over.
- **A `GlassListRow` that opens a page belongs to that page's movement, as an iPhone's does**: it turns grey as the page comes in, stays grey
  under it, and pales as the page goes back, under a finger too, so you see where you came from. Your app has nothing to do for it. A
  finger greys a row only once it has rested a moment, and no longer once it moves away, so a list that scrolls doesn't flicker; a mouse
  does at once.
- **The back button, and any bar button that only one of two pages has, comes and goes when an iPhone's does**: a little after the new page
  has set off, instead of at once, and on the way back it has faded before the old page is gone.
- **A held bar button keeps its sign, as an iPhone's does**: the finger's light washes it a little, where it nearly faded out before. The
  search beside a tab bar goes the other way, as Apple's: its lens all but fades while a finger holds it.
- **Bar buttons side by side flow together while a finger holds one of them, as an iPhone's do**: the held piece of glass grows up to its
  neighbour and becomes one shape with it, and they part again once it is let go.
- **The lens of a tab bar's search is as large as an iPhone's**, and stays so in the circle of a bar that has shrunk, where it was a quarter
  smaller. An icon and its name lie a point further apart.
- **A sheet of a grouped list that a finger pulls down from its full height turns from grey into glass as an iPhone's does**: the grey is gone
  in one picture as the finger crosses the middle, and in half the time when it is thrown down.
- **What lies on a sheet short of its full height is a little smaller, as an iPhone's is**: 4 % where the glass stands clear of the sides,
  its grabber too, and it grows with the sheet to its own size.
- **A sheet with heights in points comes out up to 16 points lower on a phone**, as high as an iPhone's with the same numbers: 610 instead
  of 626 for one of 600, 264 instead of 266 for one of 240. A sheet as high as what lies on it is 4 % lower too.
- The cards of a grouped list on such a sheet are as light as an iPhone's, and so are their lines, their grey values and their chevrons, light
  and dark. A row's `badge` has the subtitle's grey, as Apple's.
- **Clear glass follows `tintAmount` as an iPhone's follows its slider**: towards the clear end the page shows through it sharper, towards the
  tinted end only as soft colours. Until now it stayed as it was.
- The menu at a caret offers Select, the word there, before Select All, as an iPhone's does. On an iPhone the menu and the selection's knobs
  are there again after both; after Select All they stayed away.
- Under its submenu a `GlassMenu` draws back towards its button and stays level with it there, as an iPhone's and an iPad's do; it drew back
  on both sides. A submenu of a menu over its button ends a little higher than that menu.
- A stepper over a picture lets as much of it through as an iPhone's does, and its minus and plus are as thick.
- The hint in an empty field of glass has the grey of every other hint, as Apple's; it was much darker.
- The keyboard of a search field starts with a capital, as an iPhone's search does.
- An icon as wide as its place no longer draws a line across the circle of a tab bar that has shrunk.
- **Pulling a list down to refresh no longer throws where your app shows something else in the list's place meanwhile**, a loading page, say.
  If another list comes there, it is held down until the refresh is done.
- **A part that your app takes away while a finger is on it no longer throws**: a row with swipe actions, a menu's button, a chart, a rating, a
  ruler.
- **Nothing moves on unseen.** After a tab, a switch, a segment, a menu, a sheet or a page has come to rest, the package stops drawing as soon
  as less than a third of a pixel is left to go. The lens of a tab bar or a switch, chosen by your app, asked for frames for almost two
  seconds until now, though nothing was to be seen after .6 to 1.2.
- **The first scroll under a bar, and the first menu, sheet, page and switch of an app on an iPhone, an iPad or a Mac**: the graphics programs
  they need are made ready right after the first page has shown, while nobody does anything, and no longer in the middle of that movement.
- A page change draws less: a page that slides in or back takes the blurred edge under its bar along, instead of blurring it anew in every frame.
- **A page with a search field scrolls more smoothly on a phone** while the field goes under the bar at the top: its glass is drawn once for each
  frame there, not twice.

## 0.4.0

It needs ui_core 3.13.

### One part's own glass

- **`GlassSettings` gives one part, a bar or a screen settings of its own: a style, a tint amount, or no glass at all** (`glass: false`).
  Each that it leaves null is as around it, and an inner one goes first. It starts no page, so the glass in it still sees all of the page,
  and a `GlassScope` hands its style and its tint amount to its page through it.
- Off glass, a part has the colours of glass with Reduce Transparency, opaque, with its chosen place and its press. It takes no picture of
  the page, so it costs less: a tab bar off glass takes none a frame, where one of glass takes three. A button in a bar or a sidebar's
  head, a menu's too, has no background, as Apple's `hidesSharedBackground` leaves it; one in a colour of its own keeps that, flat, as
  deep as its sign needs. A sidebar keeps a grey of its own beside the page.
- Glass in another style than the rest of its page takes no picture of its own: all glass on a page shares the same three, and they are
  larger where a style frosts more.
- In a `GlassGroup` glass of other settings stands apart, as clear glass does beside regular glass; the glass of a union takes the first
  one's settings. Changed while the page stands, the glass fades from the old look into the new one.

### Bars

- **A `GlassToggleGroup` in a bar lies on the bar's glass, as Apple's toggles do.** Each that is on has a disc of the accent of its own; it was a
  trough on the glass, with places of one width. Those the bar has no room for go into its menu, marked where they are on. It keeps the
  trough where it has a `trackColor`.
- **A `GlassBarItem` that is `selected` lies on a disc inside its glass** on an iPhone and an iPad, also where it is alone. In the dark its
  sign is dark there, on a lighter accent, as Apple's icons are. On a Mac it is in the accent itself, and comes and goes at once.
- Held down, a button that is on keeps its sign and lets the glass through its disc. Under a mouse on a Mac one of a group that is on, and a
  toggle, has a darker disc in light mode and a lighter one in dark mode, as Apple's.
- The glass shines through that disc: over a grey page it is a little darker than the accent in light mode, and lighter in dark mode,
  as Apple's.
- **On an iPad a `GlassToolbar` is as Apple's there:** its glass 44 points high, 10 from the sides and on the safe area's edge; it was 48, 28
  and 6 into the safe area, as on a phone. Buttons, words, menus and the search in it are as large as in the bar at the top. A
  `GlassKeyboardToolbar` is 44 high there too, 20 from the sides.
- **A finger finds all 48 points of a `GlassSegmentedControl` in a bar.** Where the buttons beside it are 44 high, as at the top of an iPhone and in
  both bars of an iPad, a tap on its upper or lower 2 points did nothing.
- What is higher than a `GlassToolbar`'s glass reaches over and under its line, and the buttons beside it keep their place; it pushed them up.
- On a Mac a `GlassBarStatus` is as high as the keys beside it.
- Words that share a `GlassButtonGroup`'s glass on an iPhone or iPad stand as close to its ends and to each other as icons do, as Apple's: 8
  points beside them and 9 along the bottom of an iPhone, for 12.5 and 11.5. A word alone on its glass keeps those.
- A `GlassBarStatus` between a `GlassToolbar`'s only two spacers stands in the middle of the bar, whatever is at its ends.
- **Icons in a bar are as large as Apple's on an iPhone and an iPad,** 26 points for 24. The buttons are where they were.
- A button whose words have no room in a `GlassToolbar` goes into ··· whole. The last one stayed, its words cut; now ··· stands alone where no
  button fits.
- In a full `GlassToolbar` a `GlassBarSpacer` leaves its neighbours as far apart as two groups without one, 12 points; the menu of what doesn't
  fit could touch the next button.
- A bar's soft edge also shows a little of what lies around it, as on iOS.

### Controls

- **A press slides off a button as on iOS.** A finger keeps a button pressed until it is 70 points past the button's edge, and the button
  acts where the finger lifts nearer than that. Slid further, nothing happens; back within, it is pressed again. Rows, an alert's answers
  and other parts that lie side by side with their kind are let go at their own edge, so that a press slid on to the next one chooses
  neither. A mouse or a trackpad lets go as it leaves the part, on an iPad as on a Mac. A list that scrolls, a sheet that is pulled and a
  menu that opens under the finger still take it as before.
- In a browser on a phone the Return of the keyboard on the screen begins a new line in a `GlassComposer`, as in an app. It sent the message.
- **A `GlassToggleGroup` on a page with a Mac's sizes is a Mac's control:** neighbours that are on lie on one shape up to the trough's edge, with
  a line between them, and hairlines stand between those that are off. Each place is as wide as its own words, which are of one weight, and what
  is turned on is there at once. Held, a place is darker in light mode and lighter in dark mode, and its words stay; they
  went grey.
- A `GlassSegmentedControl` on a page with a Mac's sizes has 14 points beside its widest words, as SwiftUI's; it had 15.

### Navigation

- On a desktop Tab comes to `GlassSplitView`'s Hide Sidebar first, where it stands. It came last, after the page.
- A sidebar's chosen place is grey again once Shift+Tab goes on from it to a button of the sidebar's head or to Hide Sidebar. It stayed in the
  accent, as if it had the keyboard still.
- A sidebar's chosen place no longer turns to the accent when a menu or popover that a touch or a click opened shuts and gives the keyboard
  back to the sidebar, as it did on an iPad. Only the keys, or a press in the sidebar, bring it there.
- While you hold a page that came out of a card, the bar's title goes over into the one beneath by how small the page is. It used to stay as
  strong as it was.
- **Tab goes through the bar, the page from top to bottom, and then what is at its foot,** and Shift+Tab the same way back, also once the page
  has scrolled under its bars, right to left, and in a sheet or a popover with a bar over its list. It went by where things lay on the screen,
  so what had gone under a bar came between the bar's buttons. `GlassHost` and `GlassApp` do it for every page, and an app writes nothing
  for it. A `FocusTraversalGroup` of an app's own round a page with its bars takes a `GlassTraversalPolicy`.

### Popovers

- **A `GlassPopover` taller than the room there is scrolls inside its glass,** as on a phone on its side with its keyboard up: the field
  typed in stays in view, and what is under it is a scroll away. It ran off its foot, out of reach. A list in it fills the room and
  scrolls by itself, as it did. With the keyboard up and little room over and under what it points at, it stands beside it where there
  is more; without one only where what it holds would run off. Where it has room it is as it was, to the pixel.
- **`showGlassCommandPalette` keeps its field and at least one whole command over the keyboard.** Where there is no room for them under the
  bar's row, it rises over the row, then comes closer to the keyboard. At 800 × 360 with the keyboard up no command showed.

### Words

- **With a Mac's sizes the words of a page, its cards, lists, tables, forms and controls are 85 % of black or white,** as macOS draws them; they
  were black or white. On glass, on a bar's buttons, in a sidebar and an alert they stay so, and everywhere with more contrast. An iPhone's
  and an iPad's are as they were.
- A label under a chart's number axis that would reach the next line, or the plot's end, is cut short of it with "…", as Apple's. Large text
  wrote each over the next, and the last one was left out.

## 0.3.0

Bars do what iOS 26's do: their buttons fold into a menu, a tab bar gets small as its page scrolls, a search opens over the keyboard, and the
buttons of one page become the next page's. Glass can come out of other glass and turn into it. There are twelve new parts, most of them for
forms, and the amount of tint is a setting, as in Apple's.

### Coming from 0.2

- `GlassStyle.crystal`, `GlassOptics.dispersion` and `GlassOptics.iridescence` are gone. For clearer glass set a `tintAmount` towards -1.
- `GlassStyle.ice` and `GlassStyle.soapBubble` look different. Ice is milky and matt, light in light mode and grey in the dark, with a soft glow at its
  rim. Soap bubble is thin and clear, and its film's colours show only along the rim while it is pressed. The chosen tab is in the app's accent
  on both. An optics of your own can use `milk`, `rimSoftness` and `rimFilm`.
- Clear glass gets darker under white words over a bright page, so that they read well. Over dark pictures give it `Brightness.dark`:
  black words stay black, as on Apple's.
- A `GlassFab` given a `diameter` of its own has actions in step with it: give `actionDiameter` too to keep them as they were.
- A list, a pager or anything else that is dragged takes a finger once it has gone 10 points, as on an iPhone, and stays that far behind it. It
  took 18, and lost up to 3.5 more after each rest of the finger. Up to 10 points a finger is a tap or a hold. An Android phone keeps the number
  it tells, and a `MediaQuery` of the app's own inside `builder` can set another in its `gestureSettings`.
- The knob of a `GlassSlider` or a `GlassRangeSlider` with a `step` rests only on its steps, under a finger and a mouse too, as Apple's: it jumps
  from one to the next, and `onChanged` hears only of those. It rested anywhere, and only the keys went by steps. A slider that is to stay free
  leaves `step` out, or has a smaller one. Where the last step falls short of `max` the line ends at that step.
- `GlassBouncingScrollPhysics` extends `ScrollPhysics`, not Flutter's `BouncingScrollPhysics`, which can't be told to lose nothing. Code that asks
  whether a list's physics are `BouncingScrollPhysics` has to ask for both.
- `GlassPagination` is glass, 44 high (36 with a Mac's sizes). With an iPad's or a Mac's sizes its pages are places on a capsule of
  glass, the page shown a drop that goes where you touch, and the capsule keeps its width as the numbers turn over in it; a touch on "…" steps
  a few pages that way, and where the steps don't fit the places stand alone. On a phone, and where the places don't fit, "3 of 20" opens a
  menu of every page, so it needs an `Overlay` above it, as a `GlassApp` has. The keys take the places as one stop: the arrows go a page
  back or on, Home and End to the ends.
- It needs ui_core 3.11.

### Bars

- **Buttons that don't fit go into a ··· menu.** `GlassBarItem.priority` says which go first; of two alike the later one does. The menu
  lists them in the bar's order, then the rows of `GlassButtonGroup.overflow`. At the top ··· is the last button of its group, in a
  `GlassToolbar` it has a circle of its own, and with a Mac's sizes it is ». A group with a `GlassBarItem.menu` puts them into that menu. The
  title makes room for the buttons, and a screen reader still reads it where it is gone.
- **A tab bar can get small as its page scrolls.** Set `GlassTabBar.shrinksOnScroll` and give it the page's `controller`: scrolled down, the
  bar becomes a circle of the chosen tab, and at the top of the page, or with a tap, it is whole again. With `backOnScrollUp` it comes
  back as soon as the page is scrolled up. `accessory` is a strip over the bar, as a player, that comes down into the small bar's row, and
  `search` is a search tab at its end, which `GlassSearchTab.field` opens into a field.
- **A `GlassTabBar.strip` whose tabs don't fit comes in pages**, as an iPad's: a chevron at each end turns the page, the next one starting
  at the first tab left out and the last filled back from the end, and the page with the chosen tab comes up. Narrower than 600 points it
  has the room it is given. Its `search` is a search tab at its end, on every page. `GlassSidebar.tabs(header:)` is a large title over the places.
- A tab view's sidebar's section headings stand 36 in, as an iPad's, 16 into the places' capsules (they were 32).
- **`GlassNavigationBar.hidesOnScroll`** lets the bar at the top go while its page scrolls down. It comes back with a scroll up, or only at the
  top without `backOnScrollUp`.
- **`GlassToolbarSearch`** is a search among the buttons of a `GlassToolbar`, as a field or with `.button` as a round button. It goes up with
  the keyboard as one field, with a button beside it that ends the search. `GlassNavigationBar.shown` takes the title away meanwhile. On an iPad
  and a Mac put it last into `GlassNavigationBar.trailing`: it stays there. On an iPad its round button lies on one glass with the group before
  it, and the two part as the search opens; a `GlassBarSpacer` between them keeps them apart.
- **`GlassNavigationBar.search`** puts a search under the title, as Mail has it. Under a small title it is there at first and goes in as the
  page is scrolled, under a large one a pull on the page brings it out, and `searchStays` keeps it there. Used, it goes up into the bar's
  place. On a Mac it stands at the bar's end. With `searchInMiddle` it fills the middle of an iPad's bar.
- A search can have `scopes`, the places to search in, and `tokens`, small plates before the words for what it searches by that isn't typed.
- `GlassBarRoom` lays a `GlassNavigationBar` over a page and tells the page how far down it starts, also while the bar or its search goes.
- **The buttons stay in their places as a `GlassPageRoute` brings the next page in**, and their glass becomes that page's. A button on both
  pages keeps its sign; `GlassBarItem.tag` makes one of two that look different, as Edit and Done. On a Mac and with Reduce Motion they
  change with their page.
- On its way in or out a `GlassPageRoute` has the screen's round corners, on phones that tell them: those with Android 12 or later. The README
  shows how an app gives them on an iPhone.
- A bar's soft edge comes in over the first 6 points of the page that go under it, as on iOS (it was 8). Under a bar that hides on scroll
  it comes only with what goes under the bar: none while a large title folds or the bar goes, as the page follows them, and none once the
  bar has gone.
- On an iPad the edge under a bar ends 10 points under the buttons, as on iOS. It ended 20 under them.
- **`GlassNavigationBar.scrollEdgeStyle`** takes `GlassScrollEdgeStyle.soft`, Apple's soft edge: a veil of the page's own colour that
  thins out on past the bar's foot, with no line where it ends, and nothing over a black page in the dark. `hard`, what an iPhone shows by
  itself, stays the default.
- Under a hard edge the page's colours stay strong, as on iOS. They were greyer.
- A bar that `hidesOnScroll` can have a `search` under its title, as on iOS: as the page is scrolled the search goes in first and the bar
  after it, and the bar comes back without it. With `searchStays` the search goes up with the bar to just under the status bar and stays:
  flat and grey on its way, and glass once it is there.
- `GlassNavigationBar.subtitle` stands under a large title too, and the bar is a line higher for it, as on iOS.
- A subtitle too long for its room under a small title starts where the title does and is cut short before the buttons, as on iOS. One that
  fits stays in the middle.
- A `GlassBadge` round the icon of a `GlassBarItem` stands on the corner of the button's place on the glass, as on iOS. It stood on the icon's
  corner, so in an app that has one it moves up and out. In the bar's ··· menu the button's row has its icon without the badge.
- **A `GlassSegmentedControl` in a bar is a pane of the bar's glass**, as on iOS and macOS: 48 high, 36 with a Mac's sizes, without a trough, and
  the chosen segment lies on a grey mark. It was a grey trough with a white mark. On an iPhone and an iPad its words are 15 points there and
  keep that size with larger text, as a tab bar's do. Under a mouse on a Mac the pane grows by 2.6 points and its lens less than under a finger,
  so that a gap stays beside the next buttons.
- `GlassBadge.dot` is a red dot without a count, and `GlassBadge.semanticLabel` is what a screen reader hears of a badge, as "3 unread".

### Glass

- `Glass`, `GlassButton` and `GlassButton.round` take `from`, the key of the glass in their `GlassGroup` they come out of and go back into.
  Where that glass goes as the new one comes, the one turns into the other. For someone who asks for less motion nothing crosses the page.
- A `GlassSheet` can grow out of what asked for it and go back into it, as iOS's zoom does: `from` takes the key of a `GlassButton` or a
  `GlassButtonGroup`, or of a `GlassSource` round a card, a picture or a row. A finger can pull it down again while it still grows, and it gets
  smaller on the way. Where nothing with that key is in sight, and with a Mac's sizes, it comes from the foot as before.
- A page can too: `from` on `GlassPageRoute` and `GlassPage`. The page beneath is drawn back meanwhile, and the titles and buttons of the bars
  stay in their places. A finger can take such a page back from anywhere, down or to the side; a list on it gives the finger over at its top.
- A `GlassSheet` has more to say about its heights, as SwiftUI's detents: `heights` takes points beside shares, as 240; `height` sets the one
  it is at and `onHeightChanged` hears of another; up to `undimmedUpTo` the page under it keeps its light and answers, for a map or a list
  beside it; with `dismissible: false` only the app closes it, and a pull gives a little.
- A `GlassConfirmationDialog` round a button of a bar grows out of that button's glass and goes back into it, as on iOS.
- `Glass`, `GlassButton` and `GlassButtonGroup` take `union`: glass of one union in a `GlassGroup` is drawn as one, as Apple's
  `glassEffectUnion`, in the shape and glass of the first of it over the box around all of it, and a finger on any of it is answered by the
  one glass. It joins and parts as Apple's does; for someone who asks for less motion it glides without a swell.
- `tintAmount` on `GlassApp`, `GlassHost` and `GlassScope` is Apple's Tint Amount slider, from -1 (clear) over 0 to 1 (tinted). No platform
  tells an app where its user has set it, so offer a setting of your own. A new amount draws only the glass again.
- **Corners can follow those of what holds a part**, as Apple's `ConcentricRectangle`: `GlassShape.concentric` for glass, a button or a card, and
  `GlassConcentricClip` for a picture. Cards, rows of a list, sheets, popovers and pages are containers, and `GlassContainerShape` makes one of
  a box of your own.
- Glass can have four different corners, as such a part near one corner of its container does. Beside a small corner a large one eases further into
  their side, as Apple's do: on a sheet or a card whose lower corners are rounder than the upper ones too.
- What lies on glass is cut at its outline while the glass comes, goes or changes its shape.
- Glass that comes with no other glass near it comes as Apple's does: the page behind it blurs first, then its light comes on, and what lies on
  it is sharp last. Going, it is the other way round. It faded in and out as one, and started a tenth of a second late.
- Glass that comes or goes in a `GlassGroup` no longer joins glass it lies on, and rigid glass no longer swells as it does.
- A filled `GlassTextField` keeps its shade while the glass under it comes and goes. It turned black.
- A style's glass frosts the page only under its words, where it frosted the whole of a bar.

### Sliders

- **A slider can have marks**, as Apple's: `ticks` takes a `GlassSliderTick` for each, on a `GlassSlider` and a `GlassRangeSlider`. Marks without
  a name are the only values it can have, and draw the knob to them. With a `label` on one the knob rests anywhere, and a mark catches it close
  by; a screen reader says the name there, and a Mac shows it under the mark. A finger feels each mark it comes to.
- `GlassSlider.neutralValue` is the value the line is coloured from, to either side, as for a balance from left to right.
- `GlassSlider(showThumb: false)` has no knob, for a volume or a place in a song: its line gets higher under a finger, which pulls it from anywhere.
- An arrow key goes from mark to mark, or stops at a mark with a name on its way.

### New parts

- `GlassFindBar` finds words in the text of a page, as Apple's `findNavigator`: a bar on the keyboard with a field, how many there are and buttons
  to the next and the one before, while the page is dimmed but for what was found. In text fields it replaces too. It finds what is built, so
  that a long text belongs in a `Column` or a `SelectableText`. On a desktop it stands over the text, and Command F or Control F opens it.
- `GlassKeyboardToolbar` puts buttons over the keyboard while a field in its `child` is typed in, as SwiftUI's `.keyboard` placement does. They
  stand on the keyboard in a row of glass and ride up and down with it. From one field to the next the row stays; a field in a sheet over the
  page, or a search, has none. With a keyboard of keys attached it stands at the foot of the screen, and with a Mac's sizes there is none. The
  page has the row's room in `MediaQueryData.viewInsets`, with the keyboard's. Tab goes from field to field past the row, and a click on one
  of its buttons keeps the field and its keyboard. A Done button is yours to add.
- `GlassToggleGroup`: buttons side by side of which any number can be on, as bold, italic and underline.
- `GlassNumberField`: a number to type, with a stepper beside it. It can have a `label` in front.
- `GlassTagInput`: values as tags in a field that suggests more as one types.
- `GlassComboBox`: a text field with a list to choose from, or to narrow by typing.
- `GlassPasswordField`: a password with an eye that shows it. The eye is this package's own; Apple's fields have none. A wrong password
  (`error`) empties it and says so under it until a character is typed; told after Return, it puts the cursor back for the next try.
- `GlassComposer`: where a message is written. It grows line by line until it reaches the bar at the top, as Messages' does, and has a send
  button once there are words. A photo goes over the words in the same glass (`GlassComposerAttachment`), with a button that takes it away.
  A click on its buttons leaves the cursor in the words.
- `GlassTree`: rows that hold other rows, opened and closed where they are.
- `GlassRuler`: a value set on a scale that slides under a mark, as Photos straightens a picture.
- `GlassSliverListSection`: a `GlassListSection` for a `CustomScrollView` that builds only the rows on the screen.
- `GlassBackgroundExtension`: a picture that goes on under the sidebar or the inspector beside it, mirrored and more blurred the
  further out, as iOS's background extension effect.

### Fields and the keyboard

- A popover, or a dialog of answers, that a press opens leaves the keyboard up and the focus in the page's field. Both went.
- The first field of a sheet or a popover no longer brings the keyboard up as that opens, unless it has `autofocus`. On a Mac, and where a key
  opened it, it still has the focus.
- A sheet moves with the keyboard in the same frame, where it ran 30 to 60 ms behind. One opened while a field of the page has the keyboard
  comes to its full height, and that field has the keyboard back afterwards.
- An alert stays in the middle of the window as the keyboard goes or comes, where it slid 179 points. One with a field of its own goes up
  with it.
- A toast stands over the keyboard, which covered it.
- A sheet or a popover that a press opens a second time has the focus itself, as the first time. Its first control had it.
- A `GlassSearchField` keeps the round button beside it after the keyboard's search key while there are words in it. Its words stand in the middle of
  the glass at every size; with large text they were up to 5 points low.
- `GlassTextField.textAlign` says where the words lie. A field with a button in it is no taller for that.
- In a browser with a screen reader on, typing goes on in a field whose list opens under it, where the app builds its own navigator. The first
  letter took the focus away.

### With a Mac's sizes

- A slider that can't be used has a grey line and keeps its white knob, as a Mac's. All of it was at half its strength, colour included.
- A `GlassTable` has its titles in the ink with a line between them, keeps its columns in a narrow window and lies on the page's own ground;
  `background: true` gives it one. A chosen row is on a deeper accent, so that its white words read.
- The new fields and a `GlassDatePicker` lie in a Mac's white box, and the day of a `GlassDatePicker` is typed too. Their `fieldStyle` asks for
  the grey capsule.
- A `GlassColorWell` is a capsule with a grey rim, a `GlassBreadcrumb` is grey, a `GlassListRow` held down takes a fainter shade, and a
  `GlassRating` shows its value until it is pressed.
- A `GlassSegmentedControl` in a page has a darker grey under the chosen segment, up to the trough's edge, and hairlines between the others.
  With `tabs: true` it keeps the light mark.
- **A switch and a slider are a Mac's own, not an iPhone's made smaller.** A `GlassSwitch` is in the page's accent, off in a Mac's faint grey,
  with a knob of 32 by 20; a `GlassSlider` and a `GlassRangeSlider` have knobs of 20 by 16 on a line 6 high, and with a `step` a dot under the
  line for each step. Held, a knob turns to glass where it is, a switch's a little past its track, and a switch pulled with the pointer turns
  as its knob passes the middle and stays as it is let go.
- **A stepper and a menu picker are a Mac's own too.** A `GlassStepper` is AppKit's pair of arrows one over the other, 20 by 24, its held
  half on a deeper grey, which in the dark is lighter, and all of it fainter where it can't be used; a `GlassNumberField`'s and a
  `GlassDatePicker`'s stepper are the same. A `GlassMenuPicker` off glass is AppKit's grey pop-up button, its words in the text colour and two
  chevrons at its end, as wide as its longest value unless it is given a width. In a list's row it is the value and a grey disc, as in
  SwiftUI's form. Its menu opens over it as before.

### Closer to Apple's, and corrected

- A tap counts again as soon as a menu, a popover or a `GlassContextMenu` starts to close. The one that closes it still goes no further, but
  the next ones were lost too, for about a second, until its glass had come to rest.
- What a finger holds in a `GlassContextMenu` goes back to its place when a list takes that finger. On an Android phone it stayed enlarged after a
  scroll that began on it.
- A `GlassKeyboardToolbar`'s buttons are out of the keys' way, from field to field, as on an iPad with keys; a click on one keeps the
  field and its keyboard.
- Under an alert, a sheet or a popover only the page's controls turn grey: words, links, pictures, ticks and charts in the accent keep it, and
  so does what is on a sheet or a popover. All of it turned grey.
- A bar's title that can't stay in the middle stands after Back, 12 points from it. It was pushed against the buttons at the end.
- The chosen tab's name and icon in a tab bar get darker over a dark place of a photograph, and lighter over a bright one in the dark, until they
  read there. A rail's did already.
- Words and icons in a touch menu begin where Apple's do: words 28 points from the glass on a phone and 20 on an iPad, beside an icon 64 and
  55. They began 4 points further out on a phone and 2 further in on an iPad. With checks an iPad's words begin at 32, where they began at 56.
  In a phone's `GlassContextMenu` a row without an icon keeps no room for one, as in a `GlassMenu`. With larger text the icons, the checks and
  the words beside them move in as far as Apple's, and an iPad's rows get higher. A check is as bold as Apple's, and a chevron's lines get
  thicker with the text.
- **A `GlassContextMenu`'s `preview` comes out of what is held and goes back into it**, as on iOS: both fly as one box, however the menu is
  closed, also after the page has scrolled or the screen has turned. It keeps the size it wants, up to 600 high on a phone and 343 by 480
  on an iPad, and what it is of keeps its place free. A menu too long to stand under it is moved up with a finger, which makes the preview
  smaller; on an iPad the menu is beside it, and the preview moves aside for it. It is built as the hold begins, so that its picture is there;
  where it isn't yet, what is held flies on until it is.
- `GlassContextMenu` moves nearer to Apple's in other ways too. Without a preview its menu is below what is held in the upper half of the
  screen and above it in the lower half; it was below wherever it fitted. A finger that goes after half a second still opens it. What
  is held has a shadow round it as it grows. `previewShape` has corners of 20 by itself, not 16.
- What a `GlassContextMenu` lifts is `child` itself, not a second one: words typed in it or a video in it go on.
- A phone's `GlassMenu` stays 250 points wide and wraps a label that is too long, as Apple's does. It grew to the width of the screen. The
  lines of a wrapped label or subtitle have Apple's room over, under and between them.
- A `GlassButton` larger than its icon and words has both in its middle together, and so has a `GlassChip`. They lay at its start.
- What fills a `GlassPopover` ends in its round corners, as a list does that runs past its foot. It had square ones, over the glass's edge.
- A sheet over another sheet darkens it less than one over the page. Over one that is higher than itself, and short of the full height, it
  leaves the page as it is: that one goes down behind it, a little darker, out of sight, and comes back as it closes, on a phone and an iPad, as
  Apple's does.
- A `GlassSheet` pulled away from its full height leaves from where the finger let it go, as the glass it is there. It turned white in one frame
  and started some 40 points higher. Closed from there by the app, it turns to glass on its way down, and opened at its full height it comes
  up as glass, as Apple's does. It was white all the way.
- With Increase Contrast the hint of a filled field reads well on a card and on an alert too, in light and dark mode.
- A `GlassTag` with a cross is as high as one without. It was higher, so that tags side by side stood uneven.
- The title of an alert or a `GlassConfirmationDialog` with nothing under it but the answers is regular and in the middle.
- Delete tapped behind a `GlassSwipeRow` slides the row out as the list closes the gap. The row slid back first. A swipe action is paler while
  it is pressed.
- `GlassStat.shadow`: without it a stat looks as a list's card does, to stand among them. `GlassCard` has it already.
- `GlassSegmentedControl.tabs` is for one that changes what the page shows, as Apple's `.tabs` picker style: a screen reader hears tabs instead
  of one question with its answers, and the arrows along it work as in a tab bar. On an iPhone and an iPad it looks the same.
- The `builder` of a `GlassApp` is given a context under the app's own brightness, accent and words. One that copied its `MediaQuery` put the
  glass back to the platform's brightness.
- A `GlassSpinner`, the spinner of a list that refreshes and the caret of a `GlassOtpField` stand still while nothing shows them, and go on
  where they would be by then. Further down a page they kept it busy, so that a browser never had the rest it needs to make the glass ready.
- In a browser the first page that comes in, and the way back, find every drawing program ready. Five or six were compiled then.
- A `GlassFab`'s actions follow its `diameter`: 48 beside 56 and with a Mac's sizes 28 beside 36, the same shares at any other, and their icons
  and the room between them with them. They kept 48 or 28 beside a button of any size, so that beside 56 on a Mac they were half as large.
- A `GlassFab` comes to rest at once as it opens and closes. It dipped under its size twice and swelled between, and its middle moved up;
  now it swells by about 2 points, once and round its middle, and after a press it goes back without passing its size. Rigid glass doesn't
  swell.
- The chosen tab's mark on a `GlassTabBar.rail` is higher than its place by the share a tab bar's is wider than its own, with as much room
  over its icon as under its name and as much to the rail's ends as to its sides, and held it grows from there. It was exactly a place high,
  so that the name nearly touched its lower edge.

## 0.2.2

- On a Pixel 10 a page scrolls under glass at 118 frames a second instead of 25, and the first picture after installing comes after 0.6 s instead
  of 2.3.
- On a phone and an iPad a `GlassColorWell` is half faded while it is pressed, and the words of a `GlassDatePicker` grow faint, as Apple's do.
  Nothing showed the press.
- Clear glass shows the page behind it a little sharper: blurred by 1.47 points in place of 1.53, which is closer to Apple's.
- In a browser the words that stand in a `GlassSearchField` stay as light as they are while it is pressed. They went darker.
- A `GlassNavigationBar` with a large title that comes in over a page scrolled down already, as a list one comes back to, has its small title
  from the start. It failed an assertion, or showed the large one until the page was scrolled.
- Going back while a page still comes in takes a `GlassPageRoute` back from where it is. It leapt nearly out of the window in one frame.
- A finger that takes a page back while the one before still leaves the window lets that one go on. It leapt back in.
- A `GlassPageRoute` that stays open no longer gathers an animation for every frame of the pages that come and go over it.
- A `GlassSwitch`, a slider, a segmented control or a tab bar that leaves the page while a finger rests on it goes quietly. It failed an
  assertion, and a slider told the app that a drag had ended.
- On iPhone and Mac an app shows its first page sooner: it waits only for the shaders that page is drawn with. The others follow one at a time
  while nobody touches anything. All of them were loaded first. A button that is pressed before the one that draws its light is there grows
  without the light.
- The shaders of joined glass and of the lens that a press brings up are a quarter of the size they were, and a phone compiles them that much
  faster.
- The glass on a page shares the pictures it takes of the page and their blurs, where every pane made one or two of its own for each frame. A
  page that scrolls under bars, a sheet that opens and a page that comes in cost a phone far less.
- A page that scrolls under a tab bar costs less to draw. The bar draws the chosen tab's mark itself while nobody touches it: that was a lens at
  rest too, with a picture of the bar and a blur of its own for every frame. Nor do bars and buttons make a fine blur of the page any more that
  they never showed.
- A `GlassMenuPicker` that opens or closes costs far less to draw. Its words on the page were built again for every frame, and all the glass on
  the page was drawn anew with them.
- Glass at rest stays as it is while a caret blinks or a spinner turns on a blurred panel elsewhere on the page. All of the page's glass was
  drawn again for every one of those frames.
- Widget tests of pages with glass run faster: those of our sample app take half as long or less.
- A page of a thousand rows or more closes much faster: in a browser one of 5,000 stands still for .3 seconds, not 4, and one of 1,000 for
  less than .1, not .2.
- A `GlassSheet` and a `GlassPopover` stay open, as Apple's do, under an alert or a page that comes over them, whoever opened it: with what was
  typed, the list where it was, and the keyboard back once it goes. They closed at once.
- An open `GlassSwipeRow` that is taken out of its list while the others stay no longer throws in a debug build.
- One `GlassSwipeAction` may stand on both sides of a `GlassSwipeRow`. The row threw as it was swiped to the side with more actions.
- The last row of a `GlassListSection`, deleted by its swipe action, is cut off as what follows moves up, as on iPhone: it lay whole behind the
  words under the group and then vanished. On a sheet or a sidebar of glass a deleted row no longer shows through the rows after it.

## 0.2.1

- In an app that reads from right to left, Hebrew and Arabic on Apple's devices are in the letters Apple uses, and as wide. Hebrew was up to
  12 % too narrow, and Arabic was in another font.
- A swiped `GlassSwipeRow` in a `GlassListSection` shows the page behind its actions, as iOS does, without the separators over and under it. It
  showed the card.
- On a row less than 60 points high a swipe action's name is beside its icon. It was under it, and reached into the next row. A long name widens
  its action.
- On an iPad a `GlassContextMenu` has an iPad's sizes: narrower, with lower rows. Its submenus open beside it, and a long menu stands beside
  what was held.
- The groups of a menu on an iPad are 17 points apart. They were 21, as on a phone.
- Right to left a `GlassContextMenu` beside the middle of the screen grows out of its corner at what was held. It grew out of the other one.
- On an upright iPad a `GlassSplitView` of two columns opens with its sidebar, and one of three with its middle column. Both opened with the
  page alone.
- On a desktop the sidebar of every `GlassSplitView` slides out past the window's edge at its full size and back in a quarter of a second, as a
  Mac's does, the list and the page on its edge. A tab view's does so since 0.2.0. Show Sidebar and Hide Sidebar are one button that stays at
  the start of the sidebar's head, open or closed, and the bars' buttons and titles keep off it.
- On a desktop a sheet in the middle of the window fades in where it stands, and the page under it turns grey, as on a Mac. It rose
  from the foot of the window before, over a page under black.
- In a bar with a Mac's sizes, a `GlassSegmentedControl` brings its glass lens to a segment as the mouse goes down, as in a Mac's toolbar. It
  went there flat, after the click.
- On a phone and an iPad a chart shows that the keyboard is on it, as it does on a desktop. It showed nothing until an arrow was pressed.
- A label under a chart's number axis no longer runs past the end of the plot: one that doesn't fit before it is left out.
- The lens of a `GlassSegmentedControl` slides on where the segments change their width as one is chosen, as when a count beside a name goes. It
  leapt there.
- The grid of a `GlassColorPicker` is one stop for the Tab key, at the colour chosen. The arrows go from colour to colour, Home and End to the ends
  of a row. It was 120 stops. A screen reader hears which colour is chosen.
- Right to left the tracks of a `GlassColorPicker`'s sliders run the way their knobs do. The knob of a full opacity lay on the clear end.
- On a desktop a menu taller than the window scrolls with the arrow keys, so that the row they mark is always in sight.
- A `GlassMenuPicker` that isn't glass goes faint wherever it is pressed. A press beside its words opened the menu, but showed nothing.
- On somebody's first visit to a web build the first tab, menu or sheet no longer stands still for up to half a second, from about ten seconds
  after the page is asked for. In that time the package draws each kind of thing it shows once, out of sight, whenever nothing is pressed or
  moves, and the browser compiles what it needs. Before that a first tap waits as it did, and what scrolls under a bar is veiled but not
  blurred. The first page comes no later. An app in a frame of another page, such as an example in an article, begins with it once it is in
  view and nothing on that page has been touched for three seconds, and several of them take turns. One that fills half of the window or more
  begins as if it had the page to itself.
- On Android the package draws nothing ahead after launch any more. It drew each shader once, small, as it still does on iOS and on a desktop.
- `GlassPageRoute` takes `requestFocus`: false leaves the keyboard where it is, as for a `Navigator` that is only a part of a page.

## 0.2.0

On a desktop the parts are now as small as a Mac's. Phones and iPads keep their sizes. All the glass of an app can take a style: Ice, Soap
bubble or Crystal.

### Coming from 0.1

- **An app on a desktop looks different.** On macOS, Windows and Linux, and in a browser there, words are 13 points (17 before), a button is
  24, 28 or 36 high (28, 34, 50), a key in a bar and the tabs along the top 36 (44), a list's row 32 (52), a text field 28 (48) and a switch
  54 by 24 (63 by 28). An app's own words without a size are 13 there too. Look for gaps where a layout counts on the old heights. To keep the
  old sizes, put `GlassSizes.touch` over the app.
- **A `GlassMenu` that opens upwards turns its rows over**, on phones and iPads: the first of `items` is the row nearest the button, as in
  Apple's. Set `fixedOrder` where the rows have an order of their own, such as sizes or dates. A `GlassMenuPicker` keeps its order by itself.
- `GlassTouch.lingers` is gone. It did nothing any more: take it out.
- `GlassSidebar.desktopRows` is deprecated: put a `GlassSizes` over the sidebar.
- `content` in `GlassSplitView.tabs` is deprecated: give the tab a `GlassSplitPage` as its page.
- These are null when you don't set them, for the size that suits the place: `GlassCard.padding` and `shape`, `GlassPopover.shape`,
  `GlassHoverCard.shape`, `GlassRating.size`, `GlassFab.diameter` and `actionDiameter`. A value you set is used as it is.
- A page that lays itself out under a large title should ask `GlassNavigationBar.largeHeightOf(context)` for the bar's height, in place of the
  constant `largeHeight`: the bar grows with large text now.

### New

- **Glass styles**: `GlassApp(style: GlassStyle.ice)` sets how all the glass of an app looks and moves: `ice`, `soapBubble` or `crystal`,
  or a `GlassStyle` of your own from how the glass lets the page through, frosts and bends it (`GlassOptics`) and how it moves
  (`GlassFeel`). `GlassStyle.standard`, Apple's glass, stays the default. `GlassHost` and `GlassScope` take a style too, and
  `GlassScope.styleOf` reads the one in force.
- `GlassSizes` chooses the sizes for what is below it: `GlassSizes.touch`, `GlassSizes.desktop`, and `GlassSizes.isDesktopOf` to ask.
- `GlassSplitPage`: the page of a tab that has a list, with the list and what is chosen in it side by side. The two come in, fade and go as one
  page.
- `GlassButton.color`, `GlassChip.color` and `GlassFab.color`: the colour of what is on a tint. Without them it is white, as Apple's is, which
  is hard to read on yellow, mint and cyan.
- `GlassFocusRing`: the keyboard's ring for a part of an app's own.
- `GlassSidebarItem.badge`: a count or a short word at the end of a place.
- `GlassTimelineEntry.onTap`: a moment can be a button.
- `GlassTextFieldStyle.glass`: a text field that is a capsule of glass, for the foot of a page.
- `GlassCard.shadow`: a card without its shadow, to stand among `GlassListSection`s.

### Changed

- On a desktop glass answers a mouse as a Mac's does, no longer as an iPhone's answers a finger: a pressed button is 2.6 points longer at once
  and is never pulled out of shape, light glass gives up the pointer's shade where it is pressed, and dark glass lights up there. In a bar the
  symbol pressed no longer fades. The glass of an alert, a popover or a toast stays as it is: only the button pressed on it changes. A finger on
  the same screen gets the answer it always had, and so does a mouse on an iPad. Tab bars press as before.
- On a desktop the keyboard's ring lies round a part, as a Mac's does, and closes in on it from outside; it was drawn inside the edge. It is the
  accent with a line between it and the part, so that it reads on a page, on a card and over a photograph. A part that Tab reaches is scrolled
  until its ring is seen whole, and out from under a `GlassNavigationBar` that has a `controller`. Phones and iPads keep the ring they had.
- On a desktop a field that is typed in has that ring after a click as after a key: `GlassSearchField`, and every `GlassTextField` but one in a
  list's row. A press no longer brightens the field there.
- The charts show where the keyboard is on a desktop. They showed nothing until an arrow was pressed.
- On a desktop the words over a chart's picked value (`GlassChartCallout`) are 11 and 15 points, on a plate with corners of 8. They were a phone's
  12 and 20, and could reach the card above.
- On an iPad a submenu of a `GlassMenu` opens beside the menu, level with its row. It lay over the menu, as on a phone. Escape, and the arrow
  key towards the menu, go back.
- `GlassSplitView.tabs`: the sidebar comes out of the tabs along the top as an iPad's does. The strip's glass slides to the corner as its
  names fade, Hide Sidebar shows on it, and the places come in as it grows down; going back, the same in turn. Below 1,024 points the page
  dims under it, half in 70 ms; from 1,024 the page moves aside and nothing dims. A second tap on the way turns it round from where it is.
  On a desktop beside the page it slides out past the window's edge at its full size and back instead, as a Mac's does, in a quarter of a
  second, the page's edge on its edge; Show Sidebar and Hide Sidebar are one button that stays where the page's bar has Show Sidebar, and a
  group of the bar's own with Show Sidebar alone gives way to it. It grew from the strip's place with the strip gone at once, and the page
  went dark in one step.
- A desktop's menus are glass, and cast a Mac's wider and deeper shadow. They were a dense plate. Their words read well over any page, and
  the keys of their shortcuts stand under one another.
- On a desktop the menu of a `GlassMenuPicker` opens over its button, with the option chosen over the button's words. It opened below. The keys
  start at the option chosen.
- `GlassDatePicker` on a desktop: the time is a field to type in with a small stepper beside it, in place of the wheels. The part being typed
  lies on the accent.
- `GlassSheet` covers the screen of a phone on its side, whatever its heights. It was a small card with little room in it.
- A scroll with a trackpad or a mouse's wheel stays with what it began on: a page goes on moving when a date wheel, a carousel or a text area
  comes under the pointer.
- With Increase Contrast a tint gets deeper until the words on it read well: `GlassButton`, a chosen `GlassChip`, `GlassFab` and
  `GlassButtonGroup`.
- A popover's tail gathers light towards its tip. Over a photograph it was a darker wedge.
- On glass, the arrows for the months in `GlassCalendar` and `GlassDatePicker` are black, or white in the dark. On a page they keep the app's
  colour.
- `GlassColorWell` and `GlassColorPicker`: a colour as dark or as light as the page has a thin edge.
- Numbers in `GlassBadge`, `GlassStepProgress` and `GlassPagination` are in the digits of the app's language.
- In a web build without WebAssembly cards and lists have plain round corners. A page of cards scrolled at a third of the frames in Firefox.

### Fixed

- `GlassSplitView`: a sidebar hidden with its key came back the next time the app rebuilt, and a list that came with a tab didn't show until
  then.
- `GlassSplitView`: what was half typed on a page was lost each time a list came or went beside it, and a fade between two tabs was cut short.
- The title of a `GlassSidebar` was up to 14 points lower than the title of the page beside it.
- With large text a page's large title all but touched what follows it.
- `GlassTabBar.strip`: the symbol of Show Sidebar stayed small at large text.
- `GlassMenu` on a phone at the accessibility text sizes: the icons took the room of the words. The rows show words alone now.
- `GlassContextMenu`: letting go of the press that opened a menu with more rows than fit chose the row under the finger.
- `GlassContextMenu`: a hold or a right click on a part of its child that draws nothing opens the menu too. It opened nothing.
- `GlassChip`: over a dark photograph the words of a chip that is off couldn't be read in light mode, nor over a bright one in dark mode. Its
  capsule is denser now. On a plain page it looks as it did.
- `GlassColorPicker`: the saved colours took two lines on a phone 402 points wide.
- `GlassStat`: a tile with only a footnote was 2 points higher than its neighbours.
- With a Mac's sizes a word chosen in a field shows no knobs, whatever platform the app presents as.
- The light under a finger went out in one frame when a sheet, a menu or a popover opened. It fades.

## 0.1.2

- `GlassTabBar.rail` in a place that makes it higher than what it holds, as along a whole window, has a card's corners. With up to three
  tabs its ends were far too round there. `shape` gives a rail another outline.
- Where a tab lies at an end of a `GlassTabBar.rail`, the glass is round about it, with the same room all the way round. With two or three
  tabs and nothing above or under them, the mark of the chosen tab ran into the glass's edge.
- Glass under a finger or a mouse's click brightens and goes back evenly. It turned lighter in one frame, stayed so for half a second and
  dropped back. `GlassTouch.lingers`, which said how long, does nothing any more and is deprecated.
- Words on glass of a tint that lets light through, such as an accent at 16 percent, are black or white by the glass it makes: on tab bars,
  buttons, button groups and chips. They were white on pale glass.
- A tab bar of an opaque tint marks its chosen tab in every colour. On the system's blue, and on others where white reads on no lighter step
  of the colour, there was no mark; it is a darker step now.

## 0.1.1

- `GlassTabBar.rail`: tabs one under another, upright at the side of a tablet's or a desktop's window, with an app's mark above them and a
  button at their foot. Its lens goes up and down the tabs as the bar's goes along them, and presses against the ends. Its chosen name and
  icon read well on what lies under them, over a photo too.
- `GlassTabBar` and `GlassTabBar.strip` take a `tint` as the rail does: the names white, or black on a light colour, and the chosen tab
  on a lighter step of the colour.
- A mouse's press on a tab bar or a strip of tabs raises the lens at once, as a finger's does, on every platform. On a desktop a click on a
  segmented control still moves its choice without one.
- The mouse shows the hand over everything that answers a click, menu rows included, and the arrow over what is off. A slider's knob shows an
  open hand, and a closed one while it is dragged.
- `GlassHeatmap`: the names under its colour key no longer run together at large text; the two ends are always named.
- `GlassSheet` with `grouped: true`: on a wide screen it has the grouped page's grey at its full height. In the dark it was faintly green.
- In a browser, words in a font that arrives after the first frame, such as Japanese, are whole: segments and tabs were too narrow for them, and
  charts kept empty boxes in their place.
- Tabs and segments may come and go at any time. A `GlassTabBar.strip` failed where a tab was added and chosen at once, and tab bars and
  `GlassSegmentedControl` where the one under a finger was taken away.

## 0.1.0

- First release: a glass surface for Flutter that bends, scatters and lights the page behind it, and the parts of a whole app on it.
- The material: `Glass`, regular and clear, light, dark or tinted, and `GlassGroup` for panes that flow together and part.
- `GlassApp`, or `GlassHost` in an app of your own, with an accent of your own (`GlassAccent`).
- Controls, bars, navigation, dialogs, menus, fields, pickers, progress, lists, tables, charts and toasts. The documentation site shows
  every part.
- Every part works with a finger, a pointer, the keyboard and a screen reader, right to left and at large text sizes, and follows Reduce
  Transparency, Increase Contrast and Reduce Motion.
- Tested on iPhone and iPad simulators and in Chrome. It also builds for Android and macOS, where it has not been tested on devices yet;
  Windows and Linux are untested. In a browser, build with `--wasm`: without it glass is a plain fill.
