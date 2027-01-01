// specs/user-1201/style-slots-complete.md: an app's plain side sets a field's
// rim width and shape in every state, but the error state keeps the part's own
// colour on it (as Material's InputDecorator does a plain border with no error
// border); only a value the app gives for the error state replaces it. The same
// holds for a plain edge colour.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/column_host.dart';

const _grey = Color(0xFF808080);
const _orange = Color(0xFFE07000);

/// Every rim drawn under [part]: the sides of its decorations, painted
/// behind or over a child.
List<BorderSide> _rims(WidgetTester tester, Finder part) {
  final out = <BorderSide>[];
  void add(Decoration? d) {
    switch (d) {
      case BoxDecoration(:final Border border):
        out.addAll([border.top, border.left, border.right, border.bottom]);
      case BoxDecoration(:final BorderDirectional border):
        out.addAll([border.top, border.start, border.end, border.bottom]);
      case ShapeDecoration(:final OutlinedBorder shape):
        out.add(shape.side);
      default:
        break;
    }
  }

  final boxes = find.descendant(of: part, matching: find.byType(DecoratedBox));
  for (final box in tester.widgetList<DecoratedBox>(boxes)) {
    add(box.decoration);
  }
  return [
    for (final s in out)
      if (s.style != BorderStyle.none && s.width > 0) s,
  ];
}

typedef _Part = Widget Function(MinimalStyle style, {required bool error});

final Map<String, _Part> _parts = {
  'text field': (style, {required error}) => MinimalTextField(
    labelText: 'Name',
    errorText: error ? 'Required' : null,
    style: style,
  ),
  'password field': (style, {required error}) => MinimalPasswordField(
    labelText: 'Password',
    errorText: error ? 'Too short' : null,
    style: style,
  ),
  'input group': (style, {required error}) => MinimalInputGroup(
    labelText: 'Price',
    prefixText: r'$',
    errorText: error ? 'Required' : null,
    style: style,
  ),
  'phone field': (style, {required error}) => MinimalPhoneField(
    labelText: 'Phone',
    value: null,
    onChanged: (_) {},
    errorText: error ? 'Required' : null,
    style: style,
  ),
  'money field': (style, {required error}) => MinimalMoneyField(
    labelText: 'Price',
    value: null,
    currencies: const ['EUR'],
    onChanged: (_) {},
    errorText: error ? 'Required' : null,
    style: style,
  ),
  'combobox': (style, {required error}) => MinimalCombobox<String>(
    labelText: 'City',
    options: const ['Lisbon', 'Porto'],
    errorText: error ? 'Pick one' : null,
    style: style,
  ),
  'code boxes': (style, {required error}) => MinimalInputOtp(
    length: 4,
    errorText: error ? 'Wrong code' : null,
    style: style,
  ),
  'date field': (style, {required error}) => MinimalFormField(
    errorText: error ? 'Pick a day' : null,
    child: MinimalDatePicker(
      labelText: 'Starts',
      value: DateTime(2026, 6, 2),
      mode: MinimalDatePickerMode.date,
      presentation: MinimalDatePickerPresentation.field,
      onChanged: (_) {},
      style: style,
    ),
  ),
  'date pill': (style, {required error}) => MinimalFormField(
    errorText: error ? 'Pick a day' : null,
    child: MinimalDatePicker(
      labelText: 'Starts',
      value: DateTime(2026, 6, 2),
      mode: MinimalDatePickerMode.date,
      onChanged: (_) {},
      style: style,
    ),
  ),
};

void main() {
  final danger = lightTheme.destructive;

  Future<List<BorderSide>> rims(
    WidgetTester tester,
    String name,
    MinimalStyle style, {
    required bool error,
  }) async {
    await tester.pumpWidget(columnHost(_parts[name]!(style, error: error)));
    await tester.pumpAndSettle();
    return _rims(tester, find.byType(SizedBox).first);
  }

  for (final name in _parts.keys) {
    group(name, () {
      const plain = MinimalStyle(
        side: WidgetStatePropertyAll(BorderSide(color: _grey, width: 2)),
      );

      testWidgets('a plain 2 px side draws as given at rest', (tester) async {
        final drawn = await rims(tester, name, plain, error: false);
        expect(
          drawn.where((s) => s.width == 2 && s.color == _grey),
          isNotEmpty,
        );
      });

      testWidgets('a plain 2 px side keeps the danger colour in error', (
        tester,
      ) async {
        final drawn = await rims(tester, name, plain, error: true);
        expect(
          drawn.where((s) => s.width == 2 && s.color == danger),
          isNotEmpty,
        );
        expect(drawn.where((s) => s.color == _grey), isEmpty);
      });

      testWidgets('a side the app gives for the error state draws as given', (
        tester,
      ) async {
        final given = MinimalStyle(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.error)
                ? const BorderSide(color: _orange, width: 3)
                : const BorderSide(color: _grey, width: 2),
          ),
        );
        final drawn = await rims(tester, name, given, error: true);
        expect(
          drawn.where((s) => s.width == 3 && s.color == _orange),
          isNotEmpty,
        );
        expect(drawn.where((s) => s.color == danger), isEmpty);
      });

      testWidgets('a plain edge colour keeps the danger colour in error', (
        tester,
      ) async {
        const edged = MinimalStyle(sideColor: WidgetStatePropertyAll(_grey));
        final drawn = await rims(tester, name, edged, error: true);
        expect(drawn.where((s) => s.color == danger), isNotEmpty);
        expect(drawn.where((s) => s.color == _grey), isEmpty);
      });
    });
  }
}
