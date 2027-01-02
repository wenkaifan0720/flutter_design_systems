# Status view

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark.md) for one piece of work among others.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/cupertino.md).

## Retry a file list

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: failed
        ? AntResult(
            status: AntStatus.error,
            title: const Text('Files unavailable'),
            subtitle: const Text('The connection was interrupted.'),
            actions: [
              AntButton(
                type: AntButtonType.primary,
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              AntButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: The title.
- `subtitle`: A text below the title.
- `status`: The status, which sets the icon and its colour.
- `icon`: The icon or picture, instead of that of the `status`.
- `actions`: The buttons.
- `child`: More content at the bottom, on a grey background.

API: [AntResult](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntResult-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
