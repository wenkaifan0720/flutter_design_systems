# brutal_ui

Brutal is a neo-brutalist design system for Flutter: square controls on a 4-pixel grid, 2-pixel rules, one flat block
of colour a screen and hard shadows under what you can press, across a full kit of navigation, forms, lists,
overlays and charts, in six palettes by day and by night.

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
flutter pub add brutal_ui material_ui
```

## A first app

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => BrutalHost(child: child!),
    home: const BrutalScreen(
      topBar: BrutalAppBar(title: 'Books'),
      body: BrutalListGroup(children: [BrutalListTile(title: 'Stoner')]),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Admit, a city's week of tickets, then every part's page, by day and by night; Admit's checkout takes the saved
demo card and any three-digit security code, and its bookings last for the session.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `BrutalHost`, `BrutalAppShell` (`.branches`), `BrutalShellAction`, `BrutalScreen`, `BrutalScaffold`, `BrutalAppBar`, `BrutalSplitView`, `BrutalNavigationBar`, `BrutalNavigationRail`, `BrutalSideNavigation`, `BrutalTabBar`, `BrutalMenuBar`, `BrutalBreadcrumb`, `BrutalPagination`, `BrutalPageDots`, `BrutalStepProgress`, `showBrutalCommandPalette` |
| Forms | `BrutalButton` (`.filled`, `.text`), `BrutalIconButton`, `BrutalFloatingButton`, `BrutalSplitButton`, `BrutalButtonGroup`, `BrutalLink`, `BrutalFormField`, `BrutalFieldLabel`, `BrutalFieldMessage`, `BrutalTextField`, `BrutalPasswordField`, `BrutalSearchField`, `BrutalCodeField`, `BrutalInputGroup`, `BrutalCombobox`, `BrutalTagInput`, `BrutalSelect`, `BrutalCheckbox`, `BrutalRadio`, `BrutalSwitch`, `BrutalSegmentedButton`, `BrutalToggleGroup`, `BrutalChip`, `BrutalSlider`, `BrutalRangeSlider`, `BrutalStepper`, `BrutalRating`, `BrutalWheelPicker`, `BrutalDatePicker`, `BrutalDateRangePicker`, `BrutalTimePicker`, `BrutalCalendar` |
| Lists and data | `BrutalListGroup`, `BrutalListTile`, `BrutalSectionHeader`, `BrutalSwipeRow`, `BrutalReorderableList`, `BrutalTable`, `BrutalDataTable`, `BrutalDescriptionList`, `BrutalTree`, `BrutalBlock`, `BrutalSurface`, `BrutalDisclosure`, `BrutalRule`, `BrutalMedia`, `BrutalCarousel`, `BrutalAvatar`, `BrutalAvatarGroup`, `BrutalKbd` |
| Overlays | `BrutalDialog`, `showBrutalDialog`, `showBrutalBottomSheet`, `showBrutalSheet`, `showBrutalSideSheet`, `showBrutalActionSheet`, `BrutalMenu`, `BrutalPopover`, `BrutalTooltip`, `BrutalHoverCard` |
| Feedback | `showBrutalToast`, `BrutalTag`, `BrutalBadge`, `BrutalNotice`, `BrutalStateView`, `BrutalLoadingState`, `BrutalErrorState`, `BrutalProgressBar`, `BrutalSpinner`, `BrutalSkeleton`, `BrutalMeter`, `BrutalTimeline` |
| Charts | `BrutalLineChart`, `BrutalBarChart`, `BrutalAreaChart`, `BrutalPieChart`, `BrutalSparkline` |

## Palettes

`BrutalThemeData.palettes` holds six, each designed by day and by night:

- **Raw** (`raw`, the default): a signal orange and a lime lead block on a white page.
- **Poster** (`poster`): bright primaries on a white page, a yellow signal and a green lead.
- **Zine** (`zine`): soft colours on newsprint, a coral signal and a peach lead; by night a warm near-black.
- **Riso** (`riso`): risograph inks on a white page, a fluorescent pink signal and a yellow lead.
- **Blueprint** (`blueprint`): a cobalt signal and a periwinkle lead on a pale blue page; by night a navy-black.
- **Acid** (`acid`): an acid green signal and an electric cyan lead; by night on black.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, its signal (the main
button's colour), its lead block and its page, which a picker draws beside each name (a `BrutalListTile` a palette, as
the example's settings do). Hand the chosen palette to `BrutalHost(palette:)`; `BrutalThemeData.preset(id,
brightness)` builds a stored id's theme again. A palette recolours the signal and the lead block, which
`BrutalColors.lime` names whatever its hue (lime in Raw, peach in Zine). A notice's tones (ink, lime, orange, red) keep
their hues in every palette, so a success never reads as a warning, and words stay black on every block.

## Make it yours

- **Light and dark.** `BrutalHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new brightness or palette blends: every colour of the page eases to it.
- **Your own colours.** `BrutalThemeData.from(signal:, lead:, brightness:)` builds a theme from your signal colour
  and lead block (`blue:`, `pink:` and `violet:` for the other blocks). `BrutalHost(theme:, darkTheme:)` takes such
  themes.
- **Density.** `BrutalDensity.standard` (48 px controls), `.comfortable` (44) and `.compact` (40), set by
  `BrutalHost(density:)` over both brightnesses, or by `BrutalThemeData.light(density:)` and its kin. Left null it
  follows the platform, as `VisualDensity.adaptivePlatformDensity` does. It moves controls; list rows and navigation
  keep their height, and every tap target stays at 40 by 40.
- **Corners.** None: every box is square, so a style's `shape` and `corners` aren't read.
- **Typeface.** `BrutalThemeData.from(typeface:)` takes a `BrutalTypeface` for every part and the Material theme
  under them; give the family's cap height so words sit centred in their cells.
- **One part, or one subtree.** Every part takes `style:` (a `BrutalStyle`) and reads its slot in the theme
  (`BrutalThemeData.chipStyle`, `.dialogStyle` and so on); each part's documentation says which fields it reads. Each
  field resolves per state, and a value left null falls through to the next layer. A pointer over a part changes only
  the cursor: hover is a desktop's wash, not Brutal's, but the hovered state reaches every style, so an app can add one.
  `BrutalTheme(data: BrutalThemeData.preset('zine', Brightness.dark))` restyles one subtree, and
  `BrutalTheme.of(context)` reads the theme in scope.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:brutal_ui/brutal_parts.dart`, the shared helpers; use `brutal_ui.dart` everywhere else. The parts library
  serves copied parts and follows semantic versioning with the main library.
- **Pages.** `BrutalHost` gives material_ui's `Theme` Brutal's page motion (a pushed page slides 24 px in from the
  trailing edge) unless your theme chose another, and on iOS a page still pops with a swipe from the leading edge. On
  Flutter's own `MaterialApp` (`package:flutter/material.dart`), give its theme
  `PageTransitionsTheme(builders: brutalPageTransitions)`.

## Good to know

- **Imports.** `package:brutal_ui/brutal_ui.dart` holds every part and re-exports Flutter's widgets
  (`package:flutter/widgets.dart`) and ui_core (`RawForm`, the `Raw*` parts, `RawNamedPalette`,
  `RawWidgetsLocalizations`), so a page needs no other import for `Widget` or `Text`.
  `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than
  `package:flutter/material.dart`. A file on brutal_ui alone also needs `package:flutter/services.dart` for
  `TextCapitalization` and `TextInputFormatter`. An app on
  `CupertinoApp` adds cupertino_ui; one on `WidgetsApp` needs only brutal_ui. Brutal's parts draw Lucide's glyphs; for
  others add lucide_icons_flutter and name them from `LucideIcons` (the list is at lucide.dev/icons).
- **The host.** `BrutalHost`, in the app's `builder`, is the one mount: Brutal's theme by day and by night, the
  palette, the page's ground and the toasts. Dialogs and sheets need no mount of their own: each rises on the
  navigator's overlay in the theme it was raised in. A `CupertinoApp` or a `WidgetsApp` takes the same `builder:`.
  Call `await brutalLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the web
  never shows a word in a fallback face or a glyph as an empty box.
- **The shell.** `BrutalAppShell` puts its places (`BrutalTab`s) in a bar at a phone's foot, in a rail down the start
  from 600 wide and in a side list from 1024, with the app's `brand` at its head; pass the current one in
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
- **Labels.** A part's `label` is the words it draws; `semanticLabel` is a name only a screen reader hears, and
  `debugLabel` one only the layout checks use. A glyph beside words, a tag and a person's monogram grow with the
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
- **Languages and right to left.** Under a right-to-left `Directionality` rows, fields, menus, charts and navigation
  turn, the hard shadow falls toward the end, and parameters say start and end. Give the app `localizationsDelegates:
  [RawWidgetsLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and `supportedLocales:
  RawWidgetsLocalizations.supportedLocales`: ui_core's shared words (Close, Cancel, Today) in 30 languages and
  Material's from material_ui, so no `flutter_localizations` is needed; the list is the same under `CupertinoApp` or
  `WidgetsApp`. Brutal's own words (a table's row count) come from `BrutalLocalizations`, English until an app gives a
  `LocalizationsDelegate<BrutalLocalizations>` of its own. Space Grotesk covers Latin; other scripts fall back to the
  platform's fonts.
- **The host library.** `package:brutal_ui/brutal_host.dart` is for a tool that shows Brutal's screens in a shell of
  its own; an app doesn't need it. It follows semantic versioning with the main library.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. brutal_ui depends on ui_core
^0.9.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Space Grotesk uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
