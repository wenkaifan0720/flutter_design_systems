# Banner: `GlassBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`GlassToaster.show`](toast.md) to say that something is done.
- [`GlassEmptyState`](status-view.md) for a part of the page that could not be shown.
- [`GlassTag`](tag.md) for the state of one item.

## How it is made

`GlassBanner(…)`

- `bool visible = true`: Whether it is there.
- `Widget? icon`: A picture before the message, 22 points in the accent (17 with a Mac's sizes).
- `required Widget message`: The message.
- `Widget? actionLabel`: The label of the one action, after the message; no action when null.
- `VoidCallback? onAction`: Called when its action is chosen.
- `VoidCallback? onClose`: Called by its close button; it has none when null.
- `EdgeInsetsGeometry margin = const EdgeInsets.fromLTRB(16, 4, 16, 8)`: The space around it.
- `Brightness? brightness`: Light or dark; null follows the platform.

Used with it: [`GlassButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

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
```
