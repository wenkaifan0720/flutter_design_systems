# Side sheet in Streamline

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/streamline.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/streamline.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/streamline.md) for a question that has to be answered.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Inspect a file

```dart
import 'package:streamline_ui/streamline_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton(
    onPressed: () => showStreamlineSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `builder`: Builds the sheet's content.
- `title`: The sheet's heading, with a close key beside it.
- `footer`: Keys at the foot of the sheet.
- `edge`: The edge it slides from: the end of the reading direction by default.
- `width`: The sheet's width.

API: [showStreamlineSideSheet](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/showStreamlineSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
