# Liquid Glass

A glass surface for Flutter that bends, scatters and lights the page behind it.

General: for apps that follow an established design language.

An independent package, not affiliated with or endorsed by Apple.

- Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui)
- Source: [packages/liquid_glass_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/liquid_glass_design_ui)
- A whole app in it, a team planner: [site/study/liquid_glass_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/liquid_glass_design_ui)

## Add the package

```sh
flutter pub add liquid_glass_design_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill liquid-glass-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() =>
    runApp(const GlassApp(home: Home()));

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) =>
      DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF3478F6),
              Color(0xFFFFB35C),
            ],
          ),
        ),
        child: Center(
          child: GlassButton(
            onPressed: () {},
            child: const Text('Save'),
          ),
        ),
      );
}
```

## Style presets

Default is the package’s own.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/liquid_glass/default.md): A glass surface for Flutter that bends, scatters and lights the page behind it. An independent package, not affiliated with or endorsed by Apple.
- [Ice](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/liquid_glass/ice.md): Milky and matt, so that nothing behind the glass keeps an edge.
- [Soap bubble](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/liquid_glass/soap.md): Thin and clear, with a film’s colours along the rim while it is pressed.

Ice, as an example:

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(
    const GlassApp(
      style: GlassStyle.ice,
      home: Center(child: Text('Hello')),
    ),
  );
}
```

## Palettes

Blue, Indigo, Purple, Pink, Brown, Mint. Blue is Liquid Glass’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/code/palettes.dart), to copy into the app.

Indigo, as an example:

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'palettes.dart' as palettes;

final accent = palettes.liquidGlassPalettes
    .firstWhere((p) => p.id == 'indigo')
    .accent;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(
    GlassApp(
      accent: accent,
      home: const Center(
        child: Text('Hello'),
      ),
    ),
  );
}
```

## Components

The text of each, with its code in Liquid Glass, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/liquid_glass.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Liquid Glass

- [Glass](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/Glass-class.html): One pane of glass under its child.
- [GlassGroup](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassGroup-class.html): Lets the glass inside it flow together where it comes close.
