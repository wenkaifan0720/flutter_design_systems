// The list of a combobox, of a field with tags and of a mentions field opens and closes with a movement, as a select's.
// Hologram's shader builds it up, which a test doesn't have: the list's animation says how far it is.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

void main() {
  final fields = {
    'a combobox': () => HologramCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => HologramTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
    'a mentions field': () {
      final comment = RawMentionsController();
      addTearDown(comment.dispose);
      return HologramMentions(
        triggers: const [
          RawMentionTrigger(
            '@',
            label: 'People',
            options: [RawMentionOption('@Ada Lovelace')],
          ),
        ],
        child: HologramTextField(labelText: 'Comment', controller: comment),
      );
    },
  };
  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('$name builds its list up, and takes it down', (tester) async {
      await tester.pumpWidget(HologramApp(home: Center(child: field())));
      await tester.pumpAndSettle();
      double built() => tester
          .widget<HologramPanel>(find.byType(HologramPanel).first)
          .animation!
          .value;
      Future<void> onItsWay() async {
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        expect(built(), allOf(greaterThan(0), lessThan(1)));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byType(EditableText));
      if (name == 'a mentions field') {
        await tester.enterText(find.byType(EditableText), '@');
      }
      await onItsWay();
      expect(built(), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await onItsWay();
      expect(find.byType(HologramPanel), findsNothing);
    });
  }
}
