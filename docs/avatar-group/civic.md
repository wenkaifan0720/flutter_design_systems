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

- `names`: The people, in order; a screen reader reads every name.
- `images`: Pictures by name, where there are any.
- `max`: How many avatars show before the rest are counted.
- `total`: How many there are in all, where the list is a part.
- `othersLabel`: Says the people not shown.

API: [CivicAvatarGroup](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicAvatarGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to reach Invite Kim, then activate the same control to remove the invitation.
- **Screen readers.** Compare the group’s name or count with the names listed beneath it. The list includes everyone, including anyone represented by an overflow count.
- **Direction and type.** Check which edge holds the overflow count in RTL. The written names can wrap at larger text sizes.
