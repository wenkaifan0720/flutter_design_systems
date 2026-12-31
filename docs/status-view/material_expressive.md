# Status view in Material 3 Expressive

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/material_expressive.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/material_expressive.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/material_expressive.md) for one piece of work among others.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Retry a file list

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ? ExpressiveStatusView.error(
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              onRetry: () => setState(() => failed = false),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Planning notes'),
                const SizedBox(height: 12),
                ExpressiveFilledButton(
                  child: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: The title; null while it is loading.
- `message`: The text below the title, or what is loading.
- `onRetry`: Called by the button to try again; null shows no button.
- `actionLabel`: The label of the button when something is done; null shows no button.
- `retryLabel`: The label of that button; "Try again" in the app's language when null.

API: [ExpressiveStatusView](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
