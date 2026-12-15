part of '../checks.dart';

/// Whether each control a screen shows keeps a node of its own that a
/// screen reader reaches: a row's trailing control (a "more" button, a
/// menu) merged into the row's node is reached by no tap through the
/// semantics tree, and the row's own tap runs in its place.
///
/// - **A node for each control**: two controls that come to one node are
///   named: `a button "More for Stoner" and a button "Stoner" are one node,
///   so a tap through the semantics tree reaches one of them`; a control
///   inside another's own press (a row's share button in the row's
///   `RawButton`, which merges what it holds unless `mergeSemantics` is
///   false) as well, the outer one read where none inside it stands. A checkbox,
///   a radio or a switch merged into its row (a check row: beside it, or
///   the row a press of its own round it, as a table's chosen row is) is
///   one control with the row, as Flutter's `CheckboxListTile` is, and
///   passes; so does
///   a field's own group, which [DesignFieldSemanticsCheck] reads, and a
///   control another covers where it stands (a list's row scrolled under a
///   floating button), whose tap there is the cover's.
///
/// It reads the semantics tree, which a widget test has unless it turns it
/// off (`tester.ensureSemantics()` turns it on). A test pumps a screen
/// (a list of rows, a settings page), then:
///
/// ```dart
/// const DesignControlNodesCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
@immutable
class DesignControlNodesCheck implements DesignCheck {
  /// A check whose messages name [label].
  const DesignControlNodesCheck({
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
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// Checks every control shown under [context].
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null || root is! RenderBox || !root.hasSize) {
      return DesignReport(label, const []);
    }
    final semantics = root.owner?.semanticsOwner?.rootSemanticsNode;
    if (semantics == null || !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignControlNodesCheck reads the semantics tree: turn semantics on '
        '(a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final ratio = View.of(context).devicePixelRatio;
    // The fields' boxes: their controls are their check's.
    final fields = <RenderObject>{};
    void find(Element e) {
      if (e.widget is RawInputDecorator && e.renderObject != null) {
        fields.add(e.renderObject!);
      }
      e.visitChildren(find);
    }

    find(context as Element);
    final controls = <RenderBox>[];
    // The controls that hold others: a row's own press round its trailing
    // button.
    final holders = <RenderBox>[];
    // Walks [n], noting the controls, those that hold no other apart;
    // whether [n] holds one.
    bool walk(RenderObject n, {required bool excluded}) {
      final out = excluded || (n is RenderExcludeSemantics && n.excluding);
      final below =
          out || (n is RenderSemanticsAnnotations && n.excludeSemantics);
      if (fields.contains(n)) return false;
      var holds = false;
      _visitShown(n, (c) => holds = walk(c, excluded: below) || holds);
      final takes = !out && _FieldSemanticsReader._takesTap(n);
      if (takes && n is RenderBox && n.hasSize && _isShown(n)) {
        (holds ? holders : controls).add(n);
      }
      return takes || holds;
    }

    walk(root, excluded: false);
    final view = View.of(context).viewId;
    final byNode = <SemanticsNode, List<RenderBox>>{};
    final all = [...holders, ...controls];
    // A control that holds others is read where none of them stands: the
    // node a tap there reaches is its own, and one that takes theirs in
    // (merged) is theirs too. One they cover whole is read through them.
    for (final holder in holders) {
      final inside = [
        for (final c in all)
          if (c != holder && _holds(holder, c)) _global(c).inflate(1),
      ];
      final point = _clearOf(_global(holder), inside);
      if (point == null || _covered(holder, point, all, view)) continue;
      final node = _FieldSemanticsReader._takerAt(semantics, point * ratio);
      if (node != null) (byNode[node] ??= []).add(holder);
    }
    for (final control in controls) {
      // Read where a pointer reaches it. Covered where it stands (a list's
      // row scrolled under a floating button, a barrier under a sheet's
      // panel), a tap there is the cover's, whatever the nodes.
      final point = _readAt(control, all, view);
      if (point == null) continue;
      final node = _FieldSemanticsReader._takerAt(semantics, point * ratio);
      if (node != null) (byNode[node] ??= []).add(control);
    }
    final found = <String>[];
    for (final group in byNode.values) {
      if (group.length < 2) continue;
      // A check row: a checkbox, a radio or a switch and its row, one
      // control, whether the row is beside it in the node or a press of
      // its own round it (a table's chosen row round its checkbox).
      final held = {
        for (final c in group)
          if (_checkable(c) &&
              group.any((o) => o != c && holders.contains(o) && _holds(o, c)))
            c,
      };
      final rest = [
        for (final c in group)
          if (!held.contains(c)) c,
      ];
      final checks = rest.where(_checkable).length;
      if (rest.length < 2 || (rest.length - checks < 2 && checks <= 1)) {
        continue;
      }
      final names = [for (final c in group) _named(c)];
      final listed = names.length == 2
          ? '${names[0]} and ${names[1]}'
          : '${names.sublist(0, names.length - 1).join(', ')} and '
                '${names.last}';
      found.add(
        '$listed are one node, so a tap through the semantics tree reaches '
        'one of them',
      );
    }
    return DesignReport(label, found);
  }

  // Where [control] is read: the first of its points (as [_clearOf] tries
  // them) a pointer reaches it at. One a pointer reaches nowhere (a press
  // the semantics tree has alone) is read at its centre, unless another
  // control takes a pointer there; null: skipped.
  static Offset? _readAt(
    RenderBox control,
    List<RenderBox> controls,
    int view,
  ) {
    final rect = _global(control);
    for (final p in _points(rect)) {
      final result = HitTestResult();
      RendererBinding.instance.hitTestInView(result, p, view);
      if (result.path.any((entry) => entry.target == control)) return p;
    }
    return _covered(control, rect.center, controls, view) ? null : rect.center;
  }

  // Whether a pointer at [center] reaches another of [controls], one
  // neither round [control] nor in it, and not [control].
  static bool _covered(
    RenderBox control,
    Offset center,
    List<RenderBox> controls,
    int view,
  ) {
    final result = HitTestResult();
    RendererBinding.instance.hitTestInView(result, center, view);
    final hit = {for (final entry in result.path) entry.target};
    if (hit.contains(control)) return false;
    return controls.any(
      (other) =>
          other != control &&
          hit.contains(other) &&
          !_holds(other, control) &&
          !_holds(control, other),
    );
  }

  // Whether [outer] is [inner] or round it.
  static bool _holds(RenderObject outer, RenderObject inner) {
    for (RenderObject? up = inner; up != null; up = up.parent) {
      if (up == outer) return true;
    }
    return false;
  }

  // A point of [rect] in none of [inside]: its centre, else a point on a
  // grid of quarters, else a point 4 px in from its leading or trailing
  // edge at half its height; null when they cover each one.
  static Offset? _clearOf(Rect rect, List<Rect> inside) {
    for (final p in _points(rect)) {
      if (!inside.any((r) => r.contains(p))) return p;
    }
    return null;
  }

  // The points of [rect] a control is read at, in order: its centre, a grid
  // of quarters, then 4 px in from its leading and trailing edges at half
  // its height.
  static List<Offset> _points(Rect rect) => [
    rect.center,
    for (final y in const [0.5, 0.25, 0.75])
      for (final x in const [0.25, 0.75, 0.5])
        Offset(rect.left + rect.width * x, rect.top + rect.height * y),
    Offset(rect.left + math.min(4, rect.width / 2), rect.center.dy),
    Offset(rect.right - math.min(4, rect.width / 2), rect.center.dy),
  ];

  // Whether [control] says a checked or toggled state, on the node round it.
  static bool _checkable(RenderBox control) {
    for (RenderObject? up = control; up != null; up = up.parent) {
      if (up is RenderSemanticsAnnotations) {
        final p = up.properties;
        if (p.checked != null || p.toggled != null || p.mixed != null) {
          return true;
        }
        if (p.label?.trim().isNotEmpty ?? false) return false;
      }
    }
    return false;
  }

  // The control's name: the nearest labelled node round it.
  static String _named(RenderBox control) {
    for (RenderObject? up = control; up != null; up = up.parent) {
      if (up is RenderSemanticsAnnotations &&
          (up.properties.label?.trim().isNotEmpty ?? false)) {
        return _nameOf(up);
      }
    }
    return _nameOf(control);
  }
}

/// Whether a screen's navigation (a bar's, a rail's or a sidebar's
/// destinations) stays in the semantics tree, each a node that takes a
/// tap, with a page pushed over the body beside it.
///
/// A page pushed in a navigator blocks what was painted before it in the
/// same semantics container (its route's barrier says so), so a rail or a
/// sidebar painted before a body's navigator drops out of what a screen
/// reader reaches while a page is open, though it shows: `the destination
/// "Mail" is not in the semantics tree with a page pushed`. A shell built on
/// `RawAdaptiveShell` keeps it.
///
/// A test pumps the app, pushes a page in the body, then:
///
/// ```dart
/// const DesignNavigationCheck(label: 'Mine')
///     .check(tester.element(find.byType(App)), destinations: ['Home', 'Mail'])
///     .verify();
/// ```
@immutable
class DesignNavigationCheck {
  /// A check whose messages name [label].
  const DesignNavigationCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
  }) : label = label ?? look ?? '';

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  /// Checks that each of [destinations] (their labels, as the navigation
  /// says them) is a node under [context] that takes a tap.
  DesignReport check(
    BuildContext context, {
    required List<String> destinations,
  }) {
    final root = context.findRenderObject();
    final semantics = root?.owner?.semanticsOwner?.rootSemanticsNode;
    if (semantics == null || !SemanticsBinding.instance.semanticsEnabled) {
      throw StateError(
        'DesignNavigationCheck reads the semantics tree: turn semantics on '
        '(a widget test has them unless semanticsEnabled is false; '
        'tester.ensureSemantics() turns them on).',
      );
    }
    final heard = <String, bool>{};
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      final taps = data.hasAction(SemanticsAction.tap);
      for (final line in data.label.split('\n')) {
        final l = line.trim();
        if (destinations.contains(l)) heard[l] = (heard[l] ?? false) || taps;
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(semantics);
    return DesignReport(label, [
      for (final d in destinations)
        if (!heard.containsKey(d))
          'the destination "$d" is not in the semantics tree with a page '
              'pushed'
        else if (!heard[d]!)
          'the destination "$d" takes no tap through the semantics tree',
    ]);
  }
}
