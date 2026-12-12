/// Gloss's other actions: a row of pearl keys set in one trough (a button
/// group, a toggle group), the split key, the link and the keycap that
/// names a key.
library;

import 'parts/part_style.dart';

import 'package:flutter/foundation.dart';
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

/// The inset between a trough and the keys set in it, all round.
const double _troughInset = 2;

/// One key of a [GlossButtonGroup].
@immutable
class GlossButtonGroupItem {
  /// A key named [label] that does [onPressed]; null disables it.
  const GlossButtonGroupItem({
    required this.label,
    this.semanticLabel,
    required this.onPressed,
    this.icon,
    this.selected,
  });

  /// What the key says; with [GlossButtonGroup.iconsOnly], what a screen
  /// reader and the tooltip say.
  final Widget label;

  /// Spoken name for content that has no plain text.
  final String? semanticLabel;

  /// The name used for announcements and keyboard matching.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// What the key does; null disables it.
  final VoidCallback? onPressed;

  /// The key's glyph, before its text: an [Icon] (sized and coloured by the
  /// key), an SVG, a painted mark.
  final Widget? icon;

  /// Whether the key latches: on (true) it stays sunk into the trough, as a
  /// key held down, and a screen reader hears it selected; off (false) it
  /// stands up. Null: a plain key.
  final bool? selected;
}

/// A row of pearl keys set side by side in one trough: a toolbar.
///
/// Each key presses on its own, sinking into the trough; the trough stands
/// a control's height, so a group sits level with the fields beside it. A
/// key can latch ([GlossButtonGroupItem.selected]). Keys too wide for their
/// row scroll along the trough.
///
/// The trough is one Tab stop: Tab enters on the key last used, else the
/// first, and the next Tab leaves. Left and Right move between the keys,
/// round the ends, mirrored right to left; Home and End go to the first and
/// the last; keys that are off are passed over. It is one toolbar to a
/// screen reader, named by [semanticLabel].
///
/// ```dart
/// GlossButtonGroup(items: [GlossButtonGroupItem(label: Text('Copy'), onPressed: () {}), GlossButtonGroupItem(label: Text('Share'), onPressed: () {})])
/// ```
class GlossButtonGroup extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A trough of [items].
  const GlossButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The keys, in order.
  final List<GlossButtonGroupItem> items;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// Whether the keys show their glyphs only (each item needs an icon).
  final bool iconsOnly;

  /// This group's own style, over [GlossThemeData.buttonGroupStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
  /// A choice [value] named [label].
  const GlossToggle({
    required this.value,
    required this.label,
    this.semanticLabel,
    this.icon,
    this.enabled = true,
  });

  /// What choosing it means.
  final T value;

  /// What it says; with [GlossToggleGroup.iconsOnly], what a screen reader
  /// says.
  final Widget label;

  /// Spoken name for content that has no plain text.
  final String? semanticLabel;

  /// The name used for announcements and keyboard matching.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// Its glyph: an [Icon] (sized and coloured by the toggle), an SVG, a
  /// painted mark.
  final Widget? icon;

  /// Whether it can be pressed.
  final bool enabled;
}

/// Toggles set in one trough: what is on stands up as a pearl key, what is
/// off lies flat in the trough. Any number at once (bold, italic) or one
/// of several.
///
/// ```dart
/// GlossToggleGroup<String>(toggles: const [GlossToggle(value: 'veg', label: Text('Vegetarian')), GlossToggle(value: 'gf', label: Text('Gluten-free'))], selected: const {'veg'}, onSelectionChanged: (next) {})
/// ```
class GlossToggleGroup<T> extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A trough of [toggles], [selected] on.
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

  /// This group's own style, over [GlossThemeData.toggleGroupStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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

/// A key with its menu beside it: the main action on the left, a narrow
/// key with a chevron that opens the others, moulded as one piece with a
/// seam between. Gel when it is the screen's action ([filled]), pearl
/// otherwise.
///
/// ```dart
/// GlossSplitButton(label: Text('Add to week'), onPressed: () {}, actions: [GlossSplitAction(label: 'Add to next week', onPressed: () {})])
/// ```
class GlossSplitButton extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A pearl split key.
  const GlossSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = false;

  /// A gel split key, for the one action a screen is for.
  const GlossSplitButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : filled = true;

  /// The main action's words.
  final Widget label;

  /// The main action; null disables the main key (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<GlossSplitAction> actions;

  /// What a screen reader calls the menu key.
  final String? menuLabel;

  /// Whether it is the gel key.
  final bool filled;

  /// This key's own style, over [GlossThemeData.splitButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
          const seam = Radius.circular(4);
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
          states: states,
        ),
        surfaceBuilder: (context, info, items) => GlossSurface(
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

/// A link: jade words with a line under them, for a way somewhere else in
/// running text or under a form. Under a press the text deepens and the
/// line fills. Its glaze deepens under keyboard focus.
///
/// ```dart
/// GlossLink(Text('Forgot your password?'), onPressed: () {})
/// ```
class GlossLink extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A link named [label] that does [onPressed]; null disables it.
  const GlossLink(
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

  /// This link's own style, over [GlossThemeData.linkStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
        return RawTapTargetPadding(
          child: AnimatedGlossSurface(
            decoration: glossRowGlaze(
              c,
              highlight: !disabled && (hovered || pressed) ? 1 : 0,
              keyed: !disabled && states.contains(WidgetState.focused) ? 1 : 0,
              radius: glossCorner(theme, RawCorner.extraSmall, 6),
              corners: corners,
            ).copyWith(foreground: ink),
            child: Padding(
              padding: const EdgeInsets.symmetric(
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
          ),
        );
      },
    );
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

/// A keycap that names a key on the keyboard (⌘, K, Esc), as a shortcut
/// is written beside a menu row or in help.
///
/// ```dart
/// Row(children: [GlossKbd('⌘'), SizedBox(width: 4), GlossKbd('K')])
/// ```
class GlossKbd extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A keycap reading [label].
  const GlossKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is printed on the cap.
  final String label;

  /// What a screen reader says for it; null: [label].
  final String? semanticLabel;

  /// This cap's own style, over [GlossThemeData.kbdStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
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
    // By night the cap's letters take the ink: the quiet ink stood at 3.7:1
    // on the night pearl, 3:1 at its lit top.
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
