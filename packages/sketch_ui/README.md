# sketch_ui

Sketch is a design system for Flutter drawn in pencil on calm paper: every frame a line drawn by a steady hand round a
regular shape (a box, a pill or a circle, never a blob), titles and keys hand-lettered, words and numbers in a calm
print, the main action, an error and the chosen option drawn twice, across navigation, forms, lists, overlays and
charts, in six inks by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/desktop_light.webp" width="72.7%" alt="Sketch on a 1024 × 768 desktop by day: the book list in pencil-drawn boxes on paper beside the open book, hand-lettered headings, a blue Read button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/phone_light.webp" width="25.2%" alt="Sketch on a 375 × 812 phone by day: the book list drawn in pencil on paper, with hatched status tags, above a row of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Sketch on a 1024 × 768 desktop by night: the same list and open book drawn in light pencil on dark paper.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/phone_dark.webp" width="25.2%" alt="Sketch on a 375 × 812 phone by night: the pencil-drawn book list and its row of places on dark paper.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=sketch) · [API reference](https://pub.dev/documentation/sketch_ui/latest/)

## Install

```sh
flutter pub add sketch_ui material_ui
```

## A first app

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => SketchHost(child: child!),
    home: const SketchScreen(
      topBar: SketchAppBar(title: 'Books'),
      body: SketchListTile(title: Text('Stoner')),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, a reading list in one file to copy as the start of an app: three places
in `SketchScaffold.branches`, a `SketchListGroup` of swipe rows that each push a book's page, a removal asked in a
dialog with Undo in a toast, a form in a `RawForm`, and Settings with day or night and the six inks.
`example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) is Shelf in full and the app in the pictures (its
Books), in ten screens: the Overview, Books, a book's page, the form that adds one (and the same form with an error),
removing a book, sorting the list, lending a book, the reading log, and Settings with Appearance and Effects side by
side on a desktop. The Overview ends in a page for every group of parts and the Inventory. The gallery speaks English
and Arabic (Settings › Language, or `?lang=ar` on the web).

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `SketchHost`, `SketchScaffold` (`.branches`), `SketchScreen`, `SketchAppBar`, `SketchNavigationBar`, `SketchNavigationRail`, `SketchSideNavigation`, `SketchTabBar`, `SketchBreadcrumb`, `SketchPagination`, `SketchStepProgress`, `SketchPageDots`, `SketchMenuBar`, `SketchCommandPalette` |
| Forms | `SketchButton` (`.primary`, `.text`), `SketchIconButton`, `SketchButtonGroup`, `SketchSplitButton`, `SketchLink`, `SketchKbd`, `SketchTextField`, `SketchSearchField`, `SketchPasswordField`, `SketchInputGroup`, `SketchOtpField`, `SketchNumberField`, `SketchSelect`, `SketchCombobox`, `SketchTagInput`, `SketchFileUpload`, `SketchField`, `SketchCheckbox`, `SketchRadioGroup`, `SketchSwitch`, `SketchSwitchListTile`, `SketchChip`, `SketchSegmentedButton`, `SketchSlider`, `SketchRangeSlider`, `SketchRating`, `SketchDatePicker`, `SketchDateRangePicker`, `SketchTimeField`, `SketchCalendar`, `SketchWheelPicker`, `SketchColorPicker` |
| Lists and data | `SketchCard`, `SketchListTile`, `SketchListGroup`, `SketchSectionHeader`, `SketchDisclosure`, `SketchTable`, `SketchDataTable`, `SketchDivider`, `SketchScrollArea`, `SketchSplitView`, `SketchCarousel`, `SketchReorderableList`, `SketchSwipeRow`, `SketchPullToRefresh`, `SketchTree`, `SketchTimeline`, `SketchAvatar`, `SketchAvatarGroup`, `SketchMedia`, `SketchDescriptionList`, `SketchFrame`, `SketchRule` |
| Overlays | `SketchDialog`, `showSketchDialog`, `showSketchBottomSheet`, `showSketchSideSheet`, `showSketchActionSheet`, `SketchPopover`, `SketchHoverCard`, `SketchTooltip`, `SketchMenu`, `SketchContextMenu` |
| Feedback | `showSketchToast`, `SketchBanner`, `SketchBadge`, `SketchTag`, `SketchProgressBar`, `SketchSpinner`, `SketchSkeleton`, `SketchStatusView`, `SketchMeter` |
| Charts | `SketchLineChart`, `SketchAreaChart`, `SketchBarChart`, `SketchPieChart`, `SketchSparkline` |

## Palettes

`SketchThemeData.palettes` holds six inks, each by day and by night:

- **Blue** (`blue`, the default).
- **Graphite** (`graphite`).
- **Indigo ink** (`indigo`).
- **Sepia** (`sepia`).
- **Forest** (`forest`).
- **Plum** (`plum`).

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`. Hand the chosen one to
`SketchHost(palette:)` (`SketchThemeData.palettes[3]` is Sepia); `SketchThemeData.preset(id, brightness)` dresses a
stored id again. To let a reader choose, give a `SketchRadioGroup` the six by their labels, with `secondaryOf` putting
each one's swatches after its name, as the example's Settings does: a screen reader hears one choice of six, by name,
and a tap on a swatch chooses it too. Words read 4.5:1 and marks 3:1 in all twelve.

## Make it yours

- **Day and night.** `SketchHost(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it. Day and night turn on one frame, the page and every part together, and a new ink comes in on a calm spring.
  `theme` and `darkTheme` given to the host are used as they are.
- **Your own ink and faces.** `SketchThemeData.from(brightness:, accent:)` builds an ink from a brand's colour and can
  set the faces (`fontFamily:`, `handFontFamily:`); a page reads its colours from `SketchTheme.of(context).colors`.
- **Effects.** `SketchThemeData.effects` (or `SketchHost(effects:)`) holds the decorative layers. `SketchEffects.full`
  (the default) is the look as drawn. `.quiet` keeps the hand with the loud layers off: a calmer wobble, the line
  barely past its corners, the second pass close, sparse hatching and still motion. `.plain` is the identity alone: a
  steady line, square corners met exactly, one heavier line for emphasis, flat tints, still motion. `copyWith` moves
  one knob: `wobble` (1 down to `SketchEffects.leastWobble`, 0.3), `overshoot` (1 to 0, how far a line runs past a
  square corner), `secondPass` (`apart`, `close`, `off`: off draws one heavier line), `hatch` (`dense`, `sparse`,
  `flat`), `drawOn` (the focus scribble and a tick drawn on from their start), `pageTravel` (a new page travelling up
  as it settles) and `tilt` (a dialog turning a hair as it is laid down). No knob reaches the fine steady line on a
  regular shape, the paper and ink surfaces, the handwritten labels, the contrast, the touch floor, focus inside the
  part, text up to 200% or right to left.
- **Corners.** Sketch's own corners are square: every step of its scale (`SketchShapes.scheme`) is 0, and only
  `RawCorner.full` rounds (a pill, a circle). Its laws (`SketchShapes.limits`) open the scale on the theme's `shapes`
  (a `RawShapeScheme`) inside bands: extra small 0 to 6, small 0 to 8, medium 0 to 12, large and extra large 0 to 16;
  the stroke is 1.5 (1.2 to 2), and depth is not opened. A part's `style:` (`RawStyle.corners`) gives each corner its
  own step, the pencil drawing round them, start and end mirrored right to left; keep the two top corners alike and
  the two bottom ones alike.
- **The pencil.** `SketchFrame` draws any widget's frame from a `SketchInk` (its paper, its line, a second pass, a
  wash and hatching), and `SketchRule` one line along a side. A line is drawn from a seed, so a part draws the same
  line every frame, and its wobble is at most 4% of the frame's short side, so a circle stays a circle.
- **Pages.** Give `MaterialApp` `theme: ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders:
  sketchPageTransitions))` for Sketch's page motion.

## Good to know

- **Imports.** `package:sketch_ui/sketch_ui.dart` carries Flutter's widgets library, as material_ui and cupertino_ui
  do, so a page needs no import of its own for `Widget`, `StatelessWidget` or `Text`. It holds every part and
  re-exports ui_core (`RawForm`, `RawStyle`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts). Import
  `package:material_ui/material_ui.dart` beside it for `MaterialApp`, rather than `package:flutter/material.dart`. A
  project made on Flutter 3.50 or later already depends on material_ui, so `flutter pub add sketch_ui` is enough
  there; add material_ui only to an older project. Sketch's parts draw Lucide's glyphs; add lucide_icons_flutter for
  icons of your own. `package:sketch_ui/sketch_parts.dart` holds `SketchInventory.registry`, every shared component
  with a live specimen, and `package:sketch_ui/sketch_host.dart` the host's pieces; both follow semantic versioning
  with the main library, so until 1.0.0 a minor release may break any of the three and says how to move.
- **The host.** `SketchHost`, in the app's `builder` above the navigator, is the one mount: the theme for the
  brightness in force, the effects and the layer toasts show in (`showSketchToast` needs it). A `CupertinoApp` or a
  `WidgetsApp` takes it in the same place. Call `await sketchLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Caveat (the hand) and
  Shantell Sans (the print).
- **The shell.** `SketchScaffold` puts its destinations (`SketchDestination`s) at a phone's foot, in a rail from 600
  and in a side column from 1024; pass the current one in `selectedIndex` and change it in `onDestinationSelected`.
  `SketchScaffold.branches` keeps a stack of pages for each destination. The side column (`SketchSideNavigation`)
  takes any `footer`, a `SketchListTile` included: it stands at the column's foot when the places fit and comes last
  when the column scrolls. A bottom sheet stands on the bottom bar on a phone and opens as the dialog on a desktop
  (from 1024).
- **Pages and rows.** A `SketchScreen` holds its top bar, its body (held to `maxWidth` from the start edge) and its
  `footer`; a `SketchAppBar` takes an `onBack` for a pushed page and keeps its title and keys to the body's column, so
  at a desktop's width its keys end where the body ends. On a phone the footer stands at the window's foot, in the
  thumb's reach; from 600 wide its keys stand at the column's end, as Material's persistent footer buttons do, right
  under a body shorter than the window and at the window's foot under a taller one; with `scroll: false` it stays at
  the foot at every width. `SketchListTile`s stand in a `SketchListGroup`, each pushing its page with Flutter's own
  route, `selected` drawing the chosen one twice. A screen's one main action stays on the page, as the primary button
  or in the app bar: Sketch has every shared component but the floating action button. Push a page with Flutter's
  `MaterialPageRoute`: the theme under the host carries `sketchPageTransitions`, which draws the page change (a fresh
  sheet of paper, then its words), and an app that sets its own `pageTransitionsTheme` keeps it. A `Navigator.pages`
  list or a router takes a `SketchPage`, which changes pages the same way.
- **Row actions.** `SketchSwipeRow` holds a row's actions behind it; in a `SketchListGroup` it slides inside the
  group's line, which stays whole. Confirm a removal in a dialog. A pointer drags the row open as a finger swipes it,
  but nothing on screen says it slides, so on a desktop give the row a visible action for the same command too: a
  trailing menu or key.
- **Forms.** `SketchTextField` (one line or many) and `SketchPasswordField` are form fields themselves and validate
  themselves. Put them in ui_core's `RawForm` with a `GlobalKey<RawFormState>` and call `key.currentState!.submit()`
  on Save: it runs every field's `validator`, and when all are fine saves them and calls `onSubmitted`; otherwise it
  shows each error, moves the focus to the first wrong field and tells a screen reader how many need attention.
  `reset()` puts the fields back. `SketchSelect`, `SketchDatePicker`, `SketchCheckbox`, `SketchRadioGroup`,
  `SketchSwitch`, `SketchSegmentedButton` and `SketchSlider` keep their own value: they take a value and a change
  callback from the app's state, and the app checks them in `onSubmitted`, shows what is wrong in their `errorText`
  and puts them back itself. `SketchField` gives a label, help and error round any control, and the zigzag under its
  label follows the control's focus from a key. A labelled checkbox's box and a radio's circle stand on the fields'
  edge, where a field's box starts, the whole row their target.
- **Dates.** Give `SketchDatePicker` or `SketchDateRangePicker` an `onCleared` and, once a day is chosen, its calendar
  shows a Clear key that takes the day back. A date field writes the day in the app's locale ("Nov 23, 2026" in
  English, "١٢ نوفمبر ٢٠٢٦" in Arabic); write a day the same way in your own words with
  `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
- **Charts.** Each series is hatched at its own angle, so series part without colour. Hover, a finger or the arrow
  keys pick a point, and a screen reader hears the data.
- **Menus, tooltips and the palette.** A `SketchTooltip` round a `SketchMenu`'s or a `SketchPopover`'s key stays
  hidden while the menu or the popover is open, and hides when its control is pressed until the pointer or the focus
  leaves it. `SketchCommandPalette` keeps the press wash on the row Enter runs, with the zigzag under its words once a
  key has moved through the list, and gives a row under the pointer alone the lighter hover wash. `SketchTickPainter`,
  the tick a chosen menu row carries, comes with the main library, so an app draws the same tick for a selection of
  its own.
- **Focus and accessibility.** Focus after a key is drawn in the part, never a ring: a zigzag under a part's words, a
  field's box drawn twice or a light hatch inside a small control's face, and it shows under the keyboard alone. Every
  part answers its keys, pointer and screen reader, with a 40 px touch floor and text up to 200%; under Reduce Motion
  a page change becomes a fade and the scribble appears whole. A `SketchChip` keeps its label on one line and fades it
  at the line's end when it is wider than the line; a screen reader hears it whole.
- **Languages and right to left.** Give the app `localizationsDelegates: [...GlobalMaterialLocalizations.delegates,
  RawWidgetsLocalizations.delegate]` and the locales it speaks: Flutter's words from material_ui (so no
  `flutter_localizations`) and ui_core's words, dates and digits in 30 languages. Caveat draws Latin and Cyrillic and
  Shantell Sans Latin, Vietnamese and Cyrillic, so Sketch bundles Noto Sans Arabic (the Arabic blocks only) and every
  style falls back to it: Arabic is set in one even print, not a hand. Other scripts fall back to the platform's face,
  and an app that sets its own `fontFamily:` brings its own faces for every script. A `SketchOtpField` with no
  `semanticLabel` is named by ui_core's words ("One-time code" in English) in the app's language.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. sketch_ui depends on ui_core
^0.9.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; the main library carries Flutter's widgets too. It builds on material_ui, cupertino_ui and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Caveat, Shantell Sans and Noto Sans Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are
in `THIRD_PARTY_NOTICES/`.
