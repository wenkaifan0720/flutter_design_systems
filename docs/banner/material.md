# Banner in Material (Flutter)

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/material.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/material.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/material.md) for the state of one item.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Show a connection change

```dart
import 'package:material_ui/material_ui.dart';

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
    child: offline
        ? MaterialBanner(
            leading: const Icon(Icons.cloud_off_outlined),
            content: const Text(
              'Sync paused. Edits will sync when you reconnect.',
            ),
            actions: [
              TextButton(
                onPressed: () => setState(() => offline = false),
                child: const Text('Reconnect'),
              ),
            ],
          )
        : OutlinedButton(
            onPressed: () => setState(() => offline = true),
            child: const Text('Go offline'),
          ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ShowConnectionStatus())),
  ),
);
```

## Parameters

- `content`: The message.
- `actions`: One or two buttons, usually TextButton widgets.
- `leading`: An icon before the message.
- `backgroundColor`: The banner's fill.
- `forceActionsBelow`: Whether the buttons sit under the message even when they fit beside it.

API: [MaterialBanner](https://pub.dev/documentation/material_ui/latest/material_ui/MaterialBanner-class.html)

## Shared behaviour

- **Keyboard and focus.** A banner doesn’t take the focus as it appears. Its buttons are Tab stops, in reading order.
- **Screen readers.** Most design systems read a banner out as it appears, its heading first. Say in the heading what happened: colour alone doesn’t.
- **Direction and type.** The words follow the reading direction and take as many lines as they need.
