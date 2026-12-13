import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

Widget _wide(Widget child, {int art = 120}) =>
    SizedBox(width: art * 3.0, child: child);

void main() {
  setUpAll(loadSora);

  group('HologramDisclosure', () {
    testWidgets('a tap, Enter and Space open and close it', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        host(
          _wide(
            HologramDisclosure(
              title: const Text('Shipping'),
              onExpansionChanged: changes.add,
              child: const Text('Two to four days.'),
            ),
          ),
        ),
      );
      expect(find.text('Two to four days.'), findsNothing);
      await tester.tap(find.text('Shipping'));
      await tester.pumpAndSettle();
      expect(find.text('Two to four days.'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Two to four days.'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, [true, false, true]);
    });

    testWidgets('says it is a button that expands', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _wide(
            const HologramDisclosure(
              title: Text('Shipping'),
              initiallyExpanded: true,
              child: Text('Two to four days.'),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Shipping')),
        isSemantics(
          label: 'Shipping',
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('off, it does not open', (tester) async {
      await tester.pumpWidget(
        host(
          _wide(
            const HologramDisclosure(
              title: Text('Archive'),
              enabled: false,
              child: Text('Nothing here.'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing here.'), findsNothing);
    });

    testWidgets('opens at once under Reduce Motion', (tester) async {
      await tester.pumpWidget(
        host(
          reduce: true,
          _wide(
            const HologramDisclosure(
              title: Text('Shipping'),
              child: Text('Two to four days.'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Shipping'));
      await tester.pump();
      await tester.pump();
      // Whole at once: the reveal stands at its full height.
      final reveal = tester.widget<Align>(
        find
            .ancestor(
              of: find.text('Two to four days.'),
              matching: find.byType(Align),
            )
            .first,
      );
      expect(reveal.heightFactor, 1);
    });

    testWidgets('the chevron sits at the reading start', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            direction: rtl ? TextDirection.rtl : TextDirection.ltr,
            _wide(
              const HologramDisclosure(
                title: Text('Shipping'),
                child: Text('Body'),
              ),
            ),
          ),
        );
        final icon = tester.getCenter(find.byType(Icon)).dx;
        final words = tester.getCenter(find.text('Shipping')).dx;
        expect(icon < words, !rtl);
      }
    });
  });

  testWidgets('HologramAccordion: one open at a time closes the other', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        _wide(
          const HologramAccordion<String>(
            multiple: false,
            initiallyExpanded: {'a'},
            children: [
              HologramDisclosure(
                value: 'a',
                title: Text('First'),
                child: Text('Body one'),
              ),
              HologramDisclosure(
                value: 'b',
                title: Text('Second'),
                child: Text('Body two'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Body one'), findsOneWidget);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(find.text('Body one'), findsNothing);
    expect(find.text('Body two'), findsOneWidget);
  });

  group('HologramRefreshIndicator', () {
    testWidgets('a pull past the mark refreshes', (tester) async {
      var refreshed = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 240,
            height: 300,
            child: HologramRefreshIndicator(
              onRefresh: () async => refreshed++,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                children: const [SizedBox(height: 60, child: Text('Row'))],
              ),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Row'), const Offset(0, 260));
      await tester.pumpAndSettle();
      expect(refreshed, 1);
    });
  });

  group('HologramSectionHeader and HologramListGroup', () {
    testWidgets('the heading is a header; its key is pressed', (tester) async {
      var shown = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _wide(
            HologramSectionHeader(
              const Text('Today'),
              trailing: HologramLink(
                const Text('Show all'),
                onPressed: () => shown++,
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(label: 'Today', isHeader: true),
      );
      await tester.tap(find.text('Show all'));
      expect(shown, 1);
      handle.dispose();
    });

    testWidgets('a group names its rows and mirrors right to left', (
      tester,
    ) async {
      String? chosen;
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            direction: rtl ? TextDirection.rtl : TextDirection.ltr,
            _wide(
              HologramListGroup(
                header: const Text('Delivery'),
                footer: const Text('Post takes three days.'),
                children: [
                  HologramListRow(
                    title: const Text('Email'),
                    onTap: () => chosen = 'Email',
                  ),
                  HologramListRow(
                    title: const Text('Post'),
                    onTap: () => chosen = 'Post',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.tap(find.text('Post'));
        expect(chosen, 'Post');
        final header = tester.getRect(find.text('Delivery'));
        final row = tester.getRect(find.text('Email'));
        // The heading stands in line with the rows' words.
        expect(
          rtl ? row.right - header.right : header.left - row.left,
          moreOrLessEquals(0, epsilon: 1),
        );
        expect(
          tester.getTopLeft(find.text('Email')).dy,
          greaterThan(header.bottom),
        );
        expect(
          tester.getTopLeft(find.text('Post takes three days.')).dy,
          greaterThan(tester.getBottomLeft(find.text('Post')).dy),
        );
      }
    });

    testWidgets('a theme and a part restyle the heading', (tester) async {
      const themed = Color(0xFF112233);
      const own = Color(0xFF445566);
      Color ink() => tester
          .widget<DefaultTextStyle>(
            find
                .ancestor(
                  of: find.text('Today'),
                  matching: find.byType(DefaultTextStyle),
                )
                .first,
          )
          .style
          .color!;
      RawStyle paint(Color c) =>
          RawStyle(foregroundColor: WidgetStatePropertyAll(c));
      for (final style in <RawStyle?>[null, paint(own)]) {
        await tester.pumpWidget(
          HologramApp(
            theme: HologramThemeData.night().copyWith(
              sectionHeaderStyle: paint(themed),
            ),
            home: HologramSectionHeader(const Text('Today'), style: style),
          ),
        );
        expect(ink(), style == null ? themed : own);
      }
    });
  });
}
