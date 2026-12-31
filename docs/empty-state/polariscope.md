# Empty state in Polariscope

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/polariscope.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/polariscope.md) while the content is loading.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Start a reading list

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
                PolariscopeButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : PolariscopeStatusView(
              icon: const PolariscopeIcon(PolariscopeIcons.book),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                PolariscopeButton(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, in short, usually a `Text`.
- `message`: More about it, and what to do.
- `icon`: The icon; that of the `tone` when null.
- `actions`: The buttons, in order.
- `compact`: Whether it is smaller, such as for a card.

API: [PolariscopeStatusView](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
