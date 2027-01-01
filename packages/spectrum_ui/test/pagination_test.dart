// What leads nowhere in a page switcher is as pale as a button that is off.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void main() {
  final colors = SpectrumThemeData.light().colors;
  List<Color?> arrows(WidgetTester tester) => [
    for (final icon in tester.widgetList<SpectrumIcon>(
      find.byType(SpectrumIcon),
    ))
      icon.color,
  ];

  testWidgets('the arrow past the first or the last page is off', (
    tester,
  ) async {
    for (final (page, ink) in [
      (0, [colors.disabled, colors.subdued]),
      (1, [colors.subdued, colors.subdued]),
      (2, [colors.subdued, colors.disabled]),
    ]) {
      await show(
        tester,
        SpectrumPagination(page: page, pageCount: 3, onChanged: (_) {}),
      );
      expect(arrows(tester), ink, reason: 'page $page');
    }
  });

  testWidgets('one that is off is pale, the open page too', (tester) async {
    await show(
      tester,
      const SpectrumPagination(page: 1, pageCount: 3, onChanged: null),
    );
    expect(arrows(tester), everyElement(colors.disabled));
    for (final number in ['1', '2', '3']) {
      expect(
        DefaultTextStyle.of(tester.element(find.text(number))).style.color,
        colors.disabled,
        reason: number,
      );
    }
  });
}
