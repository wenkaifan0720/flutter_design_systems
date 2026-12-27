# Side sheet in Material 3 Expressive

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material_expressive.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material_expressive.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material_expressive.md) for a question that has to be answered.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Inspect a file

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('File details'),
    onPressed: () => ExpressiveSheet.show<void>(
      context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: Heading at the top of the panel.
- `builder`: Builds the content inside the sheet.
- `edge`: Chooses the reading start or end.
- `width`: Requested panel width.

API: [ExpressiveSheet.show](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveSheet/show.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
