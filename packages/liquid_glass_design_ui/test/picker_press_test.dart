import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// What a colour well and a compact date picker show while they are pressed: on a phone and an iPad what Apple's do, on a desktop nothing: a day is
// typed there.
void main() {
  final everywhere = const TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });

  Future<void> show(WidgetTester t, Widget part) async {
    t.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawPlatformScope(
        platform: defaultTargetPlatform,
        child: WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => GlassScope(child: child!),
          home: Center(child: part),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  final desk = () => defaultTargetPlatform == TargetPlatform.macOS;

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('a colour well is half there while pressed, ${kind.name}', (
      t,
    ) async {
      await show(
        t,
        GlassColorWell(value: const Color(0xFF339966), onChanged: (_) {}),
      );
      final well = find.byType(GlassColorWell);
      double left() => t
          .widgetList<Strength>(
            find.descendant(of: well, matching: find.byType(Strength)),
          )
          .fold(1, (all, o) => all * o.strength);
      expect(left(), 1);
      final press = await t.startGesture(t.getCenter(well), kind: kind);
      await t.pump(const Duration(milliseconds: 150));
      expect(left(), desk() ? 1 : .5);
      await press.up();
      await t.pump();
      expect(left(), 1);
      await t.pumpAndSettle();
      expect(find.byType(GlassColorPicker), findsOneWidget);
    }, variant: everywhere);

    for (final look in Brightness.values) {
      testWidgets(
        'a compact date grows faint while pressed and comes back, ${look.name}, ${kind.name}',
        (t) async {
          await show(
            t,
            GlassDatePicker(
              value: DateTime(2027, 3, 14),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
              onChanged: (_) {},
              brightness: look,
            ),
          );
          final day = find.text('Mar 14, 2027');
          double left() => t.widget<Text>(day).style!.color!.a;
          final whole = left();
          final press = await t.startGesture(t.getCenter(day), kind: kind);
          // A finger's press shows once it isn't the start of a scroll.
          await t.pump(const Duration(milliseconds: 150));
          final seen = [left() / whole];
          for (var i = 0; i < 10; i++) {
            await t.pump(const Duration(milliseconds: 50));
            seen.add(left() / whole);
          }
          for (var i = 1; i < seen.length; i++) {
            expect(seen[i], lessThanOrEqualTo(seen[i - 1]));
          }
          expect(
            seen.last,
            moreOrLessEquals(look == Brightness.dark ? .4 : .2, epsilon: .01),
          );
          await press.up();
          await t.pump();
          // The picker is open: the words are in the accent, whole again.
          await t.pumpAndSettle();
          expect(left(), 1);
          expect(find.byType(GlassCalendar), findsOneWidget);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }
  }
}
