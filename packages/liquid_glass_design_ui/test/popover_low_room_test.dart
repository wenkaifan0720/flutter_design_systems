import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A popover and a command palette with the keyboard up, in a phone's windows upright and on its side. Where its content is taller than the
// room, a popover's scrolls inside its glass, the field typed in in view and its button a scroll away; on a phone on its side it stands
// beside what it points at, where there is more room. A palette keeps its field and at least one whole command, rising over the bar's row.
void main() {
  // A window, its safe area and its keyboard.
  const windows = [
    ('402 x 874', Size(402, 874), FakeViewPadding(top: 62, bottom: 34), 336.0),
    ('320 x 568', Size(320, 568), FakeViewPadding(top: 20), 253.0),
    (
      '844 x 390',
      Size(844, 390),
      FakeViewPadding(left: 62, right: 62, bottom: 21),
      200.0,
    ),
    ('800 x 360', Size(800, 360), FakeViewPadding(top: 24), 200.0),
  ];

  Future<void> host(
    WidgetTester t,
    Size size,
    FakeViewPadding pad, {
    required double scale,
    required bool rtl,
    required WidgetBuilder page,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = pad
      ..viewPadding = pad;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(
      GlassApp(
        locale: rtl ? const Locale('ar') : const Locale('en', 'US'),
        supportedLocales: const [Locale('en', 'US'), Locale('ar')],
        debugShowCheckedModeBanner: false,
        home: Builder(builder: page),
      ),
    );
    await t.pumpAndSettle();
  }

  // The glass that holds both.
  Rect glassOf(WidgetTester t, Finder one, Finder other) {
    final both = find
        .ancestor(of: one, matching: find.byType(Glass))
        .evaluate()
        .firstWhere(
          (glass) => find
              .descendant(of: find.byWidget(glass.widget), matching: other)
              .evaluate()
              .isNotEmpty,
        );
    return t.getRect(find.byWidget(both.widget));
  }

  bool within(Rect inner, Rect outer) =>
      inner.top >= outer.top - .01 &&
      inner.bottom <= outer.bottom + .01 &&
      inner.left >= outer.left - .01 &&
      inner.right <= outer.right + .01;

  for (final (name, size, pad, keys) in windows) {
    for (final (how, scale, rtl) in [
      ('', 1.0, false),
      (', text at 200 %', 2.0, false),
      (', right to left', 1.0, true),
    ]) {
      testWidgets('a popover at $name with its keyboard up$how', (t) async {
        var open = false, saved = 0;
        await host(
          t,
          size,
          pad,
          scale: scale,
          rtl: rtl,
          page: (context) => StatefulBuilder(
            builder: (context, set) => Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 80, top: 70),
                child: GlassPopover(
                  open: open,
                  onOpenChanged: (on) => set(() => open = on),
                  content: (_) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: 240,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('New list'),
                          const SizedBox(height: 12),
                          const GlassTextField(key: Key('field')),
                          const SizedBox(height: 12),
                          GlassButton(
                            key: const Key('save'),
                            onPressed: () => saved++,
                            child: const Text('Save'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  child: GlassButton(
                    key: const Key('open'),
                    onPressed: () => set(() => open = true),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.tap(find.byKey(const Key('open')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('field')));
        await t.pump();
        expect(t.testTextInput.isVisible, isTrue);
        t.view.viewInsets = FakeViewPadding(bottom: keys);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final field = find.byKey(const Key('field')),
            save = find.byKey(const Key('save'));
        expect(
          Directionality.of(t.element(field)),
          rtl ? TextDirection.rtl : TextDirection.ltr,
        );
        final glass = glassOf(t, field, save);
        expect(glass.bottom, lessThanOrEqualTo(size.height - keys));
        expect(
          within(t.getRect(field), glass),
          isTrue,
          reason: 'the field in view',
        );
        if (!within(t.getRect(save), glass)) {
          // A scroll away.
          await t.dragFrom(
            glass.topCenter + const Offset(0, 6),
            const Offset(0, -300),
          );
          await t.pumpAndSettle();
          expect(within(t.getRect(save), glassOf(t, field, save)), isTrue);
        }
        await t.tap(save);
        await t.pumpAndSettle();
        expect(saved, 1);
      });

      testWidgets('a command palette at $name with its keyboard up$how', (
        t,
      ) async {
        var chosen = -1;
        await host(
          t,
          size,
          pad,
          scale: scale,
          rtl: rtl,
          page: (context) => Center(
            child: GlassButton(
              key: const Key('go'),
              onPressed: () => showGlassCommandPalette(
                context,
                commands: [
                  for (var i = 0; i < 12; i++)
                    GlassCommand(
                      label: 'Command $i',
                      onSelected: () => chosen = i,
                    ),
                ],
              ),
              child: const Text('Go'),
            ),
          ),
        );
        await t.tap(find.byKey(const Key('go')));
        await t.pump();
        expect(t.testTextInput.isVisible, isTrue);
        t.view.viewInsets = FakeViewPadding(bottom: keys);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final field = find.byType(EditableText),
            glass = glassOf(t, field, find.text('Command 0')),
            list = t.getRect(
              find.descendant(
                of: find.byType(GlassCommandPalette),
                matching: find.byType(SingleChildScrollView),
              ),
            );
        expect(glass.bottom, lessThanOrEqualTo(size.height - keys));
        expect(within(t.getRect(field), glass), isTrue, reason: 'its field');
        final whole = [
          for (var i = 0; i < 12; i++)
            if (within(
              t.getRect(
                find
                    .ancestor(
                      of: find.text('Command $i'),
                      matching: find.byType(MergeSemantics),
                    )
                    .first,
              ),
              list,
            ))
              i,
        ];
        expect(whole, isNotEmpty, reason: 'at least one whole command');
        await t.tap(find.text('Command ${whole.first}'));
        await t.pumpAndSettle();
        expect(chosen, whole.first);
      });
    }
  }

  // What an app may hold in a popover: lists that scroll by themselves fill the room there is, as before, and build only the rows that show.
  Widget list({bool shrinks = false}) => ListView(
    shrinkWrap: shrinks,
    children: [
      for (var i = 0; i < 30; i++) SizedBox(height: 44, child: Text('Row $i')),
    ],
  );
  final contents = <(String, WidgetBuilder, {bool lazy})>[
    ('a ListView', (_) => list(), lazy: true),
    (
      'a ListView 240 wide',
      (_) => SizedBox(width: 240, child: list()),
      lazy: true,
    ),
    (
      'a Column with an Expanded list',
      (_) => SizedBox(
        width: 240,
        child: Column(
          children: [
            const Text('Head'),
            Expanded(child: list()),
          ],
        ),
      ),
      lazy: true,
    ),
    (
      'a Column with a Flexible list that shrinks',
      (_) => SizedBox(
        width: 240,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Head'),
            Flexible(child: list(shrinks: true)),
          ],
        ),
      ),
      lazy: true,
    ),
    (
      'a ListView that shrinks',
      (_) => SizedBox(width: 240, child: list(shrinks: true)),
      lazy: true,
    ),
    (
      'a GlassList',
      (_) => SizedBox(
        width: 300,
        child: GlassList(
          children: [
            GlassListSection(
              children: [
                for (var i = 0; i < 30; i++)
                  GlassListRow(title: Text('Row $i'), onTap: () {}),
              ],
            ),
          ],
        ),
      ),
      lazy: false,
    ),
  ];
  for (final (what, content, :lazy) in contents) {
    for (final (where, size, pad, keys) in [
      (
        '402 x 874',
        const Size(402, 874),
        const FakeViewPadding(top: 62, bottom: 34),
        0.0,
      ),
      (
        '800 x 360 with its keyboard up',
        const Size(800, 360),
        const FakeViewPadding(top: 24),
        200.0,
      ),
    ]) {
      testWidgets('a popover holding $what at $where', (t) async {
        var open = false;
        await host(
          t,
          size,
          pad,
          scale: 1,
          rtl: false,
          page: (context) => StatefulBuilder(
            builder: (context, set) => Align(
              alignment: const Alignment(0, -.8),
              child: GlassPopover(
                open: open,
                onOpenChanged: (on) => set(() => open = on),
                content: content,
                child: GlassButton(
                  key: const Key('open'),
                  onPressed: () => set(() => open = true),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        t.view.viewInsets = FakeViewPadding(bottom: keys);
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('open')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final rows = find.textContaining('Row '),
            glass = glassOf(t, rows.first, find.text('Row 1'));
        expect(glass.bottom, lessThanOrEqualTo(size.height - (keys)));
        if (lazy) expect(rows.evaluate().length, lessThan(30));
        // Its last row a drag or a few away, whole in the glass.
        bool last() =>
            find.text('Row 29').evaluate().isNotEmpty &&
            within(t.getRect(find.text('Row 29')), glass);
        for (var i = 0; i < 20 && !last(); i++) {
          await t.dragFrom(glass.center, const Offset(0, -150));
          await t.pumpAndSettle();
        }
        expect(last(), isTrue);
        expect(glassOf(t, rows.first, find.text('Row 29')), glass);
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('a popover with room for its content does not scroll', (t) async {
    var open = false;
    await host(
      t,
      const Size(402, 874),
      const FakeViewPadding(top: 62, bottom: 34),
      scale: 1,
      rtl: false,
      page: (context) => StatefulBuilder(
        builder: (context, set) => Center(
          child: GlassPopover(
            open: open,
            onOpenChanged: (on) => set(() => open = on),
            content: (_) => const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Words'),
            ),
            child: GlassButton(
              key: const Key('open'),
              onPressed: () => set(() => open = true),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('open')));
    await t.pumpAndSettle();
    final at = t.getRect(find.text('Words'));
    await t.drag(find.text('Words'), const Offset(0, -100));
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Words')), at);
  });
}
