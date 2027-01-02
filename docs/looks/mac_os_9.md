# Mac OS 9

A design system for Flutter in the style of Mac OS 8 and 9: warm grey windows, rounded buttons and letters made of pixels. Every line is a whole number of device pixels, so it is sharp on every screen. The light colour is yours: it lies on what is chosen, on sliders and on progress bars. It suits a tool with windows, lists and menus, and an app or a game set in those years.

Themed: for apps with a creative or fun theme.

Not made by Apple and not connected with it. Mac OS is a trademark of Apple.

- Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui)
- Source: [packages/mac_os_9_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/mac_os_9_ui)
- A whole app in it, a team planner: [site/study/mac_os_9_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/mac_os_9_ui)

## Add the package

```sh
flutter pub add mac_os_9_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill mac-os-9-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

Its [README](https://pub.dev/packages/mac_os_9_ui) shows the first app.

## Build an app

`MacOs9App` takes the place of `MaterialApp`; for a router there is `MacOs9App.router`. To keep your `MaterialApp`, put a `MacOs9Host` in its `builder:`.

Each page is a `MacOs9Scaffold`. `MacOs9Scaffold.branches` is the frame of an app: it shows the main pages in tabs at the bottom of a phone, in a column of icons from 600 logical pixels wide and with their names from 1000. Each main page has a `Navigator` of its own, so the pages opened from it stay open.

Put fields that belong together in a `MacOs9GroupBox`, and a form in `MacOs9Defaults`: Return then presses the button with `isDefault`, which has a ring round it, and Escape the one with `isCancel`.

## Windows and menus

A `MacOs9Window` moves, collapses to its title and changes its size. Your app keeps its place, so it can have as many as it likes:

```dart
Positioned.fromRect(
  rect: place,
  child: MacOs9Window(
    title: const Text('Notes'),
    info: const Text('12 items'),
    onClose: close,
    place: place,
    onPlaceChanged: (now) => setState(() => place = now),
    child: const NoteList(),
  ),
)
```

Only an outline follows the mouse, and `onPlaceChanged` comes when it is let go. Give the windows behind `isActive: false`: all in them looks switched off, and the first press only brings them to the front.

A `MacOs9MenuBar` goes across the top of a wide window. Its menus open as the mouse is pressed; the chosen command blinks before it runs.

## On a computer, a tablet and a phone

On a computer the controls are small: a button is 20 pixels high and a row of a list 18. On a phone and a tablet the letters are larger, each size drawn for itself, and every control has at least 40 pixels to press. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
MacOs9App(
  device: MacOs9Device.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

All lines are whole device pixels, so they are sharp on every screen. Give a width of your own in the same pixels with `MacOs9Grid.of(context).size(120)`, so that words still fit in it where a pixel is a little larger.

## Change the colours

Everything is made of sixteen greys and one accent, a light violet. For another accent make a theme for light and one for dark mode:

```dart
MacOs9App(
  theme: MacOs9ThemeData(
    colors: MacOs9Colors.light(
      accent: MacOs9Accent.from(const Color(0xFF66CCCC)),
    ),
  ),
  darkTheme: MacOs9ThemeData(
    colors: MacOs9Colors.dark(
      accent: MacOs9Accent.from(const Color(0xFF66CCCC)),
    ),
  ),
  home: const HomePage(),
)
```

`MacOs9Accent.from` makes the lighter and darker steps. Choose a light colour: words on it are black.

## Change the rest

`MacOs9ThemeData.pixelSize` makes every pixel larger, and the letters with it. `textTheme` takes your own typefaces.

A component's `style` changes only that component. In the theme, a style changes all components of its kind, such as `buttonStyle`, `windowStyle` or `menuStyle`.

## Make a component of your own

`MacOs9Paint` draws in whole pixels behind its child, and `RawButton` makes any widget a button for a mouse, a finger, the keyboard and a screen reader.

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
    final theme = MacOs9Theme.of(context), c = theme.colors;
    return Semantics(
      selected: chosen,
      child: RawButton(
        onPressed: onPressed,
        builder: (context, states, child) {
          final dark = chosen || states.contains(WidgetState.pressed);
          return MacOs9Paint(
            painter: (canvas) => canvas
              ..rect(
                0,
                0,
                canvas.width,
                canvas.height,
                dark ? c.accent.deep : c.face,
              )
              ..outline(0, 0, canvas.width, canvas.height, c.text),
            child: Padding(
              padding: EdgeInsets.all(MacOs9Grid.of(context).size(8)),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(
                  color: onPressed == null
                      ? c.disabledText
                      : dark
                      ? c.onPressed
                      : c.text,
                ),
                child: child!,
              ),
            ),
          );
        },
        child: Text(seat),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- The pixel typefaces have the Latin letters of Europe's languages. Other scripts come in the device's own typeface.
- Give every control without text a `semanticLabel`.
- A ring in the accent colour shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(macOs9LoadFonts)`.

## Palettes

Violet, Teal, Sage, Apricot, Rose, Slate. Violet is Mac OS 9’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9/code/palettes.dart), to copy into the app.

Teal, as an example:

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(
  MacOs9App(
    theme: MacOs9ThemeData(
      colors: MacOs9Colors.light(
        accent: MacOs9Accent.from(
          const Color(0xFF66CCCC),
        ),
      ),
    ),
    darkTheme: MacOs9ThemeData(
      colors: MacOs9Colors.dark(
        accent: MacOs9Accent.from(
          const Color(0xFF66CCCC),
        ),
      ),
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Mac OS 9, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/mac_os_9.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `money-field`, `phone-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `filter-editor`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `wizard`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `data-grid`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `schedule`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Mac OS 9

- [MacOs9Window](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Window-class.html): A window with a title bar, filling the space it gets.
- [MacOs9GroupBox](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9GroupBox-class.html): A line round controls that belong together, with a `label` in it.
- [MacOs9BevelButton](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9BevelButton-class.html): A button with a small edge for a picture or a short word, as in a row of tools.
- [MacOs9HelpButton](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9HelpButton-class.html): A small button with a question mark, which opens the help for a dialog.
- [MacOs9Defaults](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Defaults-class.html): The keys of a dialog: Return presses the default button among those in `child`, and Escape or ⌘. the one that cancels.
