// Fluent2ColorPicker.showRgb: red, green and blue as numbers, and its hex field.
import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsAction;
import 'package:flutter/services.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

import 'gallery_support.dart'
    show loadDesktopStandInFonts, loadPhoneStandInFonts;

const _ink = Color(0xFF32628C);

Future<void> _pump(
  WidgetTester t,
  RawColorController color, {
  Fluent2Device device = Fluent2Device.web,
  bool showAlpha = false,
  bool showRgb = true,
  double width = 320,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  Locale locale = const Locale('en'),
}) async {
  t.view.physicalSize = const Size(900, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    Fluent2App(
      device: device,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Directionality(
          textDirection: direction,
          child: Center(
            child: SizedBox(
              width: width,
              child: Fluent2ColorPicker(
                controller: color,
                showAlpha: showAlpha,
                showRgb: showRgb,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

RawColorController _color(WidgetTester t, [Color color = _ink]) {
  final controller = RawColorController(color);
  addTearDown(controller.dispose);
  return controller;
}

// The text fields: the hex code, then the numbers in order.
Finder get _fields => find.byType(EditableText);

String _textOf(WidgetTester t, int i) =>
    t.widget<EditableText>(_fields.at(i)).controller.text;

Future<void> _type(WidgetTester t, int i, String text) async {
  await t.tap(_fields.at(i));
  await t.pump();
  await t.enterText(_fields.at(i), text);
  await t.testTextInput.receiveAction(TextInputAction.done);
  await t.pumpAndSettle();
}

const _devices = TargetPlatformVariant({
  TargetPlatform.windows,
  TargetPlatform.android,
});

void main() {
  setUpAll(() async {
    await loadFontManifest(package: 'fluent2_design_ui');
    await loadDesktopStandInFonts();
    await loadPhoneStandInFonts();
  });

  testWidgets('red, green and blue have fields only when asked for', (t) async {
    await _pump(t, _color(t), showRgb: false);
    expect(_fields, findsOne);
    await _pump(t, _color(t));
    expect(_fields, findsExactly(4));
    expect(
      [for (var i = 0; i < 4; i++) _textOf(t, i)],
      ['#32628C', '50', '98', '140'],
    );
  });

  for (final device in Fluent2Device.values) {
    testWidgets('${device.name}: a number changes its part of the colour', (
      t,
    ) async {
      final color = _color(t);
      await _pump(t, color, device: device);
      await _type(t, 1, '200');
      expect(color.color, const Color(0xFFC8628C));
      await _type(t, 2, '7');
      expect(color.color, const Color(0xFFC8078C));
      await _type(t, 3, '999');
      expect(color.color, const Color(0xFFC807FF));
      expect(_textOf(t, 0), '#C807FF');
      expect(_textOf(t, 3), '255');
    }, variant: _devices);
  }

  testWidgets('the arrow keys change a number by one', (t) async {
    final color = _color(t);
    await _pump(t, color);
    await t.tap(_fields.at(2));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    expect(color.color, const Color(0xFF32638C));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('the numbers follow the hex code', (t) async {
    final color = _color(t);
    await _pump(t, color);
    await _type(t, 0, '#0a0B0c');
    expect([for (var i = 1; i < 4; i++) _textOf(t, i)], ['10', '11', '12']);
  });

  testWidgets('the opacity is a percentage', (t) async {
    final color = _color(t);
    await _pump(t, color, showAlpha: true);
    expect(find.text('100%'), findsOne);
    final semantics = t.ensureSemantics();
    final atLimit = find.semantics
        .byPredicate((node) => node.value == '100%')
        .evaluate();
    expect(
      atLimit.last.getSemanticsData().hasAction(SemanticsAction.increase),
      isFalse,
      reason: 'there is no more than 100 %',
    );
    semantics.dispose();
    await _type(t, 4, '40');
    expect(color.alpha, closeTo(.4, .001));
    expect(find.text('40%'), findsOne);
  });

  testWidgets('a screen reader hears each number with its name', (t) async {
    final semantics = t.ensureSemantics();
    for (final device in Fluent2Device.values) {
      await _pump(t, _color(t), device: device);
      for (final (name, value) in [
        ('Red', '50'),
        ('Green', '98'),
        ('Blue', '140'),
      ]) {
        expect(
          find.semantics.byPredicate((node) {
            final data = node.getSemanticsData();
            return data.label == name && data.value == value;
          }),
          findsOne,
          reason: '${device.name}: $name',
        );
        expect(
          find.semantics.byLabel(name),
          findsOne,
          reason: '${device.name}: $name is heard once',
        );
      }
    }
    semantics.dispose();
  }, variant: _devices);

  testWidgets('the names stand above the numbers, on Windows after them', (
    t,
  ) async {
    for (final direction in TextDirection.values) {
      await _pump(t, _color(t), direction: direction);
      final tops = {
        for (final name in ['Red', 'Green', 'Blue'])
          t.getTopLeft(find.text(name)).dy,
      };
      expect(tops, hasLength(1));
      expect(
        t.getBottomLeft(find.text('Red')).dy,
        lessThan(t.getTopLeft(_fields.at(1)).dy),
      );

      await _pump(
        t,
        _color(t),
        direction: direction,
        device: Fluent2Device.windows,
      );
      for (final (i, name) in ['Red', 'Green', 'Blue'].indexed) {
        final field = t.getRect(_fields.at(i + 1));
        final label = t.getRect(find.text(name));
        expect(label.center.dy, moreOrLessEquals(field.center.dy, epsilon: 1));
        expect(
          direction == TextDirection.ltr
              ? label.left - field.right
              : field.left - label.right,
          greaterThan(0),
        );
      }
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  for (final (locale, names) in const [
    (Locale('en'), ['Red', 'Green', 'Blue', 'Alpha']),
    (Locale('uk'), ['Червоний', 'Зелений', 'Синій']),
  ]) {
    testWidgets('$locale: each name has one line, in 240 and at 200 %', (
      t,
    ) async {
      for (final device in Fluent2Device.values) {
        for (final (width, scale) in const [
          (240.0, 1.0),
          (280.0, 1.3),
          (320.0, 2.0),
        ]) {
          await _pump(
            t,
            _color(t),
            device: device,
            locale: locale,
            width: width,
            textScale: scale,
            showAlpha: true,
          );
          expect(t.takeException(), isNull);
          for (final name in names) {
            final text = t.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(name),
                matching: find.byType(RichText),
              ),
            );
            expect(
              text.size.height,
              lessThan(scale * 30),
              reason: '${device.name} $width $scale: $name',
            );
          }
        }
      }
    }, variant: _devices);
  }

  testWidgets('a hex field that is left shows the colour again', (t) async {
    final color = _color(t);
    await _pump(t, color, showRgb: false);
    await t.tap(_fields);
    await t.enterText(_fields, '#32');
    FocusManager.instance.primaryFocus!.unfocus();
    await t.pumpAndSettle();
    expect(color.color, _ink);
    expect(_textOf(t, 0), '#32628C');
  });
}
