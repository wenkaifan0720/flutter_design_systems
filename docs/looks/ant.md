# Ant Design

A design system for Flutter based on Ant Design: white cards on pale grey, thin lines, small text and one blue. On a phone it follows Ant Design Mobile. It suits a tool that people work with all day, such as an admin panel or a back office.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Ant Group.

- Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui)
- Source: [packages/ant_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/ant_design_ui)
- A whole app in it, a team planner: [site/study/ant_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/ant_design_ui)

## Add the package

```sh
flutter pub add ant_design_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill ant-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

Its [README](https://pub.dev/packages/ant_design_ui) shows the first app.

## Build an app

`AntApp` takes the place of `MaterialApp`; for a router there is `AntApp.router`. To keep your `MaterialApp`, put an `AntHost` in its `builder:`.

`AntLayout` is the frame of an app. A wide window shows the `header` and the `sider`, a phone the `navBar` and the `tabBar`, so give it all of them:

```dart
AntLayout(
  sider: AntSider(child: menu),
  header: header,
  navBar: const AntNavBar(title: Text('Tasks')),
  tabBar: tabs,
  child: page,
)
```

`AntLayout.branches` makes the list at the side and the bar from one list of main pages. Each of them keeps the pages that were opened from it:

```dart
AntLayout.branches(
  items: const [
    AntTabBarItem(label: 'Tasks', icon: AntIcon(AntIcons.checkOutlined)),
    AntTabBarItem(label: 'Team', icon: AntIcon(AntIcons.teamOutlined)),
  ],
  selectedIndex: place,
  onChanged: (index) => setState(() => place = index),
  branches: [(context) => const TasksPage(), (context) => const TeamPage()],
)
```

Keep a page at most 1200 wide, and a form at most 760. To check fields, put Flutter's `Form` around an `AntForm`. Say what happened with `showAntMessage`, keep `AntAlert` for what must stay on the page, and ask with `showAntConfirm` before something that can't be undone.

## On a computer, a tablet and a phone

Ant Design has one library for the web and another for phones. This package has both, and a tablet gets the web's in its large size. Say once that each device gets its own:

```dart
AntApp(
  device: AntDevice.adaptive(context),
  home: const OrdersPage(),
)
```

- `AntDevice.desktop` has the web's components: controls 32 high, words of 14, menus and calendars at their button.
- `AntDevice.tablet` has the same components with controls 40 high, as a finger needs them, and words of 16 in fields and buttons.
- `AntDevice.mobile` has those of Ant Design Mobile: larger rows, wheels to choose from, and sheets.

The code is the same for all three:

```dart
AntSelect<String>(
  labelText: 'Paper size',
  options: const [
    AntSelectOption(value: 'A4', label: 'A4'),
    AntSelectOption(value: 'A5', label: 'A5'),
  ],
  value: paper,
  onChanged: choose,
)
```

A phone's browser is a phone, and a narrow window on a computer is still a computer's. Without `device` the width of the window decides: under 600 logical pixels the components are the phone's, above them the computer's. To keep one of the three everywhere, set it on the app or in the theme, `AntThemeData.light(device: AntDevice.desktop)`.

Above every preview on these pages are all three. Here is the example app [on a tablet](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ant&width=834) and [on a phone](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ant&width=390).

## Choose the colour

The main colour is blue at first. Take one of Ant Design's hues or a colour of your own. The lighter and darker steps are made from it, as in Ant Design. Set it in the `theme` and the `darkTheme` of `AntApp`:

```dart
AntThemeData.light(primary: AntHue.purple.color)

AntThemeData.light(primary: const Color(0xFF00857A))
```

## Show more on a page

For pages with many rows, choose the compact sizes. Controls become 28 high in place of 32, and text and spacing shrink with them.

```dart
AntThemeData.light(density: AntDensity.compact)
```

## Change the rest

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every card.
AntThemeData.light(
  cardStyle: AntStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
AntCard(
  style: AntStyle.from(
    backgroundColor: const Color(0xFFFAFAFA),
  ),
  title: const Text('Harbour film'),
)
```

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AntSurface` draws the box that an `AntFace` describes, with its focus ring, and fades to a new one by itself.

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
    final theme = AntTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        return AntSurface(
          face: AntFace(
            fill: off
                ? c.fillTertiary
                : chosen
                ? c.primary.bg
                : c.container,
            line: off
                ? c.border
                : states.contains(WidgetState.pressed)
                ? c.primary.active
                : chosen || states.contains(WidgetState.hovered)
                ? c.primary.base
                : c.border,
            radius: theme.corners.lg,
            focus: states.contains(WidgetState.focused),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.large.copyWith(
                color: off ? c.textQuaternary : c.text,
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
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A line around the control shows the focus.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(antLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/ant_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant/code/presets/ant_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ant/default.md)
- [Picture book](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ant/picture_book.md): Everything is drawn with one thick pen and has a hard shadow, on cream paper in light mode and as chalk in dark mode.

Picture book, as an example:

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

import 'presets/ant_presets.dart' as preset;

AntThemeData themeFor(
  Brightness brightness,
) => preset.pictureBook(brightness);

void main() => runApp(
  AntApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Picture book, based on [Ant Design’s Illustration theme](https://ant.design) (MIT)

- Picture book sets its words in Nunito: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant/code/assets/fonts/Nunito.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant/code/assets/fonts/Nunito-OFL.txt)).

## Palettes

Daybreak Blue, Geek Blue, Golden Purple, Magenta, Cyan, Volcano. Daybreak Blue is Ant Design’s own. The others come with the package too.

Geek Blue, as an example:

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  AntApp(
    theme: AntThemeData.light(
      primary: AntHue.geekblue.color,
    ),
    darkTheme: AntThemeData.dark(
      primary: AntHue.geekblue.color,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Ant Design, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/ant.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `filter-editor`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `data-grid`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Ant Design

- [AntActionBar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntActionBar-class.html): A bar at the bottom of a table or a list with actions for its selected rows.
- [AntForm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntForm-class.html): Fields below each other that share one size, one look and one place for their labels.
- [AntLayout](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLayout-class.html): The frame of an app: a side menu, a header, the page and a footer.
- [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html): The navigation of an app, at the side or at the top.
- [AntSender](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSender-class.html): A field to write a message, such as to an AI agent, with a button that sends it.
- [AntStyle](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntStyle-class.html): The style of a component, for its `style` or, for all of its kind, for the theme, such as `AntThemeData.buttonStyle`.
- [AntUploadPictures](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadPictures-class.html): Pictures as small squares, with a button to add another one.
