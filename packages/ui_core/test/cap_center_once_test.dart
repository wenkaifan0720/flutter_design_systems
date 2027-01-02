import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// Text that counts how often an engine is given it to lay out.
class _Counted extends TextSpan {
  const _Counted(String text) : super(text: text);

  static int times = 0;

  @override
  void build(
    ui.ParagraphBuilder builder, {
    TextScaler textScaler = TextScaler.noScaling,
    List<PlaceholderDimensions>? dimensions,
  }) {
    times++;
    super.build(builder, textScaler: textScaler, dimensions: dimensions);
  }
}

void main() {
  Widget label(
    String text, {
    int? maxLines,
    double? height,
    double size = 14,
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: 200,
        height: height,
        child: RawCapCenter(
          capHeightFactor: .5,
          child: Text.rich(
            _Counted(text),
            semanticsLabel: 'Said',
            maxLines: maxLines,
            style: TextStyle(fontSize: size),
          ),
        ),
      ),
    ),
  );

  double shift(WidgetTester t) {
    final text = t.renderObject<RenderBox>(find.byType(RichText));
    final box = t.renderObject<RenderBox>(find.byType(RawCapCenter));
    return text.localToGlobal(Offset.zero).dy -
        box.localToGlobal(Offset.zero).dy;
  }

  for (final maxLines in [null, 1]) {
    testWidgets('a label is laid out once, with maxLines $maxLines', (t) async {
      _Counted.times = 0;
      await t.pumpWidget(label('Save', maxLines: maxLines));
      expect(shift(t), isNot(0));
      expect(_Counted.times, 1);
    });
  }

  testWidgets('in a box of one size it moves with its new text', (t) async {
    await t.pumpWidget(label('Save', height: 48));
    final before = shift(t);
    await t.pumpWidget(label('Save', height: 48, size: 28));
    final after = shift(t);
    expect(after, isNot(before));
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(label('Save', height: 48, size: 28));
    expect(shift(t), after);
  });
}
