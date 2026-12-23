// The gallery's part that shows device by input: what the parts were last used with, and what they are shown as.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/input.dart';

void main() {
  Future<void> show(WidgetTester t) async {
    t.view
      ..physicalSize = const Size(1000, 700)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => const GlassHost(
          brightness: Brightness.light,
          color: Color(0xFFFFFFFF),
          child: InputTrial(
            brightness: Brightness.light,
            kind: GlassKind.regular,
            icon: SizedBox.square(dimension: 20),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
  }

  Finder says(String words) => find.textContaining(words, findRichText: true);

  testWidgets('it names what a part was last used with', (t) async {
    await show(t);
    expect(says('Try the parts'), findsOneWidget);
    final button = find.widgetWithText(GlassButton, 'Directions');
    for (final (kind, name) in const [
      (PointerDeviceKind.mouse, 'Mouse or trackpad. '),
      (PointerDeviceKind.touch, 'Finger. '),
      (PointerDeviceKind.stylus, 'Pencil. '),
    ]) {
      await t.tap(button, kind: kind);
      await t.pump(const Duration(seconds: 1));
      expect(says(name), findsOneWidget);
    }
    // Tab goes on from the part that was pressed, not from the top of the page.
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump();
    expect(says('Keyboard. '), findsOneWidget);
    expect(
      Focus.of(t.element(find.text('Directions'))).hasPrimaryFocus,
      isTrue,
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the parts take the sizes of the device they are shown as', (
    t,
  ) async {
    await show(t);
    double high() =>
        t.getSize(find.widgetWithText(GlassButton, 'Directions')).height;
    Future<void> as(String device) async {
      await t.tap(find.text(device).hitTestable().first);
      await t.pump(const Duration(seconds: 1));
    }

    final here = high();
    await as('iPhone, iPad');
    final touch = high();
    await as('Mac');
    expect(high(), lessThan(touch));
    expect(high(), here);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
