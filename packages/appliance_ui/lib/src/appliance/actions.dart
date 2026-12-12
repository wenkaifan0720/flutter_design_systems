/// Appliance's other actions: [ApplianceToolbar] (keys set in one moulded
/// strip), [ApplianceToggleGroup] (keys that latch down), [ApplianceSplitButton]
/// (a key with its own menu key moulded beside it), [ApplianceLink] (words
/// printed in the signal's text colour) and [ApplianceKbd] (a small key cap naming a
/// key on the keyboard).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'menus.dart';
import 'select.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/slot.dart';
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawSplitAction;

/// The trough a strip of keys is set in: sunk into the panel, the keys
/// standing in it [ApplianceMetrics.capInset] from its border, concentric.
ApplianceSurfaceDecoration _strip(ApplianceThemeData theme) =>
    ApplianceSurfaceDecoration.well(
      theme.colors,
      radius: theme.radiusTrough,
      fill: theme.colors.trough,
    );

/// A key's corner inside the strip: the trough's, less the space between.
double _keyInStrip(ApplianceThemeData theme) =>
    theme.radiusTrough - ApplianceMetrics.capInset;

/// A toolbar: keys set side by side in one moulded strip, as the controls of
/// a device sit in one recess. Each child is a key ([ApplianceIconButton],
/// [ApplianceButton]); the strip holds them [ApplianceMetrics.capInset] from
/// its border.
///
/// Along a row the keys run on to a second row in the strip when the first
/// runs out of room.
///
/// The strip is one Tab stop: Tab enters on the key last used, else the
/// first, and the next Tab leaves. Left and Right (Up and Down down a
/// column) move between the keys, round the ends, mirrored right to left;
/// Home and End go to the first and the last; keys that are off are passed
/// over. It is one toolbar to a screen reader, named by [semanticLabel].
///
/// ```dart
/// ApplianceToolbar(semanticLabel: 'Text', children: [ApplianceIconButton(icon: const Icon(IconData(0x42)), semanticLabel: 'Bold', onPressed: () {})])
/// ```
class ApplianceToolbar extends StatelessWidget {
  /// A strip holding [children].
  const ApplianceToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.style,
  });

  /// The keys.
  final List<Widget> children;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Whether the keys stand in a row or a column.
  final Axis direction;

  /// Its style, over [ApplianceThemeData.toggleStyle]: fill (the strip).
  ///
  /// `textStyle` and `iconSize` don't apply: the keys in it are the app's own,
  /// with their own styles.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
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

/// One key of an [ApplianceToggleGroup]: its legend, a glyph, or both.
@immutable
class ApplianceToggleOption<T> {
  /// The key for [value].
  const ApplianceToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.showLabel = true,
    this.enabled = true,
  });

  /// What choosing it means.
  final T value;

  /// Its name, printed on the key: a [Text] in Appliance's lettering (its
  /// words said to a screen reader), or any widget as given.
  final Widget label;

  /// A glyph on the key.
  final Widget? icon;

  /// Whether the key prints [label] (false: the glyph alone, the label said
  /// only to a screen reader).
  final bool showLabel;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Toggle buttons in one row, for one choice or several.
///
/// A row of latching keys in one strip: pressed, a key stays down with its
/// lamp lit until it is pressed again (or, for one choice, until another is
/// pressed). Bold, italic and underline; a list's view; the days a timer
/// runs.
///
/// [multiSelectionEnabled] lets any number stay down; otherwise one does,
/// and a screen reader hears a radio group. Tab reaches the strip once; the
/// arrows move along it; Space and Enter press.
///
/// Reads [style] in each key's states, then [ApplianceThemeData.buttonStyle].
///
/// ```dart
/// ApplianceToggleGroup<String>(options: const [ApplianceToggleOption(value: 'day', label: Text('Day')), ApplianceToggleOption(value: 'week', label: Text('Week'))], selected: const {'day'}, onSelectionChanged: (next) {})
/// ```
class ApplianceToggleGroup<T> extends StatelessWidget {
  /// A strip of latching keys over [options].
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

  /// The keys.
  final List<ApplianceToggleOption<T>> options;

  /// The keys down.
  final Set<T> selected;

  /// Called with the keys down after a press; null disables the strip.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether any number of keys may stay down.
  final bool multiSelectionEnabled;

  /// Whether every key may come up.
  final bool emptySelectionAllowed;

  /// The strip's name for a screen reader.
  final String? semanticLabel;

  /// Each key's style, over [ApplianceThemeData.buttonStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// A split button: a main action and a menu of related ones.
///
/// A key with a second, narrow key moulded beside it at a parting line: the
/// first does the usual thing, the second opens a menu of the others ("Save"
/// and "Save as", "Save a copy").
///
/// [filled] makes both halves the signal key, for a screen's main action.
/// A null [onPressed] disables the main half; an action with a null
/// `onPressed` stands greyed in the menu.
///
/// ```dart
/// ApplianceSplitButton(label: const Text('Add to basket'), onPressed: () {}, actions: [RawSplitAction(label: 'Add to a list', onPressed: () {})])
/// ```
class ApplianceSplitButton extends StatelessWidget {
  /// A split key: [label] and a menu of [actions].
  const ApplianceSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.filled = false,
    this.menuLabel,
    this.style,
  });

  /// The main half's legend: a [Text] in Appliance's lettering (its text
  /// said to a screen reader), or any widget as given.
  final Widget label;

  /// What the main half does; null disables it.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<RawSplitAction> actions;

  /// Whether both halves are the signal key.
  final bool filled;

  /// The menu key's name for a screen reader.
  final String? menuLabel;

  /// Its style, over [ApplianceThemeData.filledButtonStyle]: textStyle.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`, `shadows`
  /// and `tapTargetSize`.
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
        label: Text(action.label),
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

/// A key's surface as Appliance draws it in a state: the plain key or the
/// signal key ([filled]), [down] when held or latched, level, matte and
/// greyed when [disabled], its border backlit when [focused].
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

/// Words that go somewhere: printed in the signal's text colour and underlined, the
/// pointer a hand over them. A press darkens them to the print; the focus
/// bezel rings them for the keyboard.
///
/// A null [onPressed] prints them greyed, without the line.
///
/// ```dart
/// ApplianceLink(const Text('Delivery and returns'), onPressed: () {})
/// ```
class ApplianceLink extends StatelessWidget {
  /// A link reading [label].
  const ApplianceLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.style,
    this.focusNode,
  });

  /// The text: a [Text] printed as a link, or any widget as given.
  final Widget label;

  /// Where it goes; null disables it.
  final VoidCallback? onPressed;

  /// Its style, over [ApplianceThemeData.linkStyle].
  ///
  /// `side`, `shape`, `borderRadius`, `corners`, `depth` and `shadows` don't
  /// apply: a link is printed words, with no surface to shape or raise.
  ///
  /// Reads only `foreground`, `textStyle` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return RawButton(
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
        return applianceTapTarget(
          context,
          layered,
          child: AnimatedApplianceSurface(
            decoration: ApplianceSurfaceDecoration(
              top: c.surface.withValues(alpha: 0),
              bottom: c.surface.withValues(alpha: 0),
              radius: BorderRadius.circular(ApplianceSpacing.tight),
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
          ),
        );
      },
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

/// A key on the keyboard, named: a small moulded key cap with its legend
/// ("Esc", "Ctrl", "K"). It shows a shortcut; it does not press.
///
/// [ApplianceKbd.shortcut] shows a whole shortcut, a cap for each key, as
/// the platform writes it (Cmd and Option on Apple's platforms, Ctrl and
/// Alt elsewhere), and a screen reader hears it as one.
///
/// ```dart
/// const Row(children: [ApplianceKbd(Text('Ctrl')), ApplianceKbd(Text('K'))])
/// ```
class ApplianceKbd extends StatelessWidget {
  /// A cap reading [label].
  const ApplianceKbd(this.label, {super.key, this.style}) : shortcut = null;

  /// A cap for each key of [shortcut], in the platform's order and words.
  ///
  /// ```dart
  /// const ApplianceKbd.shortcut(SingleActivator(LogicalKeyboardKey.keyK, control: true))
  /// ```
  const ApplianceKbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    super.key,
    this.style,
  }) : label = null;

  /// The key's legend: a [Text] in the cap's lettering, or any widget as
  /// given; null for a [shortcut].
  final Widget? label;

  /// The shortcut shown, a cap a key; null for one key's [label].
  final MenuSerializableShortcut? shortcut;

  /// Its style, over [ApplianceThemeData.tagStyle]: foreground, textStyle.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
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
