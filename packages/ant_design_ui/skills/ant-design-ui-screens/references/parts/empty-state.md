# Empty state: `AntEmpty`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`AntResult`](status-view.md) when something went wrong.
- [`AntSkeleton`](skeleton.md) while the content is loading.

## How it is made

`AntEmpty(…)`

- `Widget? description`: The text below the picture; "No results" in the app's language when null.
- `AntEmptyImage image = AntEmptyImage.standard`: Which picture is shown.
- `Widget? picture`: A picture of your own, instead of `image`.
- `Widget? child`: A widget below the text, such as a button.

## Its pieces

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntEmptyImage`: `standard`, `simple`

Used with it: [`AntButton`](icon-button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
                AntButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : AntEmpty(
              description: const Text('Books you save will appear here.'),
              child: AntButton(
                type: AntButtonType.primary,
                onPressed: () => setState(() => added = true),
                child: const Text('Add book'),
              ),
            ),
    ),
  );
}
```
