import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A list's rows under a Mac's pointer: one that is carried keeps its size, and one whose context menu is open has a ring.
void main() {
  SceneBinding.instance;
  const white = Color(0xFFF2F2F7);
  const names = ['Ada', 'Ben', 'Cleo'];

  Widget page(
    Widget list, {
    required bool desk,
    TextDirection way = TextDirection.ltr,
  }) => stage(
    Localizations(
      locale: const Locale('en'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Directionality(
        textDirection: way,
        child: Overlay.wrap(
          child: Center(
            child: SizedBox(
              width: 400,
              child: desk
                  ? GlassSizes.desktop(child: list)
                  : GlassSizes.touch(child: list),
            ),
          ),
        ),
      ),
    ),
    color: white,
  );

  Future<void> onMac(Future<void> Function() act) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await act();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  }

  for (final desk in [true, false]) {
    testWidgets(
      desk
          ? 'a row carried by a mouse keeps its size on a Mac'
          : 'a row carried on an iPad grows a little',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          page(
            GlassReorderableSection<String>(
              items: names,
              labelOf: (name) => name,
              onReorder: (_, _) {},
              itemBuilder: (context, name, grabber) => GlassListRow(
                key: ValueKey(name),
                title: Text(name),
                trailing: grabber,
              ),
            ),
            desk: desk,
          ),
        );
        Rect row(Finder of) => t.getRect(of);
        final rest = row(find.byType(GlassListRow).at(1));
        final drag = await t.startGesture(
          t.getCenter(find.text('Ben')),
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < 4; i++) {
          await drag.moveBy(const Offset(0, 3));
          await t.pump(const Duration(milliseconds: 100));
        }
        final carried = row(find.byType(GlassListRow).last);
        expect(carried.top, isNot(rest.top));
        expect(
          carried.height / carried.width,
          moreOrLessEquals(rest.height / rest.width, epsilon: .001),
        );
        expect(
          carried.width,
          desk ? moreOrLessEquals(rest.width) : greaterThan(rest.width + 8),
        );
        await drag.up();
        await t.pumpAndSettle();
      },
    );
  }

  Widget menued(Widget child) => GlassContextMenu(
    semanticLabel: 'Person',
    items: [GlassMenuItem(label: 'Write', onPressed: () {})],
    child: child,
  );

  // The rows' left edge in the middle of each, a point in: the ring's or the card's.
  List<List<int>> edges(WidgetTester t, Seen seen) => [
    for (final name in names)
      seen.colour(
        Offset(
          t.getRect(find.widgetWithText(GlassListRow, name)).left + 1,
          t.getCenter(find.text(name)).dy,
        ),
      ),
  ];
  // A menu's shadow reaches over the rows beside it.
  Matcher near(List<int> colour) =>
      pairwiseCompare<int, int>(colour, (a, b) => (a - b).abs() <= 6, 'near');
  const card = [255, 255, 255];
  final blue = [
    inInclusiveRange(0, 4),
    inInclusiveRange(96, 104),
    inInclusiveRange(221, 229),
  ];

  Future<TestGesture> rightClick(WidgetTester t, String name) async {
    final hand = await t.startGesture(
      t.getCenter(find.text(name)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await t.pump();
    return hand;
  }

  for (final way in TextDirection.values) {
    testWidgets(
      'a row whose menu a right click opens has a ring until it shuts, ${way.name}',
      (t) => onMac(() async {
        await ready(t);
        await t.pumpWidget(
          page(
            way: way,
            GlassListSection(
              children: [
                for (final name in names)
                  menued(
                    GlassListRow(
                      title: Text(name),
                      selected: name == 'Cleo',
                      onTap: () {},
                    ),
                  ),
              ],
            ),
            desk: true,
          ),
        );
        final rest = edges(t, await see(t));
        expect(rest[0], card);
        expect(rest[1], card);
        final hand = await rightClick(t, 'Ben');
        var now = edges(t, await see(t));
        expect(now[1], blue, reason: 'at once, as the button comes down');
        expect(now[0], near(card));
        expect(now[2], near(rest[2]));
        await hand.up();
        await t.pumpAndSettle();
        now = edges(t, await see(t));
        expect(now[1], blue);
        // Within it the row is as it was.
        final ben = t.getRect(find.widgetWithText(GlassListRow, 'Ben'));
        expect(
          (await see(t)).colour(ben.centerLeft + const Offset(4, 0)),
          near(card),
        );
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(edges(t, await see(t)), rest);
        // Round a row that is chosen in the accent it is thinner, with two clear points within it, as AppKit's.
        await (await rightClick(t, 'Cleo')).up();
        await t.pumpAndSettle();
        now = edges(t, await see(t));
        expect(now[0], near(card));
        expect(now[1], near(card));
        final cleo = t.getRect(find.widgetWithText(GlassListRow, 'Cleo')),
            seen = await see(t);
        List<int> at(double x) => seen.colour(cleo.centerLeft + Offset(x, 0));
        expect(at(.5), blue);
        expect(at(1.5), near(card));
        expect(at(2.5), near(card));
        expect(at(3.5), blue);
      }),
    );
  }

  testWidgets(
    'a row of a list that can be edited has the ring too',
    (t) => onMac(() async {
      await ready(t);
      await t.pumpWidget(
        page(
          RawListSelection<String>(
            values: names,
            selected: const {},
            multiple: true,
            onChanged: (_) {},
            child: GlassListSection(
              children: [
                for (final name in names)
                  menued(
                    RawListSelectionItem<String>(
                      value: name,
                      builder: (context, item) => GlassListRow(
                        title: Text(name),
                        focusNode: item.focusNode,
                        onTap: item.press,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          desk: true,
        ),
      );
      await (await rightClick(t, 'Ben')).up();
      await t.pumpAndSettle();
      final now = edges(t, await see(t));
      expect(now[0], near(card));
      expect(now[1], blue);
    }),
  );

  testWidgets(
    "a card's own menu rings none of its rows",
    (t) => onMac(() async {
      await ready(t);
      await t.pumpWidget(
        page(
          menued(
            GlassListSection(
              children: [
                for (final name in names) GlassListRow(title: Text(name)),
              ],
            ),
          ),
          desk: true,
        ),
      );
      final rest = edges(t, await see(t));
      await (await rightClick(t, 'Ben')).up();
      await t.pumpAndSettle();
      expect(find.text('Write'), findsOneWidget);
      final now = edges(t, await see(t));
      for (var i = 0; i < 3; i++) {
        expect(now[i], near(rest[i]));
      }
    }),
  );
}
