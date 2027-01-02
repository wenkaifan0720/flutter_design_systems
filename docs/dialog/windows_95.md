# Dialog in Windows 95

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/windows_95.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/windows_95.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/windows_95.md) to say that something is done.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Read draft details

`Win95MessageBox` asks one question and has a sign at its side. Escape closes either.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => Win95Button(
    child: const Text('View draft details'),
    onPressed: () => showWin95Dialog<void>(
      context: context,
      builder: (dialogContext) => Win95Dialog(
        title: const Text('Draft details'),
        actions: [
          Win95Button(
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
  const Win95App(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the dialog.
- `isAlert`: Whether the dialog needs an answer before the user can go on.
- `semanticLabel`: The name of the dialog for a screen reader.

API: [showWin95Dialog](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/showWin95Dialog.html)

## Parameters of Win95Dialog

- `title`: The title, usually a `Text`.
- `icon`: A picture before the title, 16 pixels large.
- `onHelp`: Called when the button with the question mark is pressed; null for no such button.
- `actions`: The buttons below the content, usually `Win95Button`s.
- `width`: The width, in pixels as large as those of the letters (see `Win95Grid`); null is as wide as the content.
- `height`: The height in the same pixels, which `child` fills; null is as high as the content, which scrolls when it doesn't fit on the screen.
- `child`: The content.

API: [Win95Dialog](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Dialog-class.html)

## Parameters of Win95MessageBox

- `title`: The title, usually the name of the app in a `Text`.
- `icon`: A picture before the message, 32 pixels large, usually a `Win95Picture`.
- `message`: What it says, usually a `Text`.
- `actions`: The buttons, usually `Win95Button`s.

API: [Win95MessageBox](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95MessageBox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
