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

- `names`: The people's names; their initials are shown.
- `max`: How many avatars are shown at most.
- `total`: How many people there are; null counts `names`.
- `size`: The size of an avatar.
- `semanticLabel`: The name for a screen reader; null reads the first names.

API: [LedgerAvatarStack](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerAvatarStack-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
