# Status view in WeUI

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/weui.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/weui.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/weui.md) for one piece of work among others.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Retry a file list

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

void main() => runApp(
  const WeApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `tone`: What it says has happened.
- `title`: What happened, in a few words. A screen reader hears it as a heading.
- `message`: More about it.
- `actions`: What can be done, the main one first.
- `icon`: The icon over it; the `tone`'s own when null, none for a neutral one.
- `compact`: Whether it stands in a small place: a card, a list.
- `picture`: A picture in place of the icon.

API: [WeStatusView](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
