# Side sheet in Keycap

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/keycap.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/keycap.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/keycap.md) for a question that has to be answered.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Inspect a file

```dart
import 'package:keycap_ui/keycap_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => KeycapButton(
    onPressed: () => showKeycapSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: The title of the sheet.
- `builder`: Builds the content of the sheet.
- `width`: The width of the sheet.
- `edge`: The side the sheet comes from: by default the right, or the left in a right-to-left language.

API: [showKeycapSideSheet](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/showKeycapSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
