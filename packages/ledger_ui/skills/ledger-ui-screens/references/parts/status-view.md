# Status view: `LedgerErrorState`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`LedgerEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`LedgerBanner`](banner.md) when the rest can still be used.
- [`LedgerWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`LedgerErrorState(…)`

- `required Widget title`: What went wrong.
- `Widget? message`: More about it, such as what to do.
- `VoidCallback? onRetryPressed`: Called by the button "Try again"; null shows no button.

Used with it: [`LedgerButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: failed
          ? LedgerErrorState(
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onRetryPressed: () => setState(() => failed = false),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                LedgerButton(
                  Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}
```
