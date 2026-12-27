# Status view in Neumorphism

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/neumorphism.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/neumorphism.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/neumorphism.md) for one piece of work among others.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Retry a file list

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        ? NeumorphicStatusView.error(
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
              NeumorphicButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: Heading that describes the failure.
- `message`: Explains the failure.
- `onAction`: Handles the retry action.
- `actionLabel`: The label on the recovery action.

API: [NeumorphicStatusView](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
