# Side sheet in HyperOS

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hyper.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/hyper.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hyper.md) for a question that has to be answered.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Inspect a file

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => HyperButton(
    onPressed: () => showHyperSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const HyperCard(
        child: Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `title`: The heading, with a close button beside it.
- `edge`: The side the sheet slides in from. By default the right, or the left in a right-to-left language.
- `width`: The width of the sheet.
- `actions`: Buttons at the bottom of the sheet.
- `style`: The feel for this sheet: `corners` is how round it is, and `lift` how strong its shadow is.

API: [showHyperSideSheet](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/showHyperSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
