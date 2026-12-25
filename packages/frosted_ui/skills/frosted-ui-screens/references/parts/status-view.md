# Status view: `FrostedStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`FrostedEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`FrostedBanner`](banner.md) when the rest can still be used.

## How it is made

`FrostedStatusView.loading(…)`

- `Widget? message`: Explains the interruption.

`FrostedStatusView.error(…)`: The content out of reach: the over mark, `title`, one sentence of help in `message`, and Try again when `onRetry` is given, bare beside the loading and success states (`FrostedErrorState` is the list's tile). Also takes `required Widget title`, `VoidCallback? onRetry`.

`FrostedStatusView.success(…)`: Done: `title`, one sentence in `message`, and the next act in `action` (a `FrostedButton`). Also takes `required Widget title`, `Widget? action`.

Used with it: [`FrostedButton`](button.md).

## Retry a file list

The file list could not load. Retry to see the recovered item, then reset the example to return to the error.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          ? FrostedStatusView.error(
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onRetry: () => setState(() => failed = false),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                FrostedButton(
                  onPressed: () => setState(() => failed = true),
                  child: Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}
```
