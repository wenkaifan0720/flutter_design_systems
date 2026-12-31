# Status view in Sketch

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/sketch.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/sketch.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/sketch.md) for one piece of work among others.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Retry a file list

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

void main() => runApp(
  const SketchApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `status`: What it shows.
- `title`: The title, usually a `Text`.
- `message`: A text below the title, such as the reason or what to do.
- `icon`: The icon; null uses the one of `status`.
- `actions`: Buttons below the text.

API: [SketchStatusView](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
