import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _quiet = Key('quiet'), _loud = Key('loud'), _slider = Key('slider');

void main() {
  late List<double> heard;
  setUp(() => heard = []);

  Future<void> show(
    WidgetTester t, {
    Widget? least = const Icon(CupertinoIcons.speaker_1, key: _quiet),
    Widget? most = const Icon(CupertinoIcons.speaker_3, key: _loud),
    double value = .5,
    double min = 0,
    double max = 1,
    double? step,
    double? altStep,
    List<GlassSliderTick>? ticks,
    Axis axis = Axis.horizontal,
    TextDirection way = TextDirection.ltr,
    TextScaler text = TextScaler.noScaling,
    bool on = true,
  }) async {
    var now = value;
    await t.pumpWidget(
      GlassApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: text),
          child: Directionality(textDirection: way, child: child!),
        ),
        home: Center(
          child: SizedBox(
            width: 322,
            height: axis == Axis.vertical ? 300 : null,
            child: StatefulBuilder(
              builder: (context, set) => GlassSlider(
                key: _slider,
                value: now,
                min: min,
                max: max,
                step: step,
                altStep: altStep,
                ticks: ticks,
                axis: axis,
                minIcon: least,
                maxIcon: most,
                semanticLabel: 'Volume',
                autofocus: true,
                onChanged: on
                    ? (v) {
                        heard.add(v);
                        set(() => now = v);
                      }
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Rect line(WidgetTester t) => t.getRect(
    find
        .descendant(
          of: find.byKey(_slider),
          matching: find.byWidgetPredicate((w) => w is CustomPaint),
        )
        .first,
  );
  final phone = TargetPlatformVariant.only(TargetPlatform.iOS),
      mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  group('the pictures at its ends', () {
    for (final way in TextDirection.values) {
      testWidgets(
        'stand before and after the line, 8 from it, in its middle, ${way.name}',
        (t) async {
          await show(t, way: way);
          final room = t.getRect(find.byKey(_slider)),
              least = t.getRect(find.byKey(_quiet)),
              most = t.getRect(find.byKey(_loud)),
              rtl = way == TextDirection.rtl,
              left = rtl ? most : least,
              right = rtl ? least : most;
          expect(left.left, room.left);
          expect(right.right, room.right);
          expect(line(t).left - left.right, 8);
          expect(right.left - line(t).right, 8);
          expect(left.size, const Size.square(17));
          expect(left.center.dy, line(t).center.dy);
          expect(right.center.dy, line(t).center.dy);
        },
        variant: phone,
      );
    }

    testWidgets('one alone leaves the other end to the line', (t) async {
      await show(t, least: null);
      expect(line(t).left, t.getRect(find.byKey(_slider)).left);
      expect(t.getRect(find.byKey(_loud)).left - line(t).right, 8);
    }, variant: phone);

    testWidgets('grow with the text', (t) async {
      await show(t, text: const TextScaler.linear(2));
      expect(t.getSize(find.byKey(_quiet)), const Size.square(34));
    }, variant: phone);

    testWidgets('upright the most is over the line, the least under it', (
      t,
    ) async {
      await show(t, axis: Axis.vertical);
      final least = t.getRect(find.byKey(_quiet)),
          most = t.getRect(find.byKey(_loud));
      expect(most.bottom, line(t).top - 8);
      expect(least.top, line(t).bottom + 8);
      expect(most.center.dx, line(t).center.dx);
    }, variant: phone);

    testWidgets(
      'a finger on the line has all of its way, and a tap on one does nothing',
      (t) async {
        await show(t, value: 0);
        for (final at in [_quiet, _loud]) {
          await t.tap(find.byKey(at), warnIfMissed: false);
          await t.pumpAndSettle();
        }
        expect(heard, isEmpty);
        await t.dragFrom(
          line(t).centerLeft + const Offset(14, 0),
          Offset(line(t).width + 60, 0),
        );
        await t.pumpAndSettle();
        expect(heard.last, 1);
      },
      variant: phone,
    );

    testWidgets('a pointer over one is an arrow', (t) async {
      await show(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: t.getCenter(find.byKey(_quiet)));
      await t.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.basic,
      );
    }, variant: mac);

    testWidgets('a screen reader hears the slider alone', (t) async {
      final semantics = t.ensureSemantics();
      await show(
        t,
        least: const Text('Quiet', key: _quiet),
        most: const Text('Loud', key: _loud),
      );
      expect(find.text('Quiet'), findsOneWidget);
      expect(find.bySemanticsLabel('Quiet'), findsNothing);
      expect(find.bySemanticsLabel('Loud'), findsNothing);
      expect(find.bySemanticsLabel('Volume'), findsOneWidget);
      semantics.dispose();
    }, variant: phone);

    testWidgets(
      'on a Mac they are in the middle of the line, not of it and the names under it',
      (t) async {
        const named = [
          GlassSliderTick(0, label: 'Small'),
          GlassSliderTick(.5, label: 'Medium'),
          GlassSliderTick(1, label: 'Large'),
        ];
        await show(t, least: null, most: null, ticks: named);
        final alone = t.getSize(find.byKey(_slider));
        await show(t, ticks: named);
        expect(t.getSize(find.byKey(_slider)), alone);
        expect(
          t.getCenter(find.byKey(_quiet)).dy,
          moreOrLessEquals(line(t).center.dy, epsilon: .01),
        );
      },
      variant: mac,
    );
  });

  group('an arrow with Option', () {
    Future<void> press(WidgetTester t, LogicalKeyboardKey key) async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await t.sendKeyEvent(key);
      await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await t.pumpAndSettle();
    }

    testWidgets(
      'on a Mac goes by altStep, between two steps too, and one alone by step',
      (t) async {
        await show(t, value: 50, max: 100, step: 10, altStep: 1);
        await press(t, LogicalKeyboardKey.arrowRight);
        await press(t, LogicalKeyboardKey.arrowUp);
        await press(t, LogicalKeyboardKey.arrowUp);
        await press(t, LogicalKeyboardKey.arrowLeft);
        expect(heard, [51, 52, 53, 52]);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pumpAndSettle();
        expect(heard.last, 60);
      },
      variant: mac,
    );

    testWidgets('ends at the ends of the line', (t) async {
      await show(t, value: 95, max: 100, altStep: 7);
      await press(t, LogicalKeyboardKey.arrowRight);
      await press(t, LogicalKeyboardKey.arrowRight);
      expect(heard, [100]);
    }, variant: mac);

    testWidgets('right to left goes the other way', (t) async {
      await show(t, value: 50, max: 100, altStep: 7, way: TextDirection.rtl);
      await press(t, LogicalKeyboardKey.arrowLeft);
      expect(heard, [57]);
    }, variant: mac);

    testWidgets('does nothing without altStep', (t) async {
      await show(t, value: 50, max: 100);
      await press(t, LogicalKeyboardKey.arrowRight);
      expect(heard, isEmpty);
    }, variant: mac);

    testWidgets('elsewhere it is the system’s, as a browser’s way back', (
      t,
    ) async {
      await show(t, value: 50, max: 100, altStep: 7);
      await press(t, LogicalKeyboardKey.arrowRight);
      expect(heard, isEmpty);
    }, variant: const TargetPlatformVariant({.windows, .linux, .iOS}));
  });
}
