# Status view in Ant Design

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/ant.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/ant.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/ant.md) for one piece of work among others.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Retry a file list

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        ? AntResult(
            status: AntStatus.error,
            title: const Text('Files unavailable'),
            subtitle: const Text('The connection was interrupted.'),
            actions: [
              AntButton(
                type: AntButtonType.primary,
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
              AntButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: What happened.
- `subtitle`: More about it.
- `status`: How it ended; `AntStatus.processing` is only something to know, blue.
- `icon`: A sign or a picture of its own, in place of the status's.
- `actions`: Where to go from here: buttons.
- `child`: More, on a grey ground under it all.

API: [AntResult](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntResult-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
