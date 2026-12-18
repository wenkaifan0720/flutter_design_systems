import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/relief.dart';
import 'package:polariscope_ui/src/parts/field.dart' show kFieldNotchRoom;
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

// What a part draws keeps clear of what it holds: words of their plastic, an
// error notch of a field's text, a dial's figures of its bezel; and what a
// state changes never takes away what the part means.

List<RenderPolariscopeSurface> _surfaces(WidgetTester tester, Finder of) =>
    tester
        .renderObjectList<RenderPolariscopeSurface>(
          find.descendant(of: of, matching: find.byType(PolariscopeSurface)),
        )
        .toList();

Rect _rectOf(WidgetTester tester, RenderBox box) =>
    box.localToGlobal(Offset.zero) & box.size;

void main() {
  for (final (name, part, words) in <(String, Widget, String)>[
    (
      'a link',
      PolariscopeLink(onPressed: () {}, child: const Text('Reading guide')),
      'Reading guide',
    ),
    (
      'a crumb',
      PolariscopeBreadcrumb(
        crumbs: [
          PolariscopeCrumb(label: 'Files', onPressed: () {}),
          const PolariscopeCrumb(label: 'Drafts'),
        ],
      ),
      'Files',
    ),
  ]) {
    testWidgets('$name keeps its plastic clear of its words', (tester) async {
      await tester.pumpWidget(host(part));
      final text = _rectOf(
        tester,
        tester.renderObject<RenderBox>(find.text(words)),
      );
      final plastic = _surfaces(
        tester,
        find.byWidget(part),
      ).map((s) => _rectOf(tester, s)).firstWhere((r) => r.overlaps(text));
      expect(plastic.left, lessThanOrEqualTo(text.left - 4));
      expect(plastic.right, greaterThanOrEqualTo(text.right + 4));
    });

    testWidgets('$name under focus tints its face as its words expect', (
      tester,
    ) async {
      await tester.pumpWidget(host(part));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final s = _surfaces(
        tester,
        find.byWidget(part),
      ).firstWhere((s) => (s.stress?.focus ?? 0) > 0);
      // The face's share, the one its words' halo is relieved to: any more
      // would leave a dark patch round the words.
      expect(s.debugUniforms[21], inInclusiveRange(0.0, 0.3));
    });
  }

  testWidgets("an error notch ends clear of a field's text", (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 320,
          child: PolariscopeTextField(
            label: 'Confirm',
            errorText: 'The passwords differ.',
          ),
        ),
      ),
    );
    final notched = tester
        .renderObjectList<RenderPolariscopeSurface>(
          find.byType(PolariscopeSurface),
        )
        .where((s) => s.debugUniforms[43] > 0)
        .toList();
    expect(notched, isNotEmpty);
    for (final s in notched) {
      // Its root (1.2 sizes in) and the ring standing past it end at least
      // 2 px short of the text's start: any less and the ring's light
      // reaches the first letter.
      final root = 1.2 * s.debugUniforms[42];
      expect(
        root + kNotchRingGap + 2 * kNotchRingReach,
        lessThanOrEqualTo(kFieldNotchRoom - 2),
      );
    }
  });

  testWidgets("a colour picker's swatch keeps its hue", (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: PolariscopeColorPicker(
            value: const Color(0xFF2F6FDE),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final prints = tester
        .renderObjectList<RenderPolariscopeSurface>(
          find.byType(PolariscopeSurface),
        )
        .map((s) => s.mould.print)
        .whereType<MouldPrint>()
        .toList();
    expect(prints, isNotEmpty);
    expect(prints.every((p) => p.keepsHue), isTrue);
  });

  testWidgets('a letter for a key\'s glyph keeps a halo', (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeIconButton(
          icon: const Text('B'),
          semanticLabel: 'Bold',
          onPressed: () {},
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(PolariscopeIconButton),
        matching: find.byType(ReliefText),
      ),
      findsOneWidget,
    );
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets("a dial's figures stay inside its bezel at ${scale}x", (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeDialPicker(
            value: 21,
            min: 10,
            max: 30,
            semanticLabel: 'Thermostat',
            format: (v, _) => '${v.round()} °C',
            onChanged: (_) {},
          ),
          textScale: scale,
        ),
      );
      final ring = tester
          .renderObjectList<RenderPolariscopeSurface>(
            find.byType(PolariscopeSurface),
          )
          .firstWhere((s) => s.mould.shape == MouldShape.ring);
      final box = _rectOf(tester, ring);
      final inner = ring.mould.ringInner;
      final figures = tester
          .renderObjectList<RenderParagraph>(
            find.descendant(
              of: find.byType(PolariscopeDialPicker),
              matching: find.byType(RichText),
            ),
          )
          .where((p) => p.text.toPlainText() != '21 °C')
          .toList();
      expect(figures, isNotEmpty);
      for (final f in figures) {
        final r = _rectOf(tester, f);
        final far = [
          r.topLeft,
          r.topRight,
          r.bottomLeft,
          r.bottomRight,
        ].map((p) => (p - box.center).distance).reduce(math.max);
        expect(far, lessThan(inner), reason: f.text.toPlainText());
      }
    });
  }

  testWidgets('a scroll area shows its thumb, tinted, while the keys hold '
      'its focus', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 240,
          height: 120,
          child: PolariscopeScrollArea(
            controller: controller,
            semanticLabel: 'Route stops',
            child: ListView(
              controller: controller,
              children: [
                for (var i = 1; i <= 12; i++)
                  SizedBox(height: 28, child: Text('Stop $i')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final tinted = _surfaces(
      tester,
      find.byType(PolariscopeScrollArea),
    ).where((s) => (s.stress?.focus ?? 0) > 0);
    expect(tinted, isNotEmpty);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets("a bar's labels share one size, clear of their places' "
        'edges, at ${scale}x', (tester) async {
      // The test font sets a glyph an em wide: at 600 the longest label
      // fits its place at 1x and must stop growing before 2x.
      tester.view.physicalSize = const Size(600, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 600,
            child: PolariscopeNavigationBar(
              selectedIndex: 3,
              onDestinationSelected: (_) {},
              destinations: const [
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.home),
                  label: 'Today',
                ),
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.list),
                  label: 'Tasks',
                ),
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.clock),
                  label: 'Time',
                ),
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          ),
          textScale: scale,
        ),
      );
      Rect drawn(RenderBox b) => MatrixUtils.transformRect(
        b.getTransformTo(null),
        Offset.zero & b.size,
      );
      final labels = [
        for (final l in ['Today', 'Tasks', 'Time', 'Settings'])
          drawn(tester.renderObject<RenderBox>(find.text(l))),
      ];
      final heights = labels.map((r) => r.height).toList();
      expect(
        heights.reduce(math.max) - heights.reduce(math.min),
        lessThan(0.5),
      );
      final places = tester
          .renderObjectList<RenderBox>(
            find.descendant(
              of: find.byType(PolariscopeNavigationBar),
              matching: find.byType(Expanded),
            ),
          )
          .map(drawn)
          .toList();
      for (final (i, l) in labels.indexed) {
        expect(l.left, greaterThanOrEqualTo(places[i].left + 5.5));
        expect(l.right, lessThanOrEqualTo(places[i].right - 5.5));
      }
    });
  }
}
