/// Studio's other actions: [StudioFloatingKey] (a large graphite key that
/// stands over the page), [StudioKeyRow] (a toolbar: momentary keys in one
/// recessed bank), [StudioToggleBank] (latching keys in a bank, each with its
/// own lamp), [StudioSplitKey] (a key and a narrow key beside it that opens
/// its other actions), [StudioLink] (printed text with an engraved rule)
/// and [StudioKbd] (keyboard keys as small caps).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/control_light.dart';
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

// The graphite key's focus light: by day its deep cast shadow lies under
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

/// A floating key: the graphite main key made large and set over the page,
/// with a shadow under it so it reads as standing above the content; its
/// glyph and lamp lit. [StudioFloatingKey.extended] adds its legend.
///
/// Use one per screen, for its main action (record, a new episode). A null
/// [onPressed] disables it and puts its light out.
///
/// Reads [style]'s `fill`, `foreground` and `minimumSize`, then
/// [StudioComponentThemes.floatingKey].
///
/// ```dart
/// StudioFloatingKey(icon: const Icon(LucideIcons.mic), tooltip: 'New recording', onPressed: record)
/// ```
class StudioFloatingKey extends StatelessWidget {
  /// A round floating key showing [icon].
  const StudioFloatingKey({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.style,
    this.focusNode,
  }) : label = null;

  /// A floating key with [icon] and [label].
  const StudioFloatingKey.extended({
    super.key,
    required this.icon,
    required Widget this.label,
    required this.onPressed,
    this.tooltip,
    this.style,
    this.focusNode,
  });

  /// Its glyph.
  final Widget icon;

  /// Its legend, for an extended key.
  final Widget? label;

  /// What it does, for a screen reader (and a round key's tooltip); an extended key's label reads itself when null.
  final String? tooltip;

  /// What a press does; null disables it.
  final VoidCallback? onPressed;

  /// Its style, over [StudioComponentThemes.floatingKey].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    return RawButton(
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
        final face = layered.on(_litFace(c, states, side / 2));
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
          duration: MediaQuery.maybeDisableAnimationsOf(context) ?? false
              ? Duration.zero
              : const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(side / 2),
            boxShadow: [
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

/// One key of a [StudioKeyRow]: a legend, a glyph, or both.
@immutable
class StudioKeyRowItem {
  /// A key reading [label] (or showing [icon], [label] naming it).
  const StudioKeyRowItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconOnly = false,
  });

  /// Its legend, and its name to a screen reader.
  final Widget label;

  /// What a press does; null disables this key.
  final VoidCallback? onPressed;

  /// A glyph before the legend, or in its place with [iconOnly].
  final Widget? icon;

  /// Whether the key shows only its [icon].
  final bool iconOnly;
}

/// A toolbar: momentary keys side by side in one recessed bank, each inset
/// from the recess so their corners are concentric with it. A key sinks
/// while pressed and springs back; it never latches (that is
/// [StudioToggleBank]). For other controls in the bank (latching keys, a
/// text key) use [StudioToolbar].
///
/// The bank is one tab stop: Tab lands on the key used last (the first at
/// first), the next Tab leaves; Left and Right move along it (mirrored right
/// to left) and wrap, Home and End go to the ends. Built on ui_core's
/// RawToolbar.
///
/// Reads [style]'s `fill`, `foreground`, `minimumSize` and `textStyle` for
/// each key, then [StudioComponentThemes.keyRow].
///
/// ```dart
/// StudioKeyRow(semanticLabel: 'Clip', items: [StudioKeyRowItem(label: Text('Cut'), icon: const Icon(LucideIcons.scissors), onPressed: cut), StudioKeyRowItem(label: Text('Split'), onPressed: split)])
/// ```
class StudioKeyRow extends StatelessWidget {
  /// A bank of [items].
  const StudioKeyRow({
    super.key,
    required this.items,
    this.semanticLabel,
    this.style,
  });

  /// The keys, in order.
  final List<StudioKeyRowItem> items;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// Each key's style, over [StudioComponentThemes.keyRow].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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

/// The controls that act on one thing (an editor's formatting, a clip's
/// edits) in one recessed bank, as [StudioKeyRow] sets its keys: put
/// [StudioIconButton]s (latching with `selected`), [StudioButton]s and a
/// [StudioToggleBank] in it, a small gap between them.
///
/// The bank is one tab stop: Tab lands on the control used last (the first
/// at first), the next Tab leaves. Left and Right ([direction]'s arrows,
/// mirrored right to left) move between the controls and wrap, Home and End
/// go to the ends, turned-off controls are passed over and a text field
/// keeps its own arrows. Each control lights its own edge amber when the
/// keys reach it. A screen reader hears a group named [semanticLabel] round
/// the controls' own nodes. Built on ui_core's RawToolbar.
///
/// ```dart
/// StudioToolbar(semanticLabel: 'Text formatting', children: [StudioIconButton(icon: const Icon(LucideIcons.bold), tooltip: 'Bold', selected: bold, onPressed: toggleBold)])
/// ```
class StudioToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const StudioToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The controls, in order.
  final List<Widget> children;

  /// What a screen reader calls the bank ("Text formatting").
  final String? semanticLabel;

  /// Along (the default) or down.
  final Axis direction;

  /// Builds a "More" control for the controls that do not fit (a
  /// [StudioMenu] of them, say), given the indexes of the hidden
  /// [children]; null: the bank scrolls along instead.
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

/// Toggle buttons.
/// Latching keys in a recessed bank: a key pressed stays down with its own
/// lamp lit until it is pressed again. Several may be in at once unless
/// [multiSelectionEnabled] is false; then the bank is one choice, read as a
/// radio group. Given [iconOf], each key shows its glyph and [labelOf]
/// names it to a screen reader.
///
/// Built on ui_core's RawSegmentedButton: the arrows move along the bank,
/// Space and Enter press. A null [onSelectionChanged] disables it.
///
/// Reads [style]'s `fill`, `foreground`, `minimumSize` and `textStyle` for
/// each key, in its states (selected while latched), then
/// [StudioComponentThemes.toggleBank].
///
/// ```dart
/// StudioToggleBank<String>(options: const ['Mute', 'Solo'], selected: on, labelOf: (s) => s, onSelectionChanged: (next) => setState(() => on = next))
/// ```
class StudioToggleBank<T> extends StatelessWidget {
  /// A bank over [options], [selected] latched in.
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

  /// The keys' values, in order.
  final List<T> options;

  /// The values latched in.
  final Set<T> selected;

  /// Called with the next set; null disables the bank.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Each key's legend (its name, when it shows a glyph).
  final String Function(T value) labelOf;

  /// Each key's legend as a widget, in place of [labelOf]'s text (which stay its name): a `Text` is drawn in the
  /// key's lettering, its own style merged over it.
  final Widget Function(BuildContext context, T value)? labelBuilder;

  /// Each key's glyph; null shows legends.
  final Widget Function(T value)? iconOf;

  /// Whether several keys may be in at once.
  final bool multiSelectionEnabled;

  /// Whether every key may be out.
  final bool emptySelectionAllowed;

  /// Whether `value`'s key may be pressed.
  final bool Function(T value)? isEnabled;

  /// What a screen reader calls the bank.
  final String? semanticLabel;

  /// Each key's style, over [StudioComponentThemes.toggleBank].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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

/// A split key: a key for the usual action and, butted against it, a
/// narrow key with a chevron that opens the others in a glass list. The
/// narrow key stays down while its list is open; Down on the main key opens
/// it too. [lit] makes both halves the graphite main key.
///
/// Built on ui_core's RawSplitButton. A null [onPressed] disables the
/// main half; the list stays.
///
/// Reads [style] for both halves, then the main key's theme slot
/// ([StudioComponentThemes.button] or [StudioComponentThemes.litButton]).
///
/// ```dart
/// StudioSplitKey(label: Text('Export'), onPressed: exportMp3, actions: [StudioMenuItem(label: Text('Export WAV'), onPressed: exportWav)])
/// ```
class StudioSplitKey extends StatelessWidget {
  /// A split key whose main action is [onPressed].
  const StudioSplitKey({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.lit = false,
    this.menuLabel,
    this.style,
  });

  /// The main action's legend.
  final Widget label;

  /// The main action; null disables the main half.
  final VoidCallback? onPressed;

  /// The other actions.
  final List<StudioMenuItem> actions;

  /// Whether it is the screen's main action (graphite, lit).
  final bool lit;

  /// What a screen reader calls the narrow key; null: "More options".
  final String? menuLabel;

  /// Both halves' style.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
                        duration:
                            MediaQuery.maybeDisableAnimationsOf(context) ??
                                false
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

/// Words that go somewhere, printed in the legend's colour over a fine
/// engraved rule. A press sinks a recess under them; the keyboard's link
/// has the focus ring round it. A null [onPressed] greys it.
///
/// Reads [style]'s `foreground` and `textStyle` in its states, then
/// [StudioComponentThemes.link].
///
/// ```dart
/// StudioLink(Text('Show notes'), onPressed: () => open(notes))
/// ```
class StudioLink extends StatelessWidget {
  /// A link reading [label].
  const StudioLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.style,
  });

  /// Its text.
  final Widget label;

  /// Where it goes; null greys it.
  final VoidCallback? onPressed;

  /// Its style, over [StudioComponentThemes.link].
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `alignment`, `textStyle`, `mouseCursor`, `depth`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return RawButton(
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
        return RawTapTargetPadding(
          minSize: studioMinTapTargetSize(context, layered.tapTargetSize),
          child: AnimatedStudioSurface(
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
                  const EdgeInsets.symmetric(horizontal: StudioSpacing.hair),
              child: StudioSlotText(label, style: text),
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
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// Keys to press together, each a small raised cap with its legend
/// engraved: `StudioKbd(['Ctrl', 'K'])`. A screen reader hears
/// [semanticLabel], or the keys one after another. [StudioKbd.shortcut]
/// shows a whole shortcut, a cap a key, in the platform's order and the
/// reader's text (ui_core's), and says it as a menu does.
///
/// Reads [style]'s `fill`, `foreground`, `minimumSize` and `textStyle` for
/// each cap, then [StudioComponentThemes.kbd].
///
/// ```dart
/// const StudioKbd(['Ctrl', 'K'], semanticLabel: 'Control K')
/// ```
class StudioKbd extends StatelessWidget {
  /// Caps for [keys].
  const StudioKbd(this.keys, {super.key, this.semanticLabel, this.style})
    : shortcut = null;

  /// A cap for each key of [shortcut], in the platform's order and the
  /// reader's text; a screen reader hears it as a menu says it ("Ctrl+K").
  /// Apple's keys are text (Command, Option): Barlow draws no ⌘ ⌥ ⇧ ⌃.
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

  /// The keys' legends, in order; empty for a [shortcut].
  final List<String> keys;

  /// The shortcut shown, a cap a key; null for [keys].
  final MenuSerializableShortcut? shortcut;

  /// What a screen reader says.
  final String? semanticLabel;

  /// Each cap's style, over [StudioComponentThemes.kbd].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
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
