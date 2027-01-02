# Terminal

A design system for Flutter that looks like a program in a terminal: one typeface on a grid, frames drawn with lines and buttons in brackets. The selected row has its text and background colours swapped, and actions show their keyboard shortcut. It suits a tool for people who like the keyboard, such as logs, a build server or a database.

Themed: for apps with a creative or fun theme.

- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui)
- Source: [packages/terminal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/terminal_ui)
- A whole app in it, a team planner: [site/study/terminal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/terminal_ui)

## Add the package

```sh
flutter pub add terminal_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill terminal-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(
  const TermApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      TermScreen(
        title: const Text('Books'),
        body: const TermListTile(
          title: Text('Middlemarch'),
        ),
        actions: [
          TermButton.filled(
            label: const Text('Add a book'),
            onPressed: () => showTermToast(
              context,
              message: 'Added',
            ),
          ),
        ],
      );
}
```

## Build an app

`TermApp` takes the place of `MaterialApp`; for a router there is `TermApp.router`. To keep your `MaterialApp`, put a `TermHost` in its `builder:`.

`TermScaffold` is the frame of an app. It shows the main pages in a line at the bottom of a phone, in a rail from 600 logical pixels wide and in a frame at the side from 1100. With `TermScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `TermScreen`, whose body scrolls by itself. Put the main action in its `actions` as a `TermButton.filled` with a `shortcut`, or under the last field of a form.

Terminal's fields don't take part in a `Form`. Check the answers when the button is pressed, and give each field its error as `errorText`. `showTermConfirmDialog` asks a question that people answer with y or n.

## Change the colours

Set one accent colour for light and one for dark mode:

```dart
TermApp(
  theme: TermThemeData.light(
    accent: const Color(0xFF1F6B3A),
  ),
  darkTheme: TermThemeData.dark(
    accent: const Color(0xFF8BD6A4),
  ),
  home: const HomePage(),
)
```

## Change the drawing

`TermThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `brackets` | The brackets around buttons, checkboxes and chips: `square`, `round`, `angle` or `none`, such as `TermBracketSet(button: TermBrackets.angle)`. |
| `cursor` | The mark on the focused control: `TermCursor.block`, the default, `bar`, `underline` or `outline`. |
| `spinner` | What turns while something loads: `TermSpinnerFrames.braille`, `dots`, `line` or `pulse`. |
| `bars` | What meters and bar charts are drawn with: `TermBarGlyphs.blocks`, `shades`, `ascii`, `braille` or `dots`. |
| `crt` | The glow and lines of an old screen: `TermCrt.off`, the default, `subtle`, `phosphor` or `amber`. |
| `pagePattern` | Stripes across the page, as on printer paper. |

Everything is made of characters on a grid, so a size is a number of characters and a corner has no radius. Frames can have rounded corners: `box: TermBoxSet.rounded`. A component's `style` changes only that component. In the theme, a style changes all components of its kind.

To change more, copy a component's source into your app. What it is drawn with is in `package:terminal_ui/terminal_parts.dart`.

Icons are characters too, such as `✓` or `›`, so no icon package is needed.

## On a computer, a tablet and a phone

On a computer a row is one line high. On a phone and a tablet it is two lines high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
TermApp(
  device: TermDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `TermPane` draws the frame, with a double line for the keyboard focus. Nothing in Terminal moves between two states.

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
    final theme = context.termTheme;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return TermPane(
          focused: states.contains(WidgetState.focused),
          style: TermStyle(
            backgroundColor: WidgetStatePropertyAll(
              on
                  ? theme.accent
                  : states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)
                  ? theme.rule
                  : theme.background,
            ),
          ),
          child: Text(
            seat,
            style: theme.boldStyle.copyWith(
              color: off
                  ? theme.rule
                  : on
                  ? theme.onAccent
                  : theme.foreground,
            ),
          ),
        );
      },
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. `RawWidgetsLocalizations` comes with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultTermLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<TermLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The cursor shows the focus: a block over the control.
- Success, errors and warnings have a sign as well as a colour.
- The area that takes a tap is two lines high on a touch screen, which is 48, and one line with a mouse.

In a widget test that draws text, load the fonts first: `setUpAll(termLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/soft_shell.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/soft_shell.dart), [`presets/phosphor.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/phosphor.dart), [`presets/operator.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/operator.dart), [`presets/bbs.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/bbs.dart), [`presets/modern_tui.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/modern_tui.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/default.md)
- [Soft shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/soft_shell.md): Rounded frames, round brackets, a cursor like a bar and more space between lines.
- [Phosphor](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/phosphor.md): Like an old monitor: one glowing colour on black in dark mode, and printer paper with green stripes in light mode.
- [Operator](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/operator.md): For a lot of information on a page: double frames, small letters, little space between lines and an underline as the cursor.
- [BBS](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/bbs.md): Drawn with plain keyboard characters (ASCII): angle brackets, bars made of # and larger letters.
- [Modern TUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/modern_tui.md): Like today’s terminal apps: solid buttons without brackets, round switches and chips, and a cursor like a bar.

Soft shell, as an example:

```dart
import 'package:terminal_ui/terminal_ui.dart';

import 'presets/soft_shell.dart' as preset;

TermThemeData themeFor(
  Brightness brightness,
) => preset.softShell.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Standard, Harbour, Dusk, Mono, Phosphor, Amber. Standard is Terminal’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/palettes.dart), to copy into the app. Phosphor has palettes of its own instead, in the same file as the style.

Harbour, as an example:

```dart
import 'package:terminal_ui/terminal_ui.dart';

import 'palettes.dart' as palettes;

TermThemeData themeFor(
  Brightness brightness,
) => palettes.termPaletteTheme(
  palettes.harbor,
  brightness,
);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Terminal, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/terminal.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `reorderable-list`, `board`, `animated-rows`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Terminal

- [TermPane](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermPane-class.html): A frame around a part of a page, with a title in its line.
- [TermFramePainter](https://pub.dev/documentation/terminal_ui/latest/terminal_parts/TermFramePainter-class.html): Paints a frame with gaps for its texts.
