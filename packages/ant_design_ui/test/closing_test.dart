// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => AntApp(home: home),
  parts: {
    'a combobox': () => AntAutoComplete<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => AntMultiSelect<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
    'a mentions field': () {
      final comment = RawMentionsController();
      addTearDown(comment.dispose);
      return AntMentions(
        triggers: const [
          RawMentionTrigger(
            '@',
            label: 'People',
            options: [RawMentionOption('@Ada Lovelace')],
          ),
        ],
        child: AntInput(labelText: 'Comment', controller: comment),
      );
    },
  },
  typed: const {'a mentions field': '@'},
);
