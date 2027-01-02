// Every edition on the phone that the Stint page draws: the phone's clock can be
// read on it, a talk's field stands over the home bar and over the keys, and the
// mouse, a finger there, shows the cursor it shows without the phone.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:design_system_examples/phone.dart';
import 'package:design_system_examples/preview_platform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

class _Page implements PhonePage {
  Brightness? ink;

  @override
  void bars(Brightness? ink) => this.ink = ink;
  @override
  void island(bool grown) {}
  @override
  void field(PhoneField? field) {}
  @override
  void up(bool up) {}
  @override
  void rise(double height) {}
}

final _screen = GlobalKey();

/// Opens [id]'s Stint at [query] on [phone], as the page's own app does.
Future<void> _open(
  WidgetTester tester,
  StudyPhone phone,
  String id,
  String query,
) async {
  final launch = StintLaunch.fromUri(
    Uri.parse('https://stint.example/?$query'),
  );
  final settings = StintSettings(launch);
  final app = await tester.runAsync(
    () => studies.openStudy(id, launch.sharing(settings)),
  );
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    wrapWithView: false,
    View(
      view: phone.view,
      child: MediaQuery.fromView(
        view: phone.view,
        child: PreviewPlatform(
          platform: previewPlatform(const {
            'device': 'phone',
          }, android: studies.android.contains(id)),
          child: PhoneFrame(
            phone: phone,
            child: RepaintBoundary(key: _screen, child: app),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// The boxes of what a screen reader finds and [take] takes, in their order.
List<Rect> _boxes(bool Function(SemanticsData data) take) {
  final boxes = <Rect>[];
  void look(SemanticsNode node, Matrix4 to) {
    final at = to.multiplied(node.transform ?? Matrix4.identity());
    if (take(node.getSemanticsData())) {
      boxes.add(MatrixUtils.transformRect(at, node.rect));
    }
    node.visitChildren((child) {
      look(child, at);
      return true;
    });
  }

  look(
    View.pipelineOwnerOf(_screen.currentContext!)
        .semanticsOwner!
        .rootSemanticsNode!,
    Matrix4.identity(),
  );
  return boxes;
}

void main() {
  for (final id in looks) {
    void test(String what, Future<void> Function(WidgetTester tester) body) =>
        testWidgets('$id: $what', (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          tester.view
            ..physicalSize = const Size(402, 874)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final dispatcher = tester.binding.platformDispatcher;
          final handle = dispatcher.onPointerDataPacket;
          await body(tester);
          debugDefaultTargetPlatformOverride = null;
          dispatcher.onPointerDataPacket = handle;
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 2));
        });

    test('the clock can be read, and a field stands clear', (tester) async {
      final page = _Page();
      final phone = StudyPhone(const {'phone': '1'}, page);
      for (final theme in ['day', 'night']) {
        for (final place in ['today', 'tasks', 'chat']) {
          await _open(tester, phone, id, 'page=$place&theme=$theme');
          final boundary =
              _screen.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final pixels = await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData();
            image.dispose();
            return bytes!;
          });
          // The ground under the clock.
          var ground = 0.0, count = 0;
          for (var y = 24; y < 42; y += 3) {
            for (var x = 52; x < 92; x += 4) {
              final at = (y * 402 + x) * 4;
              ground += Color.fromARGB(
                255,
                pixels!.getUint8(at),
                pixels.getUint8(at + 1),
                pixels.getUint8(at + 2),
              ).computeLuminance();
              count++;
            }
          }
          ground /= count;
          // Without a word from the app the clock follows light and dark.
          final light =
              (page.ink ??
                  (theme == 'night' ? Brightness.light : Brightness.dark)) ==
              Brightness.light;
          expect(
            light ? 1.05 / (ground + .05) : (ground + .05) / .05,
            greaterThan(3),
            reason:
                'the ${light ? 'white' : 'black'} clock on $place by $theme',
          );
        }
      }

      // The last field's whole box, as a finger and a screen reader find it.
      Rect field() => _boxes((data) => data.flagsCollection.isTextField).last;
      final semantics = tester.ensureSemantics();
      await tester.pump();
      // The home bar begins 13 over the edge.
      expect(field().bottom, lessThan(874 - 13));
      await tester.tapAt(field().center);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      // Terminal's field ends its line of cells under them.
      expect(field().bottom, lessThan(874 - StudyPhone.keyboardHeight + 7));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    test('its page ends the home bar higher, and no more', (tester) async {
      // How far over the window's foot the page's own list ends.
      Future<double> foot({required bool phone}) async {
        await _open(
          tester,
          StudyPhone({'phone': phone ? '1' : '0'}, _Page()),
          id,
          'page=tasks&theme=day',
        );
        final lists = [
          for (final list in tester.stateList<ScrollableState>(
            find.byType(Scrollable),
          ))
            if (list.position.axis == Axis.vertical)
              tester.getRect(find.byWidget(list.widget)),
        ];
        return 874 -
            lists
                .where((list) => list.height > 300)
                .map((list) => list.bottom)
                .reduce(math.max);
      }

      final without = await foot(phone: false);
      expect(
        await foot(phone: true),
        lessThanOrEqualTo(without + StudyPhone.safeFoot + 1),
      );
    });

    test('its places have the cursor they have without the phone', (
      tester,
    ) async {
      Object? cursor;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.mouseCursor,
        (call) async {
          cursor = (call.arguments as Map)['kind'];
          return null;
        },
      );
      final dispatcher = tester.binding.platformDispatcher;
      final handle = dispatcher.onPointerDataPacket;
      final semantics = tester.ensureSemantics();
      Future<List<Object?>> cursors({required bool phone}) async {
        dispatcher.onPointerDataPacket = handle;
        await _open(
          tester,
          StudyPhone({'phone': phone ? '1' : '0'}, _Page()),
          id,
          'page=tasks&theme=day',
        );
        const names = ['Today', 'Tasks', 'Projects', 'Chats', 'Time'];
        final found = <Object?>[];
        for (final name in names) {
          final place = _boxes(
            (data) =>
                data.label.startsWith(name) &&
                (data.hasAction(SemanticsAction.tap) ||
                    data.flagsCollection.isSelected != ui.Tristate.none),
          ).where((box) => box.top > 740).last;
          cursor = null;
          // From where there is nothing, so that each is told.
          for (final at in [const Offset(-9, -9), place.center]) {
            dispatcher.onPointerDataPacket!(
              ui.PointerDataPacket(
                data: [
                  ui.PointerData(
                    viewId: tester.view.viewId,
                    change: ui.PointerChange.hover,
                    kind: ui.PointerDeviceKind.mouse,
                    physicalX: at.dx,
                    physicalY: at.dy,
                  ),
                ],
              ),
            );
            await tester.pump();
          }
          found.add(cursor);
        }
        // On the phone Flutter knows of no mouse, so nothing is hovered.
        expect(RendererBinding.instance.mouseTracker.mouseIsConnected, !phone);
        return found;
      }

      final on = await cursors(phone: true);
      expect(on, await cursors(phone: false));
      semantics.dispose();
    });
  }
}
