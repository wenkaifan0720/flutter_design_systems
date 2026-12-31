# Mentions: `FrostedMentions`

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [`FrostedCombobox`](combobox.md) to choose one value from a list.
- [`FrostedMultiSelect`](multi-select.md) to choose several.
- [`FrostedCommand`](command-palette.md) for commands anywhere in the app.

## How it is made

`FrostedMentions(…)`

- `required List<RawMentionTrigger> triggers`: The characters that open a list, such as @, and what each list offers.
- `FrostedHue Function(RawMention)? hueOf`: The colour of a mention; null uses a blue.
- `required Widget child`: The text field, or what contains it.

## Its pieces

`FrostedHue(…)`

- `required Color a`: The first colour of the gradient.
- `required Color b`: The second colour of the gradient.
- `required Color foreground`: The colour of text on `tint`.
- `required Color foregroundDeep`: The colour of text on the gradient itself.
- `required Color tint`: The pale background.
- `required Color tintSolid`: A stronger background, for an avatar or the dot of a legend.
- `required Color edge`: The thin line round a surface in this hue.
- `Color? foregroundQuiet`: The colour of secondary text on `tint`; null uses `foreground` at 72%.
- `Color? foregroundNote`: The colour of a note on `tint`; null uses `foreground` at 80%.

`FrostedHue.turned(…)`: A pastel hue at `degrees` on the colour wheel, for a palette that names no hues of its own. Also takes `double degrees`, `double saturation`, `required bool dark`. Without `a`, `b`, `foreground`, `foregroundDeep`, `tint`, `tintSolid`, `edge`, `foregroundQuiet`, `foregroundNote`.

Used with it: [`FrostedTextArea`](text-area.md).

## Mention a teammate

Type @ and the first letters of a name, then choose one. The line below names the people the comment mentions. Type / to add a due date or to clear the comment.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedMentions(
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
          child: FrostedTextArea(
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
