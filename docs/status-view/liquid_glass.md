# Status view in Liquid Glass

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/liquid_glass.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/liquid_glass.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/liquid_glass.md) for one piece of work among others.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Retry a file list

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        ? GlassEmptyState(
            icon: const Icon(CupertinoIcons.wifi_exclamationmark),
            title: const Text('Files unavailable'),
            description: const Text('The connection was interrupted.'),
            actions: [
              GlassEmptyStateAction(
                label: 'Retry',
                onPressed: () => setState(() => failed = false),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              GlassButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `icon`: A picture over the title, drawn 48 points large in grey: an `Icon`, mostly.
- `title`: What is missing, in bold.
- `description`: More about it, or what to do, in grey.
- `actions`: What can be done about it, under the words, one under the other: `GlassEmptyStateAction`s, mostly.
- `GlassEmptyStateAction`: An action under the words: its label and what a press does.

API: [GlassEmptyState](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
