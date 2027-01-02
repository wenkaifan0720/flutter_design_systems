# Civic

A design system for Flutter in the style of public services: one thing on a page, large text, a yellow focus and errors in full words. The main button says what happens next. It suits a service that everybody has to be able to use, such as a permit, a booking or a health app.

Distinctive: for apps that want to stand out.

- Package: [`civic_ui`](https://pub.dev/packages/civic_ui)
- Source: [packages/civic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/civic_ui)
- A whole app in it, a team planner: [site/study/civic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/civic_ui)

## Add the package

```sh
flutter pub add civic_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill civic-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:civic_ui/civic_ui.dart';

void main() => runApp(
  const CivicApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      CivicScaffold(
        body: CivicPageBody(
          title: const Text('Books'),
          action: CivicButton(
            onPressed: () =>
                CivicToast.show(
                  context,
                  'Added',
                ),
            child: const Text('Add a book'),
          ),
          children: const [
            CivicListGroup(
              children: [
                CivicListRow(
                  title: Text(
                    'Middlemarch',
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
```

## Build an app

`CivicApp` takes the place of `MaterialApp`; for a router there is `CivicApp.router`. To keep your `MaterialApp`, put a `CivicHost` in its `builder:`.

For an app with several main pages, `CivicAppShell` shows them in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a navigation at the side from 1024. With `CivicAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open. For a page without a question, such as a list, use a `CivicScreen`.

Civic's fields don't take part in a `Form`. Check the answers when the button is pressed, and give each field its error as `errorText`.

## A service, page by page

A service is a row of pages: a start page with `CivicButton.start`, one page for each question, one to check the answers and one that says it is done.

Such a page is a `CivicScaffold` with a `CivicPageBody`. It scrolls when it is long:

```dart
CivicScaffold(
  topBar: CivicTopBar(
    title: const Text('Parking permit'),
    leading: CivicTopBar.autoLeading(context),
  ),
  body: CivicPageBody(
    caption: const Text('Question 2 of 5'),
    title: const Text('Your address'),
    action: CivicButton(
      onPressed: next,
      child: const Text('Continue'),
    ),
    children: [
      CivicTextField(
        labelText: 'Street',
        controller: street,
        errorText: error,
      ),
    ],
  ),
)
```

`autoLeading` is a back button where there is a page to go back to. If a form has errors, list them at the top with a `CivicErrorSummary` as the `errorSummary`.

## Change the colours

The buttons, links and marks are blue. `action` changes them; `danger`, `success` and `focus` change the colours for an error, for success and for the focus:

```dart
CivicApp(
  theme: CivicThemeData.from(
    action: const Color(0xFF00586A),
    brightness: Brightness.light,
  ),
  darkTheme: CivicThemeData.from(
    action: const Color(0xFF66C8DA),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`CivicThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `edge` | The solid edge under a button: how deep it is, its colour and whether a press sinks onto it. `CivicEdge.flat` has none. |
| `fieldSide` | The border of a field, a select and a date. |
| `noticeRule` | How thick the line beside a hint, a warning or an error is. |
| `underline` | The line under a link, and when it shows. |
| `tabForm`, `tagForm` | Tabs with a line or a box, tags tinted or solid. |
| `shapeScheme` | How round the corners are. Fields and checkboxes stay square unless the scheme's `small` corner is over 4. |
| `density` | How tall controls and rows are. |
| `glyphs` | Your own icons. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
CivicButton(
  style: CivicButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:civic_ui/civic_parts.dart`.

## On a computer, a tablet and a phone

There is no setting for the device: controls are 48 high everywhere, since a public service is used by everybody on whatever they have, and a large control is easier to hit with a mouse too. Text is a little larger from a width of 600 on.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CivicSurface` draws the surface of a button with its edge, pressed down, or yellow with the keyboard focus. For what else moves, `theme.motion` has Civic's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = CivicTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        return CivicSurface(
          fill: off
              ? theme.disabledFill
              : chosen
              ? theme.action
              : theme.secondaryFill,
          edgeColor: chosen ? theme.actionEdge : theme.secondaryEdge,
          edgeHeight: off ? 0 : CivicMetrics.bar,
          pressed: states.contains(WidgetState.pressed),
          focused: focused,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + CivicMetrics.bar,
            ),
            child: Text(
              seat,
              style: theme.text.headingS.copyWith(
                color: off
                    ? theme.textDisabled
                    : focused
                    ? theme.onFocus
                    : chosen
                    ? theme.onAction
                    : theme.onSecondary,
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `CivicLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<CivicLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The focused control is marked in yellow with a dark line, in light and dark mode.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(civicLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/quayside.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/quayside.dart), [`presets/archive.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/archive.dart), [`presets/wayfinding.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/wayfinding.dart), [`presets/portal.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/portal.dart), [`presets/kiosk.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/kiosk.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/default.md)
- [Quayside](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/quayside.md): Sea green and soft: round fields and buttons, rounded checkboxes and lighter headings.
- [Archive](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/archive.md): Like an archive: serif headings, square corners, large checkboxes, and thin lines around cards and under links.
- [Wayfinding](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/wayfinding.md): Like the signs in an airport: black text on yellow, square black and yellow buttons, and the letters of road signs.
- [Portal](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/portal.md): For people who come back often: compact controls, small checkboxes, thin lines around cards and a light header.
- [Kiosk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/kiosk.md): For a touch screen in a public place: large text, very large controls and checkboxes, and thick borders around fields.

Quayside, as an example:

```dart
import 'package:civic_ui/civic_ui.dart';

import 'presets/quayside.dart' as preset;

CivicThemeData themeFor(
  Brightness brightness,
) => preset.quayside.theme(brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Wayfinding sets its words in Overpass: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/assets/fonts/Overpass.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/assets/fonts/Overpass-OFL.txt)).

## Palettes

Civic, Harbour, Indigo, Heather, Plum, Slate. Civic is Civic’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/palettes.dart), to copy into the app.

Harbour, as an example:

```dart
import 'package:civic_ui/civic_ui.dart';

import 'palettes.dart' as palettes;

CivicThemeData themeFor(
  Brightness brightness,
) => palettes.civicPreset(
  'harbour',
  brightness,
);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Civic, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/civic.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Civic

- [CivicConfirmationPanel](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicConfirmationPanel-class.html): A large message at the end of a form that says it was sent, with something to keep, such as a number.
- [CivicWell](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicWell-class.html): The box of a field around `child`, with its border and its focus, for a field of your own.
