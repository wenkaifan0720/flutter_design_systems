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

- `builder`: Builds the sheet and receives a callback that closes it.
- `edge`: Places the panel at the reading start or end.

API: [showNeumorphicSheet](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/showNeumorphicSheet.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
