# Fluent

A design system for Flutter based on Microsoft's Fluent 2: white cards on soft grey, small quiet controls and one blue. The main button is blue, and people are shown by their faces. It suits an app for work with others, such as mail, a calendar, tasks or files.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Microsoft.

- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui)
- Source: [packages/fluent2_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/fluent2_design_ui)
- A whole app in it, a team planner: [site/study/fluent2_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/fluent2_design_ui)

## Add the package

```sh
flutter pub add fluent2_design_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill fluent2-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() => runApp(
  const Fluent2App(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => Fluent2Scaffold(
    topBar: const Fluent2AppBar(
      title: Text('Books'),
    ),
    body: const Fluent2ListItem(
      title: Text('Middlemarch'),
    ),
    footer: Fluent2Button(
      appearance:
          Fluent2ButtonAppearance.primary,
      onPressed: () => showFluent2Toast(
        context,
        'Added',
      ),
      child: const Text('Add a book'),
    ),
  );
}
```

## Build an app

`Fluent2App` takes the place of `MaterialApp`; for a router there is `Fluent2App.router`. To keep your `MaterialApp`, put a `Fluent2Host` in its `builder:`.

`Fluent2AppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 640 logical pixels wide and in a pane at the side from 1024. With `Fluent2AppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `Fluent2Scaffold`: a top bar, the content, at most 1120 wide, and a `footer` for its buttons. Its body scrolls by itself.

In a `Fluent2Form`, `Fluent2Form.submit(context)` checks every `Fluent2TextFormField`, shows each error under its field and moves the focus to the first.

## Change the colours

`brand` takes the place of Fluent's blue, in all the shades that Fluent uses:

```dart
Fluent2App(
  light: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
  ),
  dark: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Web, Windows or phone

Fluent looks different on the web, in Windows and on phones. The components have the web's look. With
`Fluent2Device.adaptive` they get the phone's on phones and tablets, that of Windows in an app on Windows, and the web's
elsewhere, also in a browser on a computer:

```dart
Fluent2App(
  device: Fluent2Device.adaptive(context),
  home: const HomePage(),
)
```

`Fluent2Device.web`, `windows` or `mobile` sets one of them for every device. Above every preview on these pages are all
three, and Stint, our example app, shows them in full: [on the web](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2),
[on Windows](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&adjust=device-windows) and [on a phone](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&width=390).

On a phone the text is larger and in the phone's own font, and a text field is a line under its text. The sizes are those
of Microsoft's Fluent UI Apple on iOS and of its Fluent UI Android on Android. In Microsoft's pictures of Android the
floating button is a square with round corners and the large button is rounder; its code draws them as here.

If your app uses `fluent_ui` today, [Coming from fluent_ui](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/coming-from-fluent-ui.md) says which of its components is which
here.

### A title bar

An app that draws its own title bar has [`Fluent2TitleBar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md) for it. Flutter can't
move or close a window, so take a plugin such as [`window_manager`](https://pub.dev/packages/window_manager) for that:

```dart
Fluent2App(
  device: Fluent2Device.windows,
  builder: (context, pages) => Overlay.wrap(
    child: Column(
      children: [
        Fluent2TitleBar(
          title: const Text('Northwind Mail'),
          onMove: windowManager.startDragging,
          onMinimize: windowManager.minimize,
          onClose: windowManager.close,
        ),
        Expanded(child: pages!),
      ],
    ),
  ),
  home: const HomePage(),
)
```

### Documents in tabs

[`Fluent2TabView`](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md) shows the documents that are open as tabs, in the sizes and colours
of Windows 11. Microsoft has such tabs only there: on the web and on a phone they have the same shape in Fluent's own
colours. Without a `child` they go into the title bar, as in Notepad:

```dart
Fluent2TitleBar(
  tabs: Fluent2TabView<String>(
    tabs: [for (final file in files) Fluent2TabViewItem(file.id, file.name)],
    selected: shown,
    onChanged: show,
    onClose: close,
    onAdd: create,
  ),
  onMove: windowManager.startDragging,
  onClose: windowManager.close,
)
```

Put a `RawDragArea` round two of them and give both an `onAccept`, and a tab can be dragged from one to the other.

### Menus

[`Fluent2MenuBar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/fluent2.md) has the sizes and colours of Windows 11. Microsoft has a menu bar only
there: on the web it is drawn like its buttons without a background, and its menus like the other menus. Give a menu an
`accessKey`, and Alt with that letter opens it in an app on Windows. The letters are shown while you hold Alt, as in
Windows, and then those of the menu that is open.

### Trees

[`Fluent2Tree`](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/fluent2.md) has the rows of Windows 11: a line at the start of the
selected one, and check boxes before the arrows. On the web they stand after them. Microsoft's tree has no sign for a
folder that loads on Windows, so that is Fluent's spinner there too.

## Change the rest

`customize` changes the light and the dark theme at once:

```dart
Fluent2App(
  customize: (theme) => theme.copyWith(
    motion: Fluent2MotionTokens.none,
  ),
  home: const HomePage(),
)
```

| Value | What it changes |
| --- | --- |
| `shapeScheme` | How round the corners are. |
| `strokes` | How thick lines, borders and the focus ring are. |
| `shadows`, `brandShadows` | The shadows. `Fluent2Shadows.flat` has none. |
| `typeface`, `monoTypeface` | Your own typefaces. |
| `motion` | The animations. `Fluent2MotionTokens.none` turns them off. |
| `components` | A style for every component of one kind. |

`density` on `Fluent2App` makes controls lower, and a component's own `style` changes that one.

To change more, copy a component's source into your app. What it is drawn with is in `package:fluent2_design_ui/fluent2_design_parts.dart`.

## Make a component of your own

`Fluent2Pressable` makes any widget a button with Fluent's focus ring, and gives your builder its states: `states.press.pick` chooses the colour for them. The theme has the colours and corners of the box. For what else moves, `theme.motion` has the durations and curves.

A seat to choose:

```dart
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.chosen,
    this.onPressed,
  });

  final String seat;
  final bool chosen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Fluent2Theme.of(context), c = theme.colors;
    final on = chosen && onPressed != null;
    return Fluent2Pressable(
      onPressed: onPressed,
      selected: chosen,
      builder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          color: states.press.pick(
            c.neutralBackground1,
            c.neutralBackground1Hover,
            c.neutralBackground1Pressed,
          ),
          border: Border.all(
            color: on ? c.compoundBrandStroke : c.neutralStroke1,
            width: on ? 2 : 1,
            strokeAlign: BorderSide.strokeAlignCenter,
          ),
          borderRadius: BorderRadius.circular(theme.radiusMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.body1Strong.copyWith(
              color: states.enabled
                  ? c.neutralForeground1
                  : c.neutralForegroundDisabled,
            ),
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `Fluent2LocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<Fluent2Localizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A double ring shows the focus, on light and dark backgrounds.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(fluent2LoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/fluent2_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/code/presets/fluent2_presets.dart), [`presets/high_contrast.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/code/presets/high_contrast.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/default.md)
- [Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/desktop.md): Like a Windows app: the Windows typeface, a deeper blue, smaller corners and compact controls.
- [Brand portal](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/portal.md): For a company’s customers, in green: very round corners, tall controls and filled icons.
- [Data desk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/desk.md): For work with tables all day: indigo, compact controls, small corners, a flat page and no animation.
- [Editorial](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/editorial.md): For long texts: larger letters, more space, smooth corners and a deep red.
- [Square](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/square.md): Square corners, thicker lines, plum as the accent and filled icons.
- [High contrast](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/high_contrast.md): For people with low vision: white lines and text on black, bright blue for what is selected, yellow links and no shadows.

Desktop, as an example:

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'presets/fluent2_presets.dart'
    as preset;

Fluent2ThemeData themeFor(
  Brightness brightness,
) => preset.desktopTheme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- High contrast, based on [Fluent’s high-contrast theme](https://github.com/microsoft/fluentui) (MIT)

## Palettes

Lapis, Iris, Juniper, Pumpkin, Berry, Flint. Lapis is Fluent’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/code/palettes.dart), to copy into the app. High contrast keeps to its own colours.

Iris, as an example:

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'palettes.dart' as palettes;

Fluent2ThemeData themeFor(
  Brightness brightness,
) => palettes.fluent2Palettes
    .firstWhere((p) => p.id == 'iris')
    .theme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Fluent, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/fluent2.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `filter-editor`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `data-grid`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Fluent

- [Fluent2Plate](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Plate-class.html): A surface with a colour, a border, rounded corners and shadows, as cards, menus and dialogs have.
- [Fluent2WinSurface](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_parts/Fluent2WinSurface-class.html): The background of a menu or another floating part in the Windows version.
