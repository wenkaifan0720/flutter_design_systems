# Dialog in Adobe Spectrum

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/spectrum.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/spectrum.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/spectrum.md) to say that something is done.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read draft details

Escape closes the dialog, and the focus returns to the button that opened it.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => SpectrumButton(
    onPressed: () => showSpectrumDialog<void>(
      context: context,
      builder: (dialogContext) => SpectrumDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          SpectrumButton(
            variant: SpectrumButtonVariant.accent,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the dialog, usually a `SpectrumDialog` with a title, content and actions.
- `barrierDismissible`: Whether a press outside closes the dialog. By default it does not.
- `semanticLabel`: The name of the dialog, for a screen reader.

API: [showSpectrumDialog](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/showSpectrumDialog.html)

## Parameters of showSpectrumAlert

- `builder`: Builds a `SpectrumAlertDialog`, for a question that needs an answer. The future gives true for its main button.

API: [showSpectrumAlert](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/showSpectrumAlert.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
