# Dialog: `showPolariscopeDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`PolariscopePopover`](popover.md) for a note about one thing on the screen.
- [`showPolariscopeBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showPolariscopeToast`](toast.md) to say that something is done.

## How it is made

`showPolariscopeDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` builds.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool? barrierDismissible`: Whether a press outside closes the dialog. By default it does, unless `isAlert` is true.
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.
- `String? semanticLabel`: The name of the dialog for a screen reader.

## Its pieces

`PolariscopeDialog(…)`: A dialog with a `title`, `content` and `actions`.

- `Widget? title`: The title.
- `Widget? content`: What it says.
- `List<Widget> actions = const []`: The buttons, the main one last.
- `double maxWidth = 400`: The most width it takes.

Used with it: [`PolariscopeButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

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
```
