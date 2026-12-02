// Adopter r7 (minimal_ui 0.10.0 at 1440): Save docked ~800 px under the
// fields, and a segmented control in a form field stretched to 800 px. From
// the compact width up a footer follows the content and docks only once the
// content fills the pane; a segmented control stops at the control measure
// in a form field as anywhere. A phone keeps both as they were.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

Widget _app(Widget page) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, app) =>
      MinimalHost(brightness: Brightness.light, child: app!),
  home: page,
);

void _size(WidgetTester t, Size size) {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Widget _form({int fields = 3}) => MinimalScaffold(
  maxWidth: 840,
  topBar: const MinimalAppBar(title: 'Add a book'),
  footer: MinimalButton(
    expand: true,
    onPressed: () {},
    child: const Text('Save'),
  ),
  body: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: MinimalSpacing.s16,
    children: [
      for (var i = 0; i < fields; i++)
        MinimalTextField(key: ValueKey('f$i'), labelText: 'Field $i'),
    ],
  ),
);

Rect _save(WidgetTester t) => t.getRect(
  find.ancestor(of: find.text('Save'), matching: find.byType(MinimalButton)),
);

void main() {
  testWidgets('at 1440 a short form keeps Save under its last field', (
    t,
  ) async {
    _size(t, const Size(1440, 900));
    await t.pumpWidget(_app(_form()));
    await t.pumpAndSettle();
    final last = t.getRect(find.byKey(const ValueKey('f2')));
    final save = _save(t);
    // Under the last field, by the page's padding and the footer's own room.
    expect(save.top, greaterThan(last.bottom));
    expect(save.top - last.bottom, lessThan(96));
    // In the page's column, not a window's height down.
    expect(save.bottom, lessThan(900 / 2));
    expect(save.left, closeTo(last.left, .5));
    expect(save.right, closeTo(last.right, .5));
  });

  testWidgets('at 1440 a form taller than the pane docks Save at its foot', (
    t,
  ) async {
    _size(t, const Size(1440, 900));
    await t.pumpWidget(_app(_form(fields: 20)));
    await t.pumpAndSettle();
    final save = _save(t);
    expect(save.bottom, lessThanOrEqualTo(900));
    expect(save.bottom, greaterThan(900 - 80));
    // The content scrolls above it, never under it.
    final scroll = t.getRect(find.byType(SingleChildScrollView));
    expect(scroll.bottom, lessThanOrEqualTo(save.top));
  });

  testWidgets('at 390 Save docks at the foot, as before', (t) async {
    _size(t, const Size(390, 844));
    await t.pumpWidget(_app(_form()));
    await t.pumpAndSettle();
    final save = _save(t);
    expect(save.bottom, greaterThan(844 - 80));
  });

  for (final width in [1440.0, 390.0]) {
    testWidgets('a segmented control in a form field at ${width.round()}', (
      t,
    ) async {
      _size(t, Size(width, 900));
      await t.pumpWidget(
        _app(
          MinimalScaffold(
            body: MinimalFormField(
              labelText: 'Appearance',
              group: true,
              child: MinimalSegmentedButton<String>(
                segments: [
                  const MinimalButtonSegment('system', Text('System')),
                  const MinimalButtonSegment('light', Text('Light')),
                  const MinimalButtonSegment('dark', Text('Dark')),
                ],
                value: 'system',
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final control = t.getRect(find.byType(MinimalSegmentedButton<String>));
      final field = t.getRect(find.byType(MinimalFormField));
      final track = t
          .getRect(
            find
                .descendant(
                  of: find.byType(MinimalSegmentedButton<String>),
                  matching: find.byType(Row),
                )
                .first,
          )
          .width;
      if (width > MinimalLayout.compact) {
        expect(track, lessThanOrEqualTo(MinimalLayout.controlMax));
        expect(control.left, closeTo(field.left, .5));
      } else {
        expect(track, greaterThan(field.width - 40));
      }
    });
  }
}
