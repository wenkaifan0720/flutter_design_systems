import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _pad = Size(834, 1210), _phone = Size(402, 874);

void main() {
  final chosen = <String>[];
  setUp(chosen.clear);

  GlassMenuItem row(String name, {List<GlassMenuItem>? more}) => more == null
      ? GlassMenuItem(label: name, onPressed: () => chosen.add(name))
      : GlassMenuItem.submenu(label: name, items: more);
  final items = [
    row('Copy'),
    row('Rename'),
    row(
      'Sort By',
      more: [
        row('Date'),
        row('Name'),
        row('More', more: [row('Size')]),
      ],
    ),
    row('Delete'),
  ];

  Future<void> show(
    WidgetTester t, {
    Size size = _pad,
    bool context = false,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Align(
          alignment: const Alignment(.9, -.9),
          child: context
              ? GlassContextMenu(
                  items: items,
                  child: const SizedBox(
                    width: 120,
                    height: 60,
                    child: Text('Button'),
                  ),
                )
              : GlassMenu(items: items, child: const Text('Button')),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> open(WidgetTester t) async {
    await t.tap(find.text('Button'));
    await t.pumpAndSettle();
  }

  Offset at(WidgetTester t, String name) => t.getCenter(find.text(name).last);

  // Goes there in steps of 16 ms, 8 points each.
  Future<void> go(
    WidgetTester t,
    TestGesture finger,
    Offset from,
    Offset to,
  ) async {
    final steps = ((to - from).distance / 8).ceil();
    for (var i = 1; i <= steps; i++) {
      await finger.moveTo(Offset.lerp(from, to, i / steps)!);
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  const rest = Duration(milliseconds: 160);
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  for (final held in [false, true]) {
    testWidgets(
      'on an iPad a finger that ${held ? 'opened the menu' : 'slides over its rows'} opens a submenu and chooses in it',
      (t) async {
        await show(t);
        late final TestGesture finger;
        late Offset was;
        if (held) {
          was = at(t, 'Button');
          finger = await t.startGesture(was);
          await t.pump(const Duration(milliseconds: 700));
          await t.pumpAndSettle();
        } else {
          await open(t);
          was = at(t, 'Rename');
          finger = await t.startGesture(was);
        }
        final sort = at(t, 'Sort By');
        await go(t, finger, was, sort);
        expect(find.text('Name'), findsNothing);
        await t.pump(rest);
        await t.pumpAndSettle();
        expect(find.text('Name'), findsOneWidget);
        expect(chosen, isEmpty);

        final name = at(t, 'Name');
        await go(t, finger, at(t, 'Sort By'), name);
        await finger.up();
        await t.pumpAndSettle();
        expect(chosen, ['Name']);
        expect(find.text('Rename'), findsNothing);
      },
      variant: ios,
    );
  }

  testWidgets('into a submenu of a submenu too', (t) async {
    await show(t);
    await open(t);
    final finger = await t.startGesture(at(t, 'Sort By'));
    await t.pump(rest);
    await t.pump(rest);
    await t.pumpAndSettle();
    await go(t, finger, at(t, 'Sort By'), at(t, 'More'));
    await t.pump(rest);
    await t.pumpAndSettle();
    await go(t, finger, at(t, 'More'), at(t, 'Size'));
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, ['Size']);
  }, variant: ios);

  testWidgets('a row it only passes opens nothing', (t) async {
    await show(t);
    await open(t);
    final from = at(t, 'Rename'), finger = await t.startGesture(from);
    await go(t, finger, from, at(t, 'Delete'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Name'), findsNothing);
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, ['Delete']);
  }, variant: ios);

  testWidgets(
    'let go on the row it came out of, or beside the menu, it stays; on another row of the menu it goes and the menu stays',
    (t) async {
      for (final (to, stays) in [
        ('Sort By', true),
        ('beside', true),
        ('Delete', false),
      ]) {
        await show(t);
        await open(t);
        final sort = at(t, 'Sort By'), finger = await t.startGesture(sort);
        await t.pump(rest);
        await t.pump(rest);
        await t.pumpAndSettle();
        expect(find.text('Name'), findsOneWidget);
        await go(
          t,
          finger,
          sort,
          to == 'beside' ? const Offset(100, 900) : at(t, to),
        );
        await finger.up();
        await t.pumpAndSettle();
        expect(chosen, isEmpty, reason: to);
        expect(
          find.text('Name'),
          stays ? findsOneWidget : findsNothing,
          reason: to,
        );
        expect(find.text('Rename'), findsOneWidget, reason: to);
        await t.pumpWidget(const SizedBox());
      }
    },
    variant: ios,
  );

  testWidgets('a menu of what is held does the same', (t) async {
    await show(t, context: true);
    await t.longPress(find.text('Button'));
    await t.pumpAndSettle();
    final sort = at(t, 'Sort By'), finger = await t.startGesture(sort);
    await t.pump(rest);
    await t.pump(rest);
    await t.pumpAndSettle();
    await go(t, finger, sort, at(t, 'Date'));
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, ['Date']);
  }, variant: ios);

  testWidgets('on an iPhone it opens as the finger lifts', (t) async {
    await show(t, size: _phone);
    await open(t);
    final from = at(t, 'Rename'), finger = await t.startGesture(from);
    await go(t, finger, from, at(t, 'Sort By'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Name'), findsNothing);
    await finger.up();
    await t.pumpAndSettle();
    expect(find.text('Name'), findsOneWidget);
  }, variant: ios);

  testWidgets('a pointer that only rests opens nothing on an iPad', (t) async {
    await show(t);
    await open(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: at(t, 'Sort By'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Name'), findsNothing);
  }, variant: ios);
}
