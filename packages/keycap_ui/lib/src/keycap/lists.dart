/// Keycap's section headings, groups of rows, rows, lines and cards.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/row_toggle.dart';
import 'parts/spring_value.dart';
import 'theme.dart';

/// The heading of a section, with a [trailing] widget at its end.
///
/// ```dart
/// const KeycapSectionHeader(Text('Editor'))
/// ```
class KeycapSectionHeader extends StatelessWidget {
  /// A heading with [text].
  const KeycapSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.semanticLabel,
    this.style,
  });

  /// The heading, usually a [Text], which is shown in capital letters.
  final Widget text;

  /// The name for a screen reader; null uses [text].
  final String? semanticLabel;

  /// A widget at the end, such as a button or a number.
  final Widget? trailing;

  /// The style. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style], const {});
    final words = semanticLabel ?? keycapTextOf(text);
    final legend = Semantics(
      header: true,
      label: words,
      excludeSemantics: words != null,
      child: keycapText(
        keycapCaps(text, locale: Localizations.maybeLocaleOf(context)),
        // One line, two at a larger text size, as a list row's title.
        maxLines: MediaQuery.textScalerOf(context).scale(16) > 16 ? 2 : 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.legend
            .merge(layered.textStyle)
            .copyWith(color: layered.foregroundColor),
      ),
    );
    final header = keycapSized(
      layered,
      Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.only(
              start: KeycapSpacing.regular,
              // A printed key's words (12 in from its edge) end on the rows'.
              end: trailing == null
                  ? KeycapSpacing.regular
                  : KeycapSpacing.regular - 12,
              top: KeycapSpacing.small,
              bottom: KeycapSpacing.small,
            ),
        child: trailing == null
            ? legend
            : Row(
                children: [
                  Expanded(child: legend),
                  const SizedBox(width: KeycapSpacing.small),
                  trailing!,
                ],
              ),
      ),
    );
    // For the contents of a page.
    final name = semanticLabel ?? keycapTextOf(text);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('text', text));
  }
}

/// A line between rows, or with [vertical] between columns.
///
/// ```dart
/// const KeycapDivider(indent: 16)
/// ```
class KeycapDivider extends StatelessWidget {
  /// A line from [indent] to [endIndent].
  const KeycapDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.vertical = false,
    this.style,
  });

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// Whether the line is vertical.
  final bool vertical;

  /// The style; it overrides [KeycapThemeData.dividerStyle]. `side` or
  /// `sideColor` is for the line. Uses only `sideColor`, `side`, `padding`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dividerStyle], const {});
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final side = layered.side;
    final color =
        layered.sideColor ??
        side?.color ??
        (contrast ? c.textMuted : c.hairline);
    final width = side?.width ?? 1;
    return Padding(
      padding:
          layered.padding(Directionality.of(context)) ??
          (vertical
              ? EdgeInsets.only(top: indent, bottom: endIndent)
              : EdgeInsetsDirectional.only(start: indent, end: endIndent)),
      child: keycapSized(
        layered,
        vertical
            ? LimitedBox(
                maxHeight: 0,
                child: SizedBox(
                  width: width,
                  height: double.infinity,
                  child: ColoredBox(color: color),
                ),
              )
            : LimitedBox(
                maxWidth: 0,
                child: SizedBox(
                  width: double.infinity,
                  height: width,
                  child: ColoredBox(color: color),
                ),
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0));
  }
}

// Where a row stands in its group: its focus band's corners follow the
// well's on the ends.
class _RowPlace extends InheritedWidget {
  const _RowPlace({
    required this.first,
    required this.last,
    required super.child,
  });

  final bool first;
  final bool last;

  static _RowPlace? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RowPlace>();

  @override
  bool updateShouldNotify(_RowPlace old) =>
      old.first != first || old.last != last;
}

/// A group of rows in one box, with lines between them, an optional [header]
/// above and a [footer] below.
///
/// ```dart
/// KeycapListGroup(header: const Text('Account'), children: const [KeycapListTile(title: Text('Name'), trailingText: Text('Mira Okafor'))])
/// ```
class KeycapListGroup extends StatelessWidget {
  /// A group with the rows [children].
  const KeycapListGroup({
    super.key,
    required this.children,
    this.header,
    this.headerTrailing,
    this.footer,
    this.style,
  });

  /// The rows, usually [KeycapListTile]s.
  final List<Widget> children;

  /// The heading above the group, usually a [Text].
  final Widget? header;

  /// A widget at the end of the heading.
  final Widget? headerTrailing;

  /// A note below the group.
  final Widget? footer;

  /// The style; it overrides [KeycapThemeData.wellStyle]. It is for the box
  /// round the rows.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.wellStyle], const {});
    final pad = layered.padding(Directionality.of(context));
    // A well the style shapes holds its rows concentric: a lit row's floor
    // and a focused row's band take the well's corners less their inset.
    final radii = layered.borderRadius;
    final steps = layered.corners;
    final outline =
        layered.shape ??
        (steps != null
            ? theme.shapeScheme.corners.borderOf(
                steps.over(const RawCorners.all(RawCorner.medium)),
              )
            : radii != null
            ? theme.shapeFor(radii) ??
                  RoundedRectangleBorder(borderRadius: radii)
            : null);
    Widget nest(Widget rows) => outline == null
        ? rows
        : KeycapNest(
            outline: keycapInset(outline, pad ?? EdgeInsets.zero),
            child: rows,
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          KeycapSectionHeader(header!, trailing: headerTrailing),
        KeycapWell(
          page: true,
          style: style,
          padding: pad ?? EdgeInsets.zero,
          child: nest(
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in children.indexed) ...[
                  if (i > 0)
                    // Beside a lit row the rule runs from wall to wall, as the
                    // tint does, so the tint never stands over a step of the
                    // floor at its ends.
                    _lit(children[i - 1]) || _lit(row)
                        ? const KeycapDivider()
                        : const KeycapDivider(
                            indent: KeycapSpacing.regular,
                            endIndent: KeycapSpacing.regular,
                          ),
                  _RowPlace(
                    first: i == 0,
                    last: i == children.length - 1,
                    child: row,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: KeycapSpacing.regular,
              end: KeycapSpacing.regular,
              top: KeycapSpacing.small,
            ),
            child: keycapText(
              footer!,
              style: theme.textTheme.secondary.merge(layered.textStyle),
            ),
          ),
      ],
    );
  }

  // Whether [row] is lit: a chosen row, its tint from wall to wall.
  static bool _lit(Widget row) => row is KeycapListTile && row.selected;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('header', header, defaultValue: null))
      ..add(IntProperty('rows', children.length));
  }
}

/// A row of a list, with a [title], a [subtitle] below it and optional widgets
/// at both ends. With [onTap] it can be pressed.
///
/// ```dart
/// KeycapListTile(title: const Text('Shortcuts'), leading: const Icon(LucideIcons.keyboard), onTap: openShortcuts)
/// ```
class KeycapListTile extends StatelessWidget {
  /// A row with [title].
  const KeycapListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.trailingText,
    this.value,
    this.onTap,
    this.selected = false,
    this.showChevron,
    this.isDestructiveAction = false,
    this.enabled = true,
    this.maxTitleLines,
    this.maxSubtitleLines = 1,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// The largest number of lines of the [title]; null is one, or two in a large
  /// text size.
  final int? maxTitleLines;

  /// A second line below the title.
  final Widget? subtitle;

  /// An icon or a small picture at the start.
  final Widget? leading;

  /// A widget at the end, such as a switch or a checkbox.
  final Widget? trailing;

  /// A value as text at the end. It goes below the title if there is too little
  /// space.
  final Widget? trailingText;

  /// The chosen value, such as "Daily", on a small button at the end. Use it
  /// only if [onTap] opens a choice; otherwise use [trailingText].
  final Widget? value;

  /// Called when the row is pressed; null for a row that isn't a button.
  final VoidCallback? onTap;

  /// Whether it is the selected row, such as the one whose details are beside
  /// the list.
  final bool selected;

  /// Whether an arrow at the end shows that the row opens something; null shows
  /// it when there is an [onTap].
  final bool? showChevron;

  /// Whether the row destroys something. Its text is then red.
  final bool isDestructiveAction;

  /// Whether it can be used.
  final bool enabled;

  /// The largest number of lines of the [subtitle].
  final int maxSubtitleLines;

  /// The name for a screen reader; null reads the texts of the row.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [KeycapThemeData.listTileStyle].
  ///
  /// Doesn't use `backgroundColor`, `sideColor`, `overlayColor`, `depth` and
  /// `shadows`. Also uses `iconSize` and `mouseCursor`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final place = _RowPlace.of(context);
    Widget row(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.listTileStyle], states);
      final off = !enabled;
      final ink =
          layered.foregroundColor ??
          (off
              ? c.textDisabled
              : isDestructiveAction
              ? c.dangerText
              : c.text);
      final chevron =
          showChevron ?? (onTap != null && trailing == null && value == null);
      // Density changes a row's height, never where its words start: they
      // line up with the group's header and a card's content at every density.
      const pad = KeycapSpacing.regular;
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RawCapCenter(
            child: keycapText(
              title,
              maxLines:
                  maxTitleLines ??
                  (MediaQuery.textScalerOf(context).scale(16) > 16 ? 2 : 1),
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.body
                  .merge(layered.textStyle)
                  .copyWith(
                    color: ink,
                    fontWeight: selected ? FontWeight.w500 : null,
                  ),
            ),
          ),
          if (subtitle != null)
            keycapText(
              subtitle!,
              maxLines: maxSubtitleLines,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.secondary.copyWith(
                color: off ? c.textDisabled : c.textMuted,
              ),
            ),
        ],
      );
      return ConstrainedBox(
        constraints: keycapConstraints(
          layered,
          minHeight: theme.controlHeight + 8,
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsetsDirectional.only(
                start: pad,
                end: pad,
                top: KeycapSpacing.small + 2,
                bottom: KeycapSpacing.small + 2,
              ),
          child: Row(
            children: [
              if (leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: layered.iconSize ?? 20,
                    color: off
                        ? c.textDisabled
                        : isDestructiveAction
                        ? c.dangerText
                        : c.textMuted,
                  ),
                  child: leading!,
                ),
                const SizedBox(width: KeycapSpacing.medium + 2),
              ],
              Expanded(
                child: RawBesideOrUnder(
                  spacing: KeycapSpacing.medium,
                  underSpacing: KeycapSpacing.tight,
                  end: trailingText == null
                      ? null
                      : keycapText(
                          trailingText!,
                          style: theme.textTheme.secondary.copyWith(
                            color: off ? c.textDisabled : c.textMuted,
                          ),
                        ),
                  child: value == null
                      ? words
                      : _WordsAndValue(
                          words: words,
                          value: KeycapValueCap(
                            label: value!,
                            pressed: states.contains(WidgetState.pressed),
                            enabled: enabled && onTap != null,
                          ),
                        ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: KeycapSpacing.medium),
                trailing!,
              ],
              if (chevron) ...[
                const SizedBox(width: KeycapSpacing.small),
                // Toward the row's end: the left in right-to-left.
                keycapGlyph(
                  context,
                  RawGlyph.chevronEnd,
                  size: 18,
                  color: off ? c.textDisabled : c.textMuted,
                ),
              ],
            ],
          ),
        ),
      );
    }

    Widget floor(Set<WidgetState> states, Widget child) {
      final pressed = states.contains(WidgetState.pressed);
      final focused = states.contains(WidgetState.focused);
      // On a page (a group's), the page's floors; in a small well, the
      // well's.
      final page = KeycapWell.isPage(context);
      final lit = page
          ? c.pageSelected
          : Color.lerp(
              c.well,
              c.modifier.top,
              c.brightness == Brightness.light ? 0.30 : 0.75,
            )!;
      // In dark mode a held row takes the page's pressed shade wherever it
      // lies: the well's own is 7 levels off the case, too near it to see.
      final down = (page || c.brightness == Brightness.dark)
          ? c.pagePressed
          : c.wellPressed;
      final color = pressed
          ? down
          : selected
          ? lit
          : down.withValues(alpha: 0);
      final first = place?.first ?? true;
      final last = place?.last ?? true;
      final direction = Directionality.of(context);
      // A shape on the row's own style draws its floor and band; in a group
      // the app shapes, the ends run concentric with the group, square
      // between. The band runs concentric inside the floor.
      final rowStyle = RawStyleOf([style, theme.listTileStyle], states);
      final own = keycapStyledOutline(theme, rowStyle);
      final nest = KeycapNest.of(context);
      final placed =
          own ?? (nest == null ? null : _rowIn(nest, direction, first, last));
      // A side the style gives runs round the floor, in its outline.
      final side = keycapStateSide(rowStyle);
      final shape = side == null
          ? placed
          : (placed ?? const RoundedRectangleBorder()).copyWith(side: side);
      return KeycapSpringColor(
        color: color,
        darken: KeycapTheme.of(context).motion.press,
        lighten: KeycapTheme.of(context).motion.release,
        builder: (context, color, child) => shape == null
            ? ColoredBox(color: color, child: child)
            : DecoratedBox(
                decoration: ShapeDecoration(color: color, shape: shape),
                child: child,
              ),
        child: KeycapSpringValue(
          value: focused ? 1 : 0,
          spring: KeycapTheme.of(context).motion.colour,
          spatial: false,
          builder: (context, f, child) => CustomPaint(
            // The keyboard's focus: the floor lit under the row's words, over
            // the shade of a chosen row, which would hide it.
            painter: KeycapFloorLight(
              keycapFocusLight(c).withValues(alpha: f.clamp(0.0, 1.0)),
              shape: placed,
              direction: direction,
            ),
            child: child,
          ),
          child: child,
        ),
      );
    }

    final label = semanticLabel;
    if (onTap == null || !enabled) {
      return MergeSemantics(
        child: Semantics(
          label: label,
          child: floor({if (!enabled) WidgetState.disabled}, row(const {})),
        ),
      );
    }
    final rowToggle = KeycapRowToggle.of(context);
    return RawButton(
      mouseCursor: keycapCursor([style, theme.listTileStyle]),
      onPressed: onTap,
      focusNode: focusNode,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: label,
      semanticValue: keycapTextOf(value),
      // A switch row says it is on or off, not that it is a button.
      role: rowToggle == null
          ? RawButtonRole.button
          : RawButtonRole.toggleSwitch,
      checked: rowToggle,
      // A control at the row's end (a checkbox, a menu) keeps a node of its
      // own, which a screen reader reaches apart from the row, as in a
      // Material ListTile; the row's words still name the row. A switch row
      // is the switch, so its switch stays in the row's node.
      mergeSemantics: trailing == null || rowToggle != null,
      builder: (context, states, _) => floor(states, row(states)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A card with [child]. With [onTap] it can be pressed.
///
/// ```dart
/// KeycapCard(onTap: open, child: Text(note.title))
/// ```
class KeycapCard extends StatelessWidget {
  /// A card with [child].
  const KeycapCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.semanticLabel,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The space between the card's edge and [child]; null uses [defaultPadding].
  final EdgeInsetsGeometry? padding;

  /// Called when it is pressed; null for a card that isn't a button.
  final VoidCallback? onTap;

  /// The name for a screen reader. Used only with [onTap].
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.wellStyle]. Uses only
  /// `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding` and `mouseCursor`.
  final KeycapStyle? style;

  /// The space between a card's edge and its content by default.
  static const EdgeInsets defaultPadding = EdgeInsets.all(
    KeycapSpacing.regular,
  );

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    Widget well(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.wellStyle], states);
      return KeycapWell(
        page: true,
        style: style,
        backgroundColor: states.contains(WidgetState.pressed)
            ? c.pagePressed
            : null,
        borderColor: states.contains(WidgetState.focused)
            ? keycapFocusLight(c)
            : null,
        padding:
            layered.padding(Directionality.of(context)) ??
            padding ??
            defaultPadding,
        child: child,
      );
    }

    if (onTap == null) return well(const {});
    return RawButton(
      mouseCursor: keycapCursor([style, theme.selectStyle]),
      onPressed: onTap,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => well(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('pressable', value: onTap != null, ifTrue: 'pressable'),
    );
  }
}

/// The small button with the chosen value at the end of a row, for a row of
/// your own. It can't be pressed itself; it goes down together with its row.
///
/// ```dart
/// KeycapValueCap(label: const Text('Inbox'), pressed: states.contains(WidgetState.pressed))
/// ```
class KeycapValueCap extends StatelessWidget {
  /// A small button with [label].
  const KeycapValueCap({
    super.key,
    required this.label,
    this.pressed = false,
    this.enabled = true,
    this.style,
  });

  /// The chosen value, usually a [Text].
  final Widget label;

  /// The style; it overrides [KeycapThemeData.selectStyle].
  ///
  /// Also uses `motion`.
  final KeycapStyle? style;

  /// Whether its row is pressed.
  final bool pressed;

  /// Whether it can be used.
  final bool enabled;

  /// The height.
  static const double height = 32;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final states = {
      if (pressed) WidgetState.pressed,
      if (!enabled) WidgetState.disabled,
    };
    final layered = RawStyleOf([style, theme.selectStyle], states);
    final strength = keycapStrengthOf(theme, layered);
    final full = strength == KeycapStrength.full;
    final face = layered.on(
      keycapKeyDecoration(
        theme,
        KeycapKind.alpha,
        states,
        strength: strength,
        ground: KeycapGroundScope.of(context),
      ).copyWith(radius: full ? theme.radius(RawCorner.extraSmall) : null),
      theme.shapeScheme.corners,
    );
    final tall = keycapControlSize(
      layered,
      Size(
        0,
        // A quieter one is as high as the small keys it stands among.
        KeycapMetrics.grown(
          context,
          full ? height : height + 4,
          theme.textTheme.secondary,
        ),
      ),
    ).height;
    final walls = keycapWalls(theme, tall, strength);
    return ExcludeSemantics(
      child: keycapSized(
        layered,
        SizedBox(
          height: tall,
          child: AnimatedKeycapCap(
            motion: layered.motion,
            decoration: face,
            walls: walls,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsetsDirectional.only(
                    start: KeycapSpacing.small + 2,
                    end: KeycapSpacing.small,
                  ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: RawCapCenter(
                      child: keycapText(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.secondary
                            .merge(layered.textStyle)
                            .copyWith(
                              color: face.legend,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: KeycapSpacing.tight),
                  // The select's sign: what opens a choice ends in it.
                  keycapGlyph(
                    context,
                    RawGlyph.dropdown,
                    size: 14,
                    color: enabled
                        ? theme.colors.textMuted
                        : theme.colors.textDisabled,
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
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'));
  }
}

/// The text of a row with its value at the end, or below it if there is too
/// little space.
class _WordsAndValue extends MultiChildRenderObjectWidget {
  _WordsAndValue({required Widget words, required Widget value})
    : super(children: [words, value]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordsAndValue(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWordsAndValue renderObject,
  ) => renderObject.textDirection = Directionality.of(context);
}

class _WordsAndValueData extends ContainerBoxParentData<RenderBox> {}

class _RenderWordsAndValue extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _WordsAndValueData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _WordsAndValueData> {
  _RenderWordsAndValue(this._textDirection);

  // The row's gap between its words and what ends it, and the step under
  // the words when the cap goes below them.
  static const double _gap = KeycapSpacing.medium;
  static const double _under = KeycapSpacing.tight;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _words => firstChild!;
  RenderBox get _value => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _WordsAndValueData) {
      child.parentData = _WordsAndValueData();
    }
  }

  double get _valueWidth => _value.getMaxIntrinsicWidth(double.infinity);

  bool _beside(double width) =>
      !width.isFinite ||
      _words.getMinIntrinsicWidth(double.infinity) + _gap + _valueWidth <=
          width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _words.getMinIntrinsicWidth(double.infinity),
    _value.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _words.getMaxIntrinsicWidth(double.infinity) + _gap + _valueWidth;

  double _height(double width, double Function(RenderBox, double) of) {
    if (_beside(width)) {
      final value = math.min(_valueWidth, width);
      return math.max(
        of(_words, math.max(0, width - _gap - value)),
        of(_value, value),
      );
    }
    return of(_words, width) + _under + of(_value, width);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (c, w) => c.getMaxIntrinsicHeight(w));

  /// The size, and the places of the text and the value.
  (Size, Offset, Offset) _arrange(
    BoxConstraints constraints,
    Size Function(RenderBox, BoxConstraints) layout,
  ) {
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final rtl = _textDirection == TextDirection.rtl;
    final value = layout(_value, BoxConstraints(maxWidth: width));
    if (_beside(width)) {
      final words = layout(
        _words,
        BoxConstraints.tightFor(width: math.max(0, width - _gap - value.width)),
      );
      final size = constraints.constrain(
        Size(width, math.max(words.height, value.height)),
      );
      return (
        size,
        Offset(
          rtl ? size.width - words.width : 0,
          (size.height - words.height) / 2,
        ),
        Offset(
          rtl ? 0 : size.width - value.width,
          (size.height - value.height) / 2,
        ),
      );
    }
    final words = layout(_words, BoxConstraints.tightFor(width: width));
    final size = constraints.constrain(
      Size(width, words.height + _under + value.height),
    );
    return (
      size,
      Offset.zero,
      Offset(rtl ? size.width - value.width : 0, words.height + _under),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, (c, b) => c.getDryLayout(b)).$1;

  @override
  void performLayout() {
    final (size, words, value) = _arrange(constraints, (c, b) {
      c.layout(b, parentUsesSize: true);
      return c.size;
    });
    this.size = size;
    (_words.parentData! as _WordsAndValueData).offset = words;
    (_value.parentData! as _WordsAndValueData).offset = value;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// A row's outline in a group shaped [nest]: the group's corners (less the
// group's inset, which [nest] carries) at the ends it holds, square between.
OutlinedBorder _rowIn(
  OutlinedBorder nest,
  TextDirection direction,
  bool first,
  bool last,
) {
  final r = keycapRadii(nest, direction);
  final radii = BorderRadius.only(
    topLeft: first ? r.topLeft : Radius.zero,
    topRight: first ? r.topRight : Radius.zero,
    bottomLeft: last ? r.bottomLeft : Radius.zero,
    bottomRight: last ? r.bottomRight : Radius.zero,
  );
  return switch (nest) {
    final RawCornerBorder corner => corner.copyWith(
      full: false,
      borderRadius: radii,
    ),
    _ => RoundedRectangleBorder(borderRadius: radii),
  };
}
