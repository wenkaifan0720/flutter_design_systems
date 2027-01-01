import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart';

/// The kind of a [SpectrumButton].
///
/// {@category Actions}
enum SpectrumButtonVariant {
  /// The normal button, black in light mode and white in dark mode.
  primary,

  /// A less important button beside another one, in grey.
  secondary,

  /// The main action of a page, in the accent colour.
  accent,

  /// A destructive action, such as deleting, in red.
  negative,

  /// Opens a paid plan, with a gradient.
  premium,

  /// Starts something that AI does, with a gradient.
  genai,
}

/// Whether a [SpectrumButton] is filled.
///
/// {@category Actions}
enum SpectrumFillStyle {
  /// Filled.
  fill,

  /// With only a border, for a less important button.
  outline,
}

/// A button for an action, such as "Save". Its [variant] sets the colour; use
/// the accent for one button of a page.
///
/// For the tools of an editor use a [SpectrumActionButton].
///
/// ```dart
/// SpectrumButton(
///   variant: SpectrumButtonVariant.accent,
///   onPressed: publish,
///   child: const Text('Publish'),
/// )
/// ```
///
/// {@category Actions}
class SpectrumButton extends StatelessWidget {
  /// A button with a text and an optional [icon].
  const SpectrumButton({
    super.key,
    required this.onPressed,
    required Widget this.child,
    this.onLongPress,
    this.icon,
    this.variant = SpectrumButtonVariant.primary,
    this.fillStyle,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// A button with only an icon.
  const SpectrumButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required String this.semanticLabel,
    this.onLongPress,
    this.variant = SpectrumButtonVariant.primary,
    this.fillStyle,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : child = null;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The label; null for a button with only an icon.
  final Widget? child;

  /// An icon before the label.
  final Widget? icon;

  /// What the button is for: `accent` for the one main action, `primary` and
  /// `secondary` for others, `negative` for one that deletes something. It sets
  /// the colour.
  final SpectrumButtonVariant variant;

  /// Whether it is filled or has only a border; when null,
  /// [SpectrumThemeData.outlinedButtons] decides. The variants with a gradient
  /// are always filled.
  final SpectrumFillStyle? fillStyle;

  /// The size.
  final SpectrumSize size;

  /// White or black, for a button on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// Whether the action is still running; presses are then ignored. It shows a
  /// spinner after a second.
  final bool pending;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.buttonStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).buttonStyle];
    final press = onPressed;
    return RawButton(
      onPressed: press == null ? null : (pending ? () {} : press),
      onLongPress: pending ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: pending
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) => SpectrumPressable(
        child: SpectrumPending(
          pending: pending,
          builder: (context, waits) => _pill(
            SpectrumPart(context, layers, {
              ...SpectrumOpener.statesOf(context, states),
              if (waits) WidgetState.disabled,
            }, size: size),
            waits: waits,
          ),
        ),
      ),
    );
  }

  bool get _isColourful =>
      variant == SpectrumButtonVariant.premium ||
      variant == SpectrumButtonVariant.genai;

  bool _isOutlined(SpectrumThemeData theme) =>
      !_isColourful &&
      switch (fillStyle) {
        null => theme.outlinedButtons.contains(variant),
        final own => own == SpectrumFillStyle.outline,
      };

  SpectrumFace _face(SpectrumPart part) {
    final outlined = _isOutlined(part.theme);
    return SpectrumFace(
      fill: _fill(part, outlined: outlined),
      gradient: _isColourful && !part.isDisabled ? _gradient(part) : null,
      line: outlined ? _edge(part) : null,
      lineWidth: 2,
      radius: part.corners.button,
    );
  }

  Widget _pill(SpectrumPart part, {required bool waits}) {
    final outlined = _isOutlined(part.theme);
    final ink = _ink(part, outlined: outlined);
    final only = child == null;
    final pill = part.surface(
      _face(part),
      child: spectrumLabel(
        part,
        icon: icon,
        words: child,
        style: part.text(spectrumWeight(part.words, 700), part.ink(ink)),
        iconColor: part.iconInk(ink),
        // The edge of an outlined one comes on top.
        inset: only ? 0 : part.height / 2 + (outlined ? 2 : 0),
        ring: waits
            ? SpectrumProgressCircle(
                size: SpectrumSize.s,
                dimension: part.px(switch (size) {
                  SpectrumSize.xs || SpectrumSize.s => 14,
                  SpectrumSize.m => 18,
                  SpectrumSize.l => 20,
                  SpectrumSize.xl => 24,
                }),
                staticColor: staticColor,
              )
            : null,
      ),
    );
    return SpectrumRing.of(staticColor, pill);
  }

  Color _fill(SpectrumPart part, {required bool outlined}) {
    final c = part.colors;
    final own = staticColor;
    if (outlined) {
      final over = own?[100] ?? c.gray[100];
      return part.isActive ? over : over.withValues(alpha: 0);
    }
    if (part.isDisabled || _isColourful) return own?[100] ?? c.disabledFill;
    if (own != null) {
      return variant == SpectrumButtonVariant.secondary
          ? own[part.isActive ? 200 : 100]
          : own[part.isActive ? 900 : 800];
    }
    (Color, Color) strong(SpectrumRamp ramp) => c.strongFill(ramp);
    final (rest, active) = switch (variant) {
      SpectrumButtonVariant.accent => strong(c.accent),
      SpectrumButtonVariant.negative => strong(c.negative),
      SpectrumButtonVariant.secondary => (c.gray[100], c.gray[200]),
      _ => (c.body, c.heading),
    };
    return part.isActive ? active : rest;
  }

  Color _ink(SpectrumPart part, {required bool outlined}) {
    final c = part.colors;
    final own = staticColor;
    if (part.isDisabled) return own?[400] ?? c.disabled;
    if (_isColourful) return const Color(0xFFFFFFFF);
    if (own != null) {
      return outlined || variant == SpectrumButtonVariant.secondary
          ? own[1000]
          : own.opposite;
    }
    if (outlined || variant == SpectrumButtonVariant.secondary) {
      return part.inkOwn;
    }
    return variant == SpectrumButtonVariant.primary
        ? c.gray[25]
        : const Color(0xFFFFFFFF);
  }

  Color _edge(SpectrumPart part) {
    final c = part.colors;
    final own = staticColor;
    if (part.isDisabled) return own?[300] ?? c.gray[300];
    final quiet = variant == SpectrumButtonVariant.secondary;
    if (own != null) {
      return quiet
          ? own[part.isActive ? 400 : 300]
          : own[part.isActive ? 900 : 800];
    }
    return quiet
        ? part.step(c.gray, 300)
        : part.isActive
        ? c.heading
        : c.body;
  }

  // The same three colours on a light and on a dark page.
  Gradient _gradient(SpectrumPart part) {
    const hues = SpectrumPalette.light;
    final step = part.isActive ? 1000 : 900;
    final (names, stops) = variant == SpectrumButtonVariant.premium
        ? (
            const [SpectrumHue.fuchsia, SpectrumHue.indigo, SpectrumHue.blue],
            const [0.0, 0.66, 1.0],
          )
        : (
            const [SpectrumHue.red, SpectrumHue.magenta, SpectrumHue.indigo],
            const [0.0, 0.33, 1.0],
          );
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [for (final hue in names) hues[hue][step]],
      stops: stops,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumButtonVariant>('variant', variant))
      ..add(
        EnumProperty<SpectrumFillStyle>(
          'fillStyle',
          fillStyle,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<SpectrumSize>('size', size, defaultValue: SpectrumSize.m),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('pending', value: pending, ifTrue: 'pending'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// How a [SpectrumButton] is drawn in the states of [part].
({SpectrumFace face, Color ink, bool isOutlined}) spectrumButtonFace(
  SpectrumPart part, {
  required SpectrumButtonVariant variant,
  required SpectrumFillStyle? fillStyle,
  SpectrumStaticColor? staticColor,
}) {
  final button = SpectrumButton(
    onPressed: null,
    variant: variant,
    fillStyle: fillStyle,
    staticColor: staticColor,
    child: const SizedBox(),
  );
  final outlined = button._isOutlined(part.theme);
  return (
    face: button._face(part),
    ink: button._ink(part, outlined: outlined),
    isOutlined: outlined,
  );
}

/// Tells [builder] when something has taken more than a second, so that a short
/// wait shows no spinner.
class SpectrumPending extends StatefulWidget {
  /// Counts from the moment when [pending] becomes true.
  const SpectrumPending({
    super.key,
    required this.pending,
    required this.builder,
  });

  /// Whether something is running.
  final bool pending;

  /// Builds the control; `waits` is true after a second.
  final Widget Function(BuildContext context, bool waits) builder;

  @override
  State<SpectrumPending> createState() => _SpectrumPendingState();
}

class _SpectrumPendingState extends State<SpectrumPending> {
  Timer? _timer;
  bool _waits = false;

  @override
  void initState() {
    super.initState();
    _aim();
  }

  @override
  void didUpdateWidget(SpectrumPending old) {
    super.didUpdateWidget(old);
    if (old.pending != widget.pending) _aim();
  }

  void _aim() {
    _timer?.cancel();
    _timer = widget.pending
        ? Timer(const Duration(seconds: 1), () => setState(() => _waits = true))
        : null;
    _waits = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _waits);
}

/// The [icon] and the [words] of a control, with an optional [ring] over them
/// for a spinner. The height is that of its size, or [high], and the space above
/// and below the text is what this leaves, or [over].
Widget spectrumLabel(
  SpectrumPart part, {
  required Widget? icon,
  required Widget? words,
  required TextStyle style,
  required Color iconColor,
  required double inset,
  int? maxLines,
  Widget? ring,
  Widget? after,
  double? high,
  double? over,
}) {
  final least = part.look.minimumSize;
  final size = part.look.iconSize ?? part.line;
  final sign = icon == null
      ? null
      : SpectrumWords(
          style: style,
          icon: iconColor,
          iconSize: size,
          child: icon,
        );
  final Widget content;
  if (words == null) {
    content = sign ?? const SizedBox.shrink();
  } else {
    final label = SpectrumWords(
      style: style,
      icon: iconColor,
      iconSize: size,
      maxLines: maxLines,
      child: words,
    );
    content = sign == null && after == null
        ? label
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sign != null) ...[sign, SizedBox(width: part.gap)],
              Flexible(child: label),
              ?after,
            ],
          );
  }
  final own = high ?? part.height;
  final height = least?.height ?? own;
  over ??= (own - part.line) / 2;
  // An icon alone has the same room on all sides.
  final before = words == null
      ? over
      : sign == null
      ? inset
      : inset - part.iconInset;
  return ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: least?.width ?? height,
      minHeight: height,
    ),
    child: Padding(
      padding: part.padding(
        EdgeInsetsDirectional.fromSTEB(
          before,
          over,
          words == null ? over : inset,
          over,
        ),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: ring == null
            ? content
            : Stack(
                alignment: Alignment.center,
                children: [
                  // The words keep their room, and the control its width.
                  Opacity(opacity: 0, child: content),
                  Positioned.fill(
                    child: OverflowBox(
                      minWidth: 0,
                      minHeight: 0,
                      maxWidth: double.infinity,
                      maxHeight: double.infinity,
                      child: ring,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}
