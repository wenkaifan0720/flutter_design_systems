// 0.1.1's additions, as laws: a switch row among a form's fields stands its
// words on the labels' edge and its switch on the fields' end with
// `contentPadding: EdgeInsets.zero` (a list row's inset otherwise); a radio
// group's `secondaryOf` stands at each row's end, the row's to press and
// heard by its words alone.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';
import 'support/host.dart';

/// The rect of the words that read [lower], whatever their case.
Rect wordsRect(WidgetTester tester, String lower) => tester.getRect(
  find
      .byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().toLowerCase() == lower,
      )
      .first,
);

/// A field over a switch row and a checkbox row; the field's controller is
/// disposed when the test ends.
Widget _form({EdgeInsetsGeometry? padding}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    LacquerTextField(labelText: 'Title', controller: _controller()),
    const SizedBox(height: LacquerSpacing.large),
    LacquerSwitchListTile(
      title: const Text('Finished'),
      subtitle: const Text('Read to the end'),
      contentPadding: padding,
      value: false,
      onChanged: (_) {},
    ),
    LacquerCheckboxListTile(
      title: const Text('Lent out'),
      contentPadding: padding,
      value: false,
      onChanged: (_) {},
    ),
  ],
);

TextEditingController _controller() {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  setUpAll(loadLacquerFonts);

  for (final direction in TextDirection.values) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('a switch row with no content padding lines up with a '
          'form\'s fields at ${width.toInt()}, ${direction.name}', (
        tester,
      ) async {
        await pumpLacquer(
          tester,
          _form(padding: EdgeInsets.zero),
          width: width,
          direction: direction,
        );
        final ltr = direction == TextDirection.ltr;
        final label = wordsRect(tester, 'title');
        final field = rectOf(tester, find.byType(LacquerTextField));
        for (final (words, face) in [
          ('finished', find.byType(LacquerSwitchIndicator)),
          ('lent out', find.byType(LacquerCheckIndicator)),
        ]) {
          final row = wordsRect(tester, words);
          final mark = rectOf(tester, face);
          expect(
            ltr ? row.left : row.right,
            moreOrLessEquals(ltr ? label.left : label.right, epsilon: 0.5),
            reason: '$words starts on the label\'s edge',
          );
          expect(
            ltr ? mark.right : mark.left,
            moreOrLessEquals(ltr ? field.right : field.left, epsilon: 0.5),
            reason: '$words\' mark ends on the field\'s end',
          );
        }
      });
    }
  }

  testWidgets('a switch row keeps a list row\'s inset by default', (
    tester,
  ) async {
    await pumpLacquer(tester, _form());
    final label = wordsRect(tester, 'title');
    final field = rectOf(tester, find.byType(LacquerTextField));
    expect(wordsRect(tester, 'finished').left - label.left, closeTo(14, 0.5));
    expect(
      field.right - rectOf(tester, find.byType(LacquerSwitchIndicator)).right,
      closeTo(14, 0.5),
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets('a radio group stands each secondary at its row\'s end, '
        '${direction.name}', (tester) async {
      String? chosen = 'Noire';
      await pumpLacquer(
        tester,
        StatefulBuilder(
          builder: (context, setState) => LacquerRadioGroup<String>(
            semanticLabel: 'Lacquer',
            options: const ['Noire', 'Rouge'],
            groupValue: chosen,
            labelOf: (o) => o,
            secondaryOf: (o) =>
                SizedBox(key: ValueKey('swatch $o'), width: 40, height: 16),
            onChanged: (o) => setState(() => chosen = o),
          ),
        ),
        direction: direction,
      );
      final ltr = direction == TextDirection.ltr;
      final group = rectOf(tester, find.byType(LacquerRadioGroup<String>));
      for (final o in ['Noire', 'Rouge']) {
        final swatch = rectOf(tester, find.byKey(ValueKey('swatch $o')));
        final words = rectOf(tester, find.text(o));
        expect(
          ltr ? swatch.right : swatch.left,
          moreOrLessEquals(ltr ? group.right : group.left, epsilon: 0.5),
        );
        expect(swatch.center.dy, moreOrLessEquals(words.center.dy, epsilon: 1));
      }
      // The secondary is the row's to press.
      await tester.tap(find.byKey(const ValueKey('swatch Rouge')));
      await tester.pumpAndSettle();
      expect(chosen, 'Rouge');
      // A screen reader hears the row by its words alone.
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('Rouge')),
        matchesSemantics(
          label: 'Rouge',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });
  }

  testWidgets('a radio group with no secondary stands as before', (
    tester,
  ) async {
    await pumpLacquer(
      tester,
      LacquerRadioGroup<String>(
        options: const ['Noire', 'Rouge'],
        groupValue: 'Noire',
        labelOf: (o) => o,
        onChanged: (_) {},
      ),
    );
    final face = rectOf(tester, find.byType(LacquerRadioIndicator));
    final words = rectOf(tester, find.text('Noire'));
    expect(words.left - face.right, closeTo(LacquerSpacing.medium, 0.5));
  });
}
