# Side sheet in Claymorphism

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/clay.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/clay.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/clay.md) for a question that has to be answered.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Inspect a file

```dart
import 'package:clay_ui/clay_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ClayButton(
    child: Text('File details'),
    onPressed: () => showClaySideSheet<void>(
      context: context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: The title of the sheet.
- `builder`: Builds the content of the sheet.
- `width`: The width of the sheet.
- `edge`: The side the sheet comes from: by default the right, or the left in a right-to-left language.

API: [showClaySideSheet](https://pub.dev/documentation/clay_ui/latest/clay_ui/showClaySideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
