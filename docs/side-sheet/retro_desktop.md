# Side sheet in Retro Desktop

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/retro_desktop.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/retro_desktop.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/retro_desktop.md) for a question that has to be answered.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Inspect a file

Escape closes the sheet and returns focus to File details.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('File details'),
      onPressed: () => showRetroDesktopSheet<void>(
        context,
        title: 'File details',
        builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: The title of the sheet.
- `builder`: Builds the content of the sheet.
- `edge`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `width`: The width of the sheet.

API: [showRetroDesktopSheet](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/showRetroDesktopSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
