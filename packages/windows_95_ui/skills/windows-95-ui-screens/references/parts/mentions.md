# Mentions: `Win95Mentions`

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [`Win95Combobox`](combobox.md) to choose one value from a list.
- [`Win95TagInput`](multi-select.md) to choose several.
- [`showWin95CommandPalette`](command-palette.md) for commands anywhere in the app.

## How it is made

`Win95Mentions(…)`

- `required List<RawMentionTrigger> triggers`: The signs, each with what it offers.
- `required Widget child`: The field, such as a `Win95TextField`.

## Its pieces

`RawMentionTrigger(sign, …)`: A sign that opens a list when it is typed at the start of a word, such as "@" for people.

- `String sign`: The sign.
- `String? label`: The name of the list, such as "People"; null for none.
- `List<RawMentionOption> options = const []`: The items, when there is no `search`.
- `RawOptionSearch<RawMentionOption>? search`: Finds the items for the text after the sign; null uses `options`.
- `Duration? debounceDuration`: How long the user must stop typing before the search runs; null searches at every change.

Has to be true: `sign != ''`.

Used with it: [`Win95TextField`](text-field.md).

## Mention a teammate

Type @ and the first letters of a name, then choose one. The line below names the people the comment mentions. Type / to add a due date or to clear the comment.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class MentionTeammate extends StatefulWidget {
  const MentionTeammate({super.key});
  @override
  State<MentionTeammate> createState() => _MentionTeammateState();
}

class _MentionTeammateState extends State<MentionTeammate> {
  static const team = ['Ada Moss', 'Ben Okafor', 'Chloe Park'];

  final comment = RawMentionsController();

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Win95Mentions(
          triggers: [
            RawMentionTrigger(
              '@',
              label: 'People',
              options: [
                for (final name in team)
                  RawMentionOption('@$name', title: name, value: name),
              ],
            ),
            RawMentionTrigger(
              '/',
              label: 'Add',
              options: [
                const RawMentionOption('Friday', title: 'Due on Friday'),
                RawMentionOption.action(
                  'Clear the comment',
                  onSelected: comment.clear,
                ),
              ],
            ),
          ],
          child: Win95TextField(
            minLines: 2,
            maxLines: 4,
            labelText: 'Comment',
            hintText: 'Type @ or /',
            controller: comment,
          ),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: comment,
          builder: (context, _) {
            final names = [
              for (final mention in comment.mentions)
                if (mention.value case final String name) name,
            ];
            return Text(
              names.isEmpty
                  ? 'Nobody is mentioned'
                  : 'Mentioned: ${names.join(', ')}',
            );
          },
        ),
      ],
    ),
  );
}
```
