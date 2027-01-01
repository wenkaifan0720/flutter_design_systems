/// Claymorphism's other buttons: a button group, a toggle group, a button with
/// a menu, a link, and the keys of a keyboard shortcut.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/corners.dart';
import 'button.dart';
import 'fonts.dart';
import 'shared/menu.dart';
import 'shared/radio.dart';
import 'select.dart' show ClayMenuReveal;
import 'surface.dart';
import 'theme.dart';
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

/// The space between the frame of a group and its buttons.
const double _inset = 4;

/// One button in a [ClayButtonGroup].
@immutable
class ClayButtonGroupItem {
  /// A button with [label] that calls [onPressed]; null disables it.
  const ClayButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.selected,
  });

  /// The label. With [ClayButtonGroup.iconsOnly] it is the name for a screen
  /// reader.
  final Widget label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the button stays down: true or false for one that toggles, null
  /// for a plain button.
  final bool? selected;
}

/// Related buttons side by side in one frame, such as a toolbar. If they are
/// too wide for the row, they scroll sideways.
///
/// ```dart
/// ClayButtonGroup(items: [ClayButtonGroupItem(label: const Text('Copy'), onPressed: () {}), ClayButtonGroupItem(label: const Text('Share'), onPressed: () {})])
/// ```
class ClayButtonGroup extends StatelessWidget {
  /// A group of [items].
  const ClayButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons, in order.
  final List<ClayButtonGroupItem> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons show only their icons. A button without an icon still
  /// shows its label.
  final bool iconsOnly;

  /// The style; it overrides [ClayThemeData.buttonGroupStyle]. It is for the
  /// frame and the labels.
  ///
  /// Also uses `tapTargetSize`.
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
  /// The choice [value], labelled [label].
  const ClayToggle({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// What choosing it means.
  final T value;

  /// The label. With [ClayToggleGroup.iconsOnly] it is the name for a screen
  /// reader.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;
}

/// Options in one frame, of which several can be on, such as bold and italic.
/// With [multiSelectionEnabled] false, only one can.
///
/// ```dart
/// ClayToggleGroup<String>(toggles: const [ClayToggle(value: 'b', label: Text('Bold')), ClayToggle(value: 'i', label: Text('Italic'))], selected: const {'b'}, onSelectionChanged: (next) {})
/// ```
class ClayToggleGroup<T> extends StatelessWidget {
  /// A group with [toggles], of which [selected] are on.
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

  /// The options, in order.
  final List<ClayToggle<T>> toggles;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the new values after a press; null disables all.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on at once.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// Whether only icons show.
  final bool iconsOnly;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.toggleGroupStyle]. It is for the
  /// options that are on.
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

/// An action in the menu of a [ClaySplitButton].
typedef ClaySplitAction = RawSplitAction;

/// A button with a narrow one beside it that opens a menu with related
/// [actions].
///
/// ```dart
/// ClaySplitButton(label: const Text('Save'), onPressed: () {}, actions: [ClaySplitAction(label: 'Save as copy', onPressed: () {})])
/// ```
class ClaySplitButton extends StatelessWidget {
  /// A button with [label] and a menu with [actions].
  const ClaySplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = false;

  /// In the accent colour, for the main action of a screen.
  const ClaySplitButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = true;

  /// The label of the first button.
  final Widget label;

  /// Called when the first button is pressed; null disables it, but not the
  /// menu.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<ClaySplitAction> actions;

  /// The name of the menu's button for a screen reader.
  final String? menuLabel;

  /// Whether it has the accent colour.
  final bool filled;

  /// The style; it overrides [ClayThemeData.splitButtonStyle].
  ///
  /// Also uses `tapTargetSize`.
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
            motion: RawMotion.spring(
              dampingRatio: theme.motion.panelSpring.dampingRatio,
              stiffness: theme.motion.panelSpring.stiffness,
            ),
            closeMotion: clayListCloses(context),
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
            surfaceBuilder: (context, info, items) => ClayMenuReveal(
              info: info,
              child: clayMenuPanel(context, items),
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
      ..add(FlagProperty('filled', value: filled, ifTrue: 'coral'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link, as underlined text.
///
/// ```dart
/// ClayLink(const Text('Forgot your password?'), onPressed: () {})
/// ```
class ClayLink extends StatelessWidget {
  /// A link with [label] as its text.
  const ClayLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.style,
  });

  /// The text, usually a [Text].
  final Widget label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [ClayThemeData.linkStyle].
  ///
  /// Doesn't use `backgroundColor`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `iconSize`. Also uses `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    // Set in a sentence (a WidgetSpan of a paragraph), it is a run of its
    // words: the sentence scales it with the reader's text size, and it stands
    // no taller than the line, where a touch target would open a gap.
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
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
        final face = AnimatedClaySurface(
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
                    (inSentence
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(
                            horizontal: ClaySpacing.tight,
                            vertical: 2,
                          )),
                child: claySlot(
                  label,
                  theme.textTheme.body
                      .copyWith(
                        color: ink,
                        decoration: disabled ? null : TextDecoration.underline,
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
        );
        return inSentence ? face : clayTapTarget(context, layered, child: face);
      },
    );
    return inSentence ? MediaQuery.withNoTextScaling(child: link) : link;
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

/// A key of the keyboard, such as ⌘ or K, to show a shortcut in a menu or a
/// help text.
///
/// ```dart
/// Row(children: [ClayKbd('⌘'), SizedBox(width: 4), ClayKbd('K')])
/// ```
class ClayKbd extends StatelessWidget {
  /// A key called [label].
  const ClayKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// The text on the key.
  final String label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.kbdStyle].
  ///
  /// Doesn't use `iconSize`.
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
