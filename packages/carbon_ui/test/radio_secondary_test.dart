// CarbonRadioGroup.secondaryOf puts a widget after an option's words, as
// RadioListTile.secondary does: a palette's swatches beside its name. It
// stands after the words, on their line, and only shows: a screen reader
// still hears one choice of the group, named by its words. A null return
// shows nothing. The group had taken only words, so a palette picker was
// six list rows with dots of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

const _inks = ['Blue', 'Sepia', 'Plain'];

Widget _group(String chosen, ValueChanged<String> choose) =>
    CarbonRadioGroup<String>(
      options: _inks,
      groupValue: chosen,
      labelOf: (v) => v,
      onChanged: choose,
      semanticLabel: 'Ink',
      secondaryOf: (v) => v == 'Plain'
          ? null
          : Semantics(
              label: 'swatch',
              child: SizedBox(
                key: ValueKey('swatch $v'),
                width: 16,
                height: 16,
              ),
            ),
    );

void main() {
  for (final direction in TextDirection.values) {
    testWidgets("${direction.name}: a swatch stands after its option's words", (
      tester,
    ) async {
      await pumpCarbon(tester, _group('Blue', (_) {}), direction: direction);
      final rtl = direction == TextDirection.rtl;
      for (final ink in ['Blue', 'Sepia']) {
        final words = tester.getRect(find.text(ink));
        final swatch = tester.getRect(find.byKey(ValueKey('swatch $ink')));
        if (rtl) {
          expect(swatch.right, lessThanOrEqualTo(words.left));
        } else {
          expect(swatch.left, greaterThanOrEqualTo(words.right));
        }
        expect(swatch.center.dy, moreOrLessEquals(words.center.dy, epsilon: 2));
      }
      expect(find.byKey(const ValueKey('swatch Plain')), findsNothing);
    });
  }

  testWidgets('a screen reader hears one choice named by its words', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var chosen = 'Blue';
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => _group(chosen, (v) => set(() => chosen = v)),
      ),
    );
    for (final ink in _inks) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(ink)),
        isSemantics(
          label: ink,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: ink == chosen,
        ),
      );
    }
    expect(find.bySemanticsLabel('swatch'), findsNothing);
    // A press on the swatch chooses its row.
    await tester.tap(find.byKey(const ValueKey('swatch Sepia')));
    await tester.pumpAndSettle();
    expect(chosen, 'Sepia');
    handle.dispose();
  });
}
