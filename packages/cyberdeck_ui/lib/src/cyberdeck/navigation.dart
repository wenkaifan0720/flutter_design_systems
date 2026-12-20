/// Cyberdeck's frame: [CyberdeckAppBar], a top bar of condensed capitals on
/// a 2 px rule; [CyberdeckScaffold], the app's places as a bar at a phone's
/// foot, a rail from 600 and a side column from 1024, the chosen place a
/// block of the fill text colour; [CyberdeckScreen], a page; [CyberdeckTabBar], tabs
/// on a 2 px rule, the chosen one an inverted block that slides.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'lists.dart';
import 'theme.dart';

/// One telemetry datum in a [CyberdeckStatusStrip] or [CyberdeckAppBar]: a
/// short [label] (a [Text] set in capitals), a tabular [value], and an
/// optional semantic [tone]. Any other widget is laid out as given.
///
/// ```dart
/// const CyberdeckReadout(label: Text('Index'), value: Text('SH-0042'))
/// ```
@immutable
class CyberdeckReadout with Diagnosticable {
  /// A readout pairing [label] and [value].
  const CyberdeckReadout({
    required this.label,
    required this.value,
    this.tone = CyberdeckTagTone.neutral,
  });

  /// The datum's key (e.g. `Index`, `Mode`, `Folder`, `Account`).
  final Widget label;

  /// The datum's value (e.g. `SH-0042`, `06`, `17/24`, `Active`), in the
  /// monospace surface.
  final Widget value;

  /// Visual emphasis; [CyberdeckTagTone.fill] inverts the cell into fill text colour.
  final CyberdeckTagTone tone;

  @override
  bool operator ==(Object other) =>
      other is CyberdeckReadout &&
      other.label == label &&
      other.value == value &&
      other.tone == tone;

  @override
  int get hashCode => Object.hash(label, value, tone);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('value', value))
      ..add(
        EnumProperty<CyberdeckTagTone>(
          'tone',
          tone,
          defaultValue: CyberdeckTagTone.neutral,
        ),
      );
  }
}

/// A real HUD telemetry header strip: displays app-supplied [CyberdeckReadout]
/// cells in flat chamfered boxes with ruled key/value dividers, wrapping cleanly
/// at 200% text scale and mirroring in RTL.
///
/// A cell wider than its column ends in an ellipsis: the key first, then the
/// value once the key is down to a third of the cell. A screen reader still
/// hears both whole.
///
/// ```dart
/// const CyberdeckStatusStrip(items: [CyberdeckReadout(label: Text('Folder'), value: Text('Notes')), CyberdeckReadout(label: Text('Items'), value: Text('14'))])
/// ```
class CyberdeckStatusStrip extends StatelessWidget {
  /// A strip displaying [items].
  const CyberdeckStatusStrip({super.key, required this.items, this.style});

  /// The app-supplied readouts.
  final List<CyberdeckReadout> items;

  /// Overrides, over [CyberdeckThemeData.statusStripStyle]: a cell's
  /// `fill`, `edge` or `side`, `shape`, `corners` and `padding`, the
  /// values' `textStyle`.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final night = c.brightness == Brightness.dark;
    final layered = RawStyleOf([style, theme.statusStripStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final own = layered.textStyle;
    return cyberdeckSized(
      layered,
      Wrap(
        spacing: fx.readoutCasing
            ? CyberdeckSpacing.small
            : CyberdeckSpacing.medium,
        runSpacing: CyberdeckSpacing.small,
        children: [
          for (final item in items)
            Builder(
              builder: (context) {
                final accent = switch (item.tone) {
                  CyberdeckTagTone.neutral => cyberdeckRailColor(c),
                  CyberdeckTagTone.info => c.info,
                  CyberdeckTagTone.success => c.success,
                  CyberdeckTagTone.warning => c.warning,
                  CyberdeckTagTone.danger => c.danger,
                  CyberdeckTagTone.fill => c.fillEdge,
                };
                if (!fx.readoutCasing) {
                  final valInk =
                      item.tone == CyberdeckTagTone.neutral ||
                          item.tone == CyberdeckTagTone.fill
                      ? c.text
                      : accent;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: CyberdeckSpacing.tight,
                    ),
                    child: _ReadoutLine(
                      lead: const SizedBox.shrink(),
                      label: DefaultTextStyle(
                        style: cyberdeckLabelStyle(
                          context,
                          theme.textTheme.caption.copyWith(
                            fontSize: 11,
                            color: c.textMuted,
                          ),
                        ),
                        child: _readoutText(cyberdeckCaps(context, item.label)),
                      ),
                      gap: const SizedBox(width: CyberdeckSpacing.tight),
                      value: _readoutText(
                        item.value,
                        cyberdeckTextOf(
                          theme.textTheme.mono.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: valInk,
                          ),
                          own,
                        ),
                      ),
                    ),
                  );
                }
                final filled = item.tone == CyberdeckTagTone.fill;
                final cellFill = filled
                    ? c.fill
                    : (layered.backgroundColor ?? c.well);
                final cellEdge = filled
                    ? (night ? c.fill : c.fillEdge)
                    : (layered.sideColor ?? c.rule);
                final keyInk = filled
                    ? c.onFill.withValues(alpha: 0.92)
                    : c.textMuted;
                final valInk = filled
                    ? c.onFill
                    : (item.tone == CyberdeckTagTone.neutral ? c.text : accent);
                return DecoratedBox(
                  decoration: ShapeDecoration(
                    color: cellFill,
                    shape: border.copyWith(
                      side: filled || layered.side == null
                          ? BorderSide(
                              color: cellEdge,
                              width: filled && !night
                                  ? theme.stroke * 1.5
                                  : theme.stroke,
                            )
                          : layered.side,
                    ),
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.small,
                          vertical: CyberdeckSpacing.tight,
                        ),
                    child: _ReadoutLine(
                      lead: filled
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: CyberdeckSpacing.tight,
                              ),
                              child: Container(
                                width: 3,
                                height: 11,
                                color: accent,
                              ),
                            ),
                      label: DefaultTextStyle(
                        style: cyberdeckLabelStyle(
                          context,
                          theme.textTheme.caption.copyWith(
                            fontSize: 11,
                            color: keyInk,
                          ),
                        ),
                        child: _readoutText(cyberdeckCaps(context, item.label)),
                      ),
                      gap: Container(
                        width: 1,
                        height: 11,
                        margin: const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.tight + 2,
                        ),
                        color: filled
                            ? c.onFill.withValues(alpha: 0.35)
                            : c.rule,
                      ),
                      value: _readoutText(
                        item.value,
                        cyberdeckTextOf(
                          theme.textTheme.mono.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: valInk,
                          ),
                          own,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

// A readout's words on one line, ending in an ellipsis when cut (a screen
// reader still hears them whole).
Widget _readoutText(Widget words, [TextStyle? style]) => DefaultTextStyle.merge(
  style: style,
  maxLines: 1,
  softWrap: false,
  overflow: TextOverflow.ellipsis,
  child: words,
);

// A readout cell's line: [lead] (its tone's bar), the key, [gap] and the
// value, centred on one another as a row. Where the line is wider than its
// column the value keeps its width, up to all but a third of the room, and
// the key takes the rest; each ends in an ellipsis when cut.
class _ReadoutLine extends MultiChildRenderObjectWidget {
  _ReadoutLine({
    required Widget lead,
    required Widget label,
    required Widget gap,
    required Widget value,
  }) : super(children: [lead, label, gap, value]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReadoutLine(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReadoutLine renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _ReadoutLineData extends ContainerBoxParentData<RenderBox> {}

class _RenderReadoutLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ReadoutLineData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ReadoutLineData> {
  _RenderReadoutLine(this._textDirection);

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ReadoutLineData) {
      child.parentData = _ReadoutLineData();
    }
  }

  List<RenderBox> get _parts {
    final parts = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      parts.add(child);
      child = childAfter(child);
    }
    return parts;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _parts.fold(
    0,
    (sum, part) => sum + part.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _parts.fold(
    0,
    (sum, part) => sum + part.getMaxIntrinsicWidth(double.infinity),
  );

  @override
  double computeMinIntrinsicHeight(double width) => _parts.fold(
    0,
    (most, part) => math.max(most, part.getMinIntrinsicHeight(double.infinity)),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _parts.fold(
    0,
    (most, part) => math.max(most, part.getMaxIntrinsicHeight(double.infinity)),
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);
  }

  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool place,
  }) {
    final parts = _parts;
    if (parts.length != 4) return constraints.smallest;
    final [lead, label, gap, value] = parts;
    final cross = BoxConstraints(maxHeight: constraints.maxHeight);
    final leadSize = layoutChild(lead, cross);
    final gapSize = layoutChild(gap, cross);
    final room = constraints.maxWidth - leadSize.width - gapSize.width;
    final labelWidth = label.getMaxIntrinsicWidth(double.infinity);
    final valueWidth = value.getMaxIntrinsicWidth(double.infinity);
    final Size labelSize;
    final Size valueSize;
    if (!constraints.hasBoundedWidth || labelWidth + valueWidth <= room) {
      labelSize = layoutChild(label, cross);
      valueSize = layoutChild(value, cross);
    } else {
      final keyRoom = math.min(labelWidth, math.max(0.0, room) / 3);
      final valueRoom = math.max(0.0, math.min(valueWidth, room - keyRoom));
      valueSize = layoutChild(value, cross.copyWith(maxWidth: valueRoom));
      labelSize = layoutChild(
        label,
        cross.copyWith(
          maxWidth: math.max(0.0, math.min(labelWidth, room - valueSize.width)),
        ),
      );
    }
    final sizes = [leadSize, labelSize, gapSize, valueSize];
    final width = sizes.fold(0.0, (sum, s) => sum + s.width);
    final height = sizes.fold(0.0, (most, s) => math.max(most, s.height));
    if (place) {
      var x = 0.0;
      for (var i = 0; i < parts.length; i++) {
        final s = sizes[i];
        final dx = _textDirection == TextDirection.rtl
            ? width - x - s.width
            : x;
        (parts[i].parentData! as _ReadoutLineData).offset = Offset(
          dx,
          (height - s.height) / 2,
        );
        x += s.width;
      }
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// A wide app bar's inset over its row, and the row's height with its keys:
/// a side column's name stands in a band as tall, as far down, so it reads
/// on one line with the page's title.
const double _barTopWide = 14;
const double _barRowWithKeys = 44;

/// A page's top bar: its [title] in condensed capitals (28 on a phone, 34
/// from 600), a back button when [onBack] is set, [actions] at its end,
/// optional [readouts] rendered via [CyberdeckStatusStrip], over a stepped
/// calibrated HUD rule. A [leading] widget (a menu button, a logo) stands at
/// its start in place of the back button and the masthead bar. Reads
/// [CyberdeckThemeData.appBarStyle] (`fill` for its background, `edge` or
/// `side` for the rule, `foreground` and `textStyle` for the title,
/// `padding` round its content).
///
/// ```dart
/// CyberdeckAppBar(title: const Text('Settings'), onBack: () => Navigator.pop(context))
/// ```
class CyberdeckAppBar extends StatelessWidget {
  /// A bar reading [title].
  const CyberdeckAppBar({
    super.key,
    required this.title,
    this.leading,
    this.onBack,
    this.backLabel,
    this.actions = const [],
    this.subtitle,
    this.readouts = const [],
    this.style,
  });

  /// The page's name: a [Text] is set in condensed capitals, Cyberdeck's
  /// lettering; any other widget is laid out as given.
  final Widget title;

  /// At the bar's start, in place of the back button ([onBack] is then not
  /// shown) and the masthead bar: an icon button, a logo.
  final Widget? leading;

  /// A line under the title, in the read-out surface (a count, a code).
  final Widget? subtitle;

  /// Structured telemetry cells shown in the bar's [CyberdeckStatusStrip].
  final List<CyberdeckReadout> readouts;

  /// Called by the back button; null for a page with none.
  final VoidCallback? onBack;

  /// What a screen reader calls the back button.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.backButtonTooltip]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? backLabel;

  /// Icon buttons at the bar's end.
  final List<Widget> actions;

  /// Overrides, over [CyberdeckThemeData.appBarStyle]. `shape`,
  /// `borderRadius` and `corners` don't apply: the bar spans the window's
  /// top, square, its trim drawn along it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final night = c.brightness == Brightness.dark;
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final wide = media.size.width >= CyberdeckMetrics.tabletWidth;
    final margin = CyberdeckSpacing.pageMargin(media.size.width);
    final base = wide ? theme.textTheme.display : theme.textTheme.title;
    final words = cyberdeckTextOf(
      cyberdeckLabelStyle(
        context,
        layered.foregroundColor == null
            ? base
            : base.copyWith(color: layered.foregroundColor),
      ),
      layered.textStyle,
    );
    final dir = Directionality.of(context);
    return cyberdeckSized(
      layered,
      Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: layered.backgroundColor ?? c.surface,
          ),
          child: CustomPaint(
            painter: CyberdeckTopTrimPainter(
              accentColor: night ? c.fill : c.fillEdge,
              partnerColor: cyberdeckRailColor(c),
              ruleColor: c.rule,
              direction: dir,
              crownLength: wide ? 148 : 88,
              showCrowns: fx.frameBrackets,
            ),
            foregroundPainter: CyberdeckRuleTrackPainter(
              color: layered.side?.color ?? layered.sideColor ?? c.rule,
              subColor: c.edge.withValues(alpha: 0.55),
              direction: dir,
              ruleWidth: layered.side?.width ?? CyberdeckMetrics.ruleWidth,
              datumLength: fx.rulerTicks ? (wide ? 112 : 72) : 0,
              datumColor: c.fillEdge,
              showTicks: fx.rulerTicks,
              endDiamond: fx.rulerTicks,
              endInset: 8,
            ),
            child: Padding(
              padding:
                  layered
                      .padding(dir)
                      ?.add(EdgeInsets.only(top: media.padding.top)) ??
                  EdgeInsetsDirectional.only(
                    start: onBack == null && leading == null
                        ? margin
                        : margin - 8,
                    end: actions.isEmpty ? margin : margin - 8,
                    top: media.padding.top + (wide ? _barTopWide : 10),
                    bottom: wide ? _barTopWide : 12,
                  ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (leading case final lead?) ...[
                        lead,
                        const SizedBox(width: CyberdeckSpacing.tight),
                      ] else if (onBack != null) ...[
                        CyberdeckIconButton(
                          icon: cyberdeckGlyph(context, RawGlyph.back),
                          semanticLabel:
                              backLabel ??
                              RawWidgetsLocalizations.of(context)
                                  .backButtonTooltip,
                          onPressed: onBack,
                        ),
                        const SizedBox(width: CyberdeckSpacing.tight),
                      ] else ...[
                        ExcludeSemantics(
                          child: CustomPaint(
                            size: Size(6, wide ? 30 : 24),
                            painter: _MastheadBarPainter(
                              night ? c.fill : c.fillEdge,
                            ),
                          ),
                        ),
                        const SizedBox(width: CyberdeckSpacing.small),
                      ],
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              cyberdeckText(
                                context,
                                title,
                                caps: true,
                                inherit: false,
                                style: words,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (subtitle != null)
                                cyberdeckText(
                                  context,
                                  subtitle!,
                                  style: theme.textTheme.mono,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                  if (readouts.isNotEmpty) ...[
                    const SizedBox(height: CyberdeckSpacing.small),
                    Container(
                      padding: const EdgeInsets.only(
                        top: CyberdeckSpacing.small,
                      ),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: c.rule)),
                      ),
                      child: CyberdeckStatusStrip(items: readouts),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the app's places: its icon and its name. The icon is any widget
/// (an `Icon`, an SVG, a painted glyph), sized and coloured by the place's
/// `IconTheme`.
///
/// ```dart
/// const CyberdeckDestination(icon: Icon(LucideIcons.library), label: Text('Books'))
/// ```
@immutable
class CyberdeckDestination {
  /// A place called [label].
  const CyberdeckDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.semanticLabel,
    this.key,
    this.style,
  });

  /// Its icon.
  final Widget icon;

  /// Its icon while it is the chosen place; null: [icon].
  final Widget? selectedIcon;

  /// Its name: a [Text] is set in capitals; any other widget is laid out as
  /// given.
  final Widget label;

  /// What a screen reader calls it: [label]'s words when null.
  final String? semanticLabel;

  /// A key for its button, to find it in a test.
  final Key? key;

  /// Overrides for the destination, over [CyberdeckScaffold.style],
  /// [CyberdeckThemeData.scaffoldStyle] and
  /// [CyberdeckThemeData.navigationStyle]: its block's `shape`, `corners`
  /// and `side`, `overlay` by state, its glyph's `foreground` and
  /// `iconSize`, its name's `textStyle`.
  ///
  /// Reads only `foreground`, `iconColor`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;
}

/// The app's frame: its places round its pages, as a bar at a phone's foot
/// (under 600), a rail (to 1024) and a side column past it, the chosen
/// place a block of the fill text colour. [CyberdeckScaffold.branches] gives each
/// place a stack of pages of its own. Built on ui_core's
/// `RawAdaptiveShell`. Reads [CyberdeckThemeData.navigationStyle] (`fill`
/// for the bar's and the columns' background).
///
/// ```dart
/// CyberdeckScaffold(destinations: places, selectedIndex: at, onDestinationSelected: go, body: page)
/// ```
class CyberdeckScaffold extends StatelessWidget {
  /// The app's places round its own [body].
  const CyberdeckScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.action,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = CyberdeckScaffold.modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       hideBarOnPush = false;

  /// The app's places, each with a stack of pages of its own, starting on
  /// its [branches] page.
  const CyberdeckScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.hideBarOnPush = true,
    this.header,
    this.action,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = CyberdeckScaffold.modeFor,
    this.style,
  }) : body = null;

  /// Cyberdeck's places for a shell [width] wide: the bar under 600, the
  /// rail to 1024, the side column past it.
  static RawNavigationMode modeFor(double width) =>
      width < CyberdeckMetrics.tabletWidth
      ? RawNavigationMode.bar
      : width < CyberdeckMetrics.desktopWidth
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The places.
  final List<CyberdeckDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The app's own pages; null for [CyberdeckScaffold.branches].
  final Widget? body;

  /// Each place's first page; null round a [body].
  final List<WidgetBuilder>? branches;

  /// The places' navigators, one key a place; null: the scaffold keeps its
  /// own. Pass them to reach a place's stack, as to return a place to its
  /// first page after a save:
  ///
  /// ```dart
  /// final keys = [for (final _ in places) GlobalKey<NavigatorState>()];
  /// // CyberdeckScaffold.branches(navigatorKeys: keys, ...)
  /// keys[0].currentState!.popUntil((route) => route.isFirst);
  /// ```
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Whether the phone's bar steps away while a page is pushed.
  final bool hideBarOnPush;

  /// The side column's header (from 1024): the app's name. A plain
  /// `Text('Shelf')` stands in the title style, in capitals, as the app bar
  /// sets its title.
  final Widget? header;

  /// The main action, over the rail's places and under the side column's
  /// header.
  final Widget? action;

  /// The side column's foot.
  final Widget? sideFooter;

  /// Whether a phone's bar stands.
  final bool showNavigation;

  /// How the places show for the shell's width.
  final RawNavigationModeForWidth modeForWidth;

  /// Overrides, over [CyberdeckThemeData.scaffoldStyle] and
  /// [CyberdeckThemeData.navigationStyle]: `fill` is the bar's and the
  /// columns' background; the rest reaches every place (see
  /// [CyberdeckDestination.style]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => _BarItem(d, details.states, current, style),
        RawNavigationMode.rail || RawNavigationMode.top => _BarItem(
          d,
          details.states,
          current,
          style,
          rail: true,
        ),
        RawNavigationMode.sidebar => _SideItem(
          d,
          details.states,
          current,
          style,
        ),
      },
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final night = c.brightness == Brightness.dark;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      style,
      theme.scaffoldStyle,
      theme.navigationStyle,
    ], const {});
    final ground = layered.backgroundColor ?? c.surface;
    final media = MediaQuery.of(context);
    switch (details.mode) {
      case RawNavigationMode.bar:
        // Once the bar has stepped away (a page pushed over a place) nothing
        // of it shows: its top rule's diamonds stand a pixel above it.
        return AnimatedBuilder(
          animation: details.visibility,
          builder: (context, bar) => Visibility.maintain(
            visible: details.visibility.value > 0,
            child: bar!,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: ground),
            child: CustomPaint(
              foregroundPainter: _DockTopRailPainter(
                ruleColor: c.rule,
                accentColor: night ? c.fill : c.fillEdge,
                partnerColor: cyberdeckRailColor(c),
                showAccents: fx.frameBrackets,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  CyberdeckSpacing.small,
                  8,
                  CyberdeckSpacing.small,
                  6 + media.padding.bottom,
                ),
                child: details.group(
                  Row(
                    children: [
                      for (final d in details.destinations) Expanded(child: d),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      case RawNavigationMode.rail || RawNavigationMode.top:
        return DecoratedBox(
          decoration: BoxDecoration(
            color: ground,
            border: BorderDirectional(end: BorderSide(color: c.rule)),
          ),
          child: CustomPaint(
            painter: CyberdeckTopTrimPainter(
              accentColor: night ? c.fill : c.fillEdge,
              partnerColor: cyberdeckRailColor(c),
              ruleColor: c.rule,
              direction: dir,
              crownLength: 48,
              showCrowns: fx.frameBrackets,
            ),
            child: SizedBox(
              width: 88,
              child: Padding(
                padding: EdgeInsets.only(
                  top: media.padding.top + CyberdeckSpacing.regular,
                ),
                child: Column(
                  children: [
                    if (action != null) ...[
                      action!,
                      const SizedBox(height: CyberdeckSpacing.large),
                    ],
                    details.group(
                      Column(
                        children: [
                          for (final d in details.destinations)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: CyberdeckSpacing.small,
                              ),
                              child: d,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      case RawNavigationMode.sidebar:
        return DecoratedBox(
          decoration: BoxDecoration(color: ground),
          child: CustomPaint(
            painter: CyberdeckTopTrimPainter(
              accentColor: night ? c.fill : c.fillEdge,
              partnerColor: cyberdeckRailColor(c),
              ruleColor: c.rule,
              direction: dir,
              crownLength: 108,
              showCrowns: fx.frameBrackets,
            ),
            foregroundPainter: _SidebarRailPainter(
              ruleColor: c.rule,
              tickColor: c.edge.withValues(alpha: 0.55),
              accentColor: c.fillEdge,
              direction: dir,
              showTicks: fx.rulerTicks,
              showBrackets: fx.frameBrackets,
            ),
            child: SizedBox(
              width: 256,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  CyberdeckSpacing.regular,
                  // A name at the head starts where an app bar's row does.
                  media.padding.top +
                      (header != null ? _barTopWide : CyberdeckSpacing.large),
                  0,
                  CyberdeckSpacing.regular + media.padding.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (header != null) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: CyberdeckSpacing.regular,
                        ),
                        // The app's name in the title style, in capitals as
                        // the app bar sets its title: a plain Text will do.
                        // It stands in a band as tall as an app bar's row, on
                        // its middle as the bar's title is: it reads on one
                        // line with the page's title beside it.
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: _barRowWithKeys,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 1,
                            child: DefaultTextStyle(
                              style: cyberdeckLabelStyle(
                                context,
                                theme.textTheme.title,
                              ),
                              child: cyberdeckCaps(context, header!),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: CyberdeckSpacing.large),
                    ],
                    if (action != null) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: CyberdeckSpacing.regular,
                        ),
                        child: action!,
                      ),
                      const SizedBox(height: CyberdeckSpacing.large),
                    ],
                    details.group(
                      DecoratedBox(
                        decoration: fx.connectors
                            ? BoxDecoration(
                                border: BorderDirectional(
                                  start: BorderSide(color: c.rule, width: 1.5),
                                ),
                              )
                            : const BoxDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final d in details.destinations)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: CyberdeckSpacing.tight,
                                ),
                                child: d,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (sideFooter != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: CyberdeckSpacing.regular,
                        ),
                        child: sideFooter!,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = [
      for (final d in this.destinations)
        RawNavigationDestination(
          label: d.semanticLabel ?? cyberdeckSemanticLabelOf(d.label) ?? '',
          labelWidget: d.label,
          icon: d.icon,
          selectedIcon: d.selectedIcon,
          data: d,
        ),
    ];
    final branches = this.branches;
    if (branches != null) {
      return RawAdaptiveShell.branches(
        navigationMotion: const RawMotion.spring(
          dampingRatio: 1,
          stiffness: 1400,
        ),
        modeForWidth: modeForWidth,
        showNavigation: showNavigation,
        hideBarOnPush: hideBarOnPush,
        navigatorKeys: navigatorKeys,
        destinations: destinations,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinationBuilder: _destination,
        navigationBuilder: _navigation,
        branches: branches,
      );
    }
    return RawAdaptiveShell(
      navigationMotion: const RawMotion.spring(
        dampingRatio: 1,
        stiffness: 1400,
      ),
      modeForWidth: modeForWidth,
      showNavigation: showNavigation,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinationBuilder: _destination,
      navigationBuilder: _navigation,
      body: Semantics(container: true, explicitChildNodes: true, child: body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

// A place in the bar or the rail: its glyph in a 52 by 28 block, filled
// with the fill ink when it is the current place, its name under it.
class _BarItem extends StatelessWidget {
  const _BarItem(
    this.d,
    this.states,
    this.chosen,
    this.style, {
    this.rail = false,
  });

  final CyberdeckDestination d;
  final Set<WidgetState> states;
  final bool chosen;
  final CyberdeckStyle? style;
  final bool rail;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final clear = c.background.withValues(alpha: 0);
    final mark = cyberdeckMarkOf(theme, chosen);
    final current = chosen && mark == null;
    final marked = cyberdeckMarkedFill(theme, mark != null, clear);
    final layered = RawStyleOf([
      d.style,
      style,
      theme.scaffoldStyle,
      theme.navigationStyle,
    ], states);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.small,
      cut: 6,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final fill = current
        ? c.fill
        : pressed
        ? Color.alphaBlend(c.text.withValues(alpha: 0.16), marked)
        : hovered
        ? Color.alphaBlend(c.text.withValues(alpha: 0.09), marked)
        : marked;
    return RawTapTargetPadding(
      child: ConstrainedBox(
        // Taller with large text: the name under the block never clips.
        constraints: BoxConstraints(minHeight: rail ? 60 : 52),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!rail)
              SizedBox(
                height: 6,
                child: chosen
                    ? CustomPaint(
                        size: const Size(8, 6),
                        painter: _TabDiamondPainter(
                          filled: true,
                          color: c.fillEdge,
                        ),
                      )
                    : null,
              ),
            CyberdeckPips(
              shown: states.contains(WidgetState.focused),
              color: c.focus,
              border: border,
              spec: CyberdeckPipSpec.cut(defaultCut),
              child: SizedBox(
                width: 54,
                height: 28,
                child: CyberdeckSurface(
                  style: layered,
                  border: border,
                  fill: cyberdeckStateFill(
                    layered,
                    states,
                    rest: current ? c.fill : clear,
                    stated: fill,
                  ),
                  // Under the pointer or a press its box is outlined, as a
                  // button's; the chosen place keeps its block.
                  edge: current
                      ? layered.side?.color ?? c.fillEdge
                      : hovered || pressed
                      ? c.line
                      : clear,
                  width:
                      layered.side?.width ??
                      (current && c.brightness == Brightness.light
                          ? theme.stroke * 1.5
                          : theme.stroke),
                  foreground: current
                      ? c.onFill
                      : chosen
                      ? c.text
                      : layered.foregroundColor ?? c.textMuted,
                  duration: RawMotion.durationOf(
                    CyberdeckMotion.of(context, own: layered.motion).state,
                  ),
                  curve: RawMotion.curveOf(
                    CyberdeckMotion.of(context, own: layered.motion).state,
                  ),
                  builder: (context, fg) => CustomPaint(
                    foregroundPainter: current
                        ? CyberdeckSideNotchesPainter(
                            color: fg,
                            depth: 2.5,
                            height: 6,
                            inset: 1,
                          )
                        : mark,
                    child: Center(
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color: layered.iconColor ?? fg,
                        ),
                        child: chosen ? d.selectedIcon ?? d.icon : d.icon,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: CyberdeckSpacing.tight),
            cyberdeckText(
              context,
              d.label,
              caps: true,
              inherit: false,
              style: cyberdeckTextOf(
                cyberdeckLabelStyle(
                  context,
                  theme.textTheme.nav,
                ).copyWith(color: chosen ? c.text : c.textMuted),
                layered.textStyle,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// A place in the side column: a row 44 high, the current one a symmetric
// 4-corner cut cartridge with paired inward notches and bus traces plugging
// into both sidebar rails.
class _SideItem extends StatelessWidget {
  const _SideItem(this.d, this.states, this.chosen, this.style);

  final CyberdeckDestination d;
  final Set<WidgetState> states;
  final bool chosen;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final clear = c.background.withValues(alpha: 0);
    final mark = cyberdeckMarkOf(theme, chosen);
    final current = chosen && mark == null;
    final marked = cyberdeckMarkedFill(theme, mark != null, clear);
    final layered = RawStyleOf([
      d.style,
      style,
      theme.scaffoldStyle,
      theme.navigationStyle,
    ], states);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
      own: const RawCorners.all(RawCorner.small),
      cut: 8,
    );
    final fill = current
        ? c.fill
        : pressed
        ? Color.alphaBlend(c.text.withValues(alpha: 0.16), marked)
        : hovered
        ? Color.alphaBlend(c.text.withValues(alpha: 0.09), marked)
        : marked;
    final dir = Directionality.of(context);
    final showConnector = theme.effects.connectors && (chosen || hovered);
    final traceInk = chosen
        ? c.fillEdge
        : (hovered ? cyberdeckRailColor(c) : c.background.withValues(alpha: 0));
    return CustomPaint(
      foregroundPainter: showConnector
          ? _NavBridgePainter(
              color: traceInk,
              direction: dir,
              bridgeWidth: CyberdeckSpacing.regular,
              startStubWidth: CyberdeckSpacing.small,
            )
          : null,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: CyberdeckSpacing.small,
          end: CyberdeckSpacing.regular,
        ),
        child: CyberdeckPips(
          shown: states.contains(WidgetState.focused),
          color: c.focus,
          border: border,
          spec: CyberdeckPipSpec.cut(defaultCut),
          child: ConstrainedBox(
            constraints: cyberdeckConstraints(layered, minHeight: 44),
            child: CyberdeckSurface(
              style: layered,
              border: border,
              fill: cyberdeckStateFill(
                layered,
                states,
                rest: current ? c.fill : clear,
                stated: fill,
              ),
              edge: current && c.brightness == Brightness.light
                  ? layered.side?.color ?? c.fillEdge
                  : clear,
              width: current && c.brightness == Brightness.light
                  ? layered.side?.width ?? theme.stroke * 1.5
                  : 0,
              foreground: current
                  ? c.onFill
                  : chosen
                  ? c.text
                  : layered.foregroundColor ?? c.textMuted,
              duration: RawMotion.durationOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              curve: RawMotion.curveOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              builder: (context, fg) => CustomPaint(
                foregroundPainter: current
                    ? CyberdeckSideNotchesPainter(
                        color: fg,
                        depth: 3.0,
                        height: 7.0,
                        inset: 1.5,
                      )
                    : mark,
                child: Padding(
                  padding:
                      layered.padding(dir) ??
                      const EdgeInsets.symmetric(
                        horizontal: CyberdeckSpacing.medium,
                      ),
                  child: Row(
                    children: [
                      IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color: layered.iconColor ?? fg,
                        ),
                        child: chosen ? d.selectedIcon ?? d.icon : d.icon,
                      ),
                      const SizedBox(width: CyberdeckSpacing.medium),
                      Expanded(
                        child: cyberdeckText(
                          context,
                          d.label,
                          caps: true,
                          inherit: false,
                          style: cyberdeckTextOf(
                            cyberdeckLabelStyle(
                              context,
                              theme.textTheme.tab,
                            ).copyWith(color: current ? fg : c.text),
                            layered.textStyle,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
    );
  }
}

/// A page: its [topBar], its [body] inside the page margin (16 on a phone,
/// 24 on a tablet, 32 on a desktop), capped at [maxWidth] on its start edge
/// (pass `double.infinity` for a full-width dashboard or wide table),
/// scrolling over a cached HUD coordinate grid, and a [footer] of buttons at
/// its foot. On tablet and desktop, armored viewport corner brackets frame the
/// region; on phone, cards and data frames carry the single bracket system so
/// rows keep full width. When section headers, hero cards or data frames are
/// mounted, a vertical bus spine appears along the start edge (suppressed
/// automatically when none exist, or controlled via [showBus]).
///
/// ```dart
/// CyberdeckScreen(topBar: const CyberdeckAppBar(title: Text('Settings')), body: settings)
/// ```
class CyberdeckScreen extends StatefulWidget {
  /// A page.
  const CyberdeckScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.showHudFrame = true,
    this.showBus,
    this.maxWidth = pageWidth,
    this.scrollController,
    this.style,
  });

  /// The page's content.
  final Widget body;

  /// Its top bar.
  final Widget? topBar;

  /// Buttons at its foot (a form's Save).
  final Widget? footer;

  /// Whether the body scrolls.
  final bool scroll;

  /// Whether to paint the cached HUD coordinate grid, viewport corner brackets
  /// (tablet/desktop), and start-edge bus scope around the content region.
  final bool showHudFrame;

  /// Whether to show the start-edge vertical bus spine and node taps.
  /// When null (the default), shown automatically only when at least one
  /// section header, hero card, or data frame is mounted on the screen.
  final bool? showBus;

  /// The widest the body stands; pass `double.infinity` for full viewport width.
  final double maxWidth;

  /// The body's scroll controller.
  final ScrollController? scrollController;

  /// Overrides, over [CyberdeckThemeData.screenStyle]: `fill` is the page's
  /// background, `padding` the body's (inside the safe area), `edge` or `side`
  /// the rule over the [footer].
  ///
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize` and
  /// `fixedSize` don't apply: a screen fills its page, square to the window.
  ///
  /// Reads only `fill`, `edge`, `side` and `padding`.
  final CyberdeckStyle? style;

  /// The widest a page's content stands by default.
  static const double pageWidth = 1040;

  @override
  State<CyberdeckScreen> createState() => _CyberdeckScreenState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: pageWidth))
      ..add(FlagProperty('scroll', value: scroll, ifFalse: 'static'))
      ..add(
        FlagProperty(
          'showHudFrame',
          value: showHudFrame,
          ifFalse: 'noHudFrame',
        ),
      )
      ..add(DiagnosticsProperty<bool>('showBus', showBus, defaultValue: null));
  }
}

class _CyberdeckScreenState extends State<CyberdeckScreen> {
  final CyberdeckBusRegistry _busRegistry = CyberdeckBusRegistry();
  final GlobalKey _busViewportKey = GlobalKey();

  @override
  void dispose() {
    _busRegistry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final dir = Directionality.of(context);
    final phone = width < CyberdeckMetrics.tabletWidth;
    final margin = CyberdeckSpacing.pageMargin(width);
    final busInset = phone
        ? 4.0
        : width < CyberdeckMetrics.desktopWidth
        ? 8.0
        : 10.0;
    final grid = fx.grid;
    final showGrid =
        widget.showHudFrame &&
        grid.kind != CyberdeckGridKind.none &&
        grid.strength > 0;
    final showBrackets = widget.showHudFrame && !phone && fx.frameBrackets;
    final busAllowed =
        widget.showHudFrame && fx.connectors && widget.showBus != false;
    final frameVPad = showBrackets ? CyberdeckSpacing.regular : 0.0;
    final bar = widget.topBar;
    final foot = widget.footer;
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final maxSpan = widget.maxWidth.isFinite
        ? widget.maxWidth + 2 * margin
        : double.infinity;
    final layered = RawStyleOf([widget.style, theme.screenStyle], const {});
    final Widget page = Padding(
      padding:
          layered
              .padding(dir)
              ?.add(EdgeInsets.only(top: top, bottom: bottom)) ??
          EdgeInsets.fromLTRB(
            margin,
            (frameVPad > 0
                    ? CyberdeckSpacing.tight
                    : (bar == null
                          ? CyberdeckSpacing.large
                          : CyberdeckSpacing.medium)) +
                top,
            margin,
            (widget.scroll ? CyberdeckSpacing.huge : CyberdeckSpacing.large) +
                bottom,
          ),
      child: widget.body,
    );
    final Widget column = maxSpan.isFinite
        ? Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: widget.scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxSpan),
              child: page,
            ),
          )
        : page;
    Widget content = widget.scroll
        ? SingleChildScrollView(
            controller: widget.scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    if (widget.showHudFrame) {
      final framedContent = frameVPad > 0
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: frameVPad),
              child: content,
            )
          : content;
      final scopedContent = CyberdeckScreenBusScope(
        busOffset: margin - busInset,
        busColor: c.fillEdge,
        nodeColor: cyberdeckRailColor(c),
        registry: _busRegistry,
        enabled: busAllowed,
        scopeKey: _busViewportKey,
        startMargin: margin,
        child: KeyedSubtree(key: _busViewportKey, child: framedContent),
      );
      if (showGrid || showBrackets || busAllowed || grid.scanlines) {
        content = Stack(
          fit: StackFit.expand,
          children: [
            if (showGrid)
              Positioned.fill(
                child: CyberdeckCachedHudGrid(
                  kind: grid.kind,
                  gridColor: cyberdeckGridLineColor(c, grid.strength),
                  nodeColor: cyberdeckGridNodeColor(c),
                  openBayRuleColor: c.rule,
                  openBayReticleColor: c.edge.withValues(alpha: 0.45),
                  accentColor: c.fillEdge,
                  direction: dir,
                  cell: grid.pitch ?? (phone ? 40 : 48),
                  contentSpan: maxSpan,
                  showNodes: grid.nodes,
                  showOpenBay: grid.bay,
                  showRuler: fx.rulerTicks,
                ),
              ),
            // Scanlines run over the ground and its grid, under the parts:
            // across the words they would stripe them.
            if (grid.scanlines && widget.showHudFrame)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: CyberdeckScanlinesPainter(
                        color: c.text.withValues(
                          alpha: c.brightness == Brightness.dark ? 0.06 : 0.05,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            scopedContent,
            if (showBrackets || busAllowed)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: CyberdeckViewportFramePainter(
                        bracketColor: c.fillEdge,
                        busColor: c.fillEdge.withValues(alpha: 0.42),
                        ruleColor: c.rule,
                        tickColor: c.edge.withValues(alpha: 0.55),
                        direction: dir,
                        busInset: busInset,
                        bracketArm: phone ? 16 : 20,
                        showBrackets: showBrackets,
                        showBusOverride: fx.connectors ? widget.showBus : false,
                        registry: _busRegistry,
                        showTicks: fx.rulerTicks,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      } else {
        content = scopedContent;
      }
    }
    return ColoredBox(
      color: layered.backgroundColor ?? c.background,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?bar,
            Expanded(child: content),
            if (foot != null)
              RawToasterKeepClear(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(
                      top:
                          layered.side ??
                          BorderSide(
                            color: layered.sideColor ?? c.rule,
                            width: CyberdeckMetrics.ruleWidth,
                          ),
                    ),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxSpan),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          margin,
                          CyberdeckSpacing.medium,
                          margin,
                          CyberdeckSpacing.medium + media.padding.bottom,
                        ),
                        child: width >= CyberdeckMetrics.tabletWidth
                            ? Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: foot,
                              )
                            : foot,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tabs on a 2 px rule of the fill text colour, the chosen one a block of the fill
/// text colour with its top corners cut, sliding to a new tab in 110 ms. One Tab
/// stop; the arrows choose. Built on ui_core's `RawTabBar`. Reads
/// [CyberdeckThemeData.tabBarStyle] (`fill` for the block and the rule).
///
/// ```dart
/// CyberdeckTabBar(tabs: const [Text('Reading'), Text('To read'), Text('Done')], selectedIndex: tab, onChanged: (i) => setState(() => tab = i))
/// ```
class CyberdeckTabBar extends StatefulWidget {
  /// Tabs reading [tabs].
  const CyberdeckTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The tabs' names: a [Text] is set in condensed capitals; any other
  /// widget is laid out as given. A screen reader hears a [Text]'s words.
  final List<Widget> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab chosen; null turns the tabs off.
  final ValueChanged<int>? onChanged;

  /// The tab bar's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.tabBarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  State<CyberdeckTabBar> createState() => _CyberdeckTabBarState();
}

class _CyberdeckTabBarState extends State<CyberdeckTabBar>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();
  static const double _cueWidth = 44;
  bool _canScrollStart = false;
  bool _canScrollEnd = false;

  RawTabController _make() => RawTabController(
    motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
    length: widget.tabs.length,
    vsync: this,
  )..index = widget.selectedIndex.clamp(0, widget.tabs.length - 1);

  void _updateScrollCues(ScrollMetrics metrics) {
    final before = metrics.extentBefore > 2;
    final after = metrics.extentAfter > 2;
    if (before != _canScrollStart || after != _canScrollEnd) {
      setState(() {
        _canScrollStart = before;
        _canScrollEnd = after;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  void _changed() {
    if (_controller.index != widget.selectedIndex) {
      widget.onChanged?.call(_controller.index);
    }
  }

  @override
  void didUpdateWidget(CyberdeckTabBar old) {
    super.didUpdateWidget(old);
    if (old.tabs.length != widget.tabs.length) {
      _controller
        ..removeListener(_changed)
        ..dispose();
      _controller = _make()..addListener(_changed);
    } else if (_controller.index != widget.selectedIndex) {
      if (RawMotion.durationOf(CyberdeckMotion.of(context).strip) ==
          Duration.zero) {
        _controller.index = widget.selectedIndex;
      } else {
        _controller.animateTo(widget.selectedIndex);
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [widget.style, theme.tabBarStyle],
      {if (widget.onChanged == null) WidgetState.disabled},
    );
    final night = c.brightness == Brightness.dark;
    final rule = layered.backgroundColor ?? (night ? c.fill : c.fillEdge);
    final enabled = widget.onChanged != null;
    final dir = Directionality.of(context);
    final rtl = dir == TextDirection.rtl;
    Widget cue({required bool end}) => PositionedDirectional(
      top: 0,
      bottom: 0,
      start: end ? null : 0,
      end: end ? 0 : null,
      child: IgnorePointer(
        child: Container(
          key: end ? const ValueKey('deck_tab_scroll_end_cue') : null,
          width: _cueWidth,
          padding: EdgeInsetsDirectional.only(
            start: end ? 0 : CyberdeckSpacing.tight,
            end: end ? CyberdeckSpacing.tight : 0,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: (end != rtl)
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              end: (end != rtl) ? Alignment.centerRight : Alignment.centerLeft,
              stops: const [0.0, 0.52, 1.0],
              colors: [
                c.background.withValues(alpha: 0),
                c.background,
                c.background,
              ],
            ),
          ),
          alignment: end
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: cyberdeckGlyph(
            context,
            end ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
            size: 16,
            color: c.fillEdge,
          ),
        ),
      ),
    );
    return CustomPaint(
      foregroundPainter: CyberdeckRuleTrackPainter(
        color: cyberdeckStateEdge(layered, rule),
        subColor: c.edge.withValues(alpha: 0.55),
        direction: dir,
        ruleWidth: layered.side?.width ?? CyberdeckMetrics.ruleWidth,
        showTicks: theme.effects.rulerTicks,
        endDiamond: theme.effects.rulerTicks,
      ),
      child: Padding(
        // Keep the rule well clear below the tab focus marks.
        padding: const EdgeInsets.only(
          bottom: CyberdeckMetrics.ruleWidth + CyberdeckSpacing.small,
        ),
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            NotificationListener<ScrollMetricsNotification>(
              onNotification: (n) {
                if (n.metrics.axis == Axis.horizontal) {
                  _updateScrollCues(n.metrics);
                }
                return false;
              },
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.axis == Axis.horizontal) {
                    _updateScrollCues(n.metrics);
                  }
                  return false;
                },
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: RawTabBar(
                    controller: _controller,
                    semanticLabel: widget.semanticLabel,
                    isScrollable: true,
                    scrollInsets: const EdgeInsets.symmetric(
                      horizontal: _cueWidth,
                    ),
                    tabs: [
                      for (final t in widget.tabs)
                        RawTab(
                          label: cyberdeckSemanticLabelOf(t) ?? '',
                          labelWidget: t,
                          enabled: enabled,
                        ),
                    ],
                    tabBuilder: (context, tab, details) {
                      final gap = CyberdeckPipSpec.tab.gap;
                      return Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          details.index == 0 ? gap.dx : 0,
                          gap.dy,
                          details.index == details.count - 1
                              ? gap.dx
                              : CyberdeckSpacing.medium,
                          gap.dy,
                        ),
                        child: CyberdeckTabSurface(
                          label: widget.tabs[details.index],
                          states: details.states,
                          selected: details.index == _controller.index,
                          style: widget.style,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (_canScrollStart) cue(end: false),
            if (_canScrollEnd) cue(end: true),
          ],
        ),
      ),
    );
  }
}

/// One tab's surface in [states], chosen when [selected]: its [label] in
/// condensed capitals, the chosen one marked as
/// [CyberdeckThemeData.selection] says (by default a block of the fill text colour
/// with its top corners cut). For a strip of tabs of your own; [CyberdeckTabBar] draws
/// its tabs with it.
///
/// ```dart
/// CyberdeckTabSurface(label: const Text('Notes'), states: states, selected: true)
/// ```
class CyberdeckTabSurface extends StatelessWidget {
  /// A tab reading [label].
  const CyberdeckTabSurface({
    super.key,
    required this.label,
    required this.states,
    this.selected = false,
    this.style,
  });

  /// The tab's name: a [Text] is set in condensed capitals; any other widget
  /// is laid out as given.
  final Widget label;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Whether it is the chosen tab.
  final bool selected;

  /// Overrides, over [CyberdeckThemeData.tabBarStyle]: `fill` is the chosen
  /// block, `foreground` the text at rest, `edge` or `side` the outline at
  /// rest, with `overlay`, `padding`, `minimumSize` and `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  static const _tabCorners = RawCorners.only(
    topStart: RawCorner.small,
    topEnd: RawCorner.small,
  );

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tabBarStyle], states);
    final border = cyberdeckCut(
      theme,
      RawCorner.small,
      cut: 6,
      own: _tabCorners,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    ).border;
    final off = states.contains(WidgetState.disabled);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final block = layered.backgroundColor ?? c.fill;
    final mark = cyberdeckMarkOf(theme, this.selected);
    final selected = this.selected && mark == null;
    final fg = off
        ? c.textFaint
        : selected
        ? c.onFill
        : pressed
        ? c.lineText
        : hovered || this.selected
        ? c.text
        : layered.foregroundColor ?? c.textMuted;
    final unmarked = cyberdeckMarkedFill(
      theme,
      mark != null,
      c.text.withValues(alpha: 0),
    );
    final rest = hovered ? c.surface : unmarked;
    final night = c.brightness == Brightness.dark;
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      border: border,
      spec: CyberdeckPipSpec.tab,
      child: ConstrainedBox(
        constraints: cyberdeckConstraints(
          layered,
          minHeight: CyberdeckMetrics.tabHeight,
        ),
        child: CyberdeckSurface(
          style: layered,
          border: border,
          fill: selected
              ? (off ? c.disabled : block)
              : cyberdeckStateFill(
                  layered,
                  states,
                  rest: unmarked,
                  stated: rest,
                ),
          edge: cyberdeckStateEdge(
            layered,
            selected
                ? (night ? c.text.withValues(alpha: 0) : c.fillEdge)
                : hovered
                ? c.line
                : c.edge,
          ),
          width:
              layered.side?.width ??
              (selected ? (night ? 0 : theme.stroke * 1.5) : theme.stroke),
          foreground: fg,
          duration: RawMotion.durationOf(
            CyberdeckMotion.of(context, own: layered.motion).strip,
          ),
          curve: RawMotion.curveOf(
            CyberdeckMotion.of(context, own: layered.motion).strip,
          ),
          builder: (context, fg) => CustomPaint(
            foregroundPainter: mark,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.medium,
                    vertical: CyberdeckSpacing.small,
                  ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: CyberdeckLabel(
                  caps: false,
                  iconColor: layered.iconColor,
                  color: fg,
                  style: cyberdeckTextOf(
                    theme.textTheme.tab,
                    layered.textStyle,
                  ),
                  icon: ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size.square(6),
                      painter: _TabDiamondPainter(
                        filled: this.selected,
                        color: this.selected ? fg : (hovered ? c.line : c.edge),
                      ),
                    ),
                  ),
                  gap: 6,
                  child: Directionality(
                    textDirection: RawTabBar.labelDirectionOf(
                      context,
                      cyberdeckSemanticLabelOf(label),
                    ),
                    child: cyberdeckCaps(context, label),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MastheadBarPainter extends CustomPainter {
  const _MastheadBarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const cut = 2.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, cut)
        ..lineTo(cut, 0)
        ..lineTo(size.width - cut, 0)
        ..lineTo(size.width, cut)
        ..lineTo(size.width, size.height - cut)
        ..lineTo(size.width - cut, size.height)
        ..lineTo(cut, size.height)
        ..lineTo(0, size.height - cut)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_MastheadBarPainter old) => old.color != color;
}

class _SidebarRailPainter extends CustomPainter {
  const _SidebarRailPainter({
    required this.ruleColor,
    required this.tickColor,
    required this.accentColor,
    required this.direction,
    this.showTicks = true,
    this.showBrackets = true,
  });

  final Color ruleColor;
  final Color tickColor;
  final Color accentColor;
  final TextDirection direction;
  final bool showTicks;
  final bool showBrackets;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    final x = rtl ? 0.5 : size.width - 0.5;
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = ruleColor
        ..strokeWidth = 1.5,
    );
    if (showTicks) {
      final tickPaint = Paint()..color = tickColor;
      for (var y = 24.0; y < size.height - 24; y += 28) {
        canvas.drawRect(
          Rect.fromLTWH(rtl ? 1.5 : size.width - 5.5, y, 4, 1),
          tickPaint,
        );
      }
    }
    if (!showBrackets) return;
    // Bottom-start armored corner bracket + calibrated footer datum line
    final bp = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.square;
    final sx = rtl ? size.width - 8 : 8.0;
    final b = size.height - 8;
    if (!rtl) {
      canvas.drawPath(
        Path()
          ..moveTo(sx, b - 14)
          ..lineTo(sx, b)
          ..lineTo(sx + 14, b),
        bp,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(sx, b - 14)
          ..lineTo(sx, b)
          ..lineTo(sx - 14, b),
        bp,
      );
    }
    if (size.width > 80) {
      canvas.drawRect(
        Rect.fromLTRB(16, size.height - 26, size.width - 16, size.height - 25),
        Paint()..color = ruleColor,
      );
      paintCyberdeckDiamond(
        canvas,
        Offset(rtl ? 16 : size.width - 16, size.height - 25.5),
        2.8,
        Paint()..color = accentColor,
      );
    }
  }

  @override
  bool shouldRepaint(_SidebarRailPainter old) =>
      old.ruleColor != ruleColor ||
      old.tickColor != tickColor ||
      old.accentColor != accentColor ||
      old.direction != direction ||
      old.showTicks != showTicks ||
      old.showBrackets != showBrackets;
}

class _DockTopRailPainter extends CustomPainter {
  const _DockTopRailPainter({
    required this.ruleColor,
    required this.accentColor,
    required this.partnerColor,
    this.showAccents = true,
  });

  final Color ruleColor;
  final Color accentColor;
  final Color partnerColor;
  final bool showAccents;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, CyberdeckMetrics.ruleWidth),
      Paint()..color = ruleColor,
    );
    if (!showAccents) return;
    // Symmetric outer corner accent bars + end diamonds anchoring the dock
    final barW = size.width < 320 ? 20.0 : 32.0;
    final ap = Paint()..color = accentColor;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, barW, 3), ap)
      ..drawRect(Rect.fromLTWH(size.width - barW, 0, barW, 3), ap);
    final dp = Paint()..color = partnerColor;
    paintCyberdeckDiamond(canvas, Offset(barW + 7, 1.5), 2.5, dp);
    paintCyberdeckDiamond(canvas, Offset(size.width - barW - 7, 1.5), 2.5, dp);
  }

  @override
  bool shouldRepaint(_DockTopRailPainter old) =>
      old.ruleColor != ruleColor ||
      old.accentColor != accentColor ||
      old.partnerColor != partnerColor ||
      old.showAccents != showAccents;
}

class _NavBridgePainter extends CustomPainter {
  const _NavBridgePainter({
    required this.color,
    required this.direction,
    required this.bridgeWidth,
    this.startStubWidth = 0,
  });

  final Color color;
  final TextDirection direction;
  final double bridgeWidth;
  final double startStubWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final rtl = direction == TextDirection.rtl;
    final cy = size.height / 2;
    final startX = rtl ? bridgeWidth : size.width - bridgeWidth;
    final edgeX = rtl ? 0.0 : size.width;
    // Clean straight connecting trace from the selected plate's notch flush
    // into the sidebar/page frame edge (no junction dot).
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(startX, cy), Offset(edgeX, cy), paint);
    if (startStubWidth > 0) {
      final stubA = rtl ? size.width : 0.0;
      final stubB = rtl ? size.width - startStubWidth : startStubWidth;
      canvas.drawLine(Offset(stubA, cy), Offset(stubB, cy), paint);
    }
  }

  @override
  bool shouldRepaint(_NavBridgePainter old) =>
      old.color != color ||
      old.direction != direction ||
      old.bridgeWidth != bridgeWidth ||
      old.startStubWidth != startStubWidth;
}

class _TabDiamondPainter extends CustomPainter {
  const _TabDiamondPainter({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintCyberdeckDiamond(
      canvas,
      Offset(size.width / 2, size.height / 2),
      filled ? 2.8 : 2.5,
      Paint()
        ..color = color
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_TabDiamondPainter old) =>
      old.filled != filled || old.color != color;
}
