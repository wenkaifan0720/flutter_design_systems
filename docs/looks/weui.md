# WeUI

An independent Flutter version of WeUI, the open-source design system of WeChat's pages and mini programs, in light and dark. White rows run from edge to edge, words are large, and one green button says what the page is for. It suits a short task on a phone, such as a booking, a payment or a form.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Tencent.

## Rows from edge to edge

Put rows and fields in a `WeListGroup`. On a phone it reaches both edges of the window by itself, so the page needs no margin of its own. In a wide window the same group is a block with round corners.

```dart
WeListGroup(
  header: const Text('Delivery'),
  children: [
    WeTextField(labelText: 'Name', controller: name),
    WeListTile(
      title: const Text('Address'),
      trailing: const Text('Mill Street 4'),
      onTap: chooseAddress,
    ),
  ],
)
```

## Ask at the foot of the window

On a phone, choices come up where the thumb is: `showWeBottomSheet` for a form or a list, `showWeActionSheet` for one of a few actions. In a wide window the same calls show a dialog in the middle, and a menu where the reader pressed.

```dart
showWeActionSheet(
  context: context,
  actions: [
    WeSheetAction('Forward', onPressed: forward),
    WeSheetAction('Delete', isDestructiveAction: true, onPressed: delete),
  ],
)
```

## Care mode

WeUI has a second set of colours for people who read with difficulty. Words are darker, the green is deeper and buttons stand out more. Give your readers a switch for it:

```dart
WeThemeData.light(care: true)
```

A reader whose device asks for more contrast gets it without a switch.

## Another colour

The main button, the open tab and what is switched on are green. A colour of your own takes its place everywhere:

```dart
WeThemeData.light(accent: const Color(0xFF1485EE))
```

## What WeUI doesn't have

WeUI itself has about a third of these parts. The others, such as the table, the charts and the calendar for a range of days, are drawn with its colours, lines, corners and sizes. A mouse and a keyboard are new to it too: a row turns a little darker under the pointer, and a line in the colour of the words shows where the keyboard is.

- Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui)
- Source: [packages/we_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/we_design_ui)
- A whole app in it, a team planner: [site/study/we_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/we_design_ui)

## Add the package

```sh
flutter pub add we_design_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill we-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    title: 'Hello',
    theme: WeThemeData.light(),
    darkTheme: WeThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: WeButton.primary(
          onPressed: () => showWeToast(
            context,
            const Text('Saved'),
            icon: const WeIcon(
              WeIcons.doneFilled,
            ),
          ),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/weui/default.md): An independent Flutter version of WeUI, the open-source design system of WeChat's pages and mini programs, in light and dark. Not affiliated with or endorsed by Tencent.
- [Care mode](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/weui/care.md): WeUI’s care mode: stronger colours and heavier words, for people who read with difficulty.

Care mode, as an example:

```dart
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    theme: WeThemeData.light(care: true),
    darkTheme: WeThemeData.dark(care: true),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Green, Blue, Indigo, Purple, Orange, Red. Green is WeUI’s own. The others come with the package too.

Blue, as an example:

```dart
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    theme: WeThemeData.light(
      accent: const Color(0xFF10AEFF),
    ),
    darkTheme: WeThemeData.dark(
      accent: const Color(0xFF10AEFF),
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in WeUI, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/weui.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in WeUI

- [WeHost](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeHost-class.html): Gives an app with an app widget of its own what WeApp gives its pages.
- [WeIcon](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeIcon-class.html): One of WeUI’s icons in the size and colour of the words round it.
- [WePage](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WePage-class.html): A page for a router’s list of pages.
- [WeRadio](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeRadio-class.html): One of a group of choices, with a green tick when it is chosen.
- [WeSliverAppBar](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSliverAppBar-class.html): A bar that stays while the page scrolls under it.
- [WeSliverListGroup](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSliverListGroup-class.html): A long list on a white card that builds only the rows in view.
- [WeSliverPage](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSliverPage-class.html): What a page holds under its bar, in a column in the middle.
- [WeStyle](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeStyle-class.html): How one part looks: its fill, corners, padding and text, state by state.
