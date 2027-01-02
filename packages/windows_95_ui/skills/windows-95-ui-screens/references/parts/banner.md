# Banner: `Win95Banner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showWin95Toast`](toast.md) to say that something is done.
- [`Win95StatusView`](status-view.md) for a part of the page that could not be shown.
- [`Win95Tag`](tag.md) for the state of one item.

## How it is made

`Win95Banner(…)`

- `Win95Tone tone = Win95Tone.info`: What the message is about; its sign says so.
- `Widget? title`: A short title above the `message`.
- `required Widget message`: What there is to say.
- `Widget? icon`: An icon instead of the sign of the `tone`, 16 pixels wide and high.
- `List<Widget> actions = const []`: What can be done about it, usually `Win95Button`s.
- `VoidCallback? onDismiss`: Called when its close button is pressed; null for no such button.

## Its pieces

`Win95Tone`: `neutral`, `info`, `positive`, `caution`, `critical`

Used with it: [`Win95Button`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          const Win95Banner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        Win95Button(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```
