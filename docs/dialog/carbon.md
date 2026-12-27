# Dialog in IBM Carbon

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/carbon.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/carbon.md) to say that something is done.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read draft details

```dart
import 'package:carbon_ui/carbon_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton.primary(
    onPressed: () => showCarbonDialog<void>(
      context: context,
      builder: (dialogContext) => CarbonDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CarbonButton.primary(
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
  const CarbonApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: The modal's heading (Carbon's `modalHeading`), in `heading-03`.
- `label`: Carbon's `modalLabel`: a few words over the heading in `label-01`.
- `content`: What it says; longer than the modal, it scrolls between the heading and the foot. A `Text` keeps off the last fifth, as Carbon's text does.
- `actions`: Its keys, the main one last; they share the 64-high foot.
- `size`: Carbon's size.
- `onClose`: Called by the close key; null: the key closes the route.
- `showClose`: Whether the close key shows.
- `style`: Overrides, over `CarbonThemeData.dialogStyle`: its fill (`RawStyle.backgroundColor`), its frame (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, the heading's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its size (`RawStyle.minimumSize`, `RawStyle.maximumSize`, `RawStyle.fixedSize`) and the layers under and over it (`RawStyle.backgroundBuilder`, `RawStyle.foregroundBuilder`); the theme's `RawStyle.motion` is the spring `showCarbonDialog` lays it down on.

API: [CarbonDialog](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
