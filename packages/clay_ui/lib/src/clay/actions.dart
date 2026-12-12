/// Clay's other actions: keys moulded side by side in one slab (a button
/// group), toggles that rise out of one groove (a toggle group), the split
/// key, the link and the keycap that names a key.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/corners.dart';
import 'button.dart';
import 'fonts.dart';
import 'shared/menu.dart';
import 'shared/radio.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

/// The inset between a slab or a groove and the keys in it, all round.
const double _inset = 4;

/// One key of a [ClayButtonGroup].
@immutable
class ClayButtonGroupItem {
  /// A key named [label] that does [onPressed]; null disables it.
  const ClayButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.selected,
  });

  /// What the key says; with [ClayButtonGroup.iconsOnly], what a screen
  /// reader and the tooltip say.
  final Widget label;

  /// What the key does; null disables it.
  final VoidCallback? onPressed;

  /// The key's glyph, before its text: an [Icon] or any widget, drawn at
  /// the key's icon size in its text colour.
  final Widget? icon;

  /// Whether the key latches: on (true) it stays pressed into the slab, as
  /// a key held down, and a screen reader hears it selected; off (false) it
  /// stands at rest. Null: a plain key.
  final bool? selected;
}

/// Keys moulded side by side in one slab of clay, a groove between each: a
/// toolbar. A key pressed dents its own part of the slab.
///
/// The slab stands a control's height, so a group sits level with the
/// fields and keys beside it. Keys too wide for their row scroll along the
/// slab.
///
/// The slab is one Tab stop: Tab enters on the key last used, else the
/// first, and the next Tab leaves. Left and Right move between the keys,
/// round the ends, mirrored right to left; Home and End go to the first and
/// the last; keys that are off are passed over. It is one toolbar to a
/// screen reader, named by [semanticLabel].
///
/// ```dart
/// ClayButtonGroup(items: [ClayButtonGroupItem(label: const Text('Copy'), onPressed: () {}), ClayButtonGroupItem(label: const Text('Share'), onPressed: () {})])
/// ```
class ClayButtonGroup extends StatelessWidget {
  /// A slab of [items].
  const ClayButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The keys, in order.
  final List<ClayButtonGroupItem> items;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// Whether the keys show their glyphs only (each item needs an icon).
  final bool iconsOnly;

  /// This group's own style, over [ClayThemeData.buttonGroupStyle]: `fill`
  /// the slab, `foreground` the text.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.buttonGroupStyle], const {});
    final radius = clayCornerRadius(theme, layered, RawCorner.medium);
    final slab = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        c,
        color: layered.backgroundColor,
        radius: radius,
      ),
      theme,
      layered,
      RawCorner.medium,
    );
    final dent = clayNestedIn(
      ClaySurfaceDecoration.well(c),
      slab,
      const EdgeInsets.all(_inset),
    );
    return RawToolbar(
      semanticLabel: semanticLabel,
      child: ConstrainedBox(
        constraints: layered.boxOf(
          BoxConstraints.tightFor(
            height: clayGrownHeight(context, theme.controlHeight),
          ),
        ),
        child: ClaySurface(
          decoration: slab,
          child: Padding(
            // Inset at the ends only: each key takes a tap over the slab's
            // whole height and draws its dent inset from it.
            padding: const EdgeInsets.symmetric(horizontal: _inset),
            // Keys too wide for their row (long words, large text) scroll
            // along the slab, cut at its ends, rather than spill out of it.
            // No scrollbar over the keys, as over a strip of tabs.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0) const _Seam(),
                      _DentKey(
                        label: item.label,
                        icon: item.icon,
                        onPressed: item.onPressed,
                        selected: item.selected,
                        iconOnly: iconsOnly && item.icon != null,
                        radius: dent.radius,
                        shape: dent.shape,
                        style: style,
                        themeStyle: theme.buttonGroupStyle,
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
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The groove between two keys of one slab.
class _Seam extends StatelessWidget {
  const _Seam();

  @override
  Widget build(BuildContext context) {
    final c = ClayTheme.of(context).colors;
    final night = c.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 2,
        vertical: ClaySpacing.medium,
      ),
      child: SizedBox(
        width: 1.5,
        child: ColoredBox(
          color: night ? c.well : c.track.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

// The face of a part of a slab: bare at rest, a low mound under the
// pointer, a soft well pressed in under a press, a rim under focus.
ClaySurfaceDecoration _dent(
  ClayColors c,
  Set<WidgetState> states,
  double radius,
  Color? on, {
  OutlinedBorder? shape,
}) {
  final focus = states.contains(WidgetState.focused) ? 1.0 : 0.0;
  if (states.contains(WidgetState.pressed)) {
    final well = ClaySurfaceDecoration.well(
      c,
      color: on == null ? null : Color.lerp(on, c.shadeOf(on), 0.12),
      radius: radius,
    );
    return well.copyWith(
      shape: shape,
      shadeOpacity: well.shadeOpacity * 1.3,
      focus: focus,
      focusColor: on == null ? null : c.onColor(on),
    );
  }
  return clayMound(
    c,
    states,
    radius: radius,
    color: on,
    shape: shape,
  ).copyWith(focus: focus, focusColor: c.focus);
}

class _DentKey extends StatelessWidget {
  const _DentKey({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.selected,
    required this.iconOnly,
    required this.radius,
    required this.shape,
    required this.style,
    required this.themeStyle,
  });

  final Widget label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final bool? selected;
  final bool iconOnly;

  // The dent's corners: the slab's less its inset (family rule 8).
  final double radius;
  final OutlinedBorder? shape;
  final ClayStyle? style;
  final ClayStyle? themeStyle;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      selected: selected ?? false,
      semanticSelected: selected,
      semanticLabel: iconOnly ? clayTextOf(label) : null,
      builder: (context, pressStates, _) {
        // A latched key stays pressed into the slab.
        final states = {
          ...pressStates,
          if (pressStates.contains(WidgetState.selected)) WidgetState.pressed,
        };
        final layered = RawStyleOf([style, themeStyle], pressStates);
        final disabled = states.contains(WidgetState.disabled);
        final words =
            layered.foregroundColor ?? (disabled ? c.textDisabled : c.text);
        return clayTapTarget(
          context,
          layered,
          child: _inSlab(
            AnimatedClaySurface(
              decoration: claySignalDecoration(
                _dent(c, states, radius, layered.backgroundColor, shape: shape),
                theme,
                layered,
              ),
              child: ClayPressDepth(
                pressed: states.contains(WidgetState.pressed),
                builder: (depth) => Transform.translate(
                  offset: Offset(0, depth),
                  child: _KeyLabel(
                    label: label,
                    icon: icon,
                    iconOnly: iconOnly,
                    color: words,
                    layered: layered,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// A key's face inside its slab: it takes a tap over the slab's whole
// height, the face drawn inset from the slab's top and bottom.
Widget _inSlab(Widget face) => Padding(
  padding: const EdgeInsets.symmetric(vertical: _inset),
  child: face,
);

// A key's glyph and words, centred on the cap height.
class _KeyLabel extends StatelessWidget {
  const _KeyLabel({
    required this.label,
    required this.icon,
    required this.iconOnly,
    required this.color,
    required this.layered,
    this.weight = FontWeight.w600,
  });

  final Widget label;
  final Widget? icon;
  final bool iconOnly;
  final Color color;
  final RawStyleOf layered;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final side = theme.controlHeight - 2 * _inset;
    return SizedBox(
      height: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: iconOnly ? side : 0),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              EdgeInsets.symmetric(
                horizontal: iconOnly ? 0 : ClaySpacing.regular,
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon case final glyph?)
                ClayGlyphSlot(
                  glyph,
                  size: layered.iconSize ?? 20,
                  color: color,
                ),
              if (icon != null && !iconOnly)
                const SizedBox(width: ClaySpacing.small),
              if (!iconOnly)
                claySlot(
                  label,
                  theme.textTheme.label
                      .copyWith(
                        color: color,
                        fontWeight: weight,
                        fontVariations: clayWeight(weight),
                      )
                      .merge(layered.textStyle),
                  (w, s) => RawCapCenter(
                    capHeightFactor: ClayTheme.of(context).capHeightFactor,
                    child: Text(w, maxLines: 1, style: s),
                  ),
                  maxLines: 1,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One choice of a [ClayToggleGroup].
@immutable
class ClayToggle<T> {
  /// A choice [value] named [label].
  const ClayToggle({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// What choosing it means.
  final T value;

  /// What it says; with [ClayToggleGroup.iconsOnly], what a screen reader
  /// says.
  final Widget label;

  /// Its glyph: an [Icon] or any widget, drawn at the toggle's icon size in
  /// its text colour.
  final Widget? icon;

  /// Whether it can be pressed.
  final bool enabled;
}

/// Toggles pressed into one groove: what is on rises out of it as clay,
/// what is off lies in it. Any number at once (bold, italic), each a toggle
/// a screen reader hears on or off; or one of several
/// ([multiSelectionEnabled] false), a radio group: one Tab stop, on the
/// choice, and arrows that choose as they move.
///
/// ```dart
/// ClayToggleGroup<String>(toggles: const [ClayToggle(value: 'b', label: Text('Bold')), ClayToggle(value: 'i', label: Text('Italic'))], selected: const {'b'}, onSelectionChanged: (next) {})
/// ```
class ClayToggleGroup<T> extends StatelessWidget {
  /// A groove of [toggles], [selected] on.
  const ClayToggleGroup({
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
  final List<ClayToggle<T>> toggles;

  /// The values that are on.
  final Set<T> selected;

  /// The new set of values on; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether any number may be on; false makes it one choice of several.
  final bool multiSelectionEnabled;

  /// Whether every toggle may be off at once.
  final bool emptySelectionAllowed;

  /// Whether the toggles show their glyphs only.
  final bool iconsOnly;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// This group's own style, over [ClayThemeData.toggleGroupStyle]: `fill`
  /// what is on.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    // The groove: the style's outline, line, depth and shadows, its sizes.
    final frame = RawStyleOf(
      [style, theme.toggleGroupStyle],
      {if (onSelectionChanged == null) WidgetState.disabled},
    );
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(c, radius: theme.shapeScheme.corners.medium),
      theme,
      frame,
      RawCorner.medium,
    );
    // A toggle's fill keeps to the groove's corners less the inset (family
    // rule 8).
    final nested = clayNestedIn(
      ClaySurfaceDecoration.raised(c),
      groove,
      const EdgeInsets.all(_inset),
    );
    final height = clayGrownHeight(context, theme.controlHeight);
    final byValue = {for (final t in toggles) t.value: t};
    final values = [for (final t in toggles) t.value];
    bool enabled(T v) =>
        onSelectionChanged != null && (byValue[v]?.enabled ?? true);
    Widget layout(BuildContext context, List<Widget> items) =>
        // No scrollbar over the keys, as over a strip of tabs.
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, item) in items.indexed) ...[
                  if (i > 0) const SizedBox(width: _inset),
                  item,
                ],
              ],
            ),
          ),
        );
    Widget toggleFace(T value, Set<WidgetState> states) {
      final toggle = byValue[value]!;
      final layered = RawStyleOf([style, theme.toggleGroupStyle], states);
      final on = states.contains(WidgetState.selected);
      final disabled = states.contains(WidgetState.disabled);
      final inner = nested.radius;
      // A toggle that is off: bare in the groove; its clay comes up under
      // the pointer and sinks under a press.
      final rest = clayMound(
        c,
        disabled ? const {} : states,
        // Between the groove's clay and the key's: the white key stays the
        // one that is on.
        color: Color.lerp(groove.color, c.risen, 0.5),
        ground: groove.color,
        radius: inner,
      );
      final face =
          (on
                  ? (disabled
                        ? ClaySurfaceDecoration.flat(c, radius: inner)
                        : ClaySurfaceDecoration.raised(
                            c,
                            color: layered.backgroundColor ?? c.risen,
                            radius: inner,
                          ))
                  : rest)
              .copyWith(
                shape: nested.shape,
                press: states.contains(WidgetState.pressed) ? 1 : 0,
                focus: states.contains(WidgetState.focused) ? 1 : 0,
              );
      final words =
          layered.foregroundColor ??
          (disabled
              ? c.textDisabled
              : on
              ? c.text
              : c.textSecondary);
      return _inSlab(
        AnimatedClaySurface(
          decoration: claySignalDecoration(
            on ? clayReliefOf(face, layered) : face,
            theme,
            layered,
          ),
          child: _KeyLabel(
            label: toggle.label,
            icon: toggle.icon,
            iconOnly: iconsOnly && toggle.icon != null,
            color: words,
            layered: layered,
            weight: on ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      );
    }

    final change = onSelectionChanged;
    final Widget group;
    if (multiSelectionEnabled) {
      group = RawSegmentedButton<T>(
        options: values,
        selected: selected,
        multiSelectionEnabled: true,
        onSelectionChanged: change,
        emptySelectionAllowed: emptySelectionAllowed,
        isEnabled: enabled,
        labelOf: (v) => clayTextOf(byValue[v]?.label) ?? '$v',
        semanticLabel: semanticLabel,
        minimumSize: Size(0, height),
        layoutBuilder: layout,
        itemBuilder: (context, value, states) => toggleFace(value, states),
      );
    } else {
      // One of several: Flutter's radio group, each toggle a radio in it. A
      // press on the choice turns it off where none may be on.
      final chosen = selected.isEmpty ? null : selected.first;
      final rows = [
        for (final value in values)
          ClayGroupRadio<T>(
            value: value,
            label: clayTextOf(byValue[value]!.label) ?? '',
            enabled: enabled(value),
            toggleable: emptySelectionAllowed,
            builder: (context, states) => ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: toggleFace(value, states),
            ),
          ),
      ];
      final laid = layout(context, rows);
      final label = semanticLabel;
      group = RadioGroup<T>(
        groupValue: chosen,
        onChanged: (v) => change?.call(v == null ? <T>{} : {v}),
        child: RawRadioGroupTraversal<T>(
          child: label == null ? laid : Semantics(label: label, child: laid),
        ),
      );
    }
    return ConstrainedBox(
      constraints: frame.boxOf(BoxConstraints.tightFor(height: height)),
      child: ClaySurface(
        decoration: groove,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          child: group,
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

/// One action in a [ClaySplitButton]'s menu.
typedef ClaySplitAction = RawSplitAction;

/// A key with its menu beside it, moulded as one slab: the main action, a
/// groove, then a narrow part with a chevron that opens the others. Each
/// part dents on its own press. Coral when it is the screen's action
/// ([ClaySplitButton.filled]), white clay otherwise.
///
/// ```dart
/// ClaySplitButton(label: const Text('Save'), onPressed: () {}, actions: [ClaySplitAction(label: 'Save as copy', onPressed: () {})])
/// ```
class ClaySplitButton extends StatelessWidget {
  /// A clay split key.
  const ClaySplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = false;

  /// A coral split key, for the one action a screen is for.
  const ClaySplitButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = true;

  /// The main action's words.
  final Widget label;

  /// The main action; null disables the main part (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<ClaySplitAction> actions;

  /// What a screen reader calls the menu part.
  final String? menuLabel;

  /// Whether it is the coral key.
  final bool filled;

  /// This key's own style, over [ClayThemeData.splitButtonStyle]: `fill`
  /// the slab, `foreground` the text.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final side = theme.controlHeight;
    final height = clayGrownHeight(context, side);
    final layered = RawStyleOf([style, theme.splitButtonStyle], const {});
    final fill = layered.backgroundColor ?? (filled ? c.accent : c.clay);
    final radius = clayCornerRadius(theme, layered, RawCorner.medium);
    final words =
        layered.foregroundColor ?? (filled ? c.onColor(fill) : c.text);
    final slab = clayStyledDecoration(
      ClaySurfaceDecoration.raised(c, color: fill, radius: radius),
      theme,
      layered,
      RawCorner.medium,
    );
    final dent = clayNestedIn(
      ClaySurfaceDecoration.well(c),
      slab,
      const EdgeInsets.all(_inset),
    );
    return ConstrainedBox(
      constraints: layered.boxOf(BoxConstraints.tightFor(height: height)),
      child: ClaySurface(
        decoration: slab,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          child: RawSplitButton(
            label: clayTextOf(label) ?? '',
            onPressed: onPressed,
            actions: actions,
            menuLabel: menuLabel,
            minimumSize: Size(side - 2 * _inset, height),
            layoutBuilder: (context, main, toggle) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [main, const _Seam(), toggle],
            ),
            buttonBuilder: (context, details) {
              final RawSplitButtonDetails(:part, :states, :isOpen) = details;
              final disabled = states.contains(WidgetState.disabled);
              final colour = disabled ? c.textDisabled : words;
              final main = part == RawSplitPart.main;
              final shown = {
                ...states,
                if (!main && isOpen) WidgetState.pressed,
              };
              return clayTapTarget(
                context,
                layered,
                child: _inSlab(
                  AnimatedClaySurface(
                    decoration: claySignalDecoration(
                      _dent(
                        c,
                        shown,
                        dent.radius,
                        filled ? fill : null,
                        shape: dent.shape,
                      ),
                      theme,
                      layered.at(shown),
                      background: filled ? c.background : null,
                    ),
                    child: main
                        ? _KeyLabel(
                            label: label,
                            icon: null,
                            iconOnly: false,
                            color: colour,
                            layered: layered,
                          )
                        : SizedBox(
                            width: side - 2 * _inset,
                            height: double.infinity,
                            child: Center(
                              child: SizedBox.square(
                                dimension: 18,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(end: isOpen ? 1 : 0),
                                  duration: const Duration(milliseconds: 180),
                                  curve: Curves.easeOut,
                                  builder: (context, t, _) => CustomPaint(
                                    painter: ClayChevronPainter(colour, t),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              );
            },
            itemBuilder: (context, action, states) =>
                ClayMenuRow(label: Text(action.label), states: states),
            surfaceBuilder: (context, info, items) =>
                clayMenuPanel(context, items),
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
      ..add(FlagProperty('filled', value: filled, ifTrue: 'coral'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link: words in the accent's text colour with a soft line under them, for a way
/// somewhere else in running text or under a form. A press sinks the text
/// a little and fills the line; under the keys a low mound of clay puffs up
/// under them.
///
/// ```dart
/// ClayLink(const Text('Forgot your password?'), onPressed: () {})
/// ```
class ClayLink extends StatelessWidget {
  /// A link named [label] that does [onPressed]; null disables it.
  const ClayLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.style,
  });

  /// The text.
  final Widget label;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// Its focus node, for an app that moves the focus itself.
  final FocusNode? focusNode;

  /// This link's own style, over [ClayThemeData.linkStyle].
  ///
  /// Reads only `foreground`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      role: RawButtonRole.link,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.linkStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final ink =
            layered.foregroundColor ??
            (disabled
                ? c.textDisabled
                : pressed
                ? Color.lerp(c.accentText, c.text, 0.35)!
                : c.accentText);
        return clayTapTarget(
          context,
          layered,
          child: AnimatedClaySurface(
            // Under the keys the words' clay puffs into a low mound, its rim
            // catching the focus glow; at rest the words lie bare.
            decoration:
                clayStyledDecoration(
                  clayMound(c, {
                    if (!disabled && states.contains(WidgetState.focused))
                      WidgetState.focused,
                  }, radius: clayCornerBetween(theme, 8)),
                  theme,
                  layered,
                  RawCorner.small,
                ).copyWith(
                  focus: !disabled && states.contains(WidgetState.focused)
                      ? 1
                      : 0,
                  focusColor: c.focus,
                ),
            child: ClayPressDepth(
              pressed: pressed,
              builder: (depth) => Transform.translate(
                offset: Offset(0, depth),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: ClaySpacing.tight,
                        vertical: 2,
                      ),
                  child: claySlot(
                    label,
                    theme.textTheme.body
                        .copyWith(
                          color: ink,
                          decoration: disabled
                              ? null
                              : TextDecoration.underline,
                          decorationColor: ink.withValues(
                            alpha: pressed || hovered ? 1 : 0.45,
                          ),
                          decorationThickness: pressed || hovered ? 2 : 1.4,
                        )
                        .merge(layered.textStyle),
                    (w, s) => Text(w, style: s),
                  ),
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// A keycap that names a key on the keyboard (⌘, K, Esc), as a shortcut is
/// written beside a menu row or in help: a small raised volume of clay.
///
/// ```dart
/// Row(children: [ClayKbd('⌘'), SizedBox(width: 4), ClayKbd('K')])
/// ```
class ClayKbd extends StatelessWidget {
  /// A keycap reading [label].
  const ClayKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is printed on the cap.
  final String label;

  /// What a screen reader says for it; null: [label].
  final String? semanticLabel;

  /// This cap's own style, over [ClayThemeData.kbdStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    final ink = layered.foregroundColor ?? c.textSecondary;
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: layered.boxOf(
          const BoxConstraints(minWidth: 26, minHeight: 26),
        ),
        child: ClaySurface(
          decoration: clayStyledDecoration(
            ClaySurfaceDecoration.raised(
              c,
              color: layered.backgroundColor,
              radius: clayCornerBetween(theme, 7),
            ).copyWith(elevation: 0.6),
            theme,
            layered,
            RawCorner.small,
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: ClaySpacing.small,
                  vertical: 3,
                ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: theme.textTheme.caption
                    .copyWith(
                      color: ink,
                      fontWeight: FontWeight.w600,
                      fontVariations: clayWeight(FontWeight.w600),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )
                    .merge(layered.textStyle),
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
    properties.add(StringProperty('label', label));
  }
}
