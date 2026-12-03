# material_expressive_ui

Material Expressive is Material 3 Expressive for Flutter, built on its own: spring-animated buttons that change shape
as they are pressed, form fields, pickers, charts and adaptive navigation, with shapes, colour schemes and motion that
follow the AndroidX Compose implementation, by day and by night, in Material's baseline colours or ones grown from
your brand's.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/desktop_light.webp" width="72.7%" alt="Material Expressive on a 1024 × 768 desktop by day: a navigation rail, the book list beside the open book's form, pill buttons in a purple scheme.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/phone_light.webp" width="25.2%" alt="Material Expressive on a 375 × 812 phone by day: the book list in rounded rows with status tags, above a navigation bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Material Expressive on a 1024 × 768 desktop by night: the same rail, list and form in the dark purple scheme.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/phone_dark.webp" width="25.2%" alt="Material Expressive on a 375 × 812 phone by night: the book list and the navigation bar in the dark scheme.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=material_expressive) · [API
reference](https://pub.dev/documentation/material_expressive_ui/latest/)

## Install

```sh
flutter pub add material_expressive_ui
```

## A first app

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() => runApp(
  const ExpressiveApp(
    title: 'Books',
    home: ExpressiveScaffold(
      topBar: ExpressiveAppBar(title: Text('Books')),
      body: ExpressiveListTile(title: Text('Stoner')),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers and takes a date,
a dialog answered, and settings with two palettes, Baseline and a teal grown from a seed. `example/lib/gallery.dart`
(`flutter run -t lib/gallery.dart`) opens every part on a page of its own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `ExpressiveHost`, `ExpressiveAppShell` (`.branches`), `ExpressiveScaffold`, `ExpressiveAppBar`, `ExpressiveNavigationBar`, `ExpressiveNavigationRail`, `ExpressiveNavigationDrawer`, `ExpressiveTabBar`, `ExpressiveMenuBar`, `ExpressiveSearchBar`, `ExpressiveDockedToolbar`, `showExpressiveNavigationDrawer`, `ExpressivePagination`, `ExpressiveBreadcrumb`, `ExpressivePageDots`, `ExpressiveStepProgress`, `ExpressiveSplashScreen` |
| Forms | `ExpressiveFilledButton` (`.tonal`), `ExpressiveOutlinedButton`, `ExpressiveElevatedButton`, `ExpressiveTextButton`, `ExpressiveIconButton`, `ExpressiveIconToggleButton`, `ExpressiveToggleButton`, `ExpressiveToggleGroup`, `ExpressiveButtonGroup`, `ExpressiveSplitButton`, `ExpressiveFloatingActionButton`, `ExpressiveFabMenu`, `ExpressiveFloatingToolbar`, `ExpressiveLink`, `ExpressiveTextField`, `ExpressiveTextArea`, `ExpressivePasswordField`, `ExpressiveSearchField`, `ExpressiveNumberField`, `ExpressiveInputOtp`, `ExpressiveInputGroup`, `ExpressiveFormField`, `ExpressiveSelect`, `ExpressiveCombobox`, `ExpressiveMultiSelect`, `ExpressiveFileUpload`, `ExpressiveRadioGroup`, `ExpressiveRadioRow`, `ExpressiveCheckboxRow`, `ExpressiveSwitchRow`, `ExpressiveCheckbox`, `ExpressiveRadio`, `ExpressiveSwitch`, `ExpressiveSegmentedButton`, `ExpressiveMultiChoiceSegmentedButton`, `ExpressiveChoiceGroup`, `ExpressiveChoiceTile`, `ExpressiveChip`, `ExpressiveChipRow`, `ExpressiveSlider`, `ExpressiveVerticalSlider`, `ExpressiveRangeSlider`, `ExpressiveRating`, `ExpressiveColorPicker`, `ExpressiveDockedDatePicker`, `ExpressiveDatePicker`, `ExpressiveDateRangePicker`, `ExpressiveCalendar`, `ExpressiveTimePicker`, `ExpressiveTimeInput`, `ExpressiveDatePickerDialog`, `ExpressiveTimePickerDialog`, `showExpressiveDatePicker`, `showExpressiveDateRangePicker`, `showExpressiveTimePicker` |
| Lists and data | `ExpressiveListSection`, `ExpressiveListTile` (`.selectable`), `ExpressiveSectionHeader`, `ExpressiveDescriptionList`, `ExpressiveSwipeActions`, `ExpressiveSwipeToDismiss`, `ExpressiveReorderableListView`, `ExpressiveDisclosure`, `ExpressiveDivider`, `ExpressiveGrid`, `ExpressiveCard`, `ExpressiveCarouselView`, `ExpressiveTimeline`, `ExpressiveDataTable`, `ExpressiveTable`, `ExpressiveStat`, `ExpressiveAmount`, `ExpressiveCounter`, `ExpressiveAvatar`, `ExpressiveAvatarGroup`, `ExpressiveImagePlaceholder`, `ExpressiveMedia`, `ExpressiveText`, `ExpressiveHeroMoment`, `ExpressiveMessageBubble`, `ExpressiveScrollArea`, `ExpressiveResizable` |
| Overlays | `ExpressiveDialog`, `showExpressiveDialog`, `ExpressiveBottomSheet`, `showExpressiveBottomSheet`, `ExpressiveSheet`, `showExpressiveMenu`, `ExpressiveMenu`, `ExpressivePopover`, `showExpressivePopover`, `ExpressiveCoachMark`, `ExpressiveTooltip`, `ExpressivePlainTooltip`, `ExpressiveRichTooltip` |
| Feedback | `showExpressiveSnackBar`, `ExpressiveSnackBar`, `ExpressiveBanner`, `ExpressiveEmptyState`, `ExpressiveLoadingState`, `ExpressiveErrorState`, `ExpressiveSuccessState`, `ExpressiveStatusView`, `ExpressiveTag`, `ExpressiveBadge`, `ExpressiveSkeleton`, `ExpressiveLinearProgressIndicator`, `ExpressiveCircularProgressIndicator`, `ExpressiveLoadingIndicator`, `ExpressiveMeter`, `ExpressiveRefreshIndicator` |
| Charts | `ExpressiveChart`, `ExpressiveLineChart`, `ExpressiveAreaChart`, `ExpressiveBarChart`, `ExpressivePieChart`, `ExpressiveSparkline` |
| Theme and building blocks | `ExpressiveApp`, `ExpressiveTheme`, `AnimatedExpressiveTheme`, `ExpressiveThemeData`, `ExpressivePaletteSwatch`, `ExpressiveIcon`, `ExpressiveSymbols`, `ExpressivePressable`, `ExpressiveSpringValue` (`ExpressiveSpringTween`, `ExpressiveSpringColor`, `ExpressiveSpringSize`, `ExpressiveSpringShape`) |

## Colour

The package carries Material's baseline scheme, `ExpressiveThemeData.baseline(brightness)` (seed #6750A4, tonal spot,
Expressive motion), in light, dark and high contrast (`baseline(brightness, 1)`). An app's own colours grow from a
seed: `ExpressiveThemeData.from(seed: brand, brightness: brightness)` builds Material's tonal-spot scheme round it, every
role in the seed's family, its words held to their contrast (`contrastLevel: 1` for high contrast). Its status tones
(success and warning) stay Baseline's: a seed near green or amber brings its primary close to them, so give such a
theme its own with `copyWith(status:)`. A palette in
another variant (neutral, nearly grey; vibrant, fuller) or with a motion of its own is an `ExpressiveThemeSpec`: its
colour roles as Material's colour utilities bake them, built with `ExpressiveThemeData.fromBaked(spec, brightness)`.
The docs site's Colour page has five as code to copy: Slate, Bloom, Grove, Ember and Tide.

```dart
ExpressiveApp(
  theme: ExpressiveThemeData.from(seed: const Color(0xFF00695C)),
  darkTheme: ExpressiveThemeData.from(
    seed: const Color(0xFF00695C),
    brightness: Brightness.dark,
  ),
  home: const Center(child: Text('Books')),
)
```

For a settings choice, `ExpressivePaletteSwatch` draws a `RawNamedPalette` (an `id` to store, a `label` to show, its
primary and its surface by day and by night) beside its name: the primary as a disc in a ring of the surface, edged in
the theme's `outline` on every ground, an icon's size where it stands, so it goes in a row's `leading`: an
`ExpressiveRadioOption`'s (as the example's settings put it) or an `ExpressiveListTile`'s. A stored id is the app's to
map to its themes.

## Make it yours

- **Light and dark.** `ExpressiveApp(brightness:)` left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it. A change of brightness or palette moves across on the theme's motion. `theme` and
  `darkTheme` (and `highContrastTheme`, `highContrastDarkTheme`) are used as they are.
- **Your own colours.** `ExpressiveThemeData.from(seed: brand, brightness: brightness)` derives a scheme from a brand
  colour, in any of Material's nine scheme variants (`variant:` `tonalSpot`, the default, `neutral`, `vibrant`,
  `expressive`, `fidelity`, `content`, `rainbow`, `fruitSalad` or `monochrome`), at any contrast level from -1 to 1
  (`contrastLevel:`), with the status colours pulled toward the brand (`harmonizeStatus: true`) or kept as
  Material's. The roles stay Material's: a theme changes their values, not what each role is for.
- **Signature options.** Each is a theme value, set with `copyWith`:
  - *Corners*: `shapeScheme: RawShapeScheme(corners: RawCornerScale(...), stroke:, depth:)`. The five steps (4, 8,
    12, 16 and 28 by default) are drawn as given, in a corner `style`: `round`, `continuous` (squircle), `bevel`,
    `notch`, `step` or `concave`. The style goes to the containers (cards, sheets, dialogs, fields, buttons below
    full); pills and circles (indicators, switches, avatars, chips set to full) stay round in every style, and the
    three inward cuts go no deeper than a third of a part's shorter side. A shape, `borderRadius` or cut you pass to a part
    theme or a style draws as given, deeper than a third too, even where it splits a switch's thumb. `fullMaxRadius` stops a pill's ends at a radius; `stroke` scales the parts' own
    outlines and `depth` their shadows (0 casts none). A style's `corners` (`RawCorners`) sets one part's corners,
    each a step of the scale, start and end following the reading direction; a joined part (a segmented button, a
    split button, a menu's group) takes them at its outer corners only. `ExpressiveThemeData.shapeRanges` holds the
    ranges Expressive's own palettes keep to, as advice.
  - *Shapes*: any of Material's 35 shapes on any part, as a part theme's or a style's `shape`:
    `ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie9Sided)` for a floating action button, `sunny` or
    `clover4Leaf` for avatars. A press still morphs the shape on its spring.
  - *Motion and expression*: `motion: ExpressiveMotion(scheme:)` takes `expressive` (springs that overshoot),
    `standard` or `none` (every spring snaps); its `mode` follows ui_core's `RawMotionScope` (`full`, `reduced` or
    `off`), so one scope over the app calms or stops every part. A part theme's or a style's `motion` (a `RawMotion`:
    `RawMotion.spring`, `RawMotion.timed`, `RawMotion.none` or `RawMotion.fromAnimationStyle`) moves that part's
    shape, colours and depth on its own curve. `expression:` `calm`, `balanced` or `bold` sets how many hero
    moments an app may spend, one a page at most.
  - *State layers*: `stateLayers: ExpressiveStateLayers(hoverOpacity:, focusOpacity:, pressedOpacity:,
    draggedOpacity:)`.
  - *Density*: `density: ExpressiveDensity.compact`, `comfortable` or any `ExpressiveDensity(horizontal:,
    vertical:)` in Flutter's four-pixel steps; touch targets keep their minimum.
  - *Lettering*: `type: theme.type.copyWith(display:, text:, overrides:)`, each face a ui_core `RawTypeface`
    (`family`, `package`, `fallback` and its `capHeight`, which centres labels on the face's own capitals).
    `ExpressiveTextTheme.robotoFlex` and `ExpressiveTextTheme.jost` come with the package; an app's own family is a
    font it bundles, as `RawTypeface(family: 'Brand', capHeight: 0.7)`. `overrides` lays a `TextStyle` over a role
    (`ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w600)`); a weight moves Roboto Flex's weight axis
    too, a size its optical size.
- **Presets.** The example's `lib/presets/expressive_presets.dart` holds five presets written with the public API
  alone. Each is a style and its own colours, apart: the colours function gives its theme by day and by night (a
  scheme variant, contrast and status colours from one seed), and the style function lays corners, lettering,
  density, motion, expression and part themes over any palette's theme, reading colours by role only. So a style
  goes over your own colours as well as its own:

  ```dart
  final own = ledgerStyle(ledgerColors(brightness));
  final yours = ledgerStyle(ExpressiveThemeData.from(seed: brand, brightness: brightness));
  ```

  Each keeps the look's laws: round corners on a scale inside `shapeRanges`, pills that stay pills, Material's
  outlines, elevation and state layers, and springs. The options past those laws (another corner style,
  `fullMaxRadius`, `stroke`, `depth`, state-layer opacities, motion `none`) are yours to take. Copy the block
  nearest your brand and change what you like; none is part of the package's API. The example's Customize panel
  puts any style over any colours (`?style=ledger&colours=baseline` on the web).
  - *Ledger*. A quiet working tool: small corners, hairline outlines on cards and list rows, closer rows, calm standard motion and semibold titles.

  ```dart
  /// Ledger's colours: a steel-blue seed kept at its own chroma (fidelity) at
  /// medium contrast.
  ExpressiveThemeData ledgerColors(Brightness brightness) =>
      ExpressiveThemeData.from(
        seed: const Color(0xFF3F6E8C),
        brightness: brightness,
        variant: ExpressiveSchemeVariant.fidelity,
        contrastLevel: .5,
      );

  /// Ledger, a quiet working tool: small corners, one density step closer,
  /// standard motion, calm expression, semibold titles and tracked labels, and
  /// cards and list rows outlined in a hairline of the palette's outline
  /// variant.
  ExpressiveThemeData ledgerStyle(ExpressiveThemeData palette) {
    final hairline = ExpressiveComponentThemeData(
      side: WidgetStatePropertyAll(
        BorderSide(color: palette.colors.outlineVariant),
      ),
    );
    return palette.copyWith(
      expression: ExpressiveExpression.calm,
      motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
      density: ExpressiveDensity.comfortable,
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 2,
          small: 4,
          medium: 8,
          large: 12,
          extraLarge: 20,
        ),
      ),
      type: palette.type.copyWith(
        overrides: const {
          ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w600),
          ExpressiveTextRole.label: TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: .2,
          ),
        },
      ),
      cardTheme: hairline,
      listTileTheme: hairline,
    );
  }
  ```
  - *Playground*. Louder than the look: the largest corners, looser rows, Jost throughout, a sunny button and clover avatars.

  ```dart
  /// Playground's colours: a raspberry seed with its hues turned (the
  /// expressive variant) and status colours pulled toward it.
  ExpressiveThemeData playgroundColors(Brightness brightness) =>
      ExpressiveThemeData.from(
        seed: const Color(0xFFD81B60),
        brightness: brightness,
        variant: ExpressiveSchemeVariant.expressive,
        harmonizeStatus: true,
      );

  /// Playground, louder than the look: the largest corners the look's ranges
  /// keep, one density step looser, bold expression, Jost throughout with
  /// heavier headings, a sunny floating action button and clover avatars.
  ExpressiveThemeData playgroundStyle(ExpressiveThemeData palette) =>
      palette.copyWith(
        expression: ExpressiveExpression.bold,
        density: const ExpressiveDensity(horizontal: 1, vertical: 1),
        shapeScheme: const RawShapeScheme(
          corners: RawCornerScale(
            extraSmall: 8,
            small: 12,
            medium: 16,
            large: 24,
            extraLarge: 36,
          ),
        ),
        type: palette.type.copyWith(
          display: ExpressiveTextTheme.jost,
          text: ExpressiveTextTheme.jost,
          overrides: const {
            ExpressiveTextRole.display: TextStyle(fontWeight: FontWeight.w600),
            ExpressiveTextRole.headline: TextStyle(fontWeight: FontWeight.w600),
          },
        ),
        floatingActionButtonTheme: const ExpressiveComponentThemeData(
          shape: WidgetStatePropertyAll(
            ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.sunny),
          ),
        ),
        avatarTheme: const ExpressiveComponentThemeData(
          shape: WidgetStatePropertyAll(
            ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.clover4Leaf),
          ),
        ),
      );
  ```
  - *Reader*. For long reading: corners a step under the look's, calm standard motion, light headings and roomy body lines.

  ```dart
  /// Reader's colours: a sepia seed whose own colour leads (the content
  /// variant) at high contrast.
  ExpressiveThemeData readerColors(Brightness brightness) =>
      ExpressiveThemeData.from(
        seed: const Color(0xFF8B5E34),
        brightness: brightness,
        variant: ExpressiveSchemeVariant.content,
        contrastLevel: 1,
      );

  /// Reader, for long reading: corners a step under the look's, standard
  /// motion, calm expression, light display and headline weights and roomy
  /// body lines.
  /// Give it a serif of your own through `display:` and `text:` once your
  /// app bundles one.
  ExpressiveThemeData readerStyle(ExpressiveThemeData palette) =>
      palette.copyWith(
        expression: ExpressiveExpression.calm,
        motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
        shapeScheme: const RawShapeScheme(
          corners: RawCornerScale(
            extraSmall: 2,
            small: 6,
            medium: 10,
            large: 14,
            extraLarge: 24,
          ),
        ),
        type: palette.type.copyWith(
          overrides: const {
            ExpressiveTextRole.display: TextStyle(fontWeight: FontWeight.w300),
            ExpressiveTextRole.headline: TextStyle(fontWeight: FontWeight.w300),
            ExpressiveTextRole.body: TextStyle(height: 1.6),
          },
        ),
      );
  ```
  - *Monochrome*. Ink on paper, its identity in its colours (greys only): square small corners, a Jost display, chosen parts filled in ink.

  ```dart
  /// Monochrome's colours, its identity: the monochrome variant, greys only.
  ExpressiveThemeData monochromeColors(Brightness brightness) =>
      ExpressiveThemeData.from(
        seed: const Color(0xFF455A64),
        brightness: brightness,
        variant: ExpressiveSchemeVariant.monochrome,
      );

  /// Monochrome, ink on paper: square extra-small corners and small ones
  /// above, standard motion, calm expression, a Jost display over tracked
  /// semibold labels, and the chosen chip, tab, row and segment filled in the
  /// palette's primary (the chosen destination's indicator in its outline),
  /// so a choice stands apart without a hue of its own.
  ExpressiveThemeData monochromeStyle(ExpressiveThemeData palette) {
    final c = palette.colors;
    final chosen = ExpressiveComponentThemeData(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.primary : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.onPrimary : null,
      ),
    );
    return palette.copyWith(
      expression: ExpressiveExpression.calm,
      motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 0,
          small: 4,
          medium: 8,
          large: 12,
          extraLarge: 20,
        ),
      ),
      type: palette.type.copyWith(
        display: ExpressiveTextTheme.jost,
        overrides: const {
          ExpressiveTextRole.label: TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        },
      ),
      chipTheme: chosen,
      tabTheme: chosen,
      listTileTheme: chosen,
      segmentedButtonTheme: chosen,
      // A destination's label stands outside its indicator, so the indicator
      // alone darkens, under the icon's own ink.
      navigationItemTheme: ExpressiveComponentThemeData(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.outline : null,
        ),
      ),
    );
  }
  ```
  - *Vivid*. Colour first (full orange): rounder corners, heavy tight headings, bold expression, a cookie button and avatars.

  ```dart
  /// Vivid's colours, its identity: an orange seed at full colour (the
  /// vibrant variant) with status colours pulled toward it.
  ExpressiveThemeData vividColors(Brightness brightness) =>
      ExpressiveThemeData.from(
        seed: const Color(0xFFFF6D00),
        brightness: brightness,
        variant: ExpressiveSchemeVariant.vibrant,
        harmonizeStatus: true,
      );

  /// Vivid, colour first: corners a step rounder than the look's, heavy tight
  /// display and headline lettering, bold expression, and a nine-sided cookie
  /// for the floating action button and the avatars.
  ExpressiveThemeData vividStyle(ExpressiveThemeData palette) {
    const cookie = ExpressiveComponentThemeData(
      shape: WidgetStatePropertyAll(
        ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie9Sided),
      ),
    );
    return palette.copyWith(
      expression: ExpressiveExpression.bold,
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 6,
          small: 10,
          medium: 14,
          large: 20,
          extraLarge: 32,
        ),
      ),
      type: palette.type.copyWith(
        overrides: const {
          ExpressiveTextRole.display: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
          ExpressiveTextRole.headline: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -.5,
          ),
          ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w700),
        },
      ),
      floatingActionButtonTheme: cookie,
      avatarTheme: cookie,
    );
  }
  ```
- **Glyphs.** A part's glyph slot takes a Widget, as Flutter's do. `ExpressiveIcon(ExpressiveSymbols.add)` springs
  the glyph's fill from outlined to filled when a toggle, a destination or a choice is chosen, as Compose's Material
  Symbols do; a plain `Icon`, an SVG or a picture is drawn as given, at the part's icon size and in its ink (through
  the ambient `IconTheme`). `ExpressiveSymbols` holds the Material Symbols Rounded the package bundles. A navigation
  destination draws the glyph of its `Icon` or `ExpressiveIcon`. The glyphs the parts draw of their own (back, close,
  the chevrons, check, search, the sort marks, info to error) are the theme's `glyphs`, by ui_core's `RawGlyph` role:
  `glyphs: ExpressiveGlyphs.symbols.merge(RawGlyphs.icons({RawGlyph.close: ExpressiveSymbols.cancel}))` swaps one everywhere, and
  `ExpressiveGlyph(RawGlyph.close)` draws the theme's own in a part you build.
- **Words.** Titles, labels and content take Widgets (`Text('Save')`), as Flutter's parts do: a `Text` keeps the
  part's label metrics, any other widget is drawn under the label style. Text stays a String where a part measures,
  searches or speaks it: a select option's `label` (type-ahead reads it; `labelWidget` draws the row), a menu bar
  entry's label and shortcut, a chart's ticks, series and bands, and the labels only a screen reader hears
  (`deleteLabel`, `dismissLabel` and the like).
- **One part, or one subtree.** A widget's `style` (`ExpressiveComponentThemeData`) overrides the component theme for
  that widget, and a `WidgetStateProperty` varies a colour or shape for focus, selection and other states; a
  destructive button on a page takes the error container (`ExpressiveFilledButton.styleFrom`), apart from the primary
  act. The order holds for every part: a widget's `style`, then its component theme (for a button, its kind's
  theme, `filledButtonTheme` and the rest, then `buttonTheme` for every common button), then the theme. Every
  visual part takes a `style`; a part theme or a style sets colours, the side, the shape, `borderRadius` or
  `corners`, padding, the minimum, maximum and fixed size, the alignment, the text style, the icon size and colour,
  the mouse cursor, the elevation or its own `shadows`, the touch target (`tapTargetSize`), its `motion`, and a
  `backgroundBuilder` or `foregroundBuilder` that draws under or over the content, as Flutter's `ButtonStyle`'s do.
  `context.expressiveTheme` reads the theme in scope.
- **Every slot a part draws.** Each part reads its `style`, then its theme slot, then Expressive's own, for every
  slot it draws: `fixedSize`, `minimumSize` and `maximumSize`; `shape`, `borderRadius` and `corners`; `side`,
  `elevation` and `shadows`; `padding`, `textStyle` and `iconSize`. A checkbox, a radio, a switch's track, a
  slider's handle, a field, a code cell, an avatar, page dots and a toggle group's segments take a size of their own; a `fixedSize`
  may draw one smaller than a finger, and its target stays 48 by 48. A circle (an avatar, a slider's handle, a
  switch's track) takes a style's `corners` as a capsule does, and a fill inside a frame (a switch's thumb, a
  group's cell) keeps to the frame's corners. A plain `side` keeps the error colour in error, at its own width; a
  side that names an error colour of its own draws it. In a disabled part a plain `side` draws faded as Expressive
  fades that part's own edge, at its own width. A slot a part can't draw (a scaffold's size, a divider's) is
  named in its `style` doc. For an app's own parts, `expressiveFaceBounds` turns a style's sizes into a face's
  constraints, `ExpressiveCastShadow` casts a style's elevation or shadows under any shape, and `expressiveStyleSide`
  and `expressiveStyleOutline` resolve a side and an outline colour as the parts do. Left alone, every part draws as
  on 2.0.
- **Your own tokens.** `extensions: RawThemeExtensions([BrandTokens(...)])` carries an app's own values on the theme,
  copied and lerped with it as Flutter's `ThemeData.extensions` are; `theme.extension<BrandTokens>()` reads one.
- **Your own part.** `ExpressivePressable` gives a widget Expressive's press: a surface on a spring-morphing shape with
  state layers, the ripple, focus, keyboard activation and the touch target. `ExpressiveSpringValue` and its kin move
  a value, a colour, a size or a shape on the theme's springs, as Material makes `InkWell` and `AnimatedTheme` public.
- **Copying a part.** Copy a component's source into your app and import
  `package:material_expressive_ui/material_expressive_parts.dart` for its drawing and animation helpers. The parts
  library follows semver with the main library, so a copied component keeps building across a version line. Material's
  token tables (the baked themes, the type metrics, the shape library), generated from Compose, stay inside the
  package as data: a copied component that reads one takes a copy of that table with it.
- **Text size in the app.** The host and every part read the ambient `MediaQuery` text scaler: a `MediaQuery` with
  `TextScaler.linear(x)` in `ExpressiveApp(builder:)` gives an in-app text size.

## Good to know

- **Imports.** `package:material_expressive_ui/material_expressive_ui.dart` holds every part and re-exports Flutter's
  widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so an app needs no other
  import: `ExpressiveApp` draws it, with no Material app around it. Glyphs come from
  `ExpressiveSymbols`, the Material Symbols (Rounded) the package bundles: a subset, the glyphs its parts and common
  app screens use.
- **The app.** `ExpressiveApp` (and `ExpressiveApp.router`) is a `WidgetsApp` with Expressive installed, as
  `CupertinoApp` is Cupertino's. It mounts an `ExpressiveHost` over its navigator (the theme for the brightness in
  force, a Material theme to match under the Flutter parts Expressive builds on, text editing and ink, and the layer
  snackbars show in: `showExpressiveSnackBar` throws without it), pushes every page on an `ExpressivePageRoute`
  (fade-forwards, and the slide with the edge swipe on iOS) and gives every part its words. An app that keeps its
  `MaterialApp` or `WidgetsApp` puts `ExpressiveHost` in its `builder:` and gives it Material's localizations. Call
  `await expressiveLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first
  frame is set in Roboto Flex.
- **The shell.** `ExpressiveAppShell` puts its destinations (`ExpressiveNavItem`s) in a navigation bar along a phone's
  foot, a rail from 600 wide and the expanded rail from 1200; pass the current one in `selectedIndex` and change it in
  `onDestinationSelected`. `ExpressiveAppShell.branches` keeps each destination's pages, each with its own navigator:
  a pushed page stands beside the rail while a phone's bar steps away, back pops it, choosing the destination again
  returns to its first page, and `Navigator.of(context).popUntil((route) => route.isFirst)` on a pushed page does the
  same from code. A destination's pages keep their state until the app forgets them, so clear a form there after a
  save. The arrow keys move between destinations. An `action` (a FAB) floats over a phone's pages and heads the rail;
  a modal bottom sheet covers the navigation bar, as Material's does.
- **Pages and rows.** An `ExpressiveListSection` of `ExpressiveListTile`s pushes each tile's page with Flutter's own
  route, and the pushed page's `ExpressiveAppBar` shows the back arrow by itself. `ExpressiveListTile.selectable` with
  `selected` marks the row whose book is open beside the list. A tile's `trailing` holds a tag, a control of its own
  reachable apart from the row, or a `Row` of both (give an icon button a `semanticLabel`).
- **Row actions.** `ExpressiveSwipeActions` and `ExpressiveSwipeToDismiss` hold a row's actions behind it; confirm a
  delete in a dialog. A pointer drags the row open as a finger swipes it, but nothing on screen says it slides, so on
  a desktop give the row a visible action for the same command too: a trailing menu or key (the example's open book
  also has Delete in its bar).
- **Forms.** Expressive's fields are not form fields, so a form needs no `Form`, no `validator` and no
  `autovalidateMode`, and a `Form`'s `reset()` passes them by: `ExpressiveTextField`, `ExpressiveSelect`,
  `ExpressiveDockedDatePicker`, `ExpressiveRadioGroup`, `ExpressiveSegmentedButton`, `ExpressiveSwitchRow` and
  `ExpressiveCheckboxRow` all keep their own value from the app's state. Check the answers on save, give each problem
  to its field's `errorText` in words (a picker, a radio group or a segmented button stands in an
  `ExpressiveFormField(labelText:, errorText:)`, which carries the label and the error for it), move the focus to the first, clear an error as it is put right (`onChanged`) if
  you like, and after a save clear the controllers and set the values back yourself. Stand the fields in a `Column`
  with `ExpressiveSpacing.s24` between them, in a column of a readable width (the example holds its pages to 640 from
  the start edge); every field takes the column's width, and rows of choices take `contentPadding: EdgeInsets.zero` to
  put their marks on its edges. On a desktop the footer of an `ExpressiveScaffold` stands at the column's start, as
  wide as its keys.
- **Dates.** An `ExpressiveDockedDatePicker` with a null `value` is an optional date; a chosen day prints as 3 Oct
  2026 (`format` for another). Its calendar opens in a popover below the field.
- **Dialogs and snackbars.** `showExpressiveDialog` returns what the dialog is popped with: each
  `ExpressiveDialogAction`'s `value`, or null when dismissed (Escape, the scrim, system back). A destructive action
  takes the `error` role (`isDestructiveAction`). `showExpressiveSnackBar` says what happened: 4 s, and with an action
  until the action or the close button is tapped, as Compose's and Flutter's do (10 s at least when the app asks for a
  short one).
- **Keyboard.** Every control is reachable with Tab and works with Enter or Space. Selects, comboboxes and menus take
  the arrow keys, Home and End, and Escape closes them and gives the focus back to what opened them. A radio group or
  a one-choice segmented button is one Tab stop. Give icon-only controls a `semanticLabel`, and a rating a name such
  as "Rate this trip".
- **Touch and text size.** Touch targets are at least 48 dp for a finger and a pointer, Compose's
  `minimumInteractiveComponentSize`. A `RawTapTargetScope` under the theme raises the floor for a page:
  `RawTapTargetScope(targets: RawTapTargets.of(context).copyWith(touch: const Size.square(56)), child: page)`.
  Chips and tags stand 8 dp apart along a line and 16 dp from line to line, their targets meeting between them. Text
  scales with the platform, and the parts Material caps (a date picker's month label at 2×) are capped the same way.
- **Languages and right to left.** The layout follows `Directionality`, so a right-to-left app mirrors its rows, menus
  and navigation. `ExpressiveApp` gives every part its words: ui_core's shared actions in 30 languages (a time
  picker's words among them), Expressive's component text (English for every locale until the app gives its own in
  `localizationsDelegates`) and the pickers' titles, modes and field labels in each of Material's languages. Give it
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`; no `flutter_localizations` is needed. Roboto Flex draws Latin, Greek and Cyrillic; other scripts fall back to the
  platform's fonts (on the web Flutter fetches them), and an app that ships its own faces names them in
  `ExpressiveTextTheme.fontFamilyFallback`, which every text style and the host's Material theme take.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. material_expressive_ui depends on
ui_core ^2.0.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the
one import; it builds on material_ui and cupertino_ui.

## Licence and notices

The package uses the BSD 3-Clause License. It is an independent implementation of Material 3 Expressive. Roboto Flex
and Jost use the SIL Open Font License 1.1. Material Symbols Rounded and the AndroidX graphics-shapes port use the
Apache License 2.0, and the material_new_shapes port the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
