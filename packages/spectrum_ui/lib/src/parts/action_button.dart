import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_group.dart';
import 'button.dart';
import 'common.dart';
import 'in_field.dart';
import 'progress.dart';

/// A button for a tool, with a text, an icon or both, such as in an editor. For
/// the main actions of a page use a [SpectrumButton].
///
/// A [quiet] one has a background only on hover.
///
/// ```dart
/// SpectrumActionButton.icon(
///   icon: const SpectrumIcon(SpectrumIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class SpectrumActionButton extends StatelessWidget {
  /// A button with a text and an optional [icon].
  const SpectrumActionButton({
    super.key,
    required this.onPressed,
    required Widget this.child,
    this.onLongPress,
    this.icon,
    this.quiet,
    this.size,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// A button with only an icon.
  const SpectrumActionButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required String this.semanticLabel,
    this.onLongPress,
    this.quiet,
    this.size,
    this.staticColor,
    this.pending = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : child = null;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called on a long press. A small triangle in the corner shows that there is
  /// one.
  final VoidCallback? onLongPress;

  /// The label; null for a button with only an icon.
  final Widget? child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it has a background only on hover; when null, as in its group, or
  /// false without one.
  final bool? quiet;

  /// The size; when null, that of its group, or medium without one.
  final SpectrumSize? size;

  /// White or black, for a button on a picture or a coloured background; when
  /// null, as in its group.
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

  /// Its style, over [SpectrumThemeData.actionButtonStyle].
  ///
  /// A [quiet] button doesn't use `side` and `shadows`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => _Tool(
    onPressed: onPressed,
    onLongPress: onLongPress,
    icon: icon,
    quiet: quiet,
    size: size,
    staticColor: staticColor,
    pending: pending,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    statesController: statesController,
    layers: [style, SpectrumTheme.of(context).actionButtonStyle],
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('quiet', quiet, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// An action button that is on or off, such as for bold text.
///
/// ```dart
/// SpectrumToggleButton.icon(
///   icon: const SpectrumIcon(SpectrumIcons.pinOn),
///   semanticLabel: 'Pin',
///   isSelected: pinned,
///   onChanged: (value) => setState(() => pinned = value),
/// )
/// ```
///
/// {@category Actions}
class SpectrumToggleButton extends StatelessWidget {
  /// A button with a text and an optional [icon].
  const SpectrumToggleButton({
    super.key,
    required this.isSelected,
    required this.onChanged,
    required Widget this.child,
    this.icon,
    this.quiet,
    this.emphasized,
    this.size,
    this.staticColor,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// A button with only an icon.
  const SpectrumToggleButton.icon({
    super.key,
    required this.isSelected,
    required this.onChanged,
    required Widget this.icon,
    required String this.semanticLabel,
    this.quiet,
    this.emphasized,
    this.size,
    this.staticColor,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : child = null;

  /// Whether it is on.
  final bool isSelected;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The label; null for a button with only an icon.
  final Widget? child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it has a background only on hover or while it is on; when null, as
  /// in its group.
  final bool? quiet;

  /// Whether it has the accent colour while it is on, instead of black; when
  /// null, as in its group.
  final bool? emphasized;

  /// The size; when null, that of its group, or medium without one.
  final SpectrumSize? size;

  /// White or black, for a button on a picture or a coloured background; when
  /// null, as in its group.
  final SpectrumStaticColor? staticColor;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.toggleButtonStyle].
  ///
  /// A [quiet] button doesn't use `side` and `shadows`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => _Tool(
    onPressed: onChanged == null ? null : () => onChanged!(!isSelected),
    icon: icon,
    quiet: quiet,
    isSelected: isSelected,
    emphasized: emphasized,
    size: size,
    staticColor: staticColor,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    statesController: statesController,
    layers: [style, SpectrumTheme.of(context).toggleButtonStyle],
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'on'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.onPressed,
    this.onLongPress,
    required this.child,
    required this.icon,
    required this.quiet,
    this.isSelected,
    this.emphasized,
    required this.size,
    required this.staticColor,
    this.pending = false,
    required this.focusNode,
    required this.autofocus,
    required this.semanticLabel,
    required this.statesController,
    required this.layers,
  });

  final VoidCallback? onPressed, onLongPress;
  final Widget? child, icon;
  final bool? quiet, isSelected, emphasized;
  final SpectrumSize? size;
  final SpectrumStaticColor? staticColor;
  final bool pending, autofocus;
  final FocusNode? focusNode;
  final String? semanticLabel;
  final WidgetStatesController? statesController;
  final List<SpectrumStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final group = SpectrumToolSpot.maybeOf(context);
    final press = group?.enabled ?? true ? onPressed : null;
    final own = staticColor ?? group?.staticColor;
    return RawButton(
      onPressed: press == null ? null : (pending ? () {} : press),
      onLongPress: pending || press == null ? null : onLongPress,
      selected: isSelected ?? false,
      semanticSelected: isSelected,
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
          builder: (context, waits) {
            final part = SpectrumPart(context, layers, {
              ...SpectrumOpener.statesOf(context, states),
              if (waits) WidgetState.disabled,
            }, size: size ?? group?.size ?? SpectrumSize.m);
            final most = SpectrumInField.heightOf(context, double.infinity);
            final high = math.min(part.height, most);
            final line = MediaQuery.textScalerOf(context).scale(part.line);
            return spectrumToolBox(
              part,
              high: high,
              // In a field also large text leaves the button lower than the field.
              over: math.max(
                0,
                math.min((high - part.line) / 2, (most - line) / 2),
              ),
              icon: icon,
              words: child,
              staticColor: own,
              corners: group?.cornersOf,
              on: isSelected ?? false,
              quiet: quiet ?? group?.quiet ?? false,
              emphasized: emphasized ?? group?.emphasized ?? false,
              more: onLongPress != null,
              waits: waits,
            );
          },
        ),
      ),
    );
  }
}

/// The box of an action button with [icon] and [words]. It is as tall as its
/// size, or [high], with [over] above and below its text.
Widget spectrumToolBox(
  SpectrumPart part, {
  required Widget? icon,
  required Widget? words,
  SpectrumStaticColor? staticColor,
  BorderRadius? Function(double radius, TextDirection direction)? corners,
  bool on = false,
  bool quiet = false,
  bool emphasized = false,
  bool more = false,
  bool waits = false,
  double? high,
  double? over,
}) {
  final c = part.colors;
  final Color fill;
  if (part.isDisabled) {
    final rest = staticColor?[100] ?? c.gray[100];
    fill = quiet ? rest.withValues(alpha: 0) : rest;
  } else if (on) {
    final (rest, active) = staticColor != null
        ? (staticColor[800], staticColor[900])
        : emphasized
        ? c.strongFill(c.accent)
        : (c.body, c.heading);
    fill = part.isActive ? active : rest;
  } else if (part.isActive) {
    fill = staticColor?[200] ?? c.gray[200];
  } else {
    final rest = staticColor?[100] ?? c.gray[100];
    fill = quiet ? rest.withValues(alpha: 0) : rest;
  }
  final Color ink;
  if (part.isDisabled) {
    ink = staticColor?[400] ?? c.disabled;
  } else if (on) {
    ink =
        staticColor?.opposite ??
        (emphasized ? const Color(0xFFFFFFFF) : c.gray[25]);
  } else {
    ink = staticColor?[1000] ?? part.inkOwn;
  }
  final corner = switch (part.size) {
    SpectrumSize.xs || SpectrumSize.s => 3.0,
    SpectrumSize.m => 4.0,
    SpectrumSize.l => 5.0,
    SpectrumSize.xl => 6.0,
  };
  final face = spectrumLabel(
    part,
    icon: icon,
    words: words,
    style: part.text(spectrumWeight(part.words, 500), part.ink(ink)),
    iconColor: part.iconInk(ink),
    inset: words == null ? 0 : part.edge,
    high: high,
    over: over,
    maxLines: 1,
    ring: waits
        ? SpectrumProgressCircle(
            size: SpectrumSize.s,
            dimension: part.line,
            staticColor: staticColor,
          )
        : null,
  );
  final box = part.surface(
    SpectrumFace(
      fill: fill,
      radius: part.radius,
      corners: corners?.call(part.radius, part.direction),
    ),
    rim: !quiet,
    child: !more
        ? face
        : Stack(
            children: [
              face,
              PositionedDirectional(
                end: corner,
                bottom: corner,
                child: SpectrumMark(
                  switch (part.size) {
                    SpectrumSize.xs ||
                    SpectrumSize.s => SpectrumMarks.cornerTriangle75,
                    SpectrumSize.m => SpectrumMarks.cornerTriangle100,
                    SpectrumSize.l => SpectrumMarks.cornerTriangle200,
                    SpectrumSize.xl => SpectrumMarks.cornerTriangle300,
                  },
                  width: part.px(switch (part.size) {
                    SpectrumSize.l => 6,
                    SpectrumSize.xl => 7,
                    _ => 5,
                  }),
                  color: part.iconInk(ink),
                  directional: true,
                ),
              ),
            ],
          ),
  );
  return SpectrumRing.of(staticColor, box);
}

/// A round button with a cross, to close something.
///
/// {@category Actions}
class SpectrumCloseButton extends StatelessWidget {
  /// A close button.
  const SpectrumCloseButton({
    super.key,
    required this.onPressed,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The size.
  final SpectrumSize size;

  /// White or black, for a button on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The name for a screen reader; "Close" in the app's language when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over the `foregroundColor`, `iconColor` and `mouseCursor` of
  /// [SpectrumThemeData.actionButtonStyle].
  ///
  /// Doesn't use `textStyle`, `iconSize`, `padding` and `minimumSize`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [
      style,
      spectrumItemStyle(SpectrumTheme.of(context).actionButtonStyle),
    ];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      mouseCursor: SpectrumPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: size);
        final own = staticColor;
        final over = own?[200] ?? part.colors.gray[200];
        final ink = part.isDisabled
            ? (own?[400] ?? part.colors.disabled)
            : (own?[1000] ?? part.inkOwn);
        final (mark, wide) = switch (size) {
          SpectrumSize.xs || SpectrumSize.s => (SpectrumMarks.cross200, 10.0),
          SpectrumSize.m => (SpectrumMarks.cross300, 12.0),
          SpectrumSize.l => (SpectrumMarks.cross400, 12.0),
          SpectrumSize.xl => (SpectrumMarks.cross500, 14.0),
        };
        final box = SpectrumPressable(
          child: part.surface(
            SpectrumFace(
              fill: part.isActive ? over : over.withValues(alpha: 0),
              radius: double.infinity,
            ),
            child: SizedBox.square(
              dimension: part.height,
              child: Center(
                child: SpectrumMark(
                  mark,
                  width: part.px(wide),
                  color: part.iconInk(ink),
                ),
              ),
            ),
          ),
        );
        return SpectrumRing.of(own, box);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool spectrumHasFace(Widget? child) => switch (child) {
  SpectrumActionButton(:final quiet) ||
  SpectrumToggleButton(:final quiet) => quiet != true,
  _ => false,
};
