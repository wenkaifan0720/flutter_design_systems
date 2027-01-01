import 'dart:ui' show CheckedState;

// What the pages say to try with Liquid Glass's own examples does what they
// say.
import 'package:design_system_examples/components/card/liquid_glass/choose_places.dart';
import 'package:design_system_examples/components/list-row/liquid_glass/choose_messages.dart';
import 'package:design_system_examples/components/menu/liquid_glass/copy_path.dart';
import 'package:design_system_examples/components/menu/liquid_glass/new_note.dart';
import 'package:design_system_examples/components/menu/liquid_glass/print_photos.dart';
import 'package:design_system_examples/components/section-header/liquid_glass/keep_month.dart';
import 'package:design_system_examples/components/segmented-control/liquid_glass/order_files.dart';
import 'package:design_system_examples/components/slider/liquid_glass/set_tone.dart';
import 'package:design_system_examples/liquid_glass/theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget example, double width) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrapLook(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => child!,
        Center(child: example),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  final phone = TargetPlatformVariant.only(TargetPlatform.iOS),
      mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  for (final (kind, variant) in [
    (PointerDeviceKind.touch, phone),
    (PointerDeviceKind.mouse, mac),
  ]) {
    testWidgets('rows are chosen along their circles, ${kind.name}', (
      tester,
    ) async {
      await show(tester, const ChooseMessages(), 358);
      await tester.tap(find.text('Edit'), kind: kind);
      await tester.pumpAndSettle();
      final list = tester.getTopLeft(find.byType(ChooseMessages)).dx;
      Offset circle(String name) =>
          Offset(list + 48, tester.getCenter(find.text(name)).dy);
      final pointer = await tester.startGesture(circle('Ada'), kind: kind);
      for (var i = 1; i <= 8; i++) {
        await pointer.moveTo(
          Offset.lerp(circle('Ada'), circle('Carla'), i / 8)!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.text('3 chosen'), findsOneWidget);
      await pointer.moveTo(circle('Ben'));
      await tester.pump();
      expect(find.text('2 chosen'), findsOneWidget);
      await pointer.up();
      await tester.tap(find.text('Done'), kind: kind);
      await tester.pumpAndSettle();
      expect(find.text('Messages'), findsOneWidget);
    }, variant: variant);
  }

  testWidgets('a frame chooses the cards it touches', (tester) async {
    await show(tester, const ChoosePlaces(), 620);
    final grid = tester.getTopLeft(find.byType(GridView));
    final mouse = await tester.startGesture(
      grid + const Offset(8, 8),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(find.text('Harbour')));
    await tester.pumpAndSettle();
    expect(find.text('Chosen: 1'), findsOneWidget);
    await mouse.moveTo(tester.getCenter(find.text('Museum')));
    await tester.pumpAndSettle();
    expect(find.text('Chosen: 4'), findsOneWidget);
    await mouse.up();
    await tester.tapAt(
      grid + const Offset(8, 8),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('No place chosen'), findsOneWidget);
  }, variant: mac);

  testWidgets('a screen reader hears which cards are chosen', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const ChoosePlaces(), 620);
    for (final (place, chosen) in [('Market', true), ('Harbour', false)]) {
      expect(
        tester.getSemantics(find.text(place)),
        isSemantics(
          label: place,
          isButton: true,
          isSelected: chosen,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
    }
    semantics.dispose();
  }, variant: mac);

  testWidgets('a month stays under the bar', (tester) async {
    await show(tester, const KeepMonth(), 358);
    final bar = tester.getBottomLeft(find.text('First seen')).dy;
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(KeepMonth), const Offset(0, -110));
      await tester.pumpAndSettle();
    }
    final april = tester.getTopLeft(find.text('April')).dy;
    expect(april, greaterThan(bar));
    await tester.drag(find.byType(KeepMonth), const Offset(0, -30));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('April')).dy, april);
  }, variant: phone);

  testWidgets('a segment that is held opens its menu', (tester) async {
    await show(tester, const OrderFiles(), 620);
    final list = tester.getCenter(find.text('List').last);
    await tester.tapAt(
      tester.getCenter(find.text('Icons').last),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('List by name'), findsNothing);
    final mouse = await tester.startGesture(
      list,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('By date'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('List by date'), findsOneWidget);
  }, variant: mac);

  testWidgets('Option changes what a menu does', (tester) async {
    await show(tester, const CopyPath(), 620);
    await tester.tap(
      find.text('File options').last,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('Copy').hitTestable(), findsOneWidget);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Copy Path').hitTestable(),
      kind: PointerDeviceKind.mouse,
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    expect(find.text('Last action: Copied the path'), findsOneWidget);
  }, variant: mac);

  for (final (kind, variant, width) in [
    (PointerDeviceKind.touch, phone, 358.0),
    (PointerDeviceKind.mouse, mac, 620.0),
  ]) {
    testWidgets('a tap adds a note, a hold offers more, ${kind.name}', (
      tester,
    ) async {
      await show(tester, const NewNote(), width);
      final button = find.text('New note').last;
      await tester.tap(button, kind: kind);
      await tester.pumpAndSettle();
      expect(find.text('Added: a note'), findsOneWidget);
      expect(find.text('New Folder').hitTestable(), findsNothing);
      final press = await tester.startGesture(
        tester.getCenter(button),
        kind: kind,
        pointer: 7,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await press.up();
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Folder').hitTestable(), kind: kind);
      await tester.pumpAndSettle();
      expect(find.text('Added: a folder'), findsOneWidget);
    }, variant: variant);

    testWidgets('some photos chosen are a line, all a check, ${kind.name}', (
      tester,
    ) async {
      final heard = tester.ensureSemantics();
      await show(tester, const PrintPhotos(), width);
      await tester.tap(find.text('Photos to print').last, kind: kind);
      await tester.pumpAndSettle();
      CheckedState all() => tester
          .getSemantics(find.text('All Photos').last)
          .getSemanticsData()
          .flagsCollection
          .isChecked;
      expect(all(), CheckedState.mixed);
      for (final (row, state, count) in [
        ('All Photos', CheckedState.isTrue, '3 of 3 photos'),
        ('Moor', CheckedState.mixed, '2 of 3 photos'),
      ]) {
        await tester.tap(find.text(row).hitTestable(), kind: kind);
        await tester.pumpAndSettle();
        expect(all(), state);
        expect(find.text(count), findsOneWidget);
      }
      heard.dispose();
    }, variant: variant);
  }

  testWidgets('up is louder', (tester) async {
    await show(tester, const SetTone(), 358);
    final middle = tester.getCenter(find.text('Middle'));
    await tester.dragFrom(middle - const Offset(0, 100), const Offset(0, -50));
    await tester.pumpAndSettle();
    expect(find.text('0 dB'), findsNothing);
    expect(find.textContaining('+'), findsNWidgets(2));
  }, variant: phone);
}
