# Tooltip: `FrostedTooltip`

A tooltip gives a short hint about a control. Keep the action itself clearly named so the hint can add detail without carrying the instruction on its own.

## How it is made

`FrostedTooltip(…)`

- `required String message`: Hint for the button in its current state.
- `required Widget child`: The control that owns the hint.
- `Duration waitDuration = const Duration(milliseconds: 500)`: Delay before a resting pointer opens the hint.
- `Duration showDuration = const Duration(milliseconds: 1500)`: How long it stays after a long press lifts.

Used with it: [`FrostedButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => FrostedTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: FrostedButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```
