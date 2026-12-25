/// Carbon's lists and cards: a group of rows on a plane, hairlines between
/// them, section heads under a rule in the text colour, and cards on the next plane
/// up.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show CarbonSparkline;
import 'icons.dart';
import 'parts/choice_faces.dart';
import 'parts/ink_layers.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'parts/words.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawStatTrend;

/// A section's head: a 1 px rule in the text colour over its name in the section
/// type, with an optional [trailing] key at its end. A screen reader hears a heading.
///
/// ```dart
/// const CarbonSectionHeader(Text('Reading now'))
/// ```
///
/// {@category Lists and data}
class CarbonSectionHeader extends StatelessWidget {
  /// A section head.
  const CarbonSectionHeader(this.title, {super.key, this.trailing, this.style});

  /// The section's name (a [Text] takes the section hand).
  final Widget title;

  /// A key at its end ("See all").
  final Widget? trailing;

  /// Overrides, over [CarbonThemeData.sectionHeaderStyle]: the name's words
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the rule's text colour and
  /// weight ([RawStyle.side], else [RawStyle.sideColor]), the space under it
  /// ([RawStyle.padding]), its box's size and where the name stands in it
  /// ([RawStyle.alignment]). `fill`, `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows` don't apply: a heading has no surface of its own.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment` and `textStyle`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final rule = layered.side;
    final words = Semantics(
      header: true,
      child: carbonText(
        title,
        style: theme.textTheme.headingCompact01
            .merge(layered.textStyle)
            .copyWith(
              color: layered.foregroundColor ?? theme.colors.textPrimary,
            ),
      ),
    );
    // Carbon's `.cds--contained-list__header`: 48 high, 16 in, its name in
    // `heading-compact-01`, a 1 px `border-subtle` rule under it.
    return carbonSized(
      layered,
      CarbonRule(
        color: rule?.style == BorderStyle.none
            ? const Color(0x00000000)
            : rule?.color ??
                  layered.sideColor ??
                  theme.colors.borderSubtleAt(CarbonLayer.levelOf(context)),
        width: rule?.width ?? 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: carbonPadding(
              layered,
              context,
              const EdgeInsets.symmetric(horizontal: CarbonSpacing.spacing05),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment:
                        layered.alignment ?? AlignmentDirectional.centerStart,
                    child: words,
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: CarbonSpacing.spacing05),
                  DefaultTextStyle.merge(
                    style: theme.textTheme.helperText01,
                    child: trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A hairline between rows, [indent] from its start.
///
/// ```dart
/// const CarbonDivider(indent: 16)
/// ```
///
/// {@category Lists and data}
class CarbonDivider extends StatelessWidget {
  /// A hairline.
  const CarbonDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  });

  /// Its start's inset.
  final double indent;

  /// Its end's inset.
  final double endIndent;

  /// Overrides, over [CarbonThemeData.dividerStyle]: the line's text colour and
  /// weight ([RawStyle.side], else [RawStyle.sideColor]), the space at its ends
  /// ([RawStyle.padding], when no [indent] or [endIndent] is given) and its
  /// box's height. `fill`, `shape`, `borderRadius`, `corners`, `depth`
  /// and `shadows` don't apply: a rule has no surface.
  ///
  /// Reads only `edge`, `side`, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final layered = RawStyleOf([style, theme.dividerStyle], const {});
    final side = layered.side;
    final own = EdgeInsetsDirectional.only(start: indent, end: endIndent);
    return Padding(
      padding: indent != 0 || endIndent != 0
          ? own
          : carbonPadding(layered, context, own),
      child: carbonSized(
        layered,
        SizedBox(
          height: side?.width ?? 1,
          width: double.infinity,
          child: ColoredBox(
            color: side?.style == BorderStyle.none
                ? const Color(0x00000000)
                : side?.color ??
                      layered.sideColor ??
                      theme.colors.borderSubtleAt(CarbonLayer.levelOf(context)),
          ),
        ),
      ),
    );
  }
}

/// Carbon's contained list: rows on the next layer up, `border-subtle`
/// lines between them, an optional [header] over it and a [footer] note
/// under it. A [CarbonSwipeRow] slides inside the group, its
/// actions cut at its edge.
///
/// ```dart
/// CarbonListGroup(header: const Text('Reading'), children: [CarbonSwitchListTile(title: const Text('Reminders'), value: on, onChanged: setOn)])
/// ```
///
/// {@category Lists and data}
class CarbonListGroup extends StatelessWidget {
  /// A group of rows.
  const CarbonListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The group's name, as a section head over it.
  final Widget? header;

  /// A note under it (a [Text] takes the small reading hand).
  final Widget? footer;

  /// Overrides, over [CarbonThemeData.listGroupStyle]: its fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], the space round its rows
  /// ([RawStyle.padding]), its size, and its note's words
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final layered = RawStyleOf([style, theme.listGroupStyle], const {});
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) CarbonSectionHeader(header!),
        carbonSized(
          layered,
          CarbonWallFrame(
            // Carbon's contained list: no plane of its own, rules between
            // its rows.
            decoration: carbonStyledDecoration(
              theme,
              layered,
              const CarbonDecoration(),
              corners: const RawCorners.all(RawCorner.medium),
              size: const Size(320, 120),
            ),
            child: Padding(
              padding: carbonPadding(layered, context, EdgeInsets.zero),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, row) in children.indexed)
                    _Divided(
                      key: row.key == null ? null : ValueKey<Key>(row.key!),
                      parted: i > 0,
                      child: row,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: CarbonSpacing.spacing05,
              top: CarbonSpacing.spacing03,
            ),
            child: carbonText(
              footer!,
              style: theme.textTheme.helperText01
                  .merge(layered.textStyle)
                  .copyWith(color: layered.foregroundColor),
            ),
          ),
      ],
    );
  }
}

// A group's row under the hairline that parts it from the one before
// (none over the first): the line is laid over both rows, so a row's own
// plane (a swipe row's) never covers it.
class _Divided extends StatelessWidget {
  const _Divided({super.key, required this.parted, required this.child});

  final bool parted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final row = Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        if (parted)
          const PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: IgnorePointer(child: CarbonDivider()),
          ),
      ],
    );
    // Carbon's rows overlap by 1 px (`margin-block-start: -1px` on each
    // `.cds--contained-list-item` after the first), so the rule stands on
    // the last pixel of the row before and rows after the first are 47
    // apart.
    return parted ? _PullUp(child: row) : row;
  }
}

// Its child drawn 1 px up, onto the last pixel of what stands before it,
// and 1 px shorter in the layout.
class _PullUp extends SingleChildRenderObjectWidget {
  const _PullUp({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPullUp();
}

class _RenderPullUp extends RenderProxyBox {
  static const Offset _shift = Offset(0, -1);

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(
      Size(child.size.width, math.max(0, child.size.height - 1)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final s = child!.getDryLayout(constraints);
    return constraints.constrain(Size(s.width, math.max(0, s.height - 1)));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(0, super.computeMinIntrinsicHeight(width) - 1);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(0, super.computeMaxIntrinsicHeight(width) - 1);

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(child!, offset + _shift);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _shift,
        position: position,
        hitTest: (result, at) => child!.hitTest(result, position: at),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_shift.dx, _shift.dy, 0, 1);
}

/// A row: an optional [leading] glyph, its [title] and [subtitle], and a
/// [trailing] widget or [value] words at its end. With [onTap] the whole
/// row is a key, a chevron at its end (unless [trailing] stands there);
/// focus after a key lays the hover overlay and the focus rule along its foot. [selected]
/// lays the selected overlay under it.
///
/// ```dart
/// CarbonListTile(leading: const CarbonIcon(CarbonIcons.book), title: const Text('The Overstory'), subtitle: const Text('Richard Powers'), onTap: open)
/// ```
///
/// {@category Lists and data}
class CarbonListTile extends StatelessWidget {
  /// A row.
  const CarbonListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.value,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.showChevron,
    this.style,
  });

  /// What the row is.
  final Widget title;

  /// A line under it.
  final Widget? subtitle;

  /// A glyph (or a small picture) at its start.
  final Widget? leading;

  /// A widget at its end.
  final Widget? trailing;

  /// Words at its end, before the chevron ("Daily"), or under the title where
  /// they leave it no room for its longest word.
  final String? value;

  /// Below this many dp per unit of text scale, [value] stands under the
  /// title instead of at the row's end.
  static const double valueBesideWidth = 300;

  /// Called on a press; the row is a key when given.
  final VoidCallback? onTap;

  /// Whether it is the chosen row.
  final bool selected;

  /// Whether it takes presses.
  final bool enabled;

  /// Whether a chevron stands at its end; a row that opens a page shows
  /// one by default.
  final bool? showChevron;

  /// Overrides, over [CarbonThemeData.listTileStyle]: the row's fill
  /// ([RawStyle.backgroundColor]) and its overlay under a pointer, a press or a choice
  /// ([RawStyle.overlayColor]), the title's words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the leading glyph and the chevron
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), the space inside it, its
  /// size, its cursor and the layers under and over it. `side`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows` don't apply: a row
  /// has no line of its own (its group's wall draws it).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `overlay`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.listTileStyle], states);
    final off = states.contains(WidgetState.disabled);
    final words =
        layered.foregroundColor ?? (off ? c.textDisabled : c.textPrimary);
    final chevron = showChevron ?? (onTap != null && trailing == null);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final level = CarbonLayer.levelOf(context);
    // Carbon's interactive contained list item: `layer-hover` under a
    // pointer, `layer-active` pressed, `layer-selected` chosen and
    // `layer-selected-hover` chosen under a pointer or a press, so a chosen
    // row never reads as one not chosen.
    final pointed =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    final wash =
        layered.overlayColor?.resolve(states) ??
        (off
            ? null
            : selected && pointed
            ? c.layerSelectedHoverAt(level + 1)
            : states.contains(WidgetState.pressed)
            ? c.layerActiveAt(level + 1)
            : states.contains(WidgetState.hovered)
            ? c.layerHoverAt(level + 1)
            : selected
            ? c.layerSelectedAt(level + 1)
            : null);
    final surface = layered.backgroundColor;
    // After a key: Carbon's 2 px inset focus outline.
    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused) && !off,
      child: carbonLayers(
        layered,
        states,
        ColoredBox(
          color: wash == null
              ? (surface ?? const Color(0x00000000))
              : surface == null
              ? wash
              : Color.alphaBlend(wash, surface),
          child: ConstrainedBox(
            constraints: carbonConstraints(
              layered,
              // Carbon's contained list item, lg: 48 (64 with a second line).
              minHeight: subtitle == null ? 48 : 64,
            ),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  // Carbon's `.cds--contained-list-item__content`: 14 16.
                  const EdgeInsets.symmetric(
                    horizontal: CarbonSpacing.spacing05,
                    vertical: 14,
                  ),
              child: LayoutBuilder(
                builder: (context, box) {
                  // Under 300 dp a unit of text scale, the value goes under the title,
                  // so neither is cut.
                  final valueUnder =
                      box.maxWidth <
                      valueBesideWidth *
                          MediaQuery.textScalerOf(context).scale(16) /
                          16;
                  return Row(
                    children: [
                      if (leading != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color:
                                layered.iconColor ??
                                (off
                                    ? c.textDisabled
                                    : selected
                                    ? c.interactive
                                    : c.textSecondary),
                          ),
                          child: leading!,
                        ),
                        const SizedBox(width: CarbonSpacing.spacing04 + 2),
                      ],
                      Expanded(
                        child: RawBesideOrUnder(
                          spacing: CarbonSpacing.spacing04,
                          underSpacing: 2,
                          end: value == null || valueUnder
                              ? null
                              : Text(
                                  value!,
                                  style: theme.textTheme.helperText01,
                                ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DefaultTextStyle(
                                style: theme.textTheme.body01
                                    .merge(layered.textStyle)
                                    .copyWith(color: words),
                                child: title,
                              ),
                              if (subtitle != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: DefaultTextStyle(
                                    style: theme.textTheme.helperText01
                                        .copyWith(
                                          color: off ? c.textDisabled : null,
                                        ),
                                    child: subtitle!,
                                  ),
                                ),
                              if (value != null && valueUnder)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    value!,
                                    style: theme.textTheme.helperText01,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: CarbonSpacing.spacing04),
                        trailing!,
                      ],
                      if (chevron) ...[
                        const SizedBox(width: CarbonSpacing.spacing03),
                        // The chevron as it reads left to right, mirrored right to left.
                        Transform.flip(
                          flipX: rtl,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: carbonGlyph(
                              context,
                              RawGlyph.chevronEnd,
                              size: layered.iconSize ?? 18,
                              color:
                                  layered.iconColor ??
                                  (off ? c.textDisabled : c.textSecondary),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return MergeSemantics(
        child: Builder(
          builder: (context) =>
              _face(context, {if (!enabled) WidgetState.disabled}),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      mergeSemantics: true,
      mouseCursor: carbonCursor([style, CarbonTheme.of(context).listTileStyle]),
      builder: (context, states, _) => _face(context, states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('tappable', value: onTap != null, ifTrue: 'tappable'));
  }
}

/// A row with a switch at its end; the whole row is the switch. Focus
/// after a key: the hover overlay and the focus rule along its foot.
///
/// ```dart
/// CarbonSwitchListTile(title: const Text('Reminders'), value: on, onChanged: (v) => setState(() => on = v))
/// ```
///
/// {@category Forms}
class CarbonSwitchListTile extends StatelessWidget {
  /// A switch row.
  const CarbonSwitchListTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.style,
    this.switchStyle,
  });

  /// What it turns on.
  final Widget title;

  /// On or off.
  final bool value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// A line under the title.
  final Widget? subtitle;

  /// A glyph at its start.
  final Widget? leading;

  /// Overrides, over [CarbonThemeData.listTileStyle]: the row's fill
  /// ([RawStyle.backgroundColor]) and its overlay under a pointer or a press
  /// ([RawStyle.overlayColor]), the title's words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the leading glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the space inside it, its size, its cursor and the
  /// layers under and over it. The switch at its end takes [switchStyle].
  /// `side`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`
  /// don't apply: a row has no line of its own.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// Overrides for the switch at its end, over
  /// [CarbonThemeData.switchStyle], as [CarbonSwitchIndicator.style] reads them.
  final CarbonStyle? switchStyle;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      role: RawButtonRole.toggleSwitch,
      checked: value,
      mergeSemantics: true,
      mouseCursor: carbonCursor([style, CarbonTheme.of(context).listTileStyle]),
      builder: (context, states, _) {
        final theme = CarbonTheme.of(context);
        final c = theme.colors;
        final layered = RawStyleOf([style, theme.listTileStyle], states);
        final off = states.contains(WidgetState.disabled);
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.backgroundActive
                : states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused)
                ? c.backgroundHover
                : null);
        final surface = layered.backgroundColor;
        // After a key: the hover wash and the focus rule along the row's foot.
        return CarbonFocusBorder(
          shown: states.contains(WidgetState.focused) && !off,
          child: carbonLayers(
            layered,
            states,
            ColoredBox(
              color: wash == null
                  ? (surface ?? const Color(0x00000000))
                  : surface == null
                  ? wash
                  : Color.alphaBlend(wash, surface),
              child: ConstrainedBox(
                constraints: carbonConstraints(
                  layered,
                  minHeight: theme.density.height(
                    subtitle == null ? 52 : 64,
                    least: subtitle == null ? 44 : 56,
                  ),
                ),
                child: Padding(
                  padding: carbonPadding(
                    layered,
                    context,
                    const EdgeInsetsDirectional.only(
                      start: CarbonSpacing.spacing05,
                      end: CarbonSpacing.spacing04,
                      top: 6,
                      bottom: 6,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color:
                                layered.iconColor ??
                                (off ? c.textDisabled : c.textSecondary),
                          ),
                          child: leading!,
                        ),
                        const SizedBox(width: CarbonSpacing.spacing04 + 2),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DefaultTextStyle(
                              style: theme.textTheme.body01
                                  .merge(layered.textStyle)
                                  .copyWith(
                                    color:
                                        layered.foregroundColor ??
                                        (off ? c.textDisabled : c.textPrimary),
                                  ),
                              child: title,
                            ),
                            if (subtitle != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: DefaultTextStyle(
                                  style: theme.textTheme.helperText01,
                                  child: subtitle!,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: CarbonSpacing.spacing04),
                      // The row is the target: the face shows its state, the row
                      // its focus.
                      ExcludeSemantics(
                        child: CarbonSwitchIndicator(
                          states: states,
                          value: value,
                          showsFocus: false,
                          style: switchStyle,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'),
    );
  }
}

/// Carbon's tile (`Tile`, `ClickableTile`): its [child] in
/// `body-compact-01` on `layer`, 16 in, no frame and no shadow, at least
/// 64 high. [featured] lays a 2 px `interactive` rule along its top. With
/// [onTap] it is Carbon's clickable tile: `layer-hover` under a pointer,
/// Carbon's 2 px inset `focus` border on the keyboard.
///
/// ```dart
/// CarbonCard(child: Text('Started Nov 12, 2026', style: CarbonTheme.of(context).textTheme.helperText01))
/// ```
///
/// {@category Lists and data}
class CarbonCard extends StatelessWidget {
  /// A card.
  const CarbonCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.featured = false,
    this.semanticLabel,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// The space inside its line; [RawStyle.padding], else 16 on each side,
  /// when null.
  final EdgeInsetsGeometry? padding;

  /// Called on a press; it is a key when given.
  final VoidCallback? onTap;

  /// Whether it is the one to look at first.
  final bool featured;

  /// Its name for a screen reader, when it is a key.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.cardStyle]: its plane
  /// ([RawStyle.backgroundColor]) and its overlay under a pointer or a press
  /// ([RawStyle.overlayColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape], [RawStyle.borderRadius],
  /// or [RawStyle.corners], each corner's step: the two top corners rounder
  /// than the foot, say), [RawStyle.shadows], the text and glyphs in it,
  /// the space inside its line, its size, its cursor, the spring its overlay
  /// runs on and the layers under and over it.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.cardStyle], states);
    // Carbon's clickable tile: `layer-hover` under a pointer or a press.
    final wash =
        layered.overlayColor?.resolve(states) ??
        (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)
            ? c.layerHoverAt(CarbonLayer.levelOf(context) + 1)
            : null);
    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: carbonSized(
        layered,
        carbonLayers(
          layered,
          states,
          CarbonFrame(
            spring: carbonSpring(layered),
            decoration: carbonStyledDecoration(
              theme,
              layered,
              carbonSurface(
                context,
                overlayColor: wash,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.medium),
                  const Size(320, 160),
                ),
              ).copyWith(
                rules: featured
                    ? [
                        CarbonLine(
                          side: CarbonSide.top,
                          color: c.interactive,
                          width: 2,
                        ),
                      ]
                    : null,
              ),
              corners: const RawCorners.all(RawCorner.medium),
              size: const Size(320, 160),
            ),
            child: Padding(
              padding:
                  padding ??
                  carbonPadding(
                    layered,
                    context,
                    const EdgeInsets.all(CarbonSpacing.spacing05),
                  ),
              child: CarbonLayer.above(
                context,
                // Carbon's tile reads `body-compact-01` in `text-primary`.
                child: carbonContent(
                  layered,
                  text: theme.textTheme.bodyCompact01.copyWith(
                    color: c.textPrimary,
                  ),
                  child: carbonAligned(layered, child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return Builder(builder: (context) => _face(context, const {}));
    }
    return RawButton(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      mouseCursor: carbonCursor([style, CarbonTheme.of(context).cardStyle]),
      builder: (context, states, _) => _face(context, states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('featured', value: featured, ifTrue: 'featured'))
      ..add(FlagProperty('tappable', value: onTap != null, ifTrue: 'tappable'));
  }
}

/// A number with its name over it, in a card: a figure for an overview.
///
/// The [label] in `helper-text-01` over the [value] in a large tabular
/// figure; with a [change] and its [trend], a row under it: Carbon's
/// `arrow--up` or `arrow--down` in `support-success` for good news or
/// `support-error` for bad (whichever way a rise counts:
/// [increaseIsPositive]; `subtract` in `icon-secondary` when it held),
/// the signed change, and the [comparison] in `text-secondary`. A
/// [history] draws a [CarbonSparkline] under them, a [note] a line under
/// all. With [onPressed] the card is a clickable tile.
///
/// A screen reader hears one node: the label, then the figure, the change
/// in words, the comparison, [historySummary] and the note's words
/// ("Revenue: \$12,400, up 12%, vs last month"). The words come from
/// [label], [value] and [note] when they are [Text]s; give [semanticLabel]
/// and [semanticValue] when the first two are not (without them such a
/// card reads its texts merged, as before 5.2.0, and draws no change).
///
/// A figure too long for the card shrinks to fit (its baseline with it):
/// cards in a [Row] with `crossAxisAlignment: CrossAxisAlignment.baseline`
/// line up on their figures. Units smaller than the figure go in a
/// [Text.rich] of [value].
///
/// ```dart
/// const CarbonStat(value: Text(r'$12,400'), label: Text('Revenue'), change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
///
/// {@category Lists and data}
class CarbonStat extends StatelessWidget {
  /// A figure.
  const CarbonStat({
    super.key,
    required this.value,
    required this.label,
    this.note,
    this.style,
    this.semanticLabel,
    this.semanticValue,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.history,
    this.historySummary,
    this.onPressed,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// The figure (a [Text] takes the figure hand, large).
  final Widget value;

  /// What it counts.
  final Widget label;

  /// A line under it ("4 more than last year").
  final Widget? note;

  /// Overrides, over [CarbonThemeData.statStyle] (then
  /// [CarbonThemeData.cardStyle]): its card's plane, frame, outline,
  /// shadows, space and size, as [CarbonCard.style] reads them, and the
  /// figure's words ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// What a screen reader calls it; null: [label]'s words when it is a
  /// [Text].
  final String? semanticLabel;

  /// The figure as a screen reader says it ("\$12,400"); null: [value]'s
  /// words when it is a [Text].
  final String? semanticValue;

  /// How much it moved, without a sign ("12%"); null shows no change.
  final String? change;

  /// Which way it moved; given with [change].
  final RawStatTrend? trend;

  /// Whether a rise is good news; false for a figure where less is better
  /// (refunds, minutes late).
  final bool increaseIsPositive;

  /// What it is measured against ("vs last month").
  final String? comparison;

  /// Recent values for a sparkline, oldest first, the last one now; null
  /// draws none.
  final List<double>? history;

  /// The sparkline in one phrase ("rising for 6 weeks"), heard in its
  /// place.
  final String? historySummary;

  /// Opens what it counts; null: it is not a button.
  final VoidCallback? onPressed;

  static String? _words(Widget widget) => switch (widget) {
    Text(:final String data) => data,
    Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
    _ => null,
  };

  // Whether anything beyond the figure's first three slots is asked for.
  bool get _hasParts =>
      change != null ||
      comparison != null ||
      history != null ||
      onPressed != null;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final own = style?.merge(theme.statStyle) ?? theme.statStyle;
    final layered = RawStyleOf([own], const {});
    final c = theme.colors;
    final type = theme.textTheme;
    final figureStyle = type.bodyCompact01.tabular
        .copyWith(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w400)
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor);
    Widget column({required Widget figure, RawStatDetails? d}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        carbonText(
          label,
          style: type.helperText01.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: CarbonSpacing.spacing03),
        figure,
        if (d != null && (d.signedChange != null || d.comparison != null)) ...[
          const SizedBox(height: CarbonSpacing.spacing02),
          Wrap(
            spacing: CarbonSpacing.spacing03,
            runSpacing: CarbonSpacing.spacing01,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (d.signedChange case final moved?)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: CarbonSpacing.spacing02,
                  children: [
                    Icon(
                      switch (d.trend!) {
                        RawStatTrend.up => CarbonIcons.arrowUp,
                        RawStatTrend.down => CarbonIcons.arrowDown,
                        RawStatTrend.flat => CarbonIcons.subtract,
                      },
                      size: MediaQuery.textScalerOf(context).scale(16),
                      color: switch (d.sentiment) {
                        RawStatSentiment.positive => c.supportSuccess,
                        RawStatSentiment.negative => c.supportError,
                        RawStatSentiment.neutral => c.iconSecondary,
                      },
                    ),
                    Flexible(
                      child: Text(moved, style: type.bodyCompact01.tabular),
                    ),
                  ],
                ),
              if (d.comparison case final words?)
                Text(
                  words,
                  style: type.helperText01.copyWith(color: c.textSecondary),
                ),
            ],
          ),
        ],
        if (d != null && d.history.isNotEmpty) ...[
          const SizedBox(height: CarbonSpacing.spacing03),
          // The row's width: a sparkline with no width of its own fills it.
          SizedBox(
            width: double.infinity,
            child: CarbonSparkline(
              values: d.history,
              semanticLabel: historySummary ?? '',
              height: 32,
            ),
          ),
        ],
        if (note != null) ...[
          const SizedBox(height: CarbonSpacing.spacing02),
          carbonText(note!, style: type.helperText01),
        ],
      ],
    );
    final heard = (
      semanticLabel ?? _words(label),
      semanticValue ?? _words(value),
    );
    assert(
      !_hasParts || (heard.$1 != null && heard.$2 != null),
      'A CarbonStat whose label or value is not a Text needs semanticLabel '
      'and semanticValue for its parts to be said',
    );
    if (heard.$1 == null || heard.$2 == null) {
      // As before 5.2.0: the card reads its texts merged.
      return MergeSemantics(
        child: CarbonCard(
          style: own,
          child: column(
            figure: RawCapCenter(
              capHeightFactor: type.textCapHeightFactor,
              child: carbonText(value, style: figureStyle),
            ),
          ),
        ),
      );
    }
    final card = CarbonCard(
      style: own,
      onTap: onPressed,
      child: RawStat(
        label: heard.$1!,
        value: heard.$2!,
        change: change,
        trend: trend,
        increaseIsPositive: increaseIsPositive,
        comparison: comparison,
        history: history,
        historySummary: historySummary,
        footnote: note == null ? null : _words(note!),
        builder: (context, d) => column(
          d: d,
          // Not cap-centred: RawCapCenter reports its child's baseline without
          // its shift, so a row lined up on the figures would sit off.
          figure: RawStatValue(
            fit: true,
            child: carbonText(
              value,
              style: figureStyle,
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ),
      ),
    );
    // A tile round the stat says the stat's sentence as its own.
    return onPressed == null ? card : MergeSemantics(child: card);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<RawStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'a fall is good news',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('comparison', comparison, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        FlagProperty(
          'pressable',
          value: onPressed != null,
          ifTrue: 'pressable',
        ),
      );
  }
}
