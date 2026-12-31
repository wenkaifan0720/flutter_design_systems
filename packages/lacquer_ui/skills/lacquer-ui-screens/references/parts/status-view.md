# Status view: `LacquerStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`LacquerBanner`](banner.md) when the rest can still be used.
- [`LacquerWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`LacquerStatusView(…)`

- `required LacquerStatus status`: What it says, which decides its colour and icon.
- `required Widget title`: The title.
- `Widget? message`: A text below the title, such as the reason or what to do.
- `Widget? icon`: The icon; null uses that of the `status`.
- `List<Widget> actions = const []`: The buttons below the text.

## Its pieces

`LacquerStatus`: `empty`, `error`, `loading`, `success`

Used with it: [`LacquerButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        ? LacquerStatusView(
            status: LacquerStatus.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              LacquerButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              LacquerButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
