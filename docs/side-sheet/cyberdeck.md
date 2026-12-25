# Side sheet in Cyberdeck

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cyberdeck.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cyberdeck.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md) for a question that has to be answered.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Inspect a file

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckButton(
    onPressed: () => showCyberdeckSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: The context the sheet opens over.
- `builder`: Builds the content inside the sheet.
- `title`: Heading at the top of the panel, in capitals.
- `footer`: Keys along the panel’s foot, the main one last.
- `edge`: Places the panel at the reading start or end.
- `width`: Requested width of the open panel.
- `barrierDismissible`: Whether a tap on the scrim closes the panel.

API: [showCyberdeckSideSheet](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/showCyberdeckSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
