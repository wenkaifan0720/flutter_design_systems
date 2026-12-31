# Empty state in Studio

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/studio.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/studio.md) while the content is loading.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Start a reading list

```dart
import 'package:studio_ui/studio_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                StudioButton(
                  Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : StudioStatusView(
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: The title.
- `message`: A text below the title, as the reason or what to do.
- `icon`: The icon; null uses Studio's own.
- `actionLabel`: The label of the button.
- `onAction`: Called when the button is pressed.

API: [StudioStatusView](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
