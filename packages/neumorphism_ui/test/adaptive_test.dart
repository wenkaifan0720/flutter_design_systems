import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'support.dart';

void _test(String description, WidgetTesterCallback body, {Object? tags}) =>
    testWidgets(
      description,
      body,
      variant: TargetPlatformVariant.all(),
      tags: tags,
    );

Iterable<ScrollPhysics> _physics(ScrollPhysics? physics) sync* {
  while (physics != null) {
    yield physics;
    physics = physics.parent;
  }
}

void main() {
  setUpAll(loadNeumorphicFonts);

  test('the library has no native or browser-only imports or channels', () {
    final forbidden = RegExp(
      r'''(?:import|export)\s+['"]dart:(?:io|html)['"]|\b(?:MethodChannel|EventChannel|BasicMessageChannel)\s*[<(]''',
    );
    for (final file
        in Directory('lib/src/neumorphism')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))) {
      expect(
        forbidden.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  _test('a cached palette retains the current platform behavior', (
    tester,
  ) async {
    late TargetPlatform platform;
    await tester.pumpWidget(
      neumorphicApp(
        Builder(
          builder: (context) {
            platform = RawPlatformScope.of(context);
            return const NeumorphicTextField(labelText: 'Name');
          },
        ),
      ),
    );
    expect(platform, defaultTargetPlatform);
    expect(tester.takeException(), isNull);
  });

  _test('screen scroll physics and touch and wheel input follow the platform', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      neumorphicApp(
        NeumorphicScaffold(
          scrollController: controller,
          body: Column(
            children: [
              for (var i = 0; i < 30; i++)
                SizedBox(height: 80, child: Text('Record $i')),
            ],
          ),
        ),
      ),
    );
    final physics = _physics(controller.position.physics);
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    expect(physics.any((value) => value is BouncingScrollPhysics), apple);
    expect(physics.any((value) => value is ClampingScrollPhysics), !apple);
    await tester.drag(find.byType(NeumorphicScaffold), const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    final before = controller.offset;
    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(195, 300),
        kind: PointerDeviceKind.mouse,
        scrollDelta: Offset(0, 120),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  // Every time, on every platform: a small phone right to left at twice the text, a tablet left to right, a small
  // desk left to right at twice the text and a desk right to left; the sweep runs the rest.
  final everyday = {
    (320.0, 2.0, TextDirection.rtl),
    (768.0, 1.0, TextDirection.ltr),
    (1024.0, 2.0, TextDirection.ltr),
    (1440.0, 1.0, TextDirection.rtl),
  };
  for (final width in [320.0, 768.0, 1024.0, 1440.0]) {
    for (final scale in [1.0, 2.0]) {
      for (final direction in TextDirection.values) {
        _test(
          'screen at $width, text $scale, $direction keeps its footer usable',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            var saved = 0;
            await tester.pumpWidget(
              neumorphicApp(
                NeumorphicScaffold(
                  topBar: const NeumorphicAppBar(title: Text('Details')),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(longLine),
                      const NeumorphicTextField(
                        labelText: 'A descriptive record name',
                        helperText: longLine,
                      ),
                      NeumorphicSegmentedButton<String>(
                        semanticLabel: 'Period',
                        value: 'day',
                        segments: const [
                          NeumorphicButtonSegment('day', label: Text('Day')),
                          NeumorphicButtonSegment('week', label: Text('Week')),
                          NeumorphicButtonSegment(
                            'month',
                            label: Text('Month'),
                          ),
                        ],
                        onChanged: (_) {},
                      ),
                      NeumorphicSwitchRow(
                        label: const Text('Send reminders'),
                        subtitle: const Text(longLine),
                        value: true,
                        onChanged: (_) {},
                      ),
                      const SizedBox(height: 500),
                    ],
                  ),
                  footer: NeumorphicButton.filled(
                    onPressed: () => saved++,
                    child: const Text('Save changes'),
                  ),
                ),
                direction: direction,
                textScale: scale,
              ),
            );
            await tester.pumpAndSettle();
            final footer = find.text('Save changes');
            expect(tester.getRect(footer).bottom, lessThanOrEqualTo(800));
            await tester.tap(footer);
            await tester.pumpAndSettle();
            expect(saved, 1);
            expect(tester.takeException(), isNull);
          },
          tags: everyday.contains((width, scale, direction))
              ? null
              : const ['sweep'],
        );
      }
    }
  }
}
