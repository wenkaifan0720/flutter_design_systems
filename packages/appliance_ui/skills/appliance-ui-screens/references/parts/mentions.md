# Mentions: `ApplianceMentions`

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [`ApplianceCombobox`](combobox.md) to choose one value from a list.
- [`ApplianceTagInput`](multi-select.md) to choose several.
- [`ApplianceCommandPalette`](command-palette.md) for commands anywhere in the app.

## How it is made

`ApplianceMentions(…)`

- `required List<RawMentionTrigger> triggers`: The characters that open a list, such as @, and what each list offers.
- `Color Function(RawMention)? colorOf`: The colour of a chosen name; null uses the accent colour.
- `required Widget child`: The text field, or a widget with it.

Used with it: [`ApplianceTextField`](text-area.md).

## Mention a teammate

Type @ and the first letters of a name, then choose one. The line below names the people the comment mentions. Type / to add a due date or to clear the comment.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMentions(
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
          child: ApplianceTextField(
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
