# Avatar group: `Fluent2AvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`Fluent2Avatar`](avatar.md) for one person.
- [`Fluent2ListItem`](list-row.md) when people need the names.

## How it is made

`Fluent2AvatarGroup(…)`

- `required List<Fluent2AvatarPerson> people`: The people, in order.
- `int max = 4`: The most avatars to show.
- `double size = 32`: The size of each avatar.
- `Fluent2AvatarGroupLayout layout = Fluent2AvatarGroupLayout.stack`: Whether the avatars overlap.
- `VoidCallback? onPressed`: Called when pressed, to list everyone for example; without it the group is only a picture.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `max >= 1`; `size > 0`.

## Its pieces

`Fluent2AvatarGroupLayout`: `stack`, `spread`

`Fluent2AvatarPerson(name, …)`: A person in a `Fluent2AvatarGroup`.

- `String name`: The person's name, for the initials and for a screen reader.
- `ImageProvider<Object>? image`: The person's picture; the initials when null.
- `String? initials`: The letters to show; taken from `name` when null.

Used with it: [`Fluent2Button`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2AvatarGroup(
            max: 2,
            people: [for (final name in names) Fluent2AvatarPerson(name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
