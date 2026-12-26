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
- `GlassStyle.ice` and `GlassStyle.soapBubble` look different. Ice is milky and matt, light by day and grey by night, with a soft glow at its
  rim. Soap bubble is thin and clear, and its film's colours show only along the rim while it is pressed. The chosen tab is in the app's accent
  on both. An optics of your own can use `milk`, `rimSoftness` and `rimFilm`.
- Clear glass gets darker under white words over a bright page, so that they read at 4.5:1. Over dark pictures give it `Brightness.dark`:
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
  thins out on past the bar's foot, with no line where it ends, and nothing over a black page by night. `hard`, what an iPhone shows by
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
  half on a deeper grey, which by night is lighter, and all of it fainter where it can't be used; a `GlassNumberField`'s and a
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
- The chosen tab's name and icon in a tab bar get darker over a dark place of a photograph, and lighter over a bright one by night, until they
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
- With Increase Contrast the hint of a filled field reads at 4.5:1 on a card and on an alert too, in light and dark mode.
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
