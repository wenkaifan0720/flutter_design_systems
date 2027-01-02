/// Pages and navigation: [CyberdeckAppBar], [CyberdeckScaffold], [CyberdeckScreen] and [CyberdeckTabBar].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show CyberdeckButtonGroup, CyberdeckSplitButton;
import 'button.dart';
import 'overlays.dart' show CyberdeckTooltip;
import 'cut.dart';
import 'label.dart';
import 'lists.dart';
import 'theme.dart';

/// A value with its label, for a [CyberdeckStatusStrip] or a [CyberdeckAppBar].
///
/// ```dart
/// const CyberdeckReadout(label: Text('Index'), value: Text('SH-0042'))
/// ```
@immutable
class CyberdeckReadout with Diagnosticable {
  /// The [value] of [label].
  const CyberdeckReadout({
    required this.label,
    required this.value,
    this.tone = CyberdeckTagTone.neutral,
  });

  /// The label. A [Text] is written in capitals.
  final Widget label;

  /// The value.
  final Widget value;

  /// What it means; it decides the colour.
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

/// A row of values with their labels, which wraps. What doesn't fit is cut off.
///
/// ```dart
/// const CyberdeckStatusStrip(items: [CyberdeckReadout(label: Text('Folder'), value: Text('Notes')), CyberdeckReadout(label: Text('Items'), value: Text('14'))])
/// ```
class CyberdeckStatusStrip extends StatelessWidget {
  /// A row of [items].
  const CyberdeckStatusStrip({super.key, required this.items, this.style});

  /// The values.
  final List<CyberdeckReadout> items;

  /// The style of the boxes, over [CyberdeckThemeData.statusStripStyle]. `textStyle` is for the values. Doesn't use
  /// `foregroundColor`.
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
                          theme.textTheme.caption.copyWith(color: c.textMuted),
                        ),
                        child: _readoutText(cyberdeckCaps(context, item.label)),
                      ),
                      gap: const SizedBox(width: CyberdeckSpacing.tight),
                      value: _readoutText(
                        item.value,
                        cyberdeckTextOf(
                          theme.textTheme.mono.copyWith(
                            // As large as its name.
                            fontSize: theme.textTheme.caption.fontSize,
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
                          theme.textTheme.caption.copyWith(color: keyInk),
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
                            // As large as its name.
                            fontSize: theme.textTheme.caption.fontSize,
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

/// The space above the row of a wide app bar, and the height of that row. A side column puts its header at the same
/// height.
const double _barTopWide = 14;
const double _barRowWithKeys = 44;

// Whether [key] is drawn out to its own edge, as a key with words is: at the
// bar's end it stands on the page's margin. A sign alone, and words without a
// ground, keep clear room round themselves, which stands in the margin.
bool _reachesItsEdge(Widget key) => switch (key) {
  CyberdeckButton(:final isDrawnRound) => isDrawnRound,
  CyberdeckButtonGroup() || CyberdeckSplitButton() => true,
  CyberdeckTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page, with its title, a back button and other buttons.
///
/// ```dart
/// CyberdeckAppBar(title: const Text('Settings'), onBack: () => Navigator.pop(context))
/// ```
class CyberdeckAppBar extends StatelessWidget {
  /// A bar with [title].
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

  /// The title. A [Text] is written in capitals.
  final Widget title;

  /// What is at the start in place of the back button, such as a menu button or a logo.
  final Widget? leading;

  /// A line below the title.
  final Widget? subtitle;

  /// Values below the title, as a [CyberdeckStatusStrip].
  final List<CyberdeckReadout> readouts;

  /// Called when the back button is pressed; null shows none.
  final VoidCallback? onBack;

  /// The name of the back button for a screen reader; null takes [RawWidgetsLocalizations.backButtonTooltip], in the
  /// app's language.
  final String? backLabel;

  /// The buttons at the end.
  final List<Widget> actions;

  /// Its style, over [CyberdeckThemeData.appBarStyle]: `sideColor` or `side` is the line below it, and
  /// `foregroundColor` and `textStyle` are for the title. Doesn't use `shape`, `borderRadius` and `corners`.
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
    // The bar before the title is as tall as its letters, at any text size.
    final letters = words.fontSize ?? 1;
    final grown = MediaQuery.textScalerOf(context).scale(letters) / letters;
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
              top: media.padding.top,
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
                  (layered
                              .padding(dir)
                              ?.add(EdgeInsets.only(top: media.padding.top)) ??
                          EdgeInsetsDirectional.only(
                            start: onBack == null && leading == null
                                ? margin
                                : margin - 8,
                            end:
                                actions.isEmpty || _reachesItsEdge(actions.last)
                                ? margin
                                : margin - 8,
                            top: media.padding.top + (wide ? _barTopWide : 10),
                            bottom: wide ? _barTopWide : 12,
                          ))
                      .add(_ScreenColumn.insetOf(context)),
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
                            size: Size(6, wide ? 30 : 24) * grown,
                            painter: _MastheadBarPainter(
                              night ? c.fill : c.fillEdge,
                            ),
                          ),
                        ),
                        SizedBox(width: CyberdeckSpacing.small * grown),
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

/// A main page of the app in a [CyberdeckScaffold], with its icon and its name.
///
/// ```dart
/// const CyberdeckDestination(icon: Icon(LucideIcons.library), label: Text('Books'))
/// ```
@immutable
class CyberdeckDestination {
  /// A page called [label].
  const CyberdeckDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.semanticLabel,
    this.key,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// The icon while the page is chosen; null takes [icon].
  final Widget? selectedIcon;

  /// The name. A [Text] is written in capitals.
  final Widget label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// A key for its button, to find it in a test.
  final Key? key;

  /// Its style, over [CyberdeckScaffold.style], [CyberdeckThemeData.scaffoldStyle] and
  /// [CyberdeckThemeData.navigationStyle]. Doesn't use `backgroundColor` and `sideColor`. Also uses `iconColor`,
  /// `overlayColor`, `iconSize`, `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;
}

/// The frame of an app with its main pages: a bar at the bottom of a phone, a narrow column from 600 wide, and a wide
/// one from 1024.
///
/// [CyberdeckScaffold.branches] lets each main page keep the pages that were opened from it.
///
/// ```dart
/// CyberdeckScaffold(destinations: places, selectedIndex: at, onDestinationSelected: go, body: page)
/// ```
class CyberdeckScaffold extends StatelessWidget {
  /// An app frame around [body].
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

  /// An app frame in which every page in [branches] has its own navigator.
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

  /// What the navigation is in a window that is [width] wide.
  static RawNavigationMode modeFor(double width) =>
      width < CyberdeckMetrics.tabletWidth
      ? RawNavigationMode.bar
      : width < CyberdeckMetrics.desktopWidth
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The main pages.
  final List<CyberdeckDestination> destinations;

  /// The index of the current page.
  final int selectedIndex;

  /// Called with the index of the chosen page.
  final ValueChanged<int> onDestinationSelected;

  /// The current page; null for [CyberdeckScaffold.branches].
  final Widget? body;

  /// Builds the first page of each destination; null with a [body].
  final List<WidgetBuilder>? branches;

  /// The keys of the navigators, one for each destination; null creates them. Give them to reach the pages of a
  /// destination, for example to go back to its first page:
  ///
  /// ```dart
  /// final keys = [for (final _ in places) GlobalKey<NavigatorState>()];
  /// // CyberdeckScaffold.branches(navigatorKeys: keys, ...)
  /// keys[0].currentState!.popUntil((route) => route.isFirst);
  /// ```
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Whether a phone's bar is hidden while a page is open above the first one.
  final bool hideBarOnPush;

  /// What is at the top of the wide column, such as the app's name. A [Text] is written in capitals.
  final Widget? header;

  /// The main button, above the pages in the narrow column and below the [header] in the wide one.
  final Widget? action;

  /// What is at the bottom of the wide column.
  final Widget? sideFooter;

  /// Whether a phone's bar is shown.
  final bool showNavigation;

  /// Which navigation is shown at a width.
  final RawNavigationModeForWidth modeForWidth;

  /// The style of the navigation, over [CyberdeckThemeData.scaffoldStyle] and [CyberdeckThemeData.navigationStyle].
  /// `backgroundColor` is that of the bar and the columns; the rest is for every page's button. Doesn't use
  /// `sideColor`. Also uses `iconColor`, `overlayColor`, `iconSize`, `depth`, `shadows`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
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
              top: media.padding.top,
              crownLength: 48,
              showCrowns: fx.frameBrackets,
            ),
            child: RawNavigationSafeArea(
              child: SizedBox(
                width: 88,
                // In a low window, as a phone held sideways, the places scroll.
                child: PrimaryScrollController.none(
                  child: RawScrollingBody(
                    expand: true,
                    minChildHeight: 64,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: media.padding.top + CyberdeckSpacing.regular,
                        bottom: media.padding.bottom,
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
              top: media.padding.top,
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
              showFootLine: sideFooter == null,
            ),
            child: RawNavigationSafeArea(
              child: SizedBox(
                width: 256,
                // In a low window the places scroll between what is above and below.
                child: PrimaryScrollController.none(
                  child: RawScrollingBody(
                    expand: true,
                    minChildHeight: 96,
                    padding: EdgeInsetsDirectional.fromSTEB(
                      CyberdeckSpacing.regular,
                      // A name at the head starts where an app bar's row does.
                      media.padding.top +
                          (header != null
                              ? _barTopWide
                              : CyberdeckSpacing.large),
                      0,
                      CyberdeckSpacing.regular + media.padding.bottom,
                    ),
                    top: header == null && action == null
                        ? null
                        : Column(
                            mainAxisSize: MainAxisSize.min,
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
                                      alignment:
                                          AlignmentDirectional.centerStart,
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
                            ],
                          ),
                    bottom: sideFooter == null
                        ? null
                        : Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: CyberdeckSpacing.regular,
                            ),
                            child: sideFooter!,
                          ),
                    child: details.group(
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
                  ),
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
                  // Pressed, its box is outlined, as a button's; the chosen
                  // place keeps its block. A mouse draws none.
                  edge: current
                      ? layered.side?.color ?? c.fillEdge
                      : pressed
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
                ).copyWith(color: chosen || hovered ? c.text : c.textMuted),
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

// What a [CyberdeckScreen] leaves free on either side of its column, told to
// the bar over it, so that its title and its keys stand on the same one.
class _ScreenColumn extends InheritedWidget {
  const _ScreenColumn({required this.inset, required super.child});

  final EdgeInsetsDirectional inset;

  static EdgeInsetsDirectional insetOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ScreenColumn>()?.inset ??
      EdgeInsetsDirectional.zero;

  @override
  bool updateShouldNotify(_ScreenColumn old) => old.inset != inset;
}

/// A page with a [topBar], a [body] that scrolls and a [footer] for buttons. The content is at most [maxWidth] wide;
/// pass `double.infinity` for a page that needs the whole window.
///
/// Behind it is the grid of Cyberpunk, and a line at the start connects its sections.
///
/// ```dart
/// CyberdeckScreen(topBar: const CyberdeckAppBar(title: Text('Settings')), body: settings)
/// ```
class CyberdeckScreen extends StatefulWidget {
  /// A page with [body].
  const CyberdeckScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.showHudFrame = true,
    this.showBus,
    this.maxWidth = pageWidth,
    this.alignment = Alignment.topCenter,
    this.scrollController,
    this.style,
  });

  /// The content.
  final Widget body;

  /// The bar at the top.
  final Widget? topBar;

  /// Buttons at the bottom. A single one fills the width on a phone.
  final Widget? footer;

  /// Whether the content scrolls.
  final bool scroll;

  /// Whether there is the grid, with a frame around the page.
  final bool showHudFrame;

  /// Whether there is the line at the start. Null shows it when at least two sections, cards or frames connect to it.
  final bool? showBus;

  /// The largest width of the content; `double.infinity` for the whole window.
  final double maxWidth;

  /// Where the content is in a wider window.
  final AlignmentGeometry alignment;

  /// The scroll controller of the content.
  final ScrollController? scrollController;

  /// Its style, over [CyberdeckThemeData.screenStyle]: `padding` is around the content, and `sideColor` or `side` is
  /// the line above the [footer]. Doesn't use `foregroundColor`, `shape`, `borderRadius`, `corners`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  /// The largest width of a page's content by default.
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
  Widget build(BuildContext context) => widget.maxWidth.isFinite
      ? LayoutBuilder(
          builder: (context, room) => _build(context, room.maxWidth),
        )
      : _build(context, 0);

  Widget _build(BuildContext context, double room) {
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
    // What the column leaves free before it and after it.
    final free = maxSpan.isFinite ? math.max(0.0, room - maxSpan) : 0.0;
    final x = widget.alignment.resolve(dir).x;
    final before = free * (1 + (dir == TextDirection.ltr ? x : -x)) / 2;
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
            alignment: widget.alignment,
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
      // There at all widths, so that the page keeps its state when the frame
      // goes, as on a tablet that is turned.
      final framedContent = Padding(
        padding: EdgeInsets.symmetric(vertical: frameVPad),
        child: content,
      );
      final scopedContent = CyberdeckScreenBusScope(
        busOffset: margin - busInset,
        busColor: c.fillEdge,
        nodeColor: cyberdeckRailColor(c),
        registry: _busRegistry,
        enabled: busAllowed,
        scopeKey: _busViewportKey,
        startMargin: margin + before,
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
                  contentStart: before,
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
                        contentStart: before,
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
    return RawStatusBarScrollToTop(
      child: ColoredBox(
        color: layered.backgroundColor ?? c.background,
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (bar != null)
                _ScreenColumn(
                  inset: EdgeInsetsDirectional.only(
                    start: before,
                    end: free - before,
                  ),
                  child: bar,
                ),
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
                      alignment: widget.alignment,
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
                              // On a phone the one act is as wide as the page.
                              : SizedBox(width: double.infinity, child: foot),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tabs, for a few views of the same thing. With a keyboard, the arrow keys change them.
///
/// ```dart
/// CyberdeckTabBar(tabs: const [Text('Reading'), Text('To read'), Text('Done')], selectedIndex: tab, onChanged: (i) => setState(() => tab = i))
/// ```
class CyberdeckTabBar extends StatefulWidget {
  /// Tabs called [tabs].
  const CyberdeckTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The labels. A [Text] is written in capitals.
  final List<Widget> tabs;

  /// The index of the chosen tab.
  final int selectedIndex;

  /// Called with the index of the new tab; null disables them.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.tabBarStyle]: `backgroundColor` is that of the chosen tab and of the line.
  /// Also uses `iconColor`, `overlayColor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
    // A scroll can end while the strip is laid out, as when its tabs go in the
    // middle of a fling: no build may be asked for then, and the notice of its
    // new size, which follows, says the same.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      return;
    }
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
            gradient: RawLinearGradient(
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

/// Only the drawing of a tab, for tabs of your own.
///
/// ```dart
/// CyberdeckTabSurface(label: const Text('Notes'), states: states, selected: true)
/// ```
class CyberdeckTabSurface extends StatelessWidget {
  /// A tab called [label].
  const CyberdeckTabSurface({
    super.key,
    required this.label,
    required this.states,
    this.selected = false,
    this.style,
  });

  /// The label. A [Text] is written in capitals.
  final Widget label;

  /// The states it is drawn in.
  final Set<WidgetState> states;

  /// Whether it is the chosen tab.
  final bool selected;

  /// Its style, over [CyberdeckThemeData.tabBarStyle]: `backgroundColor` is that of the chosen tab, `foregroundColor`,
  /// `sideColor` and `side` are for the others. Also uses `iconColor`, `overlayColor`, `depth`, `shadows`, `motion`,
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
    // Under a mouse its name takes full ink, with nothing laid under it.
    final rest = pressed ? c.surface : unmarked;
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
                : pressed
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
                        color: this.selected ? fg : (pressed ? c.line : c.edge),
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
    this.showFootLine = true,
  });

  final Color ruleColor;
  final Color tickColor;
  final Color accentColor;
  final TextDirection direction;
  final bool showTicks;
  final bool showBrackets;

  /// Whether there is a line at the bottom: with a footer it would cross it.
  final bool showFootLine;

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
    if (showFootLine && size.width > 80) {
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
      old.showBrackets != showBrackets ||
      old.showFootLine != showFootLine;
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
