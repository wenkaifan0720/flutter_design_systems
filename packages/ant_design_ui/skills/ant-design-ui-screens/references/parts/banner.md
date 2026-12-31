# Banner: `AntAlert`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showAntMessage`](toast.md) to say that something is done.
- [`AntResult`](status-view.md) for a part of the page that could not be shown.
- [`AntTag`](tag.md) for the state of one item.

## How it is made

`AntAlert(…)`

- `required Widget title`: The text.
- `Widget? description`: More text below the `title`.
- `AntStatus status = AntStatus.processing`: The status, which sets the colour and the icon.
- `bool showIcon = true`: Whether an icon is shown before the text.
- `Widget? icon`: The icon, instead of that of the `status`.
- `bool banner = false`: Whether it is a banner at the top of a page: on a desktop it then has no border and no round corners.
- `Widget? action`: A widget at the end, such as a small button.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.

## Its pieces

`AntStatus`: `neutral`, `processing`, `success`, `warning`, `error`

Used with it: [`AntButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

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
```
