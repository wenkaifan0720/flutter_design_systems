// Nested corners run concentric under an app's outline: an app's radius,
// given through the theme, is the frame's, and every fill the part draws at
// a corner of it (a chosen plate in a strip, an item in a bar, a row in a
// menu or a list, the halves of a split button, the bands at a track's ends, the
// buttons in a composer) takes the frame's radius less its inset, never below
// square. Only a shape set on the nested part's own style wins. A part
// drawn on a container of its own takes the outline on that container. Each
// test failed on the drawing before the shared helper
// (FrostedStyleLayers.within, FrostedNested) gave fills the frame's outline.
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, Material, MaterialType;

const _part = ValueKey('part');

// Smaller than half of every part's height, so a fill that kept the look's
// own round would show.
const double _r = 8;

final _outline = FrostedStyle.from(
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(_r)),
  ),
);

void _none() {}

void _ignore(Object? _) {}

FrostedThemeData _theme(
  FrostedComponentThemes Function(FrostedComponentThemes c, FrostedStyle s) set,
) {
  final base = FrostedThemeData.opal(Brightness.light);
  return base.copyWith(components: set(base.components, _outline));
}

Future<void> _show(
  WidgetTester tester,
  Widget part,
  FrostedThemeData theme, {
  TextDirection direction = TextDirection.ltr,
  Size view = const Size(800, 900),
}) async {
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, app) => FrostedHost(
        theme: theme,
        brightness: Brightness.light,
        child: Directionality(textDirection: direction, child: app!),
      ),
      home: Material(
        type: MaterialType.transparency,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: KeyedSubtree(key: _part, child: part),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Each corner's radius of [s] on a box of [size] (top left, top right,
// bottom left, bottom right), held to half its shorter side as it is drawn.
List<double>? _radii(ShapeBorder s, Size size) {
  final m = math.min(size.width, size.height) / 2;
  if (s is StadiumBorder || s is CircleBorder) return [m, m, m, m];
  final BorderRadiusGeometry? r = switch (s) {
    RoundedRectangleBorder(:final borderRadius) ||
    RoundedSuperellipseBorder(:final borderRadius) ||
    BeveledRectangleBorder(:final borderRadius) => borderRadius,
    _ => null,
  };
  if (r == null) return null;
  final b = r.resolve(TextDirection.ltr);
  return [
    for (final c in [b.topLeft, b.topRight, b.bottomLeft, b.bottomRight])
      math.min(c.x, m),
  ];
}

class _Box {
  _Box(this.e, this.rect, this.radii, {required this.plate});
  final Element e;
  final Rect rect;
  final List<double> radii;
  final bool plate;
}

// A face or a decorated box drawn under the part, read as it is drawn (a face
// whose build the part's style took, through the styled face under it).
_Box? _box(Element e) {
  final w = e.widget;
  ShapeBorder? shape;
  var plate = false;
  if (w is FrostedGlass) {
    var taken = false;
    e.visitChildren((c) => taken = taken || c.widget is FrostedPartSurface);
    if (taken) return null;
    shape = w.shape ?? RoundedRectangleBorder(borderRadius: w.radius);
  } else if (w is DecoratedBox) {
    final d = w.decoration;
    shape = switch (d) {
      ShapeDecoration(:final shape) => shape,
      BoxDecoration(:final borderRadius?) => RoundedRectangleBorder(
        borderRadius: borderRadius,
      ),
      _ => null,
    };
    // A part's own plate (FrostedStyled's) is a frame, never a fill.
    e.visitAncestorElements((a) {
      plate = a.widget is FrostedStyled;
      return false;
    });
  }
  if (shape == null) return null;
  final r = e.renderObject;
  if (r is! RenderBox || !r.hasSize) return null;
  final rect = r.localToGlobal(Offset.zero) & r.size;
  if (rect.shortestSide < 4) return null;
  final radii = _radii(shape, rect.size);
  return radii == null ? null : _Box(e, rect, radii, plate: plate);
}

bool _same(Rect a, Rect b) =>
    (a.left - b.left).abs() < .5 &&
    (a.top - b.top).abs() < .5 &&
    (a.right - b.right).abs() < .5 &&
    (a.bottom - b.bottom).abs() < .5;

bool _holds(Rect o, Rect i) =>
    i.left >= o.left - .5 &&
    i.top >= o.top - .5 &&
    i.right <= o.right + .5 &&
    i.bottom <= o.bottom + .5;

/// Every fill drawn within 8 of a corner of its frame (the smallest face or
/// plate of the part that holds it) whose corner is not the frame's less the
/// inset, never below square, and how many corners were read.
(List<String>, int) _unconcentric() {
  final boxes = <_Box>[];
  void walk(Element e) {
    final b = _box(e);
    if (b != null) boxes.add(b);
    e.visitChildren(walk);
  }

  find.byKey(_part).evaluate().single.visitChildren(walk);
  final wrong = <String>[];
  var read = 0;
  const corners = ['top left', 'top right', 'bottom left', 'bottom right'];
  for (final fill in boxes.where((b) => !b.plate)) {
    _Box? frame;
    for (final b in boxes) {
      if (identical(b, fill) || _same(b.rect, fill.rect)) continue;
      if (!_holds(b.rect, fill.rect)) continue;
      var under = false;
      b.e.visitAncestorElements((a) => !(under = identical(a, fill.e)));
      if (under) continue;
      final area = b.rect.width * b.rect.height;
      if (frame == null || area < frame.rect.width * frame.rect.height) {
        frame = b;
      }
    }
    if (frame == null) continue;
    for (var k = 0; k < 4; k++) {
      final left = k.isEven, top = k < 2;
      final dx = left
          ? fill.rect.left - frame.rect.left
          : frame.rect.right - fill.rect.right;
      final dy = top
          ? fill.rect.top - frame.rect.top
          : frame.rect.bottom - fill.rect.bottom;
      if (math.max(dx, dy) > 8) continue;
      read++;
      final m = fill.rect.shortestSide / 2;
      double less(double by) => math.min(m, math.max(0, frame!.radii[k] - by));
      final ri = fill.radii[k];
      if (ri < less(math.max(dx, dy)) - 1 || ri > less(math.min(dx, dy)) + 1) {
        wrong.add(
          '${fill.e.widget.runtimeType} at ${fill.rect}: ${corners[k]} '
          '${ri.toStringAsFixed(1)}, the frame ${frame.radii[k]} less '
          '${math.min(dx, dy).toStringAsFixed(1)} wants '
          '${less(math.min(dx, dy)).toStringAsFixed(1)}',
        );
      }
    }
  }
  return (wrong, read);
}

void _expectConcentric() {
  final (wrong, read) = _unconcentric();
  expect(read, greaterThan(0), reason: 'no fill stands at a frame corner');
  expect(wrong, isEmpty, reason: wrong.join('\n'));
}

// The face of the part that takes its style.
List<FrostedGlass> _faces() => find
    .descendant(of: find.byKey(_part), matching: find.byType(FrostedGlass))
    .evaluate()
    .map((e) => e.widget as FrostedGlass)
    .toList();

bool _isOutline(OutlinedBorder? s) =>
    s is RoundedRectangleBorder &&
    s.borderRadius.resolve(TextDirection.ltr).topLeft.x == _r;

void main() {
  testWidgets('a toggle group\'s plates run inside its strip', (t) async {
    await _show(
      t,
      const FrostedToggleGroup<String>(
        semanticLabel: 'Text style',
        multiSelectionEnabled: true,
        segments: [
          FrostedButtonSegment('b', Text('Bold')),
          FrostedButtonSegment('i', Text('Italic')),
        ],
        selected: {'b'},
        onSelectionChanged: _ignore,
      ),
      _theme((c, s) => c.copyWith(toggleGroup: s)),
    );
    _expectConcentric();
  });

  testWidgets('a segmented button\'s strip takes the outline, its segments '
      'and chosen plate run inside it', (t) async {
    await _show(
      t,
      const FrostedSegmentedButton<String>(
        segments: [
          FrostedButtonSegment('1m', Text('1M')),
          FrostedButtonSegment('3m', Text('3M')),
          FrostedButtonSegment('1y', Text('1Y')),
        ],
        value: '3m',
        onChanged: _ignore,
        label: 'Range',
      ),
      _theme((c, s) => c.copyWith(segmentedButton: s)),
    );
    // The strip, the widest face, takes the outline itself.
    final strip = find
        .descendant(of: find.byKey(_part), matching: find.byType(FrostedGlass))
        .evaluate()
        .map(_box)
        .whereType<_Box>()
        .reduce((a, b) => a.rect.width >= b.rect.width ? a : b);
    expect(strip.radii, everyElement(moreOrLessEquals(_r, epsilon: .5)));
    _expectConcentric();
  });

  testWidgets('a menu bar\'s items run inside the bar', (t) async {
    await _show(
      t,
      const FrostedMenuBar(
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [RawMenuEntry(label: 'New', onPressed: _none)],
          ),
          RawMenuEntry(
            label: 'Edit',
            children: [RawMenuEntry(label: 'Undo', onPressed: _none)],
          ),
        ],
      ),
      _theme((c, s) => c.copyWith(menuBar: s)),
    );
    // An item's plate shows under the pointer: hover the first.
    final gesture = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(t.getCenter(find.text('File')));
    await t.pumpAndSettle();
    _expectConcentric();
  });

  testWidgets('a button group\'s chosen item runs inside the group', (t) async {
    await _show(
      t,
      const FrostedButtonGroup(
        items: [
          FrostedButtonGroupItem(
            label: Text('Day'),
            selected: true,
            onPressed: _none,
          ),
          FrostedButtonGroupItem(label: Text('Week'), onPressed: _none),
        ],
      ),
      _theme((c, s) => c.copyWith(buttonGroup: s)),
    );
    _expectConcentric();
  });

  for (final direction in TextDirection.values) {
    testWidgets('a split button\'s halves take the outline at their outer '
        'ends, ${direction.name}', (t) async {
      await _show(
        t,
        const FrostedSplitButton(
          label: Text('Save'),
          onPressed: _none,
          actions: [
            FrostedSplitAction(label: Text('Save as'), onPressed: _none),
          ],
        ),
        _theme((c, s) => c.copyWith(splitButton: s)),
        direction: direction,
      );
      _expectConcentric();
    });
  }

  testWidgets('a menu\'s rows run inside it', (t) async {
    await _show(
      t,
      const FrostedMenu<int>(
        items: [
          FrostedMenuItem(1, Text('Rename')),
          FrostedMenuItem(2, Text('Duplicate'), checked: true),
          FrostedMenuItem(3, Text('Delete')),
        ],
        onSelected: _ignore,
      ),
      _theme((c, s) => c.copyWith(menu: s)),
    );
    _expectConcentric();
  });

  testWidgets('a command palette takes the outline on its panel, its rows '
      'inside it', (t) async {
    await _show(
      t,
      const FrostedCommand(
        commands: [
          RawCommand(label: 'Open', onPressed: _none),
          RawCommand(label: 'Share', onPressed: _none),
        ],
        maxHeight: 200,
      ),
      _theme((c, s) => c.copyWith(command: s)),
    );
    expect(_faces().where((f) => _isOutline(f.shape)), isNotEmpty);
    // The first row is lit (the palette's choice): it stands near no corner
    // under the field, so read the last, lit by the arrows.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    _expectConcentric();
  });

  testWidgets("a list section's tile takes the outline, its chosen row's "
      'plate runs concentric inside it', (tester) async {
    await _show(
      tester,
      const SizedBox(
        width: 360,
        child: FrostedListSection(
          rows: [
            FrostedListTile(
              title: Text('Doors'),
              selected: true,
              onPressed: _none,
            ),
            FrostedListTile(title: Text('Seats'), onPressed: _none),
          ],
        ),
      ),
      _theme((c, s) => c.copyWith(listSection: s)),
    );
    // The tile, the widest face, takes the outline itself.
    final tile = find
        .descendant(of: find.byKey(_part), matching: find.byType(FrostedGlass))
        .evaluate()
        .map(_box)
        .whereType<_Box>()
        .reduce((a, b) => a.rect.width >= b.rect.width ? a : b);
    expect(tile.radii, everyElement(moreOrLessEquals(_r, epsilon: .5)));
    _expectConcentric();
  });

  testWidgets('a progress bar\'s fill runs with its track', (t) async {
    await _show(
      t,
      const SizedBox(
        width: 300,
        child: FrostedLinearProgressIndicator(
          value: .6,
          minHeight: 24,
          label: 'Uploading',
        ),
      ),
      _theme((c, s) => c.copyWith(progress: s)),
    );
    _expectConcentric();
  });

  testWidgets('a track and its end bands take the outline', (t) async {
    await _show(
      t,
      const SizedBox(
        width: 300,
        child: FrostedTrack(
          bands: [
            FrostedBand(20860, name: 'Saved'),
            FrostedBand(5460, variant: FrostedBandVariant.left, name: 'to go'),
          ],
        ),
      ),
      _theme((c, s) => c.copyWith(meter: s)),
    );
    _expectConcentric();
  });

  testWidgets('a composer\'s buttons run inside it; an icon button\'s own '
      'shape wins', (t) async {
    Widget composer() => const SizedBox(
      width: 360,
      child: FrostedComposer(
        hintText: 'Message',
        onSend: _ignore,
        onAttach: _none,
      ),
    );
    await _show(t, composer(), _theme((c, s) => c.copyWith(composer: s)));
    _expectConcentric();
    await _show(
      t,
      composer(),
      _theme(
        (c, s) => c.copyWith(
          composer: s,
          iconButton: FrostedStyle.from(shape: const CircleBorder()),
        ),
      ),
    );
    expect(_faces().where((f) => f.shape is CircleBorder), isNotEmpty);
  });

  testWidgets('a file upload takes the outline on its well', (t) async {
    await _show(
      t,
      const SizedBox(
        width: 360,
        child: FrostedFileUpload(labelText: 'Attachments', onPressed: _none),
      ),
      _theme((c, s) => c.copyWith(fileUpload: s)),
    );
    expect(_faces().where((f) => _isOutline(f.shape)), isNotEmpty);
  });

  testWidgets('a form section takes the outline on its tile', (t) async {
    await _show(
      t,
      const SizedBox(
        width: 360,
        child: FrostedFormSection(
          title: Text('New goal'),
          children: [Text('Name')],
        ),
      ),
      _theme((c, s) => c.copyWith(form: s)),
    );
    expect(_faces().where((f) => _isOutline(f.shape)), isNotEmpty);
  });

  testWidgets('a page is cut to the outline, its bars with it', (t) async {
    await _show(
      t,
      const SizedBox(
        width: 390,
        height: 600,
        child: FrostedScaffold(
          topBar: FrostedAppBar(title: Text('Spending')),
          body: Text('Body'),
        ),
      ),
      _theme((c, s) => c.copyWith(scaffold: s)),
    );
    final clips = find
        .descendant(of: find.byKey(_part), matching: find.byType(ClipPath))
        .evaluate()
        .map((e) => (e.widget as ClipPath).clipper)
        .whereType<ShapeBorderClipper>()
        .where((c) => _isOutline(c.shape as OutlinedBorder?));
    expect(clips, isNotEmpty);
  });

  testWidgets('nothing given, nothing moves: a toggle group keeps its pills', (
    t,
  ) async {
    await _show(
      t,
      const FrostedToggleGroup<String>(
        semanticLabel: 'Text style',
        segments: [
          FrostedButtonSegment('b', Text('Bold')),
          FrostedButtonSegment('i', Text('Italic')),
        ],
        selected: {'b'},
        onSelectionChanged: _ignore,
      ),
      FrostedThemeData.opal(Brightness.light),
    );
    expect(_faces().every((f) => f.shape == null), isTrue);
  });
}
