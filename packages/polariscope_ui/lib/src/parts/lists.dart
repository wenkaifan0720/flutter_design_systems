import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';

/// A row of a list, with a title and, if you give them, a second line and
/// something at each end.
///
/// With [onTap] it can be pressed. It is made for a [PolariscopeListGroup] or a
/// [PolariscopeCard].
///
/// {@category Containers}
class PolariscopeListTile extends StatelessWidget {
  /// A row with [title].
  const PolariscopeListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.focusNode,
    this.style,
  });

  /// The title.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// Something before the title, such as an icon or an avatar.
  final Widget? leading;

  /// Something after the title, such as a value, an arrow or a switch.
  ///
  /// A control here has its own press, also in a row with [onTap].
  final Widget? trailing;

  /// Called when pressed; null for a row that can't be pressed.
  final VoidCallback? onTap;

  /// Whether it is the selected row.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PolariscopeThemeData.listRowStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `mouseCursor`,
  /// `borderRadius`, `padding` and `minimumSize`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the selected row.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).listRowStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ground = groundOf(context);
    final layers = [style, theme.listRowStyle];
    Widget body(Set<WidgetState> states) {
      final look = RawStyleOf(layers, states);
      final off = !enabled;
      final printed = selected && !off;
      // Keyboard focus: the row's box takes the tint plate's colour, as a
      // focused item on a plate does; a printed row keeps its print over it.
      final tint = focusedIn(states) && !off
          ? polariscopeTintedFace(ground, opticsOf(context), 1)
          : null;
      final ink = off ? c.inkFaint : (printed ? c.onKey : c.ink);
      final soft = printed
          ? c.onKey.withValues(alpha: kPrintedSoft)
          : c.inkSoft;
      final sub = subtitle;
      final end = trailing;
      Widget row = Relief(
        ground: printed ? c.key : (tint ?? ground),
        printed: printed,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: heightOf(context, look, sub == null ? 52 : 64),
          ),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                theme.density.padding(
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
            child: IconTheme.merge(
              data: IconThemeData(color: off ? c.inkFaint : soft, size: 20),
              // A trailing value takes what it needs up to two fifths of
              // the row, then wraps: at large text the row grows rather
              // than overflow. On a row too narrow for the text's size, it
              // goes under the title instead, so neither breaks mid-word.
              child: Builder(
                builder: (context) {
                  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                  return _TileRow(
                    under: 220 * scale,
                    textDirection: Directionality.of(context),
                    leading: leading == null
                        ? null
                        : AppContent.orWords(leading!),
                    main: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        relieved(
                          title,
                          theme.textTheme.body.copyWith(
                            color: ink,
                            fontVariations: const [FontVariation.weight(520)],
                          ),
                          maxLines: 2,
                        ),
                        if (sub != null)
                          relieved(
                            sub,
                            theme.textTheme.small.copyWith(
                              color: off ? c.inkFaint : soft,
                            ),
                            maxLines: 2,
                          ),
                      ],
                    ),
                    value: end == null
                        ? null
                        : relieved(
                            AppContent.orWords(end),
                            theme.textTheme.body.copyWith(color: soft),
                            maxLines: 2,
                          ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      // The row is plastic of its own, kept inside the rims of a list
      // group round it: loaded under the pointer, tinted for the keyboard,
      // printed when chosen.
      return MouldedItem(
        states: off ? {...states, WidgetState.disabled} : states,
        selected: printed,
        // Its plastic keeps 3 inside the row's box ([MouldedItem.inset]) and has
        // nine fourteenths of a key's corner: 9, with the look's own shapes.
        radius: radiusOf(
          look,
          3 + theme.shapes.control * 9 / 14,
          Directionality.of(context),
        ),
        child: row,
      );
    }

    final tap = onTap;
    if (tap == null) return body(const {});
    return RawButton(
      onPressed: enabled ? tap : null,
      focusNode: focusNode,
      selected: selected,
      semanticSelected: selected ? true : null,
      // A control at the row's end (its menu, a switch) keeps a node of its
      // own, which a screen reader reaches apart from the row; the row's
      // words still name the row.
      mergeSemantics: trailing == null,
      mouseCursor: cursorOf(layers),
      builder: (context, states, _) => body(states),
    );
  }
}

enum _TileSlot { leading, main, value }

/// The layout of a row: [leading], [main] and [value]. In a row narrower than
/// [under] the value is below the text.
class _TileRow
    extends SlottedMultiChildRenderObjectWidget<_TileSlot, RenderBox> {
  const _TileRow({
    required this.under,
    required this.textDirection,
    required this.leading,
    required this.main,
    required this.value,
  });

  final double under;
  final TextDirection textDirection;
  final Widget? leading;
  final Widget main;
  final Widget? value;

  @override
  Iterable<_TileSlot> get slots => _TileSlot.values;

  @override
  Widget? childForSlot(_TileSlot slot) => switch (slot) {
    _TileSlot.leading => leading,
    _TileSlot.main => main,
    _TileSlot.value => value,
  };

  @override
  _RenderTileRow createRenderObject(BuildContext context) =>
      _RenderTileRow(under, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderTileRow renderObject) {
    renderObject
      ..under = under
      ..textDirection = textDirection;
  }
}

class _RenderTileRow extends RenderBox
    with SlottedContainerRenderObjectMixin<_TileSlot, RenderBox> {
  _RenderTileRow(this._under, this._textDirection);

  static const double _leadGap = 14, _sideGap = 12, _underGap = 4;

  double get under => _under;
  double _under;
  set under(double value) {
    if (value == _under) return;
    _under = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _lead => childForSlot(_TileSlot.leading);
  RenderBox get _main => childForSlot(_TileSlot.main)!;
  RenderBox? get _value => childForSlot(_TileSlot.value);

  @override
  Iterable<RenderBox> get children => [
    ?_lead,
    ?childForSlot(_TileSlot.main),
    ?_value,
  ];

  /// A value up to this width, such as an icon, always stays at the end of the
  /// row.
  static const double _kMark = 48;

  bool _isMark(RenderBox value) =>
      value.getMaxIntrinsicWidth(double.infinity) <= _kMark;

  bool _isUnder(double width) {
    final value = _value;
    return value != null && width < _under && !_isMark(value);
  }

  double _leadExtent(double Function(RenderBox) width) {
    final lead = _lead;
    return lead == null ? 0 : width(lead) + _leadGap;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final lead = _leadExtent((b) => b.getMinIntrinsicWidth(height));
    final main = _main.getMinIntrinsicWidth(height);
    final value = _value?.getMinIntrinsicWidth(height);
    if (value == null) return lead + main;
    if (_isMark(_value!)) return lead + main + _sideGap + value;
    // Under [under] the value goes under the words; from there on it stands
    // beside them, in at most two fifths of the row.
    final stacked = lead + math.max(main, value);
    if (stacked < under) return stacked;
    return math.max(lead + main + _sideGap + value, value / 0.4);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final value = _value;
    return _leadExtent((b) => b.getMaxIntrinsicWidth(height)) +
        _main.getMaxIntrinsicWidth(height) +
        (value == null ? 0 : _sideGap + value.getMaxIntrinsicWidth(height));
  }

  /// The sizes of what is in a row of [width], and whether the value is below
  /// the text.
  ({Size lead, Size main, Size value, bool isUnder}) _sizes(
    double width,
    Size Function(RenderBox child, BoxConstraints constraints) size,
  ) {
    final lead = _lead == null
        ? Size.zero
        : size(_lead!, BoxConstraints(maxWidth: width));
    final body = math.max(
      0.0,
      width - (_lead == null ? 0 : lead.width + _leadGap),
    );
    final isUnder = _isUnder(width);
    final value = _value;
    if (value == null) {
      return (
        lead: lead,
        main: size(_main, BoxConstraints.tightFor(width: body)),
        value: Size.zero,
        isUnder: false,
      );
    }
    if (isUnder) {
      return (
        lead: lead,
        main: size(_main, BoxConstraints.tightFor(width: body)),
        value: size(value, BoxConstraints(maxWidth: body)),
        isUnder: true,
      );
    }
    final v = size(value, BoxConstraints(maxWidth: width * 0.4));
    return (
      lead: lead,
      main: size(
        _main,
        BoxConstraints.tightFor(
          width: math.max(0.0, body - _sideGap - v.width),
        ),
      ),
      value: v,
      isUnder: false,
    );
  }

  double _height(({Size lead, Size main, Size value, bool isUnder}) s) =>
      math.max(
        s.lead.height,
        s.isUnder
            ? s.main.height + _underGap + s.value.height
            : math.max(s.main.height, s.value.height),
      );

  double _width(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth
      : constraints.constrainWidth(getMaxIntrinsicWidth(double.infinity));

  Size _dry(RenderBox child, BoxConstraints constraints) =>
      child.getDryLayout(constraints);

  // Asked at an unbounded width, a row stands at its widest.
  double _finite(double width) =>
      width.isFinite ? width : getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(_sizes(_finite(width), _dry));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(_sizes(_finite(width), _dry));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = _width(constraints);
    return constraints.constrain(Size(width, _height(_sizes(width, _dry))));
  }

  // The words' top in a row [height] tall.
  double _mainTop(
    ({Size lead, Size main, Size value, bool isUnder}) s,
    double height,
  ) => s.isUnder
      ? (height - (s.main.height + _underGap + s.value.height)) / 2
      : (height - s.main.height) / 2;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final width = _width(constraints);
    final s = _sizes(width, _dry);
    final main = _main.getDryBaseline(
      BoxConstraints.tightFor(width: s.main.width),
      baseline,
    );
    if (main == null) return null;
    final height = constraints.constrain(Size(width, _height(s))).height;
    return main + _mainTop(s, height);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final main = _main.getDistanceToActualBaseline(baseline);
    return main == null
        ? null
        : main + (_main.parentData! as BoxParentData).offset.dy;
  }

  @override
  void performLayout() {
    final width = _width(constraints);
    final s = _sizes(width, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    });
    final height = _height(s);
    size = constraints.constrain(Size(width, height));
    final rtl = textDirection == TextDirection.rtl;
    void place(RenderBox child, double start, double top) {
      (child.parentData! as BoxParentData).offset = Offset(
        rtl ? size.width - start - child.size.width : start,
        top,
      );
    }

    final lead = _lead;
    if (lead != null) place(lead, 0, (size.height - s.lead.height) / 2);
    final body = lead == null ? 0.0 : s.lead.width + _leadGap;
    final value = _value;
    if (s.isUnder && value != null) {
      final top = _mainTop(s, size.height);
      place(_main, body, top);
      place(value, body, top + s.main.height + _underGap);
    } else {
      place(_main, body, _mainTop(s, size.height));
      if (value != null) {
        place(
          value,
          size.width - s.value.width,
          (size.height - s.value.height) / 2,
        );
      }
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

/// A thin line, such as between two rows.
///
/// {@category Containers}
class PolariscopeDivider extends StatelessWidget {
  /// A line.
  const PolariscopeDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  });

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// Its style, over [PolariscopeThemeData.dividerStyle].
  ///
  /// Uses `sideColor`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).dividerStyle,
  ], _build);

  Widget _build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: PolariscopeTheme.of(context).colors.rule),
    ),
  );
}

/// A progress bar. Without a [value] it shows that work is under way.
///
/// {@category Feedback}
class PolariscopeProgressBar extends StatefulWidget {
  /// A bar at [value]; without one it shows that work is under way.
  const PolariscopeProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.progressStyle].
  ///
  /// Uses `backgroundColor`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the filled part.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<PolariscopeProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PolariscopeProgressBar old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final busy = widget.value == null && !rawReduceMotionOf(context);
    if (busy && !_sweep.isAnimating) {
      _sweep.repeat();
    } else if (!busy && _sweep.isAnimating) {
      _sweep.stop();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    PolariscopeTheme.of(context).progressStyle,
  ], _build);

  Widget _build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      return LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: _sweep,
          builder: (context, _) {
            final w = constraints.maxWidth;
            const h = 12.0;
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final f = details.fraction;
            final double head;
            final double tail;
            if (f != null) {
              tail = 0;
              head = (w - 12) * f.clamp(0.0, 1.0) + 6;
            } else {
              final t = _sweep.isAnimating ? _sweep.value : 0.5;
              head = 6 + (w - 12) * t;
              tail = (head - w * 0.3).clamp(0.0, w);
            }
            double x(double a) => rtl ? w - a : a;
            return SizedBox(
              width: w,
              height: h,
              child: Moulding(
                kind: PolariscopeProgressBar,
                mould: Mould(
                  ground: groundOf(context),
                  radius: h / 2,
                  residual: 0.8,
                ),
                child: CustomPaint(
                  painter: _BarPainter(
                    from: x(tail),
                    to: x(head),
                    color: c.key,
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.from, required this.to, required this.color});

  final double from;
  final double to;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final a = from < to ? from : to;
    final b = from < to ? to : from;
    canvas.drawRRect(
      RRect.fromLTRBR(a + 3, y - 1.5, b, y + 1.5, const Radius.circular(1.5)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.from != from || old.to != to || old.color != color;
}
