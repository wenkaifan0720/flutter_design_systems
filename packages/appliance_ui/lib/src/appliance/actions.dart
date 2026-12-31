/// Buttons and links beyond [ApplianceButton]: [ApplianceToolbar],
/// [ApplianceToggleGroup], [ApplianceSplitButton], [ApplianceLink] and
/// [ApplianceKbd].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'menus.dart';
import 'select.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/menu_paint.dart' show applianceIconColumn;
import 'shared/slot.dart';
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawSplitAction;

/// The background of a group of buttons.
ApplianceSurfaceDecoration _strip(ApplianceThemeData theme) =>
    ApplianceSurfaceDecoration.well(
      theme.colors,
      radius: theme.radiusTrough,
      fill: theme.colors.trough,
    );

/// The corner radius of a button in a group, which follows that of the group.
double _keyInStrip(ApplianceThemeData theme) =>
    theme.radiusTrough - ApplianceMetrics.capInset;

/// A toolbar: buttons in one group, as [ApplianceIconButton]s. They go on in a
/// second row when they don't fit in one.
///
/// It is one Tab stop. The arrow keys move between the buttons, Home and End go
/// to the first and the last, and disabled ones are skipped. From a search
/// field or a slider in it, Tab goes on to the next control. A screen reader
/// reads it as a toolbar with [semanticLabel].
///
/// ```dart
/// ApplianceToolbar(semanticLabel: 'Text', children: [ApplianceIconButton(icon: const Icon(IconData(0x42)), semanticLabel: 'Bold', onPressed: () {})])
/// ```
class ApplianceToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const ApplianceToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.style,
  });

  /// The buttons, in order.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons stand in a row or a column.
  final Axis direction;

  /// Its style, over [ApplianceThemeData.toggleStyle].
  ///
  /// Doesn't use `foregroundColor` and `textStyle`, as the buttons in it have
  /// styles of their own.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final look = RawStyleOf([style, theme.toggleStyle], const {});
    final textDirection = Directionality.of(context);
    final outer = applianceOuterCorners(
      theme,
      look,
      theme.radiusKey + ApplianceMetrics.capInset,
      textDirection,
    );
    final padding =
        look.padding(textDirection) ??
        const EdgeInsets.all(ApplianceMetrics.capInset);
    // One Tab stop; the arrows along it, Home and End move between the keys.
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: look.constrain(
        ApplianceSurface(
          // A style's corners shape the strip; the keys in it stand
          // concentric with them unless their own style gives them a shape.
          decoration: look
              .borderOn(_strip(theme))
              .copyWith(
                radius: BorderRadius.circular(
                  theme.radiusKey + ApplianceMetrics.capInset,
                ),
                top: look.backgroundColor,
                bottom: look.backgroundColor,
                borderRadius: outer,
              ),
          child: Padding(
            padding: padding,
            child: ApplianceNest(
              fills: ApplianceNested.key,
              outer: outer,
              inset: [
                padding.left,
                padding.top,
                padding.right,
                padding.bottom,
              ].reduce((a, b) => a < b ? a : b),
              // Along a row the keys run on to a second row in the strip
              // when the first runs out of room (large text on a phone).
              child: direction == Axis.horizontal
                  ? Wrap(
                      spacing: ApplianceMetrics.capInset,
                      runSpacing: ApplianceMetrics.capInset,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: children,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: ApplianceMetrics.capInset,
                      children: children,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty<Axis>('direction', direction));
  }
}

/// An option of an [ApplianceToggleGroup].
@immutable
class ApplianceToggleOption<T> {
  /// An option for [value].
  const ApplianceToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.showLabel = true,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its label: a [Text] or any widget. A screen reader reads it also when it
  /// doesn't show.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the label shows, and not only the icon.
  final bool showLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Buttons side by side that stay down when chosen, with a light on: one of
/// them, or any number with [multiSelectionEnabled].
///
/// It is one Tab stop. The arrow keys move between the buttons, and Space or
/// Enter presses one.
///
/// ```dart
/// ApplianceToggleGroup<String>(options: const [ApplianceToggleOption(value: 'day', label: Text('Day')), ApplianceToggleOption(value: 'week', label: Text('Week'))], selected: const {'day'}, onSelectionChanged: (next) {})
/// ```
class ApplianceToggleGroup<T> extends StatelessWidget {
  /// Buttons for [options].
  const ApplianceToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<ApplianceToggleOption<T>> options;

  /// The values of the chosen options.
  final Set<T> selected;

  /// Called with the chosen values after a press; null disables all.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be chosen at once.
  final bool multiSelectionEnabled;

  /// Whether the last chosen one can be deselected.
  final bool emptySelectionAllowed;

  /// The strip's name for a screen reader.
  final String? semanticLabel;

  /// The style of each button, over [ApplianceThemeData.buttonStyle].
  ///
  /// Also uses `iconSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final byValue = {for (final o in options) o.value: o};
    final grown = applianceGrownHeight(context, theme.controlHeight);
    final height = grown - 2 * ApplianceMetrics.capInset;
    // A style's corners shape the strip's outer corners; every key in it
    // stands concentric with them.
    final outer = applianceOuterCorners(
      theme,
      RawStyleOf([style, theme.buttonStyle], const {}),
      theme.radiusTrough,
      Directionality.of(context),
    );
    return ApplianceSurface(
      decoration: _strip(theme).copyWith(borderRadius: outer),
      // Each key reaches over the strip's inset above and below it: the
      // strip's whole height is its target.
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ApplianceMetrics.capInset,
        ),
        child: RawSegmentedButton<T>(
          options: [for (final o in options) o.value],
          selected: selected,
          onSelectionChanged: onSelectionChanged,
          multiSelectionEnabled: multiSelectionEnabled,
          emptySelectionAllowed: emptySelectionAllowed,
          isEnabled: (v) => byValue[v]?.enabled ?? false,
          labelOf: (v) => applianceTextOf(byValue[v]?.label) ?? '$v',
          semanticLabel: semanticLabel,
          minimumSize: Size(
            theme.controlHeight - 2 * ApplianceMetrics.capInset,
            grown,
          ),
          // One row while the keys fit; with large words, a second row of
          // keys in the same strip rather than keys past its end. Each key
          // reaches over the inset above and below it, so a row takes back
          // one inset: the rows' faces stand as far apart as the keys'.
          layoutBuilder: (context, items) => Wrap(
            spacing: ApplianceMetrics.capInset,
            runSpacing: -ApplianceMetrics.capInset,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: items,
          ),
          itemBuilder: (context, value, states) {
            final option = byValue[value]!;
            final layered = RawStyleOf([style, theme.buttonStyle], states);
            final down = states.contains(WidgetState.selected);
            final disabled = states.contains(WidgetState.disabled);
            final held = states.contains(WidgetState.pressed);
            final own = _keyInStrip(theme);
            final base = down || held
                ? ApplianceSurfaceDecoration.keyDown(c, radius: own)
                : ApplianceSurfaceDecoration.key(c, radius: own);
            final face = layered.on(
              (disabled && !down ? base.asDisabled(c) : base).copyWith(
                foreground: disabled ? c.textDisabled : c.text,
                focus: states.contains(WidgetState.focused)
                    ? c.focus
                    : c.focus.withValues(alpha: 0),
                borderRadius: outer == null
                    ? null
                    : applianceNestedCorners(
                        outer,
                        inset: ApplianceMetrics.capInset,
                      ),
              ),
              corners: false,
              colors: c,
            );
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: ApplianceMetrics.capInset,
              ),
              // The key's height, or taller as its words grow.
              child: ConstrainedBox(
                constraints: layered.boxOf(BoxConstraints(minHeight: height)),
                child: AnimatedApplianceSurface(
                  decoration: face,
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ApplianceSpacing.medium,
                          vertical: ApplianceSpacing.tight,
                        ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Out of use, a key down keeps its lamp lit in the
                        // disabled print, as a radio's does.
                        ApplianceLamp(
                          lit: down,
                          size: theme.lamp.size - 2,
                          color: disabled ? c.textDisabled : null,
                        ),
                        if (option.icon != null) ...[
                          const SizedBox(width: ApplianceSpacing.small),
                          IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 18,
                              color: face.foreground,
                            ),
                            child: option.icon!,
                          ),
                        ],
                        if (option.showLabel) ...[
                          const SizedBox(width: ApplianceSpacing.small),
                          applianceSlot(
                            option.label,
                            layered.text(
                              theme.textTheme.label.copyWith(
                                color: face.foreground,
                              ),
                            ),
                            (words, style) => RawCapCenter(
                              capHeightFactor: theme.capHeightFactor,
                              child: Text(words, maxLines: 1, style: style),
                            ),
                            maxLines: 1,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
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
          ifTrue: 'multiple',
        ),
      );
  }
}

/// A button with a second one beside it that opens a menu with other actions,
/// as "Save" with "Save as" and "Save a copy".
///
/// ```dart
/// ApplianceSplitButton(label: const Text('Add to basket'), onPressed: () {}, actions: [RawSplitAction(label: 'Add to a list', onPressed: () {})])
/// ```
class ApplianceSplitButton extends StatelessWidget {
  /// A button with [label] and a menu with [actions].
  const ApplianceSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.filled = false,
    this.menuLabel,
    this.style,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Called when the button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The actions in the menu. One without an `onPressed` is disabled.
  final List<RawSplitAction> actions;

  /// Whether both look as the main button of a page.
  final bool filled;

  /// The name of the button that opens the menu, for a screen reader.
  final String? menuLabel;

  /// Its style, over [ApplianceThemeData.filledButtonStyle].
  ///
  /// Doesn't use `backgroundColor` and `foregroundColor`. Also uses
  /// `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).filledButtonStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final height = applianceGrownHeight(context, theme.controlHeight);
    final r = Radius.circular(theme.radiusKey);
    // A style's corners shape the pair's outer corners: the main key's start
    // ones and the menu key's end ones; the seam between them stays square.
    final outer = applianceOuterCorners(
      theme,
      look,
      theme.radiusKey,
      Directionality.of(context),
    );
    return RawSplitButton(
      label: applianceTextOf(label) ?? '',
      labelWidget: label,
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size(theme.controlHeight, height),
      layoutBuilder: (context, main, menu) => IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            main,
            SizedBox(width: theme.moulding.seamWidth),
            menu,
          ],
        ),
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, :isOpen) = details;
        final main = part == RawSplitPart.main;
        final disabled = states.contains(WidgetState.disabled);
        final down = states.contains(WidgetState.pressed) || (!main && isOpen);
        final radius = main
            ? BorderRadiusDirectional.horizontal(start: r)
            : BorderRadiusDirectional.horizontal(end: r);
        final face = look
            .at(states)
            .borderOn(
              applianceKeyDecoration(
                c,
                filled: filled,
                down: down,
                disabled: disabled,
                focused: states.contains(WidgetState.focused),
                radius: theme.radiusKey,
              ),
              colors: c,
            )
            .copyWith(
              radius: radius.resolve(Directionality.of(context)),
              borderRadius: outer == null
                  ? null
                  : main
                  ? BorderRadiusDirectional.only(
                      topStart: outer.topStart,
                      bottomStart: outer.bottomStart,
                    )
                  : BorderRadiusDirectional.only(
                      topEnd: outer.topEnd,
                      bottomEnd: outer.bottomEnd,
                    ),
            );
        // A style's sizes hold the keys: their height, and the main key's
        // width where it gives one.
        final box = look.sizeOf(Size(theme.controlHeight, height));
        final wide = look.fixedSize?.width.isFinite ?? false;
        return applianceTapTarget(
          context,
          look,
          child: SizedBox(
            height: box.height,
            width: main
                ? (wide ? box.width : null)
                : look.sizeOf(Size(0, theme.controlHeight)).height -
                      ApplianceSpacing.small,
            child: AnimatedApplianceSurface(
              decoration: face,
              child: main
                  ? Padding(
                      padding:
                          look.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: ApplianceSpacing.large,
                          ),
                      child: Center(
                        widthFactor: 1,
                        child: applianceSlot(
                          label,
                          look
                              .text(theme.textTheme.label)
                              .copyWith(
                                color: face.foreground,
                                fontWeight: filled ? FontWeight.w600 : null,
                              ),
                          (words, style) => RawCapCenter(
                            capHeightFactor: theme.capHeightFactor,
                            child: Text(
                              words,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style,
                            ),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                  : Center(
                      child: applianceGlyph(
                        context,
                        RawGlyph.expand,
                        size: 16,
                        color: face.foreground,
                      ),
                    ),
            ),
          ),
        );
      },
      itemBuilder: (context, action, states) => ApplianceMenuRow(
        label: action.labelWidget ?? Text(action.label),
        leading: applianceIconColumn(action.leading, [
          for (final other in actions) other.leading,
        ]),
        states: states,
        enabled: action.enabled,
      ),
      surfaceBuilder: (context, info, items) => ApplianceMenuReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ApplianceMenuPlate(
          maxHeight: info.maxSize.height,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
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
      ..add(IntProperty('actions', actions.length))
      ..add(FlagProperty('filled', value: filled, ifTrue: 'filled'));
  }
}

/// The surface of a button in one of its states: the main button when [filled],
/// pressed or chosen when [down], and with a light round it when [focused].
ApplianceSurfaceDecoration applianceKeyDecoration(
  ApplianceColors c, {
  bool filled = false,
  bool down = false,
  bool disabled = false,
  bool focused = false,
  double radius = 10,
}) {
  final focus = focused ? c.focus : c.focus.withValues(alpha: 0);
  if (disabled) {
    return ApplianceSurfaceDecoration.key(
      c,
      radius: radius,
    ).asDisabled(c).copyWith(focus: focus);
  }
  if (!filled) {
    return (down
            ? ApplianceSurfaceDecoration.keyDown(c, radius: radius)
            : ApplianceSurfaceDecoration.key(c, radius: radius))
        .copyWith(focus: focus);
  }
  return ApplianceSurfaceDecoration(
    top: down ? Color.lerp(c.signalBottom, c.shade, 0.08)! : c.signalTop,
    bottom: down ? Color.lerp(c.signalTop, c.shade, 0.04)! : c.signalBottom,
    lift: down ? -0.5 : 1,
    travel: down ? 1 : 0,
    radius: BorderRadius.circular(radius),
    foreground: c.onSignal,
    focus: focus,
  );
}

/// A link: underlined text in the accent colour.
///
/// ```dart
/// ApplianceLink(const Text('Delivery and returns'), onPressed: () {})
/// ```
class ApplianceLink extends StatelessWidget {
  /// A link with [label].
  const ApplianceLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.style,
    this.focusNode,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Called when pressed; null disables it, without the line.
  final VoidCallback? onPressed;

  /// Its style, over [ApplianceThemeData.linkStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    // Set in a paragraph (a WidgetSpan), it is a run of its words: the paragraph scales it with the reader's text size,
    // and it stands no taller than the line, where a target of its own would open a gap.
    final inLine =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: applianceTextOf(label),
      excludeSemantics: applianceTextOf(label) != null,
      role: RawButtonRole.link,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.linkStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final ink =
            layered.foregroundColor ??
            (disabled
                ? c.textDisabled
                : states.contains(WidgetState.pressed)
                ? c.text
                : c.signalText);
        final words = AnimatedApplianceSurface(
          decoration: ApplianceSurfaceDecoration(
            top: c.surface.withValues(alpha: 0),
            bottom: c.surface.withValues(alpha: 0),
            radius: BorderRadius.circular(
              applianceTightCorner(theme, ApplianceSpacing.tight),
            ),
            foreground: ink,
            focus: states.contains(WidgetState.focused)
                ? c.focus
                : c.focus.withValues(alpha: 0),
          ),
          child: applianceSlot(
            label,
            layered.text(
              theme.textTheme.body.copyWith(
                color: ink,
                decoration: disabled ? null : TextDecoration.underline,
                decorationColor: ink,
              ),
            ),
            (words, style) => Text(words, style: style),
          ),
        );
        return inLine
            ? words
            : applianceTapTarget(context, layered, child: words);
      },
    );
    return inLine ? MediaQuery.withNoTextScaling(child: link) : link;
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

/// A key of the keyboard, to show a shortcut. It can't be pressed.
/// [ApplianceKbd.shortcut] shows a whole shortcut as the platform writes it,
/// with Cmd on Apple's and Ctrl on others.
///
/// ```dart
/// const Row(children: [ApplianceKbd(Text('Ctrl')), ApplianceKbd(Text('K'))])
/// ```
class ApplianceKbd extends StatelessWidget {
  /// A key with [label].
  const ApplianceKbd(this.label, {super.key, this.style}) : shortcut = null;

  /// A key for each part of [shortcut]. A screen reader reads them as one.
  ///
  /// ```dart
  /// const ApplianceKbd.shortcut(SingleActivator(LogicalKeyboardKey.keyK, control: true))
  /// ```
  const ApplianceKbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    super.key,
    this.style,
  }) : label = null;

  /// The label: a [Text] or any widget; null for a [shortcut].
  final Widget? label;

  /// The shortcut; null for a single key.
  final MenuSerializableShortcut? shortcut;

  /// Its style, over [ApplianceThemeData.tagStyle].
  ///
  /// Doesn't use `backgroundColor`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final keys = shortcut;
    if (keys == null) return _cap(context, label ?? const SizedBox.shrink());
    // Barlow draws no ⌘ ⌥ ⇧ ⌃: Apple's keys go by their names.
    final caps = rawShortcutKeys(context, keys, appleSymbols: false);
    return Semantics(
      label: rawShortcutLabel(context, keys, appleSymbols: false),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, k) in caps.indexed) ...[
              if (i > 0) const SizedBox(width: ApplianceSpacing.nudge),
              _cap(context, Text(k)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cap(BuildContext context, Widget legend) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).tagStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final t = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ApplianceSpacing.hair,
        vertical: ApplianceSpacing.nudge,
      ),
      child: ApplianceSurface(
        // A keycap's corner, two under a small key's; a style's corners
        // shape it.
        decoration: look.borderOn(
          applianceCornersOn(
            ApplianceSurfaceDecoration.key(
              theme.colors,
              radius: theme.radiusSmallKey - 2,
            ).copyWith(lift: 0.6),
            look,
          ),
        ),
        child: ConstrainedBox(
          constraints: look.boxOf(
            const BoxConstraints(minWidth: 24, minHeight: 24),
          ),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: ApplianceSpacing.small),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: applianceSlot(
                legend,
                look
                    .text(t.legend)
                    .copyWith(
                      color: look.foregroundColor ?? theme.colors.text,
                      letterSpacing: 0,
                    ),
                (words, style) => Text(words, style: style),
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
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      );
  }
}
