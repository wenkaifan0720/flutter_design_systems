# sketch_ui

Sketch is a design system for Flutter drawn in pencil on calm paper: every line, circle and icon drawn by a steady hand
(each frame round a regular shape: a box, a pill or a circle, never a blob), titles and keys hand-lettered, words and numbers in a calm
print, the main action, an error and the chosen option drawn twice, across navigation, forms, lists, overlays and
charts, by day and by night.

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
flutter pub add sketch_ui
```

That is all an app needs: `SketchApp` is the app, so it needs no other design system. A project made from
Flutter 3.50's template imports material_ui in `lib/main.dart`; replace that file with the first app below.
`SketchIcon(SketchIcons.bookOpen)` draws one of Lucide's icons by hand, as
Sketch's own parts draw theirs; `SketchIcons` holds about a hundred (navigation, actions, status), and they are
Lucide's `IconData`, so no icon package is needed for them. For the rest of Lucide, `flutter pub add
lucide_icons_flutter` and import `package:lucide_icons_flutter/lucide_icons.dart`: a `SketchIcon` draws any other
icon as given.

## A first app

```dart
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  const SketchApp(
    home: SketchScreen(
      topBar: SketchAppBar(title: 'Books'),
      body: SketchListTile(title: Text('Stoner')),
    ),
  ),
);
```

`SketchApp` is an app on Flutter's widgets layer, as `CupertinoApp` is: it lays Sketch's theme by day and by night,
its page change for `home`, `routes` and named routes (push a `SketchPageRoute` for any other page), its scroll
behaviour, the toasts, and ui_core's words in the app's language (right to left in Arabic and Hebrew). It takes
`CupertinoApp`'s parameters (`routes`, `onGenerateRoute`, `locale`, `localizationsDelegates`, `supportedLocales`,
`builder`, `title`...) with `theme`, `darkTheme`, `brightness` and `effects`; `SketchApp.router(routerConfig: ...)`
takes a router (go_router's, say), its pages `SketchPage`s.

`example/lib/main.dart` grows this into Shelf, a reading list in one file to copy as the start of an app: three places
in `SketchScaffold.branches`, a `SketchListGroup` of swipe rows that each push a book's page, a removal asked in a
dialog with Undo in a toast, a form in a `RawForm`, and Settings with day or night and two inks (Sketch's blue and a
teal of the app's own).
`example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) is Shelf in full and the app in the pictures (its
Books), in ten screens: the Overview, Books, a book's page, the form that adds one (and the same form with an error),
removing a book, sorting the list, lending a book, the reading log, and Settings with Appearance and Effects side by
side on a desktop. The Overview ends in a page for every group of parts and the Inventory. The gallery speaks English
and Arabic (Settings › Language, or `?lang=ar` on the web).

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `SketchApp` (`.router`), `SketchHost`, `SketchPageRoute`, `SketchPage`, `SketchScrollBehavior`, `SketchScaffold` (`.branches`), `SketchScreen`, `SketchAppBar`, `SketchNavigationBar`, `SketchNavigationRail`, `SketchSideNavigation`, `SketchTabBar`, `SketchBreadcrumb`, `SketchPagination`, `SketchStepProgress`, `SketchPageDots`, `SketchMenuBar`, `SketchCommandPalette` (`showSketchCommandPalette`) |
| Forms | `SketchButton` (`.primary`, `.text`), `SketchIconButton`, `SketchButtonGroup`, `SketchSplitButton`, `SketchLink`, `SketchKbd`, `SketchTextField`, `SketchSearchField`, `SketchPasswordField`, `SketchInputGroup`, `SketchOtpField`, `SketchNumberField`, `SketchSelect`, `SketchCombobox`, `SketchTagInput`, `SketchFileUpload`, `SketchField`, `SketchCheckbox`, `SketchRadioGroup`, `SketchPaletteSwatch`, `SketchSwitch`, `SketchSwitchListTile`, `SketchChip`, `SketchSegmentedButton`, `SketchSlider`, `SketchRangeSlider`, `SketchRating`, `SketchDatePicker`, `SketchDateRangePicker`, `SketchTimeField`, `SketchCalendar`, `SketchWheelPicker`, `SketchColorPicker` |
| Lists and data | `SketchCard`, `SketchListTile`, `SketchListGroup`, `SketchSectionHeader`, `SketchDisclosure`, `SketchTable`, `SketchDataTable`, `SketchDivider`, `SketchScrollArea`, `SketchSplitView`, `SketchCarousel`, `SketchReorderableList`, `SketchSwipeRow`, `SketchPullToRefresh`, `SketchTree`, `SketchTimeline`, `SketchAvatar`, `SketchAvatarGroup`, `SketchMedia`, `SketchDescriptionList`, `SketchStat`, `SketchFrame`, `SketchRule`, `SketchIcon` (`SketchIcons`) |
| Theme | `SketchThemeData`, `SketchColors`, `SketchTheme`, `AnimatedSketchTheme`, `SketchEffects`, `SketchDensity`, `SketchSpacing`, `SketchTextTheme`, `SketchPencil`, `SketchInk`, `SketchScribble` |
| Overlays | `SketchDialog`, `showSketchDialog`, `showSketchBottomSheet` (`SketchSheet`), `showSketchSideSheet`, `showSketchActionSheet`, `SketchPopover`, `SketchHoverCard`, `SketchTooltip`, `SketchMenu`, `SketchContextMenu` |
| Feedback | `showSketchToast` (`SketchToaster`), `SketchBanner`, `SketchBadge`, `SketchTag`, `SketchProgressBar`, `SketchSpinner`, `SketchSkeleton`, `SketchStatusView`, `SketchMeter` |
| Charts | `SketchLineChart`, `SketchAreaChart`, `SketchBarChart`, `SketchPieChart`, `SketchSparkline` |

## Colour

Sketch ships one palette, its own, by day and by night: warm paper, a graphite pencil and a blue ink
(`SketchColors.light` and `SketchColors.dark`, which `SketchThemeData.light()` and `.dark()` wear and `SketchApp`
uses when it is given no theme). Build your own from it with `copyWith`, changing the inks you need; the paper, the
pencil and the tones stay Sketch's unless you change them too:

```dart
final day = SketchThemeData(
  colors: SketchColors.light.copyWith(accent: const Color(0xFF0F766E)),
);
final night = SketchThemeData(
  colors: SketchColors.dark.copyWith(
    accent: const Color(0xFF6FD1C4),
    onAccent: const Color(0xFF07211E),
  ),
);
runApp(SketchApp(theme: day, darkTheme: night, home: const SketchScreen(body: SizedBox())));
```

For a brand's accent alone, `SketchThemeData.from(brightness:, accent:)` sets the words on it in white or near-black,
whichever reads better. To let a reader choose among your palettes, give a `SketchRadioGroup` each one as a
`RawNamedPalette` (an `id` to store, a `label` to show, three swatches by day and by night) with
`secondaryOf: (p) => SketchPaletteSwatch(palette: p)`, as the example's Settings does.

Check a palette of your own as Sketch checks its own: words at 4.5:1 and marks at 3:1 on every paper, by day and by
night (`RawPalette.contrastRatio(colors.ink, colors.paper)`), and in a widget test ui_core_test's `DesignContrastCheck` reads
the words and icons a screen draws and `DesignToneCheck` the tones. Ready-made palettes to copy (graphite, indigo
ink, sepia, forest and plum) are on [Sketch's docs page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/).

## Make it yours

- **Day and night.** `SketchApp(brightness:)` (or `SketchHost(brightness:)`) left null follows the device;
  `Brightness.light` or `Brightness.dark` pins it. Day and night turn on one frame, the page and every part together,
  and a new ink comes in on a calm spring. `theme` and `darkTheme` are used as they are.
- **Your own ink and faces.** `SketchThemeData.from(brightness:, accent:)` builds an ink from a brand's colour and can
  set the faces, each apart: `fontFamily:` sets the words to read and keeps the handwritten labels (they are the
  look), `handFontFamily:` sets the labels, and `fontFamilyFallback:` follows both for the scripts they don't draw
  (Chinese, Japanese, Thai...). A page reads its colours from `SketchTheme.of(context).colors`.
- **Effects.** `SketchThemeData.effects` (or `SketchHost(effects:)`) holds the decorative layers. `SketchEffects.full`
  (the default) is the look as drawn. `.quiet` keeps the hand with the loud layers off: a calmer wobble, the line
  barely past its corners, the second pass close, sparse hatching and still motion. `.plain` is the identity alone: a
  ruler's line (straight lines, true circles, Lucide's exact icons), square corners met exactly, one heavier line for emphasis, flat tints, still motion. `copyWith` moves
  one knob: `wobble` (1 down to 0), `overshoot` (1 to 0, how far a line runs past a
  square corner), `secondPass` (`apart`, `close`, `off`: off draws one heavier line), `hatch` (`dense`, `sparse`,
  `flat`), `drawOn` (the focus scribble and a tick drawn on from their start), `pageTravel` (a new page travelling up
  as it settles) and `tilt` (a dialog turning a hair as it is laid down). No knob reaches the fine steady line on a
  regular shape, the paper and ink surfaces, the handwritten labels, the contrast, the touch floor, focus inside the
  part, text up to 200% or right to left.
- **Corners.** Sketch's own corners are square: every step of its scale (`SketchShapes.scheme`) is 0, and only
  `RawCorner.full` rounds (a pill, a circle). Its laws (`SketchShapes.limits`) open the scale on the theme's `shapes`
  (a `RawShapeScheme`) inside bands: extra small 0 to 6, small 0 to 8, medium 0 to 12, large and extra large 0 to 16;
  the stroke is 1.5 (1.2 to 2), and depth is not opened. A part's `style:` (`RawStyle.corners`) gives each corner its
  own step, the pencil drawing round them. Sketch holds them in pairs: the two top corners alike and the two bottom ones
  alike, so a style that gives one corner of a pair, or the two differently, gives both the rounder step.
- **Icons.** `SketchIcon` is an `Icon` that draws one of `SketchIcons` with the pencil (a line a little off its
  course, a circle not quite closed); any other `IconData` is drawn as given. Its size and colour come from the
  `IconTheme` as `Icon`'s do, and `SketchEffects.plain` draws Lucide's exact outline.
- **The pencil.** `SketchFrame` draws any widget's frame from a `SketchInk` (its paper, its line, a second pass, a
  wash and hatching), and `SketchRule` one line along a side. Every line is a hand stroke that wanders a little along
  its length, every round mark a hand circle whose stroke runs a little past its start, and `SketchIcon` redraws
  Lucide's icons (`SketchIcons`) the same way. A line is drawn from a seed and its size, so a part draws the same line
  every frame (no shimmer on a rebuild, a hover or a press), and its wobble is at most 4% of the frame's short side, so
  a circle still reads as a circle.
- **Pages.** Sketch's page motion needs nothing set: `SketchApp`'s routes change pages in Sketch's way, and a
  `SketchPageRoute` pushed by the app does too.

## Good to know

- **Imports.** `package:sketch_ui/sketch_ui.dart` carries Flutter's widgets library, as material_ui and cupertino_ui
  do, so a page needs no import of its own for `Widget`, `StatelessWidget` or `Text`. It holds every part and
  re-exports ui_core (`RawForm`, `RawStyle`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts). It
  carries the text input types Material's text fields take too (`TextInputType`, `TextInputAction`,
  `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a `SketchTextField`'s `keyboardType`,
  `textInputAction` and `textCapitalization` need no import of `package:flutter/services.dart`.
  `package:sketch_ui/sketch_parts.dart` holds the pieces Sketch's parts are built from (the hand washes and clip, the
  field box, the menu's panel and rows, the choice faces, the springs, the faces' names), so a part copied out of the
  package builds on it alone, and `SketchInventory.registry`, every shared component
  with a live specimen, and `package:sketch_ui/sketch_host.dart` the host's pieces; both follow semantic versioning
  with the main library, so until 1.0.0 a minor release may break any of the three and says how to move.
- **Icons are `IconData`.** Sketch draws its icons itself: a part that shows a glyph (a destination, a menu item, a
  segment, a chip, a banner) takes the glyph's `IconData` and draws it in pencil through `SketchIcon`, so the
  same wobble, weight and plain-effects setting reach every icon on the page. A widget slot would let a glyph skip the
  pencil. `SketchIcons` names the Lucide glyphs Sketch draws by hand; any other `IconData` (an icon font of the
  app's own) is drawn as given, crisp, at the part's size and ink. Where a part takes a whole widget beside its words
  (`SketchListTile.leading`, `SketchIconButton.icon`), pass `SketchIcon(...)` to keep the hand.
- **Where words are `String`s.** A part that letters its own words takes them as a `String`: the title of an app bar,
  a dialog, a sheet, a banner or a status view, and the label of a tab, a segment, a chip, a destination, a menu item
  or a tag. The hand-lettering is the look: the part sets the words in Sketch's faces, centres them on their cap
  height, fits them to its row and reads them to a screen reader, which a free widget would skip. What goes beside
  them has a slot: `trailing` on section headers, `leading`/`actions` on the app bar, `actions` or a `footer` on
  dialogs, sheets, banners and status views. Where the part holds any content, as Material's do (a key's `child`, a
  list tile's `title`, a check's or a switch's `label`), Sketch takes a widget too.
- **On MaterialApp.** An app that keeps `MaterialApp` (or `CupertinoApp`, or `WidgetsApp`) puts `SketchHost` in its
  `builder` above the navigator: `MaterialApp(builder: (context, child) => SketchHost(child: child!), home: ...)`, with
  `package:material_ui/material_ui.dart` imported for it (not `package:flutter/material.dart`). The host is the one
  mount `SketchApp` lays itself: the theme for the brightness in force, the effects, the layer toasts show in
  (`showSketchToast` needs it) and `SketchScrollBehavior`, so a scroll view on a desktop shows Sketch's pencil thumb,
  never Material's bar (a `ScrollConfiguration` of the app's own below the host wins). Under it the Material theme carries `sketchPageTransitions`, so a `MaterialPageRoute`
  draws Sketch's page change; a `pageTransitionsTheme` the app gives `MaterialApp` itself is kept (put
  `sketchPageTransitions` in its `builders` to keep Sketch's beside its own). For Arabic or Hebrew under
  `MaterialApp`, give it `localizationsDelegates: [...GlobalMaterialLocalizations.delegates,
  RawWidgetsLocalizations.delegate]`.
- **Fonts.** Call `await sketchLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Caveat (the hand) and
  Shantell Sans (the print).
- **The shell.** `SketchScaffold` puts its destinations (`SketchDestination`s) at a phone's foot, in a rail from 600
  and in a side column from 1024; pass the current one in `selectedIndex` and change it in `onDestinationSelected`.
  `SketchScaffold.branches` keeps a stack of pages for each destination. Its `header` names the app over the side
  column: `const Text('Shelf')` is enough, set in the hand's headline face with its baseline on the page's
  `SketchAppBar` title beside it. The side column (`SketchSideNavigation`)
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
  or in the app bar: Sketch has every shared component but the floating action button. Push a page with
  `SketchPageRoute`, which draws Sketch's page change (a fresh sheet of paper, then its words). A `Navigator.pages`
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
- **Dates.** Make `SketchDatePicker` or `SketchDateRangePicker` `clearable: true` and, once a day is chosen, its
  calendar shows a Clear key that calls `onChanged` with null. A date field writes the day in the app's locale ("Nov 23, 2026" in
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
- **Languages and right to left.** Give `SketchApp` the locales the app speaks (`supportedLocales`): it lays ui_core's
  words, dates and digits in 30 languages and reads Arabic, Hebrew, Persian and Urdu right to left. Caveat draws Latin and Cyrillic and
  Shantell Sans Latin, Vietnamese and Cyrillic, so Sketch bundles Noto Sans Arabic (the Arabic blocks only) and every
  style falls back to it: Arabic is set in one even print, not a hand. Other scripts fall back to the platform's face,
  and an app that sets its own `fontFamily:` brings its own faces for every script. A `SketchOtpField` with no
  `semanticLabel` is named by ui_core's words ("One-time code" in English) in the app's language.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. sketch_ui depends on ui_core
^1.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; the main library carries Flutter's widgets too. It builds on material_ui and cupertino_ui (for the
text field's selection menu and its words; an app imports neither) and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Caveat, Shantell Sans and Noto Sans Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license; `SketchIcons`
carries the strokes of 105 Lucide icons, redrawn by the pencil, under the same notices. Full notices are in
`THIRD_PARTY_NOTICES/`.
