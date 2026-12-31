# Status view: `GlassEmptyState`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`GlassBanner`](banner.md) when the rest can still be used.
- [`GlassWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

With the constructors and parameters on the page [Empty state](empty-state.md): it is the same component.

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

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
```
