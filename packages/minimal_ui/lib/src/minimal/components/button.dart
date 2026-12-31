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

/// What a [MinimalButton] is for.
enum MinimalButtonVariant {
  /// The accent colour, for the one main action.
  primary,

  /// A border, for the other actions.
  secondary,

  /// Only a label, for the least important action.
  ghost,

  /// Red, for an action that destroys something.
  destructive,
}

/// The height of a [MinimalButton] or a [MinimalIconButton], at
/// [MinimalDensity.standard].
enum MinimalButtonSize {
  /// 28 px.
  small,

  /// 32 px.
  medium,

  /// 40 px.
  large,
}

/// A button with a label and an optional [icon].
///
/// Use one primary button for the main action on a screen, and another
/// [variant] for the rest. While [busy], it shows a spinner and can't be
/// pressed.
///
/// ```dart
/// MinimalButton(onPressed: create, child: const Text('Create habit'))
/// ```
class MinimalButton extends StatelessWidget {
  /// A button with the label [child].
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

  /// The label, usually a [Text]. If it has no text, give it a [Semantics]
  /// label.
  final Widget child;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// What the button is for.
  final MinimalButtonVariant variant;

  /// Its height.
  final MinimalButtonSize size;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it fills the width, up to [MinimalLayout.controlMax] on a window
  /// wider than a phone.
  final bool expand;

  /// Whether its action is running: it shows a spinner and can't be pressed.
  final bool busy;

  /// Its style, over the theme's for its [variant], such as
  /// [MinimalComponentThemes.primaryButton].
  final MinimalStyle? style;

  /// {@template minimal.focusNode}
  /// The focus node; null creates one.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template minimal.autofocus}
  /// Whether it takes the focus when it first appears.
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

/// The spinner of a busy button.
class _BusyMark extends StatelessWidget {
  const _BusyMark({required this.size, required this.ink});

  final double size;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final still = context.minimalStill;
    return SizedBox.square(
      dimension: size,
      child: RawLoopBuilder(
        time: const Duration(seconds: 1),
        running: !still,
        across: size,
        builder: (context, turn, child) => Transform.rotate(
          angle: (still ? 0 : turn) * 2 * math.pi,
          child: child,
        ),
        child: CustomPaint(painter: _BusyPainter(ink)),
      ),
    );
  }
}

class _BusyPainter extends CustomPainter {
  const _BusyPainter(this.ink);

  final Color ink;

  /// How thick the spinner is.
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
