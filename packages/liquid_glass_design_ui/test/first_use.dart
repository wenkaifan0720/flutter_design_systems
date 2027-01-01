import 'dart:async';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'scene.dart';

// An app that has just been started, and what one does with it first.
final phone = TargetPlatformVariant.only(TargetPlatform.iOS);
final photo = MemoryImage(File('example/assets/meadow.jpg').readAsBytesSync());
const size = Size(440, 700);

// The tests may run in any number of processes, so each waits for the photo itself.
Future<void> develop(WidgetTester t) =>
    t.runAsync(() => precacheImage(photo, t.element(find.byType(Image))));

Future<void> showApp(WidgetTester t, {Widget? more}) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(t.view.reset);
  var tab = 0;
  await t.pumpWidget(
    stage(
      size: size,
      Overlay.wrap(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image(image: photo, fit: BoxFit.cover),
            ),
            Positioned(
              left: 20,
              top: 60,
              child: GlassButton(onPressed: () {}, child: const Text('Add')),
            ),
            Positioned(
              right: 20,
              top: 60,
              child: GlassMenu(
                semanticLabel: 'More',
                items: [
                  for (final label in ['Copy', 'Move', 'Share'])
                    GlassMenuItem(label: label, onPressed: () {}),
                ],
                child: const Text('More'),
              ),
            ),
            ?more,
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: StatefulBuilder(
                builder: (context, setState) => GlassTabBar(
                  tabs: const [
                    GlassTab(label: 'Today'),
                    GlassTab(label: 'Places'),
                    GlassTab(label: 'Photos'),
                  ],
                  index: tab,
                  onChanged: (i) => setState(() => tab = i),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// The first frame of an app that has just been started. The tests of a file share its process and the shaders that have come there, so this
// one is alone in its file: it starts without any.
void firstFrameOn(TargetPlatform platform) {
  Set<GlassProgram> there() =>
      GlassProgram.values.where(GlassPrograms.has).toSet();

  testWidgets(
    'the first frame waits for the shaders it is drawn with, and for no others',
    (t) async {
      final binding = RendererBinding.instance;
      unawaited(loadGlass());
      await showApp(t);
      expect(binding.sendFramesToEngine, isFalse);
      await t.pump();
      expect(binding.sendFramesToEngine, isTrue);
      expect(there(), {GlassProgram.blur, GlassProgram.bar});
      await develop(t);
      await t.pumpAndSettle();
      expect(
        there(),
        hasLength(2),
        reason: 'nor does a page at rest ask for more',
      );
      // The bar's shader draws the buttons too. That of plain glass, which takes over later, makes the same of them.
      final before = await see(t);
      await GlassPrograms.bring([GlassProgram.still]);
      await t.pumpWidget(const SizedBox());
      await showApp(t);
      await t.pumpAndSettle();
      expect((await see(t)).changed(before, by: 2), Rect.zero);
    },
    variant: TargetPlatformVariant.only(platform),
  );
}

// What each of them needs is asked for as it begins, so that nothing looks other than it does later on.
void sameOnFirstUse(String what, GlassProgram program) {
  testWidgets('a $what looks the same on its first use', (t) async {
    Future<List<Seen>> use() async {
      final on = ValueNotifier(false);
      addTearDown(on.dispose);
      await t.pumpWidget(const SizedBox());
      await showApp(
        t,
        more: Positioned(
          left: 100,
          top: 300,
          child: ValueListenableBuilder(
            valueListenable: on,
            builder: (context, on, _) => switch (what) {
              'popover' => GlassPopover(
                open: on,
                content: (context) => const SizedBox(width: 144, height: 100),
                child: const SizedBox(width: 66, height: 34),
              ),
              'group' => GlassGroup(
                child: Row(
                  spacing: 4,
                  children: [
                    for (final shown in [true, on])
                      Glass(
                        shown: shown,
                        child: const SizedBox.square(dimension: 44),
                      ),
                  ],
                ),
              ),
              _ => const SizedBox(),
            },
          ),
        ),
      );
      await develop(t);
      await t.pumpAndSettle();
      final seen = [await see(t)];
      TestGesture? finger;
      switch (what) {
        case 'tab':
          finger = await t.startGesture(t.getCenter(find.text('Places').first));
        case 'menu':
          await t.tap(find.text('More'));
        default:
          on.value = true;
      }
      seen.addAll(await film(t, 14));
      await finger?.up();
      await t.pumpAndSettle();
      return seen;
    }

    expect(GlassPrograms.has(program), isFalse);
    final first = await use();
    expect(GlassPrograms.has(program), isTrue);
    if (what == 'tab') {
      expect(GlassPrograms.has(GlassProgram.glass), isFalse);
    }
    final later = await use();
    for (final (i, frame) in first.indexed) {
      final apart = frame.changed(later[i], by: 12);
      expect(
        apart.width * apart.height,
        lessThan(120),
        reason: 'frame $i: $apart',
      );
    }
  }, variant: phone);
}
