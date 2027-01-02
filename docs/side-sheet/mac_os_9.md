# Side sheet in Mac OS 9

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/mac_os_9.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/mac_os_9.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/mac_os_9.md) for a question that has to be answered.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Inspect a file

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => MacOs9Button(
    onPressed: () => showMacOs9SideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const MacOs9App(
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

API: [showMacOs9SideSheet](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/showMacOs9SideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
