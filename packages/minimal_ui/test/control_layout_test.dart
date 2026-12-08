// Controls laid out, each read from what is drawn:
// (a) from 600 up no button, stepper, segmented control, inline calendar or
//     wheel stretches to its column: at most 320 px (a select and a date or
//     time row span it, as a form's text fields and tables do, so a form's
//     rows end on one edge);
// (b) a chosen or pressed fill covers the whole cell the user sees;
// (c) a glyph beside a title: its middle on the capitals' middle, both on
//     the row's centre line, within half a device pixel;
// (d) a select at 600, 1024, 1440 and 1920: its list opening on the field's
//     leading edge and at least as wide;
// (e) buttons sharing a row show one top and one bottom by what they draw,
//     each variant beside the others, on each ground, by day and by night.
// At each density Minimal ships.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/gallery.dart';
import 'flutter_test_config.dart' show longWalkLeakTesting;
import 'keylines_test.dart' show keylineScreens, loadKeylineFonts;
import 'support/plain_page.dart';

const Map<String, MinimalDensity> _densities = {
  'standard': MinimalDensity.standard,
  'compact': MinimalDensity.compact,
};

String _kind(Widget w) => w.runtimeType.toString().split('<').first;

const Set<String> _capped = {
  'MinimalButton',
  'MinimalSplitButton',
  'MinimalCounter',
  'MinimalSegmentedButton',
  'MinimalDatePicker',
  'MinimalDateRangePicker',
  'MinimalTimePicker',
  'MinimalCombobox',
};

/// A date or time picker's compact row is a form row: it spans its column, as
/// a select and a text field do. Its inline calendar and its wheel keep the
/// cap.
bool _formRow(Widget w) =>
    (w is MinimalDatePicker &&
        w.presentation == MinimalDatePickerPresentation.compact) ||
    (w is MinimalTimePicker && !w.wheel);

const Key _frame = Key('frame');

Widget _host(
  MinimalDensity density,
  Widget child, {
  Brightness brightness = Brightness.light,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: minimalPages,
  debugShowCheckedModeBanner: false,
  builder: (context, navigator) => MinimalHost(
    light: MinimalThemeData.standard(Brightness.light)
        .copyWith(density: density),
    dark: MinimalThemeData.standard(Brightness.dark).copyWith(density: density),
    brightness: brightness,
    child: RepaintBoundary(key: _frame, child: navigator!),
  ),
  home: plainPage(
    Center(
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  ),
);

/// The frame at [ratio] device pixels per logical pixel.
class _Shot {
  _Shot(this.width, this.ratio, this.bytes);

  final int width;
  final double ratio;
  final ByteData bytes;

  static Future<_Shot> take(WidgetTester tester, {double ratio = 1}) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_frame),
    );
    late _Shot shot;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: ratio);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      shot = _Shot(image.width, ratio, data!);
      image.dispose();
    });
    return shot;
  }

  /// The colour at device pixel ([x], [y]).
  int px(int x, int y) => bytes.getUint32((y * width + x) * 4);

  /// The colour at logical point [p].
  int at(Offset p) => px((p.dx * ratio).floor(), (p.dy * ratio).floor());

  /// The rows (device pixels) inside [r] whose pixels differ from [ground].
  (int, int)? inkRows(Rect r, int ground, {int over = 60}) {
    int? top, bottom;
    for (var y = (r.top * ratio).floor(); y < (r.bottom * ratio).ceil(); y++) {
      for (
        var x = (r.left * ratio).floor();
        x < (r.right * ratio).ceil();
        x++
      ) {
        if (_far(px(x, y), ground, over: over)) {
          top ??= y;
          bottom = y;
          break;
        }
      }
    }
    return top == null ? null : (top, bottom!);
  }
}

bool _far(int a, int b, {int over = 60}) {
  int c(int v, int s) => (v >> s) & 0xff;
  var d = 0;
  for (final s in const [24, 16, 8]) {
    d += (c(a, s) - c(b, s)).abs();
  }
  return d > over;
}

/// The face under a control's measure: its own Align and cap, which a
/// stretching column makes as wide as itself, are not drawn.
RenderBox _faceOf(RenderBox outer) {
  var box = outer;
  while (true) {
    final RenderBox? child = switch (box) {
      RenderPositionedBox(:final child) => child,
      RenderConstrainedBox(:final child) => child,
      _ => null,
    };
    if (child == null || !child.hasSize) return box;
    box = child;
  }
}

Rect _rectOf(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadKeylineFonts);

  group('(a) on a wide layout no control stretches past 320', () {
    Future<void> holds(WidgetTester tester, String at) async {
      for (final e
          in find
              .byWidgetPredicate(
                (w) => _capped.contains(_kind(w)) && !_formRow(w),
              )
              .evaluate()) {
        final outer = e.renderObject;
        if (outer is! RenderBox || !outer.hasSize || !outer.attached) continue;
        final box = _faceOf(outer);
        if (MediaQuery.sizeOf(e).width < MinimalLayout.compact) continue;
        final rect = _rectOf(box);
        if (!rect.overlaps(Offset.zero & const Size(1440, 900))) continue;
        expect(
          box.size.width,
          lessThanOrEqualTo(MinimalLayout.controlMax),
          reason: '$at: ${_kind(e.widget)} is ${box.size.width} wide at $rect',
        );
      }
    }

    Future<void> open(WidgetTester tester, String query) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        GalleryApp.at(Uri.parse('http://localhost/?$query')),
      );
      await _settle(tester);
    }

    // The everyday tier: every other page (Buttons, Selection and
    // Navigation among them) and the first app screen; the sweep tier the
    // rest.
    for (final (i, page) in examplePages.indexed) {
      testWidgets(
        page.name,
        (tester) async {
          await open(tester, 'page=${GalleryApp.pageSlug(page.name)}');
          await holds(tester, page.name);
        },
        tags: i.isOdd ? null : 'sweep',
        experimentalLeakTesting: longWalkLeakTesting,
      );
    }
    for (final (i, screen) in keylineScreens.indexed) {
      testWidgets(
        screen.name,
        (tester) async {
          await open(tester, 'app=${screen.app}');
          await screen.open(tester);
          await holds(tester, screen.name);
        },
        tags: i == 0 ? null : 'sweep',
        experimentalLeakTesting: longWalkLeakTesting,
      );
    }
  });

  group('(b) a pressed fill covers its cell', () {
    // Each control with three items, the first chosen; the second is
    // pressed and held. Its cell runs half way to its neighbours' marks and
    // over the control's face; the wash beside its mark is the fill.
    final controls = <String, Widget Function(ValueChanged<int>)>{
      'segmented': (on) => MinimalSegmentedButton<int>(
        segments: [
          const MinimalButtonSegment(0, Text('Day')),
          const MinimalButtonSegment(1, Text('Week')),
          const MinimalButtonSegment(2, Text('Month')),
        ],
        value: 0,
        onChanged: on,
      ),
      'tabs': (on) => MinimalTabBar(
        tabs: const [Text('Open'), Text('Done'), Text('All')],
        selectedIndex: 0,
        onChanged: on,
      ),
      'toggle group': (on) => MinimalToggleGroup<int>(
        items: [
          const MinimalToggleItem(
            0,
            icon: Icon(LucideIcons.bold),
            semanticLabel: 'Bold',
          ),
          const MinimalToggleItem(
            1,
            icon: Icon(LucideIcons.italic),
            semanticLabel: 'It',
          ),
          const MinimalToggleItem(
            2,
            icon: Icon(LucideIcons.underline),
            semanticLabel: 'U',
          ),
        ],
        selected: {0},
        onSelectionChanged: (_) {},
      ),
    };
    for (final MapEntry(key: name, value: build) in controls.entries) {
      for (final MapEntry(key: d, value: density) in _densities.entries) {
        testWidgets('$name, $d', (tester) async {
          await tester.pumpWidget(_host(density, build((_) {})));
          await tester.pumpAndSettle();
          final control = find.byWidgetPredicate(
            (w) => _kind(w) == _kind(build((_) {})),
          );
          final marks =
              find
                  .descendant(
                    of: control,
                    // A word's or a glyph's line (an icon draws one too).
                    matching: find.byType(RichText),
                  )
                  .evaluate()
                  .map((e) => (e.renderObject! as RenderBox))
                  .map((b) => b.localToGlobal(Offset.zero) & b.size)
                  .toList()
                ..sort((a, b) => a.left.compareTo(b.left));
          expect(marks.length, 3, reason: '$name: three marks');
          final face = tester.getRect(control);
          // What the control paints, inside the band its targets stand in.
          final painted = _paintedFace(tester, control);
          final mark = marks[1];
          final gesture = await tester.startGesture(mark.center);
          await tester.pump(const Duration(milliseconds: 200));
          final shot = await _Shot.take(tester);
          final fill = shot.at(Offset(mark.left - 2, mark.center.dy));
          // Its cell runs half way to its neighbours' reach: the box a tap
          // lands in round each mark (its tap target), else the mark.
          final targets = find
              .descendant(
                of: control,
                matching: find.byType(RawTapTargetPadding),
              )
              .evaluate()
              .map((e) => e.renderObject! as RenderBox)
              .map((b) => b.localToGlobal(Offset.zero) & b.size)
              .toList();
          Rect reach(Rect m) => targets
              .where((r) => r.contains(m.center) && r.width < face.width / 2)
              .fold(m, (a, r) => a.expandToInclude(r));
          final left = (reach(marks[0]).right + reach(mark).left) / 2;
          final right = (reach(mark).right + reach(marks[2]).left) / 2;
          for (final p in [
            Offset(left + 4, mark.center.dy),
            Offset(right - 4, mark.center.dy),
            Offset(mark.center.dx, painted.top + 4),
            Offset(mark.center.dx, painted.bottom - 5),
          ]) {
            expect(
              shot.at(p),
              fill,
              reason:
                  '$name ($d): the pressed fill stops short of $p '
                  '(cell ${left.toStringAsFixed(1)}..'
                  '${right.toStringAsFixed(1)}, face $painted)',
            );
          }
          await gesture.up();
          await tester.pumpAndSettle();
        }, tags: 'goldens');
      }
    }
  });

  group('(c) a glyph beside a title shares its middle', () {
    final rows = <String, Widget>{
      'list tile': const MinimalListTile(
        icon: Icon(LucideIcons.bell),
        title: Text('HABIT'),
      ),
      'form row': MinimalFormRow(
        label: const Text('HABIT'),
        icon: const Icon(LucideIcons.bell),
        onPressed: () {},
      ),
      'button': MinimalButton(
        icon: const Icon(LucideIcons.check),
        onPressed: () {},
        child: const Text('SAVE'),
      ),
    };
    for (final MapEntry(key: name, value: row) in rows.entries) {
      for (final MapEntry(key: d, value: density) in _densities.entries) {
        testWidgets('$name, $d', (tester) async {
          tester.view
            ..physicalSize = const Size(780, 400)
            ..devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _host(density, SizedBox(width: 320, child: row)),
          );
          await tester.pumpAndSettle();
          // The form row draws its own rule under its line: the line's
          // middle is its Row's, above the rule.
          final rowRect = tester.getRect(
            name == 'form row'
                ? find
                      .descendant(
                        of: find.byWidget(row),
                        matching: find.byType(Row),
                      )
                      .first
                : find.byWidget(row),
          );
          final icon = tester.getRect(
            find
                .descendant(of: find.byWidget(row), matching: find.byType(Icon))
                .first,
          );
          final words = tester.getRect(
            find.text(name == 'button' ? 'SAVE' : 'HABIT'),
          );
          final shot = await _Shot.take(tester, ratio: 2);
          // What the words stand on: the gap between the glyph and them.
          final ground = shot.at(Offset(words.left - 2, words.top + 1));
          // The capitals are drawn up to a few pixels off the laid-out line
          // (RawCapCenter moves only what it paints).
          final caps = shot.inkRows(
            Rect.fromLTRB(
              words.left,
              words.top - 4,
              words.right,
              words.bottom + 4,
            ),
            ground,
          )!;
          final capsMid = (caps.$1 + caps.$2 + 1) / 2;
          final glyphMid = icon.center.dy * 2;
          final rowMid = rowRect.center.dy * 2;
          final at =
              '$name ($d): capitals ${caps.$1}..${caps.$2}, glyph '
              'middle $glyphMid, row middle $rowMid (device px)';
          expect(
            (capsMid - glyphMid).abs(),
            lessThanOrEqualTo(0.5),
            reason: at,
          );
          expect((capsMid - rowMid).abs(), lessThanOrEqualTo(0.5), reason: at);
        }, tags: 'goldens');
      }
    }
  });

  group('(d) a select opens from its leading edge, at least as wide', () {
    // The everyday tier at 600, the compact width; the sweep tier
    // the wider three.
    for (final width in const [600.0, 1024.0, 1440.0, 1920.0]) {
      testWidgets(
        'Pickers at ${width.round()}',
        (tester) async {
          tester.view
            ..physicalSize = Size(width, 1000)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            GalleryApp.at(
              Uri.parse(
                'http://localhost/?page=${GalleryApp.pageSlug('Pickers')}',
              ),
            ),
          );
          await _settle(tester);
          final selects = find.byWidgetPredicate(
            (w) => _kind(w) == 'MinimalSelect',
          );
          expect(selects, findsWidgets);
          Element? first;
          for (final e in selects.evaluate()) {
            final face = _faceOf(e.renderObject! as RenderBox);
            final rect = _rectOf(face);
            final press =
                find
                        .descendant(
                          of: find.byElementPredicate((x) => x == e),
                          matching: find.byType(MinimalPressable),
                        )
                        .evaluate()
                        .first
                        .widget
                    as MinimalPressable;
            final enabled = press.enabled && press.onPressed != null;
            if (first == null && enabled && rect.bottom < 900) first = e;
          }
          // Open the first one the window shows and read the list's card.
          final field = _rectOf(_faceOf(first!.renderObject! as RenderBox));
          await tester.tapAt(field.centerLeft + const Offset(24, 0));
          await _settle(tester);
          final card = _rectOf(
            tester
                .renderObject<RenderCustomSingleChildLayoutBox>(
                  find.byType(CustomSingleChildLayout).last,
                )
                .child!,
          );
          final at = 'field $field, list $card';
          expect(
            card.left,
            moreOrLessEquals(field.left, epsilon: 0.5),
            reason: at,
          );
          expect(
            card.width,
            greaterThanOrEqualTo(field.width - 0.5),
            reason: at,
          );
        },
        tags: width == 600 ? null : 'sweep',
        experimentalLeakTesting: longWalkLeakTesting,
      );
    }
  });

  group('(e) buttons sharing a row show one top and one bottom', () {
    // The ghost variant draws no outline (its words alone, a wash under the
    // pointer), so the outlines compared are the filled and the bordered.
    const variants = [
      MinimalButtonVariant.primary,
      MinimalButtonVariant.secondary,
      MinimalButtonVariant.destructive,
    ];
    for (final brightness in Brightness.values) {
      for (final size in MinimalButtonSize.values) {
        for (final ground in const ['page', 'card']) {
          final at = '${brightness.name} · ${size.name} · on the $ground';
          testWidgets(at, (tester) async {
            tester.view
              ..physicalSize = const Size(1200, 400)
              ..devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            final theme = MinimalThemeData.standard(brightness);
            final paint = ground == 'page' ? theme.background : theme.card;
            await tester.pumpWidget(
              _host(
                MinimalDensity.standard,
                brightness: brightness,
                Container(
                  color: paint,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final v in variants) ...[
                        MinimalButton(
                          variant: v,
                          size: size,
                          onPressed: () {},
                          child: Text(
                            v == MinimalButtonVariant.secondary
                                ? 'Cancel'
                                : 'Sign out',
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final shot = await _Shot.take(tester, ratio: 2);
            final ink = shot.at(
              tester.getTopLeft(find.byType(Row).first) - const Offset(8, 8),
            );
            final edges = <String>[];
            for (final v in variants) {
              final r = tester.getRect(
                find.byWidgetPredicate(
                  (w) => w is MinimalButton && w.variant == v,
                ),
              );
              // Rows (device px) where the button draws anything off the
              // ground, across its middle half (clear of the corners).
              final drawn = shot.inkRows(
                Rect.fromLTRB(
                  r.left + r.width / 4,
                  r.top - 4,
                  r.right - r.width / 4,
                  r.bottom + 4,
                ),
                ink,
                over: 12,
              )!;
              edges.add('${v.name} ${drawn.$1}..${drawn.$2}');
            }
            // One top and one bottom: every button's drawn rows the same.
            final spans = {for (final e in edges) e.split(' ')[1]};
            expect(spans, hasLength(1), reason: '$at: ${edges.join(', ')}');
          }, tags: 'goldens');
        }
      }
    }
  });
}

/// What [control] paints: the face inside its first tap target or tap band
/// (the band a segmented track stands in), else the first box it decorates.
Rect _paintedFace(WidgetTester tester, Finder control) {
  final rooms = find.descendant(
    of: control,
    matching: find.byWidgetPredicate(
      (w) =>
          w is RawTapTargetPadding ||
          w.runtimeType.toString() == 'MinimalTapBand',
    ),
    matchRoot: true,
  );
  if (rooms.evaluate().isEmpty) {
    return tester.getRect(
      find.descendant(of: control, matching: find.byType(DecoratedBox)).first,
    );
  }
  RenderBox? face;
  tester
      .renderObject<RenderBox>(rooms.first)
      .visitChildren((c) => face = c as RenderBox);
  return face!.localToGlobal(Offset.zero) & face!.size;
}
