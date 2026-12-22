import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// Four pixels a point: a sign's stroke, about a point wide, is then whole pixels of its ink.
const _dpr = 4.0;

void main() {
  SceneBinding.instance;

  const keysN = SingleActivator(
        LogicalKeyboardKey.keyN,
        meta: true,
        shift: true,
        alt: true,
        control: true,
      ),
      keysS = SingleActivator(LogicalKeyboardKey.keyS, meta: true),
      keysE = SingleActivator(LogicalKeyboardKey.keyE, meta: true, shift: true),
      erase = SingleActivator(LogicalKeyboardKey.backspace, meta: true);

  bool sign(Widget w) =>
      const {'_SignIcon', '_Erase'}.contains(w.runtimeType.toString());

  // The colour furthest from what lies round it in [r].
  List<int> ink(Seen seen, Rect r) {
    final ground = seen.colour(r.topLeft * _dpr);
    var most = -1, found = ground;
    for (var y = r.top * _dpr; y < r.bottom * _dpr; y++) {
      for (var x = r.left * _dpr; x < r.right * _dpr; x++) {
        final c = seen.colour(Offset(x, y));
        var apart = 0;
        for (var i = 0; i < 3; i++) {
          apart += (c[i] - ground[i]).abs();
        }
        if (apart > most) (most, found) = (apart, c);
      }
    }
    expect(most, greaterThan(30), reason: 'something is drawn in $r');
    return found;
  }

  // The inks of the signs at the end of the row of [label], and that of its letter.
  Future<void> expectOne(
    WidgetTester t,
    Seen seen,
    Finder signs,
    Finder? letter, {
    required String reason,
  }) async {
    final inks = [
      for (final e in signs.evaluate())
        ink(seen, t.getRect(find.byElementPredicate((x) => x == e))),
      if (letter != null) ink(seen, t.getRect(letter)),
    ];
    expect(inks.length, greaterThanOrEqualTo(2), reason: reason);
    for (final c in inks) {
      for (var i = 0; i < 3; i++) {
        expect(
          c[i],
          closeTo(inks.last[i], 6),
          reason: '$reason: every key in one colour, $inks',
        );
      }
    }
  }

  Finder row(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(Row)).first;
  Finder signsIn(String label) =>
      find.descendant(of: row(label), matching: find.byWidgetPredicate(sign));
  Finder letterIn(String label, String letter) =>
      find.descendant(of: row(label), matching: find.text(letter));

  Widget app(Widget home, Brightness brightness) => RawPlatformScope(
    platform: TargetPlatform.macOS,
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQueryData.fromView(View.of(context))
            .copyWith(platformBrightness: brightness),
        child: WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => GlassScope(child: child!),
          home: ColoredBox(
            color: brightness == Brightness.dark
                ? const Color(0xFF203040)
                : const Color(0xFFE8F0F4),
            child: home,
          ),
        ),
      ),
    ),
  );

  Future<void> scale(WidgetTester t, Size size) async {
    await ready(t, size: size);
    t.view
      ..devicePixelRatio = _dpr
      ..physicalSize = size * _dpr;
  }

  for (final brightness in Brightness.values) {
    final mode = brightness.name;

    testWidgets(
      "a command palette's keys are one colour, chosen, disabled or neither, in $mode mode",
      (t) async {
        await scale(t, const Size(600, 400));
        late BuildContext at;
        await t.pumpWidget(
          app(
            Builder(
              builder: (context) {
                at = context;
                return const SizedBox.expand();
              },
            ),
            brightness,
          ),
        );
        unawaited(
          showGlassCommandPalette(
            at,
            commands: [
              GlassCommand(
                label: 'New Album',
                shortcut: keysN,
                onSelected: () {},
              ),
              const GlassCommand(
                label: 'Share',
                shortcut: keysS,
                onSelected: null,
              ),
              GlassCommand(label: 'Export', shortcut: keysE, onSelected: () {}),
              GlassCommand(
                label: 'Delete Album',
                shortcut: erase,
                destructive: true,
                onSelected: () {},
              ),
            ],
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        for (final (label, letter) in const [
          ('New Album', 'N'),
          ('Share', 'S'),
          ('Export', 'E'),
          ('Delete Album', null),
        ]) {
          await expectOne(
            t,
            seen,
            signsIn(label),
            letter == null ? null : letterIn(label, letter),
            reason: label,
          );
        }
      },
    );

    testWidgets(
      "a desktop menu's keys are one colour, under the pointer, disabled or neither, in $mode mode",
      (t) async {
        await scale(t, const Size(600, 300));
        await t.pumpWidget(
          app(
            Align(
              alignment: Alignment.topLeft,
              child: GlassMenu(
                items: [
                  GlassMenuItem(
                    label: 'New Album',
                    shortcut: keysN,
                    onSelected: () {},
                  ),
                  const GlassMenuItem(
                    label: 'Share',
                    shortcut: keysS,
                    onSelected: null,
                  ),
                  GlassMenuItem(
                    label: 'Export',
                    shortcut: keysE,
                    onSelected: () {},
                  ),
                  GlassMenuItem(
                    label: 'Delete Album',
                    shortcut: erase,
                    onSelected: () {},
                  ),
                ],
                child: const Text('Album'),
              ),
            ),
            brightness,
          ),
        );
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: t.getCenter(find.text('Album')));
        addTearDown(mouse.removePointer);
        await mouse.down(t.getCenter(find.text('Album')));
        await mouse.up();
        await t.pumpAndSettle();
        await mouse.moveTo(t.getCenter(find.text('Export')));
        await t.pumpAndSettle();
        final seen = await see(t);
        for (final (label, letter) in const [
          ('New Album', 'N'),
          ('Share', 'S'),
          ('Export', 'E'),
          ('Delete Album', null),
        ]) {
          await expectOne(
            t,
            seen,
            signsIn(label),
            letter == null ? null : letterIn(label, letter),
            reason: label,
          );
        }
      },
    );

    testWidgets(
      "a shortcut's keys on their caps are one colour in $mode mode",
      (t) async {
        await scale(t, const Size(300, 100));
        await t.pumpWidget(
          app(
            const Center(
              child: GlassShortcut(
                activator: keysN,
                platform: TargetPlatform.macOS,
              ),
            ),
            brightness,
          ),
        );
        await t.pumpAndSettle();
        await expectOne(
          t,
          await see(t),
          find.byWidgetPredicate(sign),
          find.text('N'),
          reason: 'caps',
        );
      },
    );
  }
}
