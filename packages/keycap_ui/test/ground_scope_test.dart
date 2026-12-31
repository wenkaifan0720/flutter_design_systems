// What a key stands on (5.2.0): on a card it sits in a socket cut into the
// card; on the plate it stands as it is, and a page with no scope pays
// nothing for it. Keyboard focus is light from under the key's foot, with no
// ring round it.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

final _shot = GlobalKey();

Widget _app(Widget child) => KeycapApp(
  brightness: Brightness.light,
  debugShowCheckedModeBanner: false,
  home: Align(
    alignment: Alignment.topLeft,
    child: RepaintBoundary(
      key: _shot,
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  ),
);

Future<ui.Image> _image(WidgetTester tester, Key key) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  addTearDown(image.dispose);
  return image;
}

Future<List<int>> _at(WidgetTester tester, ui.Image image, Offset at) async {
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
  return [data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2)];
}

int _far(List<int> a, List<int> b) =>
    [for (var k = 0; k < 3; k++) (a[k] - b[k]).abs()]
        .reduce((x, y) => x > y ? x : y);

Widget _key() => KeycapButton(onPressed: () {}, child: const Text('Pin'));

void main() {
  setUpAll(keycapLoadFonts);

  testWidgets('with no scope a part is on the plate; a card and a well say '
      'what theirs stand on', (tester) async {
    final seen = <String, KeycapGround>{};
    Widget probe(String name) => Builder(
      builder: (context) {
        seen[name] = KeycapGroundScope.of(context);
        return const SizedBox.square(dimension: 8);
      },
    );
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            probe('page'),
            KeycapCard(child: probe('card')),
            KeycapCard(child: KeycapWell(child: probe('well in card'))),
          ],
        ),
      ),
    );
    expect(seen['page'], KeycapGround.plate);
    expect(seen['card'], KeycapGround.card);
    expect(seen['well in card'], KeycapGround.well);
  });

  testWidgets('a key on a card sits in a socket; told it is on the plate it '
      'stands as it does on the page', (tester) async {
    await tester.pumpWidget(_app(KeycapCard(child: _key())));
    await tester.pumpAndSettle();
    final origin = tester.getTopLeft(find.byKey(_shot));
    final key = tester.getRect(find.byType(KeycapButton)).shift(-origin);
    // Just outside the key's top edge: the socket's shaded floor.
    final gap = Offset(key.center.dx, key.top - 1.5);
    final seated = await _at(tester, await _image(tester, _shot), gap);
    await tester.pumpWidget(
      _app(
        KeycapCard(
          child: KeycapGroundScope(ground: KeycapGround.plate, child: _key()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final standing = await _at(tester, await _image(tester, _shot), gap);
    expect(_far(seated, standing), greaterThan(12));
  });

  testWidgets('a page with no scope pays nothing: the same pixels and no '
      'more layers than with the plate named', (tester) async {
    await tester.pumpWidget(_app(_key()));
    await tester.pumpAndSettle();
    final plain = await _image(tester, _shot);
    final layers = tester.layers.length;
    await tester.pumpWidget(
      _app(KeycapGroundScope(ground: KeycapGround.plate, child: _key())),
    );
    await tester.pumpAndSettle();
    final named = await _image(tester, _shot);
    expect(tester.layers.length, layers);
    await expectLater(named, matchesReferenceImage(plain));
  });

  for (final brightness in Brightness.values) {
    testWidgets('focus is light from under the foot, deepest along the '
        'front, with nothing drawn on the key (${brightness.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        KeycapApp(
          brightness: brightness,
          debugShowCheckedModeBanner: false,
          home: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: _shot,
              child: Padding(padding: const EdgeInsets.all(24), child: _key()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final origin = tester.getTopLeft(find.byKey(_shot));
      final key = tester.getRect(find.byType(KeycapButton)).shift(-origin);
      final rest = await _image(tester, _shot);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final lit = await _image(tester, _shot);
      Future<int> moved(Offset at) async =>
          _far(await _at(tester, rest, at), await _at(tester, lit, at));
      final front = await moved(Offset(key.center.dx, key.bottom + 4));
      final back = await moved(Offset(key.center.dx, key.top - 4));
      expect(front, greaterThan(24), reason: 'light under the front');
      expect(front, greaterThan(back), reason: 'deepest along the front');
      // The face keeps its plastic: no ring is drawn on the cap.
      expect(await moved(key.center + const Offset(0, -6)), lessThan(12));
    });
  }
}
