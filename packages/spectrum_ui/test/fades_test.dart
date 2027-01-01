// A figure or an icon takes its next colour with the ground under it: white words on white can't be read.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/icons/icons.dart';

import 'support.dart';

void main() {
  testWidgets("a chosen day's number turns with the ground under it", (
    tester,
  ) async {
    var day = DateTime(2026, 11, 12);
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => SizedBox(
          width: 340,
          child: SpectrumCalendar(
            selectedDate: day,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 11, 30),
            onDateChanged: (to) => set(() => day = to),
          ),
        ),
      ),
    );
    Color ink() =>
        DefaultTextStyle.of(tester.element(find.text('19'))).style.color!;
    final before = ink();
    await tester.tap(find.text('19'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final between = ink();
    await tester.pump(const Duration(seconds: 1));
    final after = ink();
    expect(after, isNot(before));
    expect(between, isNot(before));
    expect(between, isNot(after));
    await tester.tap(find.text('18'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(ink(), isNot(before), reason: 'it goes back as it came');
  });

  testWidgets('the icon of a button that turns on turns with its ground', (
    tester,
  ) async {
    Future<void> put({required bool on}) => show(
      tester,
      settle: !on,
      SpectrumToggleButton.icon(
        key: const Key('bold'),
        icon: const SpectrumIcon(SpectrumIcons.bell),
        semanticLabel: 'Bold',
        isSelected: on,
        onChanged: (_) {},
      ),
    );
    Color ink() =>
        IconTheme.of(tester.element(find.byType(SpectrumIcon))).color!;
    await put(on: false);
    await tester.pumpAndSettle();
    final off = ink();
    await put(on: true);
    await tester.pump(const Duration(milliseconds: 60));
    final between = ink();
    await tester.pumpAndSettle();
    final on = ink();
    expect(on, isNot(off));
    expect(between, isNot(on));
    expect(between, isNot(off));
  });

  testWidgets('a check mark grows as it comes and shrinks as it goes', (
    tester,
  ) async {
    Future<void> put({required bool on}) => show(
      tester,
      settle: false,
      SpectrumCheckbox(value: on, onChanged: (_) {}, semanticLabel: 'Receipt'),
    );
    final mark = find.byType(SpectrumMark);
    await put(on: true);
    await tester.pumpAndSettle();
    final whole = tester.getRect(mark).width;
    for (final on in [false, true]) {
      await put(on: on);
      await tester.pump(const Duration(milliseconds: 65));
      expect(tester.getRect(mark).width, inExclusiveRange(1, whole - 1));
      await tester.pumpAndSettle();
      expect(mark, on ? findsOneWidget : findsNothing);
    }
  });
}
