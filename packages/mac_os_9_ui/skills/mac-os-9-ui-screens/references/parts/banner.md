# Banner: `MacOs9Banner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showMacOs9Toast`](toast.md) to say that something is done.
- [`MacOs9StatusView`](status-view.md) for a part of the page that could not be shown.
- [`MacOs9Tag`](tag.md) for the state of one item.

## How it is made

`MacOs9Banner(…)`

- `MacOs9Tone tone = MacOs9Tone.info`: What the message is about; its colour and its sign follow.
- `Widget? title`: A short title above the `message`.
- `required Widget message`: What there is to say.
- `Widget? icon`: A picture instead of the sign of the `tone`, 16 pixels wide and high.
- `List<Widget> actions = const []`: What can be done about it, usually a `MacOs9Button`.
- `VoidCallback? onDismiss`: Called when the close box is pressed.

## Its pieces

`MacOs9Tone`: `neutral`, `info`, `positive`, `caution`, `critical`

Used with it: [`MacOs9Button`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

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
```
