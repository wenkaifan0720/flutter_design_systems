import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

List<String>? _order;
final _saved = <List<String>>[];
final _pressed = <String>[];

Widget _app({
  TextDirection way = TextDirection.ltr,
  GlassDevice device = GlassDevice.desktop,
  bool still = false,
}) => GlassApp(
  device: device,
  home: Directionality(
    textDirection: way,
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              GlassNavigationBar(
                trailing: [
                  GlassCustomizableGroup(
                    order: _order,
                    onOrderChanged: (ids) => setState(() {
                      _order = ids;
                      _saved.add(ids);
                    }),
                    items: [
                      for (final id in ['a', 'b', 'c', 'd', 'e'])
                        GlassCustomizableItem(
                          id: id,
                          removable: id != 'b',
                          shownAtFirst: id != 'e',
                          item: GlassBarItem(
                            icon: SizedBox.square(
                              key: ValueKey('icon $id'),
                              dimension: 20,
                            ),
                            semanticLabel: id,
                            onPressed: () => _pressed.add(id),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

Finder _icon(String id) => find.byKey(ValueKey('icon $id'));

List<String> _seen(WidgetTester tester) {
  final ids = [
    for (final id in ['a', 'b', 'c', 'd', 'e'])
      if (_icon(id).evaluate().isNotEmpty) id,
  ];
  return ids..sort(
    (a, b) => tester
        .getCenter(_icon(a).first)
        .dx
        .compareTo(tester.getCenter(_icon(b).first).dx),
  );
}

Future<TestGesture> _hold(WidgetTester tester, String id) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  return tester.startGesture(
    tester.getCenter(_icon(id)),
    kind: PointerDeviceKind.mouse,
  );
}

void main() {
  setUp(() {
    _order = null;
    _saved.clear();
    _pressed.clear();
  });
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('the order: the app\'s, ids it does not know, and what stays', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    expect(_seen(tester), ['a', 'b', 'c', 'd']);
    _order = ['e', 'gone', 'c', 'e'];
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(_seen(tester), ['e', 'c', 'b']);
  }, variant: mac);

  for (final way in TextDirection.values) {
    testWidgets('makes room in the frame the pointer moves in, $way', (
      tester,
    ) async {
      await tester.pumpWidget(_app(way: way));
      await tester.pumpAndSettle();
      final a = tester.getCenter(_icon('a')),
          b = tester.getCenter(_icon('b')),
          c = tester.getCenter(_icon('c')),
          step = b - a;
      final mouse = await _hold(tester, 'a');
      await mouse.moveBy(step * .2);
      await mouse.moveBy(step * .9);
      await tester.pump();
      // Drawn from where it was, on its way already, while the carried one is under the pointer.
      expect(
        tester.getCenter(_icon('b')).dx,
        moreOrLessEquals(b.dx, epsilon: .5),
      );
      expect(
        tester.getCenter(_icon('a').last).dx,
        moreOrLessEquals(a.dx + step.dx * 1.1),
      );
      await tester.pump(const Duration(milliseconds: 60));
      final going = tester.getCenter(_icon('b')).dx;
      expect((going - b.dx) / (a.dx - b.dx), inExclusiveRange(.05, .95));
      expect(
        tester.getCenter(_icon('c')).dx,
        moreOrLessEquals(c.dx, epsilon: .5),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.getCenter(_icon('b')).dx,
        moreOrLessEquals(a.dx, epsilon: .5),
      );
      expect(_saved, isEmpty);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_saved, [
        ['b', 'a', 'c', 'd'],
      ]);
      expect(tester.getCenter(_icon('a')).dx, moreOrLessEquals(b.dx));
      expect(_pressed, isEmpty);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    }, variant: mac);
  }

  testWidgets('out of the bar takes it away, but not one that stays', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    for (final id in ['b', 'c']) {
      final mouse = await _hold(tester, id);
      await mouse.moveBy(const Offset(0, 30));
      await mouse.moveBy(const Offset(0, 90));
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    }
    expect(_saved, [
      ['a', 'b', 'd'],
    ]);
    expect(_seen(tester), ['a', 'b', 'd']);
  }, variant: mac);

  testWidgets('the glass goes along with the line, from the width it had', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    double wide() => tester.getSize(find.byType(GlassButtonGroup).first).width;
    final four = wide();
    final mouse = await _hold(tester, 'd');
    await mouse.moveBy(const Offset(0, 30));
    await mouse.moveBy(const Offset(0, 90));
    await tester.pump();
    expect(wide(), moreOrLessEquals(four, epsilon: .5));
    await tester.pump(const Duration(milliseconds: 60));
    expect(wide(), inExclusiveRange(four - 35, four - 1));
    await tester.pump(const Duration(seconds: 1));
    expect(wide(), moreOrLessEquals(four - 36, epsilon: .5));
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  }, variant: mac);

  testWidgets('without the key a button is a button, and a phone\'s stays', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(_icon('a'), kind: PointerDeviceKind.mouse);
    expect(_pressed, ['a']);
    await tester.pumpWidget(_app(device: GlassDevice.mobile));
    await tester.pumpAndSettle();
    final mouse = await _hold(tester, 'a');
    await mouse.moveBy(const Offset(60, 0));
    await mouse.up();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(_saved, isEmpty);
  }, variant: mac);

  testWidgets(
    'a carry that is broken off changes nothing; less motion goes at once',
    (tester) async {
      await tester.pumpWidget(_app(still: true));
      await tester.pumpAndSettle();
      final a = tester.getCenter(_icon('a')),
          step = tester.getCenter(_icon('b')) - a;
      final mouse = await _hold(tester, 'a');
      await mouse.moveBy(step * .2);
      await mouse.moveBy(step * .9);
      await tester.pump();
      expect(tester.getCenter(_icon('b')).dx, moreOrLessEquals(a.dx));
      await mouse.cancel();
      await tester.pumpAndSettle();
      expect(_saved, isEmpty);
      expect(_seen(tester), ['a', 'b', 'c', 'd']);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    },
    variant: mac,
  );
}
