# Empty state: `CarbonStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`CarbonSkeleton`](skeleton.md) while the content is loading.

## How it is made

`CarbonStatusView(…)`

- `required CarbonStatus status`: What it is about.
- `required Widget title`: The title, usually a `Text`.
- `Widget? message`: A longer text below the title.
- `Widget? icon`: The icon; null uses the one of `status`.
- `List<Widget> actions = const []`: The buttons below the text.

## Its pieces

`CarbonStatus`: `empty`, `error`, `offline`, `success`, `loading`

Used with it: [`CarbonButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
                CarbonButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : CarbonStatusView(
              status: CarbonStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                CarbonButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
