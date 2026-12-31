# Status view: `MinimalStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`MinimalEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`MinimalBanner`](banner.md) when the rest can still be used.
- [`MinimalStatusIcon`](work-mark.md) for one piece of work among others.

## How it is made

`MinimalStatusView.loading(…)`

- `Widget? title`: The title; only `MinimalStatusView.loading` can leave it out, and then says `MinimalLocalizations.loading`.

`MinimalStatusView.error(…)`: A page that failed. Also takes `Widget? message`, `Widget? actionLabel`, `VoidCallback? onAction`. Needs `title`.

`MinimalStatusView.success(…)`: A page that says that something is done. Also takes `Widget? message`, `Widget? actionLabel`, `VoidCallback? onAction`. Needs `title`.

`MinimalStatusView.empty(…)`: A page with nothing in it yet. Also takes `Widget? message`, `Widget? icon`, `Widget? actionLabel`, `VoidCallback? onAction`. Needs `title`.

Used with it: [`MinimalButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          ? MinimalStatusView.error(
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onAction: () => setState(() => failed = false),
              actionLabel: Text('Retry'),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                MinimalButton(
                  child: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}
```
