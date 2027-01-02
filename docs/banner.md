# Banner

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag.md) for the state of one item.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/cupertino.md).

## Show a connection change

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ShowConnectionStatus extends StatefulWidget {
  const ShowConnectionStatus({super.key});
  @override
  State<ShowConnectionStatus> createState() => _ShowConnectionStatusState();
}

class _ShowConnectionStatusState extends State<ShowConnectionStatus> {
  bool offline = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (offline) ...[
          const AntAlert(
            status: AntStatus.warning,
            title: Text('Sync paused'),
            description: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        AntButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `title`: The text.
- `description`: More text below the `title`.
- `status`: The status, which sets the colour and the icon.
- `showIcon`: Whether an icon is shown before the text.
- `icon`: The icon, instead of that of the `status`.
- `banner`: Whether it is a banner at the top of a page: on a desktop it then has no border and no round corners.
- `action`: A widget at the end, such as a small button.
- `onClose`: Called when the close button is pressed; null shows no button.

API: [AntAlert](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAlert-class.html)

## Shared behaviour

- **Keyboard and focus.** A banner doesn’t take the focus as it appears. Its buttons are Tab stops, in reading order.
- **Screen readers.** Most design systems read a banner out as it appears, its heading first. Say in the heading what happened: colour alone doesn’t.
- **Direction and type.** The words follow the reading direction and take as many lines as they need.
