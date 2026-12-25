# Dialog in Ledger

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ledger.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/ledger.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/ledger.md) to say that something is done.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Read draft details

```dart
import 'package:ledger_ui/ledger_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => LedgerButton.filled(
    Text('View draft details'),
    onPressed: () => LedgerDialog.show(
      context,
      title: 'Draft details',
      body: 'Only visible to you until you publish',
      type: LedgerDialogType.acknowledge,
      confirmLabel: 'Done',
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading on the paper slip.
- `body`: Text beneath the heading.
- `type`: Acknowledgement, confirmation or destructive decision.
- `confirmLabel`: The label on the confirming action.
- `children`: Adds widgets after the body text.
- `cancelLabel`: Sets the text on the dismissing action.
- `onConfirmPressed`: Handles the confirming action on an inline dialog.
- `onCancelPressed`: Handles the dismissing action on an inline dialog.
- `style`: Overrides the component’s themed appearance.

API: [LedgerDialog](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
