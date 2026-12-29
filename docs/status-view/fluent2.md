# Status view in Fluent

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/fluent2.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/fluent2.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/fluent2.md) for one piece of work among others.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Retry a file list

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          ? Fluent2StatusView.error(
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
                Fluent2Button(
                  onPressed: () => setState(() => failed = true),
                  child: Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: Heading that describes the failure.
- `message`: Explains the failure.
- `onAction`: Handles the retry action.
- `actionLabel`: The label on the recovery action.

API: [Fluent2StatusView](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2StatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
