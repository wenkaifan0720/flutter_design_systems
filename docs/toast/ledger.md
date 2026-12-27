# Toast or snackbar in Ledger

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/ledger.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ledger.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/ledger.md) for an answer of a word or two, where it was made.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Confirm a save

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => LedgerToaster(
    child: Center(
      child: Builder(
        builder: (context) => LedgerButton(
          Text('Save draft'),
          onPressed: () =>
              LedgerToast.show(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The confirmation announced after a save.
- `actionLabel`: Text for an optional action.
- `onActionPressed`: Handles that action.

API: [LedgerToast.show](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerToast/show.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
