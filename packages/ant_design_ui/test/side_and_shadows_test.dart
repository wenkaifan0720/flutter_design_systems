// A style's side and its shadows reach every box: the width of the line, and
// shadows in place of the part's own.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _ink = Color(0xFF2C2C2C), _under = Color(0xFFE0409F);
const _side = BorderSide(color: _ink, width: 3);
const _shadow = BoxShadow(color: _under, offset: Offset(4, 4));
const _style = AntStyle(
  side: WidgetStatePropertyAll(_side),
  shadows: WidgetStatePropertyAll([_shadow]),
);

AntThemeData _theme(AntDevice form) =>
    AntThemeData.light(device: form).copyWith(
      buttonStyle: _style,
      inputStyle: _style,
      selectStyle: _style,
      cardStyle: _style,
      segmentedStyle: _style,
      tagStyle: _style,
      listStyle: _style,
      collapseStyle: _style,
      tableStyle: _style,
    );

const _hours = AntCollapse<int>(
  panels: [
    AntCollapsePanel(value: 0, title: Text('Hours'), child: Text('By quarter')),
  ],
);

/// The faces with the line of the style in [part].
Iterable<AntFace> _rims(WidgetTester tester, Finder part) => tester
    .widgetList<AntSurface>(
      find.descendant(
        of: part,
        matching: find.byType(AntSurface),
        matchRoot: true,
      ),
    )
    .map((surface) => surface.face)
    .where((face) => face.line == _ink && face.lineWidth == 3);

void main() {
  final boxes = <String, (Widget, int)>{
    'button': (const AntButton(onPressed: _none, child: Text('Send')), 1),
    'dashed button': (
      const AntButton(
        onPressed: _none,
        type: AntButtonType.dashed,
        child: Text('Send'),
      ),
      1,
    ),
    'input': (const AntInput(), 1),
    'card': (const AntCard(child: Text('Harbour film')), 1),
    'tag': (const AntTag(child: Text('Late')), 1),
    'collapse': (_hours, 1),
    // The track and the chosen piece, and no line round each word.
    'segmented': (
      const AntSegmented<int>(
        segments: [
          AntSegment(value: 0, label: 'Day'),
          AntSegment(value: 1, label: 'Week'),
        ],
        value: 0,
        onChanged: _any,
      ),
      2,
    ),
  };
  for (final form in AntDevice.values) {
    for (final MapEntry(key: name, value: (part, count)) in boxes.entries) {
      testWidgets('$name has the side and the shadows, ${form.name}', (
        tester,
      ) async {
        await show(tester, part, theme: _theme(form));
        final rims = _rims(tester, find.byWidget(part));
        expect(rims, hasLength(count));
        for (final face in rims) {
          expect(face.shadows, const [_shadow]);
        }
      });
    }

    testWidgets('what has no box takes none from the theme, ${form.name}', (
      tester,
    ) async {
      for (final type in [AntButtonType.text, AntButtonType.link]) {
        final part = AntButton(
          onPressed: _none,
          type: type,
          child: const Text('Send'),
        );
        await show(tester, part, theme: _theme(form));
        expect(_rims(tester, find.byWidget(part)), isEmpty, reason: type.name);
      }
      // One that is given a style of its own has it.
      const own = AntButton(
        onPressed: _none,
        type: AntButtonType.text,
        style: _style,
        child: Text('Send'),
      );
      await show(tester, own, theme: _theme(form));
      expect(_rims(tester, find.byWidget(own)), hasLength(1));
    });
  }

  final fields = <String, Widget Function(AntFieldVariant variant)>{
    'input': (variant) => AntInput(variant: variant, hintText: 'Task'),
    'number': (variant) =>
        AntInputNumber(variant: variant, value: 2, onChanged: _anyNumber),
    'number between its buttons': (variant) => AntInputNumber(
      variant: variant,
      controls: AntNumberControls.sides,
      value: 2,
      onChanged: _anyNumber,
    ),
    'select': (variant) => AntSelect<int>(
      variant: variant,
      value: 0,
      onChanged: _any,
      options: const [AntSelectOption(value: 0, label: 'By day')],
    ),
    'phone': (variant) => AntPhoneField(
      variant: variant,
      value: null,
      initialCountry: 'GB',
      onChanged: (_) {},
    ),
    'money': (variant) => AntMoneyField(
      variant: variant,
      value: null,
      currencies: const ['EUR', 'USD'],
      onChanged: (_) {},
    ),
    'select of several': (variant) => AntMultiSelect<String>(
      variant: variant,
      values: const ['By day'],
      onChanged: (_) {},
      options: const ['By day', 'By week'],
    ),
    'date': (variant) => AntDatePicker(
      variant: variant,
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
    ),
    'code': (variant) => AntOtp(variant: variant, length: 4),
  };
  final boxed = AntStyle(
    backgroundColor: const WidgetStatePropertyAll(Color(0xFFFFEEDD)),
    side: _style.side,
    shadows: _style.shadows,
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 30, vertical: 20),
    ),
    foregroundColor: const WidgetStatePropertyAll(Color(0xFF335577)),
  );
  // How each of its boxes looks.
  Iterable<AntFace> faces(WidgetTester tester, Widget part) => tester
      .widgetList<AntSurface>(
        find.descendant(
          of: find.byWidget(part),
          matching: find.byType(AntSurface),
        ),
      )
      .map((surface) => surface.face);
  for (final form in AntDevice.values) {
    for (final MapEntry(key: name, value: field) in fields.entries) {
      // A phone's code has its box always.
      if (form == AntDevice.mobile && name == 'code') continue;
      testWidgets('$name without a box takes none from the theme, '
          '${form.name}', (tester) async {
        final plain = AntThemeData.light(device: form);
        final part = field(AntFieldVariant.borderless);
        await show(tester, part, theme: plain);
        final size = tester.getSize(find.byWidget(part));
        await show(
          tester,
          part,
          theme: plain.copyWith(inputStyle: boxed, selectStyle: boxed),
        );
        expect(tester.getSize(find.byWidget(part)), size);
        for (final face in faces(tester, part)) {
          expect(face.line, isNot(_ink));
          expect(face.fill, isNot(const Color(0xFFFFEEDD)));
          expect(face.shadows, isEmpty);
        }
      });
    }
  }

  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('$name with a line under it has the theme\'s there, and none '
        'round it', (tester) async {
      final part = field(AntFieldVariant.underlined);
      await show(
        tester,
        part,
        theme: AntThemeData.light(device: AntDevice.desktop)
            .copyWith(inputStyle: _style, selectStyle: _style),
      );
      for (final face in faces(tester, part)) {
        expect(face.line, isNot(_ink));
      }
      final unders = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byWidget(part),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => (box.decoration as BoxDecoration).border)
          .whereType<Border>()
          .where((border) => border.top == BorderSide.none);
      expect(unders.map((border) => border.bottom), contains(_side));
    });
  }

  testWidgets('a date has one box, and none round its button', (tester) async {
    final part = fields['date']!(AntFieldVariant.outlined);
    await show(tester, part, theme: _theme(AntDevice.desktop));
    expect(_rims(tester, find.byWidget(part)), hasLength(1));
  });

  testWidgets('the line is 3 wide, the shadow round the box', (tester) async {
    // A filled button is clear: its shadow must not show through.
    const part = AntButton(
      onPressed: _none,
      type: AntButtonType.filled,
      child: Text('Send'),
    );
    await show(tester, part, theme: _theme(AntDevice.desktop));
    final box = tester.getRect(find.byWidget(part));
    final y = box.center.dy.floorToDouble();
    expect(await pixel(tester, Offset(box.left + 1, y)), _ink);
    expect(await pixel(tester, Offset(box.left + 2.5, y)), _ink);
    expect(await pixel(tester, Offset(box.left + 5, y)), isNot(_ink));
    expect(await pixel(tester, Offset(box.left + 5, y)), isNot(_under));
    expect(await pixel(tester, Offset(box.right + 2, y)), _under);
  });

  testWidgets('a side of no style takes the line away', (tester) async {
    const part = AntCard(
      style: AntStyle(side: WidgetStatePropertyAll(BorderSide.none)),
      child: Text('Harbour film'),
    );
    await show(
      tester,
      part,
      theme: AntThemeData.light(device: AntDevice.desktop),
    );
    final face = tester
        .widget<AntSurface>(
          find
              .descendant(
                of: find.byWidget(part),
                matching: find.byType(AntSurface),
              )
              .first,
        )
        .face;
    expect(face.lineWidth, 0);
  });

  testWidgets('on a phone a collapse has its two lines, or a side round it', (
    tester,
  ) async {
    final phone = AntThemeData.light(device: AntDevice.mobile);
    // Its corner, the middle of its left edge and of its top.
    Future<List<Color>> edges(AntThemeData theme) async {
      await show(tester, _hours, theme: theme);
      final box = tester.getRect(find.byWidget(_hours));
      return [
        await pixel(tester, box.topLeft + const Offset(0.5, 0.5)),
        await pixel(tester, box.centerLeft + const Offset(1.5, 0)),
        await pixel(tester, box.topCenter + const Offset(0, 0.5)),
      ];
    }

    final line = phone.colors.border, ground = phone.colors.container;
    expect(await edges(phone), [line, ground, line]);
    expect(
      await edges(
        phone.copyWith(
          collapseStyle: const AntStyle(side: WidgetStatePropertyAll(_side)),
        ),
      ),
      [isNot(_ink), _ink, _ink],
    );
    // No side is no line at all.
    expect(
      await edges(
        phone.copyWith(
          collapseStyle: const AntStyle(
            side: WidgetStatePropertyAll(BorderSide.none),
          ),
        ),
      ),
      [ground, ground, ground],
    );
  });

  testWidgets('the button in a phone\'s message is as its words', (
    tester,
  ) async {
    final phone = AntThemeData.light(device: AntDevice.mobile);
    late BuildContext page;
    Future<(AntFace, Color)> button(AntThemeData theme) async {
      await show(
        tester,
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox(height: 20);
          },
        ),
        theme: theme,
      );
      final message = showAntMessage(
        page,
        const Text('The task is gone'),
        actionLabel: const Text('Undo'),
        onAction: _none,
      );
      await tester.pumpAndSettle();
      final face = tester
          .widget<AntSurface>(
            find.descendant(
              of: find.byType(AntButton),
              matching: find.byType(AntSurface),
            ),
          )
          .face;
      final ink = tester
          .renderObject<RenderParagraph>(find.text('Undo'))
          .text
          .style!
          .color!;
      message.dismiss();
      await tester.pumpAndSettle();
      return (face, ink);
    }

    const white = Color(0xFFFFFFFF);
    for (final theme in [
      phone,
      // Dark words on the main button, and a dark pen round every button.
      phone.copyWith(
        mobile: phone.mobile.copyWith(
          colors: phone.mobile.colors.copyWith(onSolid: _ink),
        ),
        buttonStyle: _style,
      ),
    ]) {
      final (face, ink) = await button(theme);
      expect(ink, white);
      expect((face.line, face.lineWidth), (white, 1));
      expect(face.shadows, isEmpty);
    }
    // The words of a message's own style go for its button too.
    final (face, ink) = await button(
      phone.copyWith(
        messageStyle: const AntStyle(
          foregroundColor: WidgetStatePropertyAll(_under),
        ),
      ),
    );
    expect((face.line, ink), (_under, _under));
  });

  testWidgets('a header of a collapse has no box of its own', (tester) async {
    await show(tester, _hours, theme: _theme(AntDevice.desktop));
    expect(_rims(tester, find.byWidget(_hours)), hasLength(1));
  });
}

void _none() {}
void _any(int value) {}
void _anyNumber(num? value) {}
