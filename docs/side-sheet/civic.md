# Side sheet in Civic

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/civic.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/civic.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/civic.md) for a question that has to be answered.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Inspect a file

The focus moves into the sheet as it opens; Escape or Close shuts it and the focus goes back to File details.

```dart
import 'package:civic_ui/civic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (context) =>
          const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: Where the sheet is raised from.
- `builder`: Builds what the sheet holds.
- `title`: Names the sheet, as its heading.
- `actions`: Buttons at the sheet’s foot.
- `edge`: Which edge it comes from; the end is the reading direction’s.
- `width`: Its width where there is room.

API: [showCivicSideSheet](https://pub.dev/documentation/civic_ui/latest/civic_ui/showCivicSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
