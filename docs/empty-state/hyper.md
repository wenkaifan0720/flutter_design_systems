# Empty state in HyperOS

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/hyper.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hyper.md) while the content is loading.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Start a reading list

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
                HyperButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : HyperStatusView(
              icon: const HyperIcon(HyperIcons.folder),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                HyperButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, in a short sentence.
- `message`: More text below the title.
- `icon`: The icon above the title; null takes that of the `tone`, which is none for a neutral one.
- `actions`: The buttons, the main one first.
- `compact`: Whether it is smaller, for a card or a list.
- `style`: Its style, over `HyperThemeData.statusViewStyle`: the colour and the size of the icon, the text of the title and the space inside.

API: [HyperStatusView](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
