# Dialog in Mac OS 9

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/mac_os_9.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/mac_os_9.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/mac_os_9.md) to say that something is done.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Read draft details

`MacOs9Alert` asks one question and has a sign at its side.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => MacOs9Button(
    child: const Text('View draft details'),
    onPressed: () => showMacOs9Dialog<void>(
      context: context,
      builder: (dialogContext) => MacOs9Dialog(
        title: const Text('Draft details'),
        actions: [
          MacOs9Button(
            isDefault: true,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
        child: const Text('Only visible to you until you publish'),
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the dialog.
- `isAlert`: Whether the dialog needs an answer before the user can go on.
- `semanticLabel`: The name of the dialog for a screen reader.

API: [showMacOs9Dialog](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/showMacOs9Dialog.html)

## Parameters of MacOs9Dialog

- `title`: The title, usually a `Text`.
- `actions`: The buttons below the content, usually `MacOs9Button`s, the default one last.
- `leadingActions`: Buttons at the other side for something else than to close the dialog, such as a `MacOs9HelpButton`.
- `width`: The width, in pixels as large as those of the letters (see `MacOs9Grid`); null is as wide as the content.
- `height`: The height in such pixels, which `child` fills; null is as high as the content, which scrolls when it doesn't fit on the screen.
- `child`: The content.

API: [MacOs9Dialog](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Dialog-class.html)

## Parameters of MacOs9Alert

- `title`: The title, usually a `Text`; most alerts have none.
- `icon`: A picture before the message, 32 pixels large.
- `message`: What it says, usually a `Text`.
- `detail`: More about it in small letters, usually a `Text`.
- `actions`: The buttons, usually `MacOs9Button`s, the default one last.

API: [MacOs9Alert](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Alert-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
