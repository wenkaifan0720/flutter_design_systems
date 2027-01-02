# Adobe Spectrum

A design system for Flutter based on Adobe's Spectrum 2: a grey frame round white panels, black headings and rounded buttons. Only the main button and what people make have colour. It suits an app in which people create or manage things, such as an editor or a library of pictures.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Adobe.

- Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui)
- Source: [packages/spectrum_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/spectrum_ui)
- A whole app in it, a team planner: [site/study/spectrum_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/spectrum_ui)

## Add the package

```sh
flutter pub add spectrum_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill spectrum-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  const SpectrumApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const SpectrumAppBar(
            title: Text('Books'),
          ),
          const SpectrumListTile(
            title: Text('Middlemarch'),
          ),
          SpectrumButton(
            variant: SpectrumButtonVariant
                .accent,
            onPressed: () =>
                showSpectrumToast(
                  context,
                  const Text('Added'),
                ),
            child: const Text('Add a book'),
          ),
        ],
      );
}
```

## Build an app

`SpectrumApp` takes the place of `MaterialApp`; for a router there is `SpectrumApp.router`. To keep your `MaterialApp`, put a `SpectrumHost` in its `builder:`.

`SpectrumScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a column of icons from 600 logical pixels wide and with their names from 1000. With `SpectrumScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Put a page's content in a `SpectrumSliverPage`. It is at most 1200 wide; give a form or a page of settings `maxWidth: 760`. A `SpectrumForm` lays out fields below each other; to check them, put Flutter's `Form` around it.

## Choose the button

A `SpectrumButton` has round ends and decides something, such as Save or Publish. Give the main one on a page `SpectrumButtonVariant.accent`. A `SpectrumActionButton` is square and is a tool, such as Bold or Filter.

Checkboxes, switches and sliders are black when they are on, so that they don't compete with the work. With `emphasized: true` the ones that matter most take the accent colour.

## Change the colours

The accent is blue. Take one of the eighteen hues, or a colour of your own, for the `theme` and the `darkTheme` of `SpectrumApp`:

```dart
SpectrumThemeData.light(accent: SpectrumHue.indigo)

SpectrumThemeData.light(accentColor: const Color(0xFF7A3FF2))
```

## Two sizes

Spectrum has one design for every device, in two sizes: `SpectrumDevice.desktop` for a mouse, and `SpectrumDevice.mobile`, a quarter larger, for a phone and a tablet. The app takes the one for its device. To say it yourself, or to set one size everywhere, give the app a `device`:

```dart
SpectrumApp(
  device: SpectrumDevice.adaptive(context),
  home: const HomePage(),
)
```

Above every preview on these pages are a desktop, a tablet and a phone.

Many components also have a `size` from `SpectrumSize.xs` to `SpectrumSize.xl`. Use small ones in a panel and large ones where a page has little else.

## Change the rest

`corners` and `typeface` change the whole app, and a component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every card.
SpectrumThemeData.light(
  corners: const SpectrumCorners.all(4),
  cardStyle: SpectrumStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
SpectrumCard(
  style: SpectrumStyle.from(
    backgroundColor: const Color(0xFFF3F3F3),
  ),
  title: const Text('Harbour film'),
)
```

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `SpectrumSurface` draws the box that a `SpectrumFace` describes, with its focus ring, and fades to a new one by itself.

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
    final theme = SpectrumTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final over = states.contains(WidgetState.hovered);
        return SpectrumSurface(
          face: SpectrumFace(
            fill: off
                ? c.disabledFill
                : over
                ? c.gray[200]
                : c.gray[100],
            line: chosen && !off ? c.heading : null,
            lineWidth: 2,
            radius: theme.corners.card,
            focus: states.contains(WidgetState.focused),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.m.copyWith(
                color: off ? c.disabled : c.heading,
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Work with an agent

`SpectrumPromptField` is where people write to an agent. Its soft colours move while the agent works, and disappear while somebody types.

```dart
SpectrumPromptField(
  hintText: 'Ask about the film',
  sendLabel: 'Send',
  onSubmitted: ask,
  isGenerating: working,
  stopLabel: 'Stop',
  onStop: stop,
)
```

`SpectrumPixelLoader` shows what an agent is doing with small pictures made of squares.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. `RawWidgetsLocalizations` comes with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give a button that only has an icon a `semanticLabel`.
- A blue ring shows the focus.

In a widget test that draws text, load the fonts first: `setUpAll(spectrumLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/spectrum_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum/code/presets/spectrum_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/spectrum/default.md)
- [Editing suite](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/spectrum/editing_suite.md): For an app that edits pictures: grey square panels with gaps between them, sunken lists and a dark background on the selected tool.

Editing suite, as an example:

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

import 'presets/spectrum_presets.dart'
    as preset;

SpectrumThemeData themeFor(
  Brightness brightness,
) => preset.editingSuite(brightness);

void main() => runApp(
  SpectrumApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Editing suite, based on [the first Spectrum](https://github.com/adobe/spectrum-css) (Apache-2.0)

## Palettes

Blue, Indigo, Purple, Magenta, Seafoam, Brown. Blue is Adobe Spectrum’s own. The others come with the package too.

Indigo, as an example:

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    theme: SpectrumThemeData.light(
      accent: SpectrumHue.indigo,
    ),
    darkTheme: SpectrumThemeData.dark(
      accent: SpectrumHue.indigo,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Adobe Spectrum, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/spectrum.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `filter-editor`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `data-grid`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Adobe Spectrum

- [SpectrumActionBar](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumActionBar-class.html): A bar at the bottom of a table or a list with actions for its selected rows.
- [SpectrumContextualHelp](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumContextualHelp-class.html): A small button beside something that opens an explanation of it.
- [SpectrumIllustratedMessage](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumIllustratedMessage-class.html): A picture, a title and a text for an empty page, such as a search without results or something that couldn't be loaded.
- [SpectrumPixelLoader](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumPixelLoader-class.html): A small moving picture of squares that shows that something is running, such as an answer that is being written.
- [SpectrumPromptField](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumPromptField-class.html): A text field for a message to an AI, with a button to send it.
- [SpectrumSelectBoxes](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSelectBoxes-class.html): Large boxes with a picture and a label, to select one option or several.
- [SpectrumSliverPage](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSliverPage-class.html): The content of a page below a `SpectrumSliverAppBar`.
- [SpectrumStatusLight](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumStatusLight-class.html): A coloured dot with a text, for a status.
- [SpectrumStyle](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumStyle-class.html): The style of a component, for its `style` or, for all of its kind, for the theme, such as `SpectrumThemeData.buttonStyle`.
