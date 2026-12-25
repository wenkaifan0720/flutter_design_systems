import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawRating;

import 'faint.dart';
import 'glass.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// A rating of plain stars, with no glass: those chosen are filled in the accent, the rest are an outline in ink, and [labels] can name the value
/// under them. A finger on a star makes it a little larger, and that is all; with a Mac's sizes ([GlassSizes]) nothing but the value changes.
///
/// A tap sets the star tapped, a drag sweeps across, and the arrows step it (a single tab stop, the ring round the stars); a screen reader hears
/// a slider, "Rating, 3 of 5". [readOnly] shows a value such as an average of 3.7, part of a star filled.
///
/// ```dart
/// GlassRating(
///   value: stars,
///   onChanged: (value) => setState(() => stars = value),
///   labels: const ['Poor', 'Fair', 'Good', 'Very good', 'Excellent'],
/// )
/// ```
class GlassRating extends StatelessWidget {
  /// Creates a rating showing [value].
  const GlassRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.labels,
    this.size,
    this.color,
    this.brightness,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  }) : assert(count > 0),
       assert(value >= 0 && value <= count),
       assert(labels == null || labels.length == count);

  /// How many stars are filled, from 0 to [count]; any fraction shows.
  final double value;

  /// Called with each value set, a drag's as it goes. It is faint and doesn't answer when null.
  final ValueChanged<double>? onChanged;

  /// How many stars.
  final int count;

  /// Whether a value can end in a half star.
  final bool allowHalf;

  /// Whether it only shows [value]: no input and no tab stop, and a screen reader hears a value, not something that can't be used.
  final bool readOnly;

  /// What each value is called, from one star up, shown under the stars; none when null.
  final List<String>? labels;

  /// How large a star is, 24 when null and 16 with a Mac's sizes ([GlassSizes]). Each has room round it for a finger or a pointer.
  final double? size;

  /// The colour of the stars chosen; the page's accent ([GlassScope.accentOf]) when null.
  final Color? color;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// Called with the value as a change begins: a press, a drag, a key.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value as a change ends.
  final ValueChanged<double>? onChangeEnd;

  /// What a screen reader calls it; "Rating" when null.
  final String? semanticLabel;

  /// How a screen reader says a value; "3 of 5" when null.
  final String Function(double value)? semanticFormatterCallback;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl,
        desk = GlassSizes.isDesktopOf(context),
        grows = !desk && Moves.of(context) == Moves.all,
        size = this.size ?? (desk ? 16.0 : 24.0);
    return _WhilePressed(
      builder: (context, down) => TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) {
          final ink = _ink.at(dark, strong),
              chosen = color ?? GlassScope.accentOf(context),
              line = ink.withValues(alpha: lerpDouble(.42, .7, strong));
          // The ring follows the stars' states, which the stars are told as they are built, just before they are laid out.
          var ring = false;
          final stars = RawRating(
            value: value,
            onChanged: onChanged,
            itemCount: count,
            allowHalf: allowHalf,
            readOnly: readOnly,
            onChangeStart: onChangeStart,
            onChangeEnd: onChangeEnd,
            semanticLabel: semanticLabel,
            semanticFormatterCallback: semanticFormatterCallback,
            focusNode: focusNode,
            autofocus: autofocus,
            itemBuilder: (context, item) {
              ring = item.states.contains(WidgetState.focused);
              // What a pointer over it would set. A Mac's shows that once it is pressed, as if set, and nothing before.
              final asks = item.isPreview && !desk,
                  kept = (value - item.index).clamp(0.0, 1.0),
                  at = item.isPreview && desk && !down ? kept : item.fill;
              return SizedBox(
                width: size + (desk ? 4 : 28),
                height: math.max(desk ? 24 : 44, size + (desk ? 4 : 12)),
                child: Center(
                  child: AnimatedScale(
                    // The finger's star, a little larger; quietly, and not where less is to move.
                    scale: grows && item.states.contains(WidgetState.pressed)
                        ? 1.15
                        : 1,
                    duration: grows
                        ? const Duration(milliseconds: 120)
                        : Duration.zero,
                    curve: Curves.easeOut,
                    child: CustomPaint(
                      size: Size.square(size),
                      // Where a pointer would set it: what stays chosen as it is, what it would add half as strong, what it would take away an outline.
                      painter: _Star(
                        asks ? math.min(at, kept) : at,
                        at,
                        chosen,
                        line,
                        rtl,
                      ),
                    ),
                  ),
                ),
              );
            },
            layoutBuilder: (context, items) => Ring(
              shown: ring,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: items),
              ),
            ),
          );
          final off = onChanged == null && !readOnly, named = labels;
          if (named == null) return Faint(off: off, child: stars);
          final at = math.max(value.round(), value > 0 ? 1 : 0) - 1;
          return Faint(
            off: off,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                stars,
                SizedBox(height: desk ? 4 : 8),
                // A screen reader hears the value from the stars.
                ExcludeSemantics(
                  child: Text(
                    at < 0 ? ' ' : named[at],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Sizes.of(context).body,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: ink,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null));
  }
}

// Builds again as a mouse goes down on it and lets go.
class _WhilePressed extends StatefulWidget {
  const _WhilePressed({required this.builder});

  final Widget Function(BuildContext context, bool down) builder;

  @override
  State<_WhilePressed> createState() => _WhilePressedState();
}

class _WhilePressedState extends State<_WhilePressed> {
  bool _down = false;

  void _set(bool down) {
    if (down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) => _set(isMouse(e.kind)),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: widget.builder(context, _down),
  );
}

// A star with rounded points: filled from the reading start as far as [fill] goes, half as strong on to [more], an outline beyond.
class _Star extends CustomPainter {
  const _Star(this.fill, this.more, this.color, this.line, this.rtl);

  final double fill, more;
  final Color color, line;
  final bool rtl;

  static Path path(Size size) {
    final c = size.center(Offset.zero),
        outer = size.shortestSide / 2 - .75,
        inner = outer * .48,
        path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner,
          a = -math.pi / 2 + i * math.pi / 5,
          at = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final star = path(size),
        edge = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round;
    if (more < 1) canvas.drawPath(star, edge..color = line);
    void up(double to, Color color) {
      if (to <= 0) return;
      canvas.save();
      if (to < 1) {
        final w = size.width;
        canvas.clipRect(
          rtl
              ? Rect.fromLTRB(w * (1 - to), -2, w + 2, size.height + 2)
              : Rect.fromLTRB(-2, -2, w * to, size.height + 2),
        );
      }
      canvas
        ..drawPath(star, Paint()..color = color)
        ..drawPath(star, edge..color = color)
        ..restore();
    }

    if (more > fill) up(more, color.withValues(alpha: color.a * .45));
    up(fill, color);
  }

  @override
  bool shouldRepaint(_Star old) =>
      old.fill != fill ||
      old.more != more ||
      old.color != color ||
      old.line != line ||
      old.rtl != rtl;
}
