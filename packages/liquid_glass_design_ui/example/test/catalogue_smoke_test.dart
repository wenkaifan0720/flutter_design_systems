import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

// The page of every part (example #/parts): it builds and scrolls from top to bottom on a phone and a desktop, with each of its switches,
// and what its buttons open opens.

Future<void> walk(
  WidgetTester t,
  Size size, {
  List<String> flips = const [],
}) async {
  t.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.runAsync(() async {
    await loadGlass();
    await (FontLoader('Plex')
          ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
          ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
        .load();
  });
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF0088FF),
      builder: (context, _) => const Catalogue(),
    ),
  );
  await t.pump(const Duration(seconds: 1));
  for (final flip in flips) {
    // On a right-to-left page the gallery marks its English words left to right.
    final label = find
        .byWidgetPredicate(
          (w) => w is Text && w.data?.replaceAll('\u200E', '') == flip,
        )
        .first;
    final row = find.ancestor(of: label, matching: find.byType(Row)).first;
    final sw = find.descendant(of: row, matching: find.byType(GlassSwitch));
    await t.tap(sw.first);
    await t.pump(const Duration(seconds: 1));
  }
  // Down the whole page, a screen at a time.
  final list = find.byType(Scrollable).first;
  for (var i = 0; i < 80; i++) {
    final state = t.state<ScrollableState>(list);
    if (state.position.pixels >= state.position.maxScrollExtent) break;
    state.position.jumpTo(state.position.pixels + size.height * .8);
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pump(const Duration(seconds: 1));
}

void main() {
  for (final f in [
    'Dark',
    'Clear glass',
    'Right to left',
    'Text 200 %',
    'Reduce Motion',
  ]) {
    testWidgets(
      'only $f',
      (t) async => walk(t, const Size(390, 844), flips: [f]),
    );
  }
  testWidgets('phone', (t) async => walk(t, const Size(390, 844)));
  testWidgets('desktop', (t) async => walk(t, const Size(1440, 900)));
  testWidgets(
    'phone dark clear rtl 200',
    (t) async => walk(
      t,
      const Size(390, 844),
      flips: [
        'Dark',
        'Clear glass',
        'Right to left',
        'Text 200 %',
        'Reduce Motion',
      ],
    ),
  );
  testWidgets(
    'desktop 200',
    (t) async => walk(t, const Size(1440, 900), flips: ['Text 200 %']),
  );
  // A glass button acts over a few frames, and what it opens comes in over more: one long pump is one frame.
  Future<void> frames(WidgetTester t) async {
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('opens things', (t) async {
    t.view
      ..physicalSize = const Size(390, 844) * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await loadGlass();
      await (FontLoader('Plex')
            ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
            ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
          .load();
    });
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => const Catalogue(),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Overlays', findRichText: true).first);
    await frames(t);
    await Scrollable.ensureVisible(
      t.element(find.text('Open a sheet', skipOffstage: false)),
      alignment: .5,
    );
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Open a sheet', findRichText: true));
    await frames(t);
    expect(find.text('A sheet', findRichText: true), findsWidgets);
    await t.tap(find.text('Done', findRichText: true));
    await frames(t);
    await Scrollable.ensureVisible(
      t.element(find.text('With a tail', skipOffstage: false)),
      alignment: .5,
    );
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('With a tail', findRichText: true));
    await frames(t);
    expect(
      find.text('Three walks, twelve photographs', findRichText: true),
      findsOneWidget,
    );
    await t.tapAt(const Offset(20, 400));
    await frames(t);
    await Scrollable.ensureVisible(
      t.element(find.text('Two actions', skipOffstage: false)),
      alignment: .5,
    );
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Two actions', findRichText: true));
    await frames(t);
    expect(find.text('Clear the list?', findRichText: true), findsOneWidget);
    await t.tap(find.text('Cancel', findRichText: true));
    await frames(t);
    await Scrollable.ensureVisible(
      t.element(find.text('Meadow above the pass', skipOffstage: false)),
      alignment: .5,
    );
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Meadow above the pass', findRichText: true));
    await frames(t);
    expect(
      find.text('Meadow above the pass', findRichText: true),
      findsWidgets,
    );
  });
}
