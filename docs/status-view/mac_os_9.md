# Status view in Mac OS 9

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/mac_os_9.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/mac_os_9.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/mac_os_9.md) for one piece of work among others.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Retry a file list

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          ? MacOs9StatusView(
              title: const Text('Files unavailable'),
              message: const Text('The connection was interrupted.'),
              actions: [
                MacOs9Button(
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
                MacOs9Button(
                  child: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `picture`: The picture above the title, of any size; null for none.
- `title`: What happened, in short.
- `message`: More text below the title.
- `actions`: The buttons, one below the other, the main one first.

API: [MacOs9StatusView](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9StatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
