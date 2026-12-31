# Status view: `FrostedStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`FrostedEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`FrostedBanner`](banner.md) when the rest can still be used.
- [`FrostedWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`FrostedStatusView.loading(…)`

- `Widget? message`: A sentence below the title, or the text below the loading ring.

`FrostedStatusView.error(…)`: An error with a `title`, a `message`, and with `onRetry` a button to try again, without the card of a `FrostedErrorState`. Also takes `required Widget title`, `VoidCallback? onRetry`.

`FrostedStatusView.success(…)`: Something is done: a check mark with a `title`, a `message`, and perhaps a button as `action`. Also takes `required Widget title`, `Widget? action`.

Used with it: [`FrostedButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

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
