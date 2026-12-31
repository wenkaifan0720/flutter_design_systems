import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What a list's card, a card and a board's card look like on a page: on a Mac's white one a light grey, as in a grouped form's window, white
// on one an app makes grey, and in the dark a step lighter than the window.
void main() {
  SceneBinding.instance;
  const white = Color(0xFFFFFFFF),
      grey = Color(0xFFF2F2F7),
      window = Color(0xFF1E1E1E),
      black = Color(0xFF000000);

  Widget page(Color? color, {required bool desk, bool dark = false}) {
    final host = Directionality(
      textDirection: TextDirection.ltr,
      child: GlassHost(
        pageColor: color,
        brightness: dark ? Brightness.dark : Brightness.light,
        child: Column(
          children: [
            const GlassListSection(
              margin: EdgeInsets.all(20),
              children: [
                SizedBox(height: 40, width: double.infinity),
                SizedBox(height: 40, width: double.infinity),
              ],
            ),
            const GlassCard(
              shadow: false,
              child: SizedBox(height: 40, width: 200),
            ),
            Expanded(
              child: GlassBoard<String>(
                columns: const [
                  RawBoardColumn(id: 0, label: 'To do', items: ['One']),
                ],
                labelOf: (item) => item,
                itemBuilder: (context, item) =>
                    const SizedBox(height: 40, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
    return MediaQuery(
      data: const MediaQueryData(size: Size(440, 480)),
      child: desk
          ? GlassSizes.desktop(child: host)
          : GlassSizes.touch(child: host),
    );
  }

  // The list's card, the line between its rows, the card, the board's card.
  Future<List<int>> look(WidgetTester t, Widget page) async {
    await ready(t);
    await t.pumpWidget(page);
    final seen = await seeLast(t, 30);
    final list = t.getRect(find.byType(GlassListSection)),
        plain = t.getRect(find.byType(GlassCard)),
        board = t.getRect(find.byType(GlassBoard<String>));
    int at(Offset p) {
      final [r, g, b] = seen.colour(p);
      return (r + g + b) ~/ 3;
    }

    // Down the list's middle: the colour that covers most, and the one of the line.
    final down = [
      for (var y = list.top.round(); y < list.bottom.round(); y++)
        at(Offset(list.center.dx, y.toDouble())),
    ];
    final fill = at(Offset(list.center.dx, list.center.dy - 20));
    final middle = down.length ~/ 2;
    final line = down
        .sublist(middle - 6, middle + 6)
        .firstWhere((c) => c != fill, orElse: () => fill);
    return [
      fill,
      line,
      at(plain.center),
      at(board.topLeft + const Offset(60, 60)),
    ];
  }

  testWidgets('a Mac\'s cards are a light grey on a white page', (t) async {
    expect(await look(t, page(white, desk: true)), [247, 235, 247, 247]);
  });

  testWidgets('and so they are in an app that gives no page colour', (t) async {
    expect(await look(t, page(null, desk: true)), [247, 235, 247, 247]);
  });

  testWidgets('a Mac\'s cards are white over a picture an app draws', (
    t,
  ) async {
    expect(
      (await look(t, page(const Color(0x00000000), desk: true))).first,
      255,
    );
  });

  testWidgets('a Mac\'s cards are white on a page an app makes grey', (
    t,
  ) async {
    expect(await look(t, page(grey, desk: true)), [255, 235, 255, 255]);
  });

  for (final (name, color) in [
    ('its window\'s grey', window),
    ('black', black),
  ]) {
    testWidgets('a Mac\'s cards are lighter than $name in the dark', (t) async {
      expect(await look(t, page(color, desk: true, dark: true)), [
        37,
        47,
        37,
        37,
      ]);
    });
  }

  testWidgets(
    'a phone\'s and an iPad\'s are white on their grey page, the board\'s too',
    (t) async {
      final [list, _, card, board] = await look(t, page(grey, desk: false));
      expect([list, card, board], [255, 255, 255]);
    },
  );

  testWidgets(
    'on a white page or an unknown one their board\'s cards are grey',
    (t) async {
      expect((await look(t, page(white, desk: false))).last, 243);
      expect((await look(t, page(null, desk: false))).last, 243);
    },
  );

  testWidgets('a message that came in shows on a Mac\'s card in the dark', (
    t,
  ) async {
    await ready(t);
    Widget message() => const GlassChatBubble(
      side: RawChatSide.incoming,
      text: 'The footbridge. The path leads right to it.',
    );
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(440, 480)),
        child: GlassSizes.desktop(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassHost(
              pageColor: window,
              brightness: Brightness.dark,
              child: Column(
                children: [
                  message(),
                  GlassListSection(children: [message()]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final seen = await seeLast(t, 30);
    int fill(int i) => seen
        .colour(
          t.getRect(find.byType(GlassChatBubble).at(i)).topLeft +
              const Offset(24, 3),
        )
        .first;

    expect([fill(0), fill(1)], [38, 45]);
  });
}
