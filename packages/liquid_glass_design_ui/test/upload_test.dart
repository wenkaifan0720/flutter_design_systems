import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/faint.dart' show Faint;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

const _page = Color(0xFFF2F2F7);

/// [child] [width] wide in the middle of a light page. The test font's letters are as wide as they are high: 'Drop files here' beside 'Choose'
/// needs more than 330.
Widget _on(
  Widget child, {
  double width = 330,
  double text = 1,
  TextDirection way = TextDirection.ltr,
}) => stage(
  Center(
    child: SizedBox(width: width, child: child),
  ),
  color: _page,
  text: text,
  way: way,
);

void _near(List<int> seen, List<int> want, {int by = 4, String what = ''}) {
  for (var c = 0; c < 3; c++) {
    expect(
      (seen[c] - want[c]).abs(),
      lessThanOrEqualTo(by),
      reason: '$what: $seen, not $want',
    );
  }
}

bool _ringShown(WidgetTester t, Finder of) => t
    .widgetList<Ring>(find.descendant(of: of, matching: find.byType(Ring)))
    .any((ring) => ring.shown);

void main() {
  SceneBinding.instance;

  group('file drop', () {
    testWidgets(
      'a file dragged over turns its wash to the accent, and back when it goes',
      (t) async {
        await ready(t);
        for (final (dragging, want) in [
          (false, [242, 242, 247]),
          (true, [225, 235, 248]),
          (false, [242, 242, 247]),
        ]) {
          await t.pumpWidget(
            _on(GlassFileDrop(onChoose: () {}, dragging: dragging)),
          );
          await t.pumpAndSettle();
          final place = t.getRect(find.byType(GlassFileDrop));
          _near(
            (await see(t)).colour(Offset(place.left + 40, place.top + 4)),
            want,
            what: dragging ? 'dragged over' : 'at rest',
          );
        }
      },
    );

    testWidgets(
      'a press anywhere on it, its button, and Enter call onChoose; it is one stop for the keyboard, with a ring round it',
      (t) async {
        var chosen = 0;
        await t.pumpWidget(
          _on(
            Column(
              children: [
                GlassFileDrop(onChoose: () => chosen++),
                GlassButton(onPressed: () {}, child: const Text('After')),
              ],
            ),
          ),
        );
        await t.tap(find.text('Drop files here'));
        await t.pumpAndSettle();
        await t.tap(find.text('Choose'));
        await t.pumpAndSettle();
        expect(chosen, 2);
        expect(_ringShown(t, find.byType(GlassFileDrop)), isFalse);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        expect(_ringShown(t, find.byType(GlassFileDrop)), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(chosen, 3);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        expect(
          _ringShown(t, find.byType(GlassFileDrop)),
          isFalse,
          reason: 'the next stop is the button after it, not its own',
        );
        expect(Focus.of(t.element(find.text('After'))).hasFocus, isTrue);
      },
    );

    testWidgets(
      "at large text its symbol grows, no further than a bar's, and its words stand over Choose, not a word a line",
      (t) async {
        const most = 21 / 17;
        Iterable<Size> symbols() => t
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(GlassFileDrop),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.size)
            .where((size) => size.width > 0);
        await t.pumpWidget(_on(GlassFileDrop(onChoose: () {}), width: 600));
        expect(symbols(), contains(const Size(22, 22)));
        var words = t.getRect(find.text('Drop files here')),
            choose = t.getRect(find.text('Choose'));
        expect(
          choose.center.dy,
          closeTo(words.center.dy, 1),
          reason: 'side by side at the usual size',
        );
        for (final way in TextDirection.values) {
          await t.pumpWidget(
            _on(GlassFileDrop(onChoose: () {}), width: 600, text: 2, way: way),
          );
          expect(t.takeException(), isNull);
          expect(
            symbols().any(
              (size) =>
                  (size.width - 22 * most).abs() < .01 &&
                  (size.height - 22 * most).abs() < .01,
            ),
            isTrue,
            reason: '${symbols()}',
          );
          words = t.getRect(find.text('Drop files here'));
          choose = t.getRect(find.text('Choose'));
          expect(
            words.height,
            closeTo(2 * 15 * 1.3, 1),
            reason: 'one line, $way',
          );
          expect(
            choose.top,
            greaterThan(words.bottom),
            reason: 'Choose under the words, $way',
          );
          if (way == TextDirection.ltr) {
            expect(
              t.getRect(find.byType(GlassButton)).left,
              closeTo(words.left, 1),
              reason: 'under the words, where they start',
            );
          } else {
            expect(
              t.getRect(find.byType(GlassButton)).right,
              closeTo(words.right, 1),
              reason: 'under the words, where they start',
            );
          }
        }
      },
    );

    testWidgets(
      "without onChoose it can't be used: faded, and nothing takes a press",
      (t) async {
        await t.pumpWidget(_on(const GlassFileDrop(onChoose: null)));
        expect(
          t
              .widget<Faint>(
                find
                    .descendant(
                      of: find.byType(GlassFileDrop),
                      matching: find.byType(Faint),
                    )
                    .first,
              )
              .off,
          isTrue,
        );
        await t.tap(find.text('Choose'), warnIfMissed: false);
        await t.pumpAndSettle();
      },
    );

    testWidgets(
      'right to left, the tray is on the right and the button on the left',
      (t) async {
        await t.pumpWidget(
          _on(
            GlassFileDrop(onChoose: () {}),
            width: 600,
            way: TextDirection.rtl,
          ),
        );
        expect(
          t.getRect(find.text('Choose')).right,
          lessThan(t.getRect(find.text('Drop files here')).left),
        );
      },
    );

    testWidgets('a screen reader hears one button, with the words on it', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(_on(GlassFileDrop(onChoose: () {})));
      expect(
        t.getSemantics(find.bySemanticsLabel('Drop files here, Choose')),
        matchesSemantics(
          label: 'Drop files here, Choose',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(find.bySemanticsLabel('Choose'), findsNothing);
      handle.dispose();
    });
  });

  group('upload row', () {
    testWidgets(
      'a name, how much has gone and a thin bar; a cross stops it; at 1 a tick in its place',
      (t) async {
        var stopped = 0;
        Widget row(double progress) => GlassUploadRow(
          name: const Text('ridge-map.pdf'),
          detail: Text(progress < 1 ? '1.2 of 2.4 MB' : '2.4 MB'),
          progress: progress,
          onCancel: () => stopped++,
        );
        await t.pumpWidget(_on(row(.5)));
        expect(
          t.widget<GlassProgressBar>(find.byType(GlassProgressBar)).value,
          .5,
        );
        await t.tap(find.bySemanticsLabel('Cancel'));
        expect(stopped, 1);
        await t.pumpWidget(_on(row(1)));
        expect(find.bySemanticsLabel('Cancel'), findsNothing);
      },
    );

    testWidgets(
      'its cross under a pointer: a 4.6 % black in the light and a 4.8 % white in the dark, at once on a desktop',
      (t) async {
        await ready(t);
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        for (final brightness in Brightness.values) {
          await mouse.moveTo(Offset.zero);
          await t.pumpWidget(
            stage(
              RawPlatformScope(
                platform: TargetPlatform.macOS,
                child: SizedBox(
                  width: 330,
                  child: GlassUploadRow(
                    key: ValueKey(brightness),
                    name: const Text('ridge-map.pdf'),
                    progress: .5,
                    onCancel: () {},
                  ),
                ),
              ),
              brightness: brightness,
              color: brightness == Brightness.light
                  ? const Color(0xFFFFFFFF)
                  : const Color(0xFF1C1C1E),
            ),
          );
          await t.pumpAndSettle();
          final x = t.getRect(find.bySemanticsLabel('Cancel')),
              rim = x.center - const Offset(10, 0);
          final rest = (await see(t)).at(rim);
          await mouse.moveTo(x.center);
          final first = (await see(t)).at(rim);
          await t.pumpAndSettle();
          final over = (await see(t)).at(rim);
          final want = brightness == Brightness.light
              ? -.046 * rest
              : .048 * (255 - rest);
          expect(
            over - rest,
            closeTo(want, 1.5),
            reason: '$brightness: $rest, $over',
          );
          expect(first, over, reason: 'at once');
        }
        await mouse.removePointer();
      },
    );

    testWidgets(
      'its words grow with the text, the name ends in an ellipsis, and nothing overflows',
      (t) async {
        await t.pumpWidget(
          _on(
            GlassUploadRow(
              name: const Text('a-very-long-file-name-for-the-ridge.pdf'),
              progress: .3,
              onCancel: () {},
            ),
            text: 2,
          ),
        );
        expect(t.takeException(), isNull);
        expect(
          t.getSize(find.textContaining('a-very-long')).height,
          lessThan(2 * 17 * 1.3 + 2),
        );
        final doc = t
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(GlassUploadRow),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.size);
        expect(
          doc.any(
            (size) =>
                (size.width - 22 * 21 / 17).abs() < .01 &&
                (size.height - 26 * 21 / 17).abs() < .01,
          ),
          isTrue,
          reason: 'the document grows as far as a bar symbol: $doc',
        );
      },
    );

    testWidgets(
      'a screen reader hears the name and how much has gone as one, the bar as its share, and the cross as Cancel',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          _on(
            GlassUploadRow(
              name: const Text('ridge-map.pdf'),
              detail: const Text('1.2 of 2.4 MB'),
              progress: .5,
              onCancel: () {},
            ),
          ),
        );
        expect(
          t.getSemantics(find.text('ridge-map.pdf')).label,
          'ridge-map.pdf\n1.2 of 2.4 MB',
        );
        expect(t.getSemantics(find.byType(GlassProgressBar)).value, '50%');
        expect(
          t.getSemantics(find.bySemanticsLabel('Cancel')),
          matchesSemantics(
            label: 'Cancel',
            isButton: true,
            hasTapAction: true,
            hasFocusAction: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('the cross can say what it stops, where a list holds several', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      var stopped = 0;
      await t.pumpWidget(
        _on(
          GlassUploadRow(
            name: const Text('ridge-map.pdf'),
            progress: .5,
            onCancel: () => stopped++,
            cancelLabel: 'Cancel upload',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Cancel'), findsNothing);
      await t.tap(find.bySemanticsLabel('Cancel upload'));
      expect(stopped, 1);
      handle.dispose();
    });
  });
}
