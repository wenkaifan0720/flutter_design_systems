// What stands beside text grows with it: a count, and the small button in a field.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/parts/field.dart';

import 'support.dart';

void main() {
  Size sizeOf(WidgetTester tester, Type part) => tester.getSize(
    find
        .descendant(
          of: find.byType(part),
          matching: find.byType(SpectrumSurface),
        )
        .last,
  );

  testWidgets('a count grows with the text', (tester) async {
    final sizes = <double>[];
    for (final scale in [1.0, 2.0]) {
      await show(
        tester,
        const Wrap(
          children: [Text('Field guide'), SpectrumNotificationBadge(count: 2)],
        ),
        scale: scale,
      );
      sizes.add(sizeOf(tester, SpectrumNotificationBadge).height);
    }
    expect(sizes.last, moreOrLessEquals(sizes.first * 2, epsilon: 0.1));
  });

  testWidgets('a count on an icon keeps its place on it', (tester) async {
    final places = <double>[];
    for (final scale in [1.0, 2.0]) {
      await show(
        tester,
        const SpectrumNotificationBadge(
          count: 2,
          child: SpectrumIcon(SpectrumIcons.bell),
        ),
        scale: scale,
      );
      final icon = tester.getRect(find.byType(SpectrumIcon));
      final count = tester.getRect(
        find
            .ancestor(
              of: find.text('2'),
              matching: find.byType(SpectrumSurface),
            )
            .first,
      );
      places.add((icon.right - count.left) / icon.width);
    }
    expect(places.last, moreOrLessEquals(places.first, epsilon: 0.05));
  });

  testWidgets('the button in a field grows with the text', (tester) async {
    const entry = Key('number');
    final shares = <double>[];
    for (final scale in [1.0, 2.0]) {
      await show(
        tester,
        SpectrumNumberField(
          key: entry,
          labelText: 'Copies',
          value: 2,
          onChanged: (_) {},
        ),
        scale: scale,
      );
      final field = tester.getSize(find.byType(SpectrumFieldShell)).height;
      final button = tester
          .getSize(
            find
                .descendant(
                  of: find.byType(SpectrumFieldKey),
                  matching: find.byType(SpectrumSurface),
                )
                .first,
          )
          .height;
      shares.add(button / field);
      // About as far from the field's edge as before.
      expect(field - button, inInclusiveRange(11.9, 16));
    }
    expect(shares.last, greaterThan(shares.first));
  });
}
