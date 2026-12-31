/// Button groups, toggle groups, the split button, the link and the keyboard
/// key.
library;

import 'parts/part_style.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'parts/chevron.dart';
import 'parts/menu_parts.dart';
import 'parts/corners.dart';
import 'popovers.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'theme.dart';

/// The gap between a group's edge and its buttons.
const double _troughInset = 2;

/// One button of a [GlossButtonGroup].
@immutable
class GlossButtonGroupItem {
  /// A button [label] that calls [onPressed]; null disables it.
  const GlossButtonGroupItem({
    required this.label,
    this.semanticLabel,
    required this.onPressed,
    this.icon,
    this.selected,
  });

  /// The label. With [GlossButtonGroup.iconsOnly] it is the tooltip and the
  /// name for a screen reader.
  final Widget label;

  /// The name for a screen reader, where the label isn't text.
  final String? semanticLabel;

  /// The name that is read aloud, and that typing finds.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// An icon before the label; an [Icon] takes the button's size and colour.
  final Widget? icon;

  /// Whether the button stays down: true or false for one that toggles, null
  /// for a plain button.
  final bool? selected;
}

/// A toolbar: plain buttons side by side in one recessed group, as high as a
/// field. Buttons that don't fit scroll.
///
/// The group is one Tab stop. The arrow keys, Home and End move between its
/// buttons.
///
/// ```dart
/// GlossButtonGroup(items: [GlossButtonGroupItem(label: Text('Copy'), onPressed: () {}), GlossButtonGroupItem(label: Text('Share'), onPressed: () {})])
/// ```
class GlossButtonGroup extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A group of [items].
  const GlossButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons, in order.
  final List<GlossButtonGroupItem> items;

  /// The toolbar's name for a screen reader.
  final String? semanticLabel;

  /// Whether only icons show; each item then needs one.
  final bool iconsOnly;

  /// Its style, over [GlossThemeData.buttonGroupStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).buttonGroupStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final height = glossGrownHeight(context, theme.controlHeight);
    final corner = glossCorner(theme, RawCorner.small) + _troughInset;
    // An app's corners for the group (its style's `corners`): the keys'
    // outer corners take them and the trough runs concentric outside;
    // the joins between keys stay.
    final keys = glossCornersOf(
      theme,
      RawStyleOf([style, theme.buttonGroupStyle], const {}),
      RawCorner.small,
      Directionality.of(context),
    );
    return RawToolbar(
      semanticLabel: semanticLabel,
      child: SizedBox(
        height: height,
        child: GlossSurface(
          decoration: GlossSurfaceDecoration.well(
            c,
            radius: corner,
          ).copyWith(corners: glossCornersInset(keys, -_troughInset)),
          child: Padding(
            padding: const EdgeInsets.all(_troughInset),
            // Keys too wide for their row (long words, large text) scroll
            // along the trough rather than spill out of it.
            // No scrollbar over the keys, as over a strip of tabs.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0) const SizedBox(width: _troughInset),
                      _GroupKey(
                        item: item,
                        iconOnly: iconsOnly && item.icon != null,
                        corner: corner - _troughInset,
                        corners: keys == null
                            ? null
                            : glossEndCorners(
                                keys,
                                Radius.circular(corner - _troughInset),
                                starts: i == 0,
                                ends: i == items.length - 1,
                              ),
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
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GroupKey extends StatelessWidget {
  const _GroupKey({
    required this.item,
    required this.iconOnly,
    required this.corner,
    required this.corners,
    required this.style,
  });

  final GlossButtonGroupItem item;
  final bool iconOnly;
  final double corner;
  // The key's own corners in a group an app gave corners; null, [corner].
  final BorderRadius? corners;
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: item.onPressed,
      selected: item.selected ?? false,
      semanticSelected: item.selected,
      semanticLabel: iconOnly ? item.spokenLabel : null,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.buttonGroupStyle], states);
        // A latched key stays sunk into the trough.
        final down =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.selected);
        final disabled = states.contains(WidgetState.disabled);
        var face = GlossSurfaceDecoration.pearl(c, radius: corner);
        if (layered.backgroundColor != null) {
          face = face.glazed(layered.backgroundColor!);
        }
        face = face.copyWith(
          corners: corners,
          foreground:
              layered.foregroundColor ?? (disabled ? c.textDisabled : c.text),
          lens: disabled ? 0.25 : null,
          lift: disabled ? 0.3 : null,
          travel: down ? 1 : 0,
          focus: glossGlazeOf(c, states),
        );
        final glyph = item.icon == null
            ? null
            : IconTheme.merge(
                data: IconThemeData(size: layered.iconSize ?? 20),
                child: item.icon!,
              );
        return RawTapTargetPadding(
          child: AnimatedGlossSurface(
            decoration: face,
            child: SizedBox(
              height: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: iconOnly ? 0 : GlossSpacing.regular,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: iconOnly ? theme.controlHeight - 4 : 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ?glyph,
                      if (glyph != null && !iconOnly)
                        const SizedBox(width: GlossSpacing.small),
                      if (!iconOnly)
                        DefaultTextStyle.merge(
                          style: theme.textTheme.label.merge(layered.textStyle),
                          maxLines: 1,
                          child: Builder(
                            builder: (context) => RawCapCenter(
                              capHeightFactor: glossCapHeightFactor,
                              child: glossContent(
                                item.label,
                                style: TextStyle(
                                  color: DefaultTextStyle.of(context)
                                      .style
                                      .color,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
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

/// One choice of a [GlossToggleGroup].
@immutable
class GlossToggle<T> {
  /// The choice [value], labelled [label].
  const GlossToggle({
    required this.value,
    required this.label,
    this.semanticLabel,
    this.icon,
    this.enabled = true,
  });

  /// What choosing it means.
  final T value;

  /// The label. With [GlossToggleGroup.iconsOnly] it is the name for a screen
  /// reader.
  final Widget label;

  /// The name for a screen reader, where the label isn't text.
  final String? semanticLabel;

  /// The name that is read aloud, and that typing finds.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// An icon; an [Icon] takes the toggle's size and colour.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;
}

/// Toggles side by side in one group. Those that are on stand up, those that
/// are off lie flat. Any number can be on, or one with [multiSelectionEnabled]
/// false.
///
/// ```dart
/// GlossToggleGroup<String>(toggles: const [GlossToggle(value: 'veg', label: Text('Vegetarian')), GlossToggle(value: 'gf', label: Text('Gluten-free'))], selected: const {'veg'}, onSelectionChanged: (next) {})
/// ```
class GlossToggleGroup<T> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A group of [toggles] with [selected] on.
  const GlossToggleGroup({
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
  final List<GlossToggle<T>> toggles;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the new set of values; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on; false allows one.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// Whether only icons show.
  final bool iconsOnly;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.toggleGroupStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).toggleGroupStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final corner = glossCorner(theme, RawCorner.small) + _troughInset;
    final byValue = {for (final t in toggles) t.value: t};
    // An app's corners for the group: the end toggles' outer corners take
    // them and the trough runs concentric outside; the joins stay.
    final ends = glossCornersOf(
      theme,
      RawStyleOf([style, theme.toggleGroupStyle], const {}),
      RawCorner.small,
      Directionality.of(context),
    );
    final height = glossGrownHeight(context, theme.controlHeight);
    return SizedBox(
      height: height,
      child: GlossSurface(
        decoration: GlossSurfaceDecoration.well(
          c,
          radius: corner,
        ).copyWith(corners: glossCornersInset(ends, -_troughInset)),
        child: Padding(
          padding: const EdgeInsets.all(_troughInset),
          child: RawSegmentedButton<T>(
            options: [for (final t in toggles) t.value],
            selected: selected,
            onSelectionChanged: onSelectionChanged,
            multiSelectionEnabled: multiSelectionEnabled,
            emptySelectionAllowed: emptySelectionAllowed,
            isEnabled: (v) =>
                onSelectionChanged != null && (byValue[v]?.enabled ?? true),
            labelOf: (v) => byValue[v]?.spokenLabel ?? '$v',
            semanticLabel: semanticLabel,
            minimumSize: Size(0, height - 2 * _troughInset),
            // Toggles too wide for their row scroll along the trough
            // rather than spill out of it.
            // No scrollbar over the keys, as over a strip of tabs.
            layoutBuilder: (context, items) => ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0) const SizedBox(width: _troughInset),
                      item,
                    ],
                  ],
                ),
              ),
            ),
            itemBuilder: (context, value, states) {
              final toggle = byValue[value]!;
              final layered = RawStyleOf([
                style,
                theme.toggleGroupStyle,
              ], states);
              final on = states.contains(WidgetState.selected);
              final disabled = states.contains(WidgetState.disabled);
              final clear = c.well.withValues(alpha: 0);
              var face = on
                  ? GlossSurfaceDecoration.pearl(
                      c,
                      radius: corner - _troughInset,
                    )
                  : GlossSurfaceDecoration(
                      top: clear,
                      middle: clear,
                      bottom: clear,
                      foreground: c.textSecondary,
                      radius: corner - _troughInset,
                    );
              if (on && layered.backgroundColor != null) {
                face = face.glazed(layered.backgroundColor!);
              }
              final at = toggles.indexWhere((t) => t.value == value);
              face = face.copyWith(
                corners: ends == null
                    ? null
                    : glossEndCorners(
                        ends,
                        Radius.circular(corner - _troughInset),
                        starts: at == 0,
                        ends: at == toggles.length - 1,
                      ),
                foreground:
                    layered.foregroundColor ??
                    (disabled
                        ? c.textDisabled
                        : on
                        ? c.text
                        : c.textSecondary),
                lens: disabled && on ? 0.25 : null,
                travel: states.contains(WidgetState.pressed) ? 1 : 0,
                focus: glossGlazeOf(c, states),
              );
              final only = iconsOnly && toggle.icon != null;
              return AnimatedGlossSurface(
                decoration: face,
                child: SizedBox(
                  height: double.infinity,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: only ? theme.controlHeight - 4 : 0,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: only ? 0 : GlossSpacing.regular,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (toggle.icon != null)
                            IconTheme.merge(
                              data: IconThemeData(size: layered.iconSize ?? 20),
                              child: toggle.icon!,
                            ),
                          if (toggle.icon != null && !only)
                            const SizedBox(width: GlossSpacing.small),
                          if (!only)
                            Builder(
                              builder: (context) => RawCapCenter(
                                capHeightFactor: glossCapHeightFactor,
                                child: glossContent(
                                  toggle.label,
                                  maxLines: 1,
                                  style: theme.textTheme.label
                                      .copyWith(
                                        color: DefaultTextStyle.of(context)
                                            .style
                                            .color,
                                      )
                                      .merge(layered.textStyle),
                                ),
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

/// One action in a [GlossSplitButton]'s menu.
typedef GlossSplitAction = RawSplitAction;

/// A button for the main action, joined to a narrow one that opens a menu with
/// the others. [filled] when it is the screen's main action.
///
/// ```dart
/// GlossSplitButton(label: Text('Add to week'), onPressed: () {}, actions: [GlossSplitAction(label: 'Add to next week', onPressed: () {})])
/// ```
class GlossSplitButton extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A plain split button.
  const GlossSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = false;

  /// A split button in the accent colour, for the one main action on a screen.
  const GlossSplitButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = true;

  /// The main action's label.
  final Widget label;

  /// The main action; null disables it, and the menu stays.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<GlossSplitAction> actions;

  /// The menu button's name for a screen reader.
  final String? menuLabel;

  /// Whether it is in the accent colour.
  final bool filled;

  /// Its style, over [GlossThemeData.splitButtonStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).splitButtonStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final side = theme.controlHeight;
    final height = glossGrownHeight(context, side);
    final corner = height / 2;
    return SizedBox(
      height: height,
      child: RawSplitButton(
        motion: RawMotion.spring(
          dampingRatio: theme.motion.panelSpring.dampingRatio,
          stiffness: theme.motion.panelSpring.stiffness,
        ),
        label: glossLabelText(label),
        labelWidget: label,
        onPressed: onPressed,
        actions: actions,
        menuLabel: menuLabel,
        minimumSize: Size(side, height),
        // The main half gives way where the two are wider than the row
        // (large text on a phone): its label ends in an ellipsis.
        layoutBuilder: (context, main, toggle) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: main),
            toggle,
          ],
        ),
        buttonBuilder: (context, details) {
          final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
          final layered = RawStyleOf([style, theme.splitButtonStyle], states);
          final disabled = states.contains(WidgetState.disabled);
          final main = part == RawSplitPart.main;
          var face = filled && !disabled
              ? GlossSurfaceDecoration.gel(c)
              : GlossSurfaceDecoration.pearl(c);
          if (layered.backgroundColor != null) {
            face = face.glazed(layered.backgroundColor!);
          }
          face = face.copyWith(
            foreground:
                layered.foregroundColor ??
                (disabled
                    ? c.textDisabled
                    : filled
                    ? c.onJade
                    : c.text),
            lens: disabled ? 0.25 : null,
            lift: disabled ? 0.3 : null,
            travel: states.contains(WidgetState.pressed) || (!main && open)
                ? 1
                : 0,
            focus: glossGlazeOf(c, states),
          );
          // One moulded piece: each half round on its outer side, nearly
          // square at the seam between them. A face is laid from the
          // reading start (its left is the start), so the main half's
          // left is its outer side in either direction. An app's corners
          // (the style's `corners` or `shape`) take the outer sides.
          final seam = Radius.circular(
            math.min(4, theme.shapeScheme.corners.fullMaxRadius ?? 4),
          );
          final outer =
              glossCornersOf(
                theme,
                layered,
                RawCorner.full,
                Directionality.of(context),
              ) ??
              BorderRadius.circular(corner);
          final shape = glossEndCorners(outer, seam, starts: main, ends: !main);
          final child = main
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: GlossSpacing.large - GlossMetrics.borderPadding,
                    end: GlossSpacing.regular + GlossMetrics.borderPadding,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Builder(
                      builder: (context) => RawCapCenter(
                        capHeightFactor: glossCapHeightFactor,
                        child: glossContent(
                          label,
                          maxLines: 1,
                          style: theme.textTheme.label
                              .copyWith(
                                color: DefaultTextStyle.of(context).style.color,
                              )
                              .merge(layered.textStyle),
                        ),
                      ),
                    ),
                  ),
                )
              : SizedBox(
                  width: side - 6,
                  child: Center(
                    child: Builder(
                      builder: (context) => GlossChevron(
                        open: open,
                        color: DefaultTextStyle.of(context).style.color!,
                      ),
                    ),
                  ),
                );
          return Padding(
            padding: EdgeInsetsDirectional.only(
              start: main ? 0 : GlossMetrics.seam,
            ),
            child: RawTapTargetPadding(
              child: AnimatedGlossSurface(
                decoration: face.copyWith(corners: shape),
                child: SizedBox(height: height, child: child),
              ),
            ),
          );
        },
        itemBuilder: (context, action, states) => GlossMenuRow(
          label: action.labelWidget ?? Text(action.label),
          icon: glossIconColumn(action.leading, [
            for (final other in actions) other.leading,
          ]),
          states: states,
        ),
        surfaceBuilder: (context, info, items) => glossPanelArrival(
          info,
          GlossSurface(
            decoration: glossPanelDecoration(
              c,
              radius: glossCorner(GlossTheme.of(context), RawCorner.medium),
            ),
            child: Padding(
              padding: const EdgeInsets.all(glossPanelInset),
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object?>('label', label))
      ..add(FlagProperty('filled', value: filled, ifTrue: 'gel'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link in the accent colour with a line under it, in running text or under a
/// form.
///
/// ```dart
/// GlossLink(Text('Forgot your password?'), onPressed: () {})
/// ```
class GlossLink extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A link [label] that calls [onPressed]; null disables it.
  const GlossLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.style,
  });

  /// The text.
  final Widget label;

  /// Called when pressed; null disables the link.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [GlossThemeData.linkStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).linkStyle], const {}),
    _buildPart,
    interactive: true,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    // Set in a paragraph (a WidgetSpan), it is a run of its words: the paragraph scales it with the reader's text size,
    // and it stands no taller than the line, where a target of its own would open a gap.
    final inLine =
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
                ? Color.lerp(c.jadeText, c.text, 0.45)!
                : c.jadeText);
        // An app's corners for the light beneath the letters.
        final corners = glossCornersOf(
          theme,
          layered,
          RawCorner.extraSmall,
          Directionality.of(context),
        );
        // Printed words on the porcelain: under the pointer or the keys the
        // porcelain beneath them takes the row's pale glaze, and the keys'
        // the gel's light glowing up from its foot; no edge lights.
        final words = AnimatedGlossSurface(
          decoration: glossRowGlaze(
            c,
            highlight: !disabled && (hovered || pressed) ? 1 : 0,
            keyed: !disabled && states.contains(WidgetState.focused) ? 1 : 0,
            radius: glossCorner(theme, RawCorner.extraSmall, 6),
            corners: corners,
          ).copyWith(foreground: ink),
          child: Padding(
            padding: inLine
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(
                    horizontal: GlossMetrics.borderPadding,
                    vertical: 5,
                  ),
            child: glossContent(
              label,
              style: theme.textTheme.body
                  .copyWith(
                    color: ink,
                    decoration: disabled ? null : TextDecoration.underline,
                    decorationColor: ink.withValues(alpha: pressed ? 1 : 0.5),
                    decorationThickness: pressed ? 2 : 1.2,
                  )
                  .merge(layered.textStyle),
            ),
          ),
        );
        return inLine ? words : RawTapTargetPadding(child: words);
      },
    );
    return inLine ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object?>('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// A key on the keyboard, such as ⌘ or Esc, beside a menu row or in help.
///
/// ```dart
/// Row(children: [GlossKbd('⌘'), SizedBox(width: 4), GlossKbd('K')])
/// ```
class GlossKbd extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A key reading [label].
  const GlossKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is on the key.
  final String label;

  /// What a screen reader reads; [label] when null.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.kbdStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).kbdStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    var face =
        GlossSurfaceDecoration.pearl(
          c,
          radius: glossCorner(theme, RawCorner.extraSmall, 6),
        ).copyWith(
          shape: glossMould(layered, theme),
          side: layered.side,
          depth: layered.depth,
          shadows: layered.shadows,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.extraSmall,
            Directionality.of(context),
          ),
        );
    if (layered.backgroundColor != null) {
      face = face.glazed(layered.backgroundColor!);
    }
    // In dark mode the cap's letters take the ink: the quiet ink stood at 3.7:1
    // on dark mode's pearl, 3:1 at its lit top.
    final ink =
        layered.foregroundColor ??
        (c.brightness == Brightness.dark ? c.text : c.textSecondary);
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
        child: GlossSurface(
          decoration: face.copyWith(foreground: ink),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              GlossSpacing.small,
              0,
              GlossSpacing.small,
              GlossMetrics.borderPadding,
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
                      height: 1.6,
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
    properties.add(DiagnosticsProperty<Object?>('label', label));
  }
}
