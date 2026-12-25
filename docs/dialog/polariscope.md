# Dialog in Polariscope

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/polariscope.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/polariscope.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/polariscope.md) to say that something is done.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Read draft details

The dialog rises on a raised plate and never fades; Escape closes it and focus returns to the key that opened it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => PolariscopeButton.primary(
    onPressed: () => showPolariscopeDialog<void>(
      context: context,
      builder: (dialogContext) => PolariscopeDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          PolariscopeButton.primary(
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
  const PolariscopeApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `builder`: Builds the dialog: usually a `PolariscopeDialog` with a title, content and actions.
- `barrierDismissible`: Whether a tap outside closes it; null: yes, unless `isAlert`.
- `isAlert`: Whether it is an alert a person must answer.
- `semanticLabel`: Names the dialog for a screen reader.

API: [showPolariscopeDialog](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/showPolariscopeDialog.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
