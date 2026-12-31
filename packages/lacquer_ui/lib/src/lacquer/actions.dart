/// Button groups, toggle groups, the split button, the link and the key.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart';
import 'fonts.dart';
import 'button_look.dart';
import 'corners.dart';
import 'plate.dart';
import 'states.dart';
import 'tracking.dart';
import 'text_field.dart';
import 'theme.dart';

/// One button of a [LacquerButtonGroup].
@immutable
class LacquerButtonGroupItem {
  /// A button with [label] that calls [onPressed].
  const LacquerButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its label. Where only the icon shows, it is the name for a screen reader.
  final Widget label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;
}

/// Buttons side by side in one group, as high as a field. Buttons that don't
/// fit scroll.
///
/// ```dart
/// LacquerButtonGroup(items: [LacquerButtonGroupItem(label: const Text('Copy'), onPressed: copy), LacquerButtonGroupItem(label: const Text('Share'), onPressed: share)])
/// ```
class LacquerButtonGroup extends StatelessWidget {
  /// A group of [items].
  const LacquerButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.style,
  });

  /// The buttons, in order.
  final List<LacquerButtonGroupItem> items;

  /// Whether buttons with an icon show only the icon.
  final bool iconsOnly;

  /// Its style, over [LacquerThemeData.buttonStyle].
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.buttonStyle], const {});
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
      styleSide: layered.side,
      side: BorderSide(
        color: c.metal.withValues(alpha: 0.75),
        width: theme.stroke,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color:
              layered.backgroundColor ??
              (c.brightness == Brightness.dark ? c.background : c.raised),
          shape: shape,
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          // No scrollbar over the buttons, as over a strip of tabs.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0) const _Rule(),
                      _GroupButton(
                        item: item,
                        iconOnly: iconsOnly && item.icon != null,
                        style: style,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'));
  }
}

// The brass hairline between two parts of one plate.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LacquerSpacing.small),
      child: SizedBox(
        width: theme.stroke,
        child: ColoredBox(color: theme.colors.metal.withValues(alpha: 0.55)),
      ),
    );
  }
}

class _GroupButton extends StatelessWidget {
  const _GroupButton({
    required this.item,
    required this.iconOnly,
    required this.style,
  });

  final LacquerButtonGroupItem item;
  final bool iconOnly;
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: item.onPressed,
      semanticLabel: iconOnly ? lacquerTextOf(item.label) : null,
      excludeSemantics: iconOnly,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) {
          final layered = RawStyleOf([style, theme.buttonStyle], states);
          final off = states.contains(WidgetState.disabled);
          final ink =
              layered.foregroundColor ?? (off ? c.textDisabled : c.text);
          return RawTapTargetPadding(
            child: ConstrainedBox(
              constraints: lacquerConstraints(
                layered,
                minHeight: lacquerGrownHeight(
                  context,
                  theme.metrics.controlHeight,
                ),
                minWidth: iconOnly ? theme.metrics.controlHeight : 56,
              ),
              child: CustomPaint(
                painter: LacquerPlatePainter(
                  LacquerPlate(
                    shape: const RoundedRectangleBorder(),
                    side: off ? lacquerStateSide(layered, theme) : null,
                    colors: c,
                    overlay: lacquerPlateOverlay(
                      v,
                      ink,
                      metal: c.metal,
                      sheen: theme.ornament.polish,
                    ),
                    lines: c.accent,
                    linesT: v.focus,
                    linesInset: 6,
                    stroke: theme.stroke,
                  ),
                  Directionality.of(context),
                ),
                child: Transform.translate(
                  offset: Offset(0, v.press),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        EdgeInsets.symmetric(
                          horizontal: iconOnly
                              ? 0
                              : 18 + theme.density.paddingDelta,
                        ),
                    child: Center(
                      widthFactor: 1,
                      child: iconOnly
                          ? IconTheme.merge(
                              data: IconThemeData(
                                size: layered.iconSize ?? 18,
                                color: ink,
                              ),
                              child: item.icon ?? const SizedBox.shrink(),
                            )
                          : LacquerLabel(
                              icon: item.icon,
                              iconSize: layered.iconSize ?? 16,
                              style: theme.textTheme.button
                                  .copyWith(color: ink)
                                  .merge(layered.textStyle),
                              child: lacquerCaps(item.label),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One choice of a [LacquerToggleGroup].
@immutable
class LacquerToggle<T> {
  /// The choice [value], labelled [label].
  const LacquerToggle({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its label. With [LacquerToggleGroup.iconsOnly], it is the name for a
  /// screen reader.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;
}

/// Toggles side by side in one group. Any number can be on, or one with
/// [multiSelectionEnabled] false.
///
/// ```dart
/// LacquerToggleGroup<String>(toggles: const [LacquerToggle(value: 'b', label: Text('Bold')), LacquerToggle(value: 'i', label: Text('Italic'))], selected: on, onSelectionChanged: setOn)
/// ```
class LacquerToggleGroup<T> extends StatelessWidget {
  /// A group of [toggles] with [selected] on.
  const LacquerToggleGroup({
    super.key,
    required this.toggles,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The toggles, in order.
  final List<LacquerToggle<T>> toggles;

  /// The values that are on.
  final Set<T> selected;

  /// Called with all the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on; false allows one.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// Whether toggles with an icon show only the icon.
  final bool iconsOnly;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.toggleStyle].
  ///
  /// Doesn't use `backgroundColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.toggleStyle],
      {if (onSelectionChanged == null) WidgetState.disabled},
    );
    final side = lacquerStateSide(layered, theme);
    final change = onSelectionChanged;
    final byValue = {for (final t in toggles) t.value: t};
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
      styleSide: side,
      side: BorderSide(
        color: change == null
            ? Color.lerp(c.background, c.text, 0.14)!
            : c.lineStrong,
        width: theme.stroke,
      ),
    );
    final framed =
        layered.shape != null ||
        layered.borderRadius != null ||
        layered.corners != null ||
        side != null;
    return RawSegmentedButton<T>(
      options: [for (final t in toggles) t.value],
      selected: selected,
      onSelectionChanged: change,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      isEnabled: (v) => byValue[v]?.enabled ?? true,
      // Words a screen reader can say for each toggle; any other widget
      // speaks for itself.
      labelOf: toggles.every((t) => lacquerTextOf(t.label) != null)
          ? (v) => lacquerTextOf(byValue[v]?.label) ?? '$v'
          : null,
      semanticLabel: semanticLabel,
      minimumSize: const Size(44, 40),
      layoutBuilder: (context, items) => DecoratedBox(
        // Over the toggles, as a segmented button's rim is: they fill the frame.
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: shape),
        child: ClipPath(
          // An outline the app gives keeps the toggles inside its rim, a
          // chosen one's corners concentric with it.
          clipper: framed
              ? LacquerInsideClipper(
                  shape,
                  shape.side.width,
                  Directionality.of(context),
                )
              : ShapeBorderClipper(
                  shape: shape,
                  textDirection: Directionality.of(context),
                ),
          // No scrollbar over the buttons, as over a strip of tabs.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0)
                        SizedBox(
                          width: theme.stroke,
                          child: ColoredBox(color: c.line),
                        ),
                      item,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, value, states) {
        final toggle = byValue[value]!;
        final iconOnly = iconsOnly && toggle.icon != null;
        return LacquerStateSprings(
          states: states,
          builder: (context, v, _) {
            final at = RawStyleOf([style, theme.toggleStyle], states);
            final plate = lacquerSelectionPlate(
              theme,
              v,
              off: states.contains(WidgetState.disabled),
              shape: const RoundedRectangleBorder(),
              side: states.contains(WidgetState.disabled)
                  ? lacquerStateSide(at, theme)
                  : null,
              bordered: false,
              lacquer: true,
            );
            final ink = layered.foregroundColor ?? plate.ink;
            return lacquerTarget(
              at,
              CustomPaint(
                painter: LacquerPlatePainter(
                  plate.plate,
                  Directionality.of(context),
                ),
                child: ConstrainedBox(
                  constraints: lacquerConstraints(
                    at,
                    minHeight: lacquerGrownHeight(context, 40),
                    minWidth: 44,
                  ),
                  child: Padding(
                    padding:
                        at.padding(Directionality.of(context)) ??
                        EdgeInsets.symmetric(horizontal: iconOnly ? 0 : 16),
                    child: Center(
                      widthFactor: 1,
                      child: iconOnly
                          ? IconTheme.merge(
                              data: IconThemeData(
                                size: at.iconSize ?? 18,
                                color: ink,
                              ),
                              child: toggle.icon ?? const SizedBox.shrink(),
                            )
                          : LacquerLabel(
                              icon: toggle.icon,
                              iconSize: 15,
                              style: theme.textTheme.body
                                  .copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: lacquerTracking(
                                      context,
                                      0.3,
                                    ),
                                    color: ink,
                                  )
                                  .merge(layered.textStyle),
                              child: toggle.label,
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifFalse: 'one choice',
        ),
      );
  }
}

/// One action in a [LacquerSplitButton]'s menu.
typedef LacquerSplitAction = RawSplitAction;

/// A button with a second, narrow one beside it that opens a menu with related
/// [actions].
///
/// ```dart
/// LacquerSplitButton(label: const Text('Save'), onPressed: save, actions: [LacquerSplitAction(label: 'Save a copy', onPressed: saveCopy)])
/// ```
class LacquerSplitButton extends StatelessWidget {
  /// A plain split button.
  const LacquerSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : _kind = LacquerButtonKind.lacquer;

  /// The split button for the main action of a page.
  const LacquerSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : _kind = LacquerButtonKind.primary;

  final LacquerButtonKind _kind;

  /// The label. A text is written in capitals.
  final Widget label;

  /// Called when the button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<LacquerSplitAction> actions;

  /// The name of the menu's button for a screen reader; null uses a standard
  /// one.
  final String? menuLabel;

  /// Its style, over the theme's for its kind of button.
  ///
  /// Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final themed = _kind == LacquerButtonKind.primary
        ? theme.primaryButtonStyle
        : theme.buttonStyle;
    final layered = RawStyleOf([style, themed], const {});
    final look = lacquerButtonLook(theme, _kind, off: false);
    final shape = lacquerShape(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final side = LacquerTheme.of(context).metrics.controlHeight;
    final height = lacquerGrownHeight(context, side);
    return CustomPaint(
      painter: LacquerPlatePainter(
        LacquerPlate(
          shape: shape,
          colors: c,
          fill: layered.backgroundColor ?? look.fill,
          brass: look.brass && layered.backgroundColor == null ? 1 : 0,
          flush: true,
          edge: layered.sideColor ?? look.edge,
          side: layered.side,
          stroke: theme.stroke,
          inlayInset: LacquerTheme.of(context).metrics.inlayInset,
          inlay: look.inlay,
          trim: theme.trim,
          trimColor: look.brass
              ? c.inlayOnMetal
              : look.inlay.a > 0
              ? look.inlay
              : look.edge,
        ),
        Directionality.of(context),
      ),
      child: RawSplitButton(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        label: lacquerTextOf(label) ?? '',
        onPressed: onPressed,
        actions: actions,
        menuLabel: menuLabel,
        minimumSize: Size(side, height),
        // Each part lights up to the button's own outline.
        layoutBuilder: (context, main, toggle) => ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                main,
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: SizedBox(
                    width: theme.stroke,
                    child: ColoredBox(
                      color: (look.brass ? c.inlayOnMetal : look.edge)
                          .withValues(alpha: 0.8),
                    ),
                  ),
                ),
                toggle,
              ],
            ),
          ),
        ),
        buttonBuilder: (context, details) {
          final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
          final main = part == RawSplitPart.main;
          return LacquerStateSprings(
            states: {...states, if (!main && open) WidgetState.pressed},
            builder: (context, v, _) {
              final off = states.contains(WidgetState.disabled);
              final ink = off
                  ? c.textDisabled
                  : (layered.foregroundColor ?? look.ink);
              return RawTapTargetPadding(
                child: ConstrainedBox(
                  constraints: lacquerConstraints(
                    layered,
                    minHeight: height,
                    minWidth: side,
                  ),
                  child: CustomPaint(
                    painter: LacquerPlatePainter(
                      LacquerPlate(
                        shape: const RoundedRectangleBorder(),
                        side: off
                            ? lacquerStateSide(layered.at(states), theme)
                            : null,
                        colors: c,
                        overlay: lacquerPlateOverlay(
                          v,
                          look.brass ? c.onMetal : ink,
                          metal: c.metal,
                          brass: look.brass ? 1 : 0,
                          sheen: theme.ornament.polish,
                          fill: look.fill,
                        ),
                        lines: look.lines,
                        linesT: v.focus,
                        stroke: theme.stroke,
                      ),
                      Directionality.of(context),
                    ),
                    child: Transform.translate(
                      offset: Offset(0, v.press),
                      child: main
                          ? Padding(
                              padding:
                                  layered.padding(Directionality.of(context)) ??
                                  EdgeInsets.symmetric(
                                    horizontal: 20 + theme.density.paddingDelta,
                                  ),
                              child: Center(
                                widthFactor: 1,
                                child: LacquerLabel(
                                  style: theme.textTheme.button
                                      .copyWith(color: ink)
                                      .merge(layered.textStyle),
                                  child: lacquerCaps(label),
                                ),
                              ),
                            )
                          : Center(
                              child: AnimatedRotation(
                                turns: open ? 0.5 : 0,
                                duration: const Duration(milliseconds: 180),
                                child: lacquerGlyph(
                                  context,
                                  RawGlyph.dropdown,
                                  size: layered.iconSize ?? 18,
                                  color: ink,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              );
            },
          );
        },
        itemBuilder: (context, action, states) => LacquerMenuRow(
          label: Text(action.label),
          enabled: !states.contains(WidgetState.disabled),
          highlighted:
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered),
        ),
        surfaceBuilder: (context, info, items) => LacquerMenuReveal(
          animation: info.animation,
          below: info.side != RawPopoverSide.above,
          child: LacquerMenuPanel(
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(EnumProperty<LacquerButtonKind>('kind', _kind))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A text that opens another page or a website.
///
/// ```dart
/// LacquerLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
class LacquerLink extends StatelessWidget {
  /// A link with the text [label].
  const LacquerLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text.
  final Widget label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [LacquerThemeData.textButtonStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.link,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) {
          final layered = RawStyleOf([style, theme.textButtonStyle], states);
          final off = states.contains(WidgetState.disabled);
          final ink =
              layered.foregroundColor ?? (off ? c.textDisabled : c.accent);
          return RawTapTargetPadding(
            child: CustomPaint(
              painter: LacquerPlatePainter(
                LacquerPlate(
                  shape: const RoundedRectangleBorder(),
                  colors: c,
                  lines: c.accent,
                  linesT: v.focus,
                  linesInset: 0,
                  stroke: theme.stroke,
                ),
                Directionality.of(context),
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: LacquerSpacing.small,
                      vertical: 2,
                    ),
                child: Opacity(
                  opacity: 1 - 0.3 * v.press,
                  child: lacquerText(
                    label,
                    style: theme.textTheme.body
                        .copyWith(
                          color: ink,
                          decoration: off ? null : TextDecoration.underline,
                          decorationColor: c.metal.withValues(
                            alpha: 0.5 + 0.5 * v.hover,
                          ),
                          decorationThickness: 1 + 0.6 * v.hover,
                        )
                        .merge(layered.textStyle),
                  ),
                ),
              ),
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// A key on the keyboard, such as ⌘ or Esc, beside a menu row or in help.
///
/// ```dart
/// Row(children: const [LacquerKbd(Text('⌘')), SizedBox(width: 4), LacquerKbd(Text('K'))])
/// ```
class LacquerKbd extends StatelessWidget {
  /// A key with [label].
  const LacquerKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is on the key.
  final Widget label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style. The theme has none for it.
  ///
  /// Doesn't use `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style], const {});
    final said = semanticLabel ?? lacquerTextOf(label);
    return Semantics(
      label: said,
      excludeSemantics: said != null,
      child: ConstrainedBox(
        constraints: lacquerConstraints(look, minWidth: 26, minHeight: 26),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? c.raised,
            shape: lacquerShape(
              theme,
              RawCorner.extraSmall,
              side: BorderSide(
                color: c.metal.withValues(alpha: 0.7),
                width: theme.stroke,
              ),
              styleSide: look.side,
              corners: look.corners,
              shape: look.shape,
              borderRadius: look.borderRadius,
            ),
          ),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  LacquerSpacing.small,
                  3,
                  LacquerSpacing.small,
                  4,
                ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: RawCapCenter(
                capHeightFactor: lacquerCapHeightFactor,
                child: lacquerText(
                  label,
                  style: theme.textTheme.label
                      .copyWith(
                        color: look.foregroundColor ?? c.text,
                        letterSpacing: lacquerTracking(context, 0.4),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(look.textStyle),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
