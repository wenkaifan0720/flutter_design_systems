# Side sheet in Pixel

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/pixel_art.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/pixel_art.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/pixel_art.md) for a question that has to be answered.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Inspect a file

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => PixelButton(
    onPressed: () => showPixelSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const PixelText('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: Heading at the top of the panel, beside its close key.
- `builder`: Builds the content inside the sheet.
- `footer`: Keys along the panel's foot, the main one last.
- `width`: Requested width of the open panel, in art pixels.
- `edge`: Places the panel at the reading start or end (`PixelSheetEdge`).

API: [showPixelSideSheet](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/showPixelSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
