# Mentions: `RetroDesktopMentions`

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [`RetroDesktopCombobox`](combobox.md) to choose one value from a list.

## How it is made

`RetroDesktopMentions(…)`

- `required List<RawMentionTrigger> triggers`: The characters that open a list, such as @, and what each list offers.
- `Color Function(RawMention)? colorOf`: Returns the colour of a chosen one; null takes the accent colour.
- `required Widget child`: What holds the text field.

Used with it: [`RetroDesktopSurface`](page.md), [`RetroDesktopTextArea`](text-area.md).

## Mention a teammate

Type @ and the first letters of a name, then choose one. The line below names the people the comment mentions. Type / to add a due date or to clear the comment.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopMentions(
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
            child: RetroDesktopTextArea(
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
    ),
  );
}
```
