# Banner in Mac OS 9

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/mac_os_9.md) to say that something is done.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/mac_os_9.md) for a part of the page that could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/mac_os_9.md) for the state of one item.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Show a connection change

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          const MacOs9Banner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        MacOs9Button(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: ShowConnectionStatus()),
  ),
);
```

## Parameters

- `tone`: What the message is about; its colour and its sign follow.
- `title`: A short title above the `message`.
- `message`: What there is to say.
- `icon`: A picture instead of the sign of the `tone`, 16 pixels wide and high.
- `actions`: What can be done about it, usually a `MacOs9Button`.
- `onDismiss`: Called when the close box is pressed.

API: [MacOs9Banner](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Banner-class.html)

## Shared behaviour

- **Keyboard and focus.** A banner doesn’t take the focus as it appears. Its buttons are Tab stops, in reading order.
- **Screen readers.** Most design systems read a banner out as it appears, its heading first. Say in the heading what happened: colour alone doesn’t.
- **Direction and type.** The words follow the reading direction and take as many lines as they need.
