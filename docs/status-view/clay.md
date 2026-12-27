# Status view in Claymorphism

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/clay.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/clay.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/clay.md) for one piece of work among others.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Retry a file list

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ? ClayStateView(
            state: ClayState.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              ClayButton(
                child: Text('Retry'),
                onPressed: () => setState(() => failed = false),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              ClayButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: What it says first.
- `state`: Which state.
- `actions`: Keys to move on.
- `message`: More.

API: [ClayStateView](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayStateView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
