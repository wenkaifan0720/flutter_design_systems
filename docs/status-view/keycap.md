# Status view in Keycap

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/keycap.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/keycap.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/keycap.md) for one piece of work among others.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Retry a file list

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          ? KeycapStatusView(
              status: KeycapStatus.error,
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              action: KeycapButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                KeycapButton(
                  onPressed: () => setState(() => failed = true),
                  child: const Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: Its headline.
- `status`: What it shows.
- `message`: More text.
- `action`: The one thing to do about it: a key.

API: [KeycapStatusView](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
