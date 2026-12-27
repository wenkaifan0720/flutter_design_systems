# Side sheet in Frosted Glass

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/frosted.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/frosted.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/frosted.md) for a question that has to be answered.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Inspect a file

```dart
import 'package:frosted_ui/frosted_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => FrostedSheet.showSide<void>(
      context,
      title: 'File details',
      builder: (_) => const [Text('Owner: Mara Chen\nLast edited: 14 June')],
    ),
    child: Text('File details'),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: Heading in the side sheet.
- `builder`: Builds the list of file details.
- `width`: Preferred width for the sheet.

API: [FrostedSheet.showSide](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedSheet/showSide.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
