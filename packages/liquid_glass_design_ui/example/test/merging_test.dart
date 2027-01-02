import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/merging.dart';

void main() {
  const pages = {
    'Buttons out of buttons': 'New list',
    'Glass words': 'Pause clock',
    'What a button opens': 'Add photographs',
    'Bars from page to page': 'Plant a tree',
    'A search button that opens': 'Search',
    'The tab bar': 'Kept',
    'Under your finger': 'Warm light',
  };

  Future<void> open(
    WidgetTester t, {
    Size size = const Size(402, 874),
    Brightness brightness = Brightness.light,
  }) async {
    t.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) =>
            MergingPage(brightness: brightness, onClose: () {}),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> settle(WidgetTester t) async {
    for (var n = 0; n < 15; n++) {
      await t.pump(const Duration(milliseconds: 80));
    }
  }

  FinderBase<SemanticsNode> named(String label) =>
      find.semantics.byPredicate((node) {
        if (node.isMergedIntoParent || node.isInvisible) return false;
        final data = node.getSemanticsData();
        return data.hasAction(SemanticsAction.tap) &&
            data.label.split('\n').first == label;
      }, describeMatch: (_) => 'something to tap called "$label"');

  Future<void> press(WidgetTester t, String label) async {
    t.semantics.tap(named(label).first);
    await settle(t);
  }

  // Back says where it goes, "Glass that merges, Back", but for the first page of a Navigator of its own.
  Future<void> back(WidgetTester t) async {
    final to = find.semantics.byLabel(RegExp(r'^(.+, )?Back$'));
    t.semantics.tap(to.first);
    await settle(t);
  }

  for (final (size, brightness) in const [
    (Size(402, 874), Brightness.light),
    (Size(1440, 900), Brightness.dark),
  ]) {
    testWidgets(
      'every page opens and goes back, ${brightness.name}, at ${size.width}',
      (t) async {
        final reader = t.ensureSemantics();
        await open(t, size: size, brightness: brightness);
        for (final MapEntry(key: page, value: part) in pages.entries) {
          await press(t, page);
          expect(find.semantics.byLabel(RegExp(part)), findsAny);
          await back(t);
          expect(named(page), findsAny);
        }
        reader.dispose();
      },
    );
  }

  testWidgets('what is playing opens its page out of its glass', (t) async {
    final reader = t.ensureSemantics();
    await open(t);
    await press(t, 'The tab bar');
    await press(t, 'Coast path, told by the warden');
    expect(find.text('Told by the warden'), findsOneWidget);
    await press(t, 'Play');
    await back(t);
    expect(find.text('Told by the warden'), findsNothing);
    expect(named('Pause'), findsAny);
    expect(t.takeException(), isNull);
    reader.dispose();
  });

  testWidgets('the album’s buttons each open something and take it back', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await open(t);
    await press(t, 'What a button opens');

    await press(t, 'More');
    await press(t, 'Newest first');
    expect(named('Newest first'), findsNothing);

    await press(t, 'Share');
    expect(find.text('In full size'), findsOneWidget);
    await t.tapAt(const Offset(200, 300));
    await settle(t);
    expect(find.text('In full size'), findsNothing);

    await press(t, 'Remove');
    await press(t, 'Remove');
    expect(find.text('9 photographs'), findsAny);

    await press(t, 'Add photographs');
    await press(t, 'Add three');
    await settle(t);
    expect(find.text('Add three'), findsNothing);

    await press(t, 'Photograph 9');
    await press(t, 'Like');
    await back(t);
    expect(named('Photograph 9'), findsAny);

    await press(t, 'Select');
    await press(t, 'Photograph 9');
    expect(find.text('1 chosen'), findsAny);
    await press(t, 'Done');
    expect(find.text('9 photographs'), findsAny);
    reader.dispose();
  });

  testWidgets('slower is for every page, and gone with the last', (t) async {
    final reader = t.ensureSemantics();
    await open(t);
    await t.scrollUntilVisible(find.byType(GlassSegmentedControl<double>), 240);
    await t.pumpAndSettle();
    await press(t, '5 ×');
    expect(timeDilation, 5);
    await t.pumpWidget(const SizedBox());
    expect(timeDilation, 1);
    reader.dispose();
  });
}
