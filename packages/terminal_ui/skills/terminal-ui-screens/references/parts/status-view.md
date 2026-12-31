# Status view: `TermStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`TermEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`TermBanner`](banner.md) when the rest can still be used.
- [`TermWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`TermStatusView(…)`

- `required TermStatus status`: Whether it is loading, failed or done.
- `required Widget title`: What is happening, or what happened.
- `Widget? message`: The text below the title.
- `Widget? action`: A button below the text.

## Its pieces

`TermStatus`: `loading`, `error`, `success`

Used with it: [`TermButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          ? TermStatusView(
              status: TermStatus.error,
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              action: TermButton(
                label: Text('Retry'),
                onPressed: () => setState(() => failed = false),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                TermButton(
                  label: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}
```
