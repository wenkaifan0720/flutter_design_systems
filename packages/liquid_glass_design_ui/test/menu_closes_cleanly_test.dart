import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Widget menu(List<GlassMenuItem> items) => GlassApp(
    home: Center(
      child: GlassMenu(items: items, child: const Text('Open')),
    ),
  );

  Future<TestGesture> open(WidgetTester t, List<GlassMenuItem> items) async {
    await t.pumpWidget(menu(items));
    final at = t.getCenter(find.text('Open'));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: at);
    addTearDown(mouse.removePointer);
    await mouse.down(at);
    await mouse.up();
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    return mouse;
  }

  for (final later in [false, true]) {
    final when = later ? 'after the menu is gone' : 'at once';
    testWidgets('Escape cancels Delete even if the mouse lets go $when', (
      t,
    ) async {
      var deleted = false;
      final mouse = await open(t, [
        GlassMenuItem(label: 'Delete', onPressed: () => deleted = true),
      ]);
      final row = t.getCenter(find.text('Delete'));
      await mouse.moveTo(row);
      await mouse.down(row);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      if (later) {
        await t.pump();
        await t.pump(const Duration(milliseconds: 300));
        await t.pump();
        expect(find.text('Delete'), findsNothing);
      }
      await mouse.up();
      expect(deleted, isFalse);
      expect(t.takeException(), isNull);
    }, variant: mac);
  }

  for (final actions in const [
    <GlassAlertAction>[],
    [GlassAlertAction(label: 'Save', onPressed: null)],
  ]) {
    final what = actions.isEmpty ? 'no answers' : 'only disabled answers';
    testWidgets('Escape closes an alert with $what', (t) async {
      Object? answer = 'waiting';
      await t.pumpWidget(
        GlassApp(
          home: Builder(
            builder: (context) => Center(
              child: GestureDetector(
                onTap: () async => answer = await showGlassAlert(
                  context,
                  title: 'Save changes?',
                  actions: actions,
                ),
                child: const Text('Ask'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Ask'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.tapAt(const Offset(10, 10), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(find.text('Save changes?'), findsOne);
      expect(answer, 'waiting');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.pump();
      expect(answer, isNull);
      expect(find.text('Save changes?'), findsNothing);
    }, variant: mac);
  }

  final moveTo = GlassMenuItem.submenu(
    label: 'Move',
    items: [
      GlassMenuItem.submenu(
        label: 'Recent',
        items: [GlassMenuItem(label: 'Inbox', onPressed: () {})],
      ),
    ],
  );

  testWidgets('Left closes a submenu while the next one is waiting to open', (
    t,
  ) async {
    final mouse = await open(t, [moveTo]);
    await mouse.moveTo(t.getCenter(find.text('Move')));
    await t.pump(const Duration(milliseconds: 249));
    expect(find.text('Recent'), findsNothing);
    await t.pump(const Duration(milliseconds: 1));
    await mouse.moveTo(t.getCenter(find.text('Recent')));
    await t.pump(const Duration(milliseconds: 100));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pump();
    expect(find.text('Recent'), findsNothing);
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Inbox'), findsNothing);
    expect(find.text('Move'), findsOne);
  }, variant: mac);

  testWidgets('replacing a row cancels the wait for its submenu', (t) async {
    GlassMenuItem row(String name) => GlassMenuItem.submenu(
      label: name,
      items: [GlassMenuItem(label: 'Inbox', onPressed: () {})],
    );
    final mouse = await open(t, [row('Move')]);
    await mouse.moveTo(t.getCenter(find.text('Move')));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpWidget(menu([row('Copy')]));
    expect(find.text('Copy'), findsOne);
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Inbox'), findsNothing);
  }, variant: mac);

  for (final held in [false, true]) {
    final how = held ? 'letting go' : 'hovering';
    testWidgets('$how over the submenu just left chooses nothing', (t) async {
      final chosen = <String>[];
      final mouse = await open(t, [
        for (final name in ['Move', 'Copy'])
          GlassMenuItem.submenu(
            label: name,
            items: [
              GlassMenuItem(
                label: '$name here',
                onPressed: () => chosen.add(name),
              ),
            ],
          ),
      ]);
      final move = t.getCenter(find.text('Move')),
          copy = t.getCenter(find.text('Copy'));
      await mouse.moveTo(move);
      await t.pump(const Duration(milliseconds: 250));
      final old = t.getCenter(find.text('Move here'));
      if (held) await mouse.down(move);
      await mouse.moveTo(copy);
      await mouse.moveTo(old);
      if (held) await mouse.up();
      expect(t.takeException(), isNull);
      expect(chosen, isEmpty);
      await t.pump();
      expect(find.text('Move here'), findsNothing);
      await mouse.moveTo(copy);
      await t.pump(const Duration(milliseconds: 250));
      expect(find.text('Copy here'), findsOne);
    }, variant: mac);
  }

  testWidgets('a cancelled touch on an iPad opens no further submenu', (
    t,
  ) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1024, 768);
    addTearDown(t.view.reset);
    await t.pumpWidget(menu([moveTo]));
    await t.tap(find.text('Open'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    final finger = await t.startGesture(t.getCenter(find.text('Move')));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(seconds: 1));
    await finger.moveTo(t.getCenter(find.text('Recent')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Inbox'), findsNothing);
    await finger.cancel();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Recent'), findsOne);
    expect(find.text('Inbox'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
