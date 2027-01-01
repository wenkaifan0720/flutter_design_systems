part of 'chart.dart';

/// A section of a [RawPartsMeter], such as "Photos" on a disk.
///
/// {@category Controls}
@immutable
class RawMeterPart {
  /// A section with the name [label] and the size [value].
  const RawMeterPart(this.label, this.value, {this.color});

  /// The name, such as "Photos".
  final String label;

  /// The size, in the same unit as [RawPartsMeter.total]. A negative one counts
  /// as 0.
  final double value;

  /// The colour; null lets the design system choose one.
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is RawMeterPart &&
      other.label == label &&
      other.value == value &&
      other.color == color;

  @override
  int get hashCode => Object.hash(label, value, color);

  @override
  String toString() => 'RawMeterPart($label, $value)';
}

/// What a [RawPartsMeter]'s builder gets to draw a section.
///
/// {@category Controls}
@immutable
class RawMeterPartDetails {
  /// Made by the meter.
  const RawMeterPartDetails({
    required this.label,
    required this.value,
    required this.valueText,
    required this.start,
    required this.share,
    this.color,
  });

  /// The name.
  final String label;

  /// The size.
  final double value;

  /// The size as text ([RawPartsMeter.formatValue]).
  final String valueText;

  /// Where the section starts on the bar now, from 0 to 1.
  final double start;

  /// The share of the bar it has now, from 0 to 1.
  final double share;

  /// The colour from the app; null when it gave none.
  final Color? color;
}

/// What a [RawPartsMeter]'s builder gets to draw it.
///
/// {@category Controls}
@immutable
class RawPartsMeterDetails {
  /// Made by the meter.
  const RawPartsMeterDetails({
    required this.parts,
    required this.free,
    required this.total,
    required this.active,
    required this.activeBy,
    required this.states,
  });

  /// The sections, in order.
  final List<RawMeterPartDetails> parts;

  /// The section for what is left of the total; null without a
  /// [RawPartsMeter.freeLabel].
  final RawMeterPartDetails? free;

  /// The total.
  final double total;

  /// The place of the selected section in [parts], or the length of [parts] for
  /// [free]; null for none.
  final int? active;

  /// The selected section; null for none.
  RawMeterPartDetails? get activePart => switch (active) {
    null => null,
    final i when i < parts.length => parts[i],
    _ => free,
  };

  /// What selected the [active] section, so that a tooltip can keep away from a
  /// finger. Null for the keyboard and a screen reader.
  final PointerDeviceKind? activeBy;

  /// The states: hovered, and focused (by the keyboard).
  final Set<WidgetState> states;
}

/// Builds a [RawPartsMeter].
///
/// {@category Controls}
typedef RawPartsMeterBuilder = Widget Function(
  BuildContext context,
  RawPartsMeterDetails details,
);

/// A meter with several sections, such as what fills a disk. [builder] draws
/// the bar and the names of the sections.
///
/// Put the bar in a [RawPartsMeterBar] and each name in a [RawPartsMeterItem].
/// The user can then select a section with the pointer, a finger or the arrow
/// keys, for you to highlight ([RawPartsMeterDetails.activePart]).
///
/// ```dart
/// RawPartsMeter(
///   parts: const [RawMeterPart('Photos', 84), RawMeterPart('Videos', 61)],
///   total: 256,
///   semanticLabel: 'Storage',
///   builder: (context, details) => RawPartsMeterBar(
///     child: SizedBox(
///       height: 12,
///       child: Row(
///         children: [
///           for (final part in details.parts)
///             Expanded(
///               flex: (part.share * 1000).round(),
///               child: ColoredBox(
///                 color: part.color ?? const Color(0xFF7C3AED),
///               ),
///             ),
///         ],
///       ),
///     ),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawPartsMeter extends StatefulWidget {
  /// A meter with the sections [parts].
  const RawPartsMeter({
    super.key,
    required this.parts,
    required this.builder,
    required this.semanticLabel,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.onActivePartChanged,
    this.focusNode,
    this.autofocus = false,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 400),
  });

  /// The sections, in order.
  final List<RawMeterPart> parts;

  /// Builds the meter.
  final RawPartsMeterBuilder builder;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The total. Null, or less than all sections together, uses their sum.
  final double? total;

  /// The name for what is left of the [total], such as "Free", which makes it a
  /// section too. Null doesn't.
  final String? freeLabel;

  /// Writes a size as text, such as "84.2 GB"; null writes only the number.
  final RawChartFormat? formatValue;

  /// Called when another section is selected, with its place in [parts], or the
  /// length of [parts] for what is left. Null when none is.
  final ValueChanged<int?>? onActivePartChanged;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// How the bar moves when the values change.
  final RawMotion motion;

  @override
  State<RawPartsMeter> createState() => _RawPartsMeterState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMeterPart>('parts', parts))
      ..add(ObjectFlagProperty<RawPartsMeterBuilder>.has('builder', builder))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatValue', formatValue))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion));
  }
}

class _RawPartsMeterState extends State<RawPartsMeter>
    with SingleTickerProviderStateMixin, _Picking<RawPartsMeter> {
  late final AnimationController _motion = AnimationController.unbounded(
    vsync: this,
    value: 1,
  )..addListener(() => setState(() {}));
  // The values a change moves from, as drawn, and their whole.
  List<double> _from = const [];
  double _fromTotal = 0;
  int? _active;
  // Where the keys are; null: their focus isn't on the meter.
  int? _keyed;
  // The keys have only come to the meter, none has moved the pick.
  bool _arrived = false;

  // What a place on the screen is asked for: the bar and the names.
  final Set<BuildContext> _bars = {};
  final Map<BuildContext, int> _items = {};
  RawPartsMeterDetails? _details;

  @override
  FocusNode? get givenNode => widget.focusNode;

  @override
  bool get hasPick => _active != null;

  @override
  void clearPick() => _setActive(null, null);

  @override
  void pickAt(Offset local, PointerDeviceKind kind) =>
      _setActive(_partAt(local), kind);

  // Coming by keyboard picks the first part, leaving takes the pick back.
  @override
  void focusShownChanged() {
    final on = _focusShown;
    _keyed = on ? _active ?? _step(-1, 1) : null;
    _arrived = on;
    if (on ? _active == null : _active != null && _activeBy == null) {
      clearPick();
    }
  }

  @override
  void initState() {
    super.initState();
    initPicking();
  }

  @override
  void didUpdateWidget(RawPartsMeter oldWidget) {
    super.didUpdateWidget(oldWidget);
    updatePicking(oldWidget.focusNode);
    if (listEquals(oldWidget.parts, widget.parts) &&
        oldWidget.total == widget.total &&
        oldWidget.freeLabel == widget.freeLabel) {
      return;
    }
    final t = _motion.value;
    final total = _totalAt(t, oldWidget);
    _from = _valuesAt(t, oldWidget);
    _fromTotal = total;
    _motion.value = 0;
    widget.motion.drive(_motion, 1, mode: RawMotionScope.of(context));
    final active = _active;
    if (active != null && !_live(active)) {
      _active = _keyed = _focusShown ? _step(-1, 1) : null;
      _activeBy = null;
      _held = false;
      // Not while the app builds.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onActivePartChanged?.call(_active);
      });
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    disposePicking();
    super.dispose();
  }

  static double _value(RawMeterPart part) =>
      math.max(0, _finite(part.value) ?? 0);

  static double _sum(RawPartsMeter w) =>
      w.parts.fold(0, (sum, part) => sum + _value(part));

  static double _total(RawPartsMeter w) => math.max(w.total ?? 0, _sum(w));

  double get _free => _total(widget) - _sum(widget);

  // How many there are to pick: the parts, and what is free where it is named.
  int get _count => widget.parts.length + (widget.freeLabel == null ? 0 : 1);

  bool _live(int i) => i < widget.parts.length
      ? _value(widget.parts[i]) > 0
      : i < _count && _free > 0;

  // The parts of [w] as drawn at [t] of the way to them; a new one grows from
  // nothing.
  List<double> _valuesAt(double t, RawPartsMeter w) => [
    for (final (i, part) in w.parts.indexed)
      math.max(
        0,
        lerpDouble(i < _from.length ? _from[i] : 0, _value(part), t)!,
      ),
  ];

  double _totalAt(double t, RawPartsMeter w) =>
      lerpDouble(_fromTotal, _total(w), t)!;

  // ---- Words.

  String _text(double value, RawWidgetsLocalizations l) =>
      widget.formatValue?.call(value) ?? l.formatFigure(value);

  String _said(int i, RawWidgetsLocalizations l) {
    final free = i == widget.parts.length;
    final value = free ? _free : _value(widget.parts[i]);
    final total = _total(widget);
    return l.chartPointLabel(
      l.formatPercent(total == 0 ? 0 : value / total),
      free ? widget.freeLabel! : widget.parts[i].label,
      _text(value, l),
    );
  }

  // ---- Picking.

  void _setActive(int? i, PointerDeviceKind? by, {bool say = false}) {
    if (i == null) {
      _held = false;
      by = null;
      // The pointer has gone, the keys are still here.
      if (_keyed case final keyed?) i = _live(keyed) ? keyed : _step(-1, 1);
    }
    final changed = i != _active;
    if (!changed && by == _activeBy) return;
    setState(() {
      _active = i;
      _activeBy = by;
    });
    if (!changed) return;
    widget.onActivePartChanged?.call(i);
    if (say && i != null) {
      rawAnnounce(context, _said(i, RawWidgetsLocalizations.of(context)));
    }
  }

  // How far past the bar a pointer still counts as on it: a bar is thin.
  static double _reach(double height) => math.max(4, (32 - height) / 2);

  // The part at [local], a place in the meter's own box.
  int? _partAt(Offset local) {
    final box = context.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(local);
    for (final MapEntry(key: item, value: i) in _items.entries) {
      final box = item.findRenderObject()! as RenderBox;
      if ((Offset.zero & box.size).contains(box.globalToLocal(at))) {
        return _live(i) ? i : null;
      }
    }
    final details = _details;
    if (details == null) return null;
    for (final bar in _bars) {
      final box = bar.findRenderObject()! as RenderBox;
      final place = box.globalToLocal(at);
      final reach = _reach(box.size.height);
      final near = Rect.fromLTRB(
        -4,
        -reach,
        box.size.width + 4,
        box.size.height + reach,
      );
      if (box.size.isEmpty || !near.contains(place)) continue;
      var x = (place.dx / box.size.width).clamp(0.0, 1.0);
      if (Directionality.of(context) == TextDirection.rtl) x = 1 - x;
      for (final (i, part) in [...details.parts, ?details.free].indexed) {
        if (x <= part.start + part.share && part.share > 0) return i;
      }
      return null;
    }
    return null;
  }

  // The next part to pick from [from], which may be one past either end.
  int? _step(int from, int way) {
    for (var i = from + way; i >= 0 && i < _count; i += way) {
      if (_live(i)) return i;
    }
    return null;
  }

  // A key, or a screen reader, goes to a part.
  void _go(int i) {
    _arrived = false;
    if (_keyed != null) _keyed = i;
    _setActive(i, null, say: true);
  }

  KeyEventResult _onKey(LogicalKeyboardKey key) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final active = _active;
    int stepped(int way) =>
        (active == null
            ? _step(way > 0 ? -1 : _count, way)
            : _step(active, way)) ??
        active ??
        -1;
    final to = switch (key) {
      LogicalKeyboardKey.arrowRight => stepped(rtl ? -1 : 1),
      LogicalKeyboardKey.arrowLeft => stepped(rtl ? 1 : -1),
      LogicalKeyboardKey.arrowDown => stepped(1),
      LogicalKeyboardKey.arrowUp => stepped(-1),
      LogicalKeyboardKey.home => _step(-1, 1) ?? -1,
      LogicalKeyboardKey.end => _step(_count, -1) ?? -1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    if (to >= 0) _go(to);
    return KeyEventResult.handled;
  }

  RawPartsMeterDetails _layout(RawWidgetsLocalizations l) {
    final t = _motion.value;
    final total = _totalAt(t, widget);
    double share(double value) => total <= 0 ? 0 : math.min(1, value / total);
    var start = 0.0;
    final parts = <RawMeterPartDetails>[];
    for (final (i, value) in _valuesAt(t, widget).indexed) {
      final part = widget.parts[i];
      parts.add(
        RawMeterPartDetails(
          label: part.label,
          value: _value(part),
          valueText: _text(_value(part), l),
          start: start,
          share: share(value),
          color: part.color,
        ),
      );
      start += share(value);
    }
    final freeLabel = widget.freeLabel;
    return RawPartsMeterDetails(
      parts: parts,
      free: freeLabel == null
          ? null
          : RawMeterPartDetails(
              label: freeLabel,
              value: _free,
              valueText: _text(_free, l),
              start: math.min(1, start),
              share: total <= 0 ? 0 : math.max(0, 1 - start),
            ),
      total: _total(widget),
      active: _active,
      activeBy: _activeBy,
      states: pickingStates,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final active = _active;
    final next = _step(active ?? -1, 1);
    final previous = _step(active ?? _count, -1);
    VoidCallback? pickedBy(int? i) => i == null ? null : () => _go(i);
    return picking(
      label: widget.semanticLabel,
      // All of it to who comes by keyboard, then the part a key goes to.
      value: active != null && !_arrived
          ? _said(active, l)
          : [
              for (var i = 0; i < _count; i++)
                if (_live(i)) _said(i, l),
            ].join(l.listSeparator),
      autofocus: widget.autofocus,
      onKey: _onKey,
      onNext: pickedBy(next),
      onPrevious: pickedBy(previous),
      nextValue: next == null ? null : _said(next, l),
      previousValue: previous == null ? null : _said(previous, l),
      onShowTable: null,
      interaction: RawChartInteraction.tapAndDrag,
      child: _MeterScope(
        state: this,
        child: Builder(
          builder: (context) => widget.builder(context, _details = _layout(l)),
        ),
      ),
    );
  }
}

class _MeterScope extends InheritedWidget {
  const _MeterScope({required this.state, required super.child});

  final _RawPartsMeterState state;

  static _RawPartsMeterState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MeterScope>();
    assert(
      scope != null,
      'A RawPartsMeterBar or RawPartsMeterItem stands in what a '
      "RawPartsMeter's builder draws.",
    );
    return scope!.state;
  }

  @override
  bool updateShouldNotify(_MeterScope oldWidget) => state != oldWidget.state;
}

/// Put this round the bar that you draw in a [RawPartsMeter], so that a pointer
/// on it selects a section. The [child] must be as wide as the bar.
///
/// {@category Controls}
class RawPartsMeterBar extends StatefulWidget {
  /// Makes [child] the bar of the meter.
  const RawPartsMeterBar({super.key, required this.child});

  /// The bar.
  final Widget child;

  @override
  State<RawPartsMeterBar> createState() => _RawPartsMeterBarState();
}

class _RawPartsMeterBarState extends State<RawPartsMeterBar> {
  _RawPartsMeterState? _meter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _meter?._bars.remove(context);
    _meter = _MeterScope.of(context).._bars.add(context);
  }

  @override
  void dispose() {
    _meter?._bars.remove(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Put this round the name of a section in a [RawPartsMeter], so that a pointer
/// on it selects the section.
///
/// {@category Controls}
class RawPartsMeterItem extends StatefulWidget {
  /// Makes [child] the name of the section [index].
  const RawPartsMeterItem({
    super.key,
    required this.index,
    required this.child,
  });

  /// The place of the section in [RawPartsMeterDetails.parts], or the length of
  /// that list for [RawPartsMeterDetails.free].
  final int index;

  /// The name.
  final Widget child;

  @override
  State<RawPartsMeterItem> createState() => _RawPartsMeterItemState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('index', index));
  }
}

class _RawPartsMeterItemState extends State<RawPartsMeterItem> {
  _RawPartsMeterState? _meter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _meter?._items.remove(context);
    _meter = _MeterScope.of(context).._items[context] = widget.index;
  }

  @override
  void didUpdateWidget(RawPartsMeterItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    _meter?._items[context] = widget.index;
  }

  @override
  void dispose() {
    _meter?._items.remove(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
