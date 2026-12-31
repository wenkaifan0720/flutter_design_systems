# Bottom sheet in Cupertino (Flutter)

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/cupertino.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cupertino.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cupertino.md) for a question that has to be answered.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Read a delivery note

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => CupertinoButton(
    onPressed: () => showCupertinoSheet<void>(
      context: context,
      scrollableBuilder: (context, controller) => CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          automaticallyImplyLeading: false,
          middle: const Text('Delivery note'),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: const [Text('Leave the parcel at the side door.')],
        ),
      ),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ReadDeliveryNote())),
  ),
);
```

## Parameters

- `context`: Where the sheet opens.
- `scrollableBuilder`: Builds the sheet's page around the given ScrollController, so a drag on its content can also close the sheet.
- `enableDrag`: Whether a downward drag closes the sheet.
- `showDragHandle`: Whether a handle shows at the top of the sheet.
- `useNestedNavigation`: Whether the sheet keeps its own Navigator for pages inside it.

API: [showCupertinoSheet](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/showCupertinoSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
