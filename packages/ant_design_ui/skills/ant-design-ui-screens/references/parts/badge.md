# Count badge: `AntBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`AntTag`](tag.md) for a word.
- [`AntStatistic`](stat-tile.md) for a figure that matters by itself.

## How it is made

`AntBadge(…)`

- `required int count`: The number.
- `int overflowCount = 99`: The highest number shown; for more, a plus follows it.
- `bool showZero = false`: Whether 0 is shown.
- `AntSize size = AntSize.middle`: The size of the number on a desktop: 14 high for `AntSize.small`, else 20.
- `AntHue? hue`: The colour, instead of red or that of `status`.
- `String? semanticLabel`: The name for a screen reader, instead of the number.
- `Widget? child`: The widget with the badge on its corner.

`AntBadge.dot(…)`: A dot, shown while `shows` is true. Also takes `bool shows = true`. Without `count`, `overflowCount`, `showZero`, `size`.

`AntBadge.status(…)`: A dot in the colour of `status`, with a `label` beside it. Also takes `required AntStatus status`, `Widget? label`. Without `count`, `overflowCount`, `showZero`, `size`, `child`.

## Its pieces

`AntHue`: `red`, `volcano`, `orange`, `gold`, `yellow`, `lime`, `green`, `cyan`, `blue`, `geekblue`, `purple`, `magenta`

`AntSize`: `small`, `middle`, `large`

`AntStatus`: `neutral`, `processing`, `success`, `warning`, `error`

Used with it: [`AntButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 8),
        AntBadge(count: unread, semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
