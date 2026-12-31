# Side sheet in Terminal

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/terminal.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/terminal.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/terminal.md) for a question that has to be answered.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Inspect a file

```dart
import 'package:terminal_ui/terminal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => TermButton(
    label: Text('File details'),
    onPressed: () => showTermSideSheet<void>(
      context: context,
      builder: (sheet) => TermSideSheet(
        title: Text('File details'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Owner: Mara Chen\nLast edited: 14 June'),
            const SizedBox(height: 12),
            TermButton(
              label: Text('Done'),
              onPressed: () => Navigator.pop(sheet),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: Its title.
- `child`: Its content, which scrolls.
- `footer`: The text in the bottom of the frame; it says "esc close" in the app's language if you give none.

API: [TermSideSheet](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermSideSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
