# Empty state in Appliance

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/appliance.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/appliance.md) while the content is loading.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Start a reading list

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
                ApplianceButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : ApplianceEmptyState(
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              action: ApplianceButton(
                child: Text('Add book'),
                onPressed: () => setState(() => added = true),
              ),
            ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: The title: a `Text` or any widget.
- `message`: A text below the title, as what will stand here.
- `action`: A button below, as to add the first item.
- `reading`: What the display shows.
- `style`: Its style, over `ApplianceThemeData.displayStyle`; `foregroundColor` and `textStyle` are for the title.

API: [ApplianceEmptyState](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
