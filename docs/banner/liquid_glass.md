# Banner in Liquid Glass

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/liquid_glass.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/liquid_glass.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/liquid_glass.md) for the state of one item.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Show a connection change

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassBanner(
          visible: offline,
          icon: const Icon(CupertinoIcons.wifi_slash),
          message: const Text(
            'Sync paused. Edits will sync when you reconnect.',
          ),
          actionLabel: const Text('Retry'),
          onAction: () => setState(() => offline = false),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `visible`: Whether it is there.
- `icon`: A picture before the message, 22 points in the accent.
- `message`: What it says, in 15 points.
- `actionLabel`: The words of its one action, after the message in the accent; no action when null.
- `onAction`: Called when its action is chosen.
- `onClose`: Called by its close button; it has none when null.
- `margin`: The room round it: 16 points at the sides, as the page's words have.

API: [GlassBanner](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Go offline and activate it. The same control lets you reconnect when the banner is visible.
- **Screen readers.** Read the banner heading and the explanation together. The button’s name changes with the connection state.
- **Direction and type.** The heading and explanation follow reading direction. At larger type the message can occupy several lines.
