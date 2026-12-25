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

- `title`: Heading inside the terminal panel.
- `child`: Contents of the panel.
- `footer`: Keyboard hint along the lower edge.

API: [TermSideSheet](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermSideSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
