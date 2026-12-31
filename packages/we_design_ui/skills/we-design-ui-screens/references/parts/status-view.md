# Status view: `WeStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`WeBanner`](banner.md) when the rest can still be used.
- [`WeTaskMark`](work-mark.md) for one piece of work among others.

## How it is made

With the constructors and parameters on the page [Empty state](empty-state.md): it is the same component.

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: SingleChildScrollView(
      child: failed
          ? WeStatusView(
              tone: WeTone.danger,
              title: const Text('Files unavailable'),
              message: const Text('The connection was interrupted.'),
              actions: [
                WeButton(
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
                WeButton(
                  onPressed: () => setState(() => failed = true),
                  child: const Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}
```
