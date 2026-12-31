# Status view: `SketchStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`SketchBanner`](banner.md) when the rest can still be used.
- [`SketchWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`SketchStatusView(…)`

- `required SketchStatus status`: What it shows.
- `required Widget title`: The title, usually a `Text`.
- `Widget? message`: A text below the title, such as the reason or what to do.
- `Widget? icon`: The icon; null uses the one of `status`.
- `List<Widget> actions = const []`: Buttons below the text.

## Its pieces

`SketchStatus`: `empty`, `error`, `offline`, `success`, `loading`

Used with it: [`SketchButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        ? SketchStatusView(
            status: SketchStatus.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              SketchButton(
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
              SketchButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
