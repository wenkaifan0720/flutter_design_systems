# Comic

A design system for Flutter drawn as a printed comic: panels in black outlines, hand lettering, speech balloons and dots for shade. Buttons jump rather than glide, and what somebody says is in a balloon that points at them. It suits an app that tells a story or makes people smile, such as a game or a club.

Themed: for apps with a creative or fun theme.

- Package: [`comic_ui`](https://pub.dev/packages/comic_ui)
- Source: [packages/comic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/comic_ui)
- A whole app in it, a team planner: [site/study/comic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/comic_ui)

## Add the package

```sh
flutter pub add comic_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill comic-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:comic_ui/comic_ui.dart';

void main() => runApp(
  const ComicApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      ComicScaffold(
        topBar: const ComicAppBar(
          title: Text('Books'),
        ),
        body: const ComicListSection(
          children: [
            ComicListTile(
              title: Text('Middlemarch'),
            ),
          ],
        ),
        footer: ComicButton.filled(
          onPressed: () =>
              showComicSnackBar(
                context,
                'Added',
              ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`ComicApp` takes the place of `MaterialApp`; for a router there is `ComicApp.router`. To keep your `MaterialApp`, put a `ComicHost` in its `builder:`.

`ComicAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and as links at the top from 1024. With `ComicAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `ComicScaffold`. Its body scrolls by itself; give a form `maxWidth: 760`.

`ComicSwipeActions` hides a row's actions behind it, so give people with a mouse a button for them too.

`ComicTextField` and `ComicDateField` take part in a `RawForm`. For other controls, check the value when the form is sent and give the error as `errorText`.

## Change the colours

The colours are yellow, pink and blue on warm paper. `ComicThemeData.from` makes a theme from one colour of yours, with outlines, status and chart colours that go with it:

```dart
ComicApp(
  theme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the drawing

`ComicThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `pen` | What the lines are drawn with: a technical pen, a brush, a marker or a nib (`ComicPen`). |
| `screen` | The shade: `ComicDots`, `ComicLines`, `ComicCrosshatch`, `ComicStipple` or `ComicScreen.flat`. |
| `print` | Where the shadow falls, how deep it is and its colour. |
| `focusForm` | How the focus shows: the control pops up, or has a ring. |
| `shapeScheme` | How round the corners, how thick the lines and how deep the shadows are. |
| `typeface` | `ComicTypeface`, one for titles and one for text. |
| `density` | How tall controls are: `ComicDensity.standard`, `comfortable` or `compact`. |
| `device` | The sizes of a computer or of a phone and a tablet, `ComicDevice.desktop` or `mobile` (see below). |
| `motion` | The animations. `ComicMotion.none` turns them off. |
| `glyphs` | Your own icons. |

A component's `style` changes only that component. In the theme's `components`, a style changes all components of its kind. With one, a balloon can be round, oval, a cloud or jagged:

```dart
ComicStyle(
  shape: WidgetStatePropertyAll(
    ComicBalloonBorder(
      form: ComicBalloonForm.cloud,
    ),
  ),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:comic_ui/comic_parts.dart`.

## On a computer, a tablet and a phone

Controls are 48 high on every device. With `ComicDevice.adaptive(context)` a computer gets its own sizes, with controls and rows of a menu 40 high:

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => ComicApp(
    device: ComicDevice.adaptive(context),
    home: const HomePage(),
  );
}
```

`ComicDevice.desktop` and `ComicDevice.mobile` set one of the two everywhere. With `mobile` a mouse gets the larger sizes too, for a till or a screen on a wall. For a part of a page, set `device` in a theme around it. A `density` in the theme sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`ComicPressable` makes any widget a button, and shows hover, press and the keyboard focus as Comic's components do. `ComicPanel` draws the box. For what else moves, `ComicMotion.of(context)` has the durations and curves.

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
    final theme = ComicTheme.of(context), c = theme.colors;
    return ComicPressable(
      onPressed: onPressed,
      selected: chosen,
      child: ComicPanel(
        shrinkWrap: true,
        style: ComicStyle(
          backgroundColor: WidgetStatePropertyAll(chosen ? c.primary : c.card),
        ),
        child: Text(
          seat,
          style: theme.type.item.copyWith(
            color: onPressed == null
                ? c.textSecondary
                : chosen
                ? c.onPrimary
                : c.text,
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `ComicLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ComicLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The focused control pops up from the page.
- The lettering has Latin letters only. Other scripts take the typefaces of the device.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(comicLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/daily_strip.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/daily_strip.dart), [`presets/saturday_adventure.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/saturday_adventure.dart), [`presets/studio_press.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/studio_press.dart), [`presets/manga_screentone.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/manga_screentone.dart), [`presets/noir_pulp.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/noir_pulp.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/default.md)
- [Daily strip](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/daily_strip.md): Thin lines, shade drawn with lines, a small shadow, small corners and compact controls.
- [Saturday adventure](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/saturday_adventure.md): Thick marker lines, flat colours, a deep shadow straight down, jagged balloons and hand-lettered titles.
- [Studio press](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/studio_press.md): Shade in fine dots, light lines, balloons like clouds, and a main button whose colour is printed slightly beside its outline.
- [Manga screentone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/manga_screentone.md): Like manga: black on white, fine dots, brush lines, square panels and oval balloons.
- [Noir pulp](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/noir_pulp.md): Like an old crime comic: crossed lines for shade, heavy brush lines and deep shadows, on aged paper.

Daily strip, as an example:

```dart
import 'package:comic_ui/comic_ui.dart';

import 'presets/daily_strip.dart' as preset;

ComicThemeData themeFor(
  Brightness brightness,
) => preset.dailyStrip.theme(brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Offset, Reprint, Newsstand, Pulp, Sunday, Cosmic. Offset is Comic’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/palettes.dart), to copy into the app.

Reprint, as an example:

```dart
import 'package:comic_ui/comic_ui.dart';

import 'palettes.dart' as palettes;

ComicThemeData themeFor(
  Brightness brightness,
) => palettes.printRunTheme(
  'reprint',
  brightness,
);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Comic, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/comic.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Comic

- [ComicStamp](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicStamp-class.html): One or two words in a box that is slightly turned, for a status such as "Paid" or "Sold out".
- [ComicChapterPanel](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicChapterPanel-class.html): A panel for a chapter, such as a day of a trip: a picture with a caption, a title, and rows below it.
