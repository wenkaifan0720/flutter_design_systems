# Avatar group: `LedgerAvatarStack`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`LedgerAvatar`](avatar.md) for one person.
- [`LedgerRow`](list-row.md) when people need the names.

## How it is made

`LedgerAvatarStack(…)`

- `required List<String> names`: The people's names; their initials are shown.
- `int max = 4`: How many avatars are shown at most.
- `int? total`: How many people there are; null counts `names`.
- `double size = 32`: The size of an avatar.
- `String? semanticLabel`: The name for a screen reader; null reads the first names.

Has to be true: `max > 0`.

Used with it: [`LedgerButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;
  @override
  Widget build(BuildContext context) {
    final names = ['Ana Lee', 'Jo Ray', if (invited) 'Kim Yu'];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerAvatarStack(names: names, max: 2),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          LedgerButton(
            Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
