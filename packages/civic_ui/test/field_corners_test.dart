// The corner scale reaches the fields, the selects and the checks: square on Civic's own scale and on a squarer one, from
// a small step of 8 as round as a button, and never so round that a check reads as a radio.
import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/paint.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

CivicThemeData _with(double small) => CivicThemeData.light().copyWith(
  shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
    corners: CivicThemeData.defaultShapeScheme.corners.copyWith(small: small),
  ),
);

final _parts = <String, Widget>{
  'a text field': const CivicTextField(labelText: 'Name'),
  'a search': CivicSearchField(onSubmitted: (_) {}),
  'a select': CivicSelect<int>(
    value: 1,
    onChanged: (_) {},
    items: const [CivicSelectItem(value: 1, label: 'One')],
    labelText: 'Count',
  ),
  'a code': const CivicCodeField(labelText: 'Code'),
  'a date': CivicDatePicker(
    value: DateTime(2026, 5, 4),
    onChanged: (_) {},
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    labelText: 'Date',
  ),
  'a checkbox': CivicCheckbox(
    value: true,
    onChanged: (_) {},
    labelText: 'I agree',
  ),
};

/// The radius of [part]'s box under [theme]: 0 where it is drawn square.
Future<double> _radius(
  WidgetTester tester,
  CivicThemeData theme,
  Widget part,
) async {
  await tester.pumpWidget(
    CivicApp(
      home: CivicTheme(
        data: theme,
        child: Center(child: SizedBox(width: 320, child: part)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final shape = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<CivicWellPainter>()
      .first
      .shape;
  return switch (shape) {
    null => 0,
    RawCornerBorder(:final borderRadius) =>
      borderRadius.resolve(TextDirection.ltr).topLeft.x,
    _ => fail('drawn as $shape'),
  };
}

void main() {
  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets("$name follows the scale's small step", (tester) async {
      for (final (small, drawn) in [
        (0.0, 0.0),
        (4.0, 0.0),
        (6.0, 4.0),
        (8.0, 8.0),
        (10.0, 10.0),
      ]) {
        expect(await _radius(tester, _with(small), part), drawn);
      }
    });
  }

  testWidgets('a check stays a box and a field keeps room for its words', (
    tester,
  ) async {
    final pill = _with(400);
    expect(
      await _radius(tester, pill, _parts['a checkbox']!),
      pill.choiceBox / 4,
    );
    expect(
      await _radius(tester, pill, _parts['a text field']!),
      pill.controlHeight / 2,
    );
    expect(
      await _radius(tester, pill, const CivicTextArea(labelText: 'Note')),
      pill.controlHeight / 2,
    );
  });

  testWidgets("a field's own style wins over the scale", (tester) async {
    expect(
      await _radius(
        tester,
        _with(12).copyWith(
          textFieldStyle: const CivicStyle(
            corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.none)),
          ),
        ),
        _parts['a text field']!,
      ),
      0,
    );
  });

  testWidgets('a round search keeps its button square where it joins', (
    tester,
  ) async {
    await _radius(tester, _with(8), _parts['a search']!);
    final shape = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<CivicSurfacePainter>()
        .map((painter) => painter.shape)
        .whereType<RawCornerBorder>()
        .single;
    final corners = shape.borderRadius.resolve(TextDirection.ltr);
    expect(corners.topLeft, Radius.zero);
    expect(corners.topRight, const Radius.circular(8));
  });
}
