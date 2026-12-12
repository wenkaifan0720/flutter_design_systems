/// Lacquer's other actions: buttons set side by side in one strung plate
/// (a button group), toggles that turn to a lacquer plaque (a toggle group),
/// the split button, the link and the key cap that names a key.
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
  /// A button reading [label] that does [onPressed]; null turns it off.
  const LacquerButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its text; with [LacquerButtonGroup.iconsOnly], its name to a screen
  /// reader.
  final Widget label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// A glyph before the text.
  final Widget? icon;
}

/// Buttons set side by side in one lacquer plate strung with brass, a brass
/// hairline between each: a toolbar. Each button lifts under a hover, sinks
/// under a press and raises its two inlaid focus lines on its own.
///
/// It stands a control's height, level with the fields and buttons beside
/// it; buttons too wide for the row scroll along the plate.
///
/// ```dart
/// LacquerButtonGroup(items: [LacquerButtonGroupItem(label: const Text('Copy'), onPressed: copy), LacquerButtonGroupItem(label: const Text('Share'), onPressed: share)])
/// ```
class LacquerButtonGroup extends StatelessWidget {
  /// A plate of [items].
  const LacquerButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.style,
  });

  /// The buttons, in order.
  final List<LacquerButtonGroupItem> items;

  /// Whether the buttons show their glyphs alone (each item needs an icon).
  final bool iconsOnly;

  /// Overrides, over [LacquerThemeData.buttonStyle]: `fill` the plate,
  /// `foreground` the text, `side` its border, `shape` (as given),
  /// `borderRadius` or `corners` (each corner's step in the theme's scale)
  /// its outline.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
  /// A choice standing for [value], showing [label].
  const LacquerToggle({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// What turning it on means.
  final T value;

  /// Its text; with [LacquerToggleGroup.iconsOnly], its name to a screen
  /// reader.
  final Widget label;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether it can be pressed.
  final bool enabled;
}

/// Toggles side by side in one plate within a brass border: what is on stands
/// on a plaque of the palette's lacquer, as a chosen tab does. Any number
/// at once (bold, italic), each a toggle a screen reader hears on or off;
/// or, with [multiSelectionEnabled] false, one of several.
///
/// ```dart
/// LacquerToggleGroup<String>(toggles: const [LacquerToggle(value: 'b', label: Text('Bold')), LacquerToggle(value: 'i', label: Text('Italic'))], selected: on, onSelectionChanged: setOn)
/// ```
class LacquerToggleGroup<T> extends StatelessWidget {
  /// A plate of [toggles], [selected] on.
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

  /// Called with the new set of values on; null turns the group off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether any number may be on; false makes it one choice of several.
  final bool multiSelectionEnabled;

  /// Whether every toggle may be off at once.
  final bool emptySelectionAllowed;

  /// Whether the toggles show their glyphs alone.
  final bool iconsOnly;

  /// The group's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.toggleStyle]: `foreground` the
  /// text, `side` its border, `shape` (as given), `borderRadius` or
  /// `corners` (each corner's step in the theme's scale) its outline.
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `foreground`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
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

/// A button with its menu beside it, one plate: the main action, a brass
/// hairline, then a narrow part with a chevron that opens the other
/// actions on a lacquer menu. Each part lifts, sinks and shows its focus on
/// its own. [LacquerSplitButton.primary] is the screen's main action.
///
/// ```dart
/// LacquerSplitButton(label: const Text('Save'), onPressed: save, actions: [LacquerSplitAction(label: 'Save a copy', onPressed: saveCopy)])
/// ```
class LacquerSplitButton extends StatelessWidget {
  /// A lacquer split button.
  const LacquerSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : _kind = LacquerButtonKind.lacquer;

  /// The primary split button: the screen's main action.
  const LacquerSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : _kind = LacquerButtonKind.primary;

  final LacquerButtonKind _kind;

  /// The main action's text (set in tracked capitals).
  final Widget label;

  /// The main action; null turns the main part off (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<LacquerSplitAction> actions;

  /// The menu part's name to a screen reader.
  final String? menuLabel;

  /// Overrides, over the theme's button style: `fill` the plate,
  /// `foreground` the text, `edge` and `side` its border, `shape` (as
  /// given), `borderRadius` or `corners` its outline.
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
        label: lacquerTextOf(label) ?? '',
        onPressed: onPressed,
        actions: actions,
        menuLabel: menuLabel,
        minimumSize: Size(side, height),
        layoutBuilder: (context, main, toggle) => IntrinsicHeight(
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
                    color: (look.brass ? c.inlayOnMetal : look.edge).withValues(
                      alpha: 0.8,
                    ),
                  ),
                ),
              ),
              toggle,
            ],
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
                        linesInset: main ? 8 : 5,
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
        surfaceBuilder: (context, info, items) => LacquerMenuPanel(
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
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

/// A link: text in brass with a fine brass line under them, for a way
/// somewhere else in running text or under a form. A hover draws the line
/// full, a press dims the text; keyboard focus raises two slim inlaid
/// lines at the text's ends.
///
/// ```dart
/// LacquerLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
class LacquerLink extends StatelessWidget {
  /// A link reading [label] that does [onPressed]; null turns it off.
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

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Overrides, over [LacquerThemeData.textButtonStyle]: `foreground` the
  /// text, `textStyle` their style, `padding` the space round them.
  /// `side`, `shape`, `borderRadius` and `corners` don't apply: a link
  /// is text with an underline, never an outline.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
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

/// A key cap that names a key on the keyboard (⌘, K, Esc), as a shortcut is
/// written beside a menu row or in help: a small lacquer plate in a brass
/// border, its figure in the figure typeface.
///
/// ```dart
/// Row(children: const [LacquerKbd(Text('⌘')), SizedBox(width: 4), LacquerKbd(Text('K'))])
/// ```
class LacquerKbd extends StatelessWidget {
  /// A key cap reading [label].
  const LacquerKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is printed on the cap.
  final Widget label;

  /// What a screen reader says for it; null, [label].
  final String? semanticLabel;

  /// Overrides: `fill` the cap, `side` its border, `shape`, `borderRadius` or
  /// `corners` its outline, `padding` round the text, `foreground` and
  /// `textStyle` the text.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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
