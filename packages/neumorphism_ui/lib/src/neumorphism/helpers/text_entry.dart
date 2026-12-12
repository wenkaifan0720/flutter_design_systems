// The one way Neumorphism uses Flutter's TextField. The look draws the box (its groove, fill, ring, side air and a
// minimum height, the control's), and the editable inside it is bare: exactly its lines tall, placed by alignment. A
// line then stands where the look put it under any configuration: the platform's density, Material 2 or 3, larger
// text, or an app's own InputDecorationTheme between the look and the field. The bare decoration is each field file's
// own (_bareDecoration), so no Material type stands in the look's API.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// [style] as a field's text and hint both take it: even leading, so a line's box is centred on its glyphs.
TextStyle neumorphicEntryStyle(TextStyle style) =>
    style.copyWith(leadingDistribution: TextLeadingDistribution.even);

/// The height one line of [style] takes at the text scale in [context]: the look's styles set a line height, so a
/// line's box is its scaled size times its height.
double neumorphicLineHeight(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
    (style.height ?? 1);

/// A control's [height] at the reader's text size, taller by as much as a field beside it (its line with 8 px of well
/// above and below): so a field, a button and a split button in one row stay one height.
double neumorphicGrownHeight(BuildContext context, double height) {
  final t = NeumorphicTheme.of(context);
  final field = neumorphicLineHeight(context, t.textTheme.body) + 16;
  return height + math.max(0.0, field - t.density.height(48));
}

/// A glyph of [size] that stands beside text grows with them, up to half again: at twice the text a button's 18 px
/// glyph would stand small and lost beside its text.
double neumorphicGlyphBeside(BuildContext context, double size) =>
    size * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.5);

/// Where a bare editable [child] sits in the look's box: a band [height] tall (the box's control height) with one
/// line centred in it by alignment, or, for [lines] > 1, the first line standing where one line does, (height -
/// [line]) / 2 from the top. A press anywhere in the band off the text focuses [focusNode], so the target is the
/// band, not the line; the band is also the field's one semantics node, named [label].
class NeumorphicEntrySeat extends StatelessWidget {
  /// Seats [child], which is lines tall, in a band [height] tall.
  const NeumorphicEntrySeat({
    super.key,
    required this.height,
    required this.focusNode,
    required this.child,
    this.line = 0,
    this.lines = 1,
    this.enabled = true,
    this.label,
    this.maxLength,
    this.node = true,
    this.expanded,
  });

  /// Whether the band is the field's semantics node. A one-line field whose node is its reach round the whole box
  /// (NeumorphicReach) says false.
  final bool node;

  /// Whether the list the field opens is showing, said on its node; null for a field that opens none.
  final bool? expanded;

  /// The box's control height.
  final double height;

  /// The height of one line of the field's text, for [lines] > 1.
  final double line;

  /// How many lines the editable shows.
  final int lines;

  /// The editable's focus, given on a press off the text.
  final FocusNode focusNode;

  /// Whether a press focuses it.
  final bool enabled;

  /// The field's spoken name.
  final String? label;

  /// The most characters it takes, told to a screen reader.
  final int? maxLength;

  /// The bare editable.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final placed = lines > 1
        ? Padding(
            padding: EdgeInsets.symmetric(
              vertical: math.max(0.0, (height - line) / 2),
            ),
            child: child,
          )
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: child,
            ),
          );
    final band = _SeatMark(
      middle: lines == 1,
      child: Stack(
        children: [
          // Behind the editable, so a press on the text is the text's (its caret, its selection) and only a press off
          // it lands here.
          Positioned.fill(
            child: _SeatFill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: enabled ? focusNode.requestFocus : null,
              ),
            ),
          ),
          placed,
        ],
      ),
    );
    if (!node) return band;
    return Semantics(
      container: true,
      label: label,
      expanded: expanded,
      maxValueLength: maxLength,
      child: band,
    );
  }
}

/// A field's box whose every press reaches its text, as Material's TextField takes one anywhere in its decoration. A
/// press that lands on nothing that answers it (the box's side space, a glyph beside the text, the gap before a key)
/// goes to the nearest point of the seat inside ([NeumorphicEntrySeat]) at the press's own height, or for one line at
/// its middle: it focuses the field and the caret lands at the nearest character. A key in the box keeps its own
/// presses.
class NeumorphicEntryReach extends SingleChildRenderObjectWidget {
  /// Takes every press in [child], a field's box, to its seat.
  const NeumorphicEntryReach({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEntryReach();
}

class _RenderEntryReach extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    // A press on something that answers presses (the words, a key in the box) is its own. The seat's own ground
    // only focuses, so a press there goes on to the words too, and its caret lands at the nearest character.
    final probe = BoxHitTestResult();
    if (super.hitTest(probe, position: position) &&
        probe.path.any(
          (e) =>
              e.target is RenderPointerListener &&
              (e.target as RenderObject).parent is! _RenderSeatFill,
        )) {
      return super.hitTest(result, position: position);
    }
    final seat = _seat(child);
    final inverse = seat == null
        ? null
        : Matrix4.tryInvert(seat.getTransformTo(this));
    if (seat == null || inverse == null || !seat.hasSize) {
      return super.hitTest(result, position: position);
    }
    final local = MatrixUtils.transformPoint(inverse, position);
    final s = seat.size;
    final point = Offset(
      local.dx.clamp(.5, math.max(.5, s.width - .5)),
      seat.middle
          ? s.height / 2
          : local.dy.clamp(.5, math.max(.5, s.height - .5)),
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(point),
      position: point,
      hitTest: (result, _) => seat.hitTest(result, position: point),
    );
  }

  static _RenderSeatMark? _seat(RenderObject? node) {
    if (node == null) return null;
    if (node is _RenderSeatMark) return node;
    _RenderSeatMark? found;
    node.visitChildren((child) => found ??= _seat(child));
    return found;
  }
}

/// Marks a seat's band for the box's reach round it.
class _SeatMark extends SingleChildRenderObjectWidget {
  const _SeatMark({required this.middle, super.child});

  /// Whether a press is taken to the band's middle (one line) rather than its own height.
  final bool middle;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSeatMark(middle);

  @override
  void updateRenderObject(BuildContext context, _RenderSeatMark renderObject) =>
      renderObject.middle = middle;
}

class _RenderSeatMark extends RenderProxyBox {
  _RenderSeatMark(this.middle);
  bool middle;
}

/// The seat's background: a press on it, off the text, focuses the field. The box's reach looks past it to the text.
class _SeatFill extends SingleChildRenderObjectWidget {
  const _SeatFill({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSeatFill();
}

class _RenderSeatFill extends RenderProxyBox {}
