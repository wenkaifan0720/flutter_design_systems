# Ant Design

An independent Flutter version of the open-source Ant Design: its parts for the computer and for the phone, light, dark and compact. It is made for tools people work with all day, such as an admin panel or a back office: white cards on pale grey, small close type, and one blue for what is chosen and the next thing to do. A press sends a wave out from the button, and everything else moves little and quickly.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Ant Group.

## A computer and a phone

Ant Design has one library for the web and another for phones. This package has both. A window under 600 wide gets the phone's parts: larger rows, a bar at the foot, wheels to choose from and sheets that rise from the edge. From 600 on you get the computer's. The code is the same:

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

To keep one of the two at every width, set it in the theme:

```dart
AntThemeData.light(formFactor: AntFormFactor.desktop)
```

## Choose the colour

The main colour is blue at first. Take one of Ant Design's hues or a colour of your own. Its lighter and darker steps are worked out from it as Ant Design does.

```dart
AntThemeData.light(primary: AntHue.purple.color)

AntThemeData.light(primary: const Color(0xFF00857A))
```

## Closer together

For pages with many rows, choose the compact sizes. Controls become 28 high in place of 32, and text and spacing shrink with them.

```dart
AntThemeData.light(density: AntDensity.compact)
```

## The frame of an app

`AntLayout` puts the header, the list of pages and the page in their places, and on a phone the two bars. Give it both, and each window takes its own:

```dart
AntLayout(
  sider: AntSider(child: menu),
  header: header,
  navBar: const AntNavBar(title: Text('Tasks')),
  tabBar: tabs,
  child: page,
)
```

`AntLayout.branches` makes the side and the bar from one list of the app's main pages. Each keeps what was opened in it while another shows:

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

- Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui)
- Source: [packages/ant_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/ant_design_ui)
- A whole app in it, a team planner: [site/study/ant_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/ant_design_ui)

## Add the package

```sh
flutter pub add ant_design_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill ant-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  AntApp(
    title: 'Hello',
    theme: AntThemeData.light(),
    darkTheme: AntThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: AntButton(
          type: AntButtonType.primary,
          onPressed: () => showAntMessage(
            context,
            const Text('Saved'),
          ),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/ant_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant/code/presets/ant_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ant/default.md): An independent Flutter version of the open-source Ant Design: its parts for the computer and for the phone, light, dark and compact. Not affiliated with or endorsed by Ant Group.
- [Picture book](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ant/picture_book.md): After Ant Design’s Illustration theme: everything drawn with one thick pen, on cream paper in light mode and in chalk in dark mode, and cut out with a hard shadow.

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

- Picture book, after [Ant Design’s Illustration theme](https://ant.design) (MIT)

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

The text of each, with its code in Ant Design, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/ant.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Ant Design

- [AntActionBar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntActionBar-class.html): A bar over the foot of a table that says how many rows are chosen and what can be done with them.
- [AntForm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntForm-class.html): Fields one under another, with one size and one place for their names.
- [AntLayout](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLayout-class.html): The frame of an app: a side, a header, the page and a footer.
- [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html): The places of an app, down its side or along its top.
- [AntSender](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSender-class.html): Where people write to an agent, with a round button that sends.
- [AntStyle](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntStyle-class.html): How one part looks: its fill, corners, padding and text, state by state.
- [AntUploadPictures](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadPictures-class.html): The pictures an app has taken in, in small squares, and a square for more.
