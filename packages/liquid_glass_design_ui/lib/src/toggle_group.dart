import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawPalette, RawRovingFocusGroup, RawSegmentedButton;

import 'bar.dart' show GlassButtonGroup, barToggle, inGlassBar;
import 'faint.dart';
import 'glass.dart';
import 'line.dart';
import 'reach.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';
import 'unmarked.dart';
import 'whole.dart';
import 'window_active.dart' show calmAt, calmToggle;

/// A few side by side, of which any number can be on, as a toolbar's bold, italic and underline: a press turns one on or off.
///
/// One that is on lies on the accent ([GlassScope]) with its words white, as on Apple's toggle buttons. A press dims the words of a place, on a
/// Mac what lies under them, and turns it on or off when it is let go; a pointer over it changes nothing. Tab reaches the group once; the arrows go from place to place and Space or
/// Enter turns one on or off. A screen reader hears each place as a button that is selected or not. Needs a [GlassScope] above it.
///
/// On a page it is a trough as high as a [GlassSegmentedControl], 32, whose places are of one width, that of the widest one's words. With a
/// Mac's sizes ([GlassDevice]) it is a Mac's segmented control that lets several be chosen, 28 high, with each place as wide as its own words:
/// neighbours that are on lie on one shape, up to the trough's edge, and hairlines stand between those that are off.
///
/// In a [GlassNavigationBar] or a [GlassToolbar] it has no trough: it lies on the bar's glass as other buttons do, each as wide as what is on
/// it, and one that is on lies on a disc of its own, as a [GlassBarItem] that is selected does. A bar with too little room keeps it in its
/// menu. It keeps a trough there with a [trackColor].
///
/// The trough lets the page through. Over a photograph set [trackColor] and [color], or put it on glass, so that its words can be read.
///
/// ```dart
/// GlassToggleGroup<Format>(
///   values: format,
///   onChanged: (values) => setState(() => format = values),
///   semanticLabels: const {Format.bold: 'Bold', Format.italic: 'Italic'},
///   children: const {Format.bold: Text('B'), Format.italic: Text('I')},
/// )
/// ```
class GlassToggleGroup<T extends Object> extends StatefulWidget {
  /// Creates a toggle group.
  const GlassToggleGroup({
    super.key,
    required this.values,
    required this.onChanged,
    required this.children,
    this.semanticLabels,
    this.color,
    this.trackColor,
    this.brightness,
    this.semanticLabel,
  });

  /// The ones that are on, keys of [children].
  final Set<T> values;

  /// Called with the ones that are on after a finger, a key or a screen reader turns one on or off. It is faint and doesn't answer when null.
  final ValueChanged<Set<T>>? onChanged;

  /// What there is to turn on, in this order, and how it looks: a word or a small icon. Each is built more than once, so that none may have a
  /// [GlobalKey].
  final Map<T, Widget> children;

  /// What a screen reader calls each, where its child shows no words that say it (an icon, a letter in bold); the child's words when null.
  final Map<T, String>? semanticLabels;

  /// What one that is on lies on; the accent when null, with white words. On a colour of your own its words are white, or black where black
  /// reads better.
  final Color? color;

  /// The trough; a soft grey when null.
  final Color? trackColor;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<GlassToggleGroup<T>> createState() => _GlassToggleGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(IterableProperty('children', children.keys))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('trackColor', trackColor, defaultValue: null));
  }
}

class _GlassToggleGroupState<T extends Object>
    extends State<GlassToggleGroup<T>> {
  final _words = WordGroup();

  // On a Mac's page, the place that is held.
  final _held = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _held.dispose();
    super.dispose();
  }

  // The segmented control's trough.
  static const _trough = Tones(
    Color(0x1F767680),
    Color(0x3D767680),
    Color(0x33767680),
    Color(0x52767680),
  );
  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  // How far the mark of one that is on lies inside its place, as the segmented control's does.
  static const _inset = 2.0;

  // On a Mac's page an icon is a little smaller, and has less beside it than words have: a place of one is as wide as it is high.
  static const _macIcon = 15.0, _macWords = 14.0;

  bool get _icons => widget.children.values.every((child) => child is! Text);

  // What a place keeps free round its words, as the segmented control's.
  EdgeInsets _room({required bool bar, required bool mac}) =>
      EdgeInsets.symmetric(
        horizontal: mac
            ? (_icons ? 6.5 : _macWords)
            : bar
            ? 16
            : 8,
        vertical: 6,
      );

  Widget _place(
    BuildContext context,
    T value, {
    required bool on,
    required bool pressed,
    required bool focused,
    required bool bar,
    required bool mac,
    required Color fill,
    required Color ink,
    Color? onInk,
    required bool still,
  }) {
    onInk ??=
        widget.color == null ||
            RawPalette.contrastRatio(_white, fill) >=
                RawPalette.contrastRatio(_black, fill)
        ? _white
        : _black;
    Widget look({required bool on}) => DefaultTextStyle.merge(
      style: TextStyle(
        fontWeight: mac
            ? FontWeight.w400
            : on
            ? FontWeight.w600
            : FontWeight.w500,
        color: on ? onInk : ink,
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: on ? onInk : ink),
        child: SystemLine.own(child: widget.children[value]!),
      ),
    );
    final seconds = still ? 0.0 : .2, room = _room(bar: bar, mac: mac);
    Widget words(EdgeInsetsGeometry room, Widget child) => Padding(
      padding: room,
      child: Center(
        child: WholeWords(group: mac ? null : _words, child: child),
      ),
    );
    if (mac) {
      // The marks lie under all places together, and what a press lays there ([_MacRow]).
      return _Holds(
        place: widget.children.keys.toList().indexOf(value),
        held: pressed,
        told: _held,
        child: Ring(
          shown: focused,
          child: words(room, look(on: on)),
        ),
      );
    }
    final place = Padding(
      padding: const EdgeInsets.all(_inset),
      child: Eased(
        to: on ? 1 : 0,
        seconds: seconds,
        curve: Curves.easeInOut,
        builder: (context, shown, child) => DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: fill.withValues(alpha: fill.a * shown),
          ),
          child: child,
        ),
        child: Ring(
          shown: focused,
          child: words(
            room - const EdgeInsets.all(_inset),
            // On, the words are wider; there is room for that on every place.
            Stack(
              alignment: Alignment.center,
              children: [
                Visibility.maintain(
                  visible: false,
                  child: ExcludeSemantics(child: look(on: !on)),
                ),
                look(on: on),
              ],
            ),
          ),
        ),
      ),
    );
    return Eased(
      // Held, it dims as a segment does.
      to: pressed ? .27 : 1,
      seconds: still
          ? 0
          : pressed
          ? .47
          : .2,
      curve: Curves.easeOut,
      builder: (context, share, child) =>
          Strength(strength: share, child: child),
      child: place,
    );
  }

  // On a bar's glass: its buttons, those that are on marked, each as wide as what is on it.
  Widget _onBar(BuildContext context) {
    final change = widget.onChanged;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: RawRovingFocusGroup(
        orientation: Axis.horizontal,
        child: GlassButtonGroup(
          brightness: widget.brightness,
          items: [
            for (final MapEntry(key: value, value: child)
                in widget.children.entries)
              barToggle(
                icon: child is Text ? null : child,
                label: child is Text ? child : null,
                selected: widget.values.contains(value),
                semanticLabel: widget.semanticLabels?[value],
                color: widget.color,
                onPressed: change == null
                    ? null
                    : () => change(
                        widget.values.contains(value)
                            ? widget.values.difference({value})
                            : {...widget.values, value},
                      ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (inGlassBar(context) && widget.trackColor == null) {
      return _onBar(context);
    }
    final values = widget.children.keys.toList(),
        change = widget.onChanged,
        sizes = Sizes.of(context),
        bar = macSizesAt(context) && inGlassBar(context),
        mac = macSizesAt(context) && !bar,
        still = Moves.of(context) == Moves.none;
    assert(values.isNotEmpty, 'There must be something to turn on.');
    assert(
      widget.values.every(values.contains),
      'The values must be keys of the children.',
    );
    // On a Mac's page the row finds the places' widths itself ([_MacRow]). Elsewhere they are all of one width, a place at least as wide as a key,
    // so that a single letter or icon has room for a finger.
    Widget even(Widget child) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: values.length * sizes.key),
      child: WordRoom(
        group: _words,
        count: values.length,
        beside: _room(bar: bar, mac: mac).horizontal,
        // In a Mac's bar as high as the keys beside it.
        height: bar ? sizes.key : sizes.segments,
        child: child,
      ),
    );
    final tones = TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = (bar ? fullInk : pageInk(context)).at(dark, strong),
            calm = widget.color == null && calmAt(context),
            fill =
                widget.color ??
                (calm
                    ? calmToggle.at(dark, strong)
                    : accentUnderWhite(context, dark, strong));
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color:
                widget.trackColor ??
                (mac ? macTrough : _trough).at(dark, strong),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 13,
              color: ink,
              decoration: TextDecoration.none,
            ),
            textAlign: TextAlign.center,
            child: IconTheme.merge(
              data: IconThemeData(
                size: mac ? _macIcon : 17,
                color: ink,
                applyTextScaling: true,
              ),
              child: RawSegmentedButton<T>(
                options: values,
                selected: widget.values,
                multiSelectionEnabled: true,
                emptySelectionAllowed: true,
                onSelectionChanged: change,
                labelOf: widget.semanticLabels == null
                    ? null
                    : (value) => widget.semanticLabels![value] ?? '$value',
                semanticLabel: widget.semanticLabel,
                minimumSize: Size.zero,
                layoutBuilder: (context, places) => mac
                    ? _MacRow(
                        on: [
                          for (final value in values)
                            widget.values.contains(value),
                        ],
                        fill: fill,
                        between: Color.lerp(
                          _black.withValues(alpha: .18),
                          _white.withValues(alpha: .21),
                          dark,
                        )!,
                        line: macLine.at(dark, strong),
                        held: _held,
                        shade: (
                          off: Color.lerp(
                            _black.withValues(alpha: .17),
                            _white.withValues(alpha: .18),
                            dark,
                          )!,
                          on: Color.lerp(
                            _black.withValues(alpha: .1),
                            _white.withValues(alpha: .13),
                            dark,
                          )!,
                        ),
                        least: sizes.segments,
                        beside: _room(bar: bar, mac: mac).horizontal,
                        children: places,
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final place in places) Expanded(child: place),
                        ],
                      ),
                itemBuilder: (context, value, states) => _place(
                  context,
                  value,
                  on: states.contains(WidgetState.selected),
                  pressed: states.contains(WidgetState.pressed),
                  focused: states.contains(WidgetState.focused),
                  bar: bar,
                  mac: mac,
                  fill: fill,
                  ink: ink,
                  onInk: calm ? ink : null,
                  still: still,
                ),
              ),
            ),
          ),
        );
      },
    );
    return Reach(
      child: unmarked(
        context,
        Faint(off: change == null, child: mac ? tones : even(tones)),
      ),
    );
  }
}

// Tells whether the place [place] of a Mac's row is held.
class _Holds extends StatefulWidget {
  const _Holds({
    required this.place,
    required this.held,
    required this.told,
    required this.child,
  });

  final int place;
  final bool held;
  final ValueNotifier<int?> told;
  final Widget child;

  @override
  State<_Holds> createState() => _HoldsState();
}

class _HoldsState extends State<_Holds> {
  void _tell() {
    if (widget.held) {
      widget.told.value = widget.place;
    } else if (widget.told.value == widget.place) {
      widget.told.value = null;
    }
  }

  @override
  void didUpdateWidget(_Holds old) {
    super.didUpdateWidget(old);
    if (widget.held != old.held) _tell();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// The places on a Mac's page: each as wide as its own words with what it keeps beside them, and at least as wide as it is high; the room there is
// beyond that is shared evenly, and where there is less all words get smaller alike. Under them lie the marks: neighbours that are on lie on
// one capsule, which reaches the trough's edge, with a line between them from edge to edge; two that are off have a hairline between them. One
// that is held is darker in the light and lighter in the dark: a capsule of its own without the hairlines beside it where it is off, its part of the
// marks' capsule where it is on. All of it is there and gone at once.
class _MacRow extends MultiChildRenderObjectWidget {
  const _MacRow({
    required this.on,
    required this.fill,
    required this.between,
    required this.line,
    required this.held,
    required this.shade,
    required this.least,
    required this.beside,
    required super.children,
  });

  // Which are on, in the order of reading.
  final List<bool> on;
  final Color fill, between, line;

  // The one that is held, and what lies on one that is off or on then.
  final ValueListenable<int?> held;
  final ({Color off, Color on}) shade;

  // How high the row is at least, and what a place keeps free beside its words.
  final double least, beside;

  @override
  _RenderMacRow createRenderObject(BuildContext context) =>
      _RenderMacRow(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderMacRow render) =>
      render.become(this, Directionality.of(context));
}

class _MacRowData extends ContainerBoxParentData<RenderBox> {}

class _RenderMacRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MacRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MacRowData> {
  _RenderMacRow(this._row, this._way);

  _MacRow _row;
  TextDirection _way;

  void become(_MacRow row, TextDirection way) {
    final old = _row;
    if (way != _way || row.least != old.least || row.beside != old.beside) {
      markNeedsLayout();
    } else if (!listEquals(row.on, old.on) ||
        row.fill != old.fill ||
        row.between != old.between ||
        row.line != old.line ||
        row.shade != old.shade) {
      markNeedsPaint();
    }
    if (attached && row.held != old.held) {
      old.held.removeListener(markNeedsPaint);
      row.held.addListener(markNeedsPaint);
    }
    _row = row;
    _way = way;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _row.held.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _row.held.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MacRowData) child.parentData = _MacRowData();
  }

  // How wide each place wants to be.
  List<double> _own() => [
    for (var child = firstChild; child != null; child = childAfter(child))
      math.max(
        child.getMaxIntrinsicWidth(double.infinity).ceilToDouble(),
        _row.least,
      ),
  ];

  List<double> _widths(BoxConstraints room) {
    final own = _own(), all = own.fold(0.0, (sum, w) => sum + w);
    final width = room.constrainWidth(all);
    if (width >= all) {
      return [for (final w in own) w + (width - all) / own.length];
    }
    final free = _row.beside * own.length;
    return all <= free || width <= free
        ? [for (final w in own) w * width / all]
        : [
            for (final w in own)
              _row.beside + (w - _row.beside) * (width - free) / (all - free),
          ];
  }

  double _high(List<double> widths) {
    var high = _row.least, i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      high = math.max(high, child.getMaxIntrinsicHeight(widths[i++]));
    }
    return high;
  }

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _own().fold(0, (sum, w) => sum + w);

  @override
  double computeMinIntrinsicWidth(double height) {
    var wide = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      wide += math.max(child.getMinIntrinsicWidth(height), _row.least);
    }
    return wide;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _high(_widths(BoxConstraints(maxWidth: width)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = _widths(constraints);
    return constraints.constrain(
      Size(widths.fold(0, (sum, w) => sum + w), _high(widths)),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => firstChild?.getDryBaseline(
    BoxConstraints.tightFor(
      width: _widths(constraints).first,
      height: getDryLayout(constraints).height,
    ),
    baseline,
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    final widths = _widths(constraints);
    size = constraints.constrain(
      Size(widths.fold(0, (sum, w) => sum + w), _high(widths)),
    );
    final right = _way == TextDirection.rtl;
    var x = right ? size.width : 0.0, i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final wide = widths[i++];
      child.layout(BoxConstraints.tightFor(width: wide, height: size.height));
      if (right) x -= wide;
      (child.parentData! as _MacRowData).offset = Offset(x, 0);
      if (!right) x += wide;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas, on = _row.on, held = _row.held.value;
    final places = [
      for (var child = firstChild; child != null; child = childAfter(child))
        (child.parentData! as _MacRowData).offset + offset &
            Size(child.size.width, size.height),
    ];
    // A line where the place at [i] begins, [edge] from the row's edges.
    void stroke(int i, double edge, Color color) {
      final at = places[i], x = _way == TextDirection.rtl ? at.right : at.left;
      canvas.drawRect(
        Rect.fromLTRB(x - .5, at.top + edge, x + .5, at.bottom - edge),
        Paint()..color = color,
      );
    }

    RRect capsule(Rect box) =>
        RRect.fromRectAndRadius(box, Radius.circular(size.height / 2));
    for (var i = 0; i < places.length; i++) {
      if (!on[i]) {
        if (i == held) {
          canvas.drawRRect(capsule(places[i]), Paint()..color = _row.shade.off);
        } else if (i > 0 && !on[i - 1] && i - 1 != held) {
          stroke(i, macLineEdge, _row.line);
        }
        continue;
      }
      final from = i;
      while (i + 1 < places.length && on[i + 1]) {
        i++;
      }
      final mark = capsule(places[from].expandToInclude(places[i]));
      canvas.drawRRect(mark, Paint()..color = _row.fill);
      if (held case final held? when held >= from && held <= i) {
        canvas
          ..save()
          ..clipRect(places[held])
          ..drawRRect(mark, Paint()..color = _row.shade.on)
          ..restore();
      }
      for (var k = from + 1; k <= i; k++) {
        stroke(k, 0, _row.between);
      }
    }
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
