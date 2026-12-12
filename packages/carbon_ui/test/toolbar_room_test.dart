// A toolbar wider than its room scrolls along it, with no scrollbar, rather
// than run off it; the control a key lands on comes into view.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _words = {
  TextDirection.ltr: [
    'Download report',
    'Share with team',
    'Archive order',
    'Print labels',
    'Delete draft',
  ],
  TextDirection.rtl: [
    'تنزيل التقرير',
    'مشاركة مع الفريق',
    'أرشفة الطلب',
    'طباعة الملصقات',
    'حذف المسودة',
  ],
};

Widget _app(TextDirection direction, double scale, Widget child) => CarbonApp(
  builder: (context, route) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: Directionality(textDirection: direction, child: route!),
  ),
  home: Center(child: child),
);

void main() {
  setUpAll(carbonLoadFonts);

  for (final direction in TextDirection.values) {
    final words = _words[direction]!;
    for (final width in const [390.0, 820.0, 1440.0]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('five buttons stay in their room, $width wide at $scale, '
            '${direction.name}', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 844);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(
              direction,
              scale,
              CarbonToolbar(
                semanticLabel: words.first,
                children: [
                  for (final word in words)
                    CarbonButton(onPressed: () {}, child: Text(word)),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final bar = tester.getRect(find.byType(CarbonToolbar));
          expect(bar.width, lessThanOrEqualTo(width));
          expect(
            find.descendant(
              of: find.byType(CarbonToolbar),
              matching: find.byType(RawScrollbar),
            ),
            findsNothing,
          );
          // Tab enters on the first; End and Home go to the last and back.
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          for (final (key, word) in [
            (LogicalKeyboardKey.end, words.last),
            (LogicalKeyboardKey.home, words.first),
          ]) {
            await tester.sendKeyEvent(key);
            await tester.pumpAndSettle();
            final label = tester.getRect(find.text(word));
            expect(
              label.left >= bar.left && label.right <= bar.right,
              isTrue,
              reason: '$word at $label in $bar',
            );
          }
        }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
      }
    }

    testWidgets('a control that takes the room left over still does, '
        '${direction.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(820, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          direction,
          1,
          CarbonToolbar(
            children: [
              CarbonButton(onPressed: () {}, child: Text(words.first)),
              const Spacer(),
              CarbonButton(onPressed: () {}, child: Text(words.last)),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CarbonToolbar)).width, 820);
    });
  }

  testWidgets('a column taller than its room scrolls down it', (tester) async {
    await tester.pumpWidget(
      _app(
        TextDirection.ltr,
        1,
        SizedBox(
          height: 120,
          child: CarbonToolbar(
            direction: Axis.vertical,
            children: [
              for (final word in _words[TextDirection.ltr]!)
                CarbonButton(onPressed: () {}, child: Text(word)),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(CarbonToolbar)).height, 120);
  });
}
