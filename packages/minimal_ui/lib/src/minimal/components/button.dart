import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/button_paint.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';

/// The visual treatment of a [MinimalButton].
enum MinimalButtonVariant {
  /// The primary fill: the one thing to act on.
  primary,

  /// The bordered neutral: everything beside it.
  secondary,

  /// Bare colour: the quiet action.
  ghost,

  /// The destructive fill: an action that deletes or cannot be undone.
  destructive,
}

/// A [MinimalButton]'s height: 28, 32 (the default) or 40.
enum MinimalButtonSize {
  /// 28 px.
  small,

  /// 32 px, the default.
  medium,

  /// 40 px.
  large,
}

/// An action button with an optional icon or leading widget.
///
/// Choose [variant] for the action's role and [size] for its height. Touch
/// targets are at least the minimum tap target in force (40 px at a finger, 24 at a
/// pointer). [style] overrides the variant's component theme.
///
/// Set [busy] while work is in progress. The button shows a spinner and
/// ignores further presses. Give it a [child] that says the operation.
///
/// ```dart
/// MinimalButton(onPressed: create, child: const Text('Create habit'))
/// ```
class MinimalButton extends StatelessWidget {
  /// A button showing [child], led by [icon].
  const MinimalButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = MinimalButtonVariant.primary,
    this.size = MinimalButtonSize.medium,
    this.icon,
    this.expand = false,
    this.busy = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// What it says: a [Text] is drawn as a Minimal label (capitals on the
  /// surface's middle, two lines at most); any other widget (a row of an avatar
  /// and a name, a figure) takes the label's style and colour through
  /// [DefaultTextStyle] and [IconTheme]. Give one that says nothing a
  /// [Semantics] label.
  final Widget child;

  /// Its press; null disables it.
  final VoidCallback? onPressed;

  /// Its register: primary, secondary, ghost or danger.
  final MinimalButtonVariant variant;

  /// Its size: sm, md or lg.
  final MinimalButtonSize size;

  /// What leads the label: an [Icon] is drawn at the theme's stroke in the
  /// label's colour; any other widget (a key cap, a count) as given.
  final Widget? icon;

  /// Fill the available width (a sheet's sole action, a sticky footer).
  final bool expand;

  /// Whether its action is under way: a spinner leads the label, and the
  /// button takes no presses without dimming.
  final bool busy;

  /// This button's style, over its variant's component theme.
  /// It reads `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  /// {@template minimal.focusNode}
  /// Its focus node, for a caller that moves focus to it; null keeps one
  /// of its own.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template minimal.autofocus}
  /// Whether it takes keyboard focus when it first appears.
  /// {@endtemplate}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final paint = MinimalButtonPaint.of(
      context,
      tone: switch (variant) {
        MinimalButtonVariant.primary => MinimalButtonTone.primary,
        MinimalButtonVariant.secondary => MinimalButtonTone.secondary,
        MinimalButtonVariant.ghost => MinimalButtonTone.ghost,
        MinimalButtonVariant.destructive => MinimalButtonTone.destructive,
      },
      scale: switch (size) {
        MinimalButtonSize.small => MinimalButtonScale.small,
        MinimalButtonSize.medium => MinimalButtonScale.medium,
        MinimalButtonSize.large => MinimalButtonScale.large,
      },
      style: style,
    );
    final rest = onPressed == null && !busy
        ? RawStyleOf(paint.layers, const {WidgetState.disabled})
        : paint.rest;
    final (bg, fg) = paint.colors(rest);
    Widget face(BuildContext context, Set<WidgetState> states) => paint.box(
      context,
      states,
      expand: expand,
      content: (so, ink) => _face(so, ink, paint.iconSize, paint.type),
    );

    // Busy, the face keeps its resting strength (no dimming: busy is not
    // disabled) and takes no presses; a screen reader hears an unavailable
    // button saying what is under way.
    final Widget button = busy
        ? Semantics(
            container: true,
            button: true,
            enabled: false,
            liveRegion: true,
            child: Builder(builder: (context) => face(context, const {})),
          )
        : MinimalPressable(
            focusNode: focusNode,
            autofocus: autofocus,
            onPressed: onPressed,
            // A button with no action IS disabled — MinimalPressable does not
            // infer that, so the register is stated here.
            enabled: onPressed != null,
            style: rest.press,
            shape: rest.outline(t, RawCorner.small),
            backgroundColor: bg,
            foregroundColor: fg,
            builder: face,
          );
    // Filling its column on a phone; from the compact width up an expanded
    // button stops at a control's measure, and any other keeps the width of
    // its words whatever stretches it.
    return expand
        ? MinimalLayout.capControl(context, button)
        : MinimalLayout.holdWidth(context, button);
  }

  Widget _face(RawStyleOf so, Color fg, double iconSize, TextStyle type) => Row(
    mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      // Busy, the spinner takes the glyph's seat, in the label's ink.
      if (busy) ...[
        _BusyMark(size: so.iconSize ?? iconSize, ink: fg),
        const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
      ] else if (icon case final icon?) ...[
        if (icon is Icon)
          minimalGlyph(icon, size: so.iconSize ?? iconSize, color: fg)
        else
          icon,
        const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
      ],
      // An action's meaning is primary content: two lines are cheaper
      // than an ambiguous ellipsis, and the min-height lets the control
      // grow without shrinking its hit target.
      Flexible(
        child: switch (child) {
          final Text words => minimalCapLabel(
            minimalText(
              words,
              style: so.text(type, fg),
              maxLines: 2,
              softWrap: true,
              textAlign: TextAlign.center,
            ),
          ),
          final other => DefaultTextStyle.merge(
            style: so.text(type, fg),
            textAlign: TextAlign.center,
            child: IconTheme.merge(
              data: IconThemeData(color: fg, size: so.iconSize ?? iconSize),
              child: other,
            ),
          ),
        },
      ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        EnumProperty<MinimalButtonVariant>(
          'variant',
          variant,
          defaultValue: MinimalButtonVariant.primary,
        ),
      )
      ..add(
        EnumProperty<MinimalButtonSize>(
          'size',
          size,
          defaultValue: MinimalButtonSize.medium,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A busy button's icon-sized spinner. It stays still under reduced motion.
class _BusyMark extends StatefulWidget {
  const _BusyMark({required this.size, required this.ink});

  final double size;
  final Color ink;

  @override
  State<_BusyMark> createState() => _BusyMarkState();
}

class _BusyMarkState extends State<_BusyMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  // Run from build: iOS's Reduce Motion arrives as a build, not as a
  // change of dependencies.
  void _run() {
    if (context.minimalStill) {
      if (_turn.isAnimating || _turn.value != 0) {
        _turn
          ..stop()
          ..value = 0;
      }
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _run();
    return SizedBox.square(
      dimension: widget.size,
      child: RotationTransition(
        turns: _turn,
        child: CustomPaint(painter: _BusyPainter(widget.ink)),
      ),
    );
  }
}

class _BusyPainter extends CustomPainter {
  const _BusyPainter(this.ink);

  final Color ink;

  /// The ring's stroke, a glyph's.
  static const double _stroke = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    // Inset like a glyph's drawing inside its box.
    final rect = (Offset.zero & size).deflate(_stroke / 2 + 1);
    Paint line(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      line(ink.withValues(alpha: 0.3)),
    );
    canvas.drawArc(rect, -math.pi / 2, math.pi / 2, false, line(ink));
  }

  @override
  bool shouldRepaint(_BusyPainter old) => old.ink != ink;
}
