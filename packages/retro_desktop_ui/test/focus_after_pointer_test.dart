// Focus shows for the keyboard only: a part a pointer pressed, or one the focus returns to when the dialog it raised
// closes, draws no ring until a key is pressed. The census: every part that rings its focus goes through ui_core's
// RawFocusShown (RetroDesktopPressable's RawButton, the reorderable row, the list table, the rating, the chart);
// a text field shows its focus as Flutter's do, since the caret is there. Retro Desktop has no swipe row (the
// period's rows take a contextual menu instead).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart';

const _shot = ValueKey('shot');

Widget _app(Widget home) => RetroDesktopApp(
  brightness: Brightness.light,
  home: Center(
    child: RepaintBoundary(
      key: _shot,
      child: SizedBox(width: 420, height: 320, child: home),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final image = await tester.runAsync(() => boundary.toImage());
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  image!.dispose();
  return bytes!.buffer.asUint8List();
}

Finder get _ringed => find.byWidgetPredicate(
  (widget) => widget is RetroDesktopHighlight && widget.focused,
);

Future<void> _click(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'the button that raised a dialog shows no ring when it closes, until a key',
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
    (tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Center(
              child: RetroDesktopButton(
                const Text('Remove…'),
                onPressed: () => showRetroDesktopDialog<void>(
                  context,
                  builder: (context) => RetroDesktopAlert(
                    title: const Text('Remove the book?'),
                    actions: [
                      RetroDesktopButton(
                        const Text('Keep'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final before = await _pixels(tester);
      await _click(tester, find.text('Remove…'));
      expect(find.text('Remove the book?'), findsOneWidget);
      await _click(tester, find.text('Keep'));
      expect(find.text('Remove the book?'), findsNothing);
      expect(
        await _pixels(tester),
        before,
        reason: 'no ring after the dialog a click closed',
      );
      // The keyboard brings the ring: Tab reaches the button.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        await _pixels(tester),
        isNot(before),
        reason: 'the ring after a key',
      );
    },
  );

  testWidgets('a list table row pressed shows no ring; the arrows show it', (
    tester,
  ) async {
    int? chosen;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => RetroDesktopListTable(
            label: 'Notes',
            columns: const [RetroDesktopListTableColumn('Name')],
            rows: [
              for (final name in ['Stoner', 'Piranesi', 'Middlemarch'])
                RetroDesktopListTableRow(title: name, cells: const []),
            ],
            selected: chosen,
            onSelected: (i) => setState(() => chosen = i),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _click(tester, find.text('Piranesi'));
    expect(chosen, 1);
    expect(_ringed, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(chosen, 2);
    expect(_ringed, findsOneWidget);
  });

  testWidgets('a rating pressed shows no ring; the arrows show it', (
    tester,
  ) async {
    var value = 2.0;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: RetroDesktopRating(
              semanticLabel: 'Your rating',
              value: value,
              onChanged: (v) => setState(() => value = v.toDouble()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final stars = tester.getRect(find.byType(RetroDesktopRating));
    await tester.tapAt(
      Offset(stars.left + stars.width * .7, stars.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(value, 4);
    expect(_ringed, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_ringed, findsOneWidget);
  });
}
