import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    GlossApp(
      brightness: brightness,
      home: GlossScreen(body: Center(child: child)),
    );

GlossSurfaceDecoration _keyFace(WidgetTester tester, String words) => tester
    .widget<AnimatedGlossSurface>(
      find
          .ancestor(
            of: find.text(words),
            matching: find.byType(AnimatedGlossSurface),
          )
          .first,
    )
    .decoration;

void main() {
  testWidgets('a part stands on the page with no ground above it', (
    tester,
  ) async {
    late GlossGround ground;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            ground = GlossGroundScope.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(ground, GlossGround.page);
  });

  testWidgets(
    "a card's, a dialog's and a list group's parts know their ground",
    (tester) async {
      final grounds = <String, GlossGround>{};
      Widget probe(String name) => Builder(
        builder: (context) {
          grounds[name] = GlossGroundScope.of(context);
          return Text(name);
        },
      );
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: Column(
              children: [
                GlossCard(child: probe('card')),
                GlossDialog(title: probe('dialog')),
                GlossWell(children: [GlossListTile(title: probe('well'))]),
              ],
            ),
          ),
        ),
      );
      expect(grounds, {
        'card': GlossGround.glaze,
        'dialog': GlossGround.glaze,
        'well': GlossGround.well,
      });
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets('${brightness.name}: a key casts its shadow on the page and '
        'none on a glazed card', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlossButton(onPressed: () {}, child: const Text('On the page')),
              GlossCard(
                child: GlossButton(
                  onPressed: () {},
                  child: const Text('On the card'),
                ),
              ),
            ],
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyFace(tester, 'On the page').shadows, isNull);
      expect(_keyFace(tester, 'On the card').shadows, isEmpty);
      expect(_keyFace(tester, 'On the card').lift, greaterThan(0));
    });

    testWidgets("${brightness.name}: an app's own shadows stay on a card", (
      tester,
    ) async {
      const own = [BoxShadow(color: Color(0x33000000), blurRadius: 4)];
      await tester.pumpWidget(
        _app(
          GlossCard(
            child: GlossButton(
              onPressed: () {},
              style: GlossButton.styleFrom(shadows: own),
              child: const Text('Mine'),
            ),
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyFace(tester, 'Mine').shadows, own);
    });
  }
}
