# Mentions

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox.md) to choose one value from a list.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) to choose several.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette.md) for commands anywhere in the app.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/cupertino.md).

## Mention a teammate

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntMentions(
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
          child: AntInput(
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
  const AntApp(
    home: Center(child: MentionTeammate()),
  ),
);
```

## Parameters

- `triggers`: The characters that open a list, such as @, and what each list offers.
- `child`: The widget with the text field.

API: [AntMentions](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMentions-class.html)

## Shared behaviour

- **Keyboard and focus.** The caret stays in the field. The arrow keys move through the list, Enter or Tab chooses, and Escape closes it for this word.
- **Editing.** A mention is one piece: one Backspace deletes it, and the caret never stops inside it.
- **Screen readers.** The list says how many choices there are, and each one is read as the arrow keys reach it.
- **Direction and type.** The list opens at the line of the caret, on the side the text comes from, and above the line when there is no room below.
