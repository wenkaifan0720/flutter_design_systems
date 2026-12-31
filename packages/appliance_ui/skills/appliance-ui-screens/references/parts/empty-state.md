# Empty state: `ApplianceEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`ApplianceStatusView`](status-view.md) when something went wrong.
- [`ApplianceSkeleton`](skeleton.md) while the content is loading.

## How it is made

`ApplianceEmptyState(…)`

- `required Widget title`: The title: a `Text` or any widget.
- `Widget? message`: A text below the title, as what will stand here.
- `Widget? action`: A button below, as to add the first item.
- `String reading = '- - -'`: What the display shows.

Used with it: [`ApplianceButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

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
```
