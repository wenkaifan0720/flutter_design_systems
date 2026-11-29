# frosted_ui

Frosted is a design system for Flutter made of frosted glass: translucent panes rimmed with light over a pale canvas
washed with colour, one ink button for each page's main action, across a full kit of navigation, forms, lists,
overlays, money parts and charts, in six palettes by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/desktop_light.webp" width="72.7%" alt="Frosted on a 1024 × 768 desktop by day: the book list in a glass panel beside the open book's form, over a pale canvas washed with colour.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/phone_light.webp" width="25.2%" alt="Frosted on a 375 × 812 phone by day: the book list with status tags in a glass panel, above the floating glass tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Frosted on a 1024 × 768 desktop by night: the same list and form as dark glass rimmed with light, designed rather than inverted.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/phone_dark.webp" width="25.2%" alt="Frosted on a 375 × 812 phone by night: the book list and the glass tab bar on the dark canvas.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=frosted) · [API
reference](https://pub.dev/documentation/frosted_ui/latest/)

## Install

```sh
flutter pub add frosted_ui material_ui
```

## A first app

```dart
import 'package:frosted_ui/frosted_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => FrostedHost(child: child!),
    home: const FrostedScaffold(
      topBar: FrostedAppBar(title: 'Books'),
      body: FrostedListTile(title: 'Stoner', meta: 'John Williams'),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
sets every part on its page, in each palette, by day and by night, with Harbor, a fuller banking app, and a Customize
panel (palette, your own accent, density, backdrop, direction, text size).

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `FrostedHost`, `FrostedAppShell`, `FrostedWordmark`, `FrostedScaffold`, `FrostedPage`, `FrostedAppBar`, `FrostedTabBar`, `FrostedNavigationBar`, `FrostedNavigationRail`, `FrostedNavigationDrawer`, `FrostedBreadcrumb`, `FrostedPagination`, `FrostedStepProgress`, `FrostedPageDots`, `FrostedMenuBar`, `FrostedCommand` |
| Forms | `FrostedButton` (`.glass`, `.destructive`), `FrostedIconButton`, `FrostedButtonRow`, `FrostedButtonGroup`, `FrostedSplitButton`, `FrostedToggleGroup`, `FrostedLink`, `FrostedKbd`, `FrostedFormField`, `FrostedTextField`, `FrostedTextFormField`, `FrostedTextArea`, `FrostedPasswordField`, `FrostedSearchField`, `FrostedNumberField`, `FrostedAmountField`, `FrostedInputGroup`, `FrostedInputOtp`, `FrostedSelect`, `FrostedCombobox`, `FrostedMultiSelect`, `FrostedRadioGroup`, `FrostedCheckbox`, `FrostedSwitch`, `FrostedSegmentedButton`, `FrostedChip`, `FrostedFilterChipGroup`, `FrostedSlider`, `FrostedRangeSlider`, `FrostedRating`, `FrostedColorPicker`, `FrostedFileUpload`, `FrostedDateField`, `FrostedCalendar`, `FrostedDatePicker`, `FrostedDateRangePicker`, `FrostedTimePicker` |
| Lists and data | `FrostedRowGroup`, `FrostedListSection`, `FrostedListTile`, `FrostedSettingsGroup`, `FrostedFormSection`, `FrostedSwitchRow`, `FrostedCheckRow`, `FrostedValueRow`, `FrostedFormRow`, `FrostedPickerRow`, `FrostedDescriptionList`, `FrostedKeyValue`, `FrostedSwipeActions`, `FrostedReorderableListView`, `FrostedTreeView`, `FrostedTable`, `FrostedDataTable`, `FrostedDisclosure`, `FrostedCarouselView`, `FrostedCard`, `FrostedAvatar`, `FrostedAvatarGroup`, `FrostedMonogram`, `FrostedMedia`, `FrostedAmount`, `FrostedMoney`, `FrostedTransactionRow`, `FrostedCreditCard` |
| Overlays | `FrostedDialog`, `showFrostedDialog`, `showFrostedBottomSheet`, `FrostedActionSheet`, `showFrostedMenu`, `FrostedContextMenu`, `FrostedPopover`, `FrostedHoverCard`, `FrostedTooltip` |
| Feedback | `FrostedToast`, `FrostedTag`, `FrostedBadge`, `FrostedBanner`, `FrostedEmptyState`, `FrostedErrorState`, `FrostedLoadingState`, `FrostedSkeleton`, `FrostedLinearProgressIndicator`, `FrostedCircularProgressIndicator`, `FrostedMeter`, `FrostedTimeline` |
| Charts | `FrostedLineChart`, `FrostedAreaChart`, `FrostedBarChart`, `FrostedPieChart`, `FrostedSparkline` |

## Palettes

`FrostedThemeData.palettes` holds six, each designed by day and by night:

- **Opal** (`opal`, the default): an ink button under pastel washes of colour.
- **Quartz** (`quartz`): a violet on cool greys.
- **Garnet** (`garnet`): a crimson on white.
- **Glacier** (`glacier`): a sea teal on blue-grey.
- **Jade** (`jade`): a deep green, on navy by night.
- **Copper** (`copper`): a burnt orange on warm stone.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, the main button's
colour and the canvas, which a picker draws beside each name (`FrostedRadio(suffix:)`, as the example's settings do).
Hand the chosen palette to `FrostedHost(palette:)`; `FrostedThemeData.preset(id, brightness)` builds a stored id's
theme again, and an id it doesn't know gives Opal. `FrostedThemeData.opal()` to `.copper()` build each by name. A
spectrum of pastel hues (`FrostedThemeData.hues`) names an app's categories, and the danger, warning and success
colours stay apart from every palette's main colour.

## Make it yours

- **Light and dark.** `FrostedHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A change of palette or brightness eases across.
- **Your own colours.** `FrostedThemeData.from(accent:, brightness:)` builds the whole palette from one colour,
  moving what it derives until words read 4.5:1 on every ground they stand on. `FrostedHost(theme:, darkTheme:)`
  takes such themes: a light theme given is the light theme whatever `palette` says, a dark theme left out is the
  light theme's night, and `palette` still eases a change between palette themes. The shadows and the glass tints
  come with the palette and `copyWith` doesn't take them, so glass never turns to paint; `opaqueMaterials: true` is
  the solid form, for high contrast.
- **Density.** `FrostedDensity.standard`, `.comfortable` (one step tighter, as Flutter's `VisualDensity` names it)
  and `.compact` (two steps). `FrostedHost(density:)` stands over both themes, so a stored palette and a density go
  together; left null it is `FrostedDensity.adaptivePlatformDensity`: compact on macOS, Windows and Linux, standard on
  touch. Each step takes 4 off the height of a button, a chip, a segment and a toggle, and off list, settings, form and
  menu rows; a field keeps its line's height, and no target goes under 40.
- **Corners.** `FrostedThemeData.shapeScheme` holds the corner steps, and `FrostedThemeData.shapeLimits` keeps each
  to a band that still reads as glass: a field from 8 to 16, a card from 12 to 24, a sheet from 16 to 28.
  `FrostedStyle(corners:)` names a step per corner (`RawCorners` by start and end, so they turn right to left); a part
  of several pieces (a segmented button, a menu) takes them on its outer corners, and a style's `shape` wins over
  them. `theme.corner(step, own)` moves a corner of your own part as Frosted's move. The ink button (`FrostedButton`)
  keeps its pill: corners or a shape that square its ends fail a debug assert. A switch's bead, a slider's thumb, a
  radio and a calendar's day stay round.
- **Typeface.** `FrostedTypeface.app(display:, text:)` sets a brand's own faces, or faces for a script the bundled
  ones lack.
- **One part, or one subtree.** A value comes from the part's `style:`, then its component theme
  (`FrostedThemeData.components`), then Frosted's own. `FrostedStyle` has the slots of Material's `ButtonStyle`
  (`fill`, `foreground`, `edge`, `overlay`, `side`, `shape`, `padding`, `minimumSize`, `textStyle`,
  `iconSize`), each a `WidgetStateProperty` resolved per state; a `shape` takes any `OutlinedBorder`, and glass, edge
  and focus are cut to it. `FrostedTheme(data:)` themes one subtree, `AnimatedFrostedTheme` eases between two, and
  `FrostedTheme.of(context)` reads the theme in scope. `FrostedCorners`, `FrostedSpacing`, `FrostedStrokes` and
  `FrostedMotion` are the constants for parts of your own.
- **What stays.** The canvas's washes of light, the rim of light along each pane's top, the hues, the ink button's
  pill, a press read as the face dimming, the 40 px target floor and the motion.
- **Pages.** `FrostedTheme` hands Frosted's page motion to an app on material_ui: a pushed page clears in as it
  settles 24 px toward the end, on every platform, and on iOS a drag from the leading edge still goes back. On
  Flutter's own `MaterialApp` (`package:flutter/material.dart`), give its theme
  `PageTransitionsTheme(builders: frostedPageTransitions)`. A `FrostedPage` moves so wherever it is pushed.

## Good to know

- **Imports.** `package:frosted_ui/frosted_ui.dart` holds every part and re-exports Flutter's widgets and ui_core (the
  `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), so a page needs no other import.
  `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than `package:flutter/material.dart`.
  On a Flutter 3.50 template material_ui is already there, and `flutter pub add frosted_ui` is enough. `FrostedGlyphs`
  are the icons Frosted draws, everyday ones among them (`book`, `settings`, `heart`, `star`, `edit`); for others
  add lucide_icons_flutter, the set they come from, import `package:lucide_icons_flutter/lucide_icons.dart` and name
  `LucideIcons.bookmark`.
- **The host.** `FrostedHost`, in the app's `builder`, is the one mount: it picks the light or dark theme, holds the
  toasts, eases a change of palette or brightness and caps the text scale at 200%. A `CupertinoApp` (from
  cupertino_ui) or a bare `WidgetsApp` takes the same `builder:`. Call `await frostedLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in the bundled faces.
  `FrostedHost.navigatorOf(context)` reaches the navigator over the whole app.
- **The shell.** `FrostedAppShell` puts its destinations in a floating glass tab bar at a phone's foot and in a
  sidebar from 1024 wide; pass the current one in `selectedIndex` and change it in `onDestinationSelected`. Each
  destination keeps its own stack of pages: a pushed page keeps the sidebar beside it while the tab bar steps away
  (`hideBarOnPush`), back pops it, and choosing the current destination again pops to its first page. `header` is the
  sidebar's top, often a `FrostedWordmark('Shelf', logo:)` (the app's name as written, beside its logo); `footer` is
  its foot; `navigatorKeys` lets the app push onto a destination from outside; `backBehavior` is ui_core's
  `RawBranchBackBehavior`. Toasts keep clear of the tab bar.
- **Pages and rows.** A `FrostedScaffold` is a top bar, a body and a `footer` for the page's buttons; `maxWidth`
  holds all three to one column. Where the page doesn't own the window's foot (over the tab bar, or at desktop width)
  the footer floats on a slab of the tab bar's glass. `FrostedAppBar(backLabel:)` names where back goes. Related rows
  stand in one glass panel (`FrostedRowGroup(hairlines: true)`); inputs sit in wells, recessed glass; menus, dialogs
  and sheets are raised slabs. Which row: a `FrostedListTile` is a record (title, `meta`, a trailing tag or amount),
  heard as one button with its own `action` a stop of its own, and `selected: true` marks the row open beside the
  list; a `FrostedSwitchRow` flips on a press anywhere and is heard as one switch named by the row; a
  `FrostedCheckRow` is one checkbox; a `FrostedValueRow` opens a page, its current value at the end; a
  `FrostedFormRow` is a labelled row of a form; a `FrostedPickerRow` opens a picker; a `FrostedKeyValue` is a fact in
  a `FrostedDescriptionList`. A row's name is its words and its status tag; a monogram that repeats its title stays out.
- **Row actions.** `FrostedSwipeActions` holds a row's actions (`FrostedSwipeAction`, `FrostedSwipeTone.destructive`
  for a delete) behind it; confirm a delete in a dialog. A pointer drags the row open as a finger swipes it, but
  nothing on screen says it slides, so on a desktop give the row a visible action for the same command too: a trailing
  menu or key.
- **Forms.** `FrostedTextFormField` is a Flutter `FormField`: in a `Form`, `validate()` shows its error under it,
  and `save()` and `reset()` reach it. `FrostedDateField`, `FrostedSelect`, `FrostedSwitch`, `FrostedSwitchRow`,
  `FrostedCheckbox`, `FrostedRadioGroup`, `FrostedSegmentedButton` and `FrostedSlider` keep their own value, as
  Material's controls do: they take `value`, `onChanged` and `errorText` from the app's state, the form passes them
  by, and the app puts them back itself, as the example's Cancel does. `FrostedFormField` is a frame, not a
  `FormField`: a label, help and an error around another control, which a screen reader then hears once, by that
  label. After a failed save, set the form's `autovalidateMode` to `AutovalidateMode.onUserInteraction` so each
  error clears as its field is put right. With a controller, a field's first value is the controller's text when it
  was last built, so `reset()` brings the typed words back: to clear a form after a save, reset it, then clear the
  controllers.
- **Dates and amounts.** `FrostedDateField` shows its day as "Nov 9, 2026" and opens Frosted's calendar;
  `FrostedFormat.date(day, year: true)` writes the same. `FrostedFormat` writes US English dates and dollars: for
  another currency or language, hand the parts that take words your own.
- **Dialogs and toasts.** `FrostedDialog.show` raises a dialog over the whole app and completes with true when
  confirmed, false when declined and null when dismissed; a dialog of your own through `showFrostedDialog` pops its
  route with the answer. `FrostedToast.show(context, message, actionLabel:, onAction:)` offers an undo.
- **Labels.** A control's `label` is drawn (a button's words, a row's title, a field's `labelText`); a control that
  draws no words (an icon button, a switch alone, a slider) is named by its `semanticLabel`. A button takes an
  `IconData` for its optional `icon`.
- **Keyboard and focus.** Every control takes a `focusNode` and `autofocus`; Tab moves on, Enter and Space act, the
  arrow keys move a slider and a rating, and a radio group or a one-at-a-time toggle group is one Tab stop whose
  arrows choose. While the keyboard holds a part its frost clears and its rim lights white, and by day it lifts a
  little; a pointer clears it a little. Focus is a quiet cue on pale glass (about 1.1:1 by day), clear on dark glass
  and the ink button (5:1 to 18:1 along the rim).
- **Contrast.** Words hold 4.5:1 on their glass (3:1 when large), by day and by night, focused or not. A chosen part's
  check, dot or tick stands 9.7:1 or more. An unchosen part at rest and an empty opening (an empty check, an unchosen
  radio, an off switch) stand 1.2:1 to 1.37:1 by day, under WCAG 1.4.11's 3:1: each shows by its lit rim and inner
  shade, and by its label.
- **Glass on the web.** Three parts blur what is behind them, each in its own clip: the navigation bar, the frost
  under the top bar and the pearl credit card. Tiles, sheets and menus are translucent without a blur, so a long page
  costs no blur, and the canvas's washes are painted once and cached.
- **Text size and motion.** Pages lay out up to 200% text and controls grow taller rather than cut their words. Every
  change of state eases from where it is, and Reduce Motion makes each a cut; dialogs and sheets ride ui_core's
  springs, with no overshoot.
- **Touch.** Targets are 40 px or more (ui_core's floor, WCAG 2.2's minimum); chips in a group reach into the room
  between them.
- **Languages and right to left.** Under a right-to-left `Directionality` every part mirrors; figures, times, card
  numbers, keycaps, the wordmark and charts' time axes stay left to right. Give the app `localizationsDelegates:
  [RawWidgetsLocalizations.delegate, FrostedLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`: ui_core's words in 30 languages, Frosted's own (Send,
  Swap, Pending, Frozen) in English, and Material's from material_ui, so no `flutter_localizations` is needed. To
  translate Frosted's words, extend `FrostedLocalizationsEn` and register a delegate for your locale, as the gallery's
  Arabic one does. The bundled faces carry Latin; Arabic, Hebrew, Chinese, Japanese, Hindi and Thai fall back to the
  platform's fonts.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. frosted_ui depends on ui_core
^0.9.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Bricolage Grotesque and DM Sans use the SIL Open Font License 1.1. Lucide
icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
