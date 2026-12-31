/// More buttons: floating buttons, toolbars, toggle buttons, split buttons,
/// links and keyboard keys.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/control_light.dart';
import 'parts/named_key.dart';
import 'parts/corners.dart';
import 'parts/strip.dart';
import 'menu.dart';
import 'select.dart';
import 'component_themes.dart' show studioMinTapTargetSize;
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

Color _ring(StudioColors c, Set<WidgetState> states) =>
    studioEdgeLight(c, states);

// An ordinary key's face in [states]; [latched] holds it down.
StudioDecoration _keyFace(
  StudioColors c,
  Set<WidgetState> states, {
  bool latched = false,
  double? radius,
}) {
  final disabled = states.contains(WidgetState.disabled);
  return c.keyDecoration
      .copyWith(
        radius: radius,
        travel: latched || states.contains(WidgetState.pressed) ? 1 : 0,
        fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
        presence: disabled ? studioUnpowered : 1,
        foreground: disabled
            ? c.disabled
            : latched
            ? c.litLegend
            : c.onKey,
        focus: _ring(c, states),
      )
      .backlitIf(
        c,
        latched && !disabled,
        focused: states.contains(WidgetState.focused),
      );
}

// The graphite main key's face in [states]; disabled, an ordinary disabled
// key with its lamp out.
StudioDecoration _litFace(
  StudioColors c,
  Set<WidgetState> states,
  double radius,
) => states.contains(WidgetState.disabled)
    ? _keyFace(c, states, radius: radius)
    : c.litKeyDecoration.copyWith(
        radius: radius,
        travel: states.contains(WidgetState.pressed) ? 1 : 0,
        foreground: c.onLitKey,
        focus: _litRing(c, states),
      );

// The graphite key's focus light: in light mode its deep cast shadow lies under
// its lower edge, so the amber is deepened to read over it.
Color _litRing(StudioColors c, Set<WidgetState> states) {
  final ring = _ring(c, states);
  if (c.brightness == Brightness.dark) return ring;
  final hsl = HSLColor.fromColor(ring);
  return hsl
      .withLightness(hsl.lightness * 0.7)
      .toColor()
      .withValues(alpha: ring.a);
}

List<Shadow>? _glow(Color light, bool on) =>
    on ? [Shadow(color: light.withValues(alpha: 0.45), blurRadius: 6)] : null;

/// A floating action button that looks as the main button does. Use one on a page,
/// for its main action. [StudioFloatingKey.extended] has a label too.
///
/// ```dart
/// StudioFloatingKey(icon: const Icon(LucideIcons.mic), tooltip: 'New recording', onPressed: record)
/// ```
class StudioFloatingKey extends StatelessWidget {
  /// A round button with [icon].
  const StudioFloatingKey({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.style,
    this.focusNode,
  }) : label = null;

  /// A button with [icon] and [label].
  const StudioFloatingKey.extended({
    super.key,
    required this.icon,
    required Widget this.label,
    required this.onPressed,
    this.tooltip,
    this.style,
    this.focusNode,
  });

  /// Its icon.
  final Widget icon;

  /// Its label, in [StudioFloatingKey.extended].
  final Widget? label;

  /// What it does, for a screen reader; on a round button it also shows in a
  /// [StudioTooltip]. Null uses the text of [label].
  final String? tooltip;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Its style, over [StudioComponentThemes.floatingKey].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final key = RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: tooltip ?? studioPlainText(label),
      excludeSemantics: true,
      builder: (context, states, _) {
        final layered = RawStyleOf([
          style,
          theme.components.floatingKey,
        ], states);
        final side = layered.heightOf(56);
        // Round, or as round as the theme's scale lets a full corner be.
        final corner = math.min(
          side / 2,
          theme.shapeScheme.corners.fullMaxRadius ?? double.infinity,
        );
        final face = layered
            .on(_litFace(c, states, corner))
            .resolveCorners(theme);
        final light = face.foreground ?? c.onLitKey;
        final on = !states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final glyph = IconTheme.merge(
          data: IconThemeData(
            size: layered.iconSize ?? 22,
            color: light,
            shadows: _glow(light, on),
          ),
          child: icon,
        );
        return AnimatedContainer(
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 120),
          decoration: RawShapeDecoration(
            shape:
                face.shape ??
                StudioCornerShape(
                  face.borderRadius ?? BorderRadius.circular(face.radius),
                ),
            shadows: [
              BoxShadow(
                color: c.shadow.withValues(alpha: night ? 0.6 : 0.28),
                // It stands over the page a margin from its edges: its
                // shadow falls inside them (12 px aside, 16 px below).
                blurRadius: pressed ? 6 : 10,
                offset: Offset(0, pressed ? 3 : 5),
              ),
            ],
          ),
          child: SizedBox(
            height: side,
            width: label == null ? side : null,
            child: AnimatedStudioSurface(
              style: layered,
              states: states,
              decoration: face,
              child: label == null
                  ? Center(child: glyph)
                  : Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsetsDirectional.only(
                            start: StudioSpacing.regular,
                            end: StudioSpacing.large,
                          ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StudioLamp(on: on, color: c.lightInDark, size: 6),
                          const SizedBox(width: StudioSpacing.small),
                          glyph,
                          const SizedBox(width: StudioSpacing.small),
                          RawCapCenter(
                            capHeightFactor: theme.capHeightFactor,
                            child: StudioSlotText(
                              label!,
                              maxLines: 1,
                              style: theme.textTheme.label
                                  .copyWith(
                                    color: light,
                                    fontWeight: FontWeight.w600,
                                    shadows: _glow(light, on),
                                  )
                                  .merge(layered.textStyle),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
    return label == null ? studioNamed(context, tooltip!, child: key) : key;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// One button of a [StudioKeyRow].
@immutable
class StudioKeyRowItem {
  /// A button with [label], or with [icon] alone when [iconOnly] is true.
  const StudioKeyRowItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconOnly = false,
  });

  /// Its label, which is also its name for a screen reader.
  final Widget label;

  /// Called when pressed; null disables this button.
  final VoidCallback? onPressed;

  /// An icon before the label, or in its place with [iconOnly].
  final Widget? icon;

  /// Whether the button shows only its [icon].
  final bool iconOnly;
}

/// A toolbar of buttons side by side in one recess. The buttons don't stay
/// pressed: for that use [StudioToggleBank], and for other controls in a
/// toolbar [StudioToolbar].
///
/// Tab goes to the button used last, and the next Tab leaves the toolbar. Left
/// and right, Home and End move between the buttons.
///
/// ```dart
/// StudioKeyRow(semanticLabel: 'Clip', items: [StudioKeyRowItem(label: Text('Cut'), icon: const Icon(LucideIcons.scissors), onPressed: cut), StudioKeyRowItem(label: Text('Split'), onPressed: split)])
/// ```
class StudioKeyRow extends StatelessWidget {
  /// A toolbar with [items].
  const StudioKeyRow({
    super.key,
    required this.items,
    this.semanticLabel,
    this.style,
  });

  /// The buttons, in order.
  final List<StudioKeyRowItem> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of each button, over [StudioComponentThemes.keyRow].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    const inset = StudioMetrics.recessInset;
    final frame = RawStyleOf([style, theme.components.keyRow], const {});
    final minimumHeight = frame.heightOf(theme.controlHeight);
    final words = frame.text(theme.textTheme.label);
    final height = items.any((item) => !item.iconOnly)
        ? math.max(
            minimumHeight,
            MediaQuery.textScalerOf(context).scale(words.fontSize!) *
                    (words.height ?? 1.2) +
                2 * inset +
                4,
          )
        : minimumHeight;
    // An app's corners take the bank's outer corners; the keys at its ends
    // follow them, concentric, and the joins between keys stay.
    final outer = studioOuterCorners(
      theme,
      frame,
      theme.radiusBank,
      Directionality.of(context),
    );
    return RawToolbar(
      semanticLabel: semanticLabel,
      child: SizedBox(
        height: height,
        child: StudioSurface(
          decoration: c.recessDecoration.copyWith(
            radius: theme.radiusBank,
            borderRadius: outer,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: StudioSpacing.hair),
            child: StudioStrip(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, item) in items.indexed)
                    RawButton(
                      onPressed: item.onPressed,
                      semanticLabel: studioPlainText(item.label),
                      excludeSemantics: true,
                      builder: (context, states, _) {
                        final layered = RawStyleOf([
                          style,
                          theme.components.keyRow,
                        ], states);
                        final keyed = layered.on(
                          _keyFace(c, states, radius: theme.radiusBank - inset),
                        );
                        final face = outer == null
                            ? keyed
                            : keyed.copyWith(
                                borderRadius: studioKeyCorners(
                                  outer,
                                  theme.radiusBank - inset,
                                  inset: inset,
                                  starts: i == 0,
                                  ends: i == items.length - 1,
                                ),
                              );
                        final ink = face.foreground ?? c.onKey;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: StudioSpacing.hair,
                            vertical: inset,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: height - 2 * inset,
                            ),
                            child: AnimatedStudioSurface.inBank(
                              style: layered,
                              states: states,
                              decoration: face,
                              child: Padding(
                                padding:
                                    layered.padding(
                                      Directionality.of(context),
                                    ) ??
                                    EdgeInsets.symmetric(
                                      horizontal: item.iconOnly
                                          ? 0
                                          : StudioSpacing.medium,
                                    ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (item.icon != null)
                                      IconTheme.merge(
                                        data: IconThemeData(
                                          size: layered.iconSize ?? 18,
                                          color: ink,
                                        ),
                                        child: item.icon!,
                                      ),
                                    if (item.icon != null && !item.iconOnly)
                                      const SizedBox(
                                        width: StudioSpacing.tight,
                                      ),
                                    if (!item.iconOnly)
                                      RawCapCenter(
                                        capHeightFactor: theme.capHeightFactor,
                                        child: StudioSlotText(
                                          item.label,
                                          maxLines: 1,
                                          style: theme.textTheme.label
                                              .copyWith(
                                                color: ink,
                                                shadows: theme.legend.shadows(
                                                  c,
                                                  ink,
                                                ),
                                                fontWeight: FontWeight.w500,
                                              )
                                              .merge(layered.textStyle),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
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
    properties.add(IntProperty('items', items.length));
  }
}

/// A toolbar for controls that belong together, as those for the format of a
/// text. Put [StudioIconButton]s, [StudioButton]s and a [StudioToggleBank] in
/// it.
///
/// Tab goes to the control used last, and the next Tab leaves the toolbar. The
/// arrow keys of its [direction], Home and End move between the controls and
/// skip disabled ones. From a search field or a fader in it, Tab goes on to the
/// next control.
///
/// ```dart
/// StudioToolbar(semanticLabel: 'Text formatting', children: [StudioIconButton(icon: const Icon(LucideIcons.bold), tooltip: 'Bold', selected: bold, onPressed: toggleBold)])
/// ```
class StudioToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const StudioToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The controls, in order.
  final List<Widget> children;

  /// The name for a screen reader, as "Text formatting".
  final String? semanticLabel;

  /// Whether the controls stand side by side or one above the other.
  final Axis direction;

  /// Builds a control for those that don't fit, as a [StudioMenu], from the
  /// indexes of the hidden [children]. Null lets the toolbar scroll.
  final RawToolbarOverflowBuilder? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final overflow = overflowBuilder;
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: StudioSurface(
        decoration: theme.colors.recessDecoration.copyWith(
          radius: theme.radiusBank,
        ),
        child: Padding(
          padding: const EdgeInsets.all(StudioMetrics.recessInset),
          child: overflow == null
              // No scrollbar over the controls, as over a strip of tabs.
              ? ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    scrollDirection: direction,
                    child: Flex(
                      direction: direction,
                      mainAxisSize: MainAxisSize.min,
                      spacing: StudioSpacing.hair,
                      children: children,
                    ),
                  ),
                )
              : RawToolbarOverflow(
                  direction: direction,
                  spacing: StudioSpacing.hair,
                  overflowBuilder: overflow,
                  children: children,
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
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        ObjectFlagProperty<RawToolbarOverflowBuilder>.has(
          'overflowBuilder',
          overflowBuilder,
        ),
      );
  }
}

/// Toggle buttons side by side, each with a light. Several can be on at once,
/// unless [multiSelectionEnabled] is false; then a screen reader reads them as
/// radio buttons.
///
/// The arrow keys move between them, and Space or Enter presses one.
///
/// ```dart
/// StudioToggleBank<String>(options: const ['Mute', 'Solo'], selected: on, labelOf: (s) => s, onSelectionChanged: (next) => setState(() => on = next))
/// ```
class StudioToggleBank<T> extends StatelessWidget {
  /// Buttons for [options], of which [selected] are on.
  const StudioToggleBank({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    required this.labelOf,
    this.labelBuilder,
    this.iconOf,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.isEnabled,
    this.semanticLabel,
    this.style,
  });

  /// The values of the buttons, in order.
  final List<T> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the new set; null disables all buttons.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The label of a button, or its name for a screen reader when it shows an
  /// icon.
  final String Function(T value) labelOf;

  /// Builds the label of a button, in place of the text of [labelOf], which
  /// stays its name. A `Text` in it gets the button's text style.
  final Widget Function(BuildContext context, T value)? labelBuilder;

  /// The icon of a button; null shows labels.
  final Widget Function(T value)? iconOf;

  /// Whether several buttons can be on at once.
  final bool multiSelectionEnabled;

  /// Whether all buttons can be off.
  final bool emptySelectionAllowed;

  /// Whether the button of a value can be pressed; null allows all.
  final bool Function(T value)? isEnabled;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of each button, over [StudioComponentThemes.toggleBank].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    const inset = StudioMetrics.recessInset;
    final frame = RawStyleOf([style, theme.components.toggleBank], const {});
    final height = frame.grownHeightOf(context, theme.controlHeight);
    final side = frame.heightOf(theme.controlHeight);
    final outer = studioOuterCorners(
      theme,
      frame,
      theme.radiusBank,
      Directionality.of(context),
    );
    return SizedBox(
      height: height,
      child: StudioSurface(
        decoration: c.recessDecoration.copyWith(
          radius: theme.radiusBank,
          borderRadius: outer,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StudioSpacing.hair),
          child: RawSegmentedButton<T>(
            options: options,
            selected: selected,
            onSelectionChanged: onSelectionChanged,
            multiSelectionEnabled: multiSelectionEnabled,
            emptySelectionAllowed: emptySelectionAllowed,
            isEnabled: isEnabled,
            labelOf: labelOf,
            semanticLabel: semanticLabel,
            minimumSize: Size.zero,
            layoutBuilder: (context, items) => StudioStrip(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
            itemBuilder: (context, value, states) {
              final layered = RawStyleOf([
                style,
                theme.components.toggleBank,
              ], states);
              final on = states.contains(WidgetState.selected);
              final disabled = states.contains(WidgetState.disabled);
              final keyed = layered.on(
                _keyFace(
                  c,
                  states,
                  latched: on,
                  radius: theme.radiusBank - inset,
                ),
              );
              final at = options.indexOf(value);
              final face = outer == null
                  ? keyed
                  : keyed.copyWith(
                      borderRadius: studioKeyCorners(
                        outer,
                        theme.radiusBank - inset,
                        inset: inset,
                        starts: at == 0,
                        ends: at == options.length - 1,
                      ),
                    );
              final ink = face.foreground ?? c.onKey;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StudioSpacing.hair,
                  vertical: inset,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: side - 2 * inset),
                  child: AnimatedStudioSurface.inBank(
                    style: layered,
                    states: states,
                    decoration: face,
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal:
                                StudioSpacing.small + StudioSpacing.hair,
                          ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          StudioLamp(on: on && !disabled, size: 6),
                          const SizedBox(width: StudioSpacing.small),
                          if (iconOf != null)
                            IconTheme.merge(
                              data: IconThemeData(
                                size: layered.iconSize ?? 18,
                                color: ink,
                              ),
                              child: iconOf!(value),
                            )
                          else
                            RawCapCenter(
                              capHeightFactor: theme.capHeightFactor,
                              child: DefaultTextStyle(
                                maxLines: 1,
                                style: theme.textTheme.label
                                    .copyWith(
                                      color: ink,
                                      shadows: theme.legend.shadows(c, ink),
                                      // One weight latched or not: a latch
                                      // never moves the keys beside it.
                                      fontWeight: FontWeight.w500,
                                    )
                                    .merge(layered.textStyle),
                                child:
                                    labelBuilder?.call(context, value) ??
                                    Text(labelOf(value)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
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
          ifFalse: 'one choice',
        ),
      );
  }
}

/// A split button: one button for the usual action and a narrow one beside it
/// that opens a menu with the others. The down arrow key on the first opens it
/// too.
///
/// ```dart
/// StudioSplitKey(label: Text('Export'), onPressed: exportMp3, actions: [StudioMenuItem(label: Text('Export WAV'), onPressed: exportWav)])
/// ```
class StudioSplitKey extends StatelessWidget {
  /// A split button that calls [onPressed].
  const StudioSplitKey({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.lit = false,
    this.menuLabel,
    this.style,
  });

  /// The label of the first button.
  final Widget label;

  /// Called when the first button is pressed; null disables it. The menu still
  /// opens.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<StudioMenuItem> actions;

  /// Whether both look as the main button does.
  final bool lit;

  /// The name of the narrow button for a screen reader; null says "More
  /// options" in the user's language.
  final String? menuLabel;

  /// The style of both buttons.
  ///
  /// Also uses `tapTargetSize` and `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layers = [
      style,
      lit ? theme.components.litButton : theme.components.button,
    ];
    // An app's corners are the pair's outer ones: the key's start, the
    // narrow key's end; the corners where they meet stay.
    final outer = studioOuterCorners(
      theme,
      RawStyleOf(layers, const {}),
      theme.radiusKey,
      Directionality.of(context),
    );
    return RawSplitButton(
      label: (studioPlainText(label) ?? ''),
      onPressed: onPressed,
      actions: [
        for (final a in actions)
          RawSplitAction(
            label: studioPlainText(a.label) ?? '',
            onPressed: a.onPressed,
            checked: a.checked,
            data: a,
          ),
      ],
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      layoutBuilder: (context, main, toggle) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          main,
          const SizedBox(width: StudioSpacing.hair),
          toggle,
        ],
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(part: part, states: states, isOpen: open) =
            details;
        final now = {
          ...states,
          if (open && part == RawSplitPart.toggle) WidgetState.pressed,
        };
        final layered = RawStyleOf(layers, now);
        final height = layered.grownHeightOf(context, theme.controlHeight);
        final keyed = layered.on(
          lit
              ? _litFace(c, now, theme.radiusKey)
              : _keyFace(c, now, radius: theme.radiusKey),
        );
        final face = outer == null
            ? keyed
            : keyed.copyWith(
                borderRadius: studioKeyCorners(
                  outer,
                  theme.radiusKey,
                  inset: 0,
                  starts: part == RawSplitPart.main,
                  ends: part == RawSplitPart.toggle,
                ),
              );
        final ink = face.foreground ?? c.onKey;
        final glowing = lit && !now.contains(WidgetState.disabled);
        return RawTapTargetPadding(
          minSize: studioMinTapTargetSize(context, layered.tapTargetSize),
          child: SizedBox(
            height: height,
            width: part == RawSplitPart.toggle
                ? layered.heightOf(theme.controlHeight) * 0.8
                : null,
            child: AnimatedStudioSurface(
              style: layered,
              states: states,
              decoration: face,
              child: part == RawSplitPart.main
                  ? Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: StudioSpacing.regular + 2,
                          ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (lit) ...[
                            StudioLamp(
                              on: glowing,
                              color: c.lightInDark,
                              size: 6,
                            ),
                            const SizedBox(width: StudioSpacing.small),
                          ],
                          RawCapCenter(
                            capHeightFactor: theme.capHeightFactor,
                            child: StudioSlotText(
                              label,
                              maxLines: 1,
                              style: theme.textTheme.label
                                  .copyWith(
                                    color: ink,
                                    fontWeight: lit
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    shadows: glowing
                                        ? _glow(ink, glowing)
                                        : theme.legend.shadows(c, ink),
                                  )
                                  .merge(layered.textStyle),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Center(
                      child: AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: rawReduceMotionOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 160),
                        child: StudioGlyph(
                          RawGlyph.dropdown,
                          size: layered.iconSize ?? StudioIconSizes.medium,
                          color: ink,
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
      itemBuilder: (context, action, states) {
        final a = action.data as StudioMenuItem?;
        return StudioMenuRow(
          label: Text(action.label),
          icon: a?.icon,
          isDestructiveAction: a?.isDestructiveAction ?? false,
          trailing: a?.shortcut == null ? null : Text(a!.shortcut!),
          states: states,
          chosen: action.checked ?? false,
          showLamp: action.checked != null,
        );
      },
      surfaceBuilder: (context, info, items) => FadeTransition(
        opacity: info.animation,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
          child: StudioListBezel(
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(FlagProperty('lit', value: lit, ifTrue: 'lit'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link: underlined text. In a paragraph, as a `WidgetSpan`, it stands on the
/// line of the text.
///
/// ```dart
/// StudioLink(Text('Show notes'), onPressed: () => open(notes))
/// ```
class StudioLink extends StatelessWidget {
  /// A link with [label].
  const StudioLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.style,
  });

  /// Its text.
  final Widget label;

  /// Called when pressed; null disables the link.
  final VoidCallback? onPressed;

  /// Its style, over [StudioComponentThemes.link].
  ///
  /// Doesn't use `backgroundColor`, `iconColor`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `iconSize`. Also uses `tapTargetSize` and `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    // Set in a paragraph (a WidgetSpan), it is a run of its words: the paragraph scales it with the reader's text size,
    // and it stands no taller than the line, where a target of its own would open a gap.
    final inLine =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
      onPressed: onPressed,
      semanticLabel: studioPlainText(label),
      excludeSemantics: true,
      role: RawButtonRole.link,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.components.link], states);
        final disabled = states.contains(WidgetState.disabled);
        final ink =
            layered.foregroundColor ?? (disabled ? c.disabled : c.legend);
        final text = theme.textTheme.body
            .copyWith(
              color: ink,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
              decorationColor: disabled ? c.disabled : c.legendMuted,
            )
            .merge(layered.textStyle);
        final words = AnimatedStudioSurface(
          style: layered,
          states: states,
          // An app's outline, line, relief and shadows on the recess a
          // press shows.
          decoration: layered.frameOn(
            c.recessDecoration.copyWith(
              radius: theme.radiusSmall,
              presence: states.contains(WidgetState.pressed) ? 1 : 0,
              focus: _ring(c, states),
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                EdgeInsets.symmetric(
                  horizontal: inLine ? 0 : StudioSpacing.hair,
                ),
            child: StudioSlotText(label, style: text),
          ),
        );
        return inLine
            ? words
            : RawTapTargetPadding(
                minSize: studioMinTapTargetSize(context, layered.tapTargetSize),
                child: words,
              );
      },
    );
    return inLine ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// Keys of a keyboard to press together, each on a small raised surface.
/// [StudioKbd.shortcut] shows a shortcut as the platform writes it.
///
/// ```dart
/// const StudioKbd(['Ctrl', 'K'], semanticLabel: 'Control K')
/// ```
class StudioKbd extends StatelessWidget {
  /// The keys [keys].
  const StudioKbd(this.keys, {super.key, this.semanticLabel, this.style})
    : shortcut = null;

  /// The keys of [shortcut], in the platform's order and the user's language. A
  /// screen reader reads it as in a menu, as "Ctrl+K". Apple's keys are written
  /// as words, because the font Barlow has no signs for them.
  ///
  /// ```dart
  /// const StudioKbd.shortcut(SingleActivator(LogicalKeyboardKey.keyK, control: true))
  /// ```
  const StudioKbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : keys = const [];

  /// The names of the keys, in order; empty for a [shortcut].
  final List<String> keys;

  /// The shortcut; null with [keys].
  final MenuSerializableShortcut? shortcut;

  /// The name for a screen reader; null reads the keys.
  final String? semanticLabel;

  /// The style of each button, over [StudioComponentThemes.kbd].
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.kbd], const {});
    final side = layered.heightOf(24);
    final shortcut = this.shortcut;
    final keys = shortcut == null
        ? this.keys
        : rawShortcutKeys(context, shortcut, appleSymbols: false);
    return Semantics(
      label:
          semanticLabel ??
          (shortcut == null
              ? keys.join(' ')
              : rawShortcutLabel(context, shortcut, appleSymbols: false)),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, k) in keys.indexed) ...[
            if (i > 0) const SizedBox(width: StudioSpacing.tight),
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: side, minHeight: side),
              child: StudioSurface(
                decoration: layered.on(
                  c.keyDecoration.copyWith(radius: theme.radiusSmall),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: StudioSpacing.tight + StudioSpacing.hair,
                      ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      k,
                      style: theme.textTheme.caption
                          .copyWith(
                            color: layered.foregroundColor ?? c.onKey,
                            fontWeight: FontWeight.w600,
                            height: 1,
                          )
                          .merge(layered.textStyle),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      );
  }
}
