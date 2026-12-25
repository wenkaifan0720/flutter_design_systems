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

- `title`: Heading in the panel’s title bar.
- `builder`: Builds the file details.
- `edge`: Reading edge from which the panel opens.
- `width`: Preferred panel width.

API: [showRetroDesktopSheet](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/showRetroDesktopSheet.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
