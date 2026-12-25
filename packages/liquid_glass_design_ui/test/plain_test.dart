import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/nav.dart' show wordsDirection;

// The plain parts of our own design: the banner, the breadcrumb and the pagination. Apple draws none of them in glass.
void main() {
  Future<void> show(
    WidgetTester t,
    Widget home, {
    double width = 600,
    TextDirection way = TextDirection.ltr,
    bool contrast = false,
  }) async {
    t.view
      ..physicalSize = Size(width, 500)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: contrast),
          child: Directionality(
            textDirection: way,
            child: GlassScope(child: child!),
          ),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  Color? fillOf(WidgetTester t, String words) {
    for (final box in t.widgetList<Widget>(
      find.ancestor(
        of: find.text(words),
        matching: find.byWidgetPredicate(
          (w) => w is DecoratedBox || w is AnimatedContainer,
        ),
      ),
    )) {
      final d = switch (box) {
        DecoratedBox(:final decoration) => decoration,
        AnimatedContainer(:final decoration?) => decoration,
        _ => null,
      };
      if (d case ShapeDecoration(:final color?) when color.a > 0) return color;
      if (d case BoxDecoration(:final color?) when color.a > 0) return color;
    }
    return null;
  }

  test('words by their first letter', () {
    expect(wordsDirection('5 of 12'), TextDirection.ltr);
    expect(wordsDirection('5 من 12'), TextDirection.rtl);
    expect(wordsDirection('12'), isNull);
  });

  group('breadcrumb', () {
    const path = ['Photos', '2026', 'Portugal', 'Coast'];

    testWidgets(
      'the places above are buttons in the accent, the one you are in is words; a chevron between',
      (t) async {
        final chosen = <int>[];
        await show(
          t,
          Center(
            child: GlassBreadcrumb(items: path, onSelected: chosen.add),
          ),
        );
        for (final p in path) {
          expect(find.text(p), findsOneWidget);
        }
        expect(find.text('…'), findsNothing);
        await t.tap(find.text('2026'));
        await t.tap(find.text('Coast'));
        expect(chosen, [1]);
        expect(
          t.getSemantics(find.text('Photos')),
          isSemantics(isButton: true, label: 'Photos'),
        );
        // Right to left, the path starts at the right.
        await show(
          t,
          Center(
            child: GlassBreadcrumb(items: path, onSelected: chosen.add),
          ),
          way: TextDirection.rtl,
        );
        expect(
          t.getCenter(find.text('Photos')).dx,
          greaterThan(t.getCenter(find.text('Coast')).dx),
        );
      },
    );

    testWidgets('off, the places above are in the off tone, light and dark', (
      t,
    ) async {
      await show(t, const Center(child: GlassBreadcrumb(items: path)));
      Color? ink(String s) => t
          .widget<RichText>(
            find.descendant(of: find.text(s), matching: find.byType(RichText)),
          )
          .text
          .style
          ?.color;
      expect(ink('Photos'), const Color.fromRGBO(58, 58, 65, .296));
      await show(
        t,
        const Center(
          child: GlassBreadcrumb(items: path, brightness: Brightness.dark),
        ),
      );
      expect(ink('Photos'), const Color.fromRGBO(235, 235, 245, .291));
    });

    testWidgets(
      'at 200% in a narrow room, the place you are in still shows: the others fold into "…" before it, and it is cut short last',
      (t) async {
        final chosen = <int>[];
        await show(
          t,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: Center(
                child: GlassBreadcrumb(items: path, onSelected: chosen.add),
              ),
            ),
          ),
          width: 200,
        );
        expect(find.text('Coast'), findsOneWidget);
        expect(t.getSize(find.text('Coast')).width, greaterThan(20));
        expect(find.text('…'), findsOneWidget);
        expect(find.text('Photos'), findsNothing);
        expect(t.takeException(), isNull);
        await t.tap(find.text('…'));
        await t.pumpAndSettle();
        expect(find.text('Photos'), findsOneWidget);
        await t.tap(find.text('Photos'));
        await t.pumpAndSettle();
        expect(chosen, [0]);

        await show(
          t,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: Center(
                child: GlassBreadcrumb(items: path, onSelected: chosen.add),
              ),
            ),
          ),
          width: 200,
          way: TextDirection.rtl,
        );
        expect(find.text('Coast'), findsOneWidget);
        expect(
          t.getRect(find.text('Coast')).center.dx,
          lessThan(t.getRect(find.text('…')).center.dx),
        );
        expect(t.takeException(), isNull);
      },
    );

    testWidgets(
      'where the path is too long its middle folds into "…", whose menu goes to the places folded',
      (t) async {
        final chosen = <int>[];
        await show(
          t,
          Center(
            child: GlassBreadcrumb(items: path, onSelected: chosen.add),
          ),
          width: 260,
        );
        expect(find.text('…'), findsOneWidget);
        expect(find.text('Photos'), findsOneWidget);
        expect(find.text('Coast'), findsOneWidget);
        expect(find.text('2026'), findsNothing);
        await t.tap(find.text('…'));
        await t.pumpAndSettle();
        expect(find.text('2026'), findsOneWidget);
        await t.tap(find.text('2026'));
        await t.pumpAndSettle();
        expect(chosen, [1]);
      },
    );
  });

  group('banner', () {
    testWidgets(
      'with less motion it fades in its place, and the page moves at once',
      (t) async {
        var shown = false;
        late StateSetter set;
        await show(
          t,
          RawMotionScope(
            mode: RawMotionMode.reduced,
            child: MediaQuery(
              data: const MediaQueryData(),
              child: StatefulBuilder(
                builder: (context, s) {
                  set = s;
                  return Column(
                    children: [
                      GlassBanner(
                        visible: shown,
                        message: const Text('A new version is ready.'),
                      ),
                      const Text('Under it'),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        set(() => shown = true);
        await t.pump();
        await t.pump(const Duration(milliseconds: 100));
        final mid = t.getTopLeft(find.text('Under it')).dy;
        final fade = t
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.text('A new version is ready.'),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value;
        await t.pumpAndSettle();
        expect(mid, t.getTopLeft(find.text('Under it')).dy);
        expect(fade, inExclusiveRange(0, 1));
      },
    );

    testWidgets(
      'at the accessibility sizes its action goes under the message',
      (t) async {
        await show(
          t,
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Column(
              children: [
                GlassBanner(
                  message: Text('A new version is ready.'),
                  actionLabel: Text('Update'),
                  onAction: null,
                  onClose: null,
                ),
              ],
            ),
          ),
        );
        expect(
          t.getTopLeft(find.text('Update')).dy,
          greaterThan(t.getBottomLeft(find.text('A new version is ready.')).dy),
        );
        expect(t.takeException(), isNull);
      },
    );

    testWidgets(
      'it comes and goes, moving what is under it; its action and close button; a screen reader hears it come',
      (t) async {
        var shown = false, acted = 0, closed = 0;
        late StateSetter set;
        await show(
          t,
          StatefulBuilder(
            builder: (context, s) {
              set = s;
              return Column(
                children: [
                  GlassBanner(
                    visible: shown,
                    message: const Text('A new version is ready.'),
                    actionLabel: const Text('Update'),
                    onAction: () => acted++,
                    onClose: () => closed++,
                  ),
                  const Text('Under it'),
                ],
              );
            },
          ),
        );
        expect(find.text('A new version is ready.'), findsNothing);
        expect(t.getTopLeft(find.text('Under it')).dy, 0);
        set(() => shown = true);
        await t.pump();
        await t.pump(const Duration(milliseconds: 140));
        final mid = t.getTopLeft(find.text('Under it')).dy;
        await t.pumpAndSettle();
        final end = t.getTopLeft(find.text('Under it')).dy;
        expect(mid, inExclusiveRange(0, end));
        expect(end, greaterThan(40));
        expect(
          fillOf(t, 'A new version is ready.'),
          const Color(0xFF0088FF).withValues(alpha: .1),
        );
        await t.tap(find.text('Update'));
        await t.tap(find.bySemanticsLabel('Close'));
        expect((acted, closed), (1, 1));
        expect(
          t.getSemantics(
            find
                .ancestor(
                  of: find.text('A new version is ready.'),
                  matching: find.byType(Semantics),
                )
                .first,
          ),
          isSemantics(isLiveRegion: true),
        );
      },
    );
  });
}
