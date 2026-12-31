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

- `title`: The title.
- `body`: The text below the title.
- `type`: What it asks, which sets its buttons; not used with `actions`.
- `confirmLabel`: The label of the main button; null says "Confirm", "Delete" or "Got it" by `type`.
- `children`: What is below the text, such as a field.
- `cancelLabel`: The label of the cancel button; null says "Cancel" in the app's language.
- `onConfirmPressed`: Called by the main button; null disables it.
- `onCancelPressed`: Called by the cancel button; null closes the dialog.
- `style`: Its style, over `LedgerComponentThemes.dialog`.

API: [LedgerDialog](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
