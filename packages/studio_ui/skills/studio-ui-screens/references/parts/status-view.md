# Status view: `StudioStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`StudioBanner`](banner.md) when the rest can still be used.
- [`StudioWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`StudioStatusView(…)`

- `required Widget title`: The title.
- `Widget? message`: A text below the title, as the reason or what to do.
- `Widget? icon`: The icon; null uses Studio's own.
- `Widget? actionLabel`: The label of the button.
- `VoidCallback? onAction`: Called when the button is pressed.

`StudioStatusView.error(…)`: A message that something failed.

`StudioStatusView.loading(…)`: A message that something is loading, with a spinner in place of the icon. Without `icon`, `actionLabel`, `onAction`.

Used with it: [`StudioButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:studio_ui/studio_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: failed
        ? StudioStatusView.error(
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
              StudioButton(
                Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}
```
