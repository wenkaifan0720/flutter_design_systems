# Banner: `LedgerBanner`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`LedgerToast.show`](toast.md) to say that something is done.
- [`LedgerErrorState`](status-view.md) for a part of the page that could not be shown.
- [`LedgerTag`](tag.md) for the state of one item.

## How it is made

`LedgerBanner(…)`

- `required Widget title`: What happened.
- `Widget? text`: More about it, below the title.
- `LedgerBannerTone tone = LedgerBannerTone.note`: What it is about, which sets its colour and its icon.
- `Widget? actionLabel`: The label of its button.
- `VoidCallback? onAction`: Called when its button is pressed.
- `VoidCallback? onDismiss`: Called by the close button; null shows none.

Has to be true: `(actionLabel == null) == (onAction == null)`.

## Its pieces

`LedgerBannerTone`: `note`, `done`, `mind`, `wrong`

Used with it: [`LedgerButton`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          const LedgerBanner(
            title: Text('Sync paused'),
            text: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        LedgerButton(
          Text(offline ? 'Reconnect' : 'Go offline'),
          onPressed: () => setState(() => offline = !offline),
        ),
      ],
    ),
  );
}
```
