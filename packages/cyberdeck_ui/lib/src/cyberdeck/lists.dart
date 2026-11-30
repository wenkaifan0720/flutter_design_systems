/// Cyberdeck's containers and rows: [CyberdeckCard], a cut panel (a hero
/// one carries hazard stripes); [CyberdeckSectionHeader], a label tab on a
/// 2 px rule; [CyberdeckListTile], a row over a 1 px rule; [CyberdeckTag], a
/// small cut outline with a status mark.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'frame.dart';
import 'label.dart';
import 'theme.dart';

/// The hazard stripes' inks on [colors]: the fill ink's stripes, over whichever
/// of ink or raised paper maximizes stripe contrast by day, and over nothing
/// by night.
({Color stripe, Color under}) _hazard(CyberdeckColors colors, Color? ink) {
  final night = colors.brightness == Brightness.dark;
  final stripe = ink ?? colors.fill;
  return (
    stripe: stripe,
    under: night || ink != null
        ? colors.ground.withValues(alpha: 0)
        : (cyberdeckContrast(stripe, colors.ink) >=
                  cyberdeckContrast(stripe, colors.raised)
              ? colors.ink
              : colors.raised),
  );
}

/// A band of hazard stripes: 7 px bands at -45 degrees, 7 px apart. Kept
/// for a screen's hero and a dialog that destroys.
///
/// ```dart
/// const SizedBox(height: 9, child: CyberdeckHazard())
/// ```
class CyberdeckHazard extends StatelessWidget {
  /// Stripes in the fill ink, or in [color].
  const CyberdeckHazard({super.key, this.color});

  /// The stripes' ink: the fill ink when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    if (!theme.effects.hazardStripes) return const SizedBox.shrink();
    final inks = _hazard(theme.colors, color);
    return ExcludeSemantics(
      child: ColoredBox(
        color: inks.under,
        child: CustomPaint(
          painter: CyberdeckHazardPainter(inks.stripe),
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// A card: a flat panel with its corners cut 16, on a 1 px rule. With
/// [hero], the screen's lead panel: its line in the fill ink, half as heavy
/// again, a strip of hazard stripes at its top end. With [onTap] the whole
/// card is one button, and the keyboard's focus fills its corners with
/// pips. Reads [CyberdeckThemeData.cardStyle] (`fill`, `edge`, `shape`
/// corner by corner, `padding`).
///
/// ```dart
/// CyberdeckCard(hero: true, child: Text('Reading now'))
/// ```
class CyberdeckCard extends StatelessWidget {
  /// A card holding [child].
  const CyberdeckCard({
    super.key,
    required this.child,
    this.hero = false,
    this.onTap,
    this.semanticLabel,
    this.style,
    this.statesController,
  });

  /// What the card holds.
  final Widget child;

  /// Whether it is the screen's lead panel.
  final bool hero;

  /// Called when the card is pressed; null for a card that is not a button.
  final VoidCallback? onTap;

  /// What a screen reader calls the card, when it is a button.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final layered = RawStyleOf([style, theme.cardStyle], states);
    final dir = Directionality.of(context);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
    );
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final base = layered.fill ?? c.surface;
    final fill = pressed
        ? cyberdeckOver(base, c.ink, 0.12)
        : hovered
        ? cyberdeckOver(base, c.ink, 0.05)
        : base;
    final edge =
        layered.edge ?? (hero ? c.fillEdge : c.edge.withValues(alpha: 0.7));
    final clampInk = hero ? c.fillEdge : cyberdeckRailColor(c);
    final cut = border.borderRadius.resolve(dir).topRight.x;
    final showHazard = hero && fx.hazardStripes;
    final pad =
        layered.padding(dir) ??
        EdgeInsets.fromLTRB(
          CyberdeckSpacing.regular,
          showHazard ? CyberdeckSpacing.regular + 8 : CyberdeckSpacing.regular,
          CyberdeckSpacing.regular,
          CyberdeckSpacing.regular,
        );
    final body = CyberdeckFace(
      border: border,
      fill: fill,
      edge: edge,
      width: hero ? theme.stroke * 1.5 : theme.stroke,
      foreground: c.ink,
      duration: CyberdeckMotion.of(context, CyberdeckMotion.state),
      builder: (context, _) => CustomPaint(
        foregroundPainter: fx.frameBrackets
            ? CyberdeckCornerClampsPainter(
                border: border,
                color: clampInk,
                direction: dir,
                strokeWidth: hero ? 3.0 : 2.5,
                wing: hero ? 14 : 10,
                inset: 1,
                centerTicks: !hero,
                centerTickWidth: 28,
                centerTickColor: clampInk,
              )
            : null,
        painter: hero && fx.frameBrackets
            ? _HeroInnerWallPainter(
                border: border,
                wallColor: c.rule,
                accentColor: c.fillEdge,
                direction: dir,
              )
            : null,
        child: Stack(
          children: [
            Padding(padding: pad, child: child),
            if (showHazard)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: cut + 14),
                  child: const Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: FractionallySizedBox(
                      widthFactor: 0.44,
                      child: SizedBox(height: 10, child: CyberdeckHazard()),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final pips = CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      border: border,
      spec: CyberdeckPipSpec.cut(defaultCut),
      child: body,
    );
    if (!hero) return pips;
    return CyberdeckBusNode(
      tapY: 26,
      traceColor: c.fillEdge,
      strokeWidth: 2,
      nodeRadius: 3.8,
      child: pips,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tap = onTap;
    if (tap == null && statesController == null) {
      return _face(context, const {});
    }
    return RawButton(
      onPressed: tap,
      semanticLabel: semanticLabel,
      statesController: statesController,
      builder: (context, states, _) => _face(context, states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('hero', value: hero, ifTrue: 'hero'));
  }
}

/// A section's head: a commanding chamfered label bar of the fill ink (with an
/// optional inverted [index] code like `01`) standing on a heavy 3 px ruled
/// track with telemetry tail blocks, plugging into [CyberdeckScreen]'s
/// start-edge bus line. [trailing] (a text button) stands at the rule's end.
/// Reads [CyberdeckThemeData.sectionHeaderStyle] (`fill` for the bar and the
/// rule, `foreground` for its words).
///
/// ```dart
/// CyberdeckSectionHeader(index: '01', title: 'Appearance')
/// ```
class CyberdeckSectionHeader extends StatelessWidget {
  /// A head reading [title], optionally prefixed by [index].
  const CyberdeckSectionHeader({
    super.key,
    required this.title,
    this.index,
    this.trailing,
    this.style,
  });

  /// The section's name.
  final String title;

  /// Optional short index or code (`01`, `02`, `SEC-A`) in a contrasting block.
  final String? index;

  /// An action at the rule's end.
  final Widget? trailing;

  /// Overrides, over [CyberdeckThemeData.sectionHeaderStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final night = c.brightness == Brightness.dark;
    final tab = layered.fill ?? c.fill;
    final rule = layered.fill ?? (night ? c.fill : c.fillEdge);
    final words = layered.foreground ?? c.onFill;
    final textStyle = cyberdeckLabelStyle(
      context,
      theme.textTheme.label.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: words,
      ),
    );
    final dir = Directionality.of(context);
    final darkTab = !night && cyberdeckContrast(c.ink, tab) < 3.0;
    final idxBg = night ? c.surface : (darkTab ? c.raised : c.ink);
    final idxFg = night ? tab : (darkTab ? c.lineInk : c.ground);
    final showIndex = index != null && fx.sectionIndices;
    const ruleWidth = 3.0;
    const tickBand = 4.0;
    final borderWidth = theme.stroke * 1.5;
    // Align the bar's bottom border with the top of CyberdeckRuleTrackPainter's
    // 3 px rule (drawn at y = size.height - ruleWidth - tickBand) so the
    // square foot welds seamlessly into the rule with zero seam or overhang.
    final barBottomInset =
        tickBand + (ruleWidth - borderWidth).clamp(0.0, ruleWidth);
    // Symmetric top-cut, bottom-square label bar standing flush on its rule.
    final barShape = RawCornerBorder(
      style: RawCornerStyle.bevel,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
      side: BorderSide(color: night ? rule : c.fillEdge, width: borderWidth),
    );
    final Widget header = Padding(
      padding: const EdgeInsets.only(
        top: CyberdeckSpacing.large,
        bottom: CyberdeckSpacing.medium,
      ),
      child: CyberdeckBusNode(
        tapY: 20,
        traceColor: rule,
        strokeWidth: 2.5,
        nodeRadius: 4.2,
        child: CustomPaint(
          foregroundPainter: CyberdeckRuleTrackPainter(
            color: rule,
            subColor: c.edge.withValues(alpha: 0.65),
            direction: dir,
            ruleWidth: ruleWidth,
            showTicks: fx.rulerTicks,
            endDiamond: fx.rulerTicks,
            tailBlockColor: cyberdeckRailColor(c),
            tailBlockCount: trailing == null && fx.rulerTicks ? 3 : 0,
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: barBottomInset),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: ClipPath(
                    clipper: ShapeBorderClipper(
                      shape: barShape,
                      textDirection: dir,
                    ),
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: ShapeDecoration(shape: barShape),
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: tab,
                          shape: barShape,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 34),
                          child: IntrinsicHeight(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (showIndex)
                                  Container(
                                    color: idxBg,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      index!,
                                      style: theme.textTheme.mono.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: idxFg,
                                      ),
                                    ),
                                  ),
                                Flexible(
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                      showIndex ? 12 : 14,
                                      6,
                                      16,
                                      6,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (index == null) ...[
                                          ExcludeSemantics(
                                            child: CustomPaint(
                                              size: const Size.square(7),
                                              painter: _SolidDiamondPainter(
                                                words,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: CyberdeckSpacing.small,
                                          ),
                                        ],
                                        Flexible(
                                          child: DefaultTextStyle(
                                            style: textStyle,
                                            child: cyberdeckCaps(
                                              context,
                                              Text(title),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: CyberdeckSpacing.small),
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: CyberdeckSpacing.tight,
                    ),
                    child: trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(header: true, child: header);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(StringProperty('index', index, defaultValue: null));
  }
}

class _SelectedRowScope extends InheritedWidget {
  const _SelectedRowScope({required this.selected, required super.child});

  final bool selected;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_SelectedRowScope>()
          ?.selected ??
      false;

  @override
  bool updateShouldNotify(_SelectedRowScope old) => old.selected != selected;
}

/// Column header bar for a ruled data manifest inside [CyberdeckDataFrame]:
/// aligns with [CyberdeckListTile]'s optional `index` column and `trailing`
/// status column on both compact phone and desktop widths.
///
/// ```dart
/// const CyberdeckListHeader(indexLabel: 'No.', titleLabel: 'Title', trailingLabel: 'Status')
/// ```
class CyberdeckListHeader extends StatelessWidget {
  /// A ruled column header row.
  const CyberdeckListHeader({
    super.key,
    this.indexLabel,
    required this.titleLabel,
    this.trailingLabel,
  });

  /// Label for the start index column (e.g. `No.`, `ID`).
  final String? indexLabel;

  /// Label for the primary content column.
  final String titleLabel;

  /// Optional label for the trailing status / value column.
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final compact =
        MediaQuery.sizeOf(context).width < CyberdeckMetrics.tabletWidth;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final largeText = textScale > 1.25;
    final stackTrailing = compact && textScale >= 1.5;
    final hPad = compact ? CyberdeckSpacing.medium : CyberdeckSpacing.regular;
    final indexW = (compact ? 22.0 : 36.0) * (largeText ? 1.45 : 1.0);
    final colGap = compact ? CyberdeckSpacing.small : CyberdeckSpacing.medium;
    // Each column rule stands the least gap off the title column on a phone,
    // where the title needs every grid step, and colGap off it on a desk.
    final ruleGap = compact ? CyberdeckSpacing.tight : colGap;
    final rawTrailingW = CyberdeckDataFrameScope.trailingWidthOf(context);
    final trailingW = rawTrailingW == null
        ? null
        : rawTrailingW * math.max(1.0, textScale);
    final cap = cyberdeckLabelStyle(
      context,
      theme.textTheme.caption.copyWith(color: c.inkMuted),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.raised,
        border: Border(bottom: BorderSide(color: c.fillEdge, width: 1.5)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: hPad,
          vertical: CyberdeckSpacing.small,
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              if (indexLabel != null) ...[
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: indexW),
                  child: DefaultTextStyle(
                    style: cap,
                    child: cyberdeckCaps(context, Text(indexLabel!)),
                  ),
                ),
                Container(
                  width: 1,
                  margin: EdgeInsetsDirectional.only(end: ruleGap),
                  color: c.rule,
                ),
              ],
              ExcludeSemantics(
                child: CustomPaint(
                  size: const Size.square(5),
                  painter: _SolidDiamondPainter(cyberdeckRailColor(c)),
                ),
              ),
              const SizedBox(width: CyberdeckSpacing.small),
              Expanded(
                child: DefaultTextStyle(
                  style: cap,
                  child: cyberdeckCaps(context, Text(titleLabel)),
                ),
              ),
              if (trailingLabel != null && !stackTrailing) ...[
                if (trailingW != null)
                  Container(
                    width: 1,
                    margin: EdgeInsetsDirectional.symmetric(
                      horizontal: ruleGap,
                    ),
                    color: c.rule,
                  )
                else
                  SizedBox(width: colGap),
                if (trailingW != null)
                  SizedBox(
                    width: trailingW,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: DefaultTextStyle(
                        style: cap,
                        child: cyberdeckCaps(context, Text(trailingLabel!)),
                      ),
                    ),
                  )
                else
                  DefaultTextStyle(
                    style: cap,
                    child: cyberdeckCaps(context, Text(trailingLabel!)),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('indexLabel', indexLabel, defaultValue: null))
      ..add(StringProperty('titleLabel', titleLabel))
      ..add(StringProperty('trailingLabel', trailingLabel, defaultValue: null));
  }
}

/// An opaque chamfered HUD data sheet framing a group of [CyberdeckListTile]s
/// (with an optional [CyberdeckListHeader] column bar), armored corner-lock
/// clamps, and a bus tap connecting to [CyberdeckScreen]'s vertical start bus.
///
/// Pass [trailingWidth] when rows share a trailing column so header and row
/// column dividers align along one continuous vertical rule.
///
/// The frame has no padding of its own: its rows carry its inset, their words
/// and controls 16 in from both sides, clear of the corner clamps. These are
/// [CyberdeckListTile], [CyberdeckListHeader], `CyberdeckSwitchListTile`,
/// `CyberdeckCheckboxListTile` and `CyberdeckRadioGroup`'s rows. Anything
/// else, such as a field or a paragraph, goes in a [CyberdeckCard], which pads
/// what it holds.
///
/// ```dart
/// CyberdeckDataFrame(header: const CyberdeckListHeader(indexLabel: 'No.', titleLabel: 'Title'), children: rows)
/// ```
class CyberdeckDataFrame extends StatelessWidget {
  /// A framed data list containing [children].
  const CyberdeckDataFrame({
    super.key,
    this.header,
    required this.children,
    this.trailingWidth,
    this.style,
  });

  /// Optional column header bar (e.g. [CyberdeckListHeader]).
  final Widget? header;

  /// The list rows inside the frame.
  final List<Widget> children;

  /// Optional fixed width for the trailing column so dividers align across rows.
  final double? trailingWidth;

  /// Overrides for fill, edge or corners.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckCut(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    ).border;
    final clampInk = cyberdeckRailColor(c);
    return CyberdeckBusNode(
      tapY: 20,
      traceColor: c.fillEdge,
      strokeWidth: 2,
      nodeRadius: 3.6,
      child: CyberdeckDataFrameScope(
        trailingWidth: trailingWidth,
        child: CustomPaint(
          foregroundPainter: theme.effects.frameBrackets
              ? CyberdeckCornerClampsPainter(
                  border: border,
                  color: clampInk,
                  direction: dir,
                  strokeWidth: 2.5,
                  wing: 10,
                  inset: 1,
                )
              : null,
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: border, textDirection: dir),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: layered.fill ?? c.surface,
                shape: border.copyWith(
                  side: BorderSide(
                    color: layered.edge ?? c.edge.withValues(alpha: 0.7),
                    width: theme.stroke,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: CyberdeckSpacing.tight),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [?header, ...children],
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
      ..add(IntProperty('children', children.length))
      ..add(DoubleProperty('trailingWidth', trailingWidth, defaultValue: null));
  }
}

/// A row: an optional ruled [index] column, a [title], a [subtitle] under it,
/// a [leading] glyph or thumbnail and a [trailing] mark, over a 1 px rule.
/// With [onTap] the row is one button; [selected] inverts it into a symmetric
/// 4-corner cut block of the fill ink. A control of the row's own (its menu
/// key) goes in [action], after the row's end, where it keeps its own press
/// and its own node. Reads [CyberdeckThemeData.listTileStyle] for its fill,
/// foreground, padding and corners.
///
/// ```dart
/// CyberdeckListTile(index: '01', title: const Text('Piranesi'), subtitle: const Text('Susanna Clarke'), onTap: open)
/// ```
class CyberdeckListTile extends StatelessWidget {
  /// A row reading [title].
  const CyberdeckListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.index,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.showRule = true,
    this.style,
    this.statesController,
    this.action,
  });

  /// The row's first line.
  final Widget title;

  /// Its second line.
  final Widget? subtitle;

  /// Optional short index (`01`, `02`) set in a ruled tabular monospace column.
  final String? index;

  /// A glyph or a thumbnail at its start.
  final Widget? leading;

  /// A mark, a tag or a figure at its end, read with the row. A control goes
  /// in [action].
  final Widget? trailing;

  /// Called when the row is pressed; null for a row that is not a button.
  final VoidCallback? onTap;

  /// Whether the row is the chosen one: inverted into the fill ink.
  final bool selected;

  /// Whether a 1 px rule runs under it.
  final bool showRule;

  /// Overrides, over [CyberdeckThemeData.listTileStyle].
  final CyberdeckStyle? style;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  /// A control after the row's end (its menu key, a `CyberdeckIconButton`).
  /// It stands on the row's fill, a chosen row's block of the fill ink
  /// included, where a plain icon button takes the ink on the fill; but it is
  /// its own target and its own node, apart from the row's press and the
  /// words read with it. In a [CyberdeckDataFrame] give every row an action
  /// or none, so the trailing column lines up.
  ///
  /// ```dart
  /// CyberdeckListTile(
  ///   title: const Text('Piranesi'),
  ///   onTap: open,
  ///   action: CyberdeckIconButton(
  ///     icon: const Icon(LucideIcons.ellipsis),
  ///     semanticLabel: 'Book actions',
  ///     onPressed: showActions,
  ///   ),
  /// )
  /// ```
  final Widget? action;

  Widget _face(
    BuildContext context,
    Set<WidgetState> states, {
    Widget Function(Widget content)? press,
  }) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.listTileStyle], states);
    final on = selected;
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final focused = states.contains(WidgetState.focused);
    final clear = c.ground.withValues(alpha: 0);
    final fill =
        layered.fill ??
        (on
            ? c.fill
            : pressed
            ? c.ink.withValues(alpha: 0.1)
            : hovered
            ? c.ink.withValues(alpha: 0.05)
            : focused
            ? c.focus.withValues(alpha: 0.09)
            : clear);
    final ink = layered.foreground ?? (on ? c.onFill : c.ink);
    final muted = on ? c.onFill.withValues(alpha: 0.92) : c.inkMuted;
    final colDivider = on ? c.onFill.withValues(alpha: 0.35) : c.rule;
    final direction = Directionality.of(context);
    final border = cyberdeckCut(
      theme,
      on ? RawCorner.small : RawCorner.none,
      cut: on ? 8 : null,
      corners: layered.corners,
      shape: layered.shape,
    ).border;
    final screenW = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compact = index != null && screenW < CyberdeckMetrics.tabletWidth;
    final largeText = textScale > 1.25;
    final stackTrailing =
        trailing != null &&
        screenW < CyberdeckMetrics.tabletWidth &&
        textScale >= 1.5;
    final rawTrailingW = CyberdeckDataFrameScope.trailingWidthOf(context);
    final trailingW = rawTrailingW == null
        ? null
        : rawTrailingW * math.max(1.0, textScale);
    final hPad = compact ? CyberdeckSpacing.medium : CyberdeckSpacing.regular;
    final borderW = on
        ? (c.brightness == Brightness.dark ? theme.stroke : theme.stroke * 1.5)
        : 0.0;
    final innerHPad = on
        ? math.max(0.0, hPad - CyberdeckSpacing.tight - borderW)
        : hPad;
    // The selected block stands inset by tight on every side and carries its
    // edge; its inner padding gives both back, so a row keeps one height
    // whether or not it is selected and selecting one moves no other row.
    const vPad = CyberdeckSpacing.small + 2;
    final innerVPad = on
        ? math.max(0.0, vPad - CyberdeckSpacing.tight - borderW)
        : vPad;
    final indexW = (compact ? 22.0 : 36.0) * (largeText ? 1.45 : 1.0);
    final colGap = compact ? CyberdeckSpacing.small : CyberdeckSpacing.medium;
    // Each column rule stands the least gap off the title column on a phone,
    // where the title needs every grid step, and colGap off it on a desk.
    final ruleGap = compact ? CyberdeckSpacing.tight : colGap;
    final control = action;
    final rowContent = Padding(
      padding:
          layered.padding(direction) ??
          (control == null
              ? EdgeInsets.symmetric(horizontal: innerHPad, vertical: innerVPad)
              : EdgeInsetsDirectional.fromSTEB(
                  innerHPad,
                  innerVPad,
                  CyberdeckSpacing.small,
                  innerVPad,
                )),
      child: IconTheme.merge(
        data: IconThemeData(color: on ? c.onFill : c.inkMuted, size: 20),
        child: IntrinsicHeight(
          child: Row(
            children: [
              if (index != null) ...[
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: indexW),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      index!,
                      style: theme.textTheme.mono.copyWith(
                        color: on ? c.onFill : c.inkMuted,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  margin: EdgeInsetsDirectional.only(end: ruleGap),
                  color: colDivider,
                ),
              ],
              if (leading != null) ...[leading!, SizedBox(width: colGap)],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DefaultTextStyle(
                      style: theme.textTheme.bodyStrong.copyWith(color: ink),
                      maxLines: stackTrailing ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      child: title,
                    ),
                    if (subtitle != null)
                      DefaultTextStyle(
                        style: theme.textTheme.secondary.copyWith(color: muted),
                        maxLines: stackTrailing ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        child: subtitle!,
                      ),
                    if (stackTrailing) ...[
                      const SizedBox(height: CyberdeckSpacing.small),
                      DefaultTextStyle(
                        style: theme.textTheme.mono.copyWith(color: muted),
                        child: trailing!,
                      ),
                    ],
                  ],
                ),
              ),
              if (!stackTrailing &&
                  (trailing != null || trailingW != null)) ...[
                if (trailingW != null) ...[
                  Container(
                    width: 1,
                    margin: EdgeInsetsDirectional.symmetric(
                      horizontal: ruleGap,
                    ),
                    color: colDivider,
                  ),
                  SizedBox(
                    width: trailingW,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: trailing == null
                          ? const SizedBox.shrink()
                          : DefaultTextStyle(
                              style: theme.textTheme.mono.copyWith(
                                color: muted,
                              ),
                              child: trailing!,
                            ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(width: CyberdeckSpacing.medium),
                  DefaultTextStyle(
                    style: theme.textTheme.mono.copyWith(color: muted),
                    child: trailing!,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
    final minHeight = on
        ? CyberdeckMetrics.rowHeight - 2 * CyberdeckSpacing.tight
        : CyberdeckMetrics.rowHeight;
    // With an action the row's press takes its words, the action stands
    // after them on the same fill: two controls, two nodes.
    final body = control == null
        ? rowContent
        : Row(
            children: [
              Expanded(
                child: (press ?? (content) => content)(
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minHeight),
                    child: rowContent,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  end: math.max(0.0, innerHPad - CyberdeckSpacing.small),
                ),
                child: CyberdeckOnFill(on: on, child: control),
              ),
            ],
          );
    final row = AnimatedContainer(
      duration: CyberdeckMotion.of(context, CyberdeckMotion.state),
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: ShapeDecoration(
        color: fill,
        shape: border.copyWith(
          side: on
              ? BorderSide(color: c.fillEdge, width: borderW)
              : BorderSide.none,
        ),
      ),
      child: CustomPaint(
        foregroundPainter: on
            ? CyberdeckSideNotchesPainter(
                color: ink,
                depth: compact ? 2.5 : 3.5,
                height: 8,
                inset: compact ? 0.5 : 1.5,
              )
            : (showRule ? _RowRulePainter(c.rule) : null),
        child: _SelectedRowScope(selected: on, child: body),
      ),
    );
    return Padding(
      padding: on
          ? const EdgeInsets.all(CyberdeckSpacing.tight)
          : EdgeInsets.zero,
      child: CyberdeckPips(
        shown: states.contains(WidgetState.focused),
        color: c.focus,
        border: border,
        spec: CyberdeckPipSpec.row,
        onFaceColor: cyberdeckFocusOnFace(c, fill),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: border, textDirection: direction),
          child: row,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('index', index, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('showRule', value: showRule, ifFalse: 'noRule'))
      ..add(DiagnosticsProperty<Widget>('action', action, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final tap = onTap;
    if (action != null) return _ActionListTile(tile: this);
    if (tap == null && statesController == null) {
      return _face(context, const {});
    }
    return RawButton(
      onPressed: tap,
      selected: selected,
      semanticSelected: selected ? true : null,
      statesController: statesController,
      builder: (context, states, _) => _face(context, states),
    );
  }
}

// A list tile with an action: the row's press holds its words and the
// action stands beside it, on the one face the row's states draw.
class _ActionListTile extends StatefulWidget {
  const _ActionListTile({required this.tile});

  final CyberdeckListTile tile;

  @override
  State<_ActionListTile> createState() => _ActionListTileState();
}

class _ActionListTileState extends State<_ActionListTile> {
  WidgetStatesController? _own;

  WidgetStatesController get _states =>
      widget.tile.statesController ?? (_own ??= WidgetStatesController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tile = widget.tile;
    final tap = tile.onTap;
    if (tap == null && tile.statesController == null) {
      return tile._face(context, const {});
    }
    final states = _states;
    return ValueListenableBuilder<Set<WidgetState>>(
      valueListenable: states,
      builder: (context, current, _) => tile._face(
        context,
        current,
        press: (content) => RawButton(
          onPressed: tap,
          selected: tile.selected,
          semanticSelected: tile.selected ? true : null,
          statesController: states,
          builder: (context, _, _) => content,
        ),
      ),
    );
  }
}

/// What a [CyberdeckTag] says: its ink and its mark.
enum CyberdeckTagTone {
  /// A plain fact: a dash.
  neutral,

  /// Information: a hollow square.
  info,

  /// Done: a solid square.
  success,

  /// Needs a look: a solid diamond.
  warning,

  /// Failed, overdue: a hollow diamond.
  danger,

  /// Chosen or new: a block of the fill ink.
  fill,
}

/// A tag: a 22 high cut outline in its [tone]'s ink, a small mark and a
/// word in small capitals; [CyberdeckTagTone.fill] fills it with the fill
/// ink. The mark says the tone without its colour. Reads
/// [CyberdeckThemeData.tagStyle] (`foreground` for its ink).
///
/// ```dart
/// const CyberdeckTag(label: 'Overdue', tone: CyberdeckTagTone.danger)
/// ```
class CyberdeckTag extends StatelessWidget {
  /// A tag reading [label].
  const CyberdeckTag({
    super.key,
    required this.label,
    this.tone = CyberdeckTagTone.neutral,
    this.style,
  });

  /// Its word.
  final String label;

  /// What it says.
  final CyberdeckTagTone tone;

  /// Overrides, over [CyberdeckThemeData.tagStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final onSelectedRow = _SelectedRowScope.of(context);
    final filled = tone == CyberdeckTagTone.fill;
    final Color ink;
    final Color? fill;
    if (onSelectedRow && layered.foreground == null) {
      ink = filled ? c.fill : c.onFill;
      fill = filled ? c.onFill : null;
    } else {
      ink =
          layered.foreground ??
          switch (tone) {
            CyberdeckTagTone.neutral => c.inkMuted,
            CyberdeckTagTone.info => c.info,
            CyberdeckTagTone.success => c.success,
            CyberdeckTagTone.warning => c.warning,
            CyberdeckTagTone.danger => c.danger,
            CyberdeckTagTone.fill => c.onFill,
          };
      fill = filled ? c.fill : null;
    }
    final border = cyberdeckBorder(theme, RawCorner.small);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: CyberdeckMetrics.tagHeight),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: border.copyWith(
            side: BorderSide(
              color: onSelectedRow ? c.onFill : (filled ? c.fillEdge : ink),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.small,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!filled) ...[
                CustomPaint(
                  size: const Size.square(7),
                  painter: _MarkPainter(tone, ink),
                ),
                const SizedBox(width: CyberdeckSpacing.tight),
              ],
              CyberdeckLabel(
                color: ink,
                style: theme.textTheme.tag,
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.tone, this.color);

  final CyberdeckTagTone tone;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final solid = Paint()..color = color;
    final hollow = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final diamond = Path()
      ..moveTo(s / 2, 0)
      ..lineTo(s, s / 2)
      ..lineTo(s / 2, s)
      ..lineTo(0, s / 2)
      ..close();
    switch (tone) {
      case CyberdeckTagTone.neutral:
        canvas.drawRect(Rect.fromLTWH(0, s / 2 - 1, s, 2), solid);
      case CyberdeckTagTone.info:
        canvas.drawRect(Rect.fromLTWH(0.75, 0.75, s - 1.5, s - 1.5), hollow);
      case CyberdeckTagTone.success:
        canvas.drawRect(Offset.zero & size, solid);
      case CyberdeckTagTone.warning:
        canvas.drawPath(diamond, solid);
      case CyberdeckTagTone.danger:
        canvas.drawPath(diamond, hollow);
      case CyberdeckTagTone.fill:
        break;
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.tone != tone || old.color != color;
}

class _SolidDiamondPainter extends CustomPainter {
  const _SolidDiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    drawDeckDiamond(
      canvas,
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SolidDiamondPainter old) => old.color != color;
}

class _HeroInnerWallPainter extends CustomPainter {
  const _HeroInnerWallPainter({
    required this.border,
    required this.wallColor,
    required this.accentColor,
    required this.direction,
  });

  final RawCornerBorder border;
  final Color wallColor;
  final Color accentColor;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 32 || size.height < 32) return;
    // Recessed double-wall inner chamfered perimeter
    final inner = (Offset.zero & size).deflate(CyberdeckSpacing.tight);
    final innerPath = border
        .inset(const EdgeInsets.all(CyberdeckSpacing.tight))
        .getOuterPath(inner, textDirection: direction);
    canvas.drawPath(
      innerPath,
      Paint()
        ..color = wallColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    // Tiny top-start diamond anchor inside the hero top channel
    final rtl = direction == TextDirection.rtl;
    final cut = border.borderRadius.resolve(direction).topLeft.x;
    final dx = rtl ? size.width - cut - 10 : cut + 10;
    drawDeckDiamond(canvas, Offset(dx, 10), 2.8, Paint()..color = accentColor);
  }

  @override
  bool shouldRepaint(_HeroInnerWallPainter old) =>
      old.border != border ||
      old.wallColor != wallColor ||
      old.accentColor != accentColor ||
      old.direction != direction;
}

class _RowRulePainter extends CustomPainter {
  const _RowRulePainter(this.ruleColor);

  final Color ruleColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 1, size.width, 1),
      Paint()..color = ruleColor,
    );
  }

  @override
  bool shouldRepaint(_RowRulePainter old) => old.ruleColor != ruleColor;
}
