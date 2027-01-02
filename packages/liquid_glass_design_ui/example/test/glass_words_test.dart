import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/glass_words.dart';

void main() {
  Future<void> open(
    WidgetTester t, {
    Size size = const Size(402, 874),
    Brightness brightness = Brightness.light,
    RawMotionMode motion = RawMotionMode.full,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await loadGlass();
      await (FontLoader('Plex')
            ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
            ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
          .load();
    });
    final start = t.binding.clock.now();
    final time = DateTime(2027, 1, 1, 9, 41, 59);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => RawMotionScope(
          mode: motion,
          child: GlassWordsPage(
            brightness: brightness,
            now: () => time.add(t.binding.clock.now().difference(start)),
            onClose: () {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  final texts = find.byType(GlassText);
  GlassText clock(WidgetTester t) => t.widget<GlassText>(texts.first);
  GlassSilhouette sign(WidgetTester t) =>
      t.widget<GlassSilhouette>(find.byType(GlassSilhouette));

  Future<void> press(WidgetTester t, String label) async {
    t.semantics.tap(find.semantics.byLabel(label));
    await t.pumpAndSettle(const Duration(milliseconds: 32));
  }

  for (final size in const [Size(320, 640), Size(1440, 900)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'the clock runs and comes to rest, ${brightness.name}, at ${size.width}',
        (t) async {
          final reader = t.ensureSemantics();
          await open(t, size: size, brightness: brightness);
          expect(clock(t).data, '09:41:59');
          expect(clock(t).textAlign, TextAlign.center);
          expect(clock(t).style!.fontFamily, 'Plex');
          expect(clock(t).style!.fontWeight, FontWeight.w600);
          expect(clock(t).style!.fontSize, 120);
          expect(
            clock(t).style!.fontFeatures,
            contains(const FontFeature.tabularFigures()),
          );
          expect(sign(t).value, isTrue);
          expect(texts, findsNWidgets(3));
          expect(t.widget<GlassText>(texts.last).data, contains('\n'));
          expect(
            t.getBottomRight(find.byType(GlassSwitch)).dy,
            lessThanOrEqualTo(size.height),
          );
          await t.pump(const Duration(seconds: 1));
          expect(clock(t).data, '09:42:00');
          await press(t, 'Pause clock');
          expect(sign(t).value, isFalse);
          expect(t.binding.hasScheduledFrame, isFalse);
          await t.pump(const Duration(seconds: 3));
          expect(clock(t).data, '09:42:00');
          expect(t.binding.hasScheduledFrame, isFalse);
          final room = t.getRect(find.byType(GlassBarRoom));
          expect(room.width, lessThanOrEqualTo(760));
          for (final element in texts.evaluate()) {
            final rect = t.getRect(find.byWidget(element.widget));
            expect(rect.left, greaterThanOrEqualTo(room.left));
            expect(rect.right, lessThanOrEqualTo(room.right));
          }
          await t.tap(find.byType(GlassSilhouette));
          await t.pump();
          expect(sign(t).value, isTrue);
          expect(clock(t).data, isNot('09:42:00'));
          await t.pumpWidget(const SizedBox());
          expect(t.takeException(), isNull);
          reader.dispose();
        },
      );
    }
  }

  testWidgets(
    'a tap changes the word in each way and Readability applies to every shape',
    (t) async {
      final reader = t.ensureSemantics();
      await open(t);
      await press(t, 'Pause clock');
      GlassText word() => t.widget<GlassText>(texts.at(1));
      for (final (name, change) in const [
        ('Fade', GlassShapeChange.fade),
        ('At once', GlassShapeChange.none),
        ('Flow', GlassShapeChange.flow),
      ]) {
        await press(t, name);
        final old = word().data;
        await press(t, 'Change word, $old');
        expect(word().data, isNot(old));
        expect(word().change, change);
      }
      await press(t, 'Readability');
      expect(
        t.widgetList<GlassText>(texts).map((w) => w.legibility),
        everyElement(0),
      );
      expect(sign(t).legibility, 0);
      await press(t, 'Dark');
      expect(find.semantics.byLabel('Light'), findsOne);
      await press(t, 'Readability');
      expect(sign(t).legibility, 1);
      expect(t.takeException(), isNull);
      reader.dispose();
    },
  );

  testWidgets('with Reduce Motion the clock changes in one frame', (t) async {
    await open(t, motion: RawMotionMode.reduced);
    await t.pump(const Duration(seconds: 1));
    expect(clock(t).data, '09:42:00');
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(const SizedBox());
  });
}
