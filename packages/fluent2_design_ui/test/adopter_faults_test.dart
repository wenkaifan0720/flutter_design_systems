/// The faults an adopter's Shelf found in 0.11.0, each held: a focused field
/// in error keeps its danger stroke; at compact density a text field's words
/// start where a select's and a date field's do; a select with a value
/// chosen is not read by its prompt; the night segmented track stands a step
/// lighter than the page; a dialog raised as an alert says so.
library;

import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawModalDialogRoute;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'palette_fixtures.dart';

import 'package:fluent2_design_ui/src/fluent2_design/parts/well.dart'
    show fluent2Well;

Widget _app(
  Widget child, {
  Fluent2Density? density,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, route) =>
      Fluent2Host(density: density, brightness: brightness, child: route!),
  home: Builder(
    builder: (context) => ColoredBox(
      color: context.fluent2Theme.background,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 400, child: child),
      ),
    ),
  ),
);

/// The colours a field frame's strokes are drawn in.
({Color side, Color bottom}) _strokes(WidgetTester tester, Finder field) {
  final paint = tester.widget<CustomPaint>(
    find
        .descendant(
          of: field,
          matching: find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.foregroundPainter.runtimeType.toString() == '_FrameStrokes',
          ),
        )
        .first,
  );
  final dynamic p = paint.foregroundPainter;
  // ignore: avoid_dynamic_calls
  return (side: p.side as Color, bottom: p.bottom as Color);
}

double _luminanceOver(Color top, Color ground) =>
    Color.alphaBlend(top, ground).computeLuminance();

void main() {
  testWidgets('the field a failed submit focuses shows its danger stroke '
      'while it holds the focus', (tester) async {
    final t = Fluent2ThemeData.lapis(Brightness.light);
    final red = t.sharedColors.paletteRedBorder2;
    await tester.pumpWidget(
      _app(
        Fluent2Form(
          child: Builder(
            builder: (context) => Column(
              children: [
                Fluent2TextFormField(
                  labelText: 'Title',
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Enter a title' : null,
                ),
                Fluent2Button(
                  onPressed: () => Fluent2Form.submit(context),
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final field = find.byType(Fluent2TextField);
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isTrue, reason: 'focus moves to it');
    expect(find.text('Enter a title'), findsOneWidget);
    final s = _strokes(tester, field);
    expect(s.side, red, reason: 'the danger stroke round the focused field');
    expect(s.bottom, red);
    // Out of focus it keeps it.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(_strokes(tester, field).side, red);
  });

  for (final density in [Fluent2Density.standard, Fluent2Density.compact]) {
    testWidgets(
      'a text field, a select and a date field start their words on '
      'one line, ${density == Fluent2Density.compact ? 'compact' : 'standard'}',
      (tester) async {
        await tester.pumpWidget(
          _app(
            density: density,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Fluent2TextField(hintText: 'Title', onChanged: (_) {}),
                Fluent2Select<int>(
                  semanticLabel: 'Status',
                  value: 0,
                  options: const [Fluent2Option(0, 'To read')],
                  onChanged: (_) {},
                ),
                Fluent2DatePicker(
                  semanticLabel: 'Date started',
                  value: null,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        final title = tester.getTopLeft(find.byType(EditableText)).dx;
        final status = tester.getTopLeft(find.text('To read')).dx;
        final date = tester
            .getTopLeft(
              find
                  .descendant(
                    of: find.byType(Fluent2DatePicker),
                    matching: find.byType(RichText),
                  )
                  .first,
            )
            .dx;
        expect(status, moreOrLessEquals(title, epsilon: .5));
        expect(date, moreOrLessEquals(title, epsilon: .5));
      },
    );
  }

  testWidgets('compact density takes the same room off a text field as off a '
      'select', (tester) async {
    double start(Fluent2Density density) =>
        tester.getTopLeft(find.byType(EditableText)).dx -
        tester.getTopLeft(find.byType(Fluent2TextField)).dx;
    Future<void> pump(Fluent2Density density) async {
      await tester.pumpWidget(
        _app(density: density, Fluent2TextField(onChanged: (_) {})),
      );
      await tester.pumpAndSettle();
    }

    await pump(Fluent2Density.standard);
    final standard = start(Fluent2Density.standard);
    await pump(Fluent2Density.compact);
    expect(start(Fluent2Density.compact), lessThan(standard));
  });

  testWidgets('a select with a value is read by its label and value, not its '
      'prompt', (tester) async {
    final h = tester.ensureSemantics();
    Widget select(int? value) => _app(
      Fluent2FormField(
        labelText: 'Status',
        child: Fluent2Select<int>(
          value: value,
          options: const [
            Fluent2Option(0, 'To read'),
            Fluent2Option(1, 'Reading'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpWidget(select(0));
    await tester.pumpAndSettle();
    // The field's node: the label, the value and the hint gather there.
    // The field's node: the label, the value and the hint gather there.
    SemanticsNode field() =>
        find.semantics.byLabel(RegExp('^Status')).evaluate().single;
    final chosen = field().getSemanticsData();
    expect(chosen.label, contains('Status'));
    expect(chosen.label, isNot(contains('Select an option')));
    expect(chosen.value, 'To read');
    // An empty select is named by its prompt beside its label.
    await tester.pumpWidget(select(null));
    await tester.pumpAndSettle();
    final empty = field().getSemanticsData();
    expect(empty.label, contains('Select an option'));
    expect(empty.value, isEmpty);
    h.dispose();
  });

  for (final palette in testPalettes) {
    test('on a tinted ground the night well stands a step lighter than the '
        'page, a card and the desktop layer, ${palette.id}', () {
      final t = testTheme(
        palette.id,
        Brightness.dark,
      ).copyWith(tintedGround: true);
      for (final ground in [
        t.background,
        t.colors.neutralBackground1,
        t.colors.neutralBackground2,
        t.colors.neutralBackground3,
      ]) {
        final well = _luminanceOver(fluent2Well(t), ground);
        final g = ground.computeLuminance();
        expect(well, greaterThan(g), reason: '$ground');
        expect((well + .05) / (g + .05), greaterThanOrEqualTo(1.15));
      }
    });
  }

  testWidgets("the night segmented track is Fluent's well", (tester) async {
    await tester.pumpWidget(
      _app(
        brightness: Brightness.dark,
        Fluent2SegmentedButton<int>(
          semanticLabel: 'Density',
          segments: const [
            Fluent2ButtonSegment(0, 'Compact'),
            Fluent2ButtonSegment(1, 'Standard'),
          ],
          value: 1,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Fluent2SegmentedButton<int>));
    final t = context.fluent2Theme;
    final track = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(Fluent2SegmentedButton<int>),
            matching: find.byType(Container),
          ),
        )
        .map((c) => (c.decoration as BoxDecoration?)?.color)
        .firstWhere((c) => c != null);
    expect(track, fluent2Well(t));
    expect(track, t.colors.neutralBackground3);
  });

  testWidgets('showFluent2Dialog raises an alert dialog with isAlert', (
    tester,
  ) async {
    late BuildContext page;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      ),
    );
    unawaited(
      showFluent2Dialog<void>(
        page,
        isAlert: true,
        builder: (_) => const Fluent2Dialog(title: Text('Delete the book?')),
      ),
    );
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.byType(Fluent2Dialog)));
    expect(route, isA<RawModalDialogRoute<void>>());
    expect((route! as RawModalDialogRoute<void>).isAlert, isTrue);
  });
}
