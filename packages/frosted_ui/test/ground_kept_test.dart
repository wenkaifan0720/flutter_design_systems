// The page's light is drawn once for a window and kept as a picture: a page scrolled over it works out no gradient anew.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void main() {
  Widget app(FrostedThemeData theme) => FrostedApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: const FrostedScaffold(body: Text('Today')),
  );

  final kinds = {
    for (final brightness in Brightness.values) ...{
      'dawn, ${brightness.name}': FrostedThemeData.opal(brightness)
          .copyWith(backdrop: const FrostedBackdrop.dawn()),
      'night, ${brightness.name}': FrostedThemeData.opal(brightness)
          .copyWith(backdrop: const FrostedBackdrop.night()),
    },
  };

  for (final MapEntry(key: name, value: theme) in kinds.entries) {
    testWidgets('one picture, no gradient, the same light ($name)', (t) async {
      final kept = _pictures();
      await t.pumpWidget(app(theme));
      await t.pumpAndSettle();
      final light = find.byType(FrostedAnchoredLight).first;
      var pictures = 0, gradients = 0;
      expect(
        light,
        paints..everything((method, arguments) {
          if (method == #drawImageRect) pictures++;
          if (arguments.whereType<Paint>().any((p) => p.shader != null)) {
            gradients++;
          }
          return true;
        }),
      );
      expect((pictures, gradients), (1, 0));
      expect(kept, hasLength(1));

      final painter =
          t.widget<FrostedAnchoredLight>(light).painter! as FrostedWashPainter;
      final live = await _pixels(t, kept.single, (canvas) {
        painter.paint(canvas..scale(t.view.devicePixelRatio), t.getSize(light));
      });
      final drawn = await t.runAsync(kept.single.toByteData);
      expect(drawn!.buffer.asUint8List(), live);

      await t.pumpWidget(const SizedBox());
      expect(kept, isEmpty, reason: 'it goes with the app');
    });
  }

  testWidgets('a new size and a new theme draw it anew', (t) async {
    final kept = _pictures();
    await t.pumpWidget(app(kinds['dawn, light']!));
    await t.pumpAndSettle();
    final first = kept.single;
    t.view.physicalSize = const Size(1200, 1800);
    addTearDown(t.view.reset);
    await t.pumpAndSettle();
    expect(kept.single, isNot(same(first)));
    final second = kept.single;
    await t.pumpWidget(app(kinds['night, light']!));
    await t.pumpAndSettle();
    expect(kept.single, isNot(same(second)));
  });

  testWidgets('a sidebar and the page beside it share the picture', (t) async {
    t.view
      ..physicalSize = const Size(1300, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final kept = _pictures();
    await t.pumpWidget(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        home: FrostedAppShell(
          destinations: const [
            FrostedNavItem(SizedBox(), Text('Today')),
            FrostedNavItem(SizedBox(), Text('Tasks')),
          ],
          branches: [
            for (final name in ['today', 'tasks'])
              (context) => FrostedScaffold(body: Text(name)),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(FrostedAnchoredLight), findsAtLeastNWidgets(2));
    expect(kept, hasLength(1));
  });
}

Future<Uint8List> _pixels(
  WidgetTester t,
  ui.Image like,
  void Function(Canvas canvas) paint,
) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final picture = recorder.endRecording();
  final image = picture.toImageSync(like.width, like.height);
  picture.dispose();
  final data = await t.runAsync(image.toByteData);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// The pictures there are, from now on.
Set<ui.Image> _pictures() {
  final there = <ui.Image>{};
  void hear(ObjectEvent event) {
    if (event.object case final ui.Image image) {
      event is ObjectCreated ? there.add(image) : there.remove(image);
    }
  }

  FlutterMemoryAllocations.instance.addListener(hear);
  addTearDown(() => FlutterMemoryAllocations.instance.removeListener(hear));
  return there;
}
