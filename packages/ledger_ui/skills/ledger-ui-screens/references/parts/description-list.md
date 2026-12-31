# Description list: `LedgerFacts`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`LedgerRegister`](table.md) for the facts of several things.
- [`LedgerTextField`](form-field.md) for values people can change.
- [`LedgerStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`LedgerFacts(…)`

- `required List<LedgerFact> facts`: The facts.
- `LedgerFactColumns columns = LedgerFactColumns.two`: How many are side by side.
- `bool ruled = false`: Whether there is a dark line above them, for facts without a `LedgerHead`.

## Its pieces

`LedgerFact(label, text, …)`: A fact of a `LedgerFacts`: a label, a value and a note.

- `String label`: What it is; it is shown in capitals.
- `String text`: Its value; null for an amount.
- `required String note`: The text below the value.
- `LedgerTone tone = LedgerTone.plain`: What the value means, which sets its colour.

`LedgerFact.money(…)`: A fact with an amount as its value. Also takes `num amount`, `bool showSign = false`, `bool showCents = true`. Without `text`.

`LedgerFactColumns`: `two`, `three`, `pair`

Used with it: [`LedgerButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class InspectBooking extends StatefulWidget {
  const InspectBooking({super.key});
  @override
  State<InspectBooking> createState() => _InspectBookingState();
}

class _InspectBookingState extends State<InspectBooking> {
  bool second = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerFacts(
            facts: [
              LedgerFact('Room', second ? 'Loft' : 'Hall', note: 'Venue'),
              LedgerFact('Day', second ? 'Friday' : 'Monday', note: 'Visit'),
            ],
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```
