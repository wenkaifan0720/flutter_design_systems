# Banner: `FrostedBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showFrostedSnackBar`](toast.md) to say that something is done.
- [`FrostedStatusView`](status-view.md) for a part of the page that could not be shown.
- [`FrostedTag`](tag.md) for the state of one item.

## How it is made

`FrostedBanner(…)`

- `required Widget icon`: Mark beside the notice.
- `required Widget title`: Names the condition.
- `required Widget body`: Explains what will happen to the edits.
- `EdgeInsetsGeometry? padding`: The inset round the mark and the text; 14 16 when null.

Used with it: [`FrostedButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          const FrostedBanner(
            title: Text('Sync paused'),
            icon: Icon(FrostedGlyphs.info),
            body: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        FrostedButton(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```
