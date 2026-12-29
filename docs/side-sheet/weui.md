# Side sheet in WeUI

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/weui.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/weui.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/weui.md) for a question that has to be answered.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Inspect a file

```dart
import 'package:we_design_ui/we_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => WeButton(
    onPressed: () => showWeSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `builder`: Builds the sheet's content.
- `title`: The sheet's heading, with a close button beside it.
- `edge`: The edge it slides from: the end of the reading direction by default.
- `width`: The sheet's width.
- `actions`: Buttons at the foot of the sheet.
- `barrierDismissible`: Whether a tap outside closes it.
- `showCloseButton`: Whether the close button stands beside the title.
- `semanticLabel`: Names the sheet for a screen reader when it has no title.
- `flush`: Whether the content reaches to its edges, as a list does.

API: [showWeSideSheet](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/showWeSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
