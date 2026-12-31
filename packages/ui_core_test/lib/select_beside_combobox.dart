/// Tests for the lists that a design system's fields open, such as those of a select, a combobox or a tag input
/// ([testSelectBesideCombobox]).
///
/// ```dart
/// testSelectBesideCombobox(
///   app: (brightness, home) => PlannerApp(brightness: brightness, home: home),
///   select: (options, value) =>
///       PlannerSelect(options: options, value: value, onChanged: (_) {}),
///   combobox: (options, value) =>
///       PlannerCombobox(options: options, value: value, onSelected: (_) {}),
///   tagInput: (options) =>
///       PlannerTagInput(options: options, values: const [], onChanged: (_) {}),
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/drawn_shapes.dart';
import 'src/internal/opened.dart';

/// Tests that the lists of a [combobox] and a [select] have the same design and distance from their field, and that a
/// tap on the arrow of a combobox opens its list.
///
/// No list can show a keyboard focus before an arrow key is pressed, and a [menu] and a [palette] must highlight one
/// row at most. It also runs [testRowCorners].
///
/// [app] puts a page in the design system's app, in light or dark mode. [tagInput] builds a tag input without a value,
/// and [menu] a button that opens a menu.
///
/// Set [keysApart] to true if the focused row stays highlighted while the pointer is on another row, as in Fluent.
void testSelectBesideCombobox({
  required Widget Function(Brightness brightness, Widget home) app,
  required Widget Function(List<String> options, String? value) select,
  required Widget Function(List<String> options, String? value) combobox,
  Widget Function(List<String> options)? tagInput,
  Widget Function(List<String> actions)? menu,
  void Function(BuildContext context, List<String> commands)? palette,
  bool keysApart = false,
}) {
  const computer = TargetPlatformVariant({TargetPlatform.macOS});

  testRowCorners(
    app: app,
    lists: {
      'a select': (options) => select(options, options[1]),
      'a combobox': (options) => combobox(options, options[1]),
      'a menu': ?menu,
    },
    palette: palette,
  );
  testWidgets("a press on the sign at a combobox's end opens its list", (
    tester,
  ) async {
    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      final page = _Page(field: () => combobox(_words, _words[1]));
      expect(
        await _opensAtItsEnd(tester, app(Brightness.light, page), kind),
        isTrue,
        reason: 'With a ${kind.name}.',
      );
    }
  }, variant: computer);

  for (final brightness in Brightness.values) {
    Future<_List> open(WidgetTester tester, ValueGetter<Widget> field) =>
        _List.open(tester, app(brightness, _Page(field: field)));

    testWidgets("a combobox's list marks its value as a select's does in "
        '${brightness.name}', (tester) async {
      final theirs = await open(tester, () => select(_words, _words[1]));
      final opened = await theirs.rows();
      final place = theirs.place;
      await theirs.over(2);
      final pointed = await theirs.rows();
      await theirs.close();

      final ours = await open(tester, () => combobox(_words, _words[1]));
      final weOpened = await ours.rows();
      final ourPlace = ours.place;
      await ours.over(2);
      final wePointed = await ours.rows();
      await ours.buildAnew();
      final weBuiltAnew = await ours.rows();
      await ours.close();

      _expectAlike(
        [
          ("the value's row, as the list opens", weOpened[1], opened[1]),
          ('a row that is not the value', weOpened[0], opened[0]),
          ("the value's row, the pointer on another", wePointed[1], pointed[1]),
          ('the row under the pointer', wePointed[2], pointed[2]),
        ],
        "a combobox's list",
        "a select's",
      );
      _expectAlike(
        [("the value's row", weBuiltAnew[1], wePointed[1])],
        "a combobox's list, once the page has built its options anew,",
        'before',
      );
      expect(
        (ourPlace - place).distance,
        lessThanOrEqualTo(1),
        reason:
            "The words of a combobox's first row stand at $ourPlace from their "
            "field's foot, a select's at $place.",
      );
    }, variant: computer);

    testWidgets("a combobox's list that opens upwards is as far from its field "
        "as a select's in ${brightness.name}", (tester) async {
      Future<_List> open(ValueGetter<Widget> field) =>
          _List.open(tester, app(brightness, _Page(field: field, low: true)));
      final theirs = await open(() => select(_words, _words[1]));
      final room = theirs.roomUnder;
      await theirs.close();
      final ours = await open(() => combobox(_words, _words[1]));
      final ourRoom = ours.roomUnder;
      await ours.close();
      expect(room, greaterThan(0), reason: "A select's list opens downwards.");
      expect(
        (ourRoom - room).abs(),
        lessThanOrEqualTo(1),
        reason:
            "The words of a combobox's last row stand $ourRoom over their "
            "field, a select's $room.",
      );
    }, variant: computer);

    testWidgets("the keys mark a combobox's row as a select's in "
        '${brightness.name}', (tester) async {
      final theirs = await open(tester, () => select(_words, _words[1]));
      final opened = await theirs.rows();
      await theirs.press(LogicalKeyboardKey.arrowDown);
      final keyed = await theirs.rows();
      await theirs.close();
      expect(
        keyed[2].off(opened[2]).count,
        greaterThan(_slack),
        reason:
            "An arrow key doesn't go on from a select's value to the row "
            'after it, or marks no row.',
      );

      final ours = await open(tester, () => combobox(_words, _words[1]));
      final weOpened = await ours.rows();
      await ours.press(LogicalKeyboardKey.arrowDown);
      final weKeyed = await ours.rows();
      await ours.over(0);
      final wePointed = await ours.rows();
      await ours.close();

      _expectAlike(
        [
          ('the row the keys are on', weKeyed[2], keyed[2]),
          ("the value's row, the keys on another", weKeyed[1], keyed[1]),
        ],
        "a combobox's list",
        "a select's",
      );
      _expectAlike(
        [
          (
            'the row the keys were on',
            wePointed[2],
            keysApart ? weKeyed[2] : weOpened[2],
          ),
        ],
        "a combobox's list, the pointer on another row,",
        keysApart ? 'with the keys on it' : 'before the keys',
      );
    }, variant: computer);

    testWidgets('a list with no value opens with no sign of the keyboard in '
        '${brightness.name}', (tester) async {
      for (final (name, field) in [
        ("a combobox's list", () => combobox(_words, null)),
        if (tagInput != null) ("a tag input's list", () => tagInput(_words)),
      ]) {
        final list = await open(tester, field);
        final opened = await list.rows();
        await list.over(0);
        final first = await list.rows();
        await list.over(2);
        final last = await list.rows();
        await list.close();
        _expectAlike(
          [
            // The row Return takes: as under the pointer, or as any other.
            if (opened[0].off(last[0]).count > _slack)
              ('the first row, as the list opens', opened[0], first[0]),
            ('the second row, as the list opens', opened[1], last[1]),
          ],
          name,
          'under the pointer, or at rest',
        );
      }
    }, variant: computer);

    if (menu != null || palette != null) {
      testWidgets('a menu marks one row at most, and none as a press opens it, '
          'in ${brightness.name}', (tester) async {
        for (final (name, field, opensOnFirst) in [
          if (menu != null) ('a menu', () => menu(_words), false),
          if (palette != null)
            (
              'a command palette',
              () => _Opener((context) => palette(context, _words)),
              true,
            ),
        ]) {
          final list = await _List.open(
            tester,
            app(brightness, _Page(field: field, wide: false)),
          );
          final opened = await list.rows();
          await list.over(0);
          final first = await list.rows();
          await list.over(1);
          final second = await list.rows();
          await list.press(LogicalKeyboardKey.arrowDown);
          final keyed = await list.rows();
          await list.over(0);
          final back = await list.rows();
          await list.close();
          _expectAlike(
            [
              (
                'the first row, as it opens',
                opened[0],
                opensOnFirst ? first[0] : second[0],
              ),
              ('the second row, as it opens', opened[1], first[1]),
              ('the third row, as it opens', opened[2], first[2]),
              (
                'the row the pointer was on, the keys gone on',
                keyed[1],
                first[1],
              ),
              (
                'the row the keys were on, the pointer on another',
                back[2],
                first[2],
              ),
            ],
            name,
            'at rest, or under the pointer where Return takes it',
          );
          expect(
            [
              for (final (what, marked, rest) in [
                ('the row under the pointer', first[0], second[0]),
                ('the row the keys go to', keyed[2], first[2]),
              ])
                if (marked.off(rest).count <= _slack) what,
            ],
            isEmpty,
            reason: 'In $name nothing marks these.',
          );
        }
      }, variant: computer);
    }
  }
}

/// Tests that the highlight of the first and the last row in a list stays inside the list's corners.
///
/// Each of [lists] builds a control that opens a list of the given options when it is pressed, and [palette] opens a
/// command palette. Test with the design system's roundest theme too.
void testRowCorners({
  required Widget Function(Brightness brightness, Widget home) app,
  required Map<String, Widget Function(List<String> options)> lists,
  void Function(BuildContext context, List<String> commands)? palette,
}) {
  for (final brightness in Brightness.values) {
    for (final (name, field) in [
      for (final MapEntry(key: name, value: list) in lists.entries)
        (name, () => list(_words)),
      if (palette != null)
        (
          'a command palette',
          () => _Opener((context) => palette(context, _words)),
        ),
    ]) {
      testWidgets('the rows of $name keep to its corners in '
          '${brightness.name}', (tester) async {
        final list = await _List.open(
          tester,
          app(brightness, _Page(field: field, wide: false)),
        );
        await list.over(2);
        final between = await drawnShapes(tester);
        final past = <String>[];
        for (final (which, row) in [
          ('first', 0),
          ('last', _words.length - 1),
        ]) {
          await list.over(row);
          for (final (_, out) in drawnPastCorners(
            between,
            await drawnShapes(tester),
          )) {
            past.add('the $which row: ${out.toStringAsFixed(1)} px');
          }
        }
        await list.close();
        expect(past, isEmpty, reason: 'Drawn out of the corner of the list.');
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}

// Presses the sign at the end of [app]'s field, and says whether a list opened.
Future<bool> _opensAtItsEnd(
  WidgetTester tester,
  Widget app,
  PointerDeviceKind kind,
) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox.expand());
  await tester.pumpWidget(app);
  await tester.pump(const Duration(seconds: 1));
  final box = find.byKey(_field);
  final text = find.descendant(of: box, matching: find.byType(EditableText));
  await tester.tapAt(
    Offset(tester.getRect(box).right - 14, tester.getRect(text).center.dy),
    kind: kind,
  );
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final opened = find.text(_words.last).evaluate().isNotEmpty;
  await tester.pumpWidget(const SizedBox.expand());
  await tester.pump(const Duration(seconds: 1));
  return opened;
}

const List<String> _words = ['Amber', 'Birch', 'Coral', 'Dusty'];

// The pixels that may differ between two rows drawn alike.
const int _slack = 6;

void _expectAlike(
  List<(String, _Row, _Row)> rows,
  String ours,
  String theirs,
) => expect(
  [
    for (final (what, our, their) in rows)
      if (our.off(their) case (:final count, :final at) when count > _slack)
        '$what: $count pixels, ${at.left.round()} to ${at.right.round()} '
            'from its start, ${at.top.round()} to ${at.bottom.round()} from '
            'its top',
  ],
  isEmpty,
  reason: 'In $ours these are not drawn as $theirs.',
);

class _Page extends StatefulWidget {
  const _Page({required this.field, this.wide = true, this.low = false});

  final ValueGetter<Widget> field;
  final bool wide;

  // At the window's foot, so that a list opens upwards.
  final bool low;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  // Builds the field again, its options with it.
  void again() => setState(() {});

  @override
  Widget build(BuildContext context) => Align(
    alignment: widget.low ? Alignment.bottomLeft : Alignment.topLeft,
    child: Padding(
      // Off the grid a design system may keep to.
      padding: const EdgeInsets.fromLTRB(43, 80, 37, 40),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.wide ? 320 : 0,
          maxWidth: 320,
        ),
        child: KeyedSubtree(key: _field, child: widget.field()),
      ),
    ),
  );
}

class _Opener extends StatelessWidget {
  const _Opener(this.open);

  final void Function(BuildContext context) open;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => open(context),
    child: const SizedBox(width: 120, height: 40),
  );
}

const Key _field = Key('the field');

// An open list, and the mouse that opened it.
class _List {
  _List(this.tester, this.mouse, {required this.wide});

  static Future<_List> open(WidgetTester tester, Widget app) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox.expand());
    await tester.pumpWidget(RepaintBoundary(child: app));
    await tester.pump(const Duration(seconds: 1));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    // Its text, where it takes some; else near its foot, clear of a label.
    final box = find.byKey(_field);
    final text = find.descendant(of: box, matching: find.byType(EditableText));
    final field = tester.getRect(box);
    final at = text.evaluate().isNotEmpty
        ? tester.getRect(text).centerLeft + const Offset(4, 0)
        : Offset(
            field.left + math.min(60, field.width / 2),
            math.max(field.center.dy, field.bottom - 14),
          );
    await mouse.moveTo(at);
    await tester.pump();
    await mouse.down(at);
    await tester.pump(const Duration(milliseconds: 60));
    await mouse.up();
    await tester.pump(const Duration(milliseconds: 60));
    await mouse.moveTo(const Offset(2, 2));
    final list = _List(
      tester,
      mouse,
      wide: tester.widget<_Page>(find.byType(_Page)).wide,
    );
    await restOf(tester);
    return list;
  }

  final WidgetTester tester;
  final TestGesture mouse;

  // Whether its rows are as wide as the field.
  final bool wide;

  Future<void> over(int row) async {
    final at = _wordsAt(row).center;
    await mouse.moveTo(at - const Offset(0, 3));
    await tester.pump();
    await mouse.moveTo(at);
    await restOf(tester);
  }

  Future<void> press(LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await restOf(tester);
  }

  Future<void> buildAnew() async {
    tester.state<_PageState>(find.byType(_Page)).again();
    await restOf(tester);
  }

  Future<void> close() async {
    await mouse.removePointer();
    await tester.pumpWidget(const SizedBox.expand());
    await tester.pump(const Duration(seconds: 1));
  }

  // Where the first row's words begin, from the foot of the field's start.
  Offset get place =>
      _wordsAt(0).topLeft - tester.getRect(find.byKey(_field)).bottomLeft;

  // How far over its field the last row's words end, in a list above it.
  double get roomUnder => _fieldTop - _wordsAt(_words.length - 1).bottom;

  // The top of the field without its label: where its box is.
  double get _fieldTop => tester.getRect(find.byKey(_field)).top;

  // Where a row's words are: those in the list, not the field's own.
  Rect _wordsAt(int row) {
    final field = tester.renderObject(find.byKey(_field));
    bool inField(RenderObject? at) {
      for (var up = at; up != null; up = up.parent) {
        if (up == field) return true;
      }
      return false;
    }

    final words = [
      for (final element in find.text(_words[row]).evaluate())
        if (element.renderObject case final RenderBox box when !inField(box))
          box,
    ];
    expect(words, isNotEmpty, reason: 'No list with "${_words[row]}" is open.');
    final box = words.last;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  // What is drawn of each row.
  Future<List<_Row>> rows() async {
    final words = [for (var i = 0; i < 3; i++) _wordsAt(i)];
    // Less the line that may stand between two rows.
    final half =
        ((words[1].center.dy - words[0].center.dy) / 2).floorToDouble() - 2;
    final across = wide
        ? tester.getRect(find.byKey(_field)).inflate(8)
        : words[0].inflate(20);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final (width, bytes) = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      final width = image.width;
      image.dispose();
      return (width, data!);
    }))!;
    return [
      for (final Rect(:center) in words)
        _Row.cut(
          bytes,
          width,
          Rect.fromLTRB(
            math.max(0, across.left.roundToDouble()),
            center.dy.roundToDouble() - half,
            math.min(width.toDouble(), across.right.roundToDouble()),
            center.dy.roundToDouble() + half,
          ),
        ),
    ];
  }
}

// The pixels of one row.
class _Row {
  _Row(this.width, this.height, this.pixels);

  factory _Row.cut(ByteData from, int stride, Rect at) {
    final width = at.width.round(), height = at.height.round();
    final pixels = Uint32List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        pixels[y * width + x] = from.getUint32(
          ((at.top.round() + y) * stride + at.left.round() + x) * 4,
        );
      }
    }
    return _Row(width, height, pixels);
  }

  final int width, height;
  final Uint32List pixels;

  // How many pixels differ to the eye, and where. Rows of two heights are laid
  // middle on middle.
  ({int count, Rect at}) off(_Row other) {
    final high = math.min(height, other.height);
    final ours = (height - high) ~/ 2, theirs = (other.height - high) ~/ 2;
    var count = 0;
    Rect? at;
    for (var y = 0; y < high; y++) {
      for (var x = 0; x < width; x++) {
        final a = pixels[(y + ours) * width + x];
        final b = other.pixels[(y + theirs) * other.width + x];
        if (const [24, 16, 8].any(
          (shift) => ((a >> shift & 0xff) - (b >> shift & 0xff)).abs() > 12,
        )) {
          count++;
          final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
          at = at?.expandToInclude(pixel) ?? pixel;
        }
      }
    }
    return (count: count, at: at ?? Rect.zero);
  }
}
