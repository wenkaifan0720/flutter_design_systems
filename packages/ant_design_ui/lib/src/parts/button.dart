import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../surface/wave.dart';
import '../theme/colors.dart';
import '../theme/metrics.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';
import 'in_field.dart';
import 'spin.dart';

/// The type of an [AntButton], which says how important it is.
///
/// {@category Actions}
enum AntButtonType {
  /// A white button with a border.
  standard,

  /// A button in the main colour, for the main action of a page or a dialog.
  primary,

  /// A button with a dashed border, to add something.
  dashed,

  /// A button with a grey background and no border.
  filled,

  /// Only a text, with a background on hover, for a less important action.
  text,

  /// A text in the colour of a link, for one that opens a page.
  link,
}

/// The shape of an [AntButton].
///
/// {@category Actions}
enum AntButtonShape {
  /// Round corners.
  standard,

  /// Round ends.
  round,

  /// A circle, for a button that is only an icon.
  circle,
}

/// A button for an action. Its [type] says how important it is; use one
/// [AntButtonType.primary] on a page.
///
/// With [danger] it is red. While it is [loading], it shows a spinner and can't
/// be pressed.
///
/// ```dart
/// AntButton(
///   type: AntButtonType.primary,
///   onPressed: publish,
///   child: const Text('Publish'),
/// )
/// ```
///
/// {@category Actions}
class AntButton extends StatelessWidget {
  /// A button with a label, and with an [icon] if you give one.
  const AntButton({
    super.key,
    required this.onPressed,
    required Widget this.child,
    this.onLongPress,
    this.icon,
    this.iconAtEnd = false,
    this.type = AntButtonType.standard,
    this.danger = false,
    this.ghost = false,
    this.shape = AntButtonShape.standard,
    this.size = AntSize.middle,
    this.loading = false,
    this.block = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// A button that is only an icon.
  const AntButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required String this.semanticLabel,
    this.onLongPress,
    this.type = AntButtonType.standard,
    this.danger = false,
    this.ghost = false,
    this.shape = AntButtonShape.standard,
    this.size = AntSize.middle,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : child = null,
       iconAtEnd = false,
       block = false;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The label; null for a button that is only an icon.
  final Widget? child;

  /// An icon beside the label.
  final Widget? icon;

  /// Whether the icon is after the label.
  final bool iconAtEnd;

  /// The type.
  final AntButtonType type;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool danger;

  /// Whether it has no background, such as on a picture or a coloured area.
  final bool ghost;

  /// The shape.
  final AntButtonShape shape;

  /// The size. In a field it is always small.
  final AntSize size;

  /// Whether it shows a spinner and can't be pressed.
  final bool loading;

  /// Whether it fills the width.
  final bool block;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [AntThemeData.buttonStyle].
  ///
  /// For [AntButtonType.text] and [AntButtonType.link], `side` and `shadows`
  /// work only here, not in the theme.
  final AntStyle? style;

  bool get _isBare => type == AntButtonType.text || type == AntButtonType.link;

  @override
  Widget build(BuildContext context) {
    final common = AntTheme.of(context).buttonStyle;
    final layers = [style, _isBare ? antBoxlessStyle(common) : common];
    final press = onPressed;
    return AntWave(
      builder: (context, wave) => RawButton(
        onPressed: press == null
            ? null
            : loading
            ? () {}
            : () {
                if (!_isBare) wave.play();
                press();
              },
        onLongPress: loading ? null : onLongPress,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        excludeSemantics: semanticLabel != null,
        // The press is wrapped here, so its popover doesn't know it again.
        expanded: press == null
            ? null
            : RawOpener.maybeOf(context, onPressed: press),
        semanticValue: loading
            ? RawWidgetsLocalizations.of(context).loadingLabel
            : null,
        statesController: statesController,
        mouseCursor: loading
            ? SystemMouseCursors.basic
            : AntPart.cursor(layers, enabled: press != null),
        builder: (context, states, _) {
          AntPart at(Set<WidgetState> states) => AntPart(
            context,
            layers,
            states,
            size: AntInField.sizeOf(context, size),
          );
          final part = at(
            loading
                ? states.difference(const {
                    WidgetState.hovered,
                    WidgetState.pressed,
                  })
                : states,
          );
          final face = AntJoint.faceOf(
            part,
            part.isMobile ? _phoneFace(part) : _face(part),
          );
          // The wave has the colour from before the press.
          final before = part.isPressed && !part.isMobile
              ? at(states.difference(const {WidgetState.pressed}))
              : null;
          final piece = part.surface(
            face,
            curve: antEaseInOut,
            child: part.isMobile ? _phoneLabel(part) : _label(part),
          );
          return AntPressable(
            alignment: AntInField.isAtEnd(context)
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.center,
            child: loading && !part.isMobile
                ? Opacity(opacity: 0.65, child: piece)
                : _pale(
                    part,
                    wave.round(
                      color: before == null
                          ? _waveColour(part, face)
                          : _waveColour(before, _face(before)),
                      corners: part.cornersOf(face),
                      child: piece,
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _pale(AntPart part, Widget child) => part.isMobile && loading
      ? Opacity(opacity: antOffShare, child: child)
      : antPale(part, child);

  Color _waveColour(AntPart part, AntFace face) {
    final line = part.rimColor ?? face.line;
    return line != null && line.a > 0
        ? line
        : part.look.backgroundColor ?? face.fill;
  }

  double _radius(AntPart part) => switch (shape) {
    AntButtonShape.standard => part.isMobile ? part.corners.base : part.radius,
    _ => part.roundEnd,
  };

  // The computer's.

  AntFace _face(AntPart part) {
    final c = part.colors;
    final radius = _radius(part);
    if (part.isDisabled) {
      return AntFace(
        fill: _isBare || ghost
            ? c.fillTertiary.withValues(alpha: 0)
            : c.fillTertiary,
        line: _isBare ? null : c.border,
        dashed: type == AntButtonType.dashed,
        radius: radius,
      );
    }
    final clear = c.container.withValues(alpha: 0);
    final (fill, line, shadow) = switch (type) {
      AntButtonType.primary =>
        ghost
            ? (clear, part.toneOf(_tone(c)), null)
            : (part.toneOf(_tone(c)), null, _tone(c).outline),
      AntButtonType.standard || AntButtonType.dashed => (
        ghost ? clear : c.container,
        danger
            ? part.toneOf(c.error)
            : part.pick(
                ghost ? c.onSolid : c.border,
                c.primary.hover,
                c.primary.active,
              ),
        ghost
            ? null
            : danger
            ? c.error.outline
            : c.fillQuaternary,
      ),
      AntButtonType.filled => (
        danger
            ? part.pick(
                c.error.bg,
                antMix(c.error.bg, c.error.bgActive, 0.5),
                c.error.bgActive,
              )
            : part.pick(c.fillTertiary, c.fillSecondary, c.fill),
        null,
        null,
      ),
      AntButtonType.text => (
        danger
            ? part.pick(
                c.error.bg.withValues(alpha: 0),
                c.error.bg,
                c.error.bgActive,
              )
            : part.pick(
                c.fillTertiary.withValues(alpha: 0),
                c.fillTertiary,
                c.fill,
              ),
        null,
        null,
      ),
      AntButtonType.link => (clear, null, null),
    };
    return AntFace(
      fill: fill,
      line: line,
      dashed: type == AntButtonType.dashed,
      radius: radius,
      shadows: [
        if (shadow != null)
          BoxShadow(color: shadow, offset: const Offset(0, 2)),
      ],
    );
  }

  AntTone _tone(AntColors c) => danger
      ? c.error
      : type == AntButtonType.link
      ? c.link
      : c.primary;

  Color _ink(AntPart part) {
    final c = part.colors;
    if (part.isDisabled) return c.textQuaternary;
    return switch (type) {
      AntButtonType.primary => ghost ? part.toneOf(_tone(c)) : c.onSolid,
      AntButtonType.standard || AntButtonType.dashed =>
        danger
            ? part.toneOf(c.error)
            : part.pick(
                ghost ? c.onSolid : c.text,
                c.primary.hover,
                c.primary.active,
              ),
      AntButtonType.filled => danger ? c.error.base : c.text,
      AntButtonType.text => danger ? part.toneOf(c.error) : c.text,
      AntButtonType.link => part.toneOf(_tone(c)),
    };
  }

  Widget _label(AntPart part) {
    final ink = _ink(part);
    final style = part.text(part.words, part.ink(ink));
    final only = child == null;
    final height =
        part.look.minimumSize?.height ??
        AntInField.heightOf(part.context, part.height);
    final line = part.em * part.words.height!;
    final gap = part.metrics.xs;
    final waits = loading;
    final sign = waits ? const AntLoadingIcon() : icon;
    final Widget body;
    if (only) {
      body = sign!;
    } else {
      // An arc that comes to a button without an icon makes its own room.
      final lead = icon == null
          ? AnimatedSize(
              duration: rawReduceMotionOf(part.context)
                  ? Duration.zero
                  : antSlow,
              curve: antEaseInOut,
              alignment: AlignmentDirectional.centerStart,
              child: waits
                  ? Padding(
                      padding: EdgeInsetsDirectional.only(end: gap),
                      child: sign,
                    )
                  : const SizedBox.shrink(),
            )
          : null;
      body = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: icon == null ? 0 : gap,
        children: [
          ?lead,
          if (icon != null && !iconAtEnd) sign!,
          Flexible(child: child!),
          if (icon != null && iconAtEnd) sign!,
        ],
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: math.max(
          part.look.minimumSize?.width ?? height,
          AntJoint.leastOf(part.context),
        ),
        minHeight: height,
      ),
      child: Padding(
        padding: part.padding(
          EdgeInsets.symmetric(
            horizontal: only
                ? 0
                : part.size == AntSize.small
                ? 8
                : part.metrics.edge,
            vertical: only
                ? 0
                : (math.min(part.height, height) - line).clamp(0, 99) / 2,
          ),
        ),
        child: Center(
          widthFactor: block ? null : 1,
          heightFactor: 1,
          child: AntWords(
            style: style,
            icon: part.iconInk(ink),
            iconSize: part.look.iconSize,
            textAlign: TextAlign.center,
            curve: antEaseInOut,
            child: body,
          ),
        ),
      ),
    );
  }

  // The phone's.

  bool get _isSolid => type == AntButtonType.primary && !ghost;

  Color _phoneInk(AntPart part) {
    final c = part.colors;
    if (_isSolid) return c.onSolid;
    if (danger) return c.error.base;
    return switch (type) {
      AntButtonType.primary => c.primary.base,
      AntButtonType.link => c.link.base,
      _ => ghost ? c.onSolid : c.text,
    };
  }

  AntFace _phoneFace(AntPart part) {
    final c = part.colors;
    final clear = c.container.withValues(alpha: 0);
    final (Color fill, Color? line) = switch (type) {
      AntButtonType.primary =>
        ghost ? (clear, _phoneInk(part)) : (_tone(c).base, _tone(c).base),
      AntButtonType.standard || AntButtonType.dashed => (
        ghost ? clear : c.container,
        danger || ghost ? _phoneInk(part) : c.border,
      ),
      AntButtonType.filled => (danger ? c.error.bg : c.fillTertiary, null),
      _ => (clear, null),
    };
    return AntFace(
      fill: fill,
      line: line,
      dashed: type == AntButtonType.dashed,
      radius: _radius(part),
      veil: part.isPressed && !part.isDisabled ? antVeil : null,
    );
  }

  Widget _phoneLabel(AntPart part) {
    final ink = part.ink(_phoneInk(part));
    final type = part.type;
    final words = switch (part.size) {
      AntSize.small => type.base,
      AntSize.middle => type.large,
      AntSize.large => type.heading4.copyWith(fontWeight: FontWeight.w400),
    }.copyWith(height: 1.4);
    final style = part.text(words, ink);
    // A line of 1 on each edge, which bare words don't have.
    final edge = _isBare ? 0.0 : 1.0;
    final room = switch (part.size) {
      AntSize.small => 3.0,
      AntSize.middle => 7.0,
      AntSize.large => 11.0,
    };
    final only = child == null;
    final em = style.fontSize!;
    Widget body = only
        ? SizedBox(
            height: em * 1.4,
            width: shape == AntButtonShape.circle ? em * 1.4 : null,
            child: Center(widthFactor: 1, child: icon),
          )
        : icon == null
        ? child!
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              if (!iconAtEnd) icon!,
              Flexible(child: child!),
              if (iconAtEnd) icon!,
            ],
          );
    if (loading) {
      // Three dots in place of the words, which a screen reader still says.
      body = Stack(
        children: [
          if (child case final words?)
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                alwaysIncludeSemantics: true,
                child: FittedBox(child: words),
              ),
            ),
          SizedBox(
            height: em * 1.4,
            child: Center(
              widthFactor: 1,
              child: AntJumpingDots(size: em, color: ink),
            ),
          ),
        ],
      );
    }
    final least = part.look.minimumSize;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: math.max(least?.width ?? 0, AntJoint.leastOf(part.context)),
        minHeight: least?.height ?? 0,
      ),
      child: Padding(
        padding: part.padding(
          EdgeInsets.symmetric(
            horizontal: (only ? room : 12) + edge,
            vertical: room + edge,
          ),
        ),
        child: Center(
          widthFactor: block ? null : 1,
          heightFactor: 1,
          child: AntWords(
            style: style,
            icon: part.iconInk(ink),
            iconSize: part.look.iconSize,
            textAlign: TextAlign.center,
            child: body,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntButtonType>('type', type))
      ..add(FlagProperty('danger', value: danger, ifTrue: 'danger'))
      ..add(EnumProperty<AntButtonShape>('shape', shape))
      ..add(EnumProperty<AntSize>('size', size, defaultValue: AntSize.middle))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool antHasFace(Widget? child) => switch (child) {
  AntButton(:final type) =>
    type != AntButtonType.text && type != AntButtonType.link,
  _ => false,
};
