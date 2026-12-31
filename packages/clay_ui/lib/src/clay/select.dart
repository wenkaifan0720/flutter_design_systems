/// A field that opens a list to choose one option from.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/corners.dart';
import 'shared/error_rims.dart';
import 'shared/entry_parts.dart' show ClayFieldDecorator;
import 'shared/menu.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// An option of a [ClaySelect].
@immutable
class ClaySelectItem<T> {
  /// An option for [value] with [label].
  const ClaySelectItem({
    required this.value,
    required this.label,
    this.leading,
    this.enabled = true,
  });

  /// The value that choosing it gives.
  final T value;

  /// The label.
  final Widget label;

  /// An icon before the label in the list.
  final Widget? leading;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list to choose one option from. The arrow keys move
/// through the list, Enter chooses and Escape closes it.
///
/// ```dart
/// ClaySelect<String>(labelText: 'Repeat', value: 'daily', items: const [ClaySelectItem(value: 'daily', label: Text('Every day')), ClaySelectItem(value: 'weekdays', label: Text('Weekdays'))], onChanged: (value) {})
/// ```
class ClaySelect<T> extends StatelessWidget {
  /// A select with [items], of which [value] is chosen.
  const ClaySelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.focusNode,
    this.style,
  });

  /// The options, in order.
  final List<ClaySelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The style; it overrides [ClayThemeData.selectStyle]. It is for the field;
  /// the list has [ClayThemeData.menuStyle].
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final chosen = items.where((i) => i.value == value).firstOrNull;
    // Where the options have glyphs, the key keeps their place before its
    // words even with none chosen, so its words stand over the list's.
    final glyphs = items.any((i) => i.leading != null);
    final height = clayGrownHeight(context, theme.controlHeight);
    Widget anchorKey(VoidCallback? toggle, bool open) => RawButton(
      onPressed: toggle,
      focusNode: focusNode,
      expanded: enabled ? open : null,
      // The field names it (its label, once); the key says the choice.
      semanticValue: clayTextOf(chosen?.label),
      builder: (context, states, _) {
        final layered = RawStyleOf(
          [style, theme.selectStyle],
          {
            ...states,
            if (errorText != null ||
                error != null ||
                RawInputDecorator.isErrorOf(context))
              WidgetState.error,
          },
        );
        final radius = clayCornerRadius(theme, layered, RawCorner.medium);
        final fill = layered.backgroundColor ?? c.clay;
        var face = enabled
            ? ClaySurfaceDecoration.raised(c, color: fill, radius: radius)
            : ClaySurfaceDecoration.flat(c, color: fill, radius: radius);
        face = clayErrorFace(
          face.copyWith(
            press: states.contains(WidgetState.pressed) || open ? 1 : 0,
            lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
          ),
          c,
          error:
              errorText != null ||
              error != null ||
              RawInputDecorator.isErrorOf(context),
          focused: states.contains(WidgetState.focused),
        );
        face = clayStyledDecoration(face, theme, layered, RawCorner.medium);
        final ink = !enabled
            ? c.textDisabled
            : chosen == null
            ? c.textSecondary
            : (layered.foregroundColor ?? c.text);
        final glyph = layered.iconSize ?? 20;
        return ConstrainedBox(
          constraints: layered.boxOf(BoxConstraints.tightFor(height: height)),
          child: AnimatedClaySurface(
            decoration: face,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsetsDirectional.only(
                    start: ClaySpacing.regular,
                    end: ClaySpacing.medium,
                  ),
              child: Row(
                children: [
                  // Where its options carry glyphs, the value keeps the
                  // glyph's place its menu row gives it, so the list's words
                  // open on the field's; before a choice an empty cup holds
                  // the place, never a bare indent.
                  if (glyphs) ...[
                    SizedBox.square(
                      dimension: glyph,
                      child: chosen == null
                          ? Center(
                              child: SizedBox.square(
                                dimension: 14,
                                child: ClaySurface(
                                  decoration: ClaySurfaceDecoration.well(
                                    c,
                                    radius: 7,
                                  ),
                                ),
                              ),
                            )
                          : chosen.leading == null
                          ? null
                          : IconTheme.merge(
                              data: IconThemeData(size: glyph, color: ink),
                              child: chosen.leading!,
                            ),
                    ),
                    const SizedBox(width: ClaySpacing.medium),
                  ],
                  Expanded(
                    child: claySlot(
                      chosen?.label ?? hint ?? Text(hintText ?? ''),
                      theme.textTheme.body
                          .merge(layered.textStyle)
                          .copyWith(color: ink),
                      (w, s) => RawCapCenter(
                        capHeightFactor: ClayTheme.of(context).capHeightFactor,
                        child: Text(
                          w,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: s,
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: ClaySpacing.small),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: open ? 1 : 0),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, _) => SizedBox.square(
                      dimension: 20,
                      child: CustomPaint(
                        painter: ClayChevronPainter(
                          enabled ? c.textSecondary : c.textDisabled,
                          t,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    final box = !enabled
        ? anchorKey(null, false)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: ClayTheme.of(context)
                  .motion
                  .panelSpring
                  .dampingRatio,
              stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
            ),
            arrowKeyNavigation: true,
            semanticLabel: labelText ?? clayTextOf(label),
            placement: const RawPopoverPlacement(
              gap: ClaySpacing.small,
              margin: ClaySpacing.small,
            ),
            anchorBuilder: (context, anchor) => RawSelectKeys(
              isOpen: anchor.isOpen,
              onOpen: anchor.open,
              child: anchorKey(anchor.toggle, anchor.isOpen),
            ),
            overlayBuilder: (context, info) => ClayMenuReveal(
              info: info,
              child: ClayMenuList<T>(
                entries: [
                  for (final i in items)
                    ClayMenuEntry(
                      value: i.value,
                      label: i.label,
                      leading: i.leading,
                      enabled: i.enabled,
                    ),
                ],
                chosen: value,
                hasChosen: true,
                rowHeight: height,
                maxHeight: info.maxSize.height,
                onChosen: (v) {
                  info.close();
                  onChanged?.call(v);
                },
              ),
            ),
          );
    return ClayFieldDecorator(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      focusNode: focusNode,
      child: box,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// Shows the open list of a menu: it grows a little from the side of its
/// button. For a menu of your own.
///
/// ```dart
/// ClayMenuReveal(info: info, child: const SizedBox(width: 200, height: 120))
/// ```
class ClayMenuReveal extends StatelessWidget {
  /// Shows [child] as [info] says.
  const ClayMenuReveal({super.key, required this.info, required this.child});

  /// Where the list is, and how far it is open.
  final RawPopoverInfo info;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final above = info.side == RawPopoverSide.above;
    return AnimatedBuilder(
      animation: info.animation,
      child: child,
      builder: (context, child) {
        final t = info.animation.value.clamp(0.0, 1.0);
        return Transform.scale(
          scale: 0.96 + 0.04 * t,
          alignment: above
              ? AlignmentDirectional.bottomStart
              : AlignmentDirectional.topStart,
          child: child,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<RawPopoverSide>('side', info.side));
  }
}
