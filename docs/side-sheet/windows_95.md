# Side sheet in Windows 95

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/windows_95.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/windows_95.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/windows_95.md) for a question that has to be answered.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Inspect a file

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => Win95Button(
    onPressed: () => showWin95SideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `builder`: Builds the content of the sheet.
- `title`: The title of the sheet.
- `actions`: The buttons at the bottom of the sheet.
- `edge`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `width`: The width of the sheet.
- `barrierDismissible`: Whether a press outside closes the sheet.
- `semanticLabel`: The name of the sheet for a screen reader.

API: [showWin95SideSheet](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/showWin95SideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
