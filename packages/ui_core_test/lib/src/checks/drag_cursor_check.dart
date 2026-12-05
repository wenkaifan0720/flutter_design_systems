part of '../checks.dart';

/// Whether each part a mouse drags says so, and holds what it says from the
/// first move of a drag to its drop, as ui_core's RawRangeSlider and
/// RawReorderableList do.
///
/// - **A slider's track and thumb**: over a live slider's track a pointer
///   shows the click cursor (a click there sets the value, as over
///   Material's `Slider`), over its thumb a grab cursor: `the slider
///   "Volume" shows no grab cursor over its thumb`, `... shows the grab
///   cursor over its track`.
/// - **One cursor for the whole drag**: a drag from the thumb or from the
///   track shows grabbing after every move and every frame until the drop,
///   whatever part of the slider the pointer crosses. A quick hand takes
///   the pointer past the thumb before a frame brings the thumb under it,
///   and a cursor that follows the parts under the pointer flickers:
///   `a drag from the thumb of the slider "Volume" shows click, grabbing
///   (it changes 6 times), not grabbing throughout`.
/// - **A drag handle grabs**: a part dragged as a whole (a reorderable
///   list's handle, a wheel, a knob, a `Draggable`) shows the grab cursor,
///   and grabbing for the whole drag; one with a cursor of its own (a
///   divider's resize, a colour area's crosshair) holds that one. Each
///   reorderable list (an item with the list's move actions) is read at its
///   first item: `the reorderable item "Milk" shows no grab cursor over it`.
/// - **Off**: a slider that is off shows nothing that promises a drag (the
///   arrow).
///
/// A drag moves along the part (a list's handle along the list, a divider
/// across its split) in quick steps that stay on the part, and reads the
/// cursor the mouse tracker shows after each move and after each frame,
/// from the frame after the drag starts.
///
/// The check moves a mouse of its own over the screen and drags each part,
/// so values change and lists reorder: show the screen afresh before
/// another check. It takes the tester's `sendEventToBinding` and `pump`:
///
/// ```dart
/// final report = await const DesignDragCursorCheck(label: 'Mine').check(
///   tester.element(find.byType(SettingsScreen)),
///   sendEventToBinding: tester.sendEventToBinding,
///   pump: tester.pump,
/// );
/// report.verify();
/// ```
///
/// It reads the mouse regions, the semantics and the layout, and no pixels.
@immutable
class DesignDragCursorCheck implements DesignCheck {
  /// A check whose messages name [label].
  const DesignDragCursorCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
  }) : label = label ?? look ?? '';

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) => check(
    _testedContext(tester, at),
    sendEventToBinding: tester.sendEventToBinding,
    pump: tester.pump,
  );

  /// Drags each part under [context] that is laid out, painted and on the
  /// screen.
  Future<DesignReport> check(
    BuildContext context, {
    required Future<void> Function(PointerEvent event) sendEventToBinding,
    required Future<void> Function([Duration? duration]) pump,
  }) async {
    final root = context.findRenderObject();
    if (root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    final view = View.of(context);
    final viewId = view.viewId;
    final screen = Offset.zero & (view.physicalSize / view.devicePixelRatio);
    final words =
        Localizations.of<WidgetsLocalizations>(context, WidgetsLocalizations) ??
        const DefaultWidgetsLocalizations();
    final mouse = _DragMouse(viewId, sendEventToBinding, pump);
    final found = <String>[];
    final done = <RenderObject>{};
    // The tracks read, by where they are: a slider's semantics and its
    // gesture detector over the same box are one track.
    final tracks = <Rect>{};
    await mouse.add(screen.topLeft);
    try {
      // Sliders: a track and its thumbs, or a part dragged as a whole.
      for (final (control, _) in _controlsWithin(root)) {
        if (!control.attached || !control.hasSize) continue;
        final s = _semanticsOf(control);
        if (!s.slider) continue;
        final rect = _global(control);
        if (!screen.contains(rect.center) || rect.shortestSide < 4) continue;
        final name = _partName(control);
        if (s.disabled) {
          final (cursor, region) = _cursorAt(rect.center, viewId);
          if (region != null &&
              _isWithin(region, control) &&
              _saysItActs(cursor, region, live: false)) {
            found.add(
              '$name is off but shows the ${_cursorName(cursor)} cursor, '
              'which promises a drag that never comes: an off part shows '
              'the arrow',
            );
          }
          continue;
        }
        // A divider (a resize cursor) or a colour area (a crosshair) is
        // dragged as a whole.
        final (shown, _) = _cursorAt(rect.center, viewId);
        final whole = shown != SystemMouseCursors.grab && _dragCursor(shown);
        final track = whole ? null : _trackOf(control);
        if (track == null) {
          if (done.add(control)) {
            await _whole(mouse, control, name, found, viewId, screen);
          }
          continue;
        }
        final at = _global(track);
        if (!done.add(track) || tracks.contains(at)) continue;
        tracks.add(at);
        await _slider(mouse, track, name, found, viewId);
      }
      // Reorderable lists: each list's first item on the screen.
      final lists = <RenderObject?>{};
      for (final item in _reorderItems(root, words)) {
        if (!item.attached) continue;
        final rect = _global(item);
        if (!screen.contains(rect.center)) continue;
        final list = _sliverOf(item);
        if (!lists.add(list)) continue;
        final grip = _regionsWithin(
          item,
          viewId,
        ).where((r) => _grabs(r.cursor)).firstOrNull;
        final name = 'the reorderable item ${_quoted(item)}';
        if (grip == null) {
          found.add(
            '$name shows no grab cursor over it: a drag handle shows grab, '
            'and grabbing for the whole drag',
          );
          continue;
        }
        done.add(grip.region);
        await _drag(
          mouse,
          name: 'a drag of $name',
          from: grip.at,
          axis: _axisOf(item, list),
          room: _viewportOf(item)?.intersect(screen) ?? rect,
          expect: SystemMouseCursors.grabbing,
          found: found,
        );
      }
      // Other parts dragged as a whole: by their cursor, or a Draggable's.
      for (final part in _dragRegions(root, viewId)) {
        if (!part.region.attached) continue;
        if (done.any((d) => _isWithin(part.region, d))) continue;
        if (!screen.contains(part.at)) continue;
        final list = _sliverOf(part.region);
        if (list != null && !lists.add(list)) continue;
        done.add(part.region);
        await _whole(
          mouse,
          part.region,
          _nameNear(part.region),
          found,
          viewId,
          screen,
        );
      }
      for (final listener in _draggables(root)) {
        if (!listener.attached) continue;
        if (done.any((d) => _isWithin(listener, d))) continue;
        if (!screen.contains(_global(listener).center)) continue;
        done.add(listener);
        await _whole(
          mouse,
          listener,
          _nameNear(listener),
          found,
          viewId,
          screen,
        );
      }
    } finally {
      await mouse.remove();
    }
    return DesignReport(label, found);
  }

  // A slider whose [track] (the slider's own box, or the gesture box round
  // its thumb) runs along an axis: the track shows the click cursor, a
  // thumb grabs, and a drag from either shows grabbing throughout.
  static Future<void> _slider(
    _DragMouse mouse,
    RenderBox track,
    String name,
    List<String> found,
    int viewId,
  ) async {
    final rect = _global(track);
    // The drags stay where the track takes hits: a strip drawn past the box
    // round it (a bleed) takes none out there, as no widget does.
    final room = _hittable(track);
    final axis = rect.width >= rect.height ? Axis.horizontal : Axis.vertical;
    double along(Rect r) => axis == Axis.horizontal ? r.width : r.height;
    final regions = _regionsWithin(track, viewId);
    final thumbs = [
      for (final r in regions)
        if (_grabs(r.cursor) && along(_global(r.region)) < along(rect) * .6) r,
    ];
    // The track's spots: along its middle line, off every thumb and every
    // other slider in it (a range's second thumb).
    final avoid = [
      for (final t in thumbs) _global(t.region).inflate(2),
      for (final (c, _) in _controlsWithin(track))
        if (!identical(c, track) && _semanticsOf(c).slider)
          _global(c).inflate(2),
    ];
    final spots = [
      for (var i = 1; i < 10; i++)
        axis == Axis.horizontal
            ? Offset(rect.left + rect.width * i / 10, rect.center.dy)
            : Offset(rect.center.dx, rect.top + rect.height * i / 10),
    ].where((p) => !avoid.any((a) => a.contains(p))).toList();
    final shown = <String>{};
    Offset? trackSpot;
    for (final p in spots) {
      final (cursor, region) = _cursorAt(p, viewId);
      final clicks =
          region != null &&
          (_isWithin(region, track) || _isWithin(track, region)) &&
          (cursor == SystemMouseCursors.click ||
              cursor == WidgetStateMouseCursor.adaptiveClickable ||
              cursor == WidgetStateMouseCursor.clickable);
      if (clicks) {
        trackSpot ??= p;
      } else {
        shown.add(_cursorName(cursor));
      }
    }
    if (shown.isNotEmpty) {
      found.add(
        '$name shows the ${shown.join(' or ')} cursor over its track: a '
        "slider's track shows the click cursor (a click there sets the "
        "value), as over Material's Slider, and its thumb grabs",
      );
    }
    if (thumbs.isEmpty) {
      found.add(
        '$name shows no grab cursor over its thumb: a thumb grabs, and a '
        'drag shows grabbing throughout, as RawRangeSlider',
      );
    } else {
      await _drag(
        mouse,
        name: 'a drag from the thumb of $name',
        from: thumbs.first.at,
        axis: axis,
        room: room,
        expect: SystemMouseCursors.grabbing,
        found: found,
      );
    }
    final from = trackSpot ?? spots.firstOrNull;
    if (from != null) {
      await _drag(
        mouse,
        name: 'a drag from the track of $name',
        from: from,
        axis: axis,
        room: room,
        expect: SystemMouseCursors.grabbing,
        found: found,
      );
    }
  }

  // A part dragged as a whole (a wheel, a knob, a colour area, a divider,
  // a handle): it shows a drag's cursor, and holds it (grab: grabbing) for
  // the whole drag.
  static Future<void> _whole(
    _DragMouse mouse,
    RenderBox box,
    String name,
    List<String> found,
    int viewId,
    Rect screen,
  ) async {
    var at = _global(box).center;
    var (cursor, region) = _cursorAt(at, viewId);
    if (!_dragCursor(cursor)) {
      // A part whose drag cursor is on part of it (a grip in a knob).
      final own = _regionsWithin(
        box,
        viewId,
      ).where((r) => _dragCursor(r.cursor)).firstOrNull;
      if (own != null) {
        at = own.at;
        cursor = own.cursor;
        region = own.region;
      }
    }
    final ours =
        region != null && (_isWithin(region, box) || _isWithin(box, region));
    if (!_dragCursor(cursor) || !ours) {
      found.add(
        '$name shows the ${_cursorName(cursor)} cursor: a part dragged with '
        'a mouse shows the grab cursor (or its own: resize, crosshair), and '
        'grabbing for the whole drag',
      );
      return;
    }
    final axis = _axisOf(box, _sliverOf(box), cursor: cursor);
    await _drag(
      mouse,
      name: 'a drag of $name',
      from: at,
      axis: axis,
      room: _roomOf(box, axis, screen),
      expect: _grabs(cursor) ? SystemMouseCursors.grabbing : cursor,
      found: found,
    );
  }

  // Drags from [from] along [axis] toward the farther end of [room], in
  // quick steps that stay in it, and records a problem unless every read
  // from the frame after the drag starts is [expect].
  static Future<void> _drag(
    _DragMouse mouse, {
    required String name,
    required Offset from,
    required Axis axis,
    required Rect room,
    required MouseCursor expect,
    required List<String> found,
  }) async {
    final unit = axis == Axis.horizontal
        ? const Offset(1, 0)
        : const Offset(0, 1);
    final start = axis == Axis.horizontal ? room.left : room.top;
    final end = axis == Axis.horizontal ? room.right : room.bottom;
    final at = axis == Axis.horizontal ? from.dx : from.dy;
    final forward = end - at >= at - start;
    final reach = (forward ? end - at : at - start) - 6;
    if (reach < 16) return;
    final step = math.min(30.0, (reach - 4) / 6);
    final way = forward ? 1.0 : -1.0;
    await mouse.moveTo(from);
    await mouse.press();
    await mouse.moveBy(unit * 4 * way);
    await mouse.frame();
    final read = <MouseCursor>[];
    for (var i = 0; i < 6; i++) {
      await mouse.moveBy(unit * step * way);
      read.add(mouse.cursor);
      await mouse.frame();
      read.add(mouse.cursor);
    }
    await mouse.release();
    if (read.every((c) => c == expect)) return;
    var changes = 0;
    for (var i = 1; i < read.length; i++) {
      if (read[i] != read[i - 1]) changes++;
    }
    final shown = {for (final c in read) _cursorName(c)}.join(', ');
    final flicker = changes > 0 ? ' (it changes $changes times)' : '';
    found.add(
      '$name shows $shown$flicker, not ${_cursorName(expect)} throughout: a '
      'drag holds one cursor from its first move to its drop, whatever the '
      'pointer crosses',
    );
  }
}

// A mouse of the check's own, sent through the tester.
class _DragMouse {
  _DragMouse(this.viewId, this.send, this.pump);

  static const int device = 0x4C11;
  static int _next = 0x4C110000;

  final int viewId;
  final Future<void> Function(PointerEvent event) send;
  final Future<void> Function([Duration? duration]) pump;
  Offset at = Offset.zero;
  Duration time = Duration.zero;
  int? pointer;

  // The cursor the mouse tracker shows: the first under the pointer that
  // does not defer, hit tested afresh after a move and after a frame.
  MouseCursor get cursor => _cursorAt(at, viewId).$1;

  Duration _tick() => time += const Duration(milliseconds: 16);

  Future<void> add(Offset to) async {
    at = to;
    await send(
      PointerAddedEvent(
        viewId: viewId,
        timeStamp: _tick(),
        kind: PointerDeviceKind.mouse,
        device: device,
        position: to,
      ),
    );
    await pump();
  }

  Future<void> moveTo(Offset to) async {
    await moveBy(to - at);
    await pump();
  }

  Future<void> moveBy(Offset by) async {
    at += by;
    final p = pointer;
    await send(
      p == null
          ? PointerHoverEvent(
              viewId: viewId,
              timeStamp: _tick(),
              kind: PointerDeviceKind.mouse,
              device: device,
              position: at,
              delta: by,
            )
          : PointerMoveEvent(
              viewId: viewId,
              timeStamp: _tick(),
              pointer: p,
              kind: PointerDeviceKind.mouse,
              device: device,
              position: at,
              delta: by,
            ),
    );
  }

  Future<void> frame() => pump(const Duration(milliseconds: 16));

  Future<void> press() async {
    final p = pointer = _next++;
    await send(
      PointerDownEvent(
        viewId: viewId,
        timeStamp: _tick(),
        pointer: p,
        kind: PointerDeviceKind.mouse,
        device: device,
        position: at,
      ),
    );
    await pump();
  }

  Future<void> release() async {
    final p = pointer;
    if (p == null) return;
    pointer = null;
    await send(
      PointerUpEvent(
        viewId: viewId,
        timeStamp: _tick(),
        pointer: p,
        kind: PointerDeviceKind.mouse,
        device: device,
        position: at,
      ),
    );
    // The drop settles: a lifted item flies home, a wheel snaps.
    for (var i = 0; i < 8; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> remove() async {
    await release();
    await send(
      PointerRemovedEvent(
        viewId: viewId,
        timeStamp: _tick(),
        kind: PointerDeviceKind.mouse,
        device: device,
        position: at,
      ),
    );
    await pump();
  }
}

// A cursor that says "drag me": grab, or a part's own (resize, crosshair,
// move).
bool _dragCursor(MouseCursor c) =>
    _grabs(c) ||
    c == SystemMouseCursors.precise ||
    c == SystemMouseCursors.move ||
    c == SystemMouseCursors.allScroll ||
    (c is SystemMouseCursor && c.kind.startsWith('resize'));

bool _grabs(MouseCursor c) => c == SystemMouseCursors.grab;

typedef _Region = ({RenderMouseRegion region, Offset at, MouseCursor cursor});

// The mouse regions under [box] whose cursor shows at their middle, each
// with that spot and cursor.
List<_Region> _regionsWithin(RenderBox box, int viewId) {
  final out = <_Region>[];
  void visit(RenderObject n) {
    if (n is RenderMouseRegion && n.hasSize && n.size.shortestSide >= 4) {
      final at = _global(n).center;
      final (cursor, region) = _cursorAt(at, viewId);
      if (identical(region, n)) out.add((region: n, at: at, cursor: cursor));
    }
    _visitShown(n, visit);
  }

  visit(box);
  return out;
}

// The mouse regions under [root] that show a drag's cursor at their middle.
List<_Region> _dragRegions(RenderBox root, int viewId) => [
  for (final r in _regionsWithin(root, viewId))
    if (_dragCursor(r.cursor)) r,
];

// The listeners of the Draggables under [root] (read from the widgets, in
// a debug build).
List<RenderBox> _draggables(RenderObject root) {
  final out = <RenderBox>[];
  void visit(RenderObject n) {
    if (n is RenderPointerListener && n.hasSize) {
      final creator = n.debugCreator;
      if (creator is DebugCreator) {
        var depth = 0;
        var found = false;
        creator.element.visitAncestorElements((e) {
          if (e.widget is Draggable) found = true;
          return !found && ++depth < 4;
        });
        if (found) out.add(n);
      }
    }
    _visitShown(n, visit);
  }

  visit(root);
  return out;
}

// The items under [root] with a reorderable list's move actions.
List<RenderBox> _reorderItems(RenderObject root, WidgetsLocalizations words) {
  final moves = {
    words.reorderItemUp,
    words.reorderItemDown,
    words.reorderItemToStart,
    words.reorderItemToEnd,
  };
  final out = <RenderBox>[];
  void visit(RenderObject n) {
    if (n is RenderSemanticsAnnotations && n.hasSize) {
      final actions = n.properties.customSemanticsActions?.keys ?? const [];
      if (actions.any((a) => moves.contains(a.label))) {
        out.add(n);
        return;
      }
    }
    _visitShown(n, visit);
  }

  visit(root);
  return out;
}

// The box a slider's thumb [control] runs along: the control itself when
// it is long, else the nearest gesture box round it that is; null for a
// part dragged as a whole (a knob, a wheel, a colour area, a divider).
RenderBox? _trackOf(RenderBox control) {
  bool long(Rect r) => r.longestSide >= 2 * r.shortestSide;
  var wheel = false;
  void visit(RenderObject c) {
    if (wheel) return;
    if (c is RenderListWheelViewport) {
      wheel = true;
      return;
    }
    c.visitChildren(visit);
  }

  visit(control);
  if (wheel) return null;
  final own = _global(control);
  // A gesture box round it that runs well past it (a bar handle's track),
  // else the control itself when it is long (a slider that is all handle).
  var depth = 0;
  for (RenderObject? up = control.parent; up != null; up = up.parent) {
    if (++depth > 16) break;
    if (up is! RenderBox || !up.hasSize) continue;
    final r = _global(up);
    // A track is thin across: past a box much thicker than the thumb is the
    // screen round it, however long the track runs.
    if (r.shortestSide > 4 * own.shortestSide + 100) break;
    if (up is RenderPointerListener &&
        _isGestureOf(up) &&
        long(r) &&
        r.longestSide >= 2 * own.longestSide) {
      return up;
    }
  }
  return long(own) ? control : null;
}

// The sliver [box] sits in (a list), or null.
RenderSliver? _sliverOf(RenderObject box) {
  for (RenderObject? up = box.parent; up != null; up = up.parent) {
    if (up is RenderSliver) return up;
  }
  return null;
}

// The way [box] is dragged: its resize cursor's, its list's, the scroll
// view's in it (a wheel's), else along its longer side (a knob: up and
// down).
Axis _axisOf(RenderBox box, RenderSliver? list, {MouseCursor? cursor}) {
  if (cursor is SystemMouseCursor) {
    switch (cursor.kind) {
      case 'resizeColumn' || 'resizeLeftRight' || 'resizeLeft' || 'resizeRight':
        return Axis.horizontal;
      case 'resizeRow' || 'resizeUpDown' || 'resizeUp' || 'resizeDown':
        return Axis.vertical;
    }
  }
  if (list != null) return list.constraints.axis;
  // A wheel or a list inside it turns along its scroll axis.
  Axis? scrolls;
  void visit(RenderObject n) {
    if (scrolls != null) return;
    if (n is RenderListWheelViewport) {
      scrolls = Axis.vertical;
    } else if (n is RenderViewportBase) {
      scrolls = n.axis;
    }
    n.visitChildren(visit);
  }

  visit(box);
  if (scrolls case final axis?) return axis;
  final r = _global(box);
  return r.width >= 2 * r.height ? Axis.horizontal : Axis.vertical;
}

// The room a whole part's drag stays in: a narrow part's (a divider's)
// split, the nearest box round it at least three times as long along
// [axis]; else the part.
Rect _roomOf(RenderBox box, Axis axis, Rect screen) {
  final own = _global(box);
  double along(Rect r) => axis == Axis.horizontal ? r.width : r.height;
  if (along(own) >= 48) return own;
  for (RenderObject? up = box.parent; up != null; up = up.parent) {
    if (up is! RenderBox || !up.hasSize) continue;
    final r = _global(up);
    if (along(r) >= 3 * along(own) && along(r) >= 96) {
      return r.intersect(screen);
    }
  }
  return own;
}

// A part's name: its control's, or its own words.
String _nameNear(RenderBox box) {
  for (RenderObject? up = box; up != null; up = up.parent) {
    if (up is RenderBox && _isControl(up)) return _partName(up);
  }
  return _nameOf(box).replaceFirst('a control', 'a drag handle');
}

// An item's words, quoted, for a message: its first words of two letters
// or more (a grip's glyph is no name).
String _quoted(RenderBox item) {
  String? words;
  void visit(RenderObject n) {
    if (words != null) return;
    if (n is RenderParagraph) {
      final t = n.text.toPlainText(includeSemanticsLabels: false).trim();
      if (RegExp(r'\p{L}{2}', unicode: true).hasMatch(t)) words = t;
    }
    _visitShown(n, visit);
  }

  visit(item);
  final w = words;
  if (w == null) return 'with no words';
  return '"${w.length > 24 ? '${w.substring(0, 23)}…' : w}"';
}

// Where [box] takes hits: its box within every box round it (a parent
// hit-tests a child only inside its own bounds).
Rect _hittable(RenderBox box) {
  var r = _global(box);
  for (RenderObject? up = box.parent; up != null; up = up.parent) {
    if (up is RenderBox && up.hasSize) r = r.intersect(_global(up));
  }
  return r;
}

// The box of the scroll view [box] is in (a list's), or null.
Rect? _viewportOf(RenderObject box) {
  for (RenderObject? up = box.parent; up != null; up = up.parent) {
    if (up is RenderAbstractViewport && up is RenderBox) {
      return _global(up as RenderBox);
    }
  }
  return null;
}
