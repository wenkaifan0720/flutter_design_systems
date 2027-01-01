// The list of a combobox, of a field with tags and of a mentions field opens and closes with a movement, as a select's.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => CivicApp(home: home),
  parts: {
    'a combobox': () => CivicCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => CivicMultiSelect<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
    'a mentions field': () {
      final comment = RawMentionsController();
      addTearDown(comment.dispose);
      return CivicMentions(
        triggers: const [
          RawMentionTrigger(
            '@',
            label: 'People',
            options: [RawMentionOption('@Ada Lovelace')],
          ),
        ],
        child: CivicTextArea(labelText: 'Comment', controller: comment),
      );
    },
  },
  typed: const {'a mentions field': '@'},
);
