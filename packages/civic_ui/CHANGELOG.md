## 2.2.0

- **Drive the carousel from your own pager.** `CivicCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page (leave `initialPage` at 0 with one), and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.1.3

- **A slider's cursor follows its state.** `CivicSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.2

- The tab strip uses the space between short names before scrolling and keeps long names visible beside the scroll hints with an ellipsis.

## 2.1.1

- Fields in error keep the danger outline at the width supplied by the app, including while focused. The separate left error bar stays visible.
- Disabled controls fade a plain app outline. An explicitly state-specific outline keeps its own colour and width.

## 2.1.0

- **2.1: every style slot, and presets with range.** Additive: untouched, every part draws exactly as in 2.0 (the
  published goldens move by nothing).
- **Every part reads every slot that applies.** Each part draws the `CivicStyle` slots it has a place for, from its
  `style:`, then its slot in the theme, then Civic's own: fixed, minimum and maximum size, shape, border radius and
  corners, side, depth and shadows, padding, text style, icon size and the tap target. A slot that can't apply to a part
  is named in its `style` doc ("`x` doesn't apply: ..."). `tapTargetSize` raises a part's tap area and never takes
  it under the tap floor of 40.
- **Checks and radios, any size and shape.** `checkboxStyle` and `radioStyle` (or a part's `style:`) set the box
  with `fixedSize` and its outline with `shape` or `corners`; the radio stays round unless given a shape, the
  mark scales with the box and the target stays at least 40, so a box of 24 keeps a target of 40.
- **Accordion triggers take a size.** `CivicAccordion`'s "Show all sections" line and each section's heading read
  `minimumSize`, `maximumSize` and `fixedSize` from its `style:`, then `accordionStyle` (Civic's own: the line a
  control high, a heading as tall as its words); a trigger smaller than the floor keeps a target of 40.
- **Control height and field edge.** `CivicThemeData.controlHeight` sets a control's height outright (Civic's 48,
  over density's step); `fieldSide`'s width draws every field's, select's and date well's edge (Civic's 2).
- **Notices take a shape.** `CivicNotificationBanner`, `CivicErrorSummary` and `CivicConfirmationPanel` read
  their style's `shape` (square by default): the band and the inner well follow it. A style's `side` replaces a notice's own
  frame, as in Material: one ring, the side's width and colour (a banner keeps its tone behind the title).
- **Nested corners stay concentric.** Under an app's outline, what stands in a frame keeps the frame's corners, each
  its radius less the inset: a list group's rows, a segmented control's segments (an app's side strokes the band
  too), a split button's halves (square at the seam whatever shape the theme gives), a field's joined cells and its
  search button, a menu's rows. A theme slot's outline no longer rounds them on their own; a shape on the part's own
  `style:` still does.
- **Presets with range** (example/lib/presets): Portal compact (24 checks and radios, 40 controls, hairline cards);
  Quayside soft (rounded checks, round fields, selects and buttons, a 2 edge); Kiosk large (48 checks and radios, 56
  controls, heavy edges, 48 targets); Archive square with serif headings (32 checks and radios); Transit a sign
  (36 checks and radios, a dark sign band, boxed tabs, solid tags). Civic's own is as published.

## 2.0.0

- **2.0: make it yours.** Every part takes a `style:` over its slot in the theme, and Civic's signature elements
  are options with Civic's own as the defaults. Untouched, every part draws exactly as in 1.0: the published goldens
  move by nothing.
- **A style on every part.** Each part layers its own `CivicStyle` over its slot in `CivicThemeData`, resolved
  per `WidgetState`: fill, foreground, edge or side, shape, corners, padding, minimum size, text style and icon
  size, each where the part draws one. New slots: `sectionHeaderStyle`, `pageHeadingStyle`, `amountStyle`,
  `emptyStateStyle`, `listGroupStyle`, `breadcrumbsStyle`, `backLinkStyle`, `fileUploadStyle`,
  `fieldsetStyle` and `dividerStyle`. A style's 2.0 slots draw where a part has them: `shadows` (cards,
  dialogs, sheets, menus, popovers, toasts, the command palette, notices, panels, table rows, fields and selects),
  `shape` on a field and a select (their fill, edge and focus ring follow it), and on the buttons `iconColor`,
  `fixedSize`, `maximumSize`, `alignment`, `mouseCursor` and `tapTargetSize`. `CivicButton.styleFrom`
  builds a style from plain values.
- **Every style is read where its doc says.** The new slots draw: `CivicSectionHeader` (foreground, text style,
  padding), `CivicPageHeading`, `CivicAmount`, `CivicEmptyState` and `CivicBackLink` (foreground, text
  style), `CivicBreadcrumbs` (foreground, text style, the chevrons' icon colour), `CivicListGroup` (fill, side,
  corners, over the card style), `CivicFileUpload` (foreground, text style, the file mark's icon colour, the
  error edge), `CivicFieldset` (fill, edge, corners and padding draw a box round its controls) and the dividers
  (`CivicSectionBreak` and `CivicMenuDivider`'s rule takes edge, `CivicRadioDivider`'s word foreground and
  text style), each taking a `style:` too. Each styled part's `style` doc ends with the slots it reads
  ("Reads only ...").
- **Content is widgets.** Titles, labels, captions, messages and summaries are Widgets: a `Text` takes Civic's type
  as before and a screen reader hears its words; any other widget is laid out as given under the part's text style.
  The tab bar takes `CivicTab`s (a label and an icon, each a widget). A text field, a text area, a select, a date
  input, a file upload and a fieldset take `label`, `helper` and `error` (and the first three `hint`) as
  widgets beside their words. Data classes (menu and select items, segments, destinations, crumbs, split and action
  sheet actions) keep their strings for screen readers and type-ahead and take a `labelWidget` beside them.
- **Signature options.** On `CivicThemeData`: `edge` (`CivicEdge`: a button's solid edge, its depth, its
  colour and whether a press sinks onto it), `underline` (`CivicUnderline`: a link's line at rest and under a
  pointer, its style, always or under a pointer alone), `fieldSide`, `noticeRule`, `density` (`RawDensity`:
  controls a step of 4 at a time, padding a step of 2), `tabForm` (underlined or boxed), `tagForm` (tinted or
  solid) and `measure`. `mapText` with `CivicTextTheme.apply` (size factor, letter spacing) and `withHeadings`
  (a face, weight, spacing and line height for the headings); Fraunces is bundled for serif headings
  (`CivicTextTheme.fraunces`). Civic's own are the defaults.
- **Presets as code.** `example/lib/presets` holds five to copy: Quayside, Archive, Transit, Portal and Kiosk. Each
  has a name, a line on what it is, a style with no colours of its own (corners, edge, links, field side, notice
  rule, measure, density, type, tap floors, motion) and its own palette by day and by night, so a style dresses any
  palette. They keep to Civic's laws, and between them every option within those laws shows.
- **No clamps, no contrast walk.** Corners are drawn as given, `tapTargets` takes any floor, and
  `CivicThemeData.from` draws `action`, `danger`, `success` and `focus` as given; a button's words are
  white or Civic's ink, whichever reads better on its face. `fromPalette` takes a palette's ground, page and words
  when it names them. Civic's own colours keep 1.0's pixels.
- **On ui_core 2.0.** The faces are `RawTypeface`s (`CivicTextTheme.atkinson`, `CivicTextTheme.fraunces`, each
  with its cap height) in a `RawTypefaceScope`, so a label centres by its own face's capitals, an app's font too.
  `CivicThemeData.glyphs` (a `RawGlyphs`, `CivicGlyphs.roles` unless given) draws the close key, chevrons,
  checks, sort marks and the tones' marks by role: an app's roles stand in Civic's parts. `tapTargets` takes the
  tap floors, `motion` (`CivicMotion`, ui_core `RawMotion` tokens; `CivicMotion.none` cuts every move) the
  motion, and `extensions` an app's own tokens, lerped with the theme.

### Moving from 1.x

None of 2.0's moves is a rename, so `dart fix` has none to make; its data keeps the renames of 0.5 and 0.8.

- A text slot takes a Widget: `CivicDialog(title: 'Delete?')` is `CivicDialog(title: Text('Delete?'))`. A title,
  label, caption, message, summary or value given as a String is wrapped in `Text`: `CivicChartFrame`, `CivicActionBar`, `CivicLoadingState`, `CivicErrorState`, `CivicCard`, `CivicLineChart`, `CivicAreaChart`, `CivicBarChart`, `CivicPieChart`, `CivicChip`, `CivicDetails`, `CivicDialog`, `CivicEmptyState`, `CivicErrorSummary`, `CivicImage`, `CivicKeyFigure`, `CivicBackLink`, `CivicListGroup`, `CivicMeter`, `CivicConfirmationPanel`, `CivicNotificationBanner`, `CivicPopover`, `CivicProgressBar`, `CivicRadioDivider`, `CivicPageBody`, `CivicSectionHeader`, `CivicPageHeading`, `CivicSpinner`, `CivicSplitButton`, `CivicSummaryCard`, `CivicTable`, `CivicTag`, `CivicTopBar`,
  and the title and message of `showCivicBottomSheet`, `showCivicSideSheet` and `showCivicActionSheet`.
- `CivicTabBar(tabs: ['Details', 'Files'])` is
  `CivicTabBar(tabs: [CivicTab(label: Text('Details')), CivicTab(label: Text('Files'))])`.
- `CivicThemeData.from(fontFamily: 'Mine', fontPackage: p, capHeight: .7)` is
  `CivicThemeData.from(typeface: RawTypeface(family: 'Mine', package: p, capHeight: .7))`, and
  `CivicTextTheme.standard` takes `typeface:` the same way.
- `CivicThemeData.from` no longer darkens or lightens a colour to a ratio: pass the tone you want drawn.
- `CivicThemeData.shapeLimits` and `floorsHold` are gone: corners draw as given, and smaller `tapTargets` no
  longer assert. `civicNightFace` is gone with the walk it served.
- `CivicMotion.press`, `.focus`, `.state` and `.panel` are no longer statics: read the theme's,
  `CivicTheme.of(context).motion.press` (a `RawMotion`). In the parts library, `CivicSpringValue(spring:)` is
  `role:` (a `CivicMotionRole`) with an optional `motion:`.
- `CivicChoiceFace.minHeight` and `CivicPageBody.maxWidth` are nullable: null takes the theme's
  `controlHeight` and `measure`.
- A style's `shadows` on a card, a notice, a panel, a table row, a field and a floating panel, and its `shape` on
  a field and a select, now draw: remove any you set that 1.x ignored.

## 1.0.0

- **1.0.** Civic's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. This release
  needs ui_core 1.0.1, whose API is stable too.
- **`CivicApp`: Civic's own app widget**, on Flutter's `WidgetsApp` as `CupertinoApp` is, with its parameters
  (`home`, `routes`, `CivicApp.router`, `locale`, `builder` and the rest) and Civic's own: `theme`,
  `darkTheme`, `palette` and `brightness` (null follows the device). It mounts `CivicHost`, gives every route
  Civic's page change, Civic's scroll bar, ui_core's words, the direction of the app's language, and the Material
  and Cupertino words a text field's menu reads. An app needs no MaterialApp and no material_ui import: the README
  installs `civic_ui` alone. `MaterialApp`, `CupertinoApp` or `WidgetsApp` with `CivicHost` in its `builder`
  works as before.
- **One scroll bar, Civic's.** `CivicScrollBehavior`, which `CivicTheme` installs, gives an app's own scroll views
  Civic's square bar in its secondary ink on a desktop, never Material's bar or Flutter's grey one, under any app
  widget.
- **One palette and your own.** The package carries Civic's own palette, `CivicThemeData.defaultPalette`, and the
  ways to build yours: `CivicThemeData.from(action:)` for a service's colour and `CivicThemeData.fromPalette` for
  an app's own `RawNamedPalette`s in a palette menu. The five other palettes (harbour, indigo, heather, plum,
  slate) are code to copy on the docs site; the suite keeps checking them as custom palettes. The README's Palettes
  section is now Colour.
- **Icons are widgets**, as Flutter's `NavigationDestination` and `MenuItemButton` take them:
  `CivicNavigationDestination(icon:, selectedIcon:)`, `CivicShellAction.icon`, `CivicIconButton.icon`,
  `CivicButton.icon`, `CivicChip.icon`, `CivicMenuItem.icon`, `CivicSplitAction.icon`,
  `CivicSegment.icon`, `CivicSwipeAction.icon`, `CivicActionSheetAction.icon`, `CivicListRow.endIcon` and
  `CivicTree(iconOf:)` take a `Widget` (an `Icon`, an image, a mark of the app's own), drawn at the part's icon
  size in its ink. A command's `data` may be a widget too.
- **The shell takes destinations.** `CivicAppShell(destinations:)` and `CivicPreview(tabs:)` take
  `CivicNavigationDestination`s, as the bar and the side navigation do.
- **`CivicColorPicker` takes `value` and `onChanged`**, as the other controls do; a `controller` still holds the
  colour where an app keeps one.
- **`civic_parts.dart` carries what a part is built from.** The helpers Civic's parts stand on (`CivicFieldFrame`,
  `CivicSpringValue`, `CivicMenuRow`, `civicShape` and the rest) leave the package's private files for
  `src/civic/parts/`, which `civic_parts.dart` exports, so a part copied into an app compiles on public API alone.
- **A toast stays long enough to act on.** `CivicToast.show` stands 6 seconds, 10 with an action (time to reach
  it), unless given a `duration`.
- **Lit and chosen rows keep their words at 4.5:1**, by day and by night, in a list, a tree, a table, a menu, a
  select's options and a segmented control, and a bare `Text` under `CivicApp` reads in the theme's ink on the
  page; the suite holds both. An open disclosure's or tree row's chevron points down in either direction, and a
  shut one points the way the words read.
- **A tap reaches what a screen reader outlines.** The page dots' live marks stand in the platform's tap floor (a
  finger's 40, a pointer's 24), a table's sortable names take a press over it, and a file upload takes a press
  anywhere on its row, its "No file chosen" words included, as a browser's file input does. A menu row with no
  glyph keeps the glyph's column at the reader's text size, so its words line up with its neighbours' at 200%; a
  pie chart's key centres each sample on its words' first line.
- **Spacing from tokens.** `CivicSpacing.s2`, a hairline's clearance inside a part, and `CivicMetrics.hairline`,
  a floating card's edge, join the scale; the parts' padding reads tokens throughout, and a count badge's sides
  are `CivicSpacing.s4`, as a tag's are.
- **A palette swatch.** `CivicPaletteSwatch(palette)` draws `CivicThemeData.defaultPalette` (or an app's own
  `RawNamedPalette`) beside its name in a settings choice: a disc of the palette's action colour as it shows by day
  or by night, ringed in the field edge's colour, so a disc close to the page's colour still shows its round. It takes
  an icon's size where it stands (the ambient `IconTheme`), so it goes in a `CivicRadio`'s `leading`, a menu
  row's `leading` or a segment's `icon`, and a screen reader hears the name beside it. The example's settings use
  it (it drew its own circles) and the README's palettes section names it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do. A file that imported services for these alone may drop that import
  (`unnecessary_import`).
- **Words in the reader's language.** A part's own words were English defaults typed `String`. Each is now
  `String?`, and words given show as given. Where the platform has a word, null says Civic's house word in English
  and the platform's word in another language: `CivicReorderableList.moveUpLabel` and `.moveDownLabel` ("Move up",
  "Move down"; Flutter's `reorderItemUp` and `reorderItemDown`), `CivicDateRangePicker.startLabel` and
  `.endLabel` ("From", "To"; Material's `dateRangeStartLabel` and `dateRangeEndLabel`), `CivicDatePicker.chooseLabel`
  and `CivicDateRangePicker.chooseLabel` ("Choose date", "Choose dates"; ui_core's `datePickerHelpText` and
  Material's `dateRangePickerHelpText`), `CivicAccordion.showLabel` and `.hideLabel` ("Show", "Hide"; ui_core's
  `collapsedIconTapHint` and `expandedIconTapHint`), `CivicCarousel.previousLabel` and `.nextLabel` ("Previous",
  "Next"; ui_core's `previousPageTooltip` and `nextPageTooltip`) and `showCivicCommandPalette(labelText:)` ("Find a
  page or action"; ui_core's `searchFieldLabel`). A code field with no `labelText` is heard as "Code" in English and
  ui_core's `oneTimeCodeLabel` in another language.
- **Words no platform has come from `CivicLocalizations`**, English by default, which an app in another language
  gives through its `localizationsDelegates`: an image's `missingLabel` (`pictureMissingLabel`, "Picture not
  available"), a colour picker's `hexLabel` (`hexCodeLabel`, "Hex code"), an accordion's `showAllLabel` and
  `hideAllLabel` (`showAllSectionsLabel`, `hideAllSectionsLabel`), a reorderable row's grip hint
  (`reorderGripHint`) and a text area's count (`characterCount`, "You have 12 characters remaining"; it was
  `CivicTextArea.englishCount`). They were English in every app.
- **`CivicFormat` writes in the reader's language.** Every member takes the `BuildContext` and formats through
  ui_core's `RawWidgetsLocalizations`: `money`, `count` and `plural` in the reader's digits and separators,
  `month` in their month's name, and `clock` and `clockRange` in Civic's house style in English ("9am to 5pm",
  "midday") and in the language's own time elsewhere. `dateOf`, `dayMonthOf`, `dateRangeOf`, `relativeOf` and
  `time` are unchanged. `CivicCurrency.read` (a sum as a screen reader hears it) takes the context too, its counts
  in the reader's digits.
- **Focus shows for the keyboard only.** A reorderable row's grip kept its yellow plate when the reader who tabbed to
  it took up the pointer; now, as on every other Civic part, the plate shows only while the keyboard is in use.
- Every choice control announces as ui_core's `RawSegmentedButton` does, and a test holds each to it: a segmented
  control reads as radios in a group (checked, one of a mutually exclusive group), a toggle group and a chip as toggle
  buttons (selected or not).
- **Breaking:** the context-free date members of `CivicFormat`, deprecated in 0.9.1 for their locale-aware forms, are
  removed (`date`, `dayMonth`, `dateRange`, `relative`), and `weekday` with them (it wrote English only).
  `money`, `count`, `plural`, `month`, `clock` and `clockRange` take the `BuildContext` first, and `plural`'s `many`
  is required: the plural is the app's word, in its language.
- **Breaking:** `CivicBadge.nouns` is required, for the same reason: "3 updates" is the app's content.
- **Breaking:** `CivicAmount.show` takes `words` (the reader's `RawWidgetsLocalizations`) as required, and
  `CivicCurrency.read` takes the `BuildContext` first.
- **Breaking:** `CivicTextArea.englishCount` is gone; `CivicLocalizations.characterCount` is its words.
- **Breaking:** `CivicShellFrame`, deprecated in 0.8.0, is removed (`dart fix` renames it `CivicAppShell`).
- **Breaking:** the words above that were `String` are `String?`. Passing words is unchanged; code that reads one of
  these fields handles null.
- **Breaking:** `CivicThemeData.palettes`, `CivicThemeData.preset` and `CivicThemeData.light(palette:)` /
  `.dark(palette:)` are gone: `CivicThemeData.fromPalette(palette, brightness)` builds any palette's theme, and
  `light()` and `dark()` are Civic's own.
- **Breaking:** `CivicNavItem` and `CivicInput`, generated code's short forms, left the package: an app writes
  `CivicNavigationDestination` and `CivicTextField`.
- **Breaking:** the icon parameters above take a `Widget`, not `IconData`.

### Moving from 0.10

1. Raise the constraint to `civic_ui: ^1.0.0` (and `ui_core: ^1.0.1` where the app names ui_core itself) and run
   `dart fix --apply`: it renames `CivicShellFrame` to `CivicAppShell`.
2. Give `CivicFormat` the context: `CivicFormat.date(d)` is `CivicFormat.dateOf(context, d)`, `dayMonth(d)` is
   `dayMonthOf(context, d)`, `dateRange(a, b)` is `dateRangeOf(context, a, b)`, `relative(d)` is
   `relativeOf(context, d)`, `money(n, symbol: s)` is `money(context, n, symbol: s)`, `count(n)` is
   `count(context, n)`, `plural(n, 'permit')` is `plural(context, n, 'permit', 'permits')`, and `clock` and
   `clockRange` take `context` first. `weekday(d)` has no replacement: `dateOf(context, d, weekday: true)` writes
   a date with its day's name. `dart analyze` names each call.
3. Give each `CivicBadge` its `nouns` ("updates" beside `noun: 'update'`), each `CivicAmount.show` its
   `words: RawWidgetsLocalizations.of(context)`, and each `CivicCurrency.read` its `context`.
4. An app that gave `CivicTextArea(countMessage: CivicTextArea.englishCount)` drops the argument; one that called
   it calls `CivicLocalizations.of(context).characterCount`.
5. An app in a language other than English gives Civic's own words: a `LocalizationsDelegate<CivicLocalizations>`
   whose class overrides its words (`pictureMissingLabel`, `hexCodeLabel`, `showAllSectionsLabel`,
   `hideAllSectionsLabel`, `reorderGripHint`, `characterCount`). Under English nothing changes.
6. A file that imported `package:flutter/services.dart` only for the text input types may drop it.
7. Wrap each icon given to a part in `Icon(...)`: `CivicIconButton(icon: LucideIcons.x)` is
   `CivicIconButton(icon: Icon(LucideIcons.x))`, and `CivicTree(iconOf:)` returns an `Icon`. `dart analyze` names
   each one.
8. `CivicNavItem(LucideIcons.house, 'Home')` is `CivicNavigationDestination(icon: Icon(LucideIcons.house),
   label: 'Home')`; `CivicInput(...)` is `CivicTextField(...)` with the same words.
9. An app on a palette of Civic's copies it from the docs site, or builds its own, and gives it to
   `CivicApp(palette:)` or `CivicThemeData.fromPalette`; `CivicThemeData.light(palette: p)` is
   `CivicThemeData.fromPalette(p, Brightness.light)`.
10. To leave MaterialApp: `MaterialApp(builder: (context, child) => CivicHost(child: child!), home: ...)` is
    `CivicApp(home: ...)`; drop the material_ui import.

## 0.10.0

- **Requires ui_core 0.9.0**, the release that fixes ui_core's API for 1.0. The ui_core names this library passes on
  follow it: `RawRadioGroupTraversal` (was `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (was
  `RawTooltipFocusFix`), `RawTapTargetPadding` (was `TapTargetPadding`), `RawRoutePresentation` and
  `RawRoutePresentationScope` (were `RoutePresentation` and `RoutePresentationScope`), `RawForm(onSubmitted:)` (was
  `onSubmit:`) and `RawFocusShown.onFocusChange` (was `focused`). `civic_host.dart` no longer passes on `MediaSlot`
  or `DisplayFormat`; `CivicFormat` writes what it wrote. ui_core's CHANGELOG lists the rest.
- **A desktop's narrow list keeps each status beside its title.** A `CivicListRow` stood its status (a `CivicTag`)
  under its title in any row narrower than 440, so on a 1024 window, where the list shares the page with the open
  item, every tag dropped under its title, as on a phone. The status now stands under the title on a phone's window
  (narrower than `CivicLayout.medium`), every row alike; on a wider one it stands at the row's end however narrow the
  column, the title and the line under it wrapping beside it between their words, and stands under the title only
  when it would take more than two fifths of the row or a word of the title or the line under it would not fit
  beside it.
- **A heading never breaks a word.** `CivicPageHeading`, `CivicSectionHeader`, a panel's title and an empty state's
  set a word wider than their column smaller, by what that word needs, down to three quarters of their size
  (`CivicFitWords.least`, in `civic_parts.dart`); a word wider still stands on one line, cut with an ellipsis. A field's label that is
  the page's heading (`isPageHeading`) sets smaller the same way. In the example's open book on a 1024 window,
  "Middlemarch" had broken as "Middlemarc" over "h".
- **One import draws an app**: `package:civic_ui/civic_ui.dart` carries Flutter's widgets library
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do, so a page needs no import of its own for
  `Widget`, `StatelessWidget` or `Text`.
- **`civic_parts.dart` and `civic_host.dart` follow semantic versioning** with the main library, as ui_core 0.9.0's
  `host.dart` and `inventory.dart` do: a component copied out on the parts library keeps building on every 0.10.x.
- The README's desktop pictures show the list's tags at the end of their rows and the open book's title whole.

### Moving from 0.9

1. Raise the constraint to `civic_ui: ^0.10.0` and run `dart fix --apply`: it renames ui_core's five classes,
   `RawForm(onSubmit:)` and `RawFocusShown.focused` where a file imports `civic_ui.dart`, `civic_parts.dart` or
   `civic_host.dart`. ui_core's "Moving from 0.8" lists what it leaves to you (a name in a `show` list, a `const`
   creation, a builder of your own on `RawSplitButton` or `RawScrollArea`, `DisplayFormat`).
2. A file that imports `package:flutter/widgets.dart` beside `civic_ui.dart` may drop it: the analyzer calls it
   unnecessary (`unnecessary_import`).

## 0.9.1

- Needs ui_core 0.8.7.
- **Three short answers stay one row on a phone.** A `CivicSegmentedControl` whose faces don't fit the width in equal
  shares, but whose answers' words do, stays one row: each face takes its words and a share of the room left. At 390
  wide, "System / Light / Dark" and "Added / Title / Author" had stacked into three full-width faces, three times as
  tall and reading as three separate buttons. Where one row doesn't hold the answers, a segmented control and a
  `CivicToggleGroup` wrap into the fewest rows that do, balanced (four as two and two, five as three and two, never
  three and one), each row the whole width; where no two fit side by side they stack, as before.
- **Dates in the app's locale.** `CivicFormat.dateOf`, `dayMonthOf`, `dateRangeOf` and `relativeOf` write a day in
  the order, month words and digits of the app's locale (`RawWidgetsLocalizations`), the order its date fields use, so
  a page never writes a day two ways: "November 14, 2026" in American English beside a field showing 11/14/2026, "14
  November 2026" in British English beside 14/11/2026, "١٤ نوفمبر ٢٠٢٦" in Arabic. The month stays in words, so a day
  never reads as another. An adopter's default app showed 11/2/2026 in the date field and "2 November 2026" on the
  next page. `CivicFormat.date`, `dayMonth`, `dateRange` and `relative`, which write English day first in every
  locale, are deprecated toward them and go in 1.0.0. The example's book page and the gallery write their dates with
  `dateOf`; the README's Forms section says how to put the day first (`locale: Locale('en', 'GB')`, listed in
  `supportedLocales`).
- **`CivicPageHeading`.** A page's title as a part: the extra-large heading, a screen reader's heading, with an
  optional quieter caption over it. The page title the docs showed (a `Text` in `headingXL`) was plain text to a
  screen reader. `CivicScreen`'s example, the README's list page and the example app use it.
- **A failed send shows the page's heading whole.** `CivicErrorSummary` brings the page back to its start whenever the
  whole summary shows from there, even when it was already in view. On a page scrolled a little (less than its
  heading's height) it had stayed where it was, the heading cut under the app's bar.
- **A secondary button under a pointer keeps its words at 4.5:1.** Its face steps toward its edge only as far as the
  words keep that. By night the full step took a destructive secondary's words to 4.35:1 in every palette, and a plain
  one's to 4.2 to 4.4:1 in Civic, Harbour and Heather.
- **A control before a row's words is heard.** A `CivicListRow` leaves only a glyph, a picture or a monogram (an
  `Icon`, an `Image`, a `CivicAvatar`) out of its name. Since 0.8.0 it had left every leading out of the screen
  reader's tree, so a `CivicCheckbox` there went unheard: no checked state, no tap, no focus. In a row of words the
  row now takes the checkbox's state and tap, as a checkbox list tile does; in a row that goes somewhere the checkbox
  keeps a node of its own beside the row's, and a row with its own `semanticLabel` keeps it too.
- **What a dialog holds sits on the dialog.** By night a `CivicDialog` stands on the raised surface, and what it
  holds now takes that surface for its page, as a popover's content does. A calendar in a dialog had painted its days
  on the page's darker ground, so the month read as a dark block with a ragged end; a field's well in a dialog sits on
  it too. By day nothing changes.
- `civicLoadFonts` loads the Lucide icon font Civic's parts draw their glyphs in, as well as its faces, so on the web a
  glyph never comes up as an empty box until a reload.
- The README gives one list of localization delegates (`RawWidgetsLocalizations.delegate` and material_ui's
  `GlobalMaterialLocalizations.delegates`, with `RawWidgetsLocalizations.supportedLocales`) and says an app on
  material_ui needs no `flutter_localizations`; the example lists the same, and its pubspec no longer lists
  `flutter_localizations`. The Forms section spaces fields by `CivicSpacing.s24` and the action by `s32`, as
  `CivicSpacing` says; says Civic checks on save, with no `autovalidateMode`; and clears the form after a save. `CivicTextField`'s doc says
  what a form does to it: it is no form field, so a `Form`'s `reset()` and `validate()` pass it by and its text stays;
  clear its controller to empty it. `CivicHost`'s doc says how `brightness`, `theme`, `darkTheme` and `palette`
  combine, and that Civic has no density setting. The
  list page's bar names the page's place, and the README says where a phone row's tag stands.
- The Overview's "Corners of its own" tile, the README's example and `CivicThemeData.shapeLimits`' doc round a part's
  top corners and square its bottom ones, where they cut two diagonal corners.

## 0.9.0

- Needs ui_core 0.8.5.
- **Shapes an app can change, within Civic's laws.** Civic's corner steps live on the theme, in `CivicThemeData.shapeScheme` (ui_core's `RawShapeScheme`): 2, 4, 8, 12 and 16, round (`CivicThemeData.defaultShapeScheme`). `CivicThemeData.from`, the constructor and `copyWith` take an app's own scheme and hold each step to its band (`CivicThemeData.shapeLimits`): extraSmall 1–3, small 2–6, medium 4–12, large 8–16 and extraLarge 12–20. Past those, a public service's plain forms start to read as soft or as sharp. Corners stay round, and Civic opens no stroke and no depth: a field's 2 pt ink edge and a button's 4 pt seat are what keep it legible. A value past its band is held to the band's end, with a note in debug builds. A change of shapes moves across with the rest of the theme. A field, a select, a row, a table's cell and a notice (a panel, a banner, an inset, an error summary) stay square, and a radio, a switch and a monogram stay round.
- **A part's own corners.** A style's `corners` (ui_core's `RawCorners`) gives a part a step of the theme's scale at each corner. For example, `CivicStyle(corners: WidgetStatePropertyAll(RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none)))` cuts a card's two diagonal corners square. Civic opens a step per corner (`shapeLimits.cornerFreedom` is `perCorner`), from square to extra large. `RawCorner.full` is held to extra large, and a debug build says so once. Start and end follow the reading direction. A split button's halves and a joined toggle group take the override on their outer corners only, and a sheet on its top two. A style's `shape` still wins and is drawn as given.
- Every part with an outline of its own reads them: `CivicButton`, `CivicIconButton`, `CivicSplitButton`, `CivicTag`, `CivicBadge`, `CivicKbd`, `CivicTooltip`, `CivicChip`, `CivicToggleGroup`, `CivicSegmentedControl`, `CivicSlider` and `CivicRangeSlider` (their thumbs), `CivicRating`, `CivicCard`, `CivicSummaryCard`, `CivicSummaryList` (its card), `CivicCarousel`, `CivicImage`, `CivicReorderableList`, `CivicProgressBar`, `CivicMeter`, `CivicSideNavigation` (its chosen place), `CivicDialog`, `CivicPopover`, `CivicMenu`, the command palette and the bottom sheet. Their focus rings, clips and ink follow the outline they draw.
- A `CivicErrorSummary` takes the focus back and comes into view on every send that fails, as a public service's does. New `submission`: give it a new value for each send (a count of sends, say), and it takes the focus again even when the problems are the same as last time. A later send with other problems brings it into view too; it took the focus where it stood, above the view.
- `CivicSegmentedControl` and `CivicToggleGroup` stand the same whatever is chosen. Every face keeps room for its tick, so the band no longer flips between a row and a stack, or moves its faces, as the choice changes. A face that isn't chosen is a little wider, its words centred.
- On a phone at a large text size, a `CivicListRow`'s leading glyph or monogram and its chevron stand on a line of their own above its words. The title takes the row's whole width and keeps each word whole; at twice the text a 13-letter word broke mid-word beside a monogram. Every row of a list stands the same way, and at the reader's own text, or wider, nothing moves.
- By night a solid button's white words read at 5:1 or more on its face in every palette; they measured 4.5:1, the floor itself. The face is a few tones deeper.
- `CivicDatePicker`'s and `CivicFormat`'s documentation say where a typed date's order comes from (the app's locale, through ui_core's `RawWidgetsLocalizations.dateFieldPattern`) and how an app writes every date one way.
- **Breaking:** `CivicThemeData`'s constructor is no longer `const`, because it holds the scheme to its bands.
- **Breaking:** `CivicMetrics.corner` and `CivicMetrics.cardCorner` are gone; read `shapeScheme.corners.small` and `shapeScheme.corners.medium` from the theme. In `civic_parts.dart` (outside semver), `civicFloating` takes the panel's `shape`, `CivicFacePainter` takes a `shape` and a `textDirection` where it took a `radius`, and `CivicChoiceFace` takes a `corner` step where it took a `radius`.
- The gallery's Overview shows a card and a button with corners of their own. Foundations gives the corner steps from the theme.

## 0.8.0

- Requires ui_core 0.8.1.
- `CivicShellFrame` is `CivicAppShell`, the name every look's shell takes; `dart fix --apply` renames it. The old name stays, deprecated, until 1.0. It stands on ui_core's `RawAdaptiveShell` at every width: the places along a phone's foot, in a rail from 600 wide, the side navigation from 1024 (`modeFor`), and in a header where an app asks for the top mode.
- New `CivicAppShell.branches`: each place keeps its own stack of pages (`branches`, one builder each; `navigatorKeys`, `backBehavior`). A page pushed on a place stands beside the rail or the side navigation, heard and on Tab's way; on a phone the bar steps away for it (`hideBarOnPush`). Back pops it, choosing the place again goes back to its first page, and another place keeps its own pages. A toast shown once the page is popped keeps clear of the bar and the places.
- `CivicShellAction` is a class of its own (it was a `ShellAction`), with the same fields; an app that passed one where a `ShellAction` was asked for passes a `ShellAction`.
- `CivicPreview` and `CivicPresentation` move to `package:civic_ui/civic_host.dart`, the host layer (outside semver); `dart fix --apply` moves the import. An app that draws its pages from `civic_ui.dart` doesn't need it.
- Palettes: `CivicThemeData.palettes` holds Civic's six as ui_core's `RawNamedPalette` (an id to store, a label to show, the swatch by day and by night); `CivicThemeData.light(palette:)`, `CivicThemeData.dark(palette:)` and `CivicHost(palette:)` take one, an app's own palette too (its first swatch is the action). `CivicThemeData.preset(id, brightness)` finds one by its id. `CivicThemeData.presets` is gone; use `palettes`.
- By night the info tone's words and marks are a fuller blue (#ADD4FF; they were #BFDDFF), so an info tag stands apart from a neutral one in every palette (ui_core_test's tone check).
- `CivicRadio.leading`: a part drawn between the circle and the words, on their first line (a palette's swatch, a country's flag), out of the answer's name. The example's palette picker shows each palette's colour with it.
- `CivicHost` blends a change of theme (day to night, another palette) over 200 ms, as Material's `AnimatedTheme` does; it snapped.
- Removed what 0.7.0 deprecated: `CivicCalendar.dayWidth` and `CivicThemeData.contrastRatio` (use `RawPalette.contrastRatio`; `dart fix --apply` moves it).
- `CivicSkeleton.label` is `semanticLabel`: it is only spoken. `dart fix --apply` renames it.
- `CivicSelect` takes its column's width, as a text field does; from 600 wide it stopped at 320. Give it a narrower box for a short answer. `CivicSelect.maxWidth` is gone with the cap; an app that sized a box by it gives the box its own width.
- `CivicDatePicker`'s typed date takes its line, the Choose date button at its end or, where the two don't fit, under it; the day, the month and the year stand the same room apart (a one-figure day stood nearer its slashes).
- New `isQuestion` on `CivicRadioGroup`, `CivicToggleGroup`, `CivicSegmentedControl`, `CivicSlider` and `CivicRangeSlider`: a question of its own on a page that asks a few stands at a fieldset's legend size. Otherwise a radio group's label stands at every field label's size and weight (it stood at the legend's, larger than the fields beside it).
- Glyphs grow with the reader's text as words do: a chip's, a list option's and a menu row's, the tree's, a multi-select's and a toggle group's, a table's tick, a file upload's and a swipe action's. A monogram's initials grow too, within the circle (they were held at one size).
- A `CivicErrorSummary` that comes in above the view of a scrolled form (sent from its foot) brings the page back to its start where the whole summary shows from there, the summary where the page sets it; else it scrolls into view with 16 of room above it (it came in under the view's top edge).
- A `CivicListRow`'s `leading` (a monogram, a glyph) stays out of the row's name, which it would only repeat; its `trailing` status is read after the words.
- A `CivicSwipeActions` row's menu button is a control of its own (its own node, a button a screen reader reaches; it was merged into the row's name), and a pointer over the row or the button greys them as one row.
- From 1024 wide a scaffold's `CivicTopBar` hangs its `leading` control (the way back) in the gutter before the words, at most the gutter wide, so a pushed page's title keeps the column line (it moved about 44 right as a page was pushed).
- `CivicTextField`'s documentation gives the way to check a form's answers (the error at the field and in the summary) and the room between fields; `CivicTheme`'s and `CivicToaster`'s say the host mounts them.
- The example is one app to copy, a reading list: the host by day, by night or as the device is, in any of the six palettes (each shown by its name and its colour); `CivicAppShell.branches` with three places; a list with a page pushed for each book; a form that checks its answers, with a date; a dialog popped with its answer; the settings. The gallery is `example/lib/gallery.dart`.
- The README is rewritten: the install line that makes every snippet compile, the host as the one mount, and how to build an app (the shell, a list and its pages, forms, dialogs, a palette picker that shows each palette's colour), with a table of the building blocks. Every Dart block in it compiles in the tests.

## 0.7.1

- A stacked summary list (under 560 wide) keeps a row's padding whole when the row has no Change link: its answer stands as far over its rule as its question under the rule above, as a row with a link does (under a finger it stood 6 nearer its rule than its neighbours, with nothing there to make room for). Such a row is 6 taller under a finger; rows with a Change link, and every row from 560 wide, are unchanged.

## 0.7.0

- Requires ui_core 0.7.2. Civic's tap floors are ui_core's: 40 by 40 for a finger (it was 48) and 24 by 24 for a pointer. `CivicThemeData.floorsHold` and its assert hold a theme to them; a floor can still rise. Civic's own faces keep their size (a button, a field and a row stand 48), so only what stood on the floor moves: under a finger a calendar's day, a summary list's and an error summary's links, a date's figures and a toggle group's least segment stand on 40.
- A calendar's day is a finger's floor (40) tall and wide at least, under a pointer too (it was 48 under a finger and 44 under a pointer), so a date picker's calendar is a little narrower. `CivicCalendar.dayWidth` is deprecated.
- `CivicMultiSelect`'s chosen answers, `CivicPagination`, `CivicBreadcrumbs` and `CivicButtonGroup` stand their parts their gap apart face to face, their targets reaching into the room between (ui_core's `RawChipGroup`): two runs of chosen answers no longer stand the gap and the targets' slack apart.
- Six palettes: `CivicThemeData.presets` is civic (the default), harbour, indigo, heather, plum and slate, by `CivicThemeData.preset(id, brightness)`. Each is an action colour; Civic's words, errors, successes and focus stay the same in each. The example's Foundations page opens on the six.
- A colour `CivicThemeData.from` takes to 7:1 keeps its hue as ui_core's `RawPalette.readableTone` keeps it (Material's colour space), and a solid button's face by night (its colour at full strength at the lightest tone white words read on) and a floating surface's edge by night are found by the same walk: the default error and success inks by day move a little; Civic's night buttons keep their colour. `CivicThemeData.contrastRatio` is deprecated; use `RawPalette.contrastRatio`.
- New `fontFamilyFallback` on `CivicThemeData.from` and `CivicTextTheme.standard`: every step of both ramps, codes too, and Flutter's own text under Civic fall back on those families after Civic's Noto Sans Arabic.
- An app's own face (`fontFamily` with no `fontPackage`) keeps Civic's bundled Noto Sans Arabic behind it; it was named without its package and missed.
- `CivicTheme` sets the text under it in its own theme's ramp; it took the ramp of the theme above it (the default, with none), so plain text under a theme of an app's own face or a night theme on a light platform read in the wrong face or ink.
- A `CivicTopBar` standing alone (anywhere but a `CivicScaffold`'s or a `CivicScreen`'s `topBar`: in the page, a pane, a sheet) centres the page's frame on its own width, as the band it is. In a section narrower than the window it took the window's frame inset, so on a 1440 window a bar 880 wide set its title in a column about 120 wide. A scaffold's or a screen's top bar spans the window and stands as before, in line with the page's column.
- The README opens with a whole app in 12 lines and links the docs and Stint.

## 0.6.1

- Requires ui_core 0.6.1.
- The gallery's and the inventory's `CivicWheelPicker` write their hours and minutes in the app's digits (Arabic's ٠٩ and ٣٠), with ui_core's `formatHour` and `formatMinute`, as Material's time picker does, and the wheel's example in its documentation shows how. Before, they were ASCII digits in every language. English reads as before.
- The gallery's and the inventory's time wheel keeps its hour left of its minutes in every language, as Material's time picker keeps them (right to left, they give the minutes' column first); the wheel's documentation says so. Before, right to left put the minutes left of the hour.
- `CivicFormat`'s documentation says its shapes and digits are English in every language, and points to `RawWidgetsLocalizations.formatTimeOfDay` for an app's own time.

## 0.6.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests).
- Types take ui_core 0.6.0's names: each `style` parameter and style field is a `RawStyle` (it was `DesignStyle`), and the `styles` of `CivicChoiceFace`, `CivicOptionRow`, `CivicOptionFace`, `CivicPlacesBand`, `CivicPlacesRail`, `CivicPlacesSide`, `CivicBarPlace`, `CivicSidePlace` and `CivicSliderThumb` a `List<RawStyle?>`; `CivicThemeData.tapTargets` is a `RawTapTargets`, `CivicTree.controller` a `RawTreeController`, `CivicShellFrame.modeFor` gives a `RawNavigationMode` and `civicInventory` is a `RawInventory`; `CivicMenu.builder` and `CivicPopover.builder` take a `RawOverlayAnchor`. ui_core keeps each old name but `DesignInventory` as a deprecated alias of the same type, and `dart fix --apply` moves them all.
- Under a finger a `CivicCalendar`'s day stands 48 tall, the look's tap floor, so its plate fills the tap target ui_core 0.6.0 gives it; under a pointer it stays 44. The plate stood 4 short of its target, and a week's plates 4 apart.
- A calendar writes its days with the day's own label (`RawCalendarDayDetails.label`), in the app's digits, as Material's does.
- A toast stands above `CivicPageBody`'s action foot in an app-sized window (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its footer buttons. On a 900 window it covered the page's one action.
- While a `CivicMenu` or `CivicPopover` is open, the tooltip of the control that opened it stands down, as a Material menu button's does. With the pointer resting on the control (on the web, a click a screen reader's node takes), the tip came up over the open menu.

## 0.5.1

- By night a toast stands on the raised band inside an edge that reads at 3:1 against the page, so it reads as its own surface. It stood on the top bar's night band, about as dark as the page, with no edge.
- A date picker's Choose date button and the typed date beside it stand one height, as controls in a row do, at any text size. On a touch screen the button stood 48 beside a 52 field, and at twice the text it stood taller than the field. A date range's button and its two fields likewise.
- A calendar's header centres the month's name, with the way to the month before at the start and the way to the month after at the end. The name stood at the start with both arrows at the end.
- By night a popover, a date picker's calendar, a menu, an open list and a dialog stand on the raised band inside an edge that reads at 3:1 against the page. The popover and the calendar stood on the page's own face (about 1.1:1 against the page) on a faint hairline.
- The list a `CivicSelect`, `CivicCombobox` or `CivicMultiSelect` opens floats as a popover, a menu, the date picker's calendar and a dialog do: rounded, on a hairline, with the soft shadow under it. The 2 pt ink edge is a field's alone again; 0.4.1 had squared the list onto it.
- A date picker's calendar opens clear of the whole field, its label and help too, as Material's menus open clear of their field. Low on a window it opened above the typed date, over the field's label.

## 0.5.0

- Needs ui_core 0.5.1.
- **Breaking:** parameters and fields take the names Flutter's widgets give the same jobs. `dart fix --apply` moves each call and read below; the old names are gone.
- `CivicInput`: `label`, `hint`, `error` and `obscure` are `labelText`, `hintText`, `errorText` and `obscureText`, as on `TextField` and `InputDecoration` (and as `CivicTextField` already names them).
- `CivicShellFrame`: `places` and `onSelected` are `destinations` and `onDestinationSelected`, as on `NavigationBar`.
- `CivicHost` and `CivicPreview`: `light` and `dark` are `theme` and `darkTheme`, as on `MaterialApp`. `CivicPreview.activeIndex` is `selectedIndex`.
- `CivicPageDots`: `count`, `index` and `onChanged` are `pageCount`, `selectedIndex` and `onPageChanged` (`PageView`).
- `CivicStepIndicator.current` is `currentStep` (`Stepper`), `CivicIconButton.selected` is `isSelected` (`IconButton`), and `CivicBadge.max` is `maxCount` (`Badge.count`).
- On a wider screen a `CivicDialog`'s and a `CivicSheet`'s actions are laid out by ui_core's `RawActionBar`: side by side from the start, the main action first, while they all fit; else one column, every button its width, the main action on top. Before, a `Wrap` put the action that no longer fitted alone on a second line, and a stack kept each button at its words' width. On a phone they stand one under another, the whole width, as before.
- `CivicDatePicker` opens its calendar on the side of the field that holds the whole month, as ui_core's `RawPopoverFit.whole` places it. Before, a field low on a phone could open it below in the room left, the month cut off.
- `CivicCombobox`'s and `CivicMultiSelect`'s text input reads as expanded while its list shows and collapsed once it closes, as a combo box does; the combobox's chevron points up while the list is open.
- A `CivicSelect` opened from the keys puts them on its chosen answer as the list opens, without waiting a frame.
- At large text on a phone `CivicPagination`'s previous and next links and `CivicColorPicker`'s swatch names wrap their words beside their arrow or well. Before, they ran off the screen's edge.
- On a phone a toast stands above `CivicScaffold`'s navigation bar (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its navigation bar. It used to cover the bar.

## 0.4.1

- Needs ui_core 0.4.1.
- `CivicTextField`'s line tap, which focuses the entry from the padding beside its words, is out of the semantics
  tree, as Flutter's text field keeps its own: a screen reader's tap reaches the entry's own. With ui_core 0.4.1 the
  entry is then the field's one node, named by its label, as a clear key (`suffixIcon`) comes and goes with the first
  letter; on the web a new node there was a new input, and the keys typed while it was made were lost.
- By night a solid `CivicButton` (and a destructive one) keeps its weight: its face is the action's (or the error's)
  own hue, deep enough to carry white words at 4.5:1, where it was the pale tone that colour takes for words on the
  night page, with dark words. A pointer over it deepens it, by day and by night.
- `CivicCombobox` ends in the select's chevron, as far in, so it reads as a box that opens a list; a press on the
  chevron opens it as a press on the box does.
- The list a `CivicSelect`, `CivicCombobox` or `CivicMultiSelect` opens stands on the field's own 2 pt ink edge,
  square, so it reads as the field's: it was a card on a grey hairline and a soft shadow. Under the keys' yellow
  plate the chosen answer is marked by its bold words and tick alone; its inset rule, drawn over the plate, read as
  a gap at the list's edge by night and a second, heavier edge by day.
- On a phone the current place's bar stands at the place's foot, under its name. At its top it stood on the band's
  rule against the page and read as an underline on whatever scrolled behind it. While the keys are on the place,
  the focus plate's ink bar says it alone.

## 0.4.0

- **Breaking:** stands on ui_core 0.4.0. Flutter 3.47 or later, as before.
- **Renamed:** the ui_core types in this package's API take ui_core 0.4.0's `Raw` names. For example, `CivicCalendar.controller` is a `RawCalendarController`, and `CivicColorPicker.controller` is a `RawColorController`. The old names still work as deprecated typedefs, and `dart fix --apply` renames them.
- `CivicRadioGroup` is built on Flutter's `RadioGroup`, with a `RawRadio` for each `CivicRadio`. `CivicSegmentedControl`'s segments and `CivicColorPicker`'s named swatches are the radios of a Flutter `RadioGroup` too. The keys work as before, Home and End on a segmented control included.
- As with Flutter's radios, a press, Enter or Space on the chosen answer, segment or swatch keeps it chosen and no longer calls `onChanged`. A `CivicRadio` with `toggleable: true` clears the choice instead. A radio shows hover and focus while focus highlights are traditional (on a desktop, or once a mouse or a key was used), so its focus also shows after a mouse click. On iOS and macOS an unchosen radio reads as not selected.
- A `CivicIconButton` that is on, and a selected `CivicChip`, read to a screen reader as a selected button, as Flutter's `IconButton(isSelected:)` does, rather than as a switch.
- `CivicTooltip` is built on Flutter's `RawTooltip`. It shows on hover after half a second, on keyboard focus and on a long press, and rises on the look's spring, as before. Run the pointer along a row of controls, and each tip waits its turn, as Flutter's do. Before, the next tip showed at once. A press hides a tip the pointer brought, as Flutter's do; before, the tip stayed while the control was held. Over no `Overlay`, as on a toast shown above the app's `Navigator`, it gives its words to a screen reader and floats no tip.

## 0.3.2

- Stands on ui_core 0.3.4.
- The yellow focus plate keeps its dark ink bar in light and dark themes.
- Switches and tabs tint their surface on hover and deepen the tint while pressed.
- `CivicRadioGroup`, `CivicSegmentedControl` and `CivicColorPicker`'s named swatches are radio groups built on Flutter's `RadioGroup` through ui_core's `DesignRadioGroup`. Each is one Tab stop, on the chosen answer or the first that can be chosen, and the arrow keys move the choice, wrap at the ends and pass over answers that cannot be chosen. A `CivicRadio`'s own `focusNode` stays its focus node.
- Right to left, an underlined part (a link, a back link, a breadcrumb, a summary row's or an error summary's link, a
  card's title, a page number, a tab, a sortable heading, the accordion's and the details' toggles, the top bar's way
  home, the skip link) draws one line under each line of its words, at the depth of its deepest word. Under Arabic
  words the line stepped up at every space, whose face is shallower than Noto Sans Arabic's.

## 0.3.1

- A calendar's month stands at most `CivicCalendar.monthWidth` wide (392: seven days of 56, near Material's calendar),
  from the start of its column, and widens only as far as the reader's larger text needs (`CivicCalendar.monthWidthOf`).
  On a wide page a month stretched to the page's width, its days 200 apart. Its words (the month's name, the weekdays,
  the days) grow at most twice with the reader's text (`CivicCalendar.textScaleMost`), as Material's calendar on a
  phone: at three times a phone's days broke mid-number.
- The date picker's, the date range picker's and the time input's typed figures grow at most twice with the reader's
  text, as Material's typed date does. The question above them keeps growing. At three times the text a date
  outgrew a phone's well.
- A field's question is read once (ui_core 0.3.2). Civic's fields no longer set `mergeSemantics: false`: where a
  control already says the question (the number field's stepper, the time input, the date picker), the field no
  longer says it again over it, and every control keeps a node of its own. A date range's ends say From and To under
  the question, not the question twice.
- The inventory's wheel of hours and minutes names its columns in the app's language: ui_core's
  `DesignLocalizations.timePickerHourLabel` and `timePickerMinuteLabel`, in its 30 languages. It said "Hour" and
  "Minute" in English in every one.
- A `CivicRadioGroup` is one stop for Tab, as Flutter's `RadioGroup` and a browser's radios are: Tab and Shift+Tab
  come to the chosen answer (the first, while none is) and leave the group, where a second Tab walked its answers one
  by one. The arrow keys move the choice, Left and Right swapped right to left, and pass over an answer that cannot
  be chosen.

## 0.3.0

Civic now has its own version of every common part, in the same look: large type, plain words, the yellow
keyboard focus, by day and by night, right to left, and at twice the text size.

- Inputs: `CivicTextArea`, `CivicNumberField`, `CivicCodeField`, `CivicSlider` and `CivicRangeSlider`,
  `CivicRating`, `CivicMultiSelect`, `CivicSegmentedControl` and `CivicToggleGroup`, `CivicChip`,
  `CivicColorPicker` and `CivicWheelPicker`.
- Dates and times: `CivicCalendar`, `CivicDatePicker`, `CivicDateRangePicker` and `CivicTimeInput`.
- Menus and overlays: `CivicMenu`, `CivicPopover`, `CivicTooltip`, `CivicSplitButton`, `showCivicBottomSheet`,
  `showCivicSideSheet`, `showCivicActionSheet` and `showCivicCommandPalette`.
- Containers and layout: `CivicCard`, `CivicAccordion`, `CivicGrid`, `CivicScrollArea`, `CivicSplitView` (one pane
  at a time below 600 wide), `CivicCarousel` with `CivicPageDots`, `CivicImage`, `CivicReorderableList`,
  `CivicSwipeActions`, `CivicTree` and `CivicActionBar`.
- People and figures: `CivicAvatar` and `CivicAvatarGroup`, `CivicBadge`, `CivicKbd`, `CivicAmount`,
  `CivicKeyFigure` and `CivicStepIndicator`.
- Progress and data: `CivicSpinner`, `CivicProgressBar`, `CivicMeter`, `CivicSkeleton`, `CivicPullToRefresh`, and
  `CivicLineChart`, `CivicAreaChart`, `CivicBarChart`, `CivicPieChart` and `CivicSparkline`. Each chart can show its
  figures as a table, and says a missing figure in words.
- The controllers and values these parts take (calendar, time, wheel, code, command, range and colour) are
  exported with them.
- `CivicButton` can show that it is working (`busy`, `busyLabel`): it keeps its focus and ignores presses until
  the work is done.
- `CivicLink`, breadcrumbs, pagination, summary-list actions and error-summary items (and the new `CivicCard`) can
  take a `url`, which opens as a web link does (in a new tab with Ctrl or ⌘ on the web). Civic now depends on
  `url_launcher`.
- A table that needs more room than there is shows each row as a block instead of scrolling sideways, and a
  column is at least as wide as its longest word.
- Toasts taller than the screen scroll, with the newest in view.
- Screen readers: a page's heading names the page; a field's placeholder is read only where there is no help or
  error; `CivicIconButton` can be a toggle (`selected`, `semanticValue`); `CivicListRow` takes a `semanticValue`;
  and `CivicNotificationBanner.announce` says whether a banner is read as it appears.
- A list group draws no divider for a row that shows nothing.
- A focused page number or sortable table heading shows one line, the ink bar under the yellow plate, where
  it kept its underline over the bar. Right to left, a sortable heading's underline keeps clear of Arabic's
  tails, as a link's does.
## 0.2.2

- Tabs keep a solid selection marker up to the ends of a scrolling strip.
  Arabic labels share the same baseline as other labels and keep clear of their underlines.
- The top bar grows with the title. On wide screens, the service name in the side navigation
  aligns with the first line of the page title.
- Bottom navigation and rail destinations use the system text size. At larger sizes, labels wrap
  and the bottom bar can use additional rows.
- Long attachment names wrap so readers can see the extension. Sortable table headings keep each word
  whole and place the sort arrow below the label when space is tight.
- Select and combobox highlights follow the inside corners of the menu.
- The embedded permit service keeps the gallery’s language and reading direction. The timeline example
  shows Arabic dates in Arabic, and the RTL Back link draws one chevron.
- Links that run an action are announced as buttons.

## 0.2.1

Fixes for what a reader sees, from a look at 0.2.0 in the gallery.

- The side navigation (from 1024 wide) is as wide as its words need at the reader's text size, from 240 to a third of
  the window: at twice the text the service's name and the places wrap by words, never inside one, and the app's act
  ("Apply for a permit") stands on one line at the reader's own size. The choice moving along the places leaves its
  width alone.
- More tabs than fit (a phone at twice the text) say so: the strip fades at an edge with tabs past it, and a chevron
  there points on, mirrored right to left.
- Right to left, a tab's words no longer settle as it is chosen: an underlined label's words stand lifted clear of
  the underline, and a chosen label's now stand there too.
- A keyboard focus reads by night: the bar under the yellow plate meets the page in the words' light ink where the
  plate's dark ink would vanish into the dark ground, 3:1 against the page either way (`CivicThemeData.focusBar`).
- The gallery's app frame names its service one way.

## 0.2.0

Needs ui_core 0.3.0. Civic stops writing what ui_core now does, and keeps its painting: it looks as it did and moves
as it did or better. No public name changed.

- The dialog is ui_core's `DesignDialogRoute` under Civic's painting. Its scrim comes up on Civic's panel spring under
  a dialog that stands whole from its first frame; the focus stays inside it and goes back to what opened it. A dialog
  that must be answered (`barrierDismissible: false`) is an alert to a screen reader, and now Android's back leaves it
  open as Escape always did: only its own buttons close it. Under Reduce Motion it is up within 150 ms, a short fade
  (it was there at once).
- `CivicTabBar` is ui_core's `DesignTabBar` under Civic's painting: one tab stop, the arrow keys moving along it
  (mirrored right to left, Home and End to the ends) and choosing the tab they reach; a screen reader hears each tab
  with its place ("Tab 1 of 3"); the chosen tab's bar comes on Civic's state spring and the strip scrolls it into view.
  Each tab keeps the room its label takes in bold, so a chosen tab's label is never cut and the tabs beside it stand
  still.
- `CivicShellFrame` is ui_core's `DesignAdaptiveShell` at Civic's widths (a bar below 600, a rail to 1024, the site's
  side navigation from there; `CivicShellFrame.modeFor`). The places are one tab stop: the arrow keys move along them
  and Enter or Space picks one; F6 moves the focus between the places and the page. A screen reader hears each place
  as a tab with its place, and the side navigation as the navigation menu. A phone's bar springs away under a pushed
  page. `CivicNavigationBar` and `CivicSideNavigation` on their own are as they were.
- `CivicCombobox` takes a `search` in place of `options`, for answers looked up as the reader types (a register): the
  list says "Loading" in words while it looks (nothing spins), and when the search fails it says so, with "Try again"
  under it, which a press or Down and Enter runs again.
- On material_ui's `MaterialApp`, the page change an app puts in its `ThemeData` (`civicPageTransitions`) now plays
  under `CivicTheme`: the Material theme Civic puts under its parts had the default page change, which a
  `MaterialPageRoute` under them read (a Mac played the Cupertino slide).
- The pub.dev page: the homepage is the live gallery, the README opens with a picture of Civic at desktop and phone
  width and the links to the gallery and the API, and the package shows six screenshots. Install with
  `flutter pub add civic_ui material_ui`: the example and the tests stand on `material_ui`, as Flutter 3.50 asks.
- `dart doc` documents the package with no warnings.

## 0.1.1

Needs ui_core 0.2.1.

- Reduce Motion on iOS calms Civic too. Flutter puts iOS's Reduce Motion in dart:ui's
  `AccessibilityFeatures.reduceMotion`, not in `MediaQuery.disableAnimationsOf`, which was all Civic read, so on an
  iPhone with Reduce Motion on, Civic's colour and opacity changes kept their usual pace and a dialog's scrim still
  faded in. Civic now reads ui_core's `designReduceMotionOf`, which also covers Android's Remove animations and the
  web's `prefers-reduced-motion`: under any of them a colour or opacity change is a short fade, settled within
  150 ms, and a dialog's scrim is up at once. Civic's moves were critically damped already and stay as they were.
- From ui_core 0.2.1: a list or menu gives the focus back to what opened it as it closes, a combobox's list no
  longer opens on focus given back to its field (only on a tap, Tab, Down or typing), and Home and End in a list keep
  the row they reach in view.
- The example service says its counts in Arabic in the form each number takes (zero, one, two, few, many and other,
  CLDR's), where it had one form for every count: "5 شوارع", "23 شارعًا", "100 شارع".
- The tests run in tiers. `flutter test --exclude-tags goldens,sweep` is the everyday run: every screen of the
  example once, the settings dealt round them (each width, each theme, right to left, twice the text), and every
  part's specimen once, by day and by night in turn. Every screen in every setting, and every specimen both ways, is
  tagged `sweep`; `flutter test` runs every tier. The doc examples' test lets an example that loads a font finish, and
  runs the frame the font change asks for, so it passes on Flutter 3.50 as on 3.47.

## 0.1.0

- First release. Civic, the plain look of public services, on ui_core: the theme by day and by night, Atkinson
  Hyperlegible Next and Mono (with Noto Sans Arabic for right-to-left pages), and the parts a service is built from:
  buttons that say what happens next, links and the back link, breadcrumbs, text fields sized for their answers, the
  password field, the date input, the file upload, radios with hints, checkboxes, the select, the combobox and the
  switch under a fieldset's question, the search field, the error summary, the answers summary and its card, list
  rows and tags, the table, the timeline, pagination, the inset rule, the warning, the details reveal, the
  confirmation panel and the banner, the empty, loading and error states, the top bar, the navigation bar, the side
  navigation and the tabs, the page with its skip link, the dialog and the toast.
- An app below 1024 wide, the service's site from it (`CivicLayout.isApp`). In an app: the top bar's way back and the
  page's place (`CivicTopBar.backButton`), lists as rows on cards (`CivicListGroup`, `CivicListRow` with its
  chevron, its `endIcon` and its `selected` mark), radios, checkboxes and the answers summary on cards by themselves,
  the page's one act kept at its foot while the page scrolls and above the keyboard (`CivicPageBody(action:)`), the
  places along a phone's foot and in a rail on a tablet, a tablet's page on a centred measure. On the site: the
  masthead, the side navigation and one measured column.
- White cards on a cool ground (`CivicThemeData.ground`), no strokes round them, corners of 4 on a control and 8 on a
  card; the strong ink edge is a field's alone, a secondary button the action's tint, and only an open list and a
  dialog cast a soft shadow.
- An app's frame: `CivicHost` round the app, `CivicShellFrame` for its places (along a phone's foot, in a rail from
  600 wide, down the start under the service's name from 1024) and its one main action, `CivicScreen` for a page,
  and `CivicPage` and `CivicSheetPage` for a router's pushed pages and raised tasks.
- `CivicPageRoute`, Civic's page change in any app, and `CivicPageTransitions`, the same for a Material theme on every
  platform, which `CivicHost` puts in place, and `civicPageTransitions`, the same as a map an app on Flutter's own
  `MaterialApp` puts in its `ThemeData`: nothing travels. The page's ground covers the page left, then the new
  page's words fade in; going back is the same the other way. On iOS a page also pops with a swipe from the screen's
  leading edge (ui_core's `DesignSwipeBackPageTransitionsBuilder` round Civic's change); Android's back pops a page
  and closes an open list or dialog first.
- A wide window keeps a service's pages in one centred frame: the top bar's words stand still from page to page,
  `CivicScaffold`'s side navigation starts its places under them (`CivicLayout.navigationOffset`), and every page ends
  where the frame ends. The side navigation is words alone; the navigation bar keeps its glyphs.
- The combobox's box keeps the focus after Enter takes an answer, and typing goes on in it, in a browser too (it
  takes Enter in `onEditingComplete`, with no `onSubmitted`); a search field and a submitting text field give the
  focus up.
- `CivicFormat` writes dates, times and counts in plain words ("3 November 2026", "5:30pm", "today").
- Make it yours: your brand's colour (held to 7:1 against the page, by day and by night) and face through
  `CivicThemeData.from`, each part's slot in the theme, or one part's `style:`. The yellow focus over its ink bar, the
  fields' 2 pt edges and the 48 and 24 tap targets stay the look's.