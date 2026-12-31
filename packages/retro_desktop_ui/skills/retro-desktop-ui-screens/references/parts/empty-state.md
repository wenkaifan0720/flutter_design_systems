# Empty state: `RetroDesktopEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`RetroDesktopStatusView`](status-view.md) when something went wrong.
- [`RetroDesktopSkeleton`](skeleton.md) while the content is loading.

## How it is made

`RetroDesktopEmptyState(…)`

- `required Widget title`: The title.
- `Widget? message`: The text below the title.
- `Widget? art`: A picture above the title.
- `Widget? action`: A button below the text.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: added
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('A Field Guide'),
                  const SizedBox(height: 12),
                  RetroDesktopButton(
                    Text('Remove book'),
                    onPressed: () => setState(() => added = false),
                  ),
                ],
              )
            : RetroDesktopEmptyState(
                title: Text('No books yet'),
                message: Text('Books you save will appear here.'),
                action: RetroDesktopButton(
                  Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ),
      ),
    ),
  );
}
```
