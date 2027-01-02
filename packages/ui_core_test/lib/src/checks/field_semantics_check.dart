part of '../checks.dart';

/// Finds fields with a control that a screen reader can't reach, or with a
/// label that it reads twice.
///
/// It checks fields built with a [RawInputDecorator], and each [RawDateField],
/// [RawTimeField], [RawDateTimeField] and [RawTimeRangeField]. A screen reader can't reach two
/// controls that share one semantics node, such as the day and the calendar
/// button of a date, or a stepper's button under a node that takes its taps.
///
/// ```dart
/// const DesignFieldSemanticsCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
@immutable
class DesignFieldSemanticsCheck implements DesignCheck {
  /// Creates the check.
  const DesignFieldSemanticsCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
  }) : label = label ?? look ?? '';

  /// The name of what is checked, for the messages.
  final String label;

  /// The old name of [label].
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// Checks the fields under [context]. Throws a [StateError] if semantics are
  /// off.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null || !root.attached) {
      return DesignReport(label, const []);
    }
    final semantics = root.owner?.semanticsOwner?.rootSemanticsNode;
    if (semantics == null || !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignFieldSemanticsCheck reads the semantics tree: turn semantics '
        'on (a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final view = View.of(context);
    final fields = <(String?, RenderBox)>[];
    void find(Element e, {bool inField = false}) {
      final (isField, name) = switch (e.widget) {
        RawInputDecorator(:final labelText) => (true, labelText),
        // One in a field is checked with that.
        RawDateTimeField(:final semanticLabel) ||
        RawTimeRangeField(:final semanticLabel) ||
        RawDateField(:final semanticLabel) ||
        RawTimeField(:final semanticLabel) => (!inField, semanticLabel),
        _ => (false, null),
      };
      if (isField) {
        final box = e.renderObject;
        if (box is RenderBox && box.attached && box.hasSize && _isShown(box)) {
          fields.add((name, box));
        }
      }
      e.visitChildren((c) => find(c, inField: inField || isField));
    }

    find(context as Element);
    final placed = _placedNodes(semantics, view.devicePixelRatio);
    return DesignReport(label, [
      for (final (name, box) in fields)
        ..._FieldSemanticsReader(
          name,
          box,
          semantics,
          placed,
          view.devicePixelRatio,
          view.viewId,
        ).read(),
    ]);
  }
}

// Reads one field.
class _FieldSemanticsReader {
  _FieldSemanticsReader(
    this.label,
    this.box,
    this.root,
    this.placed,
    this.ratio,
    this.viewId,
  );

  final String? label;
  final RenderBox box;
  final SemanticsNode root;
  final List<(SemanticsNode, Rect)> placed;
  final double ratio;
  final int viewId;

  // The controls that take a tap through the semantics tree, each holding
  // no other.
  final List<RenderBox> _taps = [];

  // Each stepper's buttons that take a pointer's press and no tap through
  // the semantics tree of their own.
  final List<(RenderBox, RenderBox)> _presses = [];

  late final String _name = switch (label) {
    final label? when label.trim().isNotEmpty => 'a field "${label.trim()}"',
    _ => 'a field (${_nameOf(box)})',
  };

  List<String> read() {
    _walk(box, excluded: false);
    final found = <String>[];
    final byNode = <SemanticsNode, List<RenderBox>>{};
    for (final control in _taps) {
      final node = _takerAt(root, _global(control).center * ratio);
      if (node != null) (byNode[node] ??= []).add(control);
    }
    for (final controls in byNode.values) {
      if (controls.length < 2) continue;
      final names = [for (final c in controls) _say(c)];
      final listed = names.length == 2
          ? '${names[0]} and ${names[1]}'
          : '${names.sublist(0, names.length - 1).join(', ')} and '
                '${names.last}';
      found.add(
        '$_name: $listed are one node, so a tap through the semantics tree '
        'reaches one of them',
      );
    }
    for (final (stepper, button) in _presses) {
      final at = _global(button).center;
      final hit = HitTestResult();
      RendererBinding.instance.hitTestInView(hit, at, viewId);
      if (!hit.path.any((e) => e.target == button)) continue;
      final node = _takerAt(root, at * ratio);
      if (node == null) continue;
      final side = at.dx < _global(stepper).center.dx ? 'left' : 'right';
      final label = node.getSemanticsData().label.split('\n').first.trim();
      found.add(
        '$_name: a tap through the semantics tree on its stepper\'s button '
        'on the $side lands on ${label.isEmpty ? 'another node' : '"$label"'}, '
        'not on the button',
      );
    }
    final words = label?.trim().toLowerCase() ?? '';
    if (words.isNotEmpty) {
      final area = _global(box).inflate(1);
      // A button beside the field's own control (a search field's Search
      // beside its entry); a field's one control named as the field (a
      // select, a date's button) reads the label again.
      final beside = _taps.length > 1;
      var heard = 0;
      for (final (node, rect) in placed) {
        if (node.isMergedIntoParent || !area.contains(rect.center)) continue;
        final data = node.getSemanticsData();
        // A button's own name is the button's (a search field's Search),
        // not a reading of the field's label; a node that merges several
        // says each one's words on a line of its own, and is read by them.
        if (beside &&
            data.flagsCollection.isButton &&
            !data.label.contains('\n')) {
          continue;
        }
        for (final line in data.label.split('\n')) {
          final l = line.trim().toLowerCase();
          if (l == words || l.startsWith('$words,')) heard++;
        }
      }
      if (heard > 1) found.add('$_name: its label is read $heard times');
    }
    return found;
  }

  // Walks [n], noting the controls; whether [n] holds one.
  bool _walk(RenderObject n, {required bool excluded}) {
    final out = excluded || (n is RenderExcludeSemantics && n.excluding);
    final below =
        out || (n is RenderSemanticsAnnotations && n.excludeSemantics);
    var holds = false;
    _visitShown(n, (c) => holds = _walk(c, excluded: below) || holds);
    final takes = !out && (n is RenderEditable || _takesTap(n));
    if (takes && !holds && n is RenderBox && n.hasSize) _taps.add(n);
    // A stepper's buttons that take a press alone; a stepper node that takes
    // a tap itself (a date's segment) is one control with what presses it.
    if (!out &&
        n is RenderSemanticsAnnotations &&
        (n.properties.onIncrease != null || n.properties.onDecrease != null) &&
        !_takesTap(n)) {
      _visitShown(n, (c) => _press(n, c, excluded: below));
    }
    return takes || holds;
  }

  // Notes the stepper's buttons under [n] that take a press alone.
  void _press(RenderBox stepper, RenderObject n, {required bool excluded}) {
    final out = excluded || (n is RenderExcludeSemantics && n.excluding);
    if (!out && (n is RenderEditable || _takesTap(n))) return;
    if (n is RenderPointerListener &&
        n.onPointerDown != null &&
        n.hasSize &&
        !_holdsEntry(n) &&
        !_holdsTap(n)) {
      _presses.add((stepper, n));
      return;
    }
    final below =
        out || (n is RenderSemanticsAnnotations && n.excludeSemantics);
    _visitShown(n, (c) => _press(stepper, c, excluded: below));
  }

  // Whether something in [n] takes a tap through the semantics tree, as a
  // slider's track in a [RawDragEscape] does.
  static bool _holdsTap(RenderObject n) {
    if (n is RenderExcludeSemantics && n.excluding) return false;
    if (_takesTap(n)) return true;
    var found = false;
    n.visitChildren((c) => found = found || _holdsTap(c));
    return found;
  }

  static bool _holdsEntry(RenderObject n) {
    if (n is RenderEditable) return true;
    var found = false;
    n.visitChildren((c) => found = found || _holdsEntry(c));
    return found;
  }

  static bool _takesTap(RenderObject n) => switch (n) {
    RenderSemanticsGestureHandler(:final onTap, :final onLongPress) =>
      onTap != null || onLongPress != null,
    RenderSemanticsAnnotations(:final properties) =>
      properties.onTap != null || properties.onLongPress != null,
    _ => false,
  };

  // The control's name: the label of the nearest node round it that has
  // one, inside the field.
  String _say(RenderBox control) {
    for (RenderObject? up = control; up != null && up != box; up = up.parent) {
      if (up is RenderSemanticsAnnotations &&
          (up.properties.label?.trim().isNotEmpty ?? false)) {
        return _nameOf(up);
      }
    }
    return _nameOf(control);
  }

  // The node a tap through the semantics tree at [position] (in the root
  // node's space) goes to, as [SemanticsOwner.performActionAt] finds it: the
  // deepest node there that takes a tap, a merged node standing for all it
  // merges.
  static SemanticsNode? _takerAt(SemanticsNode node, Offset position) {
    if (node.transform case final transform?) {
      final inverse = Matrix4.identity();
      if (inverse.copyInverse(transform) == 0) return null;
      position = MatrixUtils.transformPoint(inverse, position);
    }
    if (!node.rect.contains(position)) return null;
    final taps = node.getSemanticsData().hasAction(SemanticsAction.tap);
    if (node.mergeAllDescendantsIntoThisNode) return taps ? node : null;
    final children = <SemanticsNode>[];
    node.visitChildren((child) {
      children.add(child);
      return true;
    });
    for (final child in children.reversed) {
      final found = _takerAt(child, position);
      if (found != null) return found;
    }
    return taps ? node : null;
  }
}
