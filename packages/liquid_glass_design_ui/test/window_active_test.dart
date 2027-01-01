import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A Mac's window that isn't in use is calm: its controls lose the accent.
void main() {
  final box = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_BoxPainter',
  );
  const calm = Color(0x24000000);

  Widget app(
    Widget child, {
    bool? active,
    GlassDevice device = GlassDevice.desktop,
  }) => GlassApp(
    windowActive: active,
    device: device,
    brightness: Brightness.light,
    home: Center(child: child),
  );

  final check = GlassCheckbox(
    value: true,
    label: const Text('Remind me'),
    onChanged: (_) {},
  );

  Future<void> leave(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pumpAndSettle();
  }

  Future<void> comeBack(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
  }

  testWidgets(
    'on a Mac the app finds out by itself whether its window is in use',
    (t) async {
      addTearDown(
        () =>
            t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await t.pumpWidget(app(check));
      expect(box, isNot(paints..rrect(color: calm)));
      await leave(t);
      expect(box, paints..rrect(color: calm));
      await comeBack(t);
      expect(box, isNot(paints..rrect(color: calm)));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Windows and Linux keep the colours, whatever they tell of the window',
    (t) async {
      addTearDown(
        () =>
            t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await t.pumpWidget(app(check));
      await leave(t);
      expect(box, isNot(paints..rrect(color: calm)));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets(
    "an app's own answer comes first, and a phone's design keeps its colours",
    (t) async {
      await t.pumpWidget(app(check, active: false));
      expect(box, paints..rrect(color: calm));
      await t.pumpWidget(app(check, active: false, device: GlassDevice.mobile));
      await t.pumpAndSettle();
      expect(box, isNot(paints..rrect(color: calm)));
      addTearDown(
        () =>
            t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await t.pumpWidget(app(check, active: true));
      await leave(t);
      expect(box, isNot(paints..rrect(color: calm)));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );
}
