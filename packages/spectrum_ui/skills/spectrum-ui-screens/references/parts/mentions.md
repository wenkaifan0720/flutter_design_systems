# Mentions: `SpectrumMentions`

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [`SpectrumComboBox`](combobox.md) to choose one value from a list.
- [`SpectrumTagInput`](multi-select.md) to choose several.
- [`showSpectrumCommandPalette`](command-palette.md) for commands anywhere in the app.

## How it is made

`SpectrumMentions(…)`

- `required List<RawMentionTrigger> triggers`: The characters that open a list, such as @, and what each list offers.
- `SpectrumHue? Function(RawMention)? hueOf`: The colour of an inserted name; grey when null.
- `required Widget child`: The widget with the text field.

## Its pieces

`RawMention(…)`: A mention in a text, such as "@Ada Lovelace".

- `required int start`: Where it begins in the text.
- `required String text`: The text of the mention, such as "@Ada Lovelace".
- `Object? value`: What it stands for in your app (`RawMentionOption.value`).
- `String? sign`: The sign that opened its list (`RawMentionTrigger.sign`).

`RawMentionTrigger(sign, …)`: A sign that opens a list when it is typed at the start of a word, such as "@" for people.

- `String sign`: The sign.
- `String? label`: The name of the list, such as "People"; null for none.
- `List<RawMentionOption> options = const []`: The items, when there is no `search`.
- `RawOptionSearch<RawMentionOption>? search`: Finds the items for the text after the sign; null uses `options`.
- `Duration? debounceDuration`: How long the user must stop typing before the search runs; null searches at every change.

Has to be true: `sign != ''`.

`SpectrumHue`: `blue`, `brown`, `celery`, `chartreuse`, `cinnamon`, `cyan`, `fuchsia`, `green`, `indigo`, `magenta`, `orange`, `pink`, `purple`, `red`, `seafoam`, `silver`, `turquoise`, `yellow`

Used with it: [`SpectrumTextField`](text-field.md).

## Mention a teammate

Type @ and the first letters of a name, then choose one. The line below names the people the comment mentions. Type / to add a due date or to clear the comment.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMentions(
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
          child: SpectrumTextField(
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
