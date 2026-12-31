# Empty state: `SketchStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`SketchSkeleton`](skeleton.md) while the content is loading.

## How it is made

`SketchStatusView(…)`

- `required SketchStatus status`: What it shows.
- `required Widget title`: The title, usually a `Text`.
- `Widget? message`: A text below the title, such as the reason or what to do.
- `Widget? icon`: The icon; null uses the one of `status`.
- `List<Widget> actions = const []`: Buttons below the text.

## Its pieces

`SketchStatus`: `empty`, `error`, `offline`, `success`, `loading`

Used with it: [`SketchButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
                SketchButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : SketchStatusView(
              status: SketchStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                SketchButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
