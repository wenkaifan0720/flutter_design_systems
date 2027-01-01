# Dialog: `showGlassAlert`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`GlassPopover`](popover.md) for a note about one thing on the screen.
- [`GlassSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`GlassToaster.show`](toast.md) to say that something is done.

## How it is made

`showGlassAlert(context, …)` gives `Future<Object?>`: Shows an alert over the page, in the middle of the screen; an answer puts it away and runs as it goes.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title of the alert.
- `String? message`: A text below the title.
- `Widget? content`: What lies under the message, such as a field to type a name in.
- `ValueChanged<bool>? onDontAskAgainChanged`: Puts a “Don’t ask again” checkbox above the answers, and is called with whether it is ticked each time that changes.
- `String? dontAskAgainLabel`: Other words for that checkbox. By default they are in the app’s language.
- `VoidCallback? onHelp`: With a Mac’s sizes, puts a round question mark in the corner of the alert, and is called when it is pressed. The alert stays open.
- `required List<GlassAlertAction> actions`: The buttons. Each closes the alert and then does what it does.
- `Brightness? brightness`: `brightness` is light or dark glass; the platform's when null.

## Its pieces

`GlassScope(…)`: Holds the page that the glass inside it looks through: put one around each screen's content.

- `bool? reduceTransparency`: Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
- `GlassAccent? accent`: The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is.
- `double? tintAmount`: How tinted the glass on it is, from -1 to 1, as Apple's Tint Amount in Settings > Appearance > Liquid Glass: -1 is its clear end, where glass lets more of the page through and frosts it less, 0 its default, and 1 its tinted end, where glass is more opaque and frosted more, so that what is on it stands out more.
- `Widget? child`: What is on it.

Has to be true: `tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)`.

Used with it: [`GlassAlertAction`](over-the-page.md), [`GlassButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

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
```

## Stop asking

Choose Delete photo, tick Don’t ask again and choose Delete. The next photo goes without a question. With a Mac’s sizes, as in a browser on a computer, the question mark in the corner opens help and the alert stays open.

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
```
