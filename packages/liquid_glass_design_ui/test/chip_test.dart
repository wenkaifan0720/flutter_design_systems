import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const names = ['Coast', 'Forest', 'Night', 'Snow'];
  late Set<String> chosen;
  setUp(() => chosen = {'Forest'});

  Widget chips({bool enabled = true}) => SizedBox(
    width: 400,
    child: StatefulBuilder(
      builder: (context, set) => GlassChips(
        children: [
          for (final n in names)
            GlassChip(
              label: Text(n),
              selected: chosen.contains(n),
              onSelected: !enabled
                  ? null
                  : (on) => set(() => on ? chosen.add(n) : chosen.remove(n)),
            ),
        ],
      ),
    ),
  );
  // Each chip holds its words twice: the hidden copy keeps the room of their semibold self.
  Finder words(String n) => find.text(n).last;
  Rect place(WidgetTester t, String n) =>
      t.getRect(find.ancestor(of: words(n), matching: find.byType(GlassChip)));

  testWidgets('wider than its icon and words, it has them in its middle', (
    t,
  ) async {
    const icon = Key('icon');
    await t.pumpWidget(
      stage(
        SizedBox(
          width: 300,
          child: GlassChip(
            label: const Text('Coast'),
            icon: const SizedBox(key: icon, width: 16, height: 16),
            selected: false,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    final chip = place(t, 'Coast'),
        held = t
            .getRect(find.byKey(icon))
            .expandToInclude(t.getRect(words('Coast')));
    expect(chip.width, 300);
    expect(held.width, lessThan(140));
    expect(held.center.dx, closeTo(chip.center.dx, 4));
  });

  testWidgets(
    'a tap, Enter and Space choose and let go; nothing in the row moves',
    (t) async {
      await t.pumpWidget(stage(chips()));
      final before = [for (final n in names) place(t, n)];
      await t.tap(words('Coast'));
      await t.pumpAndSettle();
      expect(chosen, {'Forest', 'Coast'});
      expect([for (final n in names) place(t, n)], before);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(chosen, {'Forest'});
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(chosen, isEmpty);
      expect([for (final n in names) place(t, n)], before);
    },
  );

  testWidgets('a screen reader hears a button that says whether it is chosen', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(chips()));
    final forest = t.getSemantics(words('Forest')).getSemanticsData(),
        coast = t.getSemantics(words('Coast')).getSemanticsData();
    expect(forest.flagsCollection.isButton, isTrue);
    expect(forest.flagsCollection.isSelected, Tristate.isTrue);
    expect(coast.flagsCollection.isSelected, Tristate.isFalse);
    expect(forest.label, 'Forest', reason: 'its words once');
    heard.dispose();
  });

  testWidgets(
    'a chosen chip is glass in the tint, a chip that is not lies plain on the page',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(chips(), color: const Color(0xFFF2F2F7)));
      await t.pumpAndSettle();
      final seen = await see(t),
          forest = place(t, 'Forest'),
          coast = place(t, 'Coast');
      final dyed = seen.colour(forest.centerLeft + const Offset(8, 0)),
          plain = seen.colour(coast.centerLeft + const Offset(8, 0));
      expect(dyed[2], greaterThan(dyed[0] + 60), reason: 'blue: $dyed');
      expect((plain[0] - plain[2]).abs(), lessThan(8), reason: 'grey: $plain');
    },
  );

  testWidgets('a finger on a chosen chip presses its glass', (t) async {
    await ready(t);
    await t.pumpWidget(stage(chips(), color: const Color(0xFFE0E0E0)));
    await t.pumpAndSettle();
    final rest = await see(t),
        forest = place(t, 'Forest'),
        g = await t.startGesture(forest.center);
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 17));
    }
    final pressed = (await see(t)).changed(rest, by: 2);
    expect(
      pressed.width,
      greaterThan(forest.width),
      reason: 'it grows under the finger: \$pressed',
    );
    await g.up();
    await t.pumpAndSettle();
  });

  testWidgets('choosing and letting go shows no flash', (t) async {
    await ready(t);
    await t.pumpWidget(stage(chips(), color: const Color(0xFFE0E0E0)));
    await t.pumpAndSettle();
    final page = await see(t);
    await t.tap(words('Night'));
    final frames = await film(t, 30);
    await t.tap(words('Night'));
    frames.addAll(await film(t, 30));
    expectSteady(frames, page, what: 'chip');
  });

  testWidgets('off, chips are faint and nothing chooses them', (t) async {
    await t.pumpWidget(stage(chips(enabled: false)));
    await t.tap(words('Coast'), warnIfMissed: false);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(chosen, {'Forest'});
  });

  testWidgets('right to left the row starts on the right', (t) async {
    await t.pumpWidget(stage(chips(), way: TextDirection.rtl));
    expect(place(t, 'Coast').right, greaterThan(place(t, 'Forest').right));
  });

  // Black words on a black page and white ones on a white page: over a photograph it can't get worse.
  for (final brightness in Brightness.values) {
    for (final contrast in [false, true]) {
      testWidgets(
        'the words of one that is off read on any page: $brightness, more contrast $contrast',
        (t) async {
          final dark = brightness == Brightness.dark,
              ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
          await ready(t);
          chosen = {};
          for (final page in [ink, dark ? _black : _white]) {
            await t.pumpWidget(
              stage(
                chips(),
                color: page,
                brightness: brightness,
                contrast: contrast,
              ),
            );
            await t.pumpAndSettle();
            // Clear of the words, at the start of the capsule.
            final at = place(t, 'Coast').centerLeft + const Offset(7, 0);
            double reads(Seen seen) {
              final [r, g, b] = seen.colour(at);
              return RawPalette.contrastRatio(
                ink,
                Color.fromARGB(255, r, g, b),
              );
            }

            expect(reads(await see(t)), greaterThan(contrast ? 6.5 : 4.5));
            final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
            await mouse.addPointer(location: at);
            await t.pumpAndSettle();
            expect(
              reads(await see(t)),
              greaterThan(contrast ? 6 : 4.5),
              reason: 'under a pointer',
            );
            await mouse.removePointer();
          }
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  testWidgets(
    'on a white page one that is off is as grey as a segmented control',
    (t) async {
      await ready(t);
      chosen = {};
      await t.pumpWidget(
        stage(
          color: _white,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              chips(),
              GlassSegmentedControl<int>(
                value: 0,
                onChanged: (_) {},
                children: const {0: Text('One'), 1: Text('Two')},
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t),
          chip = seen.colour(place(t, 'Coast').centerLeft + const Offset(7, 0)),
          track = seen.colour(
            t.getRect(find.byType(GlassSegmentedControl<int>)).centerRight -
                const Offset(4, 0),
          );
      for (var i = 0; i < 3; i++) {
        expect(chip[i], closeTo(track[i], 1));
      }
    },
  );
}

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);
