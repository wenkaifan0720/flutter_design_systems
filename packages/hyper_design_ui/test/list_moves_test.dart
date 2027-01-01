// The list of a combobox, of a field with tags and of a mentions field opens and closes with a movement, as a select's.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => HyperApp(home: home),
  parts: {
    'a combobox': () => HyperCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
      displayStringForOption: (o) => o,
    ),
    'a field with tags': () => HyperTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
    'a mentions field': () {
      final comment = RawMentionsController();
      addTearDown(comment.dispose);
      return HyperMentions(
        triggers: const [
          RawMentionTrigger(
            '@',
            label: 'People',
            options: [RawMentionOption('@Ada Lovelace')],
          ),
        ],
        child: HyperTextField(labelText: 'Comment', controller: comment),
      );
    },
  },
  typed: const {'a mentions field': '@'},
);
