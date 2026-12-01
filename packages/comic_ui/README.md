# comic_ui

Comic is a design system for Flutter styled as a printed comic: hard ink outlines, Bangers lettering, panels on
newsprint and speech balloons, across a full kit of navigation, forms, lists, overlays and charts, by day and by
night, in Comic's own print run or yours.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/desktop_light.webp" width="72.7%" alt="Comic on a 1024 × 768 desktop by day: the book list in inked rows beside the open book's form, lettered in capitals on warm newsprint.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/phone_light.webp" width="25.2%" alt="Comic on a 375 × 812 phone by day: the book list with coloured status tags in inked rows, above the tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Comic on a 1024 × 768 desktop by night: the same list and form in the night issue's dark inks.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/phone_dark.webp" width="25.2%" alt="Comic on a 375 × 812 phone by night: the book list and the tab bar in dark inks.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=comic) · [API
reference](https://pub.dev/documentation/comic_ui/latest/)

## Install

```sh
flutter pub add comic_ui
```

## A first app

```dart
import 'package:comic_ui/comic_ui.dart';

void main() => runApp(
  const ComicApp(
    home: ComicScaffold(
      topBar: ComicAppBar(title: Text('Books')),
      body: ComicListSection(children: [ComicListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`ComicApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `ComicApp.router` for a router, `locale`, `builder`
and the rest, as `CupertinoApp` does) and Comic's own: `theme`, `darkTheme`, `palette`, `brightness` (null follows the
device) and `density`. A new project on Flutter 3.50 starts on `MaterialApp` with material_ui in its pubspec: swap
`MaterialApp` for `ComicApp`, drop the material_ui import, and remove the dependency if nothing else uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Comic's palette and five of the app's own. `example/lib/gallery.dart` (`flutter run
-t lib/gallery.dart`)
sets every part live on plain pages, light and dark from the app bar, with Customize for the palette, your own
colours, the strokes, the density, the reading direction and the text size.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `ComicApp`, `ComicPageRoute`, `ComicHost`, `ComicAppShell` (`.branches`), `ComicScaffold`, `ComicPanelSwitcher`, `ComicAppBar`, `ComicBackButton`, `ComicNavigationBar`, `ComicNavigationRail`, `ComicNavigationDrawer`, `ComicTabBar`, `ComicBreadcrumb`, `ComicPagination`, `ComicPageDots`, `ComicStepProgress`, `showComicCommand` |
| Forms | `ComicButton` (`.filled`, `.text`), `ComicIconButton`, `ComicSplitButton`, `ComicButtonGroup`, `ComicFormField`, `ComicTextField`, `ComicTextArea`, `ComicPasswordField`, `ComicSearchField`, `ComicNumberField`, `ComicInputOtp`, `ComicSelect`, `ComicCheckbox`, `ComicCheckRow`, `ComicRadioGroup`, `ComicSwitch`, `ComicSwitchRow`, `ComicSegmentedButton`, `ComicChip`, `ComicSlider`, `ComicRangeSlider`, `ComicRating`, `ComicDateField`, `ComicCalendar`, `showComicDatePicker`, `showComicDateRangePicker`, `showComicTimePicker` |
| Lists and data | `ComicListSection`, `ComicListTile`, `ComicSwipeActions`, `ComicTable`, `ComicDescriptionList`, `ComicPanel`, `ComicCard`, `ComicSections`, `ComicDivider`, `ComicCarouselView`, `ComicPerson`, `ComicAvatar`, `ComicAvatarGroup`, `ComicBalloon`, `ComicThought`, `ComicCaption`, `ComicBurst`, `ComicStamp`, `ComicSfx`, `ComicColumn`, `ComicRow`, `ComicTier`, `ComicFitRow` |
| Overlays | `ComicDialog`, `showComicDialog`, `showComicBottomSheet`, `showComicActionSheet`, `showComicMenu`, `ComicPopover`, `ComicTooltip`, `ComicHoverCard` |
| Feedback | `showComicToast`, `showComicSnackBar`, `ComicTag`, `ComicBadge`, `ComicBanner`, `ComicEmptyState`, `ComicErrorState`, `ComicSkeleton`, `ComicLinearProgressIndicator`, `ComicCircularProgressIndicator`, `ComicMeter` |
| Charts | `ComicLineChart`, `ComicBarChart`, `ComicAreaChart`, `ComicPieChart`, `ComicSparkline` |

## Colour

Comic ships one print run, its own, by day and by night: Offset, process yellow, pink and blue on warm newsprint, a
Sunday comic (`ComicThemeData.offset(brightness)`, `ComicThemeData.defaultPalette`). `ComicApp` and `ComicHost`
take it when given no theme or palette.

- **Your brand's colour.** `ComicThemeData.from(primary:, brightness:)` makes a whole edition from your main colour:
  Comic derives the readable words, outlines, status inks and chart series, each read on every ground it is painted
  on, takes its process yellow for the captions and a group ink that stands apart from yours; by night the grounds
  take the group's hue, and a dark `background` keeps its hue on light stock by day. `caption` and `shade` set
  the captions' and the group's inks yourself.
- **Every colour your own.** Start from `ComicThemeData.offset(brightness).colors` and `copyWith` the grounds, the
  inks, the lamp and the series; `ComicThemeData.offset(brightness).copyWith(colors:)` wears them.
- **A palette menu.** `ComicThemeData.defaultPalette` is Comic's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`: its act, captions, group and page). List it with the app's own in a
  `ComicRadioGroup`, with `ComicPaletteSwatch(palette)` (the palette's colours side by side in an inked square,
  an icon's size) as each choice's `leading`, as the example's settings do, and hand the chosen one to
  `ComicApp(palette:)`: `ComicThemeData.fromPalette` gives Comic's own for the default and builds an edition from
  an own palette's swatches.

```dart
final app = ComicApp(
  theme: ComicThemeData.from(primary: const Color(0xFF1F6FA8)),
  darkTheme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const ComicScaffold(body: Text('Shelf')),
);
```

**Checking it.** Pump a page in your palette, by day and by night, and run ui_core_test's checks over it:
`meetsGuideline(contrastFloorGuideline)` for every word and icon against what it sits on, and `DesignToneCheck` for
status tones that stand apart. comic_ui's own suite runs them over Offset and five more print runs built this way,
which the [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/) gives as code to copy
(reprint, newsstand, pulp, sunday and cosmic).

## Make it yours

- **Light and dark.** `ComicApp(brightness:)` left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it. A new brightness or palette blends: every colour of the page eases to it.
- **A palette with your own settings.** `ComicApp(density:)` stands beside `palette` over the themes by day and by
  night; a `theme` or `darkTheme` you give is used whole, `palette` and `density` don't change it.
- **Density.** `ComicDensity.standard` (the look's own and the roomiest), `.comfortable` and `.compact`, set by
  `ComicApp(density:)`. The window's width sets the type and the window class under any theme.
- **Corners, ink and depth.** `ComicThemeData.shapeScheme` sets the corners, the ink's weight (`stroke`) and the
  print's depth, each drawn as given. Start from `comicShapeScheme`, Comic's own (square, 2.5 ink, depth 1); a bare
  `RawShapeScheme()` brings ui_core's rounded corners. One part takes corners of its own from its style's `corners`
  (`RawCorners`, start and end mirrored right to left), and a style's `shape` takes any outline as given.
- **The look's signature.** `pen` (`ComicPen`: technical, brush, marker or nib, and its weight), `screen` (Ben-Day
  `ComicDots`, `ComicLines`, `ComicCrosshatch`, `ComicStipple` or `ComicScreen.flat`, each with its pitch),
  `print` (`ComicPrint`: where the offset print falls, how deep, in which plate ink, misregistered or not, and a
  focus ink) and `focusForm` (`ComicFocusForm.pop` or `.ring`) on `ComicThemeData`. A balloon takes a form
  through its style's shape (`ComicBalloonBorder(form: ComicBalloonForm.cloud)`: rounded, oval, cloud or jagged).
- **Typeface.** `ComicTypeface` takes two ui_core `RawTypeface`s: Bangers letters titles, buttons and tabs, Shantell
  Sans sets the text. Give your own with its cap height (`RawTypeface(family: 'Mine', capHeight: .7)`, or
  `RawTypeface.fromAsset` reads it from the file) and a label centres by its capitals.
- **Glyphs, tap floors, motion, your own tokens.** `ComicThemeData.glyphs` draws the close key, the chevrons, checks,
  steps and the tones' marks by role (`RawGlyphs({RawGlyph.close: (context) => ...})` over `ComicGlyphs.roles`);
  `tapTargets` sets the least tap area for a finger and a pointer (`comicTapTargets`, 40 for both, unless given);
  `motion: ComicMotion.none` (or an app's `RawMotionScope`) cuts every move; `extensions` carries your own
  `RawThemeExtension`s, lerped with the theme.
- **One part, or one subtree.** Every part takes a `ComicStyle`, each property resolved per `WidgetState`: fill,
  foreground, edge or side, shape, corners or border radius, padding, text style, icon size and colour, mouse cursor,
  the print's depth or shadows, the tap target, and fixed, minimum and maximum sizes, wherever the part draws one: a
  part's `style` doc names what it reads and what doesn't apply to it. `tapTargetSize` raises a part's tap area and
  never takes it under the floor. A part's `style:` wins over its part theme in `ComicThemeData.components`
  (`filledButtonStyle`, `listTileStyle`, `tabBarStyle`, `panelStyle`, `balloonStyle`...). What stands in a frame
  keeps the frame's corners, concentric (each its frame's radius less what it stands inside of), whatever the outline:
  a segment in its band, a tab in its trough, a row in a menu or a command palette, a split button's halves.
  `ComicButton.styleFrom(fill: ...)` builds one from plain values, `ComicStyle.from(fill: ...)` its state tones from
  one colour. Colours are drawn as given. `ComicTheme(data: ComicThemeData.offset(Brightness.dark))` restyles one
  subtree, `AnimatedComicTheme` eases between themes, and `ComicTheme.of(context)` reads the theme in scope.

  One app style through the theme, on every part at once:

  ```dart
  final base = ComicThemeData.offset();
  final theme = base.copyWith(
    components: base.components.copyWith(
      checkboxStyle: ComicStyle.from(fixedSize: const Size.square(28)),
      radioStyle: ComicStyle.from(fixedSize: const Size.square(28)),
      switchStyle: ComicStyle.from(fixedSize: const Size(56, 30)),
      textFieldStyle: ComicStyle.from(
        shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
  );
  ```

  And one part, through its own `style:`:

  ```dart
  ComicCheckbox(
    value: true,
    onChanged: (_) {},
    semanticLabel: 'Email me',
    style: ComicStyle.from(fixedSize: const Size.square(24)),
  )
  ```

- **Checks, radios and switches.** `checkboxStyle`, `radioStyle` and `switchStyle` on the theme (or a part's
  `style:`): `fixedSize` sets the box, each option's ring and the switch, `shape` or `corners` the box's outline. In a
  check row, a switch row or a radio group they size the control, not the row, and the tap target stays at least the
  tap floor: a box of 24 keeps a target of 40.
- **Your own content.** Titles, labels, messages and cells are widgets: a `Text` is lettered in Comic's faces, any
  other widget is laid out as given. Item classes (menu items, crumbs, options) take a `labelWidget` beside their
  words.
- **Presets.** Five from the example, each a style with no colours of its own over a theme in any palette, and its
  own colours by day and by night. `dailyStrip(ComicThemeData.fromPalette(dailyStripColours, Brightness.dark))` is
  the Daily strip in its own night colours; `dailyStrip(ComicThemeData.fromPalette(ComicThemeData.defaultPalette,
  Brightness.light))` dresses Comic's own colours in its style. Give one to `ComicApp(theme:, darkTheme:)`:

  **Daily strip.** A fine nib, line shading, a shallow print and a ring for focus, compact and small-cornered.

  ```dart
  const dailyStripColours = RawNamedPalette(
    id: 'daily_strip',
    label: 'Daily strip',
    swatches: [
      Color(0xFFD4261C),
      Color(0xFFFFE066),
      Color(0xFF2E5596),
      Color(0xFFEDE8DA),
    ],
    darkSwatches: [
      Color(0xFFFF5A4E),
      Color(0xFFFFE066),
      Color(0xFF7FA8E0),
      Color(0xFF050F1C),
    ],
  );

  ComicThemeData dailyStrip(ComicThemeData base) => base.copyWith(
    shapeScheme: comicShapeScheme.copyWith(
      corners: comicShapeScheme.corners.copyWith(
        extraSmall: 2,
        small: 2,
        medium: 3,
        large: 4,
      ),
      stroke: 2,
    ),
    density: ComicDensity.compact,
    pen: const ComicPen(kind: ComicPenKind.nib),
    screen: const ComicLines(pitch: 5),
    print: const ComicPrint(depth: .6),
    focusForm: ComicFocusForm.ring,
  );
  ```

  **Saturday adventure.** A fat marker, flat colour, a deep print straight down, rounder corners, jagged balloons and hand-lettered titles.

  ```dart
  const saturdayAdventureColours = RawNamedPalette(
    id: 'saturday_adventure',
    label: 'Saturday adventure',
    swatches: [
      Color(0xFF0A6FB0),
      Color(0xFFFFD23F),
      Color(0xFF0E7C66),
      Color(0xFFE3F1F6),
    ],
    darkSwatches: [
      Color(0xFF3FB5F0),
      Color(0xFFFFD23F),
      Color(0xFF4FD1B5),
      Color(0xFF00110D),
    ],
  );

  ComicThemeData saturdayAdventure(ComicThemeData base) => base.copyWith(
    shapeScheme: comicShapeScheme.copyWith(
      corners: comicShapeScheme.corners.copyWith(
        extraSmall: 6,
        small: 8,
        medium: 12,
        large: 16,
      ),
      stroke: 3.5,
    ),
    typeface: const ComicTypeface(display: ComicTypeface.shantellSans),
    pen: const ComicPen(kind: ComicPenKind.marker),
    screen: ComicScreen.flat,
    print: const ComicPrint(
      toward: AlignmentDirectional.bottomCenter,
      depth: 1.4,
    ),
    components: base.components.copyWith(
      balloonStyle: const ComicStyle(
        shape: WidgetStatePropertyAll(
          ComicBalloonBorder(form: ComicBalloonForm.jagged),
        ),
      ),
    ),
  );
  ```

  **Studio press.** Stipple, a light pen, the act's plate printed a touch off register, cloud balloons and roomy rows.

  ```dart
  const studioPressColours = RawNamedPalette(
    id: 'studio_press',
    label: 'Studio press',
    swatches: [
      Color(0xFF6B3FD8),
      Color(0xFFFFC94D),
      Color(0xFFE0457B),
      Color(0xFFF7F2E8),
    ],
    darkSwatches: [
      Color(0xFFA98BFF),
      Color(0xFFFFC94D),
      Color(0xFFFF8FB8),
      Color(0xFF1A080F),
    ],
  );

  ComicThemeData studioPress(ComicThemeData base) => base.copyWith(
    shapeScheme: comicShapeScheme.copyWith(
      corners: comicShapeScheme.corners.copyWith(
        extraSmall: 4,
        small: 4,
        medium: 6,
        large: 8,
      ),
    ),
    density: ComicDensity.comfortable,
    pen: const ComicPen(weight: 2),
    screen: const ComicStipple(radius: 1.3),
    print: ComicPrint(
      plate: base.colors.primary,
      misregister: const Offset(-1, 1),
      focusInk: base.colors.shade,
    ),
    components: base.components.copyWith(
      filledButtonStyle: const ComicStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 28)),
      ),
      cardStyle: const ComicStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.all(24)),
      ),
      balloonStyle: const ComicStyle(
        shape: WidgetStatePropertyAll(
          ComicBalloonBorder(form: ComicBalloonForm.cloud),
        ),
      ),
    ),
  );
  ```

  **Manga screentone.** Black ink on white paper (its colours are its identity), fine dots, a brush line, square panels and oval balloons.

  ```dart
  const mangaScreentoneColours = RawNamedPalette(
    id: 'manga_screentone',
    label: 'Manga screentone',
    swatches: [
      Color(0xFF161616),
      Color(0xFFC8C8C8),
      Color(0xFF6E6E6E),
      Color(0xFFFFFFFF),
    ],
    darkSwatches: [
      Color(0xFFF2F2F2),
      Color(0xFFD9D9D9),
      Color(0xFF6E6E6E),
      Color(0xFF0E0E0E),
    ],
  );

  ComicThemeData mangaScreentone(ComicThemeData base) => base.copyWith(
    shapeScheme: comicShapeScheme.copyWith(
      corners: comicShapeScheme.corners.copyWith(
        extraSmall: 0,
        small: 0,
        medium: 0,
        large: 0,
      ),
    ),
    screen: const ComicDots(pitch: 5, radius: 1.2),
    pen: const ComicPen(kind: ComicPenKind.brush),
    print: const ComicPrint(depth: .5),
    components: base.components.copyWith(
      balloonStyle: const ComicStyle(
        shape: WidgetStatePropertyAll(
          ComicBalloonBorder(form: ComicBalloonForm.oval),
        ),
      ),
    ),
  );
  ```

  **Noir pulp.** Crosshatch, a heavy brush and a print thrown toward the start, off register, on aged paper.

  ```dart
  const noirPulpColours = RawNamedPalette(
    id: 'noir_pulp',
    label: 'Noir pulp',
    swatches: [
      Color(0xFFB3261E),
      Color(0xFFE0B54A),
      Color(0xFF24211D),
      Color(0xFFE6DAC0),
    ],
    darkSwatches: [
      Color(0xFFE5483B),
      Color(0xFFE0B54A),
      Color(0xFF9C9488),
      Color(0xFF110E07),
    ],
  );

  ComicThemeData noirPulp(ComicThemeData base) => base.copyWith(
    shapeScheme: comicShapeScheme.copyWith(
      corners: comicShapeScheme.corners.copyWith(
        extraSmall: 1,
        small: 1,
        medium: 2,
        large: 2,
      ),
    ),
    screen: const ComicCrosshatch(),
    pen: const ComicPen(kind: ComicPenKind.brush, weight: 3),
    print: ComicPrint(
      toward: AlignmentDirectional.bottomStart,
      plate: base.colors.primary,
      misregister: const Offset(1.5, -1),
    ),
  );
  ```
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:comic_ui/comic_parts.dart`, the shared helpers; use `comic_ui.dart` everywhere else. The parts library
  serves copied parts and follows semantic versioning, as the main library does.
- **Pages.** A page changes as a motion comic turns to its next panel: the next page drawn whole and revealed from the
  reading start behind a hard ink rule in 160 ms (a cut under Reduce Motion); nothing slides, fades or zooms.
  `ComicApp` gives every route the wipe (`ComicPageRoute`, for `Navigator.push`), and on iOS a page still pops with a
  swipe from the leading edge, the wipe following the finger. Under material_ui's `MaterialApp`, `ComicHost` gives its
  `Theme` the wipe; on Flutter's own `MaterialApp` (`package:flutter/material.dart`), give its theme
  `PageTransitionsTheme(builders: comicPageTransitions)`; a map of your own built on `ComicPageTransitionsBuilder`
  keeps the swipe with `rawSwipeBack(map)`. A pane that changes in place, the item open beside a list, turns the same
  way in a `ComicPanelSwitcher`: key its child by the item, so choosing another wipes it in and a save keeps it.

## Good to know

- **Comic's words.** The docs keep the comic's voice; in Flutter's terms a *place* is a destination, *the act*
  the app's one primary action (`ComicAppAction`), a *print run* a palette, the *night issue* the dark theme, the
  *masthead* the desktop top bar and *the lettering* the display font.
- **Imports.** `package:comic_ui/comic_ui.dart` holds every part, `ComicApp` with them, and re-exports Flutter's
  widgets and ui_core (`RawForm`, the `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), so an app of
  Comic's parts needs no other import. An app that keeps `MaterialApp` or `CupertinoApp` imports material_ui or
  cupertino_ui for it (rather than `package:flutter/material.dart`) and puts `ComicHost` in its `builder`. `ComicGlyphs`
  names the icons Comic's parts draw (Lucide's) and the usual marks an app adds (`star`, `heart`, `bookmark`); for the
  rest of Lucide add lucide_icons_flutter and pass its `LucideIcons`.
- **The app.** `ComicApp` is the one mount: Comic's theme by day and by night, the palette, the page's ground, the
  text defaults, the app's toaster, Comic's page change on every route and the words its parts read. On
  `MaterialApp`, `CupertinoApp` or `WidgetsApp`, `ComicHost` in the `builder:` mounts the same theme, ground,
  defaults and toaster. Call `await comicLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before
  `runApp` so the first frame is set in Bangers, Shantell Sans and Lucide's glyphs.
- **The shell.** `ComicAppShell` puts its destinations (`ComicNavItem`s) in a tab bar at a phone's foot, in a rail of
  glyphs from 600 wide and in the masthead's links from 1024, with the app's `brand` at its start; pass the current
  one in `selectedIndex` and change it in `onDestinationSelected`. On a phone or a tablet the `brand` stands on a
  page's bar only where its `ComicAppBar` has no `title`, as Material's app bar does. `ComicAppShell.branches` keeps
  a stack for each destination: a pushed page keeps the rail or the masthead while the tab bar steps away, and back
  pops it. A screen reader hears the destinations as tabs.
- **Pages and rows.** A `ComicScaffold` is a top bar, a column on newsprint and a `footer`. On a desktop the column
  reads at 880 wide at most, on the masthead's start, and the page's title, actions and footer end where it ends; a form
  reads better narrower (`ComicScaffold(maxWidth: 640)`) and a board of panels takes the whole frame (`maxWidth:
  double.infinity`). A list is a `ComicListSection` of ruled rows; a `ComicListTile` pushes its page with Flutter's own
  route, and the pushed page's bar has its way back, as do Escape and the back gesture. A row's `trailing` status (a
  `ComicTag`) is read with its name; a control there keeps its own press; `selected: true` marks the row whose item is
  open beside the list. A `leading` mark keeps its own width and isn't spoken: a mark only some rows have (a favourite's
  heart) should keep its room in every row (`Visibility.maintain(visible: book.favourite, child: …)`), and its word goes
  in the row's `semanticLabel`.
- **Tags.** A `ComicTag`'s `tone` is a `ComicSpeaker`, one of the comic's voices: `ComicSpeaker.plain` (or none) for
  waiting or not started (To read), `.currentUser` for under way or yours (Reading), `.fact` for done or settled,
  `.narrator` for today, featured or a notice, `.group` for shared.
- **Row actions.** `ComicSwipeActions` holds commands behind a row: slide it to show them, or all the way to run the
  first; an action's `data`, an `Icon` (or any widget) or an `IconData`, is drawn over its words. A pointer drags the
  row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the row a visible action
  for the same command too: a trailing menu or key.
- **Buttons.** `ComicButton.filled` is the screen's one main action, `ComicButton` (a square outline in capitals) any
  other, `ComicButton.text` quiet words; `isDestructiveAction` draws any of them in the danger tone. A press is
  `onPressed`, a control `value` and `onChanged`, and a null callback disables it. For a run of buttons side by side
  use `Wrap(spacing: ComicSpace.close)` or `ComicFitRow`; `ComicColumn(gap:)` stacks with a gap and `ComicRow` is a
  row on the 12-column grid.
- **Forms.** Comic has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on submit. Each
  error shows under its field, the first wrong field takes focus and a screen reader hears how many need attention;
  after that the errors follow the typing. `ComicTextField` and `ComicDateField` take `validator`, `onSaved` and
  `autovalidateMode`, so the form's validate, save and reset reach them; `reset()` writes back each field's initial
  value, which with a controller is the controller's text when the field was first built, so to empty a form call
  `reset()` and then clear the controllers. `ComicSelect`, `ComicTextArea`, `ComicSwitch`, `ComicSwitchRow`,
  `ComicCheckbox`, `ComicRadioGroup`, `ComicSegmentedButton` and `ComicSlider` keep their own value: they take
  `value` and `onChanged` (and most an `errorText`) from the app's state, the form passes them by, and the app puts
  them back itself, as the example's Cancel does. A choice that must be made checks in the app's submit, or stands in a
  `RawFormField` whose builder passes its `errorText` on. A whole form:

  ```dart
  final form = GlobalKey<RawFormState>();
  final title = TextEditingController();
  final page = RawForm(
    key: form,
    onSubmitted: () {
      // Every validator passed: save title.text.
    },
    child: Column(
      children: [
        ComicTextField(
          controller: title,
          labelText: 'Title',
          validator: (v) => (v ?? '').trim().isEmpty ? 'Give the book a title' : null,
        ),
        ComicButton.filled(onPressed: () => form.currentState!.submit(), child: Text('Save')),
      ],
    ),
  );
  ```

  A `ComicSegmentedButton` hugs its segments and draws no
  label: give it one with `ComicFormField(label:)`, and `expandedInsets` makes it fill its row. A `ComicSwitchRow`
  is a list's row and rules its top edge, so one alone in a form takes `isFirst: true`.
- **Dates and figures.** `ComicDateField` raises the calendar and shows the day chosen as
  `RawWidgetsLocalizations.formatMediumDate` writes it, in the app's language ("Mar 14, 2026" under `ComicApp` in
  English, "14 Mar 2026" in British English): write your own days, times and figures through the same localizations
  (`formatFullDate`, `formatTimeOfDay`, `formatDecimal`, `formatPercent`). Call `initializeDateFormatting()` for
  localized month and weekday names; `firstWeekday` changes the Monday start; time pickers follow the platform's 24-hour
  setting; pass counts and money already formatted.
- **Dialogs and toasts.** A `ComicDialog` pops in as a panel on its print with a short bounce (a cut under Reduce
  Motion); its buttons don't close it on their own: each pops the route with its answer, which `showComicDialog`
  returns, and Escape, the barrier and the back gesture return null:

  ```dart
  final ok = await showComicDialog<bool>(
    context,
    builder: (context) => ComicDialog(
      title: const Text('Delete this book?'),
      actions: [
        ComicButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
        ComicButton.filled(isDestructiveAction: true, onPressed: () => Navigator.pop(context, true), child: Text('Delete')),
      ],
    ),
  );
  ```

  Focus goes back where it was. `showComicToast(context, …)` and `showComicSnackBar` work
  from any context under the host, a destination's page or the root: the toast stands in the host's toaster, stays in
  sight when the destination changes, and stands above the tab bar, a page's footer and the keyboard.
- **Labels.** A part's `label`, `title` and other words are a `Widget`, as Flutter's own widgets take them; `semanticLabel`
  is a name only a screen reader hears. A `Text` is lettered in Comic's faces (capitals where the part letters them:
  write the words in plain case) and read aloud as written; any other widget is laid out as given under the part's text
  style. Its icon is a `Widget` too (an `Icon`, an image, a mark of the app's own). A widget test finds lettered words
  as drawn, `find.text('READ ON')`, or with a finder that ignores case.
- **Keyboard and focus.** Every control reports its role, label, value and state and leaves its decorative print out.
  Tab moves in reading order; Enter and Space press, arrows move within groups, Escape closes what is raised, and the
  part the keys are on pops off its print, up and toward the start. Every part with one focus target takes
  `focusNode` and `autofocus`; a field owns a `controller` only when you give none.
- **Touch and motion.** Every control takes at least 40 by 40, for a finger and a pointer alike (ui_core's floor); a
  `RawTapTargetScope` above the theme sets an app's own. In a run of chips or links the targets reach into the room
  between them. With reduced motion on, every change of state switches at once.
- **Text size.** Parts follow the system's text scale: words wrap or end with an ellipsis on purpose, controls grow
  taller, and dialogs and sheets scroll; every gallery page is tested at text scale 2.0. To offer a text-size setting,
  set `MediaQuery`'s `textScaler` in `ComicApp(builder:)`.
- **Languages and right to left.** Under a right-to-left `Directionality` arrows and chevrons turn, fills and sliders
  run from the start side, and swipes and carousels follow the reading direction. `ComicApp` loads
  ui_core's shared words (Close, Cancel, Today), Comic's own (file prompts, ratings, in English) and the Material and
  Cupertino words its text fields read; give it `supportedLocales: RawWidgetsLocalizations.supportedLocales` for
  ui_core's 30 languages, turning the app right to left in Arabic or Hebrew. No `flutter_localizations` is needed. On
  another app widget, list `RawWidgetsLocalizations.delegate` and `ComicLocalizations.delegate` in its
`localizationsDelegates`. Extend `ComicLocalizations` for Comic's words in another language, and
  `DefaultRawWidgetsLocalizations` to change the shared ones. Bangers and Shantell Sans cover Latin; other scripts fall
  back to the platform's fonts (on the web the Noto fonts the engine fetches; a build made with `--no-web-resources-cdn`
  must bundle its own).

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. comic_ui depends on ui_core
^1.0.1 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Bangers and Shantell Sans use the SIL Open Font License 1.1. Lucide icons
use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
