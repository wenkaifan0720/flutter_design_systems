import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'glide_row.dart';

/// A tab of an [AntTabs].
///
/// {@category Navigation}
@immutable
class AntTab {
  /// A tab with [label].
  const AntTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  });

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// What is after the label, such as a number.
  final Widget? badge;

  /// Whether it can be selected.
  final bool enabled;
}

/// How [AntTabs] look on a desktop.
///
/// {@category Navigation}
enum AntTabsType {
  /// Labels with a line below the selected one.
  line,

  /// Labels in boxes that touch the content below them.
  card,
}

/// Tabs to switch between the contents of a page.
///
/// They scroll when they don't fit; on a desktop a button then lists all of
/// them. On a phone they share the width.
///
/// ```dart
/// AntTabs(
///   tabs: const [AntTab(label: 'Tasks'), AntTab(label: 'Files')],
///   selectedIndex: tab,
///   onChanged: (index) => setState(() => tab = index),
/// )
/// ```
///
/// {@category Navigation}
class AntTabs extends StatefulWidget {
  /// A row of [tabs].
  const AntTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.type = AntTabsType.line,
    this.size = AntSize.middle,
    this.centered = false,
    this.extra,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<AntTab> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onChanged;

  /// How they look on a desktop.
  final AntTabsType type;

  /// The size on a desktop.
  final AntSize size;

  /// Whether they are in the middle of the row instead of at the start.
  final bool centered;

  /// What is at the end of the row, such as a button.
  final Widget? extra;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Their style, over [AntThemeData.tabsStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle`, `iconColor`, `iconSize`,
  /// `sideColor`, the colour of the line below the selected tab, and
  /// `mouseCursor`.
  final AntStyle? style;

  @override
  State<AntTabs> createState() => _AntTabsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('tabs', tabs.length))
      ..add(EnumProperty<AntTabsType>('type', type))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntTabsState extends State<AntTabs> {
  final ScrollController _scroll = ScrollController();
  List<GlobalKey> _keys = [];
  bool _overflows = false;

  @override
  void initState() {
    super.initState();
    _reveal(jump: true);
  }

  @override
  void didUpdateWidget(AntTabs old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex) _reveal();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Brings the tab that shows to the middle of a row that scrolls.
  void _reveal({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (widget.selectedIndex >= _keys.length) return;
      final box = _keys[widget.selectedIndex].currentContext
          ?.findRenderObject();
      if (box == null || _scroll.position.maxScrollExtent <= 0) return;
      final to = RenderAbstractViewport.of(box)
          .getOffsetToReveal(box, 0.5)
          .offset
          .clamp(0.0, _scroll.position.maxScrollExtent);
      if (jump || rawReduceMotionOf(context)) {
        _scroll.jumpTo(to);
      } else {
        _scroll.animateTo(to, duration: antSlow, curve: Curves.ease);
      }
    });
  }

  bool _measured(ScrollMetricsNotification note) {
    final overflows = note.metrics.maxScrollExtent > 0.5;
    if (overflows != _overflows) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _overflows = overflows);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    if (_keys.length != tabs.length) {
      _keys = [for (final _ in tabs) GlobalKey()];
    }
    final layers = [widget.style, AntTheme.of(context).tabsStyle];
    final part = AntPart(context, layers, const {
      WidgetState.selected,
    }, size: widget.size);
    final c = part.colors;
    final phone = part.isMobile;
    final cards = !phone && widget.type == AntTabsType.card;
    final change = widget.onChanged;
    final ink = part.look.sideColor ?? c.primary.base;
    Widget row(double least) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: least),
      child: Align(
        alignment: widget.centered
            ? Alignment.center
            : AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: AntGlideRow(
          index: widget.selectedIndex,
          fill: phone ? least : 0,
          inset: phone ? 12 : 0,
          curve: Curves.ease,
          springs: phone,
          gap: phone
              ? 0
              : cards
              ? 2
              : part.metrics.xl,
          piece: cards
              ? const SizedBox.shrink()
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    height: 2,
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(phone ? 1 : 0),
                      ),
                    ),
                  ),
                ),
          children: [
            for (final (i, tab) in tabs.indexed)
              KeyedSubtree(
                key: _keys[i],
                child: _Tab(
                  index: i,
                  tab: tab,
                  chosen: i == widget.selectedIndex,
                  enabled: change != null && tab.enabled,
                  layers: layers,
                  size: widget.size,
                  card: cards,
                ),
              ),
          ],
        ),
      ),
    );
    Widget names = LayoutBuilder(
      builder: (context, room) =>
          NotificationListener<ScrollMetricsNotification>(
            onNotification: _measured,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                child: row(room.hasBoundedWidth ? room.maxWidth : 0),
              ),
            ),
          ),
    );
    names = _Edges(scroll: _scroll, child: names);
    final group = RawTabGroup<int>(
      groupValue: widget.selectedIndex,
      onChanged: change,
      orientation: Axis.horizontal,
      semanticLabel: widget.semanticLabel,
      child: names,
    );
    final end = widget.extra;
    final whole = Stack(
      children: [
        // The line under all of them lies under the blue one, and under the
        // card that shows.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AntHairline(color: phone ? c.border : c.borderSecondary),
        ),
        Row(
          children: [
            Expanded(child: group),
            if (_overflows && !phone && change != null)
              AntDropdown(
                alignEnd: true,
                items: [
                  for (final (i, tab) in tabs.indexed)
                    AntDropdownItem(
                      label: tab.label,
                      icon: tab.icon,
                      onPressed: tab.enabled ? () => change(i) : null,
                    ),
                ],
                builder: (context, anchor) => _More(onPressed: anchor.toggle),
              ),
            if (end != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: end,
              ),
          ],
        ),
      ],
    );
    return whole;
  }
}

// The button that lists the tabs of a row that is too long.
class _More extends StatelessWidget {
  const _More({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: RawWidgetsLocalizations.of(context).moreButtonTooltip,
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) {
      final part = AntPart(context, const [], states);
      final c = part.colors;
      return AntPressable(
        child: part.surface(
          AntFace(
            fill: c.fill.withValues(alpha: 0),
            radius: part.corners.sm,
            focusGap: -3,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: AntIcon(
              AntIcons.ellipsisOutlined,
              color: part.isHovered ? c.primary.hover : c.text,
            ),
          ),
        ),
      );
    },
  );
}

// What scrolls out at an end of the row goes away softly.
class _Edges extends StatelessWidget {
  const _Edges({required this.scroll, required this.child});

  final ScrollController scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: scroll,
    child: child,
    builder: (context, child) {
      final at = scroll.hasClients && scroll.position.hasContentDimensions
          ? scroll.position
          : null;
      final before = at != null && at.pixels > at.minScrollExtent + 0.5;
      final after = at != null && at.pixels < at.maxScrollExtent - 0.5;
      if (!before && !after) return child!;
      final ltr = Directionality.of(context) == TextDirection.ltr;
      final left = ltr ? before : after, right = ltr ? after : before;
      const none = Color(0x00000000), all = Color(0xFF000000);
      return ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (box) {
          final edge = math.min(30 / math.max(1, box.width), 0.5);
          return RawLinearGradient(
            colors: [left ? none : all, all, all, right ? none : all],
            stops: [0, edge, 1 - edge, 1],
          ).createShader(box);
        },
        child: child,
      );
    },
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.index,
    required this.tab,
    required this.chosen,
    required this.enabled,
    required this.layers,
    required this.size,
    required this.card,
  });

  final int index;
  final AntTab tab;
  final bool chosen, enabled, card;
  final List<AntStyle?> layers;
  final AntSize size;

  @override
  Widget build(BuildContext context) => RawTabGroupTab<int>(
    value: index,
    enabled: enabled,
    mouseCursor: AntPart.cursor(layers, enabled: enabled),
    builder: (context, given, _) {
      final part = AntPart(
        context,
        [antInnerStyle(layers)],
        {...given, if (chosen) WidgetState.selected},
        size: size,
      );
      final c = part.colors;
      final phone = part.isMobile;
      final ink = part.ink(
        part.isDisabled
            ? (phone ? c.text : c.textQuaternary)
            : chosen
            ? c.primary.base
            : part.isPressed && !phone
            ? c.primary.active
            : part.isHovered
            ? c.primary.hover
            : c.text,
      );
      final words = AntWords(
        style: part.text(
          phone
              ? part.type.large.copyWith(height: antOwnLine)
              : part.size == AntSize.large
              ? part.type.large
              : part.type.base,
          ink,
        ),
        icon: part.iconInk(ink),
        iconSize: part.look.iconSize,
        duration: antSlow,
        maxLines: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (tab.icon case final icon?) ...[
              icon,
              SizedBox(width: part.metrics.sm),
            ],
            Text(tab.label),
            if (tab.badge case final badge?) ...[
              SizedBox(width: part.metrics.xs),
              badge,
            ],
          ],
        ),
      );
      if (phone) {
        return part.surface(
          AntFace(
            fill: c.container.withValues(alpha: 0),
            radius: part.corners.sm,
            focusGap: -3,
          ),
          child: Opacity(
            opacity: part.isDisabled ? 0.5 : 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Center(widthFactor: 1, heightFactor: 1, child: words),
            ),
          ),
        );
      }
      if (!card) {
        // The ring of focus is round the words.
        return Padding(
          padding: EdgeInsets.symmetric(
            vertical: switch (part.size) {
              AntSize.small => part.metrics.xs,
              AntSize.middle => part.metrics.sm,
              AntSize.large => part.metrics.base,
            },
          ),
          child: part.surface(
            AntFace(fill: c.container.withValues(alpha: 0), radius: 0),
            child: Center(widthFactor: 1, heightFactor: 1, child: words),
          ),
        );
      }
      final line = part.type.base.fontSize! * part.type.base.height!;
      final radius = part.size == AntSize.small
          ? part.corners.base
          : part.corners.lg;
      final body = Padding(
        padding: EdgeInsets.symmetric(
          horizontal: part.size == AntSize.small
              ? part.metrics.xs
              : part.metrics.base,
          vertical: switch (part.size) {
            AntSize.small => (part.metrics.controlHeight - line) / 2 - 1,
            AntSize.middle => (part.metrics.controlHeightLarge - line) / 2 - 1,
            AntSize.large => (part.metrics.controlHeightLarge - line) / 2 + 2,
          },
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: words),
      );
      return CustomPaint(
        foregroundPainter: _CardEdge(
          line: c.borderSecondary,
          radius: radius,
          open: chosen,
        ),
        child: part.surface(
          AntFace(
            fill: chosen ? c.container : c.fillQuaternary,
            corners: BorderRadius.vertical(top: Radius.circular(radius)),
            focusGap: -3,
          ),
          duration: antSlow,
          curve: antEaseInOut,
          child: Padding(padding: const EdgeInsets.all(1), child: body),
        ),
      );
    },
  );
}

// The line round a card's tab, which is open below where the tab shows.
class _CardEdge extends CustomPainter {
  const _CardEdge({
    required this.line,
    required this.radius,
    required this.open,
  });

  final Color line;
  final double radius;
  final bool open;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(math.max(0, radius - 0.5));
    final edge = Path()
      ..moveTo(0.5, size.height)
      ..lineTo(0.5, radius)
      ..arcToPoint(Offset(radius, 0.5), radius: r)
      ..lineTo(size.width - radius, 0.5)
      ..arcToPoint(Offset(size.width - 0.5, radius), radius: r)
      ..lineTo(size.width - 0.5, size.height);
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = line,
    );
    if (!open) {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - 1, size.width, 1),
        Paint()..color = line,
      );
    }
  }

  @override
  bool shouldRepaint(_CardEdge old) =>
      old.line != line || old.radius != radius || old.open != open;
}
