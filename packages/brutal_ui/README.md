# brutal_ui

Brutal is a neo-brutalist design system for Flutter: square controls on a 4-pixel grid, 2-pixel rules, one flat block
of colour a screen and hard shadows under what you can press, across a full kit of navigation, forms, lists,
overlays and charts, in its own palette or yours, by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/desktop_light.webp" width="72.7%" alt="Brutal on a 1024 × 768 desktop by day: the book list in 2 px ruled rows beside the open book's form, an orange Save on a hard shadow.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/phone_light.webp" width="25.2%" alt="Brutal on a 375 × 812 phone by day: the book list in ruled rows with flat colour tags, above the bar of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Brutal on a 1024 × 768 desktop by night: the same list and form on a near-black page, rules and shadows kept.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/phone_dark.webp" width="25.2%" alt="Brutal on a 375 × 812 phone by night: the book list and the bar of places on a near-black page.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=brutal) · [API
reference](https://pub.dev/documentation/brutal_ui/latest/)

## Install

```sh
flutter pub add brutal_ui
```

## A first app

```dart
import 'package:brutal_ui/brutal_ui.dart';

void main() => runApp(
  const BrutalApp(
    home: BrutalScreen(
      topBar: BrutalAppBar(title: 'Books'),
      body: BrutalListGroup(children: [BrutalListTile(title: 'Stoner')]),
    ),
  ),
);
```

`BrutalApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `BrutalApp.router` for a router, `locale`,
`builder` and the rest, as `CupertinoApp` does) and Brutal's own: `theme`, `darkTheme`, `palette`, `brightness`
(null follows the device) and `density`. A new project on Flutter 3.50 starts on `MaterialApp` with material_ui in
its pubspec: swap `MaterialApp` for `BrutalApp`, drop the material_ui import, and remove the dependency if nothing
else uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Brutal's palette and two of the app's own. `example/lib/gallery.dart`
(`flutter run -t lib/gallery.dart`) opens Admit, a city's week of tickets, then every part's page, by day and by
night; Admit's checkout takes the saved demo card and any three-digit security code, and its bookings last for the
session.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `BrutalApp`, `BrutalHost`, `BrutalPageRoute`, `BrutalAppShell` (`.branches`), `BrutalShellAction`, `BrutalScreen`, `BrutalScaffold`, `BrutalAppBar`, `BrutalSplitView`, `BrutalNavigationBar`, `BrutalNavigationRail`, `BrutalSideNavigation`, `BrutalTabBar`, `BrutalMenuBar`, `BrutalBreadcrumb`, `BrutalPagination`, `BrutalPageDots`, `BrutalStepProgress`, `showBrutalCommandPalette` |
| Forms | `BrutalButton` (`.filled`, `.text`), `BrutalIconButton`, `BrutalFloatingButton`, `BrutalSplitButton`, `BrutalButtonGroup`, `BrutalLink`, `BrutalFormField`, `BrutalFieldLabel`, `BrutalFieldMessage`, `BrutalTextField`, `BrutalPasswordField`, `BrutalSearchField`, `BrutalCodeField`, `BrutalInputGroup`, `BrutalCombobox`, `BrutalTagInput`, `BrutalSelect`, `BrutalCheckbox`, `BrutalRadio`, `BrutalSwitch`, `BrutalSegmentedButton`, `BrutalToggleGroup`, `BrutalChip`, `BrutalSlider`, `BrutalRangeSlider`, `BrutalStepper`, `BrutalRating`, `BrutalWheelPicker`, `BrutalDatePicker`, `BrutalDateRangePicker`, `BrutalTimePicker`, `BrutalCalendar` |
| Lists and data | `BrutalListGroup`, `BrutalListTile`, `BrutalSectionHeader`, `BrutalSwipeRow`, `BrutalReorderableList`, `BrutalTable`, `BrutalDataTable`, `BrutalDescriptionList`, `BrutalTree`, `BrutalBlock`, `BrutalSurface`, `BrutalDisclosure`, `BrutalRule`, `BrutalMedia`, `BrutalCarousel`, `BrutalAvatar`, `BrutalAvatarGroup`, `BrutalKbd` |
| Overlays | `BrutalDialog`, `showBrutalDialog`, `showBrutalSheet`, `showBrutalSideSheet`, `showBrutalActionSheet`, `BrutalMenu`, `BrutalPopover`, `BrutalTooltip`, `BrutalHoverCard` |
| Feedback | `showBrutalToast`, `BrutalTag`, `BrutalBadge`, `BrutalNotice`, `BrutalStateView`, `BrutalProgressBar`, `BrutalSpinner`, `BrutalSkeleton`, `BrutalMeter`, `BrutalTimeline` |
| Charts | `BrutalLineChart`, `BrutalBarChart`, `BrutalAreaChart`, `BrutalPieChart`, `BrutalSparkline` |

## Colour

Brutal ships one palette, its own, by day and by night: a signal orange and a lime lead block on a white page, black
words on every block (`BrutalColors.light`, `BrutalColors.dark`, `BrutalThemeData.light()` and `.dark()`).
`BrutalApp` and `BrutalHost` take it when given no theme or palette.

- **Your brand's signal.** `BrutalThemeData.from(signal:, lead:, brightness:)` builds Brutal round your signal (the
  main button's colour) and lead block, with `blue:`, `pink:` and `violet:` for the other blocks; words stay black
  on every block and the page's words keep 4.5:1.
- **Every colour your own.** Start from `BrutalColors.light()` or `BrutalColors.dark()` and `copyWith` the page,
  the surface, the inks, the signal, the danger and the blocks; `BrutalThemeData(colors:)` wears them.
- **A palette menu.** `BrutalThemeData.defaultPalette` is Brutal's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`, its signal first). List it with the app's own, with
  `BrutalPaletteSwatch(palette)` (its swatches as stripes in a square ruled in ink, an icon's size) in a
  `BrutalListTile`'s `leading`, as the example's settings do, and hand the chosen one to `BrutalApp(palette:)`:
  `BrutalThemeData.fromPalette` gives Brutal's own for the default and builds Brutal round an own palette's first
  swatch.

A notice's tones (ink, lime, orange, red) keep their hues in every palette, so a success never reads as a warning.

```dart
final app = BrutalApp(
  theme: BrutalThemeData.from(
    signal: const Color(0xFF4F7BFF),
    brightness: Brightness.light,
  ),
  darkTheme: BrutalThemeData.from(
    signal: const Color(0xFF6B8FFF),
    brightness: Brightness.dark,
  ),
  home: const BrutalScreen(body: Text('Shelf')),
);
```

**Checking it.** Pump a page in your palette, by day and by night, and run ui_core_test's checks over it:
`meetsGuideline(contrastFloorGuideline)` for every word and icon against what it sits on, and `DesignToneCheck` for
status tones that stand apart. brutal_ui's own suite runs them over Brutal's palette and five more built this way,
which the [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/) gives as code to copy
(poster, zine, riso, blueprint and acid).

## Make it yours

- **Light and dark.** `BrutalApp(brightness:)` left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it. A new brightness or palette blends: every colour of the page eases to it.
- **Density.** `BrutalDensity.standard` (48 px controls), `.comfortable` (44) and `.compact` (40), set by
  `BrutalApp(density:)` over both brightnesses, or by `BrutalThemeData.light(density:)` and its kin. Left null it
  follows the platform, as `VisualDensity.adaptivePlatformDensity` does. It moves controls; list rows and navigation
  keep their height, and every tap target stays at 40 by 40.
- **Corners.** None: every box is square, so a style's `shape` and `corners` aren't read.
- **Typeface.** `BrutalThemeData.from(typeface:)` takes a `BrutalTypeface` for every part and the Material theme
  under them; give the family's cap height so words sit centred in their cells.
- **One part, or one subtree.** Every part takes `style:` (a `BrutalStyle`) and reads its slot in the theme
  (`BrutalThemeData.chipStyle`, `.dialogStyle` and so on); each part's documentation says which fields it reads. Each
  field resolves per state, and a value left null falls through to the next layer. A style's `side:` and `edge:` set
  the rule's colour; its width is always the theme's `borderWidth`, the one heavy rule. A pointer over a part changes only
  the cursor: hover is a desktop's wash, not Brutal's, but the hovered state reaches every style, so an app can add one.
  `BrutalTheme(data: BrutalThemeData.dark())` restyles one subtree, and `BrutalTheme.of(context)` reads the theme
  in scope.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:brutal_ui/brutal_parts.dart`, the shared helpers; use `brutal_ui.dart` everywhere else. The parts library
  serves copied parts and follows semantic versioning with the main library.
- **Pages.** Under `BrutalApp` every route takes Brutal's page motion (a pushed page slides 24 px in from the trailing
  edge), and on iOS a page still pops with a swipe from the leading edge; push a page of your own with
  `BrutalPageRoute(builder:)`. Under a `MaterialApp`, give it `theme: ThemeData(pageTransitionsTheme:
  PageTransitionsTheme(builders: brutalPageTransitions))`.

## Good to know

- **Imports.** `package:brutal_ui/brutal_ui.dart` holds every part and re-exports Flutter's widgets, ui_core
  (`RawForm`, `RawFormField`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts) and a field's text
  settings (`TextInputType`, `TextInputAction`, `TextCapitalization`), so a page of Brutal's parts needs no other
  import; a file that gives a field a `TextInputFormatter` adds `package:flutter/services.dart`. material_ui and
  cupertino_ui come with it as dependencies (a field is Flutter's Material text field underneath), not re-exported.
  Brutal's parts draw Lucide's glyphs; for the app's own icons (a destination's) add lucide_icons_flutter and pass
  `Icon(LucideIcons.…)` (the list is at lucide.dev/icons).
- **The app and the host.** `BrutalApp` is the one mount: `BrutalHost` (Brutal's theme by day and by night, the
  palette, the page's ground and the toasts), Brutal's page change, Brutal's scroll bar on a desktop
  (`BrutalScrollBehavior`), the default text style, ui_core's words and the Material and Cupertino words a text
  field's menu needs. Dialogs and sheets need no mount of their own: each rises on the navigator's overlay in the
  theme it was raised in. An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `BrutalHost` in
  its `builder`, above the navigator, and gets the same Brutal, the page change aside (see Pages).
  Call `await brutalLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the web
  never shows a word in a fallback face or a glyph as an empty box.
- **The shell.** `BrutalAppShell` puts its places (`BrutalDestination`s, each an `icon` widget and a `label`) in a bar at a phone's foot, in a rail down the start
  from 600 wide and in a side list from 1024, with the app's `brand` (a `BrutalBrand`) at its head; pass the current one in
  `selectedIndex` and change it in `onDestinationSelected`. `BrutalAppShell.branches` keeps a stack for each place: a
  pushed page keeps the rail or the side list while the bar steps away (`hideBarOnPush`), and back pops it;
  `navigatorKeys` and `backBehavior` (ui_core's `RawBranchBackBehavior`) work as in other shells. `action` (a
  `BrutalShellAction`) stands over a root page's bottom end. A screen reader hears the places as tabs.
- **Pages and rows.** A `BrutalScreen` is a top bar, a body in the page's margins no wider than 1200, and an optional
  `footer` fixed on a rule at its foot; on a wide window give a form a narrower column of its own (560, say). A list is
  a `BrutalListGroup` of ruled rows; a `BrutalListTile` pushes its page with Flutter's own route, and the pushed page's
  bar (`BrutalAppBar.autoLeading`) has its way back, as do Escape and the back gesture. A row's name reads its tag:
  "Piranesi, Susanna Clarke, To read". `selected: true` marks the row whose item is open beside the list, filled in
  ink. A `BrutalBlock` is the screen's one flat block of colour.
- **Row actions.** `BrutalSwipeRow` holds a row's actions (`BrutalSwipeAction`, `isDestructiveAction: true` for a
  delete) behind it; confirm a delete in a dialog. A pointer drags the row open as a finger swipes it, but nothing on
  screen says it slides, so on a desktop give the row a visible action for the same command too: a trailing menu or
  key.
- **Buttons.** `BrutalButton.filled` is the screen's one main action (the signal colour on its hard shadow),
  `BrutalButton` (framed) any other, `BrutalButton.text` quiet words; `isDestructiveAction` draws any of them in the
  danger red. A null `onPressed` (a row's `onTap`, a control's `onChanged`) disables it.
- **Forms.** Brutal has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on submit,
  as Flutter's `Form` does with `TextFormField`. `BrutalTextField` takes `validator`, `onSaved` and
  `autovalidateMode`, so the form's validate, save and reset reach it: each error shows under its field
  in red, the first wrong field takes focus, and a screen reader hears how many need attention; after that the errors
  follow the typing. `BrutalPasswordField`, `BrutalSelect`, `BrutalDatePicker`, `BrutalSwitch`, `BrutalCheckbox`,
  `BrutalRadio`, `BrutalSegmentedButton` and `BrutalSlider` keep their own value: they take `value`, `onChanged` and (most)
  `errorText` from the app's state, the form passes them by, and the app puts them back itself, as the example's Cancel
  does. A switch or a checkbox draws no words: `BrutalFormField(labelText:)` gives a lone control its visible label,
  above it. `autovalidateMode: AutovalidateMode.onUserInteraction` checks a field as the reader types. To clear a form
  after a save, call its `reset()`, which hides the errors and leaves the text, then clear the controllers and the
  other answers. Every field takes its column's width.
- **Dates.** `BrutalDatePicker` raises the calendar and writes the day as the app's language writes a date in a field
  (`RawWidgetsLocalizations.formatMediumDate`): "Oct 2, 2026" in English, "2 Oct 2026" in British English.
- **Dialogs and toasts.** A `BrutalDialog` stands on its hard shadow; its actions (`BrutalDialogAction`) pop the route
  with the answer, which `showBrutalDialog` returns, and Escape, the barrier and the back gesture return null. Focus
  goes back where it was. `showBrutalToast` says what happened.
- **Labels.** A part's `label` is the words it draws; `semanticLabel` is a name only a screen reader hears. A glyph beside words, a tag and a person's monogram grow with the
  reader's text.
- **Keyboard and focus.** Every control reports its role, label, value and state. Tab moves in reading order; a tab
  bar or a navigation list is one Tab stop with arrows between its places; F6 moves between the places and the page.
  Keyboard focus is a solid block along a control's lower edge, and the selected state is the ink fill; in an open list
  (a menu, a select's) the pointer and the keys are one place, one row lit with a narrow rule inside its edges.
  Tooltips open on focus or hover and close with Escape; dialogs keep focus inside and give it back. Android's Back
  closes the innermost raised part before it leaves the page.
- **Touch and motion.** Every control takes at least 40 by 40, for a finger and a pointer alike (ui_core's floor); a
  `RawTapTargetScope` above the theme sets an app's own. With the platform's reduced motion on, every change of state
  switches at once.
- **Text size.** Parts follow the system's text scale: words wrap or end with an ellipsis on purpose, controls grow
  taller, date pickers scroll in the room round their field and charts scale their axes.
- **Languages and right to left.** Under a right-to-left language rows, fields, menus, charts and navigation turn,
  the hard shadow falls toward the end, and parameters say start and end. Give `BrutalApp` `supportedLocales:
  RawWidgetsLocalizations.supportedLocales`: the parts' shared words (Close, Cancel, Today) come in ui_core's 30
  languages and a right-to-left language lays out from the right. A text field's menu (Copy, Paste) is in English; for
  it in the reader's language, add material_ui's `GlobalMaterialLocalizations.delegates` to `localizationsDelegates`,
  so no `flutter_localizations` is needed. Brutal's own words (a table's row count) come from `BrutalLocalizations`,
  English until an app gives a `LocalizationsDelegate<BrutalLocalizations>` of its own. Space Grotesk covers Latin;
  other scripts fall back to the platform's fonts.
- **The host library.** `package:brutal_ui/brutal_host.dart` is for a tool that shows Brutal's screens in a shell of
  its own; an app doesn't need it. It follows semantic versioning with the main library.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. brutal_ui depends on ui_core
^1.0.1 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Space Grotesk uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
