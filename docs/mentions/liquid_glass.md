# Mentions in Liquid Glass

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/liquid_glass.md) to choose one value from a list.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/liquid_glass.md) to choose several.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/liquid_glass.md) for commands anywhere in the app.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Mention a teammate

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassMentions(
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
          child: GlassTextField(
            semanticLabel: 'Comment',
            hintText: 'Type @ or /',
            controller: comment,
            fieldStyle: GlassTextFieldStyle.bordered,
            minLines: 2,
            maxLines: 4,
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
  const GlassApp(
    home: Center(child: MentionTeammate()),
  ),
);
```

## Parameters

- `triggers`: The signs people type, and what each one finds: a list, or a search that may take a while.
- `child`: The text field, with a RawMentionsController.

API: [GlassMentions](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMentions-class.html)

## Shared behaviour

- **Keyboard and focus.** The caret stays in the field. The arrow keys move through the list, Enter or Tab chooses, and Escape closes it for this word.
- **Editing.** A mention is one piece: one Backspace deletes it, and the caret never stops inside it.
- **Screen readers.** The list says how many choices there are, and each one is read as the arrow keys reach it.
- **Direction and type.** The list opens at the line of the caret, on the side the text comes from, and above the line when there is no room below.
