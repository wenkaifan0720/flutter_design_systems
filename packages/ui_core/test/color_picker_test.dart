import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

Set<WidgetState> _area = {};

// The bare reference painter: the colour as a fill, square thumbs, a grey
// track.
Widget _picker(
  RawColorController c, {
  TextDirection direction = TextDirection.ltr,
}) => harness(_view(c), textDirection: direction);

Widget _view(RawColorController c) => Align(
  alignment: Alignment.topLeft,
  child: SizedBox(
    width: 244,
    child: RawColorPicker(
      controller: c,
      showAlpha: true,
      areaHeight: 100,
      areaBuilder: (context, area) => ColoredBox(
        color: area.color.withSaturation(1).withValue(1).toColor(),
      ),
      areaThumbBuilder: (context, area) {
        _area = area.states;
        return const SizedBox(width: 12, height: 12);
      },
      trackBuilder: (context, channel, color) => SizedBox(
        height: 8,
        child: ColoredBox(
          key: ValueKey('track ${channel.name}'),
          color: const Color(0xFFCCCCCC),
        ),
      ),
      thumbBuilder: (context, states) => const SizedBox(width: 12, height: 12),
    ),
  ),
);

late RawColorController _cc;

void main() {
  testWidgets('a gradient in the track turns with the reading direction', (
    tester,
  ) async {
    final color = RawColorController(const Color(0xFFFF0000));
    addTearDown(color.dispose);
    final key = GlobalKey();
    for (final direction in [
      TextDirection.ltr,
      TextDirection.rtl,
      TextDirection.ltr,
    ]) {
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 112,
              child: RepaintBoundary(
                key: key,
                child: RawColorSlider(
                  controller: color,
                  channel: RawColorChannel.hue,
                  thumbSize: const Size(12, 12),
                  trackBuilder: (context, channel, color) => const SizedBox(
                    height: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
                        ),
                      ),
                    ),
                  ),
                  thumbBuilder: (context, states) => const SizedBox(),
                ),
              ),
            ),
          ),
          textDirection: direction,
        ),
      );
      await tester.pumpAndSettle();
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = box.toImageSync();
      final bytes = await tester.runAsync(image.toByteData);
      int lightAt(int x) =>
          bytes!.getUint8((box.size.height ~/ 2 * image.width + x) * 4);
      final isDarkFirst = lightAt(20) < lightAt(90);
      image.dispose();
      expect(isDarkFirst, direction == TextDirection.ltr);
    }
  });

  behaviourContract(
    'RawColorPicker',
    build: (c) => Owned<RawColorController>(
      create: () => _cc = RawColorController(const Color(0xFFFF0000)),
      builder: (context, c) => _view(c),
    ),
    node: () => find.bySemanticsLabel('Saturation and brightness'),
    semantics: isSemantics(
      label: 'Saturation and brightness',
      value: 'Saturation 100%, Brightness 100%',
      isSlider: true,
      isFocusable: true,
      hasIncreaseAction: true,
      hasDecreaseAction: true,
    ),
    noDisabledState:
        'a colour that may not change is a swatch; the look shows one',
    keyboard: (p) async {
      final t = p.tester;
      await p.tabInto();
      await p.key(LogicalKeyboardKey.arrowLeft);
      expect(p.data.value, 'Saturation 99%, Brightness 100%');
      await p.tabInto(find.bySemanticsLabel('Hue'));
      expect(
        semanticsOf(t, find.bySemanticsLabel('Hue')),
        isSemantics(isSlider: true, isFocused: true, value: '0°'),
      );
      await p.key(LogicalKeyboardKey.arrowRight);
      expect(_cc.value.hue, closeTo(1, 0.5));
    },
    rtl: (p) async {
      await p.tabInto(find.bySemanticsLabel('Hue'));
      await p.key(LogicalKeyboardKey.arrowLeft);
      expect(
        _cc.value.hue,
        closeTo(1, 0.5),
        reason: 'Left is on, right to left',
      );
    },
    motion: (p) async {
      await p.tabInto();
      await p.key(LogicalKeyboardKey.arrowLeft);
    },
  );

  test('hex in and out; greys keep the hue; nonsense changes nothing', () {
    final c = RawColorController(const Color(0xFF3366CC));
    addTearDown(c.dispose);
    expect(c.hex, '#3366CC');
    expect(c.setHex('#f80'), isTrue);
    expect(c.hex, '#FF8800');
    final hue = c.value.hue;
    expect(c.setHex('808080'), isTrue);
    expect(c.value.hue, hue, reason: 'a grey keeps the hue');
    expect(c.setHex('#12345'), isFalse);
    expect(c.setHex('zzzzzz'), isFalse);
    expect(c.hex, '#808080');
    expect(c.setHex('#11223380'), isTrue);
    expect(c.hex, '#11223380');
    expect(c.color.a, closeTo(0x80 / 255, 0.001));
  });

  test('each channel reads back what it was set to, clamped', () {
    final c = RawColorController(const Color(0xFF3366CC))
      ..hue = 400
      ..saturation = 0.5
      ..brightness = -1
      ..alpha = 0.25;
    addTearDown(c.dispose);
    expect((c.hue, c.saturation, c.brightness, c.alpha), (360, 0.5, 0, 0.25));
    expect(c.hue, c.value.hue);
  });

  testWidgets('the area: a press sets saturation across and brightness up; '
      'arrows step, Shift steps ten', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final c = RawColorController(const Color(0xFFFF0000));
    addTearDown(c.dispose);
    await tester.pumpWidget(_picker(c));
    await tester.tapAt(const Offset(61, 25));
    await tester.pump();
    expect(c.value.saturation, closeTo(0.25, 0.001));
    expect(c.value.value, closeTo(0.75, 0.001));
    // The press has taken the keyboard, too.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(c.value.saturation, closeTo(0.26, 0.001));
    expect(_area, contains(WidgetState.focused));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(c.value.value, closeTo(0.65, 0.001));
  });

  testWidgets('the area says its value in the reader\'s words, digits and '
      'percent sign', (tester) async {
    final semantics = tester.ensureSemantics();
    final c = RawColorController(const Color(0xFF996633));
    addTearDown(c.dispose);
    Future<SemanticsData> area(
      Locale locale,
      TextDirection direction,
      String label,
    ) async {
      await tester.pumpWidget(
        harness(
          Localizations(
            locale: locale,
            delegates: const [
              RawWidgetsLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            child: Directionality(textDirection: direction, child: _view(c)),
          ),
          textDirection: direction,
        ),
      );
      return tester
          .getSemantics(find.bySemanticsLabel(label))
          .getSemanticsData();
    }

    // #996633: saturation 67%, brightness 60%.
    final en = await area(
      const Locale('en'),
      TextDirection.ltr,
      'Saturation and brightness',
    );
    expect(en.value, 'Saturation 67%, Brightness 60%');
    expect(en.increasedValue, 'Saturation 67%, Brightness 70%');
    expect(en.textDirection, TextDirection.ltr);
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    final german = await area(
      const Locale('de'),
      TextDirection.ltr,
      de.colorAreaLabel,
    );
    expect(german.value, 'Sättigung 67 %, Helligkeit 60 %');
    final ar = RawWidgetsLocalizations.forLocale(const Locale('ar'));
    final arabic = await area(
      const Locale('ar'),
      TextDirection.rtl,
      ar.colorAreaLabel,
    );
    expect(
      arabic.value,
      'التشبّع ${ar.formatPercent(0.67)}، السطوع ${ar.formatPercent(0.6)}',
    );
    expect(arabic.value, contains('٦٧'), reason: 'Arabic-Indic digits');
    expect(arabic.value, contains('٪'), reason: 'the Arabic percent sign');
    expect(
      arabic.textDirection,
      TextDirection.rtl,
      reason: 'read right to left',
    );
    // The hue and alpha sliders, in the reader's digits and percent sign
    // too.
    expect(
      tester
          .getSemantics(
            find.bySemanticsLabel(ar.colorChannelLabel(RawColorChannel.hue)),
          )
          .getSemanticsData()
          .value,
      '${ar.formatDecimal(30)}°',
    );
    expect(
      tester
          .getSemantics(
            find.bySemanticsLabel(ar.colorChannelLabel(RawColorChannel.alpha)),
          )
          .getSemanticsData()
          .value,
      ar.formatPercent(1),
    );
    semantics.dispose();
  });

  testWidgets('the hue slider: a press, then keys; right to left mirrors '
      'it; a screen reader hears degrees', (tester) async {
    final semantics = tester.ensureSemantics();
    final c = RawColorController(const Color(0xFFFF0000));
    addTearDown(c.dispose);
    await tester.pumpWidget(_picker(c, direction: TextDirection.rtl));
    final track = tester.getRect(find.byKey(const ValueKey('track hue')));
    expect(track.width, 204);
    await tester.tapAt(Offset(track.left + 51, track.center.dy));
    await tester.pump();
    expect(c.value.hue, closeTo(270, 0.5), reason: 'a quarter from the right');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Hue')),
      isSemantics(isSlider: true, value: '270°'),
    );
    final owner = semanticsOwner();
    owner.performAction(
      tester.getSemantics(find.bySemanticsLabel('Hue')).id,
      SemanticsAction.increase,
    );
    expect(c.value.hue, closeTo(271, 0.5));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Alpha')),
      isSemantics(isSlider: true, value: '100%'),
    );
    semantics.dispose();
  });
}
