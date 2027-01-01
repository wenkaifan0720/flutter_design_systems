# Mentions in Northern Lights

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/northern_lights.md) to choose one value from a list.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/northern_lights.md) to choose several.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/northern_lights.md) for commands anywhere in the app.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Mention a teammate

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraMentions(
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
          child: AuroraTextField(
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

void main() => runApp(
  const AuroraApp(
    home: Center(child: MentionTeammate()),
  ),
);
```

## Parameters

- `triggers`: The characters that open a list, such as @, and what each list offers.
- `lightsOf`: The colours of a mention, such as others for people than for commands; null takes the theme's.
- `child`: What has the text field in it.

API: [AuroraMentions](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraMentions-class.html)

## Shared behaviour

- **Keyboard and focus.** The caret stays in the field. The arrow keys move through the list, Enter or Tab chooses, and Escape closes it for this word.
- **Editing.** A mention is one piece: one Backspace deletes it, and the caret never stops inside it.
- **Screen readers.** The list says how many choices there are, and each one is read as the arrow keys reach it.
- **Direction and type.** The list opens at the line of the caret, on the side the text comes from, and above the line when there is no room below.
