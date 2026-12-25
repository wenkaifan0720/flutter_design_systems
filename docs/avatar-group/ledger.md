# Avatar group in Ledger

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/ledger.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ledger.md) when people need the names.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Invite a reviewer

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

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `names`: The people, in display order.
- `max`: The most discs shown before the count.
- `total`: Sets the total number of people, including those without a visible avatar.
- `size`: Each disc's width.
- `semanticLabel`: Names the group for a screen reader.

API: [LedgerAvatarStack](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerAvatarStack-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
