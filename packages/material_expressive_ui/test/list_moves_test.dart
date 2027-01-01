// The list of a combobox, of a field with tags and of a mentions field opens and closes with a movement, as a select's.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => ExpressiveApp(home: home),
  parts: {
    'a combobox': () => const ExpressiveCombobox<int>(
      labelText: 'City',
      options: [
        ExpressiveSelectOption(0, 'Lima'),
        ExpressiveSelectOption(1, 'Lisbon'),
        ExpressiveSelectOption(2, 'Oslo'),
      ],
    ),
    'a field with tags': () => ExpressiveMultiSelect<int>(
      labelText: 'Labels',
      options: const [
        ExpressiveSelectOption(0, 'Work'),
        ExpressiveSelectOption(1, 'Home'),
        ExpressiveSelectOption(2, 'Travel'),
      ],
      values: const [],
      onChanged: (_) {},
    ),
    'a mentions field': () {
      final comment = RawMentionsController();
      addTearDown(comment.dispose);
      return ExpressiveMentions(
        triggers: const [
          RawMentionTrigger(
            '@',
            label: 'People',
            options: [RawMentionOption('@Ada Lovelace')],
          ),
        ],
        child: ExpressiveTextArea(
          semanticLabel: 'Comment',
          controller: comment,
        ),
      );
    },
  },
  typed: const {'a mentions field': '@'},
);
