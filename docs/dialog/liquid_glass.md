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

## Stop asking

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class AskOnceMore extends StatefulWidget {
  const AskOnceMore({super.key});

  @override
  State<AskOnceMore> createState() => _AskOnceMoreState();
}

class _AskOnceMoreState extends State<AskOnceMore> {
  int photos = 12;
  bool asks = true;

  void delete() => setState(() => photos--);

  void ask() {
    var never = false;
    showGlassAlert(
      context,
      title: 'Delete this photo?',
      message: 'It stays in Recently Deleted for 30 days, where you can bring it back.',
      // Kept only once Delete is chosen: Cancel leaves everything as it was.
      onDontAskAgainChanged: (ticked) => never = ticked,
      onHelp: help,
      actions: [
        GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
        GlassAlertAction(
          label: 'Delete',
          isDestructiveAction: true,
          onPressed: () {
            if (never) asks = false;
            delete();
          },
        ),
      ],
    );
  }

  void help() => showGlassAlert(
    context,
    title: 'Recently Deleted',
    message: 'This album has your deleted photos.',
    actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassButton(
        onPressed: photos == 0 ? null : (asks ? ask : delete),
        child: const Text('Delete photo'),
      ),
      const SizedBox(height: 12),
      Text('Photos: $photos', textAlign: TextAlign.center),
      Text(
        asks ? 'Asks before it deletes' : 'Deletes without asking',
        textAlign: TextAlign.center,
      ),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: AskOnceMore()),
  ),
);
```

## Parameters

- `title`: The title of the alert.
- `message`: A text below the title.
- `content`: What lies under the message, such as a field to type a name in.
- `onDontAskAgainChanged`: Puts a “Don’t ask again” checkbox above the answers, and is called with whether it is ticked each time that changes.
- `dontAskAgainLabel`: Other words for that checkbox. By default they are in the app’s language.
- `onHelp`: With a Mac’s sizes, puts a round question mark in the corner of the alert, and is called when it is pressed. The alert stays open.
- `actions`: The buttons. Each closes the alert and then does what it does.
- `GlassAlertAction`: An answer: its label, what it does, and whether it destroys something.
- `GlassConfirmationDialog`: A question with a few answers beside the button that asks it. With a Mac’s sizes it is an alert in the middle of the window, with a Cancel.

API: [showGlassAlert](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/showGlassAlert.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
