// Under Reduce Motion what opens over the page fades as a whole: its panel comes
// and goes with its words, not at the end and at once.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

const _panel = ValueKey<String>('in the panel');

void main() {
  setUpAll(oneLoadFonts);

  const mark = SizedBox(key: _panel, width: 120, height: 40);
  for (final (name, open) in <(String, void Function(BuildContext))>[
    (
      'a dialog',
      (context) => showOneDialog<void>(
        context: context,
        builder: (context) =>
            const OneDialog(title: Text('Delete?'), content: mark),
      ).ignore(),
    ),
    (
      'a bottom sheet',
      (context) => showOneBottomSheet<void>(
        context: context,
        builder: (context) => mark,
      ).ignore(),
    ),
    (
      'a side sheet',
      (context) => showOneSideSheet<void>(
        context: context,
        builder: (context) => mark,
      ).ignore(),
    ),
    (
      'a command list',
      (context) => showOneCommandPalette(
        context,
        commands: [OneCommand(label: 'New task', onPressed: () {})],
      ).ignore(),
    ),
  ]) {
    testWidgets('$name fades in and out as a whole', (tester) async {
      tester.view
        ..physicalSize = const Size(900, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final picture = GlobalKey();
      late BuildContext page;
      await tester.pumpWidget(
        RepaintBoundary(
          key: picture,
          child: RawMotionScope(
            mode: RawMotionMode.reduced,
            child: OneApp(
              home: Builder(
                builder: (context) {
                  page = context;
                  return const ColoredBox(
                    color: Color(0xFF000000),
                    child: SizedBox.expand(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      late Offset at;
      Future<double> light() async {
        final boundary =
            picture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        return (await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final i = (at.dy.round() * image.width + at.dx.round()) * 4;
          image.dispose();
          return data.getUint8(i + 1).toDouble();
        }))!;
      }

      open(page);
      await tester.pumpAndSettle();
      at = name == 'a command list'
          ? tester.getCenter(find.text('New task'))
          : tester.getCenter(find.byKey(_panel));
      final there = await light();
      expect(there, greaterThan(150));

      Navigator.of(page, rootNavigator: true).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(await light(), inExclusiveRange(there * 0.15, there * 0.95));
      await tester.pumpAndSettle();
      expect(await light(), 0);

      open(page);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(await light(), inExclusiveRange(there * 0.1, there * 0.95));
      await tester.pumpAndSettle();
      expect(await light(), there);
    });
  }
}
