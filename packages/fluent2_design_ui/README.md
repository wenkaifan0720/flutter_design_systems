# fluent2_design_ui

Fluent 2 for Flutter: an independent implementation of Microsoft's Fluent 2 design system, with an app shell, forms,
lists, menus, data grids, charts and dialogs on acrylic surfaces with Fluent's icons, in six palettes by day and by
night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/desktop_light.webp" width="72.7%" alt="Fluent 2 on a 1024 × 768 desktop by day: the book list with status badges beside the open book's form, with its switch, notes, Cancel and Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/phone_light.webp" width="25.2%" alt="Fluent 2 on a 375 × 812 phone by day: the book list with status badges and chevrons above the tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Fluent 2 on a 1024 × 768 desktop by night: the same list and form in Fluent's dark theme.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/phone_dark.webp" width="25.2%" alt="Fluent 2 on a 375 × 812 phone by night: the book list and the tab bar in Fluent's dark theme.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2) · [API
reference](https://pub.dev/documentation/fluent2_design_ui/latest/)

## Install

```sh
flutter pub add fluent2_design_ui material_ui
```

## A first app

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => Fluent2Host(child: child!),
    home: const Fluent2Scaffold(
      topBar: Fluent2AppBar(title: 'Books'),
      body: Fluent2ListItem(title: 'Middlemarch', subtitle: 'George Eliot'),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) sets every
component on its page, in each palette, by day and by night, beside a sample file-sharing app.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `Fluent2Host`, `Fluent2AppShell`, `Fluent2ShellAction`, `Fluent2NavigationBar`, `Fluent2NavigationRail`, `Fluent2NavigationDrawer`, `Fluent2Scaffold`, `Fluent2AppBar`, `Fluent2TabList`, `Fluent2Breadcrumb`, `Fluent2Pagination`, `Fluent2SectionHeader`, `Fluent2Toolbar` |
| Forms | `Fluent2Button`, `Fluent2IconButton`, `Fluent2ToggleButton`, `Fluent2CompoundButton`, `Fluent2MenuButton`, `Fluent2SplitButton`, `Fluent2Link`, `Fluent2FloatingActionButton`, `Fluent2Form`, `Fluent2FormField`, `Fluent2FormSection`, `Fluent2Label`, `Fluent2FileUpload`, `Fluent2TextField`, `Fluent2TextFormField`, `Fluent2TextArea`, `Fluent2PasswordField`, `Fluent2SearchBox`, `Fluent2InputGroup`, `Fluent2SpinButton`, `Fluent2Composer`, `Fluent2Select`, `Fluent2Combobox`, `Fluent2MultiSelect`, `Fluent2RadioGroup`, `Fluent2Checkbox`, `Fluent2Switch`, `Fluent2SegmentedButton`, `Fluent2TagGroup`, `Fluent2Slider`, `Fluent2RangeSlider`, `Fluent2Rating`, `Fluent2ColorPicker`, `Fluent2DatePicker`, `Fluent2DateRangePicker`, `Fluent2TimePicker`, `Fluent2Calendar`, `Fluent2WeekStrip` |
| Lists and data | `Fluent2ListItem`, `Fluent2ListGroup`, `Fluent2ListSection`, `Fluent2SwipeActions`, `Fluent2DescriptionList`, `Fluent2Table`, `Fluent2DataGrid`, `Fluent2Tree`, `Fluent2Timeline`, `Fluent2Card`, `Fluent2Avatar`, `Fluent2AvatarGroup`, `Fluent2Persona`, `Fluent2IconTile`, `Fluent2Image`, `Fluent2Kbd`, `Fluent2Stat` |
| Overlays | `Fluent2Dialog`, `showFluent2Dialog`, `showFluent2Sheet`, `showFluent2BottomSheet`, `showFluent2ActionSheet`, `Fluent2Menu`, `showFluent2Menu`, `Fluent2Popover`, `Fluent2TeachingPopover`, `Fluent2Tooltip` |
| Feedback | `showFluent2Toast`, `Fluent2LabelBadge`, `Fluent2Badge`, `Fluent2StatusGlyph`, `Fluent2Tag`, `Fluent2MessageBar`, `Fluent2EmptyState`, `Fluent2ErrorState`, `Fluent2LoadingState`, `Fluent2Skeleton`, `Fluent2ProgressBar`, `Fluent2Spinner`, `Fluent2StepProgress` |
| Charts | `Fluent2LineChart`, `Fluent2AreaChart`, `Fluent2BarChart`, `Fluent2PieChart`, `Fluent2Sparkline`, `Fluent2SegmentBar` |

## Palettes

`Fluent2ThemeData.palettes` holds six, each by day and by night:

- **Lapis** (`lapis`, the default): Fluent's own blue, #0F6CBD.
- **Iris** (`iris`): Fluent's indigo, #5B5FC7.
- **Juniper** (`juniper`): a teal, from Fluent's theme designer.
- **Pumpkin** (`pumpkin`): an orange, from the theme designer.
- **Berry** (`berry`): a magenta, from the theme designer.
- **Flint** (`flint`): a grey, from the theme designer.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, the brand colour and
the background, to draw it by. A picker is a `Fluent2RadioGroup<RawNamedPalette>` of
`Fluent2Radio(palette, palette.label, secondary: …)`, the swatches as small discs in a `colors.neutralStroke1` ring
beside each name, as the example's settings do. Hand the chosen palette to `Fluent2Host(palette:)`.
`Fluent2ThemeData.preset(id, brightness)` builds a stored id's theme again and throws an `ArgumentError` for an id
that isn't one of the six, so check a stored id against `palettes` first.

## Make it yours

- **Light and dark.** `Fluent2Host(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. The host eases every change of palette or appearance.
- **Your own colours.** `Fluent2ThemeData.from(brand: color, brightness: Brightness.light)` builds a theme around your
  brand colour; `Fluent2Host(light:, dark:)` takes such themes in place of a palette.
- **Density.** `Fluent2Host(density:)` sets both appearances, at every window width. Left null, each theme keeps its
  own, and a palette's is `Fluent2Density.standard` on every platform: Fluent's sizes are its desktop sizes, and touch
  grows the tap targets, not the controls (`Fluent2Density.adaptivePlatformDensity` is there for an app that wants a
  desktop more compact still). The presets use Flutter's `VisualDensity` names: `comfortable` is one step tighter than
  `standard` and `compact` two, while a positive step, `Fluent2Density(horizontal: 1, vertical: 1)`, is roomier (4
  more on a control's height, 2 on each side's padding).
- **Through the host.** `Fluent2Host(customize: (theme) => theme.copyWith(...))` changes the palette's themes by day
  and by night, so a palette picker keeps your density, corners and typeface; any `copyWith` change belongs there.
  `copyWith` takes a typeface from your app's assets, and `solidAcrylic: true` replaces acrylic's blur with an opaque
  surface.
- **Corners.** `Fluent2ThemeData.shapeScheme` holds Fluent's radius tokens, `borderRadiusSmall` to
  `borderRadius2XLarge` (2, 4, 6, 8, 12): a check box and a tag 2; buttons, fields, cards and menus 4; dialogs, toasts
  and flyouts 8. `Fluent2ThemeData.shapeLimits` holds each to a band where it still reads as Fluent (a control from 2
  to 8; the web and Windows 11 both round a control 4 and what floats over the page 8), round only; pills and discs
  stay round, strokes and elevations stay Fluent's. `defaultShapeScheme.corners.scaled(2)` in `customize:` gives
  rounder controls, easing across; a part of your own reads `Fluent2Theme.of(context).radiusMedium`.
- **One part's corners.** `Fluent2Style(corners:)` takes a `RawCorners` step per corner (start and end as the part
  reads): a card's top a step rounder over a square foot, a capsule button with `RawCorners.all(RawCorner.full)`. Keep
  the shape the same side to side; each corner is held to its band. A part made of pieces (a split button, an
  interaction tag, a segmented button) takes the corners on its outside, and the focus ring, press and clip follow. A
  style's `shape` wins over its `corners`.
- **Component themes and states.** Override a component theme on the theme
  (`copyWith(checkboxTheme: Fluent2Style(...))`) or pass a `Fluent2Style` to one widget; its properties are
  `WidgetStateProperty`s, so a value can differ under hover, focus, selection and press.
- **One subtree.** `Fluent2Theme(data:)` themes a subtree and `AnimatedFluent2Theme` eases between two;
  `context.fluent2Theme` reads the theme in scope.
- **Pages.** Give the app's `ThemeData` `PageTransitionsTheme(builders: fluent2PageTransitions)` for Fluent's push and
  pop.

## Good to know

- **Imports.** `package:fluent2_design_ui/fluent2_design_ui.dart` holds every part, `Fluent2Host` and `Fluent2Icons`
  included, and re-exports Flutter's widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*`
  parts), so a page needs no other import. `package:material_ui/material_ui.dart` brings `MaterialApp`; import it
  rather than `package:flutter/material.dart`, which Flutter deprecates after 3.47.
- **The host.** `Fluent2Host`, in the app's `builder`, is the one mount: it builds the palette's light and dark
  themes, follows the platform's appearance unless you pin one, eases a change of palette or appearance, holds the
  toasts, sets Fluent's tap targets and caps the text scale at 200% (`Fluent2Host.maxTextScale`). A `CupertinoApp`
  (from cupertino_ui) or a bare `WidgetsApp` takes the same `builder:`. Call `await fluent2LoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is drawn in the bundled Selawik
  typeface and Fluent's icons.
- **Windows 11.** `Fluent2Flavor.windows` draws WinUI 3's Fluent, as Windows 11's own apps show it, in place of the
  web's (Fluent UI React's): set it on the host, `Fluent2Host(flavor: Fluent2Flavor.windows)`, or on a theme,
  `Fluent2ThemeData.preset(id, brightness, flavor: Fluent2Flavor.windows)` or `theme.copyWith(flavor:
  Fluent2Flavor.windows)`. `Fluent2Flavor.adaptivePlatformFlavor` is the Windows flavour on Windows and the web's
  elsewhere. Choose the web flavour (the default) for an app that should look the same on every platform or sit beside
  Microsoft 365 on the web, the Windows one for a desktop app that sits beside Windows 11's own, and the adaptive one
  for one app that does both. The Windows flavour sets Mica's fallback colour as the ground, WinUI's translucent
  cards, Segoe UI Variable (Selawik where it is missing), controls 32 tall and WinUI's own switch, check box, radio
  button, slider, navigation pill, text box, accent button, InfoBar, TeachingTip and dialog buttons; a theme's own
  settings still apply on top. For Mica itself, let a window plugin (`flutter_acrylic`, for one) set the window's
  backdrop and clear the ground with `theme.copyWith(background: const Color(0x00000000))` in the host's `customize:`;
  the package takes no window plugin itself.
- **The shell.** `Fluent2AppShell` puts its destinations in a tab bar along the bottom of a phone, in a rail from 640
  wide and in the navigation pane (Fluent's sidebar) from 1024. With `Fluent2AppShell.branches` each destination (a
  `Fluent2NavItem(icon, label)`) keeps its own stack of pages: a page pushed in a destination keeps the rail or the
  pane beside it while a phone's tab bar steps away, and back pops it. A
  `Fluent2ShellAction(icon:, label:, onPressed:)` is the app's main action: a floating button over a phone's first
  page, a button at the top of the rail, a labelled button in the pane. Toasts keep clear of the tab bar.
- **Pages and rows.** A page is a `Fluent2Scaffold`: its top bar, its body and a `footer` for its buttons. A row
  (`Fluent2ListItem` in a `Fluent2ListGroup`, `chevron: true`) pushes its record's page in the same destination, and
  the pushed page's `Fluent2AppBar(backLabel:)` names where back goes. A row's status is a `Fluent2LabelBadge`
  (`appearance: Fluent2BadgeAppearance.tint`), read as part of the row's name. `selected: true` marks the row whose
  item is open beside the list. A record's details are a `Fluent2DescriptionList` of
  `Fluent2DescriptionItem(label, value, icon:)`.
- **Row actions.** `Fluent2SwipeActions` holds a row's actions (`Fluent2SwipeAction`) behind it; confirm a delete in a
  dialog. A pointer drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop
  give the row a visible action for the same command too: a trailing menu or key.
- **Forms.** `Fluent2Form` is the form. `Fluent2Form.submit(context)`, called from a context under the form (a
  `Builder` round the footer's button), checks every `Fluent2TextFormField`, shows each error under its field and
  moves focus to the first, or saves each field and calls `onSubmit`. A field checks itself when the form submits and,
  after a failed submit, as it is edited; `autovalidateMode: AutovalidateMode.onUserInteraction` makes it check from
  its first edit. `required: true` marks a field. A `Fluent2FormSection` is the form's column, at most 560 wide, its
  fields 16 apart, a select, a combobox and a date field as wide as a text field. Wrap a control that brings no label
  of its own in a `Fluent2FormField(labelText:)`. `Fluent2Form.reset(context)` puts every `Fluent2TextFormField` back
  to its first value. `Fluent2Select`, `Fluent2Combobox`, `Fluent2DatePicker`, `Fluent2Switch`, `Fluent2Checkbox`,
  `Fluent2RadioGroup`, `Fluent2SegmentedButton`, `Fluent2Slider` and `Fluent2SpinButton` are not form fields: they
  take `value` and `onChanged`, submit and reset pass them by, and the app puts their values back from its own state,
  as the example's Cancel does. With a controller, a text field's first value is the controller's text when the field
  was last built, so to clear a form after a save, reset it and then clear the controllers.
- **Where the buttons go.** On a pushed page or a sheet a form's buttons go in the footer. A destination's first page
  under a phone's tab bar has no footer (the bar stands on that edge), so a form that is a destination's first page
  ends its column with its buttons, or opens from a `Fluent2ShellAction` so it is pushed.
- **Dates.** A date field with no value shows its hint; with a day it shows a medium date with its year, "Nov 9,
  2026", as `Fluent2Format.date(day, year: true)` writes it. The standalone `Fluent2Format` helpers use US English. A
  field in error draws Fluent's danger stroke and its message under it, read as the field's hint.
- **Dialogs and toasts.** `showFluent2Dialog<T>(context, builder:)` raises a
  `Fluent2Dialog(title:, message:, actions:)` over the whole app and completes with what it pops, null when dismissed;
  a destructive button is a `Fluent2Button(danger: true)`.
  `showFluent2Toast(context, message, actionLabel:, onAction:)` offers an undo.
- **Labels and icons.** A control's `label` is drawn (a button's words, a switch's or checkbox's title, a radio
  group's heading, a field's `labelText`); one that draws no words of its own (an icon button, a slider, a segmented
  button, a chart) is named by its `semanticLabel`, as in
  `Fluent2IconButton(Fluent2Icons.add, semanticLabel: 'Add a book', onPressed: add)`. A control inside a
  `Fluent2FormField` is heard once, by the field's label. `dart fix --apply` moves code written for 0.7 to these
  names. `Fluent2Icons` holds a subset of Fluent UI System Icons, regular and filled.
- **Keys, touch and motion.** Tab moves between controls, and the two-tone focus ring shows on light and dark
  backgrounds. The arrows move through tabs, menus, lists and grids; Enter activates the focused action; Escape
  dismisses menus, dialogs and sheets and returns focus to the opener. A row's trailing control is a stop of its own.
  The minimum hit area is ui_core's tap floor, 40 by 40 for touch and 24 by 24 for a pointer, and controls honour the
  platform's reduced-motion setting.
- **Text size and scripts.** Controls follow the reading direction; badges, tags and glyphs grow with the text, up to
  the host's 200%. The gallery opens any page right to left or at 200% text from its link
  (`/#/<page>?dir=rtl&text=200`). Selawik supplies Latin glyphs; other scripts use the platform's fallback fonts, or
  the families you name in `Fluent2ThemeData.fontFamilyFallback`.
- **Languages.** English is the default. Register three delegates: `RawWidgetsLocalizations.delegate` for the shared
  labels (Cancel, Search, the calendars' month and day names, the time pickers' words) in 30 languages,
  `Fluent2Localizations.delegate` for Fluent's own (English in any locale; extend `Fluent2LocalizationsEn` for another
  language) and `...GlobalMaterialLocalizations.delegates` for Material's, Cupertino's and the widgets' words, with
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`. On material_ui an app needs no `flutter_localizations`
  dependency: material_ui exports `GlobalMaterialLocalizations` and depends on Flutter's localizations itself.
- **The host library.** `package:fluent2_design_ui/fluent2_design_host.dart` is for a tool that shows Fluent 2's
  screens inside a frame of its own (a preview, a design tool); an app doesn't need it. It follows semver with the
  main library.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. fluent2_design_ui depends on
ui_core ^0.9.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the
one import.

## Licence and notices

The package is BSD-3-Clause. It is drawn from Fluent's tokens and component styles under the MIT License:

> @fluentui/tokens, @fluentui/react-components. Copyright (c) Microsoft Corporation. All rights reserved. MIT License.
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
> documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
> rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
> permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright
> notice and this permission notice shall be included in all copies or substantial portions of the Software. THE
> SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
> WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
> COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
> OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Its Windows flavour is drawn from WinUI's theme resources under the MIT License:

> microsoft-ui-xaml. Copyright (c) Microsoft Corporation. All rights reserved. MIT License.
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
> documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
> rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
> permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright
> notice and this permission notice shall be included in all copies or substantial portions of the Software. THE
> SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
> WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
> COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
> OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

It bundles Selawik under the SIL Open Font License 1.1 and a subset of Fluent UI System Icons under the MIT License.
The full texts are in `LICENSE` and `THIRD_PARTY_NOTICES/`. Fluent and the names of Microsoft products are trademarks of
Microsoft Corporation; this package uses the name only to say which design system it implements.
