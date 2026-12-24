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
- A desktop's menus are glass, and cast a Mac's wider and deeper shadow. They were a dense plate. Their words keep 4.5:1 over any page, and
  the keys of their shortcuts stand under one another.
- On a desktop the menu of a `GlassMenuPicker` opens over its button, with the option chosen over the button's words. It opened below. The keys
  start at the option chosen.
- `GlassDatePicker` on a desktop: the time is a field to type in with a small stepper beside it, in place of the wheels. The part being typed
  lies on the accent.
- `GlassSheet` covers the screen of a phone on its side, whatever its heights. It was a small card with little room in it.
- A scroll with a trackpad or a mouse's wheel stays with what it began on: a page goes on moving when a date wheel, a carousel or a text area
  comes under the pointer.
- With Increase Contrast a tint gets deeper until the words on it read at 4.5:1: `GlassButton`, a chosen `GlassChip`, `GlassFab` and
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
  icon read at 4.5:1 on what lies under them, over a photo too.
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
