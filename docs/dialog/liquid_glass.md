# Dialog in Liquid Glass

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/liquid_glass.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/liquid_glass.md) to say that something is done.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read draft details

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => GlassButton(
    tint: GlassScope.accentOf(context),
    onPressed: () => showGlassAlert(
      context,
      title: 'Draft details',
      message: 'Only visible to you until you publish.',
      actions: [GlassAlertAction(label: 'Done', onPressed: () {})],
    ),
    child: const Text('View draft details'),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: What it asks or tells.
- `message`: More about it, in grey.
- `actions`: Its answers: each closes the alert and then does what it does.
- `GlassAlertAction`: An answer: its words, what it does, and whether it destroys something or puts the question away.
- `GlassConfirmationDialog`: An alert held open by the app, for a question it asks from a button.

API: [showGlassAlert](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/showGlassAlert.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
