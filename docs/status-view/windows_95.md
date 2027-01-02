# Status view in Windows 95

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/windows_95.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/windows_95.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/windows_95.md) for one piece of work among others.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Retry a file list

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          ? Win95StatusView(
              title: const Text('Files unavailable'),
              message: const Text('The connection was interrupted.'),
              actions: [
                Win95Button(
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
                Win95Button(
                  child: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `picture`: The picture above the title, usually a `Win95Picture`, which is twice as large here with a finger; null for none.
- `title`: What happened, in short.
- `message`: More text below the title.
- `actions`: The buttons, one below the other, the main one first.

API: [Win95StatusView](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95StatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
