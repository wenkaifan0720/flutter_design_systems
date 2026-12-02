# gloss_ui

Gloss is a skeuomorphic design system for Flutter: glossy buttons, recessed panels and sunken fields on a glazed
off-white surface, across a full kit of navigation, forms, lists, overlays and charts, in Gloss's own jade or a
colour of your own, by day and by night.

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
flutter pub add gloss_ui lucide_icons_flutter
```

## A first app

```dart
import 'package:gloss_ui/gloss_ui.dart';

void main() => runApp(
  const GlossApp(
    home: GlossScreen(
      topBar: GlossTopBar(title: Text('Books'), large: true),
      body: GlossWell(children: [GlossListTile(title: Text('Middlemarch'))]),
    ),
  ),
);
```

`GlossApp` is the whole app: Gloss's theme by day and by night, its porcelain page, its toasts, its page motion (the
iOS swipe back included), its words and each language's reading direction, with no other import. On Flutter 3.50 or
later a new project's `lib/main.dart` imports material_ui and builds a `MaterialApp`; replace it with this.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations and a main action, a book
list that opens each book beside it on a wide window and on its own page on a phone, row actions, a form that checks
itself and takes a date, a dialog, and settings with two palettes, Gloss's own and one moulded in Shelf's colour,
each with its swatch. `example/lib/gallery.dart`
(`flutter run -t lib/gallery.dart`) is Simmer, a week of dinners, with every part on its page.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `GlossApp`, `GlossHost`, `GlossPageRoute`, `GlossAppShell`, `GlossBrand`, `GlossActKey`, `GlossScreen`, `GlossPage`, `GlossSheetPage`, `GlossTopBar`, `GlossSliverTopBar`, `GlossTabBar`, `GlossNavigationBar`, `GlossNavigationRail`, `GlossSidebar`, `GlossBreadcrumb`, `GlossPagination`, `GlossPageDots`, `GlossStepProgress`, `GlossMenuBar`, `GlossCommandPalette` |
| Forms | `GlossButton` (`.filled`, `.text`), `GlossIconButton`, `GlossButtonGroup`, `GlossSplitButton`, `GlossToggle`, `GlossToggleGroup`, `GlossLink`, `GlossKbd`, `GlossForm`, `GlossFormField`, `GlossTextField`, `GlossTextFormField`, `GlossTextArea`, `GlossPasswordField`, `GlossSearchField`, `GlossInputGroup`, `GlossOtpField`, `GlossTagInput`, `GlossSelect`, `GlossCombobox`, `GlossRadioGroup`, `GlossRadio`, `GlossCheckbox`, `GlossSwitch`, `GlossSegmentedButton`, `GlossChip`, `GlossSlider`, `GlossRangeSlider`, `GlossStepper`, `GlossRating`, `GlossColorPicker`, `GlossFileDrop`, `GlossDatePicker`, `GlossDateRangePicker`, `GlossCalendar`, `GlossTimePicker`, `GlossWheelPicker` |
| Lists and data | `GlossWell`, `GlossListTile`, `GlossSectionHeader`, `GlossSwipeRow`, `GlossReorderableList`, `GlossTree`, `GlossDescriptionList`, `GlossTable`, `GlossDataTable`, `GlossDisclosure`, `GlossCarousel`, `GlossSplitView`, `GlossScrollArea`, `GlossPullToRefresh`, `GlossCard`, `GlossAvatar`, `GlossAvatarGroup`, `GlossMedia`, `GlossDivider` |
| Overlays | `GlossDialog`, `showGlossDialog`, `showGlossSheet`, `showGlossSideSheet`, `showGlossActionSheet`, `GlossMenu`, `GlossPopover`, `GlossHoverCard`, `GlossTooltip` |
| Feedback | `showGlossToast`, `GlossTag`, `GlossBadge`, `GlossBanner`, `GlossSkeleton`, `GlossSpinner`, `GlossProgressBar`, `GlossMeter`, `GlossTimeline` |
| Charts | `GlossLineChart`, `GlossAreaChart`, `GlossBarChart`, `GlossPieChart`, `GlossSparkline` |

## Colour

Gloss's own colours are the default: jade, a deep green gel on the glazed off-white porcelain by day and the same
objects in low light by night (`GlossThemeData.light()` and `GlossThemeData.dark()`, or `GlossThemeData.jade(brightness)`),
which `GlossApp` and `GlossHost` use when you give no theme.

Set the gel directly with `GlossThemeData.from(gel: …)`. The middle of a filled key uses that exact colour.
The finish tints the porcelain and `bodyTone` shifts its lightness. Each face keeps a lit top edge and a darker foot.

```dart
GlossApp(
  theme: GlossThemeData.from(gel: const Color(0xFF7A3E8E)),
  darkTheme: GlossThemeData.from(
    gel: const Color(0xFF7A3E8E),
    brightness: Brightness.dark,
  ),
  home: const GlossScreen(
    topBar: GlossTopBar(title: Text('Books')),
    body: GlossWell(children: [GlossListTile(title: Text('Middlemarch'))]),
  ),
)
```

Success stays green in every theme (`GlossTagTone.success`, `GlossBannerTone.success`), so it never reads as the gel;
in jade's own a success tag takes a yellower green.

**A palette picker.** A picker is a `GlossRadioGroup<RawNamedPalette>` with
`trailingOf: (palette) => GlossPaletteSwatch(palette)`, as the example's settings do: a `RawNamedPalette` holds an
`id` to store, a `label` to show and the gel and page to draw it by, and `GlossPaletteSwatch` draws it as a glazed
bead in a dish of the page, ringed in the quieter ink so it keeps its edge on every ground by day and by night, at an
icon's size. The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/) has five more
gels as code to copy: sapphire, amethyst, amber, rose and teal.

## Make it yours

Jade is the default. Copy an edition from `example/lib/presets/porcelain.dart` and pass it to `GlossApp` as both a day and a night theme.

| Edition | Porcelain and mould |
| --- | --- |
| Parlour | Plum on warm cream with a fine rim and moderately deep wells. |
| Toybox | Raspberry candy glaze, tall keys, broad corners and heavy lettering. |
| Instrument | Navy satin on brushed blue-grey, short controls, tight corners and tracked labels. |
| Tidepool | Sky gel with capsule keys and a horizontal pinstripe ground. |
| Matte | Clay gel over linen with a diffuse finish and shallow wells. |

The five recipes share their rim and lettering construction. Load the example’s bundled IBM Plex Sans face before using Instrument.

```dart
import 'package:gloss_ui/gloss_ui.dart';

enum PorcelainEdition { jade, parlour, toybox, instrument, tidepool, matte }

/// Build the edition in the current brightness.
GlossThemeData porcelainEdition(
  PorcelainEdition edition,
  Brightness brightness,
) {
  if (edition == PorcelainEdition.jade) return GlossThemeData.jade(brightness);
  final (
    gel,
    finish,
    glaze,
    texture,
    height,
    corner,
    depth,
    stroke,
    weight,
    spacing,
  ) = switch (edition) {
    PorcelainEdition.parlour => (
      0xff783f74,
      0xffe1cdb8,
      GlossGlaze.glossy,
      GlossPageTexture.plain,
      46.0,
      10.0,
      1.25,
      1.4,
      FontWeight.w600,
      .15,
    ),
    PorcelainEdition.toybox => (
      0xffc62b6d,
      0xffeac6c9,
      GlossGlaze.candy,
      GlossPageTexture.plain,
      54.0,
      19.0,
      1.45,
      2.0,
      FontWeight.w800,
      .4,
    ),
    PorcelainEdition.instrument => (
      0xff284c70,
      0xff617e91,
      GlossGlaze.satin,
      GlossPageTexture.brushed,
      40.0,
      4.0,
      .82,
      1.5,
      FontWeight.w600,
      .7,
    ),
    PorcelainEdition.tidepool => (
      0xff3079ab,
      0xffbbdce5,
      GlossGlaze.candy,
      GlossPageTexture.pinstripes(),
      48.0,
      24.0,
      1.10,
      1.0,
      FontWeight.w700,
      .1,
    ),
    PorcelainEdition.matte => (
      0xff965d46,
      0xffd3c4ac,
      GlossGlaze.matte,
      GlossPageTexture.linen,
      44.0,
      7.0,
      .55,
      1.0,
      FontWeight.w500,
      .45,
    ),
    _ => throw StateError('Jade uses the published theme'),
  };
  final base = GlossThemeData.from(
    gel: Color(gel),
    finish: Color(finish),
    brightness: brightness,
    typeface: edition == PorcelainEdition.instrument
        ? const RawTypeface(family: 'IBM Plex Sans', fallback: ['sans-serif'])
        : null,
  );
  final c = base.colors;
  final side = BorderSide(
    width: stroke,
    color: Color.lerp(
      c.ink,
      c.page,
      brightness == Brightness.light ? .57 : .64,
    )!,
  );
  final border = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(corner),
  );
  final key = GlossButton.styleFrom(
    shape: border,
    side: side,
    depth: depth,
    padding: EdgeInsets.symmetric(
      horizontal: edition == PorcelainEdition.instrument ? 13 : 20,
    ),
  );
  final choice = GlossCheckbox.styleFrom(
    fixedSize: Size.square(
      edition == PorcelainEdition.toybox
          ? 31
          : edition == PorcelainEdition.instrument
          ? 21
          : 26,
    ),
    borderRadius: BorderRadius.circular(corner * .45),
    side: side,
  );
  final label = base.textTheme.label.copyWith(
    fontWeight: weight,
    letterSpacing: spacing,
    fontVariations: glossWeightAxis(weight),
  );
  return base.copyWith(
    glaze: glaze,
    pageTexture: texture,
    wellDepth: depth,
    controlHeight: height,
    textTheme: base.textTheme.copyWith(
      label: label,
      title: base.textTheme.title.copyWith(
        fontWeight: weight,
        letterSpacing: spacing,
        fontVariations: glossWeightAxis(weight),
      ),
    ),
    shapeScheme: base.shapeScheme.copyWith(
      corners: base.shapeScheme.corners.scaled(corner / 12),
    ),
    buttonStyle: key,
    filledButtonStyle: key,
    checkboxStyle: choice,
    radioStyle: GlossRadio.styleFrom(
      fixedSize: choice.fixedSize?.resolve({}),
      side: side,
    ),
    textFieldStyle: GlossTextField.styleFrom(shape: border, side: side),
    segmentedButtonStyle: GlossSegmentedButton.styleFrom(
      shape: border,
      side: side,
    ),
  );
}
```

Each widget reads its own style first, followed by its part theme and the Gloss default. A small choice can keep a generous touch area. Text children inherit the look's type and icon children inherit the surrounding size and ink. A custom widget can carry its own semantics. Supply `semanticLabel` on a menu or choice item when its label has no words.

```dart
import 'package:gloss_ui/gloss_ui.dart';

GlossThemeData workshop(Brightness brightness) => GlossThemeData.from(
  gel: const Color(0xff284c70),
  finish: const Color(0xff617e91),
  brightness: brightness,
).copyWith(
  glaze: GlossGlaze.satin,
  pageTexture: GlossPageTexture.brushed,
  wellDepth: .8,
  controlHeight: 40,
  checkboxStyle: GlossCheckbox.styleFrom(
    fixedSize: const Size.square(28),
    borderRadius: BorderRadius.circular(12),
    side: const BorderSide(width: 2, color: Color(0xff62788b)),
  ),
);

Widget save(VoidCallback onSave) => GlossButton.filled(
  onPressed: onSave,
  style: GlossButton.styleFrom(
    shape: const ContinuousRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  ),
  child: const Text('Save'),
);
```

A `GlossFace` accepts an outlined border, a `BorderSide` and custom shadows. The glaze follows the mould; inner fills follow its inset. `GlossThemeData.glyphs` replaces built-in roles, `typeface` carries the family's cap height, and `GlossMotion.none` settles controls immediately. Use a decoration with `GlossPageTexture.decoration` to put a bundled image on the page.

## Good to know

- **Imports.** `package:gloss_ui/gloss_ui.dart` holds every part, `GlossApp`, `GlossHost` and `GlossAppShell`
  included, and re-exports Flutter's widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*`
  parts), so an app needs no other import. Gloss draws Lucide's icons: name them from
  `package:lucide_icons_flutter/lucide_icons.dart` (`LucideIcons.bookOpen`).
- **The app and the host.** `GlossApp` is a `WidgetsApp` with Gloss installed, as `CupertinoApp` is Cupertino's: it
  mounts a `GlossHost` over its navigator, which picks the light or dark theme, paints the porcelain page, gives an
  app's own text Gloss's ink, holds the toasts and eases a change of theme or appearance. Under a `MaterialApp`, a
  `CupertinoApp` or a bare `WidgetsApp`, put a `GlossHost` in its `builder:`. Call `await glossLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and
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
  and rows reflow. To offer a text-size setting, set `MediaQuery`'s `textScaler` in `GlossApp`'s `builder`. `GlossSlider` draws no value of its own: show it in its `GlossFormField`'s label ("Text size: 120%"),
  and give `semanticFormatterCallback` the same words, since a screen reader otherwise hears the slider's position in
  its range as a percentage.
- **Motion and touch.** Dialogs, sheets, tabs and toasts respect reduced motion. Controls stand at ui_core's touch
  floor of 40 by 40 for touch and 24 by 24 for a pointer. A larger app target takes precedence. Charts expose their values to screen readers and scale their
  axis labels with the text size.
- **Languages and right to left.** Controls follow the ambient `Directionality`, the light and its shadows included.
  `GlossApp` carries ui_core's words and each language's reading direction: give it
  `supportedLocales: RawWidgetsLocalizations.supportedLocales` for the parts' words and dates in ui_core's 30
  languages, Arabic and Hebrew right to left, and your own delegates in `localizationsDelegates`. Word a count in each
  language's forms with `package:intl`'s `Intl.plural` (or your localizations' plurals), never by concatenation.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. gloss_ui depends on ui_core
^2.0.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Plus Jakarta Sans uses the SIL Open Font License 1.1. Lucide icons use the
ISC and MIT licenses. Full notices are in `THIRD_PARTY_NOTICES/`.
