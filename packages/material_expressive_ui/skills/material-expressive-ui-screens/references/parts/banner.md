# Banner: `ExpressiveBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showExpressiveSnackBar`](toast.md) to say that something is done.
- [`ExpressiveStatusView`](status-view.md) for a part of the page that could not be shown.
- [`ExpressiveTag`](tag.md) for the state of one item.

## How it is made

`ExpressiveBanner(…)`

- `required Widget message`: The message.
- `Widget? title`: The title above the message; null for none.
- `Widget? icon`: An icon at the start; null for none.
- `List<ExpressiveBannerAction> actions = const <ExpressiveBannerAction>[]`: The buttons below the text.
- `ExpressiveTone tone = ExpressiveTone.neutral`: What it means, which gives it its colour.

## Its pieces

`ExpressiveBannerAction(label, …)`: A button of an `ExpressiveBanner`.

- `Widget label`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.

`ExpressiveTone`: `neutral`, `primary`, `error`, `success`, `warning`

Used with it: [`ExpressiveFilledButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          const ExpressiveBanner(
            title: Text('Sync paused'),
            message: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        ExpressiveFilledButton(
          child: Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```
