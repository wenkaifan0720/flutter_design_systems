// Focus shows for the keys alone. A row dragged open and shut, an act pressed
// in it, and a dialog raised and answered (or dismissed on its scrim) with a
// mouse or a touch leave the page as it stood before, no ring on the row or
// the opener; a Tab then brings one.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final _shot = GlobalKey();

Future<Uint8List> _pixels(WidgetTester t) async {
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await t.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

Widget _page({VoidCallback? onDelete}) => RepaintBoundary(
  key: _shot,
  child: MinimalApp(
    brightness: Brightness.light,
    debugShowCheckedModeBanner: false,
    home: MinimalScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MinimalSwipeActions(
            trailing: [
              MinimalSwipeAction(
                'Delete',
                icon: const Icon(LucideIcons.trash2),
                destructive: true,
                onPressed: onDelete ?? () {},
              ),
            ],
            child: MinimalListTile(
              title: const Text('Middlemarch'),
              onTap: () {},
            ),
          ),
          Builder(
            builder: (context) => MinimalButton(
              onPressed: () => showMinimalDialog<bool>(
                context,
                builder: (context) => const MinimalDialog(
                  title: Text('Delete this book?'),
                  confirmLabel: Text('Delete'),
                  cancelLabel: Text('Keep'),
                  destructive: true,
                ),
              ),
              child: const Text('Delete book'),
            ),
          ),
        ],
      ),
    ),
  ),
);

void _size(WidgetTester t) {
  t.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// A mouse moves off what it acted on: resting there, it would tint the row
/// under it.
Future<void> _leave(WidgetTester t, PointerDeviceKind kind) async {
  if (kind == PointerDeviceKind.mouse) {
    final mouse = await t.createGesture(kind: kind);
    final page = t.view.physicalSize / t.view.devicePixelRatio;
    await mouse.moveTo(Offset(page.width - 1, page.height - 1));
  }
  await t.pumpAndSettle();
}

void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    group(kind.name, () {
      testWidgets('a row dragged open and shut leaves the page as it stood', (
        t,
      ) async {
        _size(t);
        await t.pumpWidget(_page());
        await t.pumpAndSettle();
        final rest = await _pixels(t);
        await t.drag(
          find.text('Middlemarch'),
          const Offset(-240, 0),
          kind: kind,
        );
        await t.pumpAndSettle();
        expect(find.text('Delete'), findsOneWidget);
        await t.drag(
          find.byType(MinimalListTile),
          const Offset(240, 0),
          kind: kind,
        );
        await t.pumpAndSettle();
        expect(find.text('Delete'), findsNothing);
        await _leave(t, kind);
        expect(listEquals(rest, await _pixels(t)), isTrue);
      });

      testWidgets('an act pressed in an open row leaves no ring', (t) async {
        _size(t);
        var deleted = 0;
        await t.pumpWidget(_page(onDelete: () => deleted++));
        await t.pumpAndSettle();
        final rest = await _pixels(t);
        await t.drag(
          find.text('Middlemarch'),
          const Offset(-240, 0),
          kind: kind,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Delete'), kind: kind);
        await t.pumpAndSettle();
        expect(deleted, 1);
        await _leave(t, kind);
        expect(listEquals(rest, await _pixels(t)), isTrue);
      });

      testWidgets('a dialog answered leaves no ring on its opener; a Tab '
          'brings one', (t) async {
        _size(t);
        await t.pumpWidget(_page());
        await t.pumpAndSettle();
        final rest = await _pixels(t);
        await t.tap(find.text('Delete book'), kind: kind);
        await t.pumpAndSettle();
        await t.tap(find.text('Keep'), kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Keep'), findsNothing);
        expect(listEquals(rest, await _pixels(t)), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(listEquals(rest, await _pixels(t)), isFalse);
      });

      testWidgets('a dialog dismissed on its scrim leaves no ring', (t) async {
        _size(t);
        await t.pumpWidget(_page());
        await t.pumpAndSettle();
        final rest = await _pixels(t);
        await t.tap(find.text('Delete book'), kind: kind);
        await t.pumpAndSettle();
        await t.tapAt(const Offset(780, 580), kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Keep'), findsNothing);
        expect(listEquals(rest, await _pixels(t)), isTrue);
      });
    });
  }
}
