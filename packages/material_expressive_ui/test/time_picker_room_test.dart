// A time picker with no layout of its own, in a landscape window, sets its
// dial beside the fields only when the box it is given holds both; in a
// narrower box the dial stands under them, as in portrait. It was laid beside
// them whatever the box and panned, so a 440 px column cut the dial: the
// hours at the end edge in LTR, the chosen 9 at the start in RTL.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

final ExpressiveThemeData _theme = ExpressiveThemeData.baseline(
  Brightness.light,
);

Future<ExpressiveTimePickerController> _show(
  WidgetTester tester,
  double width,
  TextDirection direction,
) async {
  tester.view
    ..physicalSize = const Size(900, 700)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final time = ExpressiveTimePickerController(hour: 9, minute: 30);
  addTearDown(time.dispose);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xff000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => ExpressiveHost(
        theme: _theme,
        brightness: Brightness.light,
        child: child!,
      ),
      home: Directionality(
        textDirection: direction,
        child: Center(
          child: SizedBox(
            key: const ValueKey('box'),
            width: width,
            child: SingleChildScrollView(
              child: ExpressiveTimePicker(controller: time),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return time;
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('in a landscape window a narrow box stands the whole dial '
        'under the fields (${direction.name})', (tester) async {
      await _show(tester, 440, direction);
      final box = tester.getRect(find.byKey(const ValueKey('box')));
      // Every hour on the dial stands inside the box, the chosen 9 too.
      for (final hour in ['12', '3', '6', '9']) {
        final at = tester.getRect(find.text(hour).last);
        expect(
          box.contains(at.topLeft) && box.contains(at.bottomRight),
          isTrue,
          reason: '$hour at $at, box $box',
        );
      }
      // The fields stand above the dial.
      expect(
        tester.getRect(find.text('09').first).bottom,
        lessThan(tester.getRect(find.text('12').last).top),
      );
    });

    testWidgets('in a landscape window a wide box sets the dial beside the '
        'fields (${direction.name})', (tester) async {
      await _show(tester, 700, direction);
      final field = tester.getRect(find.text('09').first);
      final noon = tester.getRect(find.text('12').last);
      expect(field.bottom, greaterThan(noon.top));
      expect(
        direction == TextDirection.ltr
            ? field.right < noon.left
            : field.left > noon.right,
        isTrue,
      );
    });
  }
}
