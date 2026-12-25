# Popover in Ledger

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/ledger.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/ledger.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ledger.md) when the app needs an answer before anything else.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Read sharing details

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => LedgerPopover(
    semanticLabel: 'Sharing details',
    anchor: (_, anchor) =>
        LedgerButton(Text('Sharing details'), onPressed: anchor.toggle),
    child: const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `anchor`: Builds the control that opens the popover.
- `child`: Supplies the note inside the open panel.
- `semanticLabel`: Names the panel for assistive technology.
- `width`: Sets the preferred width of the open panel.

API: [LedgerPopover](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
