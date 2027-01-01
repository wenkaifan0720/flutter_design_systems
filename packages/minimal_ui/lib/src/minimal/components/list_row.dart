import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/row_trailing.dart';
import '../knobs.dart';
import '../helpers/trailing_glyph.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'card.dart';
import 'pressable.dart';

/// A row in a list: an icon and a title, and at the end a value, a control or
/// an arrow. Put rows in a [MinimalListSection], which draws the lines between
/// them.
///
/// At large text sizes, what stands at the end moves below the title.
///
/// ```dart
/// MinimalListTile(icon: Icon(LucideIcons.circleDashed), title: Text('Drink water'), meta: Text('10d'), onTap: open)
/// ```
class MinimalListTile extends StatelessWidget {
  /// A row titled [title].
  const MinimalListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.below,
    this.icon,
    this.iconColor,
    this.leading,
    this.leadingWidth,
    this.trailing,
    this.meta,
    this.metaWidth,
    this.metaLabel,
    this.onTap,
    this.chevron = false,
    this.destructive = false,
    this.selected,
    this.muted = false,
    this.dense = false,
    this.enabled = true,
    this.padding,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
         icon == null || leading == null,
         'a row leads with a glyph or a leading widget, not both',
       );

  /// The title.
  final Widget title;

  /// A second line.
  final Widget? subtitle;

  /// Widgets below the title and [subtitle], such as an id and tags.
  final Widget? below;

  /// An icon at the start. Not together with [leading].
  final Widget? icon;

  /// The icon's colour; null uses the style's `iconColor`, or grey.
  final Color? iconColor;

  /// Something at the start in place of [icon], such as a [MinimalIconTile] or
  /// a [MinimalAvatar].
  final Widget? leading;

  /// The least width of [icon] or [leading]. Give all rows of a list the same
  /// when they start with different things, so that their titles line up.
  final double? leadingWidth;

  /// Something before [meta], such as a tag, a switch or a menu button.
  final Widget? trailing;

  /// A value at the end in grey Geist Mono, such as `12d` or `09:30`.
  final Widget? meta;

  /// The width of [meta], so that what stands before it lines up from row to
  /// row; null uses its own.
  final double? metaWidth;

  /// What a screen reader reads for [meta], such as `12-day streak` for `12d`.
  final String? metaLabel;

  /// Called when pressed; null for a row that can't be pressed.
  final VoidCallback? onTap;

  /// Whether it has an arrow at the end, for a row that opens a page.
  final bool chevron;

  /// Whether it does something destructive: the title and the icon are red.
  final bool destructive;

  /// Whether it is the selected row; null when rows can't be selected.
  final bool? selected;

  /// Whether the title is grey, for something that is done or archived.
  final bool muted;

  /// Whether it is lower than usual, for a long list. A row that can be pressed
  /// is never lower than a tap target.
  final bool dense;

  /// Whether it can be used.
  final bool enabled;

  /// The side padding; null uses the style's, or that of the list or the card
  /// it is in.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [MinimalComponentThemes.listTile]. `foregroundColor` and
  /// `textStyle` are the title's.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final sub = subtitle;
    final below = this.below;
    final glyph = icon;
    final lead = leading;
    final meta = this.meta;
    final metaWidth = this.metaWidth;
    final chosen = selected ?? false;
    final so = RawStyleOf([
      style,
      t.components.listTile,
    ], minimalStates(enabled: enabled, selected: chosen));
    final room = so.paddingIn(context);
    final caption = t.caption;
    final side =
        (padding ??
                room ??
                _MinimalRowScope.maybeOf(context) ??
                MinimalCard.rowInsetOf(context) ??
                MinimalInsets.gutter)
            .resolve(Directionality.of(context));
    // The line's first child stands at the START edge: in a right-to-left
    // row that is the right-hand padding.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final start = rtl ? side.right : side.left;
    final end = rtl ? side.left : side.right;
    final titleColor = destructive
        ? t.destructiveText
        : muted
        ? t.mutedForeground
        : so.foregroundColor ?? t.foreground;
    final titleStyle = so.text(t.body.medium, titleColor);
    final glyphSize = so.iconSize ?? MinimalIconSize.i18;
    // At large text what follows the title (its trailing part and meta)
    // drops under it.
    final part = trailing;
    // A menu key in the slot stands ghost (MinimalRowTrailing).
    final trail = part == null ? null : MinimalRowTrailing(child: part);
    final stacked =
        (trail != null || meta != null) &&
        MediaQuery.textScalerOf(context).scale(10) / 10 >=
            MinimalChromeMetrics.rowStackScale;
    final twoLines = sub != null || below != null || stacked;

    // The leading mark centred in a slot of one width, so the title's
    // keyline does not move with the mark's size.
    Widget slot(Widget mark) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: leadingWidth ?? glyphSize),
      child: Center(widthFactor: 1, heightFactor: 1, child: mark),
    );

    // A cell of its own on the row's middle, by its capitals.
    final Widget? metaText = meta == null
        ? null
        : minimalCapLabel(
            minimalText(
              meta,
              style: t.mono.c(t.mutedForeground),
              semanticsLabel: metaLabel,
            ),
          );

    // The title and what stands under it.
    final breath = room == null
        ? EdgeInsets.symmetric(
            vertical: twoLines ? MinimalSpacing.s8 : MinimalSpacing.s4,
          )
        : EdgeInsets.only(top: room.top, bottom: room.bottom);
    final Widget words = Padding(
      padding: breath,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A one-line row's title stands on the row's middle by
          // its capitals; over a subtitle it keeps its line.
          if (sub == null && below == null)
            minimalCapLabel(
              minimalText(
                title,
                style: titleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          else
            minimalText(
              title,
              style: titleStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          if (sub != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s2),
            minimalText(
              sub,
              style: caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (below != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            DefaultTextStyle.merge(
              style: caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: below,
            ),
          ],
          if (stacked) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            Wrap(
              spacing: _gap,
              runSpacing: MinimalSpacing.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [?trail, ?metaText],
            ),
          ],
        ],
      ),
    );

    // The trailing part on the line, held to two thirds of it (a long tag
    // ellipsizes, the title keeps a third); last in the row, a control stands
    // on the end keyline.
    final Widget? endPart = trail == null || stacked
        ? null
        : metaText == null
        ? MinimalTapAlignment(
            alignment: AlignmentDirectional.centerEnd,
            child: trail,
          )
        : trail;

    // The content line spans the row's whole box — its height and its side
    // padding — so a leading or trailing control's target stands inside it
    // rather than being cut off at a padded inner edge. The side
    // padding is therefore laid out as the line's own first and last gaps,
    // and the vertical breath belongs to the words alone.
    // The selection wash fades in and out (Minimal's short fade).
    final fill =
        so.backgroundColor ??
        (chosen ? t.selection : t.selection.withValues(alpha: 0));
    // A face the style shapes, rules or lifts; else the square wash.
    final OutlinedBorder? face =
        so.shape != null ||
            so.borderRadius != null ||
            so.corners != null ||
            so.side != null ||
            so.sideColor != null ||
            so.shadows != null ||
            so.depth != null
        ? so.outline(t, RawCorner.none)
        : null;
    final row = MinimalAnimatedBox(
      decoration: face == null
          ? BoxDecoration(color: fill)
          : minimalFrame(
              face,
              fill: fill,
              side: so.borderSide(null, t.borderWidth),
              shadows: so.lift(t, null),
            ),
      builder: (context, _) => Container(
        constraints: so.boxConstraints(
          BoxConstraints(
            // A row that presses stands at least the tap floor: a finger's
            // 40 whatever the density; the dense 36 holds for a pointer.
            minHeight: math.max(
              dense ? t.rowHeightCompact : t.rowHeight,
              onTap == null
                  ? 0
                  : math.max(
                      minimalTapTargetHeight(context),
                      so.tapTargetSize?.height ?? 0,
                    ),
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(width: start),
            if (glyph != null) ...[
              slot(
                minimalGlyph(
                  glyph,
                  size: glyphSize,
                  color: destructive
                      ? t.destructiveText
                      : iconColor ?? so.iconColor,
                ),
              ),
              const SizedBox.square(dimension: _gap),
            ] else if (lead != null) ...[
              slot(MinimalRowLeading(title: title, child: lead)),
              const SizedBox.square(dimension: _gap),
            ],
            Expanded(
              // A figure with no room beside the title (an e-mail address)
              // stands under it, whole, the row then one of two lines.
              child: RawBesideOrUnder(
                spacing: _gap,
                underPadding: EdgeInsets.only(
                  top: room == null ? MinimalSpacing.s8 - breath.top : 0,
                  bottom: room == null ? MinimalSpacing.s8 : breath.bottom,
                ),
                end: stacked || metaWidth != null ? null : metaText,
                child: endPart == null
                    ? words
                    : MinimalRowLine(title: words, end: endPart, gap: _gap),
              ),
            ),
            if (metaText != null && !stacked && metaWidth != null) ...[
              const SizedBox.square(dimension: _gap),
              SizedBox(
                width: metaWidth,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FittedBox(fit: BoxFit.scaleDown, child: metaText),
                ),
              ),
            ],
            if (chevron) ...[
              const SizedBox.square(dimension: MinimalSpacing.s4),
              MinimalTrailingChevron(color: t.textTertiary),
            ],
            SizedBox(width: end),
          ],
        ),
      ),
    );

    if (onTap == null && enabled) {
      return selected == null
          ? row
          : Semantics(
              container: !MinimalDraggableFace.isIn(context),
              selected: selected,
              child: row,
            );
    }
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onTap,
      enabled: enabled,
      // The row stands the tap floor itself, so it takes no tap target: one
      // would merge a control in its slots (a row's menu key) into the row's
      // node, and a screen reader could not reach the control alone.
      tapTarget: false,
      // Full-bleed: the wash runs square to the edges (a card clips it to
      // its own corners), and the keyboard's ring stands inside the edge,
      // where neither the neighbouring rows nor a card can cover it.
      radius: face == null ? 0 : null,
      shape: face,
      style: so.press,
      focusInside: true,
      selected: selected,
      child: row,
    );
  }

  /// The gap between the icon, the texts and what stands at the end.
  static const double _gap = MinimalChromeMetrics.rowIconGap;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ColorProperty('iconColor', iconColor, defaultValue: null))
      ..add(DoubleProperty('leadingWidth', leadingWidth, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('meta', meta, defaultValue: null))
      ..add(DoubleProperty('metaWidth', metaWidth, defaultValue: null))
      ..add(StringProperty('metaLabel', metaLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(FlagProperty('chevron', value: chevron, ifTrue: 'chevron'))
      ..add(
        FlagProperty('destructive', value: destructive, ifTrue: 'destructive'),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(FlagProperty('muted', value: muted, ifTrue: 'muted'))
      ..add(FlagProperty('dense', value: dense, ifTrue: 'dense'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A list of [MinimalListTile]s with lines between them, from edge to edge of
/// the page, or in a card with [inset].
///
/// It is for list rows only. Form rows, such as [MinimalFormRow],
/// [MinimalSelect] and [MinimalChoiceRow], draw their own line; put them in a
/// [MinimalFormSection] or a [MinimalSelectionGroup].
///
/// ```dart
/// MinimalListSection(children: [for (final h in habits) MinimalListTile(title: Text(h.name), meta: Text('${h.streak}d'))])
/// ```
class MinimalListSection extends StatelessWidget {
  /// A list with the rows [children].
  const MinimalListSection({
    super.key,
    required this.children,
    this.dividers,
    this.gutter = true,
    this.inset = false,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The style of its card, over [MinimalComponentThemes.listSection] and
  /// [MinimalComponentThemes.card]. Only used with [inset].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows`.
  final MinimalStyle? style;

  /// What stands between the rows, lines or a gap; [MinimalThemeData.dividers]
  /// when null.
  final MinimalDividers? dividers;

  /// Whether the rows get the side padding of the page or the card. Set it to
  /// false on a page that has its own.
  final bool gutter;

  /// Whether it stands in a card.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    if (inset) {
      return MinimalCard(
        padding: EdgeInsets.zero,
        style: minimalLayered([
          style,
          context.minimalTheme.components.listSection,
        ]),
        child: _rows(context, inCard: true),
      );
    }
    // In a card the card is the keyline region; full bleed, the group is.
    if (MinimalCard.contains(context)) return _rows(context, inCard: true);
    return _rows(context, inCard: false);
  }

  Widget _rows(BuildContext context, {required bool inCard}) {
    final t = context.minimalTheme;
    final divide = dividers ?? t.dividers;
    return _MinimalRowScope(
      padding: !gutter
          ? EdgeInsets.zero
          : inCard
          ? MinimalCard.rowInsetOf(context) ??
                const EdgeInsets.symmetric(horizontal: MinimalCard.inset)
          : MinimalInsets.gutter,
      child: divide.ruled
          ? _RuledColumn(
              rule: t.rule,
              indent: divide.indent.resolve(Directionality.of(context)),
              // Full bleed, the rules run edge to edge only where the group
              // spans the window (a phone's page); in a narrower column (a
              // laptop's measure) they stop on the rows' keylines, with
              // everything else in the column.
              inset: !inCard && gutter ? MinimalChromeMetrics.gutter : 0,
              window: MediaQuery.sizeOf(context).width,
              children: children,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: divide.gap,
              children: children,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalDividers>(
          'dividers',
          dividers,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('gutter', value: gutter, ifFalse: 'gutter: false'))
      ..add(FlagProperty('inset', value: inset, ifTrue: 'inset'));
  }
}

/// A column with a line below every child that has a height, except the last.
class _RuledColumn extends Flex {
  const _RuledColumn({
    required this.rule,
    required this.indent,
    required this.inset,
    required this.window,
    required super.children,
  }) : super(
         direction: Axis.vertical,
         mainAxisSize: MainAxisSize.min,
         crossAxisAlignment: CrossAxisAlignment.stretch,
       );

  final BorderSide rule;

  /// How far the lines start from the sides.
  final EdgeInsets indent;
  final double inset;
  final double window;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderRuledColumn(
    rule: rule,
    indent: indent,
    inset: inset,
    window: window,
    direction: direction,
    mainAxisAlignment: mainAxisAlignment,
    mainAxisSize: mainAxisSize,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
    verticalDirection: verticalDirection,
  );

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderRuledColumn)
      ..rule = rule
      ..indent = indent
      ..inset = inset
      ..window = window;
  }
}

class _RenderRuledColumn extends RenderFlex {
  _RenderRuledColumn({
    required this._rule,
    required this._indent,
    required this._inset,
    required this._window,
    super.direction,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
  });

  BorderSide _rule;
  set rule(BorderSide value) {
    if (value == _rule) return;
    _rule = value;
    markNeedsPaint();
  }

  EdgeInsets _indent;
  set indent(EdgeInsets value) {
    if (value == _indent) return;
    _indent = value;
    markNeedsPaint();
  }

  double _inset;
  set inset(double value) {
    if (value == _inset) return;
    _inset = value;
    markNeedsPaint();
  }

  double _window;
  set window(double value) {
    if (value == _window) return;
    _window = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final width = _rule.width;
    if (_rule.style == BorderStyle.none || width <= 0) return;
    RenderBox? bare;
    for (var c = lastChild; c != null; c = childBefore(c)) {
      if (c.size.height > width) {
        bare = c;
        break;
      }
    }
    final paint = Paint()..color = _rule.color;
    final side = size.width < _window - 0.5 ? _inset : 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      if (c.size.height <= width || identical(c, bare)) continue;
      final at = offset + (c.parentData! as FlexParentData).offset;
      context.canvas.drawRect(
        Rect.fromLTWH(
          at.dx + side + _indent.left,
          at.dy + c.size.height - width,
          c.size.width - 2 * side - _indent.horizontal,
          width,
        ),
        paint,
      );
    }
  }
}

/// The side padding that a [MinimalListSection] gives its rows.
class _MinimalRowScope extends InheritedWidget {
  const _MinimalRowScope({required this.padding, required super.child});

  final EdgeInsets padding;

  static EdgeInsets? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinimalRowScope>()?.padding;

  @override
  bool updateShouldNotify(_MinimalRowScope oldWidget) =>
      padding != oldWidget.padding;
}
