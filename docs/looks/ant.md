# Ant Design

An independent Flutter version of the open-source Ant Design: its parts for the computer and for the phone, light, dark and compact. Not affiliated with or endorsed by Ant Group.

General: for apps that follow an established design language.

An independent Flutter version of the open-source Ant Design, not affiliated with or endorsed by Ant Group.

## The idea

Ant Design is made for the tools people work with all day. A page is white cards on pale grey, parted by thin lines. Type is small and close, so that much fits in a window, and one blue marks what is chosen and the one thing to do next.

A press sends a wave out from the button. Everything else moves little and quickly.

## When to use it

**Use it** for an admin panel, a dashboard, a back office or any app with many lists, forms and tables.

**Use instead:**

- [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md) for dense pages of data with square corners and layers of grey.
- [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md) for an app that should feel at home on Windows.
- [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md) for a quieter page with fewer lines and no cards.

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

- Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui)
- Source: [packages/ant_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/ant_design_ui)
- A whole app in it, a team planner: [site/study/ant_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/ant_design_ui)

## Add the package

```sh
flutter pub add ant_design_ui
```

The package carries a skill for coding agents: with it an agent picks the right parts, writes their names as they are and keeps to the look.

```sh
dart run skills@ get --skill ant-design-ui-screens
```

In an app with no folder of your agent yet, add `--agent claude`, `cursor`, `codex` or another the command lists.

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

- [AntActionBar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntActionBar-class.html)
- [AntForm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntForm-class.html)
- [AntLayout](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLayout-class.html)
- [AntMenu](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMenu-class.html)
- [AntSender](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSender-class.html)
- [AntStyle](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntStyle-class.html)
- [AntUploadPictures](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntUploadPictures-class.html)
