import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawTapTargets, RawWidgetsLocalizations;

import 'faint.dart';
import 'glass.dart';
import 'hover.dart';
import 'line.dart';
import 'reach.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

/// A word that labels something, on a capsule tinted with the accent, in the page's ink. With [onDeleted] a small cross at its end
/// removes it.
///
/// No glass: a tag lies on a plain surface among the words it goes with. Only the cross is a control: on a desktop a soft circle comes round it under a pointer,
/// darker in the light and lighter in the dark, pressed the circle and the capsule deepen, and while the cross has the keyboard its ring goes round
/// the whole tag. Enter, Space, Delete and Backspace remove it. A screen reader hears its words, then the cross as a button called [deleteLabel]. Lay
/// tags in a [Wrap], 8 points apart: those with a cross and those without are of one height, and a tap a little above or below the cross reaches it too.
///
/// ```dart
/// Wrap(
///   spacing: 8,
///   runSpacing: 8,
///   children: [
///     for (final tag in tags) GlassTag(label: Text(tag), onDeleted: () => setState(() => tags.remove(tag))),
///   ],
/// )
/// ```
class GlassTag extends StatefulWidget {
  /// Creates a tag reading [label].
  const GlassTag({
    super.key,
    required this.label,
    this.onDeleted,
    this.deleteLabel,
    this.enabled = true,
    this.color,
    this.brightness,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its words, usually a [Text] with no colour of its own. Too long for the room it has, it ends in an ellipsis.
  final Widget label;

  /// Called after a tap on its cross, or Enter, Space, Delete or Backspace while the cross has the keyboard; it has no cross when null.
  final VoidCallback? onDeleted;

  /// What a screen reader calls the cross; the word of the app's language when null.
  final String? deleteLabel;

  /// Whether it can be used: at half its strength when not, and its cross takes no press.
  final bool enabled;

  /// The colour of its tint; the page's accent ([GlassScope.accentOf]) when null.
  final Color? color;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The cross's focus node. {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassTag> createState() => _GlassTagState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _GlassTagState extends State<GlassTag>
    with TickerProviderStateMixin, Hovers {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    follow(states);
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  void _delete() {
    if (widget.enabled) widget.onDeleted?.call();
  }

  Widget _cross(double side, double dark, double strong, double press) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.backspace): _delete,
        const SingleActivator(LogicalKeyboardKey.delete): _delete,
      },
      child: RawButton(
        onPressed: widget.enabled ? widget.onDeleted : null,
        semanticLabel:
            widget.deleteLabel ??
            RawWidgetsLocalizations.of(context).tagInputDeleteLabel,
        excludeSemantics: true,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onStatesChanged: _changed,
        // It takes presses over the tag's whole height, to its end.
        builder: (context, states, _) => Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 4),
          child: AnimatedBuilder(
            animation: hover,
            builder: (context, _) => Container(
              width: side,
              height: side,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.alphaBlend(
                  pageInk(context)
                      .at(dark, strong)
                      .withValues(alpha: .1 * press),
                  pointed(dark, hover.value),
                ),
              ),
              child: CustomPaint(painter: _Cross(_second.at(dark, strong))),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calm = Moves.of(context) == Moves.none,
        deletes = widget.onDeleted != null;
    // On a Mac 18 high, words of 11: ours. With a cross and without it is as high as its words need, so that all in a row are alike.
    final desk = GlassSizes.isDesktopOf(context), side = desk ? 7.0 : 10.0;
    // The cross's circle is 18 points (14 on a Mac) and grows with the text up to half as much again. It is pressed from the tag's end to its words, and
    // over no less than the platform's input needs.
    final circle =
            (desk ? 14.0 : 18.0) *
            math.min(MediaQuery.textScalerOf(context).scale(1), 1.5),
        room = math.max(circle + 8, RawTapTargets.of(context).sizeOn().width);
    final tag = Semantics(
      container: true,
      child: Faint(
        off: !widget.enabled,
        child: TonesChange(
          brightness: widget.brightness,
          builder: (context, dark, strong) => Eased(
            to: _states.contains(WidgetState.pressed) ? 1 : 0,
            seconds: calm ? 0 : .1,
            curve: Curves.easeOut,
            builder: (context, press, _) {
              // The tint at 14 % on a light page and 26 % on a dark one, 6 % more while the cross is pressed.
              final fill = (widget.color ?? accentTone(context, dark, strong))
                  .withValues(alpha: .14 + .12 * dark + .06 * press);
              return Ring(
                shown: _states.contains(WidgetState.focused),
                shape: const GlassShape.capsule(),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    color: fill,
                  ),
                  child: Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          side,
                          desk ? 2 : 3,
                          deletes ? room : side,
                          desk ? 2 : 3,
                        ),
                        child: DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: Sizes.of(context).second,
                            height: desk ? 14 / 11 : null,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: pageInk(context).at(dark, strong),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: SystemLine.own(child: widget.label),
                        ),
                      ),
                      if (deletes)
                        PositionedDirectional(
                          top: 0,
                          bottom: 0,
                          end: 0,
                          width: room,
                          child: _cross(circle, dark, strong, press),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    return deletes ? EndReach(width: room, child: tag) : tag;
  }
}

class _Cross extends CustomPainter {
  const _Cross(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width * .22;
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.6 * size.width / 18
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(c + Offset(-r, -r), c + Offset(r, r), line)
      ..drawLine(c + Offset(r, -r), c + Offset(-r, r), line);
  }

  @override
  bool shouldRepaint(_Cross old) => old.color != color;
}
