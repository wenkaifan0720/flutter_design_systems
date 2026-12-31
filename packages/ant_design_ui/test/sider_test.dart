import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final dark in [true, false]) {
    testWidgets('a ${dark ? 'dark' : 'light'} side is drawn in and out '
        'with room for its rows all the way', (tester) async {
      Widget side({required bool collapsed}) => Row(
        children: [
          SizedBox(
            height: 400,
            child: AntSider(
              dark: dark,
              collapsed: collapsed,
              child: AntMenu<int>(
                dark: dark,
                collapsed: collapsed,
                value: 0,
                onChanged: (_) {},
                items: const [
                  AntMenuItem(
                    value: 0,
                    label: 'Everything that is open',
                    icon: AntIcon(AntIcons.homeOutlined),
                    extra: AntBadge(count: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

      await show(tester, side(collapsed: true));
      for (final collapsed in [false, true]) {
        await show(tester, side(collapsed: collapsed));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(AntSider)).width,
          collapsed ? 80 : 200,
        );
      }
    });
  }

  testWidgets('a menu is collapsed with the side around it, unless it says so '
      'itself', (tester) async {
    Future<double> menu({required bool side, bool? own}) async {
      await show(
        tester,
        SizedBox(
          height: 400,
          child: AntSider(
            collapsed: side,
            child: AntMenu<int>(
              collapsed: own,
              value: 0,
              onChanged: (_) {},
              items: const [
                AntMenuItem(
                  value: 0,
                  label: 'Today',
                  icon: AntIcon(AntIcons.homeOutlined),
                ),
              ],
            ),
          ),
        ),
        theme: AntThemeData.light(formFactor: AntFormFactor.desktop),
      );
      return tester.getSize(find.byType(AntMenu<int>)).width;
    }

    final name = find.text('Today');
    expect(await menu(side: false), 200);
    expect(name, findsOneWidget);
    expect(await menu(side: true), 80);
    expect(name, findsNothing);
    expect(await menu(side: false), 200);
    expect(name, findsOneWidget);
    await menu(side: true, own: false);
    expect(name, findsOneWidget);
    // As wide as the side, with the icons alone.
    await menu(side: false, own: true);
    expect(name, findsNothing);
  });

  group('the side says how dark its menu is:', () {
    const pink = Color(0xFFFFE3EE), white = Color(0xFFFFFFFF);
    const deep = Color(0xFF001529), plum = Color(0xFF1E1A3A);
    final light = AntThemeData.light(formFactor: AntFormFactor.desktop);
    AntThemeData sided(Color color) => light.copyWith(
      desktop: light.desktop.copyWith(
        colors: light.desktop.colors.copyWith(sider: color),
      ),
    );
    Widget side({bool? dark, bool? menuDark, AntStyle? style}) => SizedBox(
      height: 400,
      child: AntSider(
        dark: dark,
        style: style,
        onCollapsed: (_) {},
        header: const SizedBox(height: 40, child: Text('Stint')),
        footer: const Text('Version 5'),
        child: AntMenu<int>(
          dark: menuDark,
          value: 0,
          onChanged: (_) {},
          initiallyOpen: const {1},
          items: const [
            AntMenuItem(value: 0, label: 'Today'),
            AntMenuItem(
              value: 1,
              label: 'Projects',
              children: [AntMenuItem(value: 2, label: 'Harbour film')],
            ),
          ],
        ),
      ),
    );
    Color inkOf(WidgetTester tester, String words) => tester
        .renderObject<RenderParagraph>(find.text(words))
        .text
        .style!
        .color!;
    // The ground at the head, in the menu, under an open name and at the foot.
    Future<List<Color>> grounds(WidgetTester tester) async {
      final box = tester.getRect(find.byType(AntSider));
      final inner = tester.getRect(find.text('Harbour film'));
      final row = tester.getRect(find.text('Projects'));
      return [
        await pixel(tester, box.topCenter + const Offset(60, 5)),
        await pixel(tester, Offset(box.left + 2, row.center.dy)),
        await pixel(tester, Offset(box.left + 2, inner.center.dy)),
        await pixel(tester, box.bottomLeft + const Offset(4, -4)),
      ];
    }

    testWidgets('deep blue with white words as it comes', (tester) async {
      await show(tester, side(), theme: light);
      expect(await grounds(tester), [
        deep,
        deep,
        const Color(0xFF000C17),
        const Color(0xFF002140),
      ]);
      expect(inkOf(tester, 'Stint'), white);
      expect(inkOf(tester, 'Version 5'), white);
      expect(inkOf(tester, 'Projects'), white.withValues(alpha: 0.65));
    });

    testWidgets('dark words on a light one, in the theme or in its style', (
      tester,
    ) async {
      for (final (theme, style) in [
        (sided(pink), null),
        (light, const AntStyle(backgroundColor: WidgetStatePropertyAll(pink))),
      ]) {
        await show(tester, side(style: style), theme: theme);
        final at = await grounds(tester);
        expect([at[0], at[1], at[3]], [pink, pink, isNot(deep)]);
        for (final words in ['Stint', 'Version 5', 'Projects']) {
          expect(inkOf(tester, words), light.desktop.colors.text);
        }
      }
    });

    testWidgets('nothing stays blue on another dark one', (tester) async {
      await show(tester, side(), theme: sided(plum));
      final at = await grounds(tester);
      expect(at.take(2), [plum, plum]);
      for (final ground in at) {
        expect(ground.r, greaterThan(0));
      }
      expect(inkOf(tester, 'Projects'), white.withValues(alpha: 0.65));
    });

    testWidgets('what the side or the menu says itself goes first', (
      tester,
    ) async {
      await show(tester, side(dark: false), theme: light);
      expect((await grounds(tester)).take(2), [white, white]);
      expect(inkOf(tester, 'Projects'), light.desktop.colors.text);
      await show(tester, side(menuDark: false), theme: light);
      expect((await grounds(tester)).take(2), [deep, white]);
      expect(inkOf(tester, 'Projects'), light.desktop.colors.text);
    });

    testWidgets('a menu without a side is light', (tester) async {
      await show(
        tester,
        AntMenu<int>(
          value: null,
          onChanged: (_) {},
          items: const [AntMenuItem(value: 0, label: 'Today')],
        ),
        theme: light,
      );
      expect(inkOf(tester, 'Today'), light.desktop.colors.text);
    });
  });

  for (final direction in TextDirection.values) {
    testWidgets('a message stands in the middle of the page beside the side, '
        '${direction.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late BuildContext page;
      Future<void> pump({required bool collapsed}) async {
        await tester.pumpWidget(
          AntApp(
            debugShowCheckedModeBanner: false,
            theme: AntThemeData.light(),
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: AntLayout(
              sider: AntSider(collapsed: collapsed, child: const SizedBox()),
              child: Builder(
                builder: (context) {
                  page = context;
                  return const Center(child: Text('The page'));
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump(collapsed: false);
      showAntMessage(
        page,
        const SizedBox(width: 60, child: Text('Moved')),
        semanticLabel: 'Moved',
        persist: true,
      );
      await tester.pumpAndSettle();
      double off() {
        final box = tester.getRect(
          find
              .ancestor(
                of: find.text('Moved'),
                matching: find.byType(AntSurface),
              )
              .first,
        );
        return box.center.dx - tester.getCenter(find.text('The page')).dx;
      }

      expect(off(), moreOrLessEquals(0, epsilon: 0.5));
      await pump(collapsed: true);
      expect(off(), moreOrLessEquals(0, epsilon: 0.5));
    });
  }
}
