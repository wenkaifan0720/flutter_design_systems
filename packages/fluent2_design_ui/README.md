# fluent2_design_ui

Fluent 2 for Flutter: an independent implementation of Microsoft's Fluent 2 design system, with an app shell, forms,
lists, menus, data grids, charts and dialogs on acrylic surfaces with Fluent's icons, by day and by night, in Fluent's
own colours or your brand's.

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
flutter pub add fluent2_design_ui
```

## A first app

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() => runApp(
  const Fluent2App(
    home: Fluent2Scaffold(
      topBar: Fluent2AppBar(title: Text('Books')),
      body: Fluent2ListItem(title: Text('Middlemarch')),
    ),
  ),
);
```

`Fluent2App` is the whole app: Fluent 2's theme by day and by night, its page motion, its thin scroll bar on a
desktop, its words and each language's reading direction, with no other import.

`example/lib/main.dart` grows this into Shelf, the app in the pictures.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, app shell, shell action, navigation bar, navigation rail, navigation drawer, scaffold, app bar, tab list, breadcrumb, pagination, section header, toolbar |
| Forms | button, icon button, toggle button, compound button, menu button, split button, link, floating action button, form, form field, form section, label, file upload, text field, text form field, text area, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | list item, list group, list section, swipe actions, description list, table, data grid, tree, timeline, card, avatar, avatar group, persona, icon tile, image, kbd, accordion, message bubble and more |
| Overlays | dialog, menu, popover, teaching popover, tooltip, tour |
| Feedback | label badge, badge, status glyph, tag, message bar, empty state, error state, loading state, skeleton, progress bar, spinner, step progress |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, segment bar, heatmap, gauge, stat |

## Colour

Fluent 2's own colours are the default: `Fluent2ThemeData.lapis(brightness)`, Fluent's blue (#0F6CBD) on its neutral
backgrounds, which `Fluent2App` and `Fluent2Host` use when you give no theme.

```dart
Fluent2App(
  light: Fluent2ThemeData.from(brand: const Color(0xFF038387)),
  dark: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
    brightness: Brightness.dark,
  ),
  home: const Fluent2Scaffold(
    topBar: Fluent2AppBar(title: Text('Books')),
    body: Fluent2ListItem(title: Text('Middlemarch')),
  ),
)
```

## Make it yours

Every value Fluent 2 draws is open.

- **Light and dark.** `Fluent2App(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it.
- **Density.** `Fluent2App(density:)` sets both appearances, at every window width.
- **Through the app.** `Fluent2App(customize: (theme) => theme.copyWith(...))` changes both themes, by day and by
  night, so a palette picker keeps your density, corners and typeface.
- **Brand.** `Fluent2ThemeData.from(brand:, brightness:)` builds Fluent's brand ramp from any colour, each alias on a
  fixed shade of it by day and by night.
- **Flavour.** `flavor: Fluent2Flavor.windows` (or `Fluent2App(flavor:)`) takes the desktop flavour.
- **Corners.** `shapeScheme` holds Fluent's radius tokens, `borderRadiusSmall` to `borderRadius2XLarge` (2, 4, 6, 8,
  12).
- **Strokes.** `strokes: Fluent2Strokes(thin:, thick:, thicker:, thickest:)`, Fluent's 1, 2, 3 and 4 unless given:
  every rim, divider, focus ring and selection bar reads them.
- **Shadows.** `shadows:` and `brandShadows:` take the six elevations: `Fluent2Shadows.of(ambient, key)` builds
  Fluent's from two colours of your own (a brand tint, a deeper key), and `Fluent2Shadows.flat` lays every part flat,
  strokes and backgrounds alone setting what floats.
- **Type.** `typeface:` (and `monoTypeface:` for figures and code) takes a typeface from your app's assets.
- **Motion.** `motion: Fluent2MotionTokens.none` stills every ease.
- **Words and glyphs as widgets.** Every label, title, message and glyph takes a widget.
- **Component themes and states.** Each part has its part theme in the theme's `components` (`copyWith(components:
  theme.components.copyWith(checkbox: Fluent2Style(...)))`), or takes a `Fluent2Style` as its `style:`.

## Good to know

- **Imports.** `package:fluent2_design_ui/fluent2_design_ui.dart` holds every part and re-exports Flutter's widgets
  and the ui_core types the parts take, so a page needs no other import.
  `package:fluent2_design_ui/fluent2_design_parts.dart` carries what a part is built from, for parts of your own.
- **Icons.** Fluent draws its own glyphs (`Fluent2Icons`, Fluent's regular and filled icon fonts).
- **The app and the host.** `Fluent2App` is a `WidgetsApp` with Fluent 2 installed, as `CupertinoApp` is Cupertino's,
  with a `.router` constructor for a go_router.
- **The shell.** `Fluent2AppShell` puts its destinations in a tab bar along the bottom of a phone, in a rail from 640
  wide and in the navigation pane (Fluent's sidebar) from 1024.
- **Pages and rows.** A page is a `Fluent2Scaffold`: its top bar, its body and a `footer` for its buttons.
- **Forms.** `Fluent2Form` is the form: `Fluent2Form.submit(context)` checks every `Fluent2TextFormField`, shows each
  error under its field and moves focus to the first, or saves each field and calls `onSubmitted`.
- **Dialogs and toasts.** `showFluent2Dialog<T>(context, builder:)` is the way to raise a `Fluent2Dialog(title:,
  message:, actions:)` over the whole app; it completes with what it pops, null when dismissed.
- **Keys, touch and motion.** Tab moves between controls, and the two-tone focus ring shows on light and dark
  backgrounds.
- **Languages.** `Fluent2App` brings ui_core's shared labels and Flutter's widget words in 30 languages; Fluent's own
  words are English in any locale (extend `Fluent2LocalizationsEn` for another).

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.10.1 and
lucide_icons_flutter.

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

It bundles Fluent2 Text, made from Selawik 1.01 with the boxes of its … and „ corrected, under the SIL Open Font License 1.1 and a subset of Fluent UI System Icons under the MIT License.
The full texts are in `LICENSE` and `THIRD_PARTY_NOTICES/`. Fluent and the names of Microsoft products are trademarks of
Microsoft Corporation; this package uses the name only to say which design system it implements.
