# Status view: `RetroDesktopStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`RetroDesktopEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`RetroDesktopBanner`](banner.md) when the rest can still be used.
- [`RetroDesktopWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`RetroDesktopStatusView(…)`

- `required RetroDesktopStatus status`: What it shows.
- `Widget? title`: The title; without one, a view that is loading says so in the app's language.
- `Widget? message`: The text below the title.
- `VoidCallback? onRetry`: Called when "Try again" is pressed; null shows no such button.
- `Widget? action`: A button below the text.

Only loading names itself; give empty, error and success a title.

## Its pieces

`RetroDesktopStatus`: `loading`, `empty`, `error`, `success`

Used with it: [`RetroDesktopButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
          ? RetroDesktopStatusView(
              status: RetroDesktopStatus.error,
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onRetry: () => setState(() => failed = false),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                RetroDesktopButton(
                  Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}
```
