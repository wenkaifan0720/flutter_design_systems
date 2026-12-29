# Side sheet in Northern Lights

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/northern_lights.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/northern_lights.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/northern_lights.md) for a question that has to be answered.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Inspect a file

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => AuroraButton(
    onPressed: () => showAuroraSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const AuroraApp(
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

API: [showAuroraSideSheet](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/showAuroraSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
