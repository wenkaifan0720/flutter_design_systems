# gloss_ui

Gloss is a skeuomorphic design system for Flutter: glossy buttons, recessed panels and sunken fields on a glazed
off-white surface, across a full kit of navigation, forms, lists, overlays and charts, in six palettes by day and by
night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/desktop_light.webp" width="72.7%" alt="Gloss on a 1024 × 768 desktop by day: the book list in a recessed panel beside the open book's form, and the sidebar with its glossy Add a book button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/phone_light.webp" width="25.2%" alt="Gloss on a 375 × 812 phone by day: the book list in a recessed panel with status tags, above the bottom bar and its round add button.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Gloss on a 1024 × 768 desktop by night: the same list and form in the dark theme, designed rather than inverted.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/phone_dark.webp" width="25.2%" alt="Gloss on a 375 × 812 phone by night: the book list and the bottom bar in the dark theme.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=gloss) · [API
reference](https://pub.dev/documentation/gloss_ui/latest/)

## Install

```sh
flutter pub add gloss_ui material_ui lucide_icons_flutter
```

## A first app

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => GlossHost(child: child!),
    home: const GlossScreen(
      topBar: GlossTopBar(title: 'Books', large: true),
      body: GlossWell(children: [GlossListTile(title: 'Middlemarch')]),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations and a main action, a book
list that opens each book beside it on a wide window and on its own page on a phone, row actions, a form that checks
itself and takes a date, a dialog, and settings with the six palettes. `example/lib/gallery.dart`
(`flutter run -t lib/gallery.dart`) is Simmer, a week of dinners, with every part on its page.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `GlossHost`, `GlossAppShell`, `GlossBrand`, `GlossActKey`, `GlossScreen`, `GlossPage`, `GlossSheetPage`, `GlossTopBar`, `GlossSliverTopBar`, `GlossTabBar`, `GlossNavigationBar`, `GlossNavigationRail`, `GlossSidebar`, `GlossBreadcrumb`, `GlossPagination`, `GlossPageDots`, `GlossStepProgress`, `GlossMenuBar`, `GlossCommandPalette` |
| Forms | `GlossButton` (`.filled`, `.text`), `GlossIconButton`, `GlossButtonGroup`, `GlossSplitButton`, `GlossToggle`, `GlossToggleGroup`, `GlossLink`, `GlossKbd`, `GlossForm`, `GlossFormField`, `GlossTextField`, `GlossTextFormField`, `GlossTextArea`, `GlossPasswordField`, `GlossSearchField`, `GlossInputGroup`, `GlossOtpField`, `GlossTagInput`, `GlossSelect`, `GlossCombobox`, `GlossRadioGroup`, `GlossRadio`, `GlossCheckbox`, `GlossSwitch`, `GlossSegmentedButton`, `GlossChip`, `GlossSlider`, `GlossRangeSlider`, `GlossStepper`, `GlossRating`, `GlossColorPicker`, `GlossFileDrop`, `GlossDatePicker`, `GlossDateRangePicker`, `GlossCalendar`, `GlossTimePicker`, `GlossWheelPicker` |
| Lists and data | `GlossWell`, `GlossListTile`, `GlossSectionHeader`, `GlossSwipeRow`, `GlossReorderableList`, `GlossTree`, `GlossDescriptionList`, `GlossTable`, `GlossDataTable`, `GlossDisclosure`, `GlossCarousel`, `GlossSplitView`, `GlossScrollArea`, `GlossPullToRefresh`, `GlossCard`, `GlossAvatar`, `GlossAvatarGroup`, `GlossMedia`, `GlossDivider` |
| Overlays | `GlossDialog`, `showGlossDialog`, `showGlossSheet`, `showGlossSideSheet`, `showGlossActionSheet`, `GlossMenu`, `GlossPopover`, `GlossHoverCard`, `GlossTooltip` |
| Feedback | `showGlossToast`, `GlossTag`, `GlossBadge`, `GlossBanner`, `GlossLoadingState`, `GlossErrorState`, `GlossSkeleton`, `GlossSpinner`, `GlossProgressBar`, `GlossMeter`, `GlossTimeline` |
| Charts | `GlossLineChart`, `GlossAreaChart`, `GlossBarChart`, `GlossPieChart`, `GlossSparkline` |

## Palettes

`GlossThemeData.palettes` holds six accent colours on the same off-white surface, each by day and by night:

- **Jade** (`jade`, the default): Gloss's own deep green.
- **Sapphire** (`sapphire`): a royal blue.
- **Amethyst** (`amethyst`): a violet.
- **Amber** (`amber`): a burnt orange.
- **Rose** (`rose`): a raspberry pink.
- **Teal** (`teal`): a blue-green.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, whose first swatch is
the accent and whose second is the page, the same in all six. So a picker draws the accent alone, as a disc in a thin
ring of `GlossTheme.of(context).colors.inkSecondary` so a pale accent shows on a pale page;
`GlossRadioGroup(trailingOf:)` sets it after each name, as the example's settings do. Hand the chosen palette to
`GlossHost(palette:)`. `GlossThemeData.preset(id, brightness)` builds a stored id's theme again, and an id it doesn't
know gives jade. Success stays green in every palette (`GlossTagTone.success`, `GlossBannerTone.success`), so it never
reads as the accent; in jade's own palette a success tag takes a yellower green.

## Make it yours

- **Light and dark.** `GlossHost(brightness:)` left null follows the platform; `Brightness.light` or `Brightness.dark`
  pins it. The host eases every change of palette or appearance.
- **Your own colours.** `GlossThemeData.from(gel:)` makes the glossy buttons (Gloss calls their colour the gel) in any
  colour, at the nearest shade a white label reads on, and `finish:` tints the page and the pale secondary surfaces
  toward a hue; words, links, the focus and errors still read on every background. `GlossHost(theme:, darkTheme:)`
  takes such themes in place of a palette.
- **Density.** `GlossHost(density:)` sets how tight the controls stand, by day and by night, over the palette's or
  your themes' own. Left null it follows the platform (`GlossDensity.adaptivePlatformDensity`): `GlossDensity.compact`
  on a desktop, `GlossDensity.standard` on a phone; `GlossDensity.comfortable` is one step tighter than standard and
  compact two. The window's width changes none of this: the parts follow the width themselves.
- **Corners.** `GlossThemeData.shapeScheme` holds five corner radii, 7, 12, 16, 18 and 24 (a checkbox, a field, a
  panel of rows, a card, a dialog), and `GlossThemeData.shapeLimits` holds each to the range where it still looks like
  Gloss (5 to 9, 8 to 16, 12 to 22, 14 to 24, 18 to 32). `GlossThemeData.defaultShapeScheme.corners.scaled(1.25)` in
  `copyWith(shapeScheme:)` makes every part rounder within them. Buttons, slider thumbs, switches and chips stay
  pill-shaped, and a change of corners eases across with the theme.
- **One part, or one subtree.** Each part's `style:` takes a `GlossStyle` over its theme default
  (`GlossThemeData.buttonStyle`, `GlossThemeData.listTileStyle` and the rest). `GlossTheme(data:)` themes a subtree
  and `AnimatedGlossTheme` eases between two; `GlossTheme.of(context)` (or `context.glossTheme`) reads the theme in
  scope, and its `textTheme.secondary` is the style for supporting words.
- **Pages.** Give the app's `ThemeData` `PageTransitionsTheme(builders: glossPageTransitions)` so a push moves as
  Gloss's pages do, the iOS swipe back included.
- **Parts of your own.** A `GlossSurface` draws a `GlossFace`: raised like a button, level, or sunken like a field, as
  Gloss's own parts do. `glossLetterpress` gives text the pressed-in look of Gloss's titles, `glossToneInk` the text
  colour for a status tone, and `GlossSpacing` (on a 4 px grid) and `GlossMetrics` the sizes and breakpoints.

## Good to know

- **Imports.** `package:gloss_ui/gloss_ui.dart` holds every part, `GlossHost` and `GlossAppShell` included, and
  re-exports Flutter's widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so a page
  needs no other import. `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than
  `package:flutter/material.dart`, which Flutter deprecates for it. Gloss draws Lucide's icons: name them from `package:lucide_icons_flutter/lucide_icons.dart`
  (`LucideIcons.bookOpen`).
- **The host.** `GlossHost`, in the app's `builder`, is the one mount: it picks the light or dark theme, holds the
  toasts and eases a change of palette or appearance. A `CupertinoApp` (from cupertino_ui) or a bare `WidgetsApp`
  takes the same `builder:`. Call `await glossLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and
  before `runApp` so the first frame is drawn in the bundled typeface.
- **The shell.** `GlossAppShell` puts its destinations in a bottom navigation bar on a phone, in a rail from 600 wide
  (`GlossMetrics.railBreakpoint`) and in a sidebar from 1024 (`GlossMetrics.sidebarBreakpoint`). With `branches` each
  destination keeps its own stack of pages (`navigatorKeys` hands you its navigators): a pushed page keeps the rail or
  sidebar beside it while the bottom bar steps away, and back pops it. The app's main action is a `GlossActKey`, a
  glossy button that is the bottom bar's last cell, a round button under the app's name on the rail and a labelled
  button on the sidebar. Toasts keep clear of the bottom bar. An app on go_router's `StatefulShellRoute` uses
  `GlossAppShell.router(body: shell, selectedIndex: shell.currentIndex)`.
- **Pages.** A `GlossScreen` is a top bar, a body no wider than 1080 and a `footer` for its main button; rows stand in
  a `GlossWell`, a recessed panel that groups them. A pushed page's top bar takes its back button from
  `GlossTopBar.autoLeading(context)`. `GlossTopBar(large: true)` collapses into the bar as the page scrolls on a phone
  and a tablet; a page that scrolls its own list (`GlossScreen(scroll: false)` round a `CustomScrollView`) puts a
  `GlossSliverTopBar` at the list's head for the same collapse.
- **Rows.** `GlossListTile` shows a chevron when it has `onTap` and no `trailing`; a row that acts in place, such as a
  destructive one, sets `showChevron: false`, and `selected: true` marks the row whose item is open beside the list. A
  row's status is a `GlossTag` with a `GlossTagTone`: `neutral` for a plain fact, `accent` for something good or
  chosen, `success` for something done, `danger` for something to watch. A `GlossSegmentedButton` fills its row below
  600 wide and fits its words above, unless `expanded:` says otherwise.
- **Row actions.** A row's actions go in its own menu, a trailing "…" `GlossMenu` (`alignEnd: true`, its `builder` a
  `GlossIconButton.plain` with the tooltip "More" that calls `toggle`), which a pointer, the keyboard and a screen
  reader all reach. Wrap the row in a `GlossSwipeRow` with the same actions (`endActions:` of `GlossSwipeAction`s) as
  a shortcut for touch: a swipe shows them as buttons and a full swipe does the outermost. A mouse can drag a row too,
  but nothing shows that it slides, so the menu is how a desktop user finds them. With focus on the row, the arrow key
  toward its start shows its end actions and Escape closes them. A row with no room for the "…" button on a phone can
  show it from `GlossMetrics.railBreakpoint` up only, as the example's rows do; on a phone the swipe is the way in.
- **Forms.** `GlossTextFormField` is the one Flutter `FormField`: in a `Form` (`GlossForm` is the same widget),
  `validate()` shows each field's error under it in red, `save()` runs its `onSaved` and `reset()` puts its text back.
  `GlossSelect`, `GlossDatePicker`, `GlossSwitch`, `GlossCheckbox`, `GlossRadioGroup`, `GlossSegmentedButton` and
  `GlossSlider` are not form fields: they take `value` and `onChanged`, the form's `validate()`, `save()` and
  `reset()` pass them by, and the app puts their values back from its own state, as the example's Cancel does. An
  error stays until the next `validate()`: set the form's `autovalidateMode` to `AutovalidateMode.onUserInteraction`
  after a save that fails, and each error clears as its field is put right. With a controller, a field's first value
  is the controller's text when it was last built, so `reset()` brings the typed words back: to clear a form after a
  save, call `reset()` and then clear the controllers. Every field takes its column's width at every width; to hold a
  form to a readable width, put it in a `ConstrainedBox` of `maxWidth: 560` inside an
  `Align(alignment: AlignmentDirectional.topStart)`. Fields stand `GlossSpacing.regular` (16) apart.
- **Dates.** `GlossDatePicker` shows its day as "Nov 9, 2026" in American English and opens Gloss's calendar, in a
  sheet below 600 wide; `GlossFormat.mediumDate(context, day)` writes a day the same way, in the reader's language (it
  reads `RawWidgetsLocalizations.of(context).formatMediumDate`).
- **Dialogs and toasts.** `showGlossDialog<T>(context:, builder:)` raises a `GlossDialog` over the whole app and
  completes with what it pops: pop it with the answer from its `GlossDialogAction`s (`isDestructiveAction: true` for
  the red one). `showGlossToast(context, message, actionLabel:, onAction:)` offers an undo.
- **Labels.** A control's `label` is drawn; a control that draws no words of its own (a switch alone, a slider) is
  named by its `semanticLabel`, an icon button by its `tooltip`. A control inside a `GlossFormField` is heard once, by
  the field's label. A row is heard as its words and its status tag; an avatar at its start stays out. A row with no
  press of its own is one node with its switch, named by its title, as Flutter's `SwitchListTile` is: leave the
  switch's `semanticLabel` out there.
- **Keyboard and focus.** Tab reaches each control; the arrow keys move within tabs, the destinations, ratings and
  wheel pickers, and F6 moves between the navigation and the page. Focus brightens the highlight on a glossy control,
  and a sunken field or a row lights its edge in the accent colour (under a pointer a whole row brightens).
- **Text size.** Gloss follows the ambient text scale, the system's or the app's: words, rows, buttons and fields grow
  and rows reflow. To offer a text-size setting, set `MediaQuery`'s `textScaler` in the app's `builder`, above
  `GlossHost`. `GlossSlider` draws no value of its own: show it in its `GlossFormField`'s label ("Text size: 120%"),
  and give `semanticFormatterCallback` the same words, since a screen reader otherwise hears the slider's position in
  its range as a percentage.
- **Motion and touch.** Dialogs, sheets, tabs and toasts respect reduced motion. Controls stand at ui_core's touch
  floor of 40 by 40, or at an app's `RawTapTargetScope`. Charts expose their values to screen readers and scale their
  axis labels with the text size.
- **Languages and right to left.** Controls follow the ambient `Directionality`, the light and its shadows included.
  For the parts' words and dates in ui_core's 30 languages, give the app
  `localizationsDelegates: [RawWidgetsLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`; material_ui carries Material's, Cupertino's and the
  widgets' localizations, Arabic's and Hebrew's direction included, so no `flutter_localizations` is needed.
  `glossPlural(context, count, one: '$count book', other: '$count books')` words a count in each language's forms
  (`zero`, `two`, `few` and `many` when they differ).

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. gloss_ui depends on ui_core
^0.9.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Plus Jakarta Sans uses the SIL Open Font License 1.1. Lucide icons use the
ISC and MIT licenses. Full notices are in `THIRD_PARTY_NOTICES/`.
