# Avatar group in Civic

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/civic.md) for one person.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/civic.md) when people need the names.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Invite a reviewer

```dart
import 'package:civic_ui/civic_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  final reviewers = ['Ana Lee', 'Jo Ray'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      CivicAvatarGroup(names: reviewers),
      Text(reviewers.join(', ')),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(
          () => reviewers.contains('Kim Yu')
              ? reviewers.remove('Kim Yu')
              : reviewers.add('Kim Yu'),
        ),
        child: Text(reviewers.contains('Kim Yu') ? 'Remove Kim' : 'Invite Kim'),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: InviteReviewer()),
  ),
);
```

## Parameters

- `names`: The names, in order.
- `images`: The pictures by name; a name without one shows its initials.
- `max`: How many avatars are shown before "+3".
- `total`: The number of people when it is more than `names`; the number of `names` when null.
- `othersLabel`: The name for a screen reader, from the shown names and the number of others; when null, such as "Ana Ruiz, Ben Okafor and 3 others".

API: [CivicAvatarGroup](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The group takes no focus. Put one that opens a list of its people in a button.
- **Screen readers.** Give the group a name that says how many people are in it. A count such as "+3" doesn’t say who the others are: name them beside it, or one press away.
- **Direction and type.** The pictures run from the reading start, and the count of the others stands at the end.
