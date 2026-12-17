import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import '../material/merge.dart';

/// A row of a list on a plate: leading, a title over a subtitle, trailing.
/// With [onTap] it presses, loading the plate where it is touched; the rows
/// are not moulded on their own, so the stress runs on across the plate.
/// The [selected] row is printed, as every chosen item is.
///
/// {@category Containers}
class PolariscopeListTile extends StatelessWidget {
  /// A row reading [title].
  const PolariscopeListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
  });

  /// Its title.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// Before the title: an icon, an avatar.
  final Widget? leading;

  /// After the title: a value, a chevron, a switch.
  final Widget? trailing;

  /// What a press does; null: a row that does not press.
  final VoidCallback? onTap;

  /// Whether it is the chosen row.
  final bool selected;

  /// Whether it takes presses.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ground = groundOf(context);
    Widget body(Set<WidgetState> states) {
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
          constraints: BoxConstraints(minHeight: sub == null ? 52 : 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                    leading: leading,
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
                            end,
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
        radius: 12,
        child: row,
      );
    }

    final tap = onTap;
    if (tap == null) return body(const {});
    return RawButton(
      onPressed: enabled ? tap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      builder: (context, states, _) => body(states),
    );
  }
}

enum _TileSlot { leading, main, value }

/// A tile's row: [leading], the [main] words, and a [value] after them that
/// takes what it needs up to two fifths of the row, at the row's end. On a row narrower than [under] the value goes under the words
/// instead, so neither breaks mid-word. Laid out by hand, rather than by a
/// layout builder, so a tile can be measured.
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

  /// A value no wider than this (a chevron, an icon) keeps to the row's end
  /// on any row; only words go under the title.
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

  /// The sizes of the row's parts on a row [width] wide: the leading's, the
  /// words', the value's, and whether the value goes under.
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

/// A hairline between rows.
///
/// {@category Containers}
class PolariscopeDivider extends StatelessWidget {
  /// A line [indent] in from the start.
  const PolariscopeDivider({super.key, this.indent = 0, this.endIndent = 0});

  /// How far in from the start it begins.
  final double indent;

  /// How far in from the end it stops.
  final double endIndent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: PolariscopeTheme.of(context).colors.rule),
    ),
  );
}

/// A progress bar: a thin strip of plastic, the done part printed in the key
/// ink. With no [value] a short length sweeps along (still, with Reduce
/// Motion).
///
/// {@category Feedback}
class PolariscopeProgressBar extends StatefulWidget {
  /// A bar at [value] from 0 to 1, or busy with none.
  const PolariscopeProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.merge,
  });

  /// How much is done, 0 to 1; null while unknown.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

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
    final busy =
        widget.value == null &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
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
  Widget build(BuildContext context) => RawProgress(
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
                merge: widget.merge,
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
