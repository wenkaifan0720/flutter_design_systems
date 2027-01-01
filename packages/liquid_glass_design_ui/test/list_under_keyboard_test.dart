import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A GlassList that ends at an on-screen keyboard goes on under it, on a sheet and on a page: a keyboard has round corners, between which a cut
// row would be seen. It scrolls as if it ended there, so that a field in it and its last row are brought over the keyboard.
void main() {
  SceneBinding.instance;
  const size = Size(402, 874), keyboard = 330.0, line = 544.0;
  const red = Color(0xFFE00000), blue = Color(0xFF0030E0);

  // The keyboard comes to a page that is there.
  Future<Seen> show(
    WidgetTester t,
    Widget child, {
    double keys = keyboard,
  }) async {
    await ready(t, size: size);
    final up = ValueNotifier(0.0);
    addTearDown(up.dispose);
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.iOS,
        child: stage(
          ValueListenableBuilder(
            valueListenable: up,
            builder: (context, keys, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(viewInsets: EdgeInsets.only(bottom: keys)),
              child: child!,
            ),
            child: Overlay.wrap(child: child),
          ),
        ),
      ),
    );
    for (final to in [0.0, keys]) {
      up.value = to;
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }
    return see(t);
  }

  Widget sheet(Widget list, {double under = 0}) => GlassSheet(
    open: true,
    onOpenChanged: (_) {},
    content: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 60),
        Flexible(child: list),
        SizedBox(height: under),
      ],
    ),
    child: const SizedBox.expand(),
  );
  Widget page(Widget list, {double under = 0}) => Builder(
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        top: 60,
        bottom: MediaQuery.viewInsetsOf(context).bottom + under,
      ),
      child: list,
    ),
  );

  List<Widget> rows([int count = 40]) => [
    for (var i = 0; i < count; i++)
      SizedBox(height: 40, child: ColoredBox(color: i.isEven ? red : blue)),
  ];
  bool isRow(Seen seen, double y) {
    final [r, g, b] = seen.colour(Offset(size.width / 2, y));
    return g < 70 && (r - b).abs() > 120;
  }

  Rect list(WidgetTester t) => t.getRect(find.byType(GlassList));

  for (final (where, on) in [('a sheet', sheet), ('a page', page)]) {
    for (final shrink in [false, true]) {
      testWidgets(
        'on $where its rows go on under the keyboard, not over what is above${shrink ? ', also as high as its rows' : ''}',
        (t) async {
          final seen = await show(
            t,
            on(
              GlassList(
                background: false,
                shrinkWrap: shrink,
                padding: EdgeInsets.zero,
                children: rows(),
              ),
            ),
          );
          final box = list(t);
          expect(box.bottom, moreOrLessEquals(line, epsilon: .1));
          for (final y in [
            line - 20,
            line + 20,
            line + 150,
            size.height - 14,
          ]) {
            expect(isRow(seen, y), isTrue, reason: '$y');
          }
          expect(isRow(seen, box.top - 4), isFalse);
        },
      );
    }

    testWidgets('on $where its last row is scrolled over the keyboard', (
      t,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(
        t,
        on(
          GlassList(
            controller: scroll,
            padding: EdgeInsets.zero,
            children: [
              ...rows(),
              const SizedBox(key: Key('last'), height: 40),
            ],
          ),
        ),
      );
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await t.pump();
      expect(
        t.getRect(find.byKey(const Key('last'))).bottom,
        moreOrLessEquals(line, epsilon: .1),
      );
    });

    testWidgets('on $where a field in it is brought over the keyboard', (
      t,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await show(
        t,
        on(
          GlassList(
            padding: EdgeInsets.zero,
            children: [
              ...rows(12),
              GlassTextField(focusNode: focus, semanticLabel: 'Note'),
              ...rows(12),
            ],
          ),
        ),
      );
      focus.requestFocus();
      await t.pumpAndSettle();
      final field = t.getRect(find.byType(GlassTextField));
      expect(field.bottom, lessThanOrEqualTo(line));
      expect(field.top, greaterThan(list(t).top));
    });

    testWidgets('on $where the page under its cards goes on too', (t) async {
      final seen = await show(
        t,
        on(
          const GlassList(
            padding: EdgeInsets.zero,
            children: [SizedBox(height: 2000)],
          ),
        ),
      );
      // Without a seam at the keyboard's edge.
      for (var y = line - 10; y < size.height - 14; y++) {
        expect(seen.colour(Offset(size.width / 2, y)), [
          0xF2,
          0xF2,
          0xF7,
        ], reason: '$y');
      }
    });

    testWidgets('on $where it is cut off at what is between', (t) async {
      final seen = await show(
        t,
        on(
          GlassList(
            background: false,
            padding: EdgeInsets.zero,
            children: rows(),
          ),
          under: 50,
        ),
      );
      final foot = list(t).bottom;
      expect(foot, moreOrLessEquals(line - 48, epsilon: 5));
      expect(isRow(seen, foot - 3), isTrue);
      for (final y in [foot + 4, line + 4, line + 150]) {
        expect(isRow(seen, y), isFalse, reason: '$y');
      }
    });
  }

  testWidgets('the keyboard takes no list its scroll position', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    ScrollPosition? before;
    await show(
      t,
      page(
        GlassList(
          controller: scroll,
          children: [
            Builder(
              builder: (context) {
                before ??= Scrollable.of(context).position;
                return const SizedBox(height: 2000);
              },
            ),
          ],
        ),
      ),
    );
    expect(before, isNotNull);
    expect(scroll.position, same(before));
  });

  testWidgets('a sheet round a short form is as high as that', (t) async {
    await show(
      t,
      sheet(
        GlassList(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          children: rows(5),
        ),
      ),
      keys: 0,
    );
    // Drawn a little narrower than the screen.
    final box = list(t);
    expect(
      box.height,
      moreOrLessEquals(200 * box.width / size.width, epsilon: .1),
    );
    expect(box.bottom, moreOrLessEquals(size.height - 8, epsilon: .1));
  });
}
