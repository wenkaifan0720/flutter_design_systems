import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// On every style, light and dark, over a plain page, a grey one and a busy one, every word on a large pane (a sheet, an alert, a menu, a
// popover) reads at 4.5:1 against the glass beside it, second-rank, accent and red words too; a sign and the words that stand in for
// others (a field's hint) read at 3:1. Default's are measured beside them, not held to the bar: it stays as Apple's is.
void main() {
  SceneBinding.instance;
  const styles = [
    ('default', GlassStyle.standard),
    ('ice', GlassStyle.ice),
    ('soap bubble', GlassStyle.soapBubble),
    ('crystal', GlassStyle.crystal),
  ];

  for (final brightness in Brightness.values) {
    testWidgets(
      '${brightness.name}: words and signs on panes read on every style',
      (t) async {
        await ready(t, size: const Size(402, 874));
        final dark = brightness == Brightness.dark;
        final low = <String>[], seen = <String, double>{};
        void hold(String style, String what, double ratio, double floor) {
          seen['$style $what'] = ratio;
          if (!style.startsWith('default ') && ratio < floor) {
            low.add('$style, $what: ${ratio.toStringAsFixed(2)}');
          }
        }

        for (final ground in ['plain', 'grey', 'busy']) {
          Widget page() => switch (ground) {
            'busy' => const CustomPaint(
              painter: _Busy(),
              child: SizedBox.expand(),
            ),
            _ => const SizedBox.expand(),
          };
          final colour = switch (ground) {
            'grey' => const Color(0xFF808080),
            _ => dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
          };
          Future<void> show(Widget child, GlassStyle style) async {
            await t.pumpWidget(
              stage(
                KeyedSubtree(
                  key: UniqueKey(),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: dark
                          ? const Color(0xFFFFFFFF)
                          : const Color(0xFF000000),
                    ),
                    child: Overlay.wrap(child: child),
                  ),
                ),
                style: style,
                brightness: brightness,
                color: colour,
                size: const Size(402, 874),
              ),
            );
            await t.pump(const Duration(seconds: 2));
          }

          for (final (name, style) in styles) {
            final at = '$name on $ground';

            // A sheet: a title, a section's heading, a row with a second line and a note, an action, a red action, and a picker.
            await show(
              DefaultTextStyle(
                style: TextStyle(
                  color: dark
                      ? const Color(0xFFFFFFFF)
                      : const Color(0xFF000000),
                ),
                child: Overlay(
                  initialEntries: [
                    OverlayEntry(
                      builder: (_) => GlassSheet(
                        open: true,
                        heights: const [.62, 1],
                        content: (_) => Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Filters'),
                              GlassListSection(
                                header: const Text('Project'),
                                children: [
                                  const GlassListRow(
                                    title: Text('Open studio'),
                                    subtitle: Text('Four tasks'),
                                    additionalInfo: Text('Nov 20'),
                                  ),
                                  GlassListRow(
                                    title: const Text('Sort by'),
                                    trailing: GlassMenuPicker<String>(
                                      value: 'Due date',
                                      options: const ['Due date', 'Title'],
                                      onChanged: (_) {},
                                    ),
                                  ),
                                  GlassListRow(
                                    title: const Text('Add a project'),
                                    role: GlassRowRole.action,
                                    onTap: () {},
                                  ),
                                  GlassListRow(
                                    title: const Text('Delete the list'),
                                    role: GlassRowRole.destructive,
                                    onTap: () {},
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        child: page(),
                      ),
                    ),
                  ],
                ),
              ),
              style,
            );
            for (final words in [
              'Filters',
              'Project',
              'Open studio',
              'Four tasks',
              'Nov 20',
              'Sort by',
              'Due date',
              'Add a project',
              'Delete the list',
            ]) {
              hold(
                at,
                'sheet "$words"',
                await _reads(t, find.text(words)),
                4.5,
              );
            }
            hold(at, 'sheet chevrons', await _sign(t, _chevrons(t)), 3);

            // An alert: its title, its message, an answer, a red one and the one that cancels.
            late BuildContext home;
            await show(
              Navigator(
                onGenerateRoute: (settings) => PageRouteBuilder<void>(
                  settings: settings,
                  pageBuilder: (context, _, _) {
                    home = context;
                    return page();
                  },
                ),
              ),
              style,
            );
            unawaited(
              showGlassAlert(
                home,
                title: 'Unsaved changes',
                message: 'Save your changes before leaving this task?',
                actions: [
                  GlassAlertAction(label: 'Save changes', onPressed: () {}),
                  GlassAlertAction(
                    label: 'Discard',
                    destructive: true,
                    onPressed: () {},
                  ),
                  GlassAlertAction(
                    label: 'Keep editing',
                    cancel: true,
                    onPressed: () {},
                  ),
                ],
              ),
            );
            await t.pumpAndSettle();
            for (final words in [
              'Unsaved changes',
              'Save your changes before leaving this task?',
              'Save changes',
              'Discard',
              'Keep editing',
            ]) {
              hold(
                at,
                'alert "$words"',
                await _reads(t, find.text(words)),
                4.5,
              );
            }

            // A menu, opened from a picker made of glass.
            await show(
              Stack(
                children: [
                  Positioned.fill(child: page()),
                  Overlay.wrap(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: GlassMenuPicker<String>(
                        value: 'Time',
                        options: const ['Today', 'Time', 'Settings'],
                        onChanged: (_) {},
                        glass: true,
                      ),
                    ),
                  ),
                ],
              ),
              style,
            );
            await t.tap(find.byType(GlassMenuPicker<String>));
            await t.pumpAndSettle();
            for (final words in ['Today', 'Time', 'Settings']) {
              hold(
                at,
                'menu "$words"',
                await _reads(
                  t,
                  find.descendant(
                    of: find.byType(GlassRow),
                    matching: find.text(words),
                  ),
                ),
                4.5,
              );
            }

            // A popover with a line and a second-rank line under it.
            await show(
              Stack(
                children: [
                  Positioned.fill(child: page()),
                  Align(
                    alignment: const Alignment(0, -.6),
                    child: GlassPopover(
                      open: true,
                      content: (_) => const Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Share the walk'),
                            DefaultGlassTextTone(
                              tone: GlassTextTone.secondary,
                              child: Text('Two people can see it'),
                            ),
                          ],
                        ),
                      ),
                      child: const SizedBox.square(dimension: 44),
                    ),
                  ),
                ],
              ),
              style,
            );
            for (final words in ['Share the walk', 'Two people can see it']) {
              hold(
                at,
                'popover "$words"',
                await _reads(t, find.text(words)),
                4.5,
              );
            }

            // A search field: its sign, drawn in the ink of the words typed into it, and its hint.
            await show(
              Stack(
                children: [
                  Positioned.fill(child: page()),
                  const Center(
                    child: SizedBox(width: 360, child: GlassSearchField()),
                  ),
                ],
              ),
              style,
            );
            final field = t.getRect(find.byType(GlassSearchField)),
                sign = Rect.fromLTWH(
                  field.left + 14,
                  field.center.dy - 10,
                  20,
                  20,
                );
            hold(at, 'search sign and words', await _sign(t, sign), 4.5);
            hold(at, 'search hint', await _reads(t, find.text('Search')), 3);
            await t.pumpWidget(const SizedBox());
            await t.pump(const Duration(seconds: 1));
          }
        }
        // ignore: avoid_print
        print(
          seen.entries
              .map((e) => '${e.key}: ${e.value.toStringAsFixed(2)}')
              .join('\n'),
        );
        expect(low, isEmpty);
      },
    );
  }

  // A key dyed in a colour of its own, as the one that applies a sheet, is Apple's glass in that colour on every style: white words, as
  // legible as on Default's.
  for (final brightness in Brightness.values) {
    testWidgets(
      '${brightness.name}: a key dyed in the accent carries white words on every style, as on Default',
      (t) async {
        await ready(t);
        final wrong = <String>[], ratios = <String, double>{};
        for (final (name, style) in styles) {
          await t.pumpWidget(
            stage(
              KeyedSubtree(
                key: UniqueKey(),
                child: Center(
                  child: GlassButtonGroup(
                    tint: const Color(0xFF0088FF),
                    items: [
                      GlassBarItem(
                        label: const Text('Apply'),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
              style: style,
              brightness: brightness,
            ),
          );
          await t.pump(const Duration(seconds: 1));
          final ink = t
              .renderObject<RenderParagraph>(find.text('Apply'))
              .text
              .style
              ?.color;
          final ratio = await _reads(t, find.text('Apply'));
          if (ink == null || ink.computeLuminance() < .9) {
            wrong.add('$name: words in $ink');
          }
          ratios[name] = ratio;
        }
        for (final MapEntry(key: name, value: ratio) in ratios.entries) {
          if ((ratio - ratios['default']!).abs() > .01) {
            wrong.add(
              '$name: ${ratio.toStringAsFixed(2)}, Default ${ratios['default']!.toStringAsFixed(2)}',
            );
          }
        }
        expect(ratios.keys.first, 'default');
        expect(wrong, isEmpty);
      },
    );
  }
}

// Stripes of black and white, a page busy enough to show what a pane keeps of it.
class _Busy extends CustomPainter {
  const _Busy();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = const Color(0xFF000000);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = 0.0; x < size.width; x += 12) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 6, size.height), ink);
    }
  }

  @override
  bool shouldRepaint(_Busy oldDelegate) => false;
}

// Where a picker's chevrons lie.
Rect _chevrons(WidgetTester t) => t.getRect(
  find
      .byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter.runtimeType.toString() == '_ChevronsPainter',
      )
      .first,
);

double _lum(List<int> c) {
  double ch(int v) => v / 255 <= .04045
      ? v / 255 / 12.92
      : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble();
  return .2126 * ch(c[0]) + .7152 * ch(c[1]) + .0722 * ch(c[2]);
}

double _ratio(double a, double b) =>
    (math.max(a, b) + .05) / (math.min(a, b) + .05);

// The strongest ink in a box against the ground just beside it, at its worse side.
Future<double> _inBox(WidgetTester t, Rect box, List<Offset> sides) async {
  final seen = await see(t);
  var least = double.infinity;
  for (final side in sides) {
    final ground = _lum(seen.colour(side));
    var best = 1.0;
    for (var y = box.top.floorToDouble(); y < box.bottom; y++) {
      for (var x = box.left.floorToDouble(); x < box.right; x++) {
        best = math.max(
          best,
          _ratio(_lum(seen.colour(Offset(x + .5, y + .5))), ground),
        );
      }
    }
    least = math.min(least, best);
  }
  return least;
}

// Words, against the glass 4 points before and after their letters.
Future<double> _reads(WidgetTester t, Finder found) {
  final box = _letters(t, found);
  return _inBox(t, box, [
    box.centerLeft - const Offset(4, 0),
    box.centerRight + const Offset(4, 0),
  ]);
}

// A sign, against the glass 4 points after it.
Future<double> _sign(WidgetTester t, Rect box) =>
    _inBox(t, box, [box.centerRight + const Offset(4, 0)]);

// Where a label's letters lie.
Rect _letters(WidgetTester t, Finder found) {
  final words = t.renderObject<RenderParagraph>(
        find
            .descendant(
              of: found.first,
              matching: find.byType(RichText),
              matchRoot: true,
            )
            .first,
      ),
      boxes = words.getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: words.text.toPlainText().length,
        ),
      );
  if (boxes.isEmpty) return t.getRect(found.first);
  final box = boxes
      .map((b) => b.toRect())
      .reduce((a, b) => a.expandToInclude(b));
  return Rect.fromPoints(
    words.localToGlobal(box.topLeft),
    words.localToGlobal(box.bottomRight),
  );
}
