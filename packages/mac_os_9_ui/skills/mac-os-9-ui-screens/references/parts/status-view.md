# Status view: `MacOs9StatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`MacOs9Banner`](banner.md) when the rest can still be used.
- [`MacOs9WorkMark`](work-mark.md) for one piece of work among others.

## How it is made

With the constructors and parameters on the page [Empty state](empty-state.md): it is the same component.

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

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
```
