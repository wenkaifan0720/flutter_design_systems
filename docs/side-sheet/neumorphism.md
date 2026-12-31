# Side sheet in Neumorphism

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/neumorphism.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/neumorphism.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/neumorphism.md) for a question that has to be answered.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Inspect a file

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton(
    child: Text('File details'),
    onPressed: () => showNeumorphicSheet<void>(
      context,
      builder: (_, close) => NeumorphicSheet(
        title: Text('File details'),
        onClose: close,
        child: const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `builder`: Builds the content of the sheet, with a function that closes it.
- `edge`: The side the sheet comes from: by default the right, or the left in a right-to-left language.

API: [showNeumorphicSheet](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/showNeumorphicSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
