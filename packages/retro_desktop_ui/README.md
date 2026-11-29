# retro_desktop_ui

Retro Desktop is a design system for Flutter that draws an app as a desktop from the pixel era: square windows with
striped title bars, one-pixel bevels lit from the top left, a pixel face for the chrome and a clear one for the
reading, across a full kit of navigation, forms, lists, menus and charts, in two appearances and six palettes by day
and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/desktop_light.webp" width="72.7%" alt="Retro Desktop on a 1024 × 768 desktop by day: the menu bar, the book list window beside the open book's form window, square bevelled fields, a default Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/phone_light.webp" width="25.2%" alt="Retro Desktop on a 375 × 812 phone by day: the book list in ruled rows with status tags, above the strip of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Retro Desktop on a 1024 × 768 desktop by night: the same list and form windows in graphite, a lit indigo highlight.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/phone_dark.webp" width="25.2%" alt="Retro Desktop on a 375 × 812 phone by night: the book list and the strip of places in graphite.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=retro_desktop) · [API
reference](https://pub.dev/documentation/retro_desktop_ui/latest/)

## Install

```sh
flutter pub add retro_desktop_ui material_ui
```

## A first app

```dart
import 'package:material_ui/material_ui.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => RetroDesktopHost(child: child!),
    home: const RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(title: 'Books'),
      body: RetroDesktopListTile(title: 'Stoner'),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the appearance and the six palettes. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) shows every part by kind, ordinary screens built from them (a form, settings, a list, a checkout, a
workspace) and the desktop's own pieces, with a panel for the palette, light or dark, the appearance and the density.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `RetroDesktopHost`, `RetroDesktopAppShell` (`.branches`), `RetroDesktopScaffold`, `RetroDesktopAppBar`, `RetroDesktopBackButton`, `RetroDesktopPageRoute`, `RetroDesktopNavigationBar`, `RetroDesktopNavigationRail`, `RetroDesktopNavigationDrawer`, `RetroDesktopTabBar`, `RetroDesktopWindow`, `RetroDesktopDesktop`, `RetroDesktopToolbar`, `RetroDesktopBreadcrumb`, `RetroDesktopPagination`, `RetroDesktopPageDots`, `RetroDesktopStepProgress` |
| Forms | `RetroDesktopButton` (`.text`), `RetroDesktopIconButton`, `RetroDesktopSplitButton`, `RetroDesktopButtonGroup`, `RetroDesktopToggleGroup`, `RetroDesktopLink`, `RetroDesktopFormField`, `RetroDesktopTextField`, `RetroDesktopTextArea`, `RetroDesktopPasswordField`, `RetroDesktopSearchField`, `RetroDesktopNumberField`, `RetroDesktopInputOtp`, `RetroDesktopInputGroup`, `RetroDesktopCombobox`, `RetroDesktopSelect`, `RetroDesktopCheckbox`, `RetroDesktopCheckRow`, `RetroDesktopRadioGroup`, `RetroDesktopSwitch`, `RetroDesktopSwitchRow`, `RetroDesktopSegmentedButton`, `RetroDesktopChip`, `RetroDesktopSlider`, `RetroDesktopRangeSlider`, `RetroDesktopRating`, `RetroDesktopDateField`, `RetroDesktopCalendar`, `showRetroDesktopDatePicker`, `RetroDesktopDateRangePicker`, `showRetroDesktopTimePicker` |
| Lists and data | `RetroDesktopListSection`, `RetroDesktopListTile`, `RetroDesktopReorderableListView`, `RetroDesktopTable`, `RetroDesktopDataTable`, `RetroDesktopListTable`, `RetroDesktopDescriptionList`, `RetroDesktopTreeView`, `RetroDesktopCard`, `RetroDesktopWell`, `RetroDesktopGroupBox`, `RetroDesktopSections`, `RetroDesktopDisclosure`, `RetroDesktopDivider`, `RetroDesktopAvatar`, `RetroDesktopAvatarGroup`, `RetroDesktopMonogram`, `RetroDesktopDeskIcon`, `RetroDesktopFolderGrid`, `RetroDesktopFileGrid`, `RetroDesktopScrollArea`, `RetroDesktopResizable` |
| Overlays | `RetroDesktopDialog`, `showRetroDesktopDialog`, `showRetroDesktopBottomSheet`, `showRetroDesktopSheet`, `showRetroDesktopActionSheet`, `showRetroDesktopMenu`, `RetroDesktopMenuAnchor`, `RetroDesktopPopover`, `RetroDesktopTooltip` |
| Feedback | `showRetroDesktopSnackBar`, `RetroDesktopBanner`, `RetroDesktopAlert`, `RetroDesktopTag`, `RetroDesktopBadge`, `RetroDesktopFlag`, `RetroDesktopLinearProgressIndicator`, `RetroDesktopCircularProgressIndicator`, `RetroDesktopSkeleton`, `RetroDesktopEmptyState`, `RetroDesktopErrorState`, `RetroDesktopMeter` |
| Charts | `RetroDesktopLineChart`, `RetroDesktopBarChart`, `RetroDesktopAreaChart`, `RetroDesktopPieChart`, `RetroDesktopSparkline`, `RetroDesktopScaleBar`, `RetroDesktopSpanBar` |

## Palettes

`RetroDesktopThemeData.palettes` holds six palettes, each by day and by night:

- **Classic** (`classic`, the default): grey windows and an indigo highlight; graphite and a lit indigo at night.
- **Lagoon** (`lagoon`): cool grey and deep teal; cyan over dark water at night.
- **Berry** (`berry`): warm grey and a berry highlight; a berry lamp over dark plum at night.
- **Marmalade** (`marmalade`): warm grey and an orange highlight; amber over dark brown at night.
- **Slate** (`slate`): neutral grey and a blue highlight; a cool blue lamp at night.
- **Lime** (`lime`): sage grey on a lime-green desk, a deep lime highlight; a lime lamp over moss at night.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, its colours by day or
by night, which a picker draws beside each name (a `RetroDesktopListTile` a palette, its swatches leading and the
chosen one `selected`, as the example's settings do). Hand the chosen one to `RetroDesktopHost(palette:)`;
`RetroDesktopThemeData.preset(id, brightness)` builds a stored id's theme again from `RetroDesktopThemeData.presets`,
and each palette's factory (`RetroDesktopThemeData.classic()` and its kin) takes `Brightness.light` (the default) or
`Brightness.dark`. The highlight's words are white by day and black by night.

## Make it yours

- **Light and dark.** `RetroDesktopHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new palette or appearance shows at once, as every change of state on the period's
  desktops did; give the host a `duration` to cross-fade instead (at once under Reduce Motion all the same).
- **Appearance.** `RetroDesktopAppearance.platinum`, the classic Mac and the default, or `.chisel`, the 95-era PC, is
  part of a theme: give the host `light:` and `dark:` themes built as `RetroDesktopThemeData.preset(palette.id,
  brightness).copyWith(appearance:)`. Platinum rounds push buttons, pop-ups and tabs by 4, edges each part with a dark
  outline and a soft bevel, darkens a pressed face, rings the focused part in the accent and stripes a centred title
  bar; Chisel is square everywhere, with a two-step bevel that turns in when pressed (the label moving a pixel down
  and right), a dotted rectangle for focus and a solid accent title band. Busy is Platinum's wristwatch or Chisel's
  hourglass.
- **Your own colours.** `RetroDesktopThemeData.from(primary:, brightness:)` derives a whole palette from one brand
  colour: the words, the highlight and the edges each take the nearest tone of their own hue that reads on every
  ground (ui_core's `RawPalette`), with white words on the highlight by day and black by night. The desktop, the
  paper, the text and the highlight are yours; the machine's greys, the bevel colours (`bevelLight`, `bevelDark`,
  `bevelDarker`) and the outlines (`outline`, `control`, `pixelOutline`) are steps of one light, so retune them
  together or not at all. A theme's `typeface` sets another face for a brand or a script the bundled faces lack, its
  `fallback` faces reaching every text style.
- **Density.** `RetroDesktopDensity.standard`, `.comfortable` (a fifth more room) and `.compact` (a fifth less) change
  a part's padding and gaps, never its touch target. Left unset it is `RetroDesktopDensity.adaptivePlatformDensity`:
  compact on macOS, Windows and Linux, standard on touch platforms. `RetroDesktopHost(density:)` sets it beside
  `palette` for the themes the host builds; a `light` or `dark` theme you give keeps its own.
- **Corners.** The appearance's (`RetroDesktopThemeData.shapes`, square or rounded by a few pixels, on the pixel
  grid), not a setting: Retro Desktop opens none of ui_core's `RawShapeScheme`. A style's `shape` takes
  `RetroDesktopShapes`; any other border (a stadium, a large radius) draws smooth and off the grid and leaves the
  look. A `side` keeps to the look's 1 and 2 pixel lines.
- **One part, or one subtree.** Each part's component theme (`buttonTheme`, `defaultButtonTheme`, `textFieldTheme` and
  the rest, through `copyWith`) and each widget's `style:` take a `RetroDesktopStyle`: fill, foreground, edge,
  overlay, side, shape, padding, minimum size, text style and icon size, each by state. What the widget's style
  resolves wins over its component theme. `RetroDesktopTheme(data:)` restyles a subtree,
  `RetroDesktopTheme.of(context)` reads the theme in scope and `AnimatedRetroDesktopTheme` moves between themes; the
  theme has `copyWith`, equality and `lerp`.
- **Copying a part.** To change a part beyond its style, copy its file from `lib/src/retro_desktop/` into your app,
  rename its class and import `package:retro_desktop_ui/retro_desktop_parts.dart`, the shared helpers, in place of its
  sibling imports; or vendor the package with `dart pub unpack` and a path dependency.
  `package:retro_desktop_ui/retro_desktop_host.dart` holds the layer an app shell or router draws pages with (the
  host's pages and sheets, the page preview, the component inventory); an app built from the parts needs none of it.
  Both keep to the package's version, as the main library does.
- **Pages.** Pages change in place, as the period's did: nothing slides or zooms. Under `RetroDesktopHost`,
  material_ui's `Theme` carries it, so a `MaterialPageRoute` already changes in place; `RetroDesktopPageRoute` does
  the same under any app. On Flutter's own `MaterialApp` (`package:flutter/material.dart`) give its theme
  `PageTransitionsTheme(builders: retroDesktopPageTransitions)`. On iOS a page still pops with a swipe from the
  leading edge (ui_core's `SwipeBackPageTransitionsBuilder`); a map of your own keeps it through `rawSwipeBack(map)`.

## Good to know

- **Imports.** `package:retro_desktop_ui/retro_desktop_ui.dart` holds every part and re-exports Flutter's widgets and
  ui_core (`RawForm`, the `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), so a file of widgets needs
  no other import. `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than
  `package:flutter/material.dart`. An app on `CupertinoApp` adds cupertino_ui; one on `WidgetsApp` needs only
  retro_desktop_ui, with `RetroDesktopPageRoute` as its `pageRouteBuilder`. `RetroDesktopGlyphs` names the Lucide
  icons the parts draw; for the rest of Lucide add lucide_icons_flutter and pass `LucideIcons` where a part takes an
  `IconData`.
- **The host.** `RetroDesktopHost`, in the app's `builder` above the navigator, is the one mount: the theme by day and
  by night, the palette, the desk's colour under the pages and the notices, which stand over the app above its bars.
  Its `light` and `dark` take whole themes of your own instead of the palette's. Dialogs, sheets and menus need no
  mount of their own: each opens on the navigator's overlay in the theme it was raised in. Call `await
  retroDesktopLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so nothing draws in a
  fallback face: the package bundles Jersey 15 for the chrome and Atkinson Hyperlegible Next and Mono for the rest.
- **The shell.** `RetroDesktopAppShell` puts its destinations in a strip at a phone's foot and, from 1024 wide, in the
  menu bar across the top with the app's `brand` at its start; pass the current one in `selectedIndex` and change it
  in `onDestinationSelected`. `modeForWidth` chooses the form at a width as a ui_core `RawNavigationMode`, so
  `RawNavigationMode.sidebar` from 1024 sets a desk's destinations in a sidebar instead. `.branches` keeps a stack for
  each destination: a pushed page keeps the menu bar on a desk while the phone's strip steps away (`hideBarOnPush`),
  and back pops it. A screen reader hears the destinations as tabs.
- **Pages and rows.** A `RetroDesktopScaffold` is an app bar and a body that stands in a window on the desktop from
  1024 wide and fills the screen under the bar on a phone; its `footer` holds the window's default button, ending
  where the window ends. On a desktop that window spans eight of the desk's twelve columns; beside another column,
  give the body a `RetroDesktopDesktop` of one `RetroDesktopWindowColumn(span: 12)` so its window takes the whole
  column, as the example's list and open book do. A list is a `RetroDesktopListSection` of ruled rows, the first
  marked `isFirst`; a `RetroDesktopListTile` pushes its page with Flutter's own route, and the pushed page's bar has
  its way back, as do Escape and the back gesture. A row's name reads its tag: "Piranesi, Susanna Clarke, To read".
  `selected: true` marks the row whose item is open beside the list.
- **What the period did instead.** There are no swipes or pulls: a row's actions go in its contextual menu
  (`RetroDesktopMenuAnchor`) or a menu button, and a refresh is a button or menu item while the busy pointer shows.
  `RetroDesktopReorderableListView` drags a dotted outline and draws a line where the row will land (Alt and the
  arrows move a row from the keyboard). Nothing dims behind a dialog; one notice window shows at a time; a hover card
  is `RetroDesktopTooltip` (Balloon Help) or a `RetroDesktopPopover` on a press; a carousel is one picture with
  `RetroDesktopPagination`; a tag multi-select is `RetroDesktopCheckRow`s in a `RetroDesktopWell`, a sunken list.
  There is no floating action button, command palette or wheel picker.
- **Buttons.** `RetroDesktopButton` follows Cupertino's pattern: `isDefaultAction` is the window's default button (the
  one Return presses, one a window), `isDestructiveAction` marks one that destroys, and `RetroDesktopButton.text` has
  no face at rest. A button is as wide as its words, up to 300 on a desk and half the screen on a phone, never under
  160; `wide: true` fills its row. Hover paints nothing, as on the period's desktops: the pointer's cursor says what a
  part does, and `RetroDesktopTooltip` says more.
- **Forms.** Retro Desktop has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on
  submit, as Flutter's `Form` does. `RetroDesktopTextField` and `RetroDesktopDateField` take `validator`, `onSaved`
  and `autovalidateMode`, so the form's validate, save and reset reach them: each error shows under its field with a
  heavier edge, the first wrong field takes focus and a screen reader hears how many need attention; after that the
  errors follow the typing. `RetroDesktopSelect`, `RetroDesktopCheckbox`, `RetroDesktopCheckRow`,
  `RetroDesktopRadioGroup`, `RetroDesktopSwitch`, `RetroDesktopSwitchRow`, `RetroDesktopSegmentedButton`,
  `RetroDesktopNumberField` and `RetroDesktopSlider` keep their own value: they take `value` and `onChanged` from the
  app's state, the form passes them by, and the app puts them back itself, as the example's Cancel does.
  `RetroDesktopFormField` gives a control with no field of its own its label and help, and the control is read once,
  by that label. A text field takes its column's width up to a line that reads (`RetroDesktopTextField.measure`, 520).
  `reset()` takes each text field back to the words it first showed, so clear the controllers after it.
  `autovalidateMode: AutovalidateMode.onUserInteraction` checks a field from its first change.
- **Dates.** `RetroDesktopDateField` takes a null day with a `hintText` such as "Not yet" and raises the calendar;
  `RetroDesktopFormat.mediumDate` writes a day elsewhere on the page as the field shows it.
- **Dialogs and notices.** A `RetroDesktopDialog` is a modal window that stands in place as it opens. Each
  `RetroDesktopDialogAction` pops it with its `value`, which `showRetroDesktopDialog` returns; Escape and the back
  gesture return null, Return presses the default action, and focus goes back where it was. An alert opens with its
  picture (the note, the caution triangle, the stop sign) and stands as a window of its own; `floating: false` sets it
  in a window's content. `showRetroDesktopSnackBar` says what happened.
- **Labels.** A part's `label` or `labelText` is the words it draws; `semanticLabel` is a name only a screen reader
  hears. A null callback disables a control. A single control takes `focusNode` and `autofocus`, and never disposes a
  controller or focus node it was given. Every control says its role, name, value and state; drawn ornament stays out
  of the semantics tree. A disabled control keeps its size and dims; a row with no `onPressed` or a rating with no
  `onChanged` is a still reading. Text keeps 4.5:1 (3:1 when large) in every palette, by day and by night.
- **Touch and motion.** Every control takes at least 40 by 40 under a finger (ui_core's floor, or the app's
  `RawTapTargetScope`), and the desk's rows and buttons stand at least 40 tall under a pointer. Things appear and go
  at once; what moves moves in steps (the watch's hand, the hourglass's sand). Reduce Motion is honoured wherever
  anything moves.
- **Text size.** Parts follow the reader's text scale and grow taller rather than cut words: a long label wraps, a
  dialog or sheet scrolls, the menu bar wraps its titles, segmented controls stack and input groups move long prefixes
  above the field. A table narrower than its columns scrolls sideways.
- **Languages and right to left.** In a right-to-left locale every part mirrors, digits keeping their order. Give the
  app `localizationsDelegates: [RawWidgetsLocalizations.delegate, RetroDesktopLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates]` and `supportedLocales: RawWidgetsLocalizations.supportedLocales`: the
  words every look shares (Cancel, Close, Today) in ui_core's 30 languages, Retro Desktop's own (a pager's name, a
  stepper's More and Less) with its dates and numbers in the app's locale, and Material's from material_ui, so no
  `flutter_localizations` is needed. The calendar starts its week on `RawWidgetsLocalizations.firstDayOfWeek`, and
  times are 12- or 24-hour as the platform says. The bundled faces cover Latin; other scripts draw in the platform's
  fallback fonts.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. retro_desktop_ui depends on
ui_core ^0.9.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come
with the one import; it builds on material_ui, cupertino_ui, intl and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Jersey 15, Atkinson Hyperlegible Next and Atkinson Hyperlegible Mono use
the SIL Open Font License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT
license. Full notices are in `THIRD_PARTY_NOTICES/`.
