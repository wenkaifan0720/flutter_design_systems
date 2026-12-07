// The page's chrome. A desktop stands on a 272 flush pilaster (brand, act, places, the page's sets, a foot) and a 12-column main; a phone
// has the brand or a way back at the top and a raised tab bar whose current tab is pressed with the pigment in its glyph.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'chrome_items.dart';
import 'helpers/icon_slot.dart';

import 'controls.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'shapes.dart';
import 'localizations.dart';
import 'frames.dart';
import 'helpers/geometry.dart';
import 'heads.dart';
import 'helpers/part_layout.dart';
import 'ornaments.dart';
import 'chrome_metrics.dart';
import 'theme.dart';
import 'host.dart';
import 'helpers/cap_label.dart';
import 'helpers/moulded.dart';
import 'helpers/corners.dart';
import 'helpers/slot.dart';
import 'rows.dart' show NeumorphicListPosition;

export 'package:ui_core/ui_core.dart' show RawBranchBackBehavior;

class _Badge extends StatelessWidget {
  const _Badge(this.text, {this.size = 18});
  final Widget text;
  final double size;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: EdgeInsets.symmetric(horizontal: size > 18 ? 6 : 5),
      // A capsule of the pigment, round for one figure, as every badge in the look is: a 6 corner on 18 px read as a
      // square chip. Flat on the bar (a part on a part is a plain step), its face the pigment.
      decoration: BoxDecoration(
        color: c.pigment,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      alignment: Alignment.center,
      child: neumorphicLabel(
        neumorphicText(
          text,
          textAlign: TextAlign.center,
          style: t.textTheme.micro.copyWith(
            color: c.onPigment,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// The brand: the raised dimple with its point of accent, and the wordmark.
///
/// ```dart
/// NeumorphicBrandRow(name: Text('Your home'))
/// ```
class NeumorphicBrandRow extends StatelessWidget {
  /// Creates a [NeumorphicBrandRow].
  const NeumorphicBrandRow({
    required this.name,
    super.key,
    this.style,
    this.mark,
  });

  /// An app's own picture or logo in the brand slot.
  final Widget? mark;

  /// The name displayed for this item.
  final Widget name;

  /// The part's own style, over the theme's [NeumorphicThemeData.railStyle].
  ///
  /// Reads only `foreground` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.railStyle,
    ], NeumorphicStatesScope.of(context));
    return NeumorphicFitRow(
      fill: 1,
      gap: 10,
      shrink: true,
      children: [
        mark ?? const NeumorphicBrandMark(),
        // A wordmark keeps its one line: where it doesn't fit (a phone's top with three keys) it scales down whole,
        // never breaking inside the word.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: neumorphicText(
            name,
            maxLines: 1,
            softWrap: false,
            style: t.textTheme
                .text(20, 26, weight: FontWeight.w800, tracking: -.02)
                .merge(look.textStyle)
                .copyWith(color: look.foregroundColor),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(DiagnosticsProperty<Widget>('name', name));
  }
}

class _RailPainter extends CustomPainter {
  _RailPainter(this.c, this.flat, this.rule, {this.rtl = false});
  final NeumorphicColors c;
  final bool flat;

  /// Whether the rail stands at the right, its page to its left. Under a light at the top left a rail at the left casts
  /// its shade on the page beside it, and a rail at the right its light: its edge toward the page is then its lit side.
  /// Under a light at the top right (a right-to-left app) the rail is drawn as that rail's mirror.
  final bool rtl;

  /// The trailing crease's width; zero leaves the cast shadow alone to part the rail from the page.
  final double rule;
  @override
  void paint(Canvas canvas, Size s) {
    final mirror = c.light.x > 0;
    if (mirror) {
      canvas
        ..save()
        ..translate(s.width, 0)
        ..scale(-1, 1);
    }
    _paintLitFromLeft(canvas, s, rtl != mirror);
    if (mirror) canvas.restore();
  }

  /// The rail drawn for the light at the top left, standing at the right when [rtl].
  void _paintLitFromLeft(Canvas canvas, Size s, bool rtl) {
    final box = Offset.zero & s;
    if (!flat) {
      // The rail casts its shade away from the light, to the right. At the left of the window that falls on the
      // page; at its right it falls off the window, and toward the page it casts the light instead, as any raised
      // part does on its lit side: its blurred shade leaked onto the page there, a dark band against the light.
      canvas.save();
      canvas.clipRect(
        rtl
            ? Rect.fromLTRB(-64, 0, s.width, s.height)
            : Rect.fromLTRB(0, 0, s.width + 64, s.height),
      );
      canvas.drawRect(
        box.shift(Offset(rtl ? -16 : 16, 0)),
        Paint()
          ..color = rtl ? c.highlight : c.shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
      canvas.restore();
    }
    canvas.drawRect(
      box,
      Paint()
        ..shader = neumorphicLinearGradient(box, 90, [
          c.surfaceStart,
          c.surfaceEnd,
        ]),
    );
    if (!flat && rule > 0) {
      // The shaded edge's crease; at the right, the lit edge toward the page also takes its catch-light, so the
      // rail parts from the page by its light.
      canvas.drawRect(
        Rect.fromLTWH(s.width - rule, 0, rule, s.height),
        neumorphicFillPaint(c.crease),
      );
      if (rtl) {
        canvas.drawRect(
          Rect.fromLTWH(0, 0, rule, s.height),
          neumorphicFillPaint(c.innerHighlight),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RailPainter o) =>
      o.c != c || o.flat != flat || o.rule != rule || o.rtl != rtl;
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.item, required this.on, this.style});
  final NeumorphicNavItem item;
  final bool on;
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return NeumorphicTap(
      onPressed: item.onPressed,
      semanticLabel: neumorphicStringOf(item.label),
      selected: on,
      style: style,
      themeStyle: neumorphicUnsized(t.segmentedButtonStyle),
      child: _NavRowFace(item: item, on: on, style: style),
    );
  }
}

/// The sidebar: flush with the page's edge, the height of the page, square, since it's part of the wall.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.head,
    required this.places,
    this.action,
    this.rail = const [],
    this.foot = const [],
    this.room,
  });

  /// The space round the sidebar's parts; null: 20 at the sides, 32 at the ends.
  final EdgeInsets? room;

  /// What heads it: the app's brand.
  final Widget? head;

  /// The app's destinations, one under another.
  final List<Widget> places;
  final Widget? action;
  final List<Widget> rail, foot;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return CustomPaint(
      painter: _RailPainter(
        t.colors,
        NeumorphicFlatScope.of(context),
        neumorphicRuleWidth,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      child: LayoutBuilder(
        // The pilaster scrolls up and down, so it cuts only there: at its sides a focused or hovered place's lift
        // falls over the page's wall, as the pilaster's own shadow does (cut at its edge 20 pt out, it stopped flat).
        builder: (context, box) => ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: ClipRect(
            clipper: const NeumorphicOneAxisClipper(Axis.vertical),
            child: SingleChildScrollView(
              clipBehavior: Clip.none,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: box.hasBoundedHeight ? box.maxHeight : 0,
                ),
                child: Padding(
                  padding:
                      room ??
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                  child: NeumorphicColumn(
                    gap: 28,
                    children: [
                      if (head != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: head,
                        ),
                      ?action,
                      if (places.isNotEmpty)
                        NeumorphicColumn(gap: 6, children: places),
                      ...rail,
                      // The foot stands at the bottom of the wall.
                      const NeumorphicGrow(child: SizedBox.shrink()),
                      ...foot,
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

/// A section of the sidebar: a small label over its parts.
///
/// ```dart
/// NeumorphicRailSet(label: Text('People'), children: [NeumorphicWhoRow(initials: 'MA', name: Text('A name'))])
/// ```
class NeumorphicRailSet extends StatelessWidget {
  /// Creates a [NeumorphicRailSet].
  const NeumorphicRailSet({
    super.key,
    this.style,
    this.label,
    this.trailing,
    this.gap = 10,
    required this.children,
  }) : assert(gap >= 0);

  /// The text identifying this item or control.
  final Widget? label;

  /// Optional content at the end of the section heading.
  final Widget? trailing;

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// The content widgets, in reading order.
  final List<Widget> children;

  /// The part's own style, over the theme's [NeumorphicThemeData.railStyle].
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.railStyle,
    ], NeumorphicStatesScope.of(context));
    return NeumorphicColumn(
      gap: gap,
      children: [
        if (label != null)
          trailing == null
              ? Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(horizontal: 6),
                  child: neumorphicText(
                    label!,
                    style: t.textTheme.micro
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor),
                  ),
                )
              : NeumorphicSplit(
                  start: neumorphicText(
                    label!,
                    style: t.textTheme.micro
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor),
                  ),
                  end: trailing!,
                ),
        ...NeumorphicListPosition.wrapAll(children),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: 10));
  }
}

/// One destination of a list on the sidebar: an LED if it's live, a name, a figure. The current one is pressed.
///
/// ```dart
/// NeumorphicRailLink(label: Text('A destination'), figure: Text('21.0'), live: true, selected: true, onPressed: () {})
/// ```
class NeumorphicRailLink extends StatelessWidget {
  /// Creates a [NeumorphicRailLink].
  const NeumorphicRailLink({
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.label,
    this.figure,
    this.live = false,
    this.selected = false,
    this.onPressed,
    this.style,
  });

  /// Surface, text and spacing before the navigation component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The text identifying this item or control.
  final Widget label;

  /// The formatted value to display.
  final Widget? figure;

  /// Whether to emphasize the active state with the accent colour.
  final bool live;

  /// Whether this item is selected.
  final bool selected;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return NeumorphicTap(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: neumorphicStringOf(label),
      selected: selected,
      style: style,
      themeStyle: neumorphicUnsized(t.segmentedButtonStyle),
      radius: t.shapes.chip,
      child: Builder(
        builder: (context) {
          final look = neumorphicStyleOf(
            [style, neumorphicUnsized(t.segmentedButtonStyle)],
            {
              ...NeumorphicStatesScope.of(context),
              if (selected) WidgetState.selected,
            },
          );
          final row = Row(
            children: [
              SizedBox(
                width: 7,
                child: live ? const NeumorphicLed(size: 7) : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: neumorphicLabel(
                  neumorphicText(
                    label,
                    style: t.textTheme.caption
                        .copyWith(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: selected
                              ? t.colors.text
                              : t.colors.textSecondary,
                        )
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor),
                  ),
                ),
              ),
              if (figure != null)
                neumorphicLabel(
                  neumorphicText(
                    figure!,
                    style: t.textTheme.micro
                        .copyWith(fontWeight: FontWeight.w700)
                        .tabular
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor),
                  ),
                ),
            ],
          );
          final pad =
              look.padding(Directionality.of(context)) ??
              t.density.padding(
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              );
          final face =
              selected ||
              look.backgroundColor != null ||
              look.side != null ||
              look.sideColor != null ||
              look.shape != null;
          return ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                t.density.height(38),
                look.minimumSize?.height ?? 0,
              ),
              minWidth: look.minimumSize?.width ?? 0,
            ),
            child: face
                ? NeumorphicSurface(
                    cast: selected
                        ? NeumorphicSurfaceLevel.groove
                        : NeumorphicSurfaceLevel.part,
                    style: style,
                    themeStyle: neumorphicUnsized(t.segmentedButtonStyle),
                    states: {if (selected) WidgetState.selected},
                    radius: t.shapes.chip,
                    padding: pad,
                    child: row,
                  )
                : Padding(padding: pad, child: row),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('figure', figure, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: false),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// Permanent side navigation, using the same softly lit rail as a wide screen.
///
/// ```dart
/// NeumorphicNavigationDrawer(items: destinations, selectedIndex: selected, onDestinationSelected: open)
/// ```
class NeumorphicNavigationDrawer extends StatelessWidget {
  /// Creates a [NeumorphicNavigationDrawer].
  const NeumorphicNavigationDrawer({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.style,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.semanticLabel,
    this.width = 280,
  }) : assert(selectedIndex >= 0),
       assert(width > 0);

  /// Destination surfaces and labels, before segmentedButtonStyle (its look; its size slots are a segment's, not a
  /// destination's).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// The navigation destinations, in display order.
  final List<NeumorphicNavItem> items;

  /// The zero-based index of the selected item.
  final int selectedIndex;

  /// Reports the zero-based index of an activated destination.
  final ValueChanged<int>? onDestinationSelected;

  /// Optional content above the destinations.
  final Widget? header;

  /// Optional content below the destinations.
  final Widget? footer;

  /// An accessible name for this navigation region.
  final String? semanticLabel;

  /// The preferred width in logical pixels.
  final double width;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final rows = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _NavRow(
              style: style,
              item: NeumorphicNavItem(
                label: items[i].label,
                icon: items[i].icon,
                short: items[i].short,
                count: items[i].count,
                badge: items[i].badge,
                key: items[i].key,
                onPressed: onDestinationSelected == null
                    ? items[i].onPressed
                    : () => onDestinationSelected!(i),
              ),
              on: i == selectedIndex,
            ),
          ],
        ],
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          semanticLabel ?? NeumorphicLocalizations.of(context).mainNavigation,
      child: SizedBox(
        width: width,
        child: CustomPaint(
          painter: _RailPainter(
            t.colors,
            NeumorphicFlatScope.of(context),
            neumorphicRuleWidth,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final head = header == null
                    ? const SizedBox.shrink()
                    : Padding(padding: const EdgeInsets.all(20), child: header);
                final foot = footer == null
                    ? const SizedBox.shrink()
                    : Padding(padding: const EdgeInsets.all(20), child: footer);
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: box.hasBoundedHeight ? box.maxHeight : 0,
                    ),
                    child: NeumorphicColumn(
                      children: [
                        head,
                        rows,
                        NeumorphicGrow(child: foot),
                      ],
                    ),
                  ),
                );
              },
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
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 280));
  }
}

/// Side navigation for a tablet: the drawer's softly lit rail, narrow, each destination a tab of the phone's bar
/// stood in a column (its glyph and its short name, the current one pressed with the accent in its glyph). For a
/// desktop's labelled list, use [NeumorphicNavigationDrawer].
///
/// ```dart
/// NeumorphicNavigationRail(items: destinations, selectedIndex: selected, onDestinationSelected: open)
/// ```
class NeumorphicNavigationRail extends StatelessWidget {
  /// Creates a [NeumorphicNavigationRail].
  const NeumorphicNavigationRail({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.width = 88,
    this.style,
  }) : assert(selectedIndex >= 0),
       assert(width > 0);

  /// Destination surfaces and labels, before segmentedButtonStyle (its look; its size slots are a segment's, not a
  /// destination's).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// The navigation destinations, in display order.
  final List<NeumorphicNavItem> items;

  /// The zero-based index of the selected item.
  final int selectedIndex;

  /// Reports the zero-based index of an activated destination.
  final ValueChanged<int>? onDestinationSelected;

  /// Optional content above the destinations (a menu key, a mark).
  final Widget? leading;

  /// Optional content at the rail's foot.
  final Widget? trailing;

  /// An accessible name for this navigation region.
  final String? semanticLabel;

  /// The rail's width in logical pixels.
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          semanticLabel ?? NeumorphicLocalizations.of(context).mainNavigation,
      child: SizedBox(
        width: width,
        child: CustomPaint(
          painter: _RailPainter(
            t.colors,
            NeumorphicFlatScope.of(context),
            neumorphicRuleWidth,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          child: SafeArea(
            right: false,
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: box.hasBoundedHeight ? box.maxHeight : 0,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 16,
                    ),
                    child: NeumorphicColumn(
                      gap: 0,
                      children: [
                        if (leading != null) ...[
                          Center(child: leading),
                          const SizedBox(height: 16),
                        ],
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          _Tab(
                            style: style,
                            item: items[i],
                            on: i == selectedIndex,
                            onPressed: onDestinationSelected == null
                                ? null
                                : () => onDestinationSelected!(i),
                          ),
                        ],
                        if (trailing != null)
                          NeumorphicGrow(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: trailing,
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 88));
  }
}

/// The phone's tab bar: raised, its shoulders on the slab's radius. The current tab is pressed with the accent in its glyph and heavier
/// text, so it reads with no shadow. The app's action stands in the middle as a small accent key.
/// Destinations keep their text size and wrap into additional rows when they no longer fit.
///
/// ```dart
/// NeumorphicNavigationBar(items: const [NeumorphicNavItem(label: Text('Home'), icon: Icon(NeumorphicGlyphs.house))], onDestinationSelected: (index) {})
/// ```
class NeumorphicNavigationBar extends StatelessWidget {
  /// Creates a [NeumorphicNavigationBar].
  const NeumorphicNavigationBar({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.style,
    this.onDestinationSelected,
    this.action,
    this.header,
  }) : assert(selectedIndex >= 0);

  /// Destination surfaces and labels, before segmentedButtonStyle (its look; its size slots are a segment's, not a
  /// destination's).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// What stands over the tabs in the same slab: a screen's own foot (a cart's total and its action). Two bars at the foot
  /// are cast as one piece, one light and one shadow; a second slab on the tab bar stacked its shadow on it.
  final Widget? header;

  /// The navigation destinations, in display order.
  final List<NeumorphicNavItem> items;

  /// The zero-based index of the selected item.
  final int selectedIndex;

  /// Reports the zero-based index of an activated destination.
  final ValueChanged<int>? onDestinationSelected;

  /// An optional prominent action placed among the destinations.
  final NeumorphicShellAction? action;

  /// How far the chosen plate stands in from the bar's shoulders, at the top and the ends alike.
  static const double _plateInset = 12;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    // The chosen plate stands one inset in from the bar's shoulders, the same at the top and the ends, and rounds by the
    // shoulders' corner less that inset: concentric in the bar, as a face moved in from its holder is. At 16 in from the
    // ends under 12 from the top, a control's 12 corner sat inside the shoulders' 20 out of round with them.
    const inset = _plateInset;
    final tabs = Padding(
      padding: EdgeInsets.fromLTRB(
        inset,
        inset,
        inset,
        bottom > 26 ? bottom : 26,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 6.0;
          final themeStyle = neumorphicUnsized(t.segmentedButtonStyle);
          final padding = t.density.padding(
            const EdgeInsets.fromLTRB(6, 8, 6, 6),
          );
          var cellWidth = NeumorphicChromeMetrics.targetOf(context).width;
          for (var i = 0; i < items.length; i++) {
            final item = items[i];
            final selected = i == selectedIndex;
            final look = neumorphicStyleOf(
              [style, themeStyle],
              {if (selected) WidgetState.selected},
            );
            final pen = TextPainter(
              text: TextSpan(
                text: neumorphicStringOf(item.short ?? item.label) ?? '',
                style: t.textTheme.micro
                    .copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    )
                    .merge(look.textStyle),
              ),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
            )..layout();
            cellWidth = math.max(
              cellWidth,
              math.max(pen.width.ceilToDouble(), look.iconSize ?? 22) +
                  padding.horizontal,
            );
            pen.dispose();
          }
          final withAction = action != null && items.isNotEmpty;
          // The act's key is its 44 face, never under the touch floor ([_ActKey]).
          final actionWidth = withAction
              ? math.max(NeumorphicChromeMetrics.targetOf(context).width, 44) +
                    gap
              : 0.0;
          final fits =
              items.length * cellWidth +
                  math.max(0, items.length - 1) * gap +
                  actionWidth <=
              constraints.maxWidth;
          final slots = <Widget>[];
          for (var i = 0; i < items.length; i++) {
            if (withAction && i == (items.length + 1) ~/ 2) {
              slots.add(
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: _ActKey(action: action!),
                ),
              );
            }
            final tab = _Tab(
              style: style,
              radius: math.max(NeumorphicRadii.least, t.shapes.slab - inset),
              item: items[i],
              on: i == selectedIndex,
              onPressed: onDestinationSelected == null
                  ? null
                  : () => onDestinationSelected!(i),
            );
            slots.add(fits ? Expanded(child: tab) : tab);
          }
          if (fits) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: slots,
            );
          }
          final count = math.max(
            1,
            ((constraints.maxWidth + gap) / (cellWidth + gap)).floor(),
          );
          final width = (constraints.maxWidth - (count - 1) * gap) / count;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final slot in slots) SizedBox(width: width, child: slot),
            ],
          );
        },
      ),
    );
    // Toasts stand above the bar (ui_core's RawToasterKeepClear), and follow it as it slides in or away.
    return RawToasterKeepClear(
      child: CustomPaint(
        painter: _TabBarPainter(
          c,
          NeumorphicFlatScope.of(context),
          t.shapes.corner(t.shapes.slab),
        ),
        child: header == null
            ? tabs
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: header,
                  ),
                  tabs,
                ],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      );
  }
}

/// What a tab shows in the states of the pressable round it (its [NeumorphicStatesScope]).
class _TabFace extends StatelessWidget {
  const _TabFace({
    required this.item,
    required this.on,
    required this.style,
    required this.radius,
  });
  final NeumorphicNavItem item;
  final bool on;
  final NeumorphicStyle? style;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context), c = t.colors;
    final states = {
      ...NeumorphicStatesScope.of(context),
      if (on) WidgetState.selected,
    };
    final look = neumorphicStyleOf([
      style,
      neumorphicUnsized(t.segmentedButtonStyle),
    ], states);
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            neumorphicIconSlot(
              item.icon,
              size: look.iconSize ?? 22,
              color: look.foregroundColor ?? (on ? c.pigment : c.textTertiary),
            ),
            // Held by its foot on the icon's shoulder, so a larger text grows it up and away from the icon: held
            // by its top, twice the text hung it down over the whole icon.
            if (item.badge != null)
              PositionedDirectional(
                bottom: (look.iconSize ?? 22) - 14,
                start: 12,
                child: _Badge(item.badge!),
              ),
          ],
        ),
        const SizedBox(height: 4),
        neumorphicLabel(
          neumorphicText(
            item.short ?? item.label,
            textAlign: TextAlign.center,
            style: t.textTheme.micro
                .copyWith(
                  fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                  color: on ? c.text : c.textTertiary,
                )
                .merge(look.textStyle)
                .copyWith(color: look.foregroundColor),
          ),
        ),
      ],
    );
    // A word keeps a breath from its well's walls: 2 in, at large text 'Account' ran from wall to wall.
    final pad = t.density.padding(const EdgeInsets.fromLTRB(6, 8, 6, 6));
    final styled =
        !(style?.isEmpty ?? true) ||
        !(neumorphicUnsized(t.segmentedButtonStyle)?.isEmpty ?? true);
    return on || styled
        ? NeumorphicSurface(
            cast: on
                ? NeumorphicSurfaceLevel.groove
                : NeumorphicSurfaceLevel.part,
            radius: radius,
            style: style,
            themeStyle: neumorphicUnsized(t.segmentedButtonStyle),
            states: states,
            padding: pad,
            child: Center(heightFactor: 1, child: column),
          )
        : Padding(
            padding: pad,
            child: Center(heightFactor: 1, child: column),
          );
  }
}

/// What a destination on the sidebar shows in the states of the pressable round it (its [NeumorphicStatesScope]).
class _NavRowFace extends StatelessWidget {
  const _NavRowFace({
    required this.item,
    required this.on,
    required this.style,
  });
  final NeumorphicNavItem item;
  final bool on;
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context), c = t.colors;
    final states = {
      ...NeumorphicStatesScope.of(context),
      if (on) WidgetState.selected,
    };
    final look = neumorphicStyleOf([
      style,
      neumorphicUnsized(t.segmentedButtonStyle),
    ], states);
    final row = Row(
      children: [
        neumorphicIconSlot(
          item.icon,
          size: look.iconSize ?? 20,
          color: look.foregroundColor ?? (on ? c.pigment : c.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: neumorphicLabel(
            neumorphicText(
              item.label,
              style: t.textTheme.body
                  .copyWith(
                    fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                    color: on ? c.text : c.textSecondary,
                  )
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
          ),
        ),
        if (item.badge != null)
          _Badge(item.badge!, size: 22)
        else if (item.count != null)
          neumorphicText(
            item.count!,
            style: t.textTheme.micro
                .copyWith(fontWeight: FontWeight.w700)
                .tabular
                .merge(look.textStyle)
                .copyWith(color: look.foregroundColor),
          ),
      ],
    );
    final pad = t.density.padding(
      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    );
    final styled =
        !(style?.isEmpty ?? true) ||
        !(neumorphicUnsized(t.segmentedButtonStyle)?.isEmpty ?? true);
    return ConstrainedBox(
      key: item.key,
      constraints: BoxConstraints(minHeight: t.density.height(48)),
      child: on || styled
          ? NeumorphicSurface(
              cast: on
                  ? NeumorphicSurfaceLevel.groove
                  : NeumorphicSurfaceLevel.part,
              style: style,
              themeStyle: neumorphicUnsized(t.segmentedButtonStyle),
              states: states,
              padding: pad,
              child: row,
            )
          : Padding(padding: pad, child: row),
    );
  }
}

class _TabBarPainter extends CustomPainter {
  _TabBarPainter(
    this.c,
    this.flat,
    this.border, {
    this.lift = 1,
    this.shadows,
    this.side,
  });

  /// How far the plate's light reaches up the page, times its usual 10: a style's depth; 0 casts none.
  final double lift;

  /// A style's own shadows, cast in place of the plate's light.
  final List<BoxShadow>? shadows;

  /// A style's edge round the plate.
  final BorderSide? side;

  /// The plate's outline: the look's round top corners (its foot square on the screen's edge), or a style's own shape.
  final OutlinedBorder border;
  final NeumorphicColors c;
  final bool flat;
  @override
  void paint(Canvas canvas, Size s) {
    final box = Offset.zero & s;
    final edge = border;
    final shape = edge is NeumorphicRoundedBorder
        ? (Path()..addRRect(
            RRect.fromRectAndCorners(
              box,
              topLeft: Radius.circular(edge.radius),
              topRight: Radius.circular(edge.radius),
            ),
          ))
        : edge.getOuterPath(box);
    final cast = shadows;
    if (cast != null) {
      for (final shadow in cast) {
        canvas.drawPath(
          shape.shift(shadow.offset),
          Paint()
            ..color = shadow.color
            ..maskFilter = shadow.blurSigma > 0
                ? MaskFilter.blur(BlurStyle.normal, shadow.blurSigma)
                : null,
        );
      }
    } else if (!flat && lift > 0) {
      // The bar's top edge faces the light: it casts the light up the page, as a raised part's lit side does, and
      // parts from the page by it. A dark shade cast upward would be against the light, and float the bar over the page
      // at rest (laws 2 and 6).
      canvas.drawPath(
        shape.shift(Offset(0, -10 * lift)),
        Paint()
          ..color = c.highlight
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 13 * lift),
      );
    }
    canvas.drawPath(
      shape,
      Paint()
        ..isAntiAlias = true
        ..shader = neumorphicLinearGradient(box, 180, [
          c.surfaceStart,
          c.surfaceEnd,
        ]),
    );
    if (!flat) {
      canvas.save();
      canvas.clipPath(shape);
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(box.inflate(4))
          ..addPath(shape, const Offset(0, 1)),
        neumorphicFillPaint(c.innerHighlight),
      );
      canvas.restore();
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, s.width, 1),
        neumorphicFillPaint(c.quiet),
      );
    }
    final rim = side;
    if (rim != null && rim.style != BorderStyle.none) {
      canvas.drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rim.width
          ..color = rim.color,
      );
    }
  }

  @override
  bool shouldRepaint(_TabBarPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.border != border ||
      o.lift != lift ||
      !listEquals(o.shadows, shadows) ||
      o.side != side;
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.on,
    this.onPressed,
    this.style,
    this.radius,
  });

  /// The plate's corner: a control's (null, the theme's), or concentric with the bar it stands in.
  final double? radius;
  final VoidCallback? onPressed;
  final NeumorphicNavItem item;
  final bool on;
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final radius = this.radius ?? t.shapes.control;
    return NeumorphicTap(
      radius: radius,
      semanticLabel: neumorphicStringOf(item.label),
      semanticValue: item.badgeLabel ?? neumorphicStringOf(item.badge),
      key: item.key,
      onPressed: onPressed ?? item.onPressed,
      selected: on,
      style: style,
      themeStyle: neumorphicUnsized(t.segmentedButtonStyle),
      child: _TabFace(item: item, on: on, style: style, radius: radius),
    );
  }
}

/// The app's act as a small round key: the accent when it's the app's invitation, a plain moulded key otherwise.
class _ActKey extends StatelessWidget {
  const _ActKey({required this.action});
  final NeumorphicShellAction action;
  @override
  Widget build(BuildContext context) {
    final c = NeumorphicTheme.of(context).colors;
    return NeumorphicTap(
      key: action.key,
      onPressed: () => action.onPressed(context),
      semanticLabel: action.label,
      round: true,
      // A plain key sinks through one depth under a press, as every moulded part does.
      pressRelief: action.accent,
      style: action.accent
          ? NeumorphicStyle(backgroundColor: WidgetStatePropertyAll(c.pigment))
          : null,
      child: action.accent
          ? neumorphicOwnSize(
              width: 44,
              height: 44,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: c.light,
                    end: -c.light,
                    colors: [c.pigment, c.pigmentDk],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(action.icon, size: 20, color: c.onPigment),
              ),
            )
          : neumorphicOwnSize(
              width: 44,
              height: 44,
              child: Builder(
                builder: (context) => NeumorphicSurface(
                  cast:
                      NeumorphicStatesScope.of(context)
                          .contains(WidgetState.pressed)
                      ? NeumorphicSurfaceLevel.groove
                      : NeumorphicSurfaceLevel.part,
                  round: true,
                  child: Center(
                    child: Icon(action.icon, size: 20, color: c.text),
                  ),
                ),
              ),
            ),
    );
  }
}

// --- A page and what it is declared with: a tab, the scaffold, its head and sections, and a plain one-line field. ---

/// A page. On a desktop it stands beside the sidebar, its body on the 12-column main; on a phone a root stands under the brand (under a
/// [NeumorphicAppShell], the shell's [NeumorphicAppShell.header]) with its [lead] and [actions], a pushed page under its [topBar]; in a
/// sheet, the sheet's own head. [body] is usually `NeumorphicSections(children: [...])`.
///
/// ```dart
/// NeumorphicScaffold(topBar: NeumorphicAppBar(title: Text('A page')), body: NeumorphicSections(children: [NeumorphicRow(spans: const [7, 5], children: [a, b])]))
/// ```
class NeumorphicScaffold extends StatelessWidget {
  /// Creates a [NeumorphicScaffold].
  const NeumorphicScaffold({
    super.key,
    this.style,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.scrollController,
    this.rail = const [],
    this.railFoot = const [],
    Widget? railAction,
    @Deprecated('Use railAction. This was deprecated in neumorphism_ui 4.1.0.')
    Widget? railAct,
    this.lead,
    this.actions = const [],
    this.maxWidth = neumorphicPageMaxWidth,
  }) : railAction = railAction ?? railAct,
       assert(maxWidth > 0);

  /// The main page content.
  final Widget body;

  /// Usually `NeumorphicAppBar`: a pushed page's way back and title, a root's page head.
  final Widget? topBar;

  /// What stands fixed at a pushed page's foot (the one action).
  final Widget? footer;

  /// False: [body] takes the height left and scrolls itself.
  final bool scroll;

  /// [body] takes the page's whole width, with no column and no inset.
  final bool fullBleed;

  /// An optional externally owned controller for the page scroll view.
  final ScrollController? scrollController;

  /// What this page stands on the sidebar, under the nav: `NeumorphicRailSet`s. A desktop only; what a phone needs of it, the page shows itself.
  final List<Widget> rail;

  /// What stands at the sidebar's foot, at the bottom of the wall.
  final List<Widget> railFoot;

  /// A wide action above the nav, on the sidebar. If it's there, it's the page's one act on a desktop.
  final Widget? railAction;

  /// A wide act above the nav, on the sidebar. If it's there, it's the page's one act on a desktop.
  @Deprecated('Use railAction. This was deprecated in neumorphism_ui 4.1.0.')
  Widget? get railAct => railAction;

  /// What stands in the brand's place at a phone root's top (under a [NeumorphicAppShell], the shell's header's place): a
  /// way back, on a page that's a root of its tab and also a child of another. A phone or a tablet only, under the
  /// width where the sidebar comes in (1024): a pushed page shows its [topBar] instead.
  final Widget? lead;

  /// At the end of a phone root's top, by the brand or the shell's header: a chip, monograms, a round key. A phone or a
  /// tablet only, as [lead]; at a desktop's width, put the page's keys in its [topBar].
  final List<Widget> actions;

  /// How wide the page grows, its margins included: on a wider window it stands centred at this width, and a pushed
  /// page's [topBar] and the [footer]'s actions line up with it. A reading page reads best narrower (760 holds a list
  /// and a form at a comfortable measure).
  final double maxWidth;

  /// The page's own style, over the theme's [NeumorphicThemeData.scaffoldStyle]: its fill is the wall's, its padding
  /// the page's margins, its most or fixed width the page's measure, its text and icons the page's defaults, and its
  /// shape the footer's plate.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final chrome = NeumorphicChromeScope.maybeOf(context);
    final register = RawRoutePresentation.of(context);
    final sheet = register == RawRoutePresentation.sheet;
    final root = register == RawRoutePresentation.root;
    final showRail = t.desk && chrome != null && !sheet;
    final look = neumorphicStyleOf([
      style,
      t.scaffoldStyle,
    ], NeumorphicStatesScope.of(context));
    final measure = neumorphicMostWidth(look, maxWidth);
    // Under a NeumorphicAppShell a phone's root page stands under the shell's header, as it stands under the brand in
    // a preview's frame. The shell draws its own pilaster at a desktop's width, so it publishes only the head.
    final shell = chrome == null ? _ShellTop.maybeOf(context) : null;
    final phoneRoot =
        !t.desk &&
        root &&
        (chrome != null ||
            (shell != null &&
                (shell.header != null || lead != null || actions.isNotEmpty)));
    final inset =
        look.padding(Directionality.of(context)) ??
        (sheet
            ? const EdgeInsets.fromLTRB(20, 14, 20, 24)
            : t.desk
            ? const EdgeInsets.fromLTRB(48, 40, 48, 56)
            : EdgeInsets.fromLTRB(20, phoneRoot ? 12 : 16, 20, 32));
    final barAbove = topBar != null && (!root || sheet);
    Widget onMeasure(Widget child) => sheet || fullBleed
        ? child
        : Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: measure),
              child: child,
            ),
          );
    final barInside = topBar != null && !barAbove;
    final column = fullBleed
        ? body
        : Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: measure),
              // The page holds its cards and heads to its margins (ui_core's keyline check).
              child: Padding(
                padding: inset,
                child: barInside
                    ? NeumorphicColumn(gap: 28, children: [topBar!, body])
                    : body,
              ),
            ),
          );
    // On the page's measure, so on a tablet with a narrower page the name starts where the page's title does and the
    // keys end where its words end.
    final phoneHead = phoneRoot
        ? onMeasure(
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset.left,
                MediaQuery.paddingOf(context).top + 12,
                inset.right,
                0,
              ),
              child: _PhoneTop(
                brand: chrome?.brand,
                header: shell?.header,
                lead: lead,
                actions: actions,
              ),
            ),
          )
        : null;
    final Widget content;
    if (scroll) {
      content = ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: t.desk),
        child: SingleChildScrollView(
          controller: scrollController,
          child: NeumorphicColumn(children: [?phoneHead, column]),
        ),
      );
    } else {
      final head = [
        ?phoneHead,
        if (barInside)
          Padding(
            padding: EdgeInsets.fromLTRB(inset.left, inset.top, inset.right, 0),
            child: topBar,
          ),
      ];
      final below = fullBleed
          ? body
          : Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: measure),
                child: Padding(padding: inset, child: body),
              ),
            );
      // The head stands above the page and is painted after it: the casts of its keys fall over the page's wall. In a
      // column the page, painted second, cut them off along a straight line.
      content = head.isEmpty
          ? below
          : CustomMultiChildLayout(
              delegate: _HeadOverPage(),
              children: [
                LayoutId(id: _HeadOverPage.page, child: below),
                LayoutId(
                  id: _HeadOverPage.head,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: head,
                  ),
                ),
              ],
            );
    }
    Widget page = Column(
      mainAxisSize: sheet ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A pushed page's head stands on the page's measure, its title over the page's words.
        if (barAbove) onMeasure(topBar!),
        sheet ? Flexible(child: content) : Expanded(child: content),
        if (footer != null)
          // Toasts stand above the footer, as above the navigation bar.
          RawToasterKeepClear(
            child: CustomPaint(
              painter: _TabBarPainter(
                t.colors,
                NeumorphicFlatScope.of(context),
                neumorphicCut(context, look, t.shapes.corner(t.shapes.slab)),
                lift: look.depth ?? 1,
                shadows: look.shadows,
                side: look.side,
              ),
              child: SafeArea(
                top: false,
                // On a desktop its acts end where the page's words end.
                child: t.desk && !sheet
                    ? onMeasure(
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            inset.left,
                            12,
                            inset.right,
                            12,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            heightFactor: 1,
                            child: SizedBox(width: 360, child: footer!),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        child: footer!,
                      ),
              ),
            ),
          ),
      ],
    );
    // The page's own words and icons, where its style gives them.
    if (look.textStyle != null || look.foregroundColor != null) {
      page = DefaultTextStyle.merge(
        style: (look.textStyle ?? const TextStyle()).copyWith(
          color: look.foregroundColor,
        ),
        child: page,
      );
    }
    if (look.iconSize != null || look.foregroundColor != null) {
      page = IconTheme.merge(
        data: IconThemeData(size: look.iconSize, color: look.foregroundColor),
        child: page,
      );
    }
    return ColoredBox(
      color: look.backgroundColor ?? t.colors.background,
      // The pilaster and the page are two traversal groups: Tab walks the pilaster, then the page from its top, and never
      // jumps across between rows that happen to stand level (a page's second field beside a pilaster's place).
      child: showRail
          ? Stack(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 272),
                  child: FocusTraversalGroup(child: page),
                ),
                // Second in the tree, so its shadow falls over the page's wall.
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: 272,
                  child: FocusTraversalGroup(
                    child: _Rail(
                      head: switch (chrome.brand) {
                        NeumorphicBrand(:final name?, :final mark) =>
                          NeumorphicBrandRow(name: name, mark: mark),
                        final brand =>
                          brand.mark ?? const NeumorphicBrandMark(),
                      },
                      places: [
                        for (var i = 0; i < chrome.nav.length; i++)
                          _NavRow(
                            item: chrome.nav[i],
                            on: i == chrome.selectedIndex,
                          ),
                      ],
                      action:
                          railAction ??
                          (chrome.action == null
                              ? null
                              : _WideAct(action: chrome.action!)),
                      rail: rail,
                      foot: railFoot,
                    ),
                  ),
                ),
              ],
            )
          // On a phone or a tablet the page is a group of its own too, beside the app's tab bar or rail: Tab walks
          // it to its end, its rows scrolled below the bar's top included, before the bar's places, and never steps
          // out to the bar between rows.
          : FocusTraversalGroup(
              policy: FocusTraversalGroup.maybeOf(context),
              child: page,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<bool>('scroll', scroll, defaultValue: true))
      ..add(
        DiagnosticsProperty<bool>('fullBleed', fullBleed, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty(
          'maxWidth',
          maxWidth,
          defaultValue: neumorphicPageMaxWidth,
        ),
      );
  }
}

class _WideAct extends StatelessWidget {
  const _WideAct({required this.action});
  final NeumorphicShellAction action;
  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: action.key,
    child: action.accent
        ? NeumorphicButton.filled(
            icon: Icon(action.icon),
            wide: true,
            onPressed: () => action.onPressed(context),
            child: Text(action.label ?? ''),
          )
        : NeumorphicButton(
            icon: Icon(action.icon),
            wide: true,
            onPressed: () => action.onPressed(context),
            child: Text(action.label ?? ''),
          ),
  );
}

/// A column of a head over a page, painted page first: the head's height from the head, the page the rest.
class _HeadOverPage extends MultiChildLayoutDelegate {
  _HeadOverPage();

  static const Object head = 'head', page = 'page';

  @override
  void performLayout(Size size) {
    final top = layoutChild(
      head,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height,
      ),
    ).height;
    positionChild(head, Offset.zero);
    layoutChild(
      page,
      BoxConstraints.tight(Size(size.width, math.max(0, size.height - top))),
    );
    positionChild(page, Offset(0, top));
  }

  @override
  bool shouldRelayout(_HeadOverPage oldDelegate) => false;
}

class _PhoneTop extends StatelessWidget {
  const _PhoneTop({this.brand, this.header, this.lead, required this.actions});

  /// A frame's brand ([NeumorphicChromeScope]).
  final NeumorphicBrand? brand;

  /// A [NeumorphicAppShell]'s header, in the brand's place.
  final Widget? header;
  final Widget? lead;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final brand = this.brand;
    final words =
        lead ??
        header ??
        switch (brand) {
          null => const SizedBox.shrink(),
          NeumorphicBrand(name: null) =>
            brand.mark ?? const NeumorphicBrandMark(),
          NeumorphicBrand(:final name?) => NeumorphicBrandRow(
            name: name,
            mark: brand.mark,
          ),
        };
    if (actions.isEmpty) return words;
    return NeumorphicFitRow(
      fill: 0,
      gap: 10,
      fillShare: .3,
      children: [
        words,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              actions[i],
            ],
          ],
        ),
      ],
    );
  }
}

/// A page's sections, one under another on the page's gap: 28, the space a soft shadow needs.
///
/// ```dart
/// NeumorphicSections(children: [NeumorphicPageHead(title: Text('A page')), NeumorphicRow(spans: const [7, 5], children: [a, b])])
/// ```
class NeumorphicSections extends StatelessWidget {
  /// Creates a [NeumorphicSections].
  const NeumorphicSections({super.key, required this.children, this.gap = 28})
    : assert(gap >= 0);

  /// The content widgets, in reading order.
  final List<Widget> children;

  /// Space between adjacent children, in logical pixels.
  final double gap;
  @override
  Widget build(BuildContext context) =>
      NeumorphicColumn(gap: gap, children: children);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('gap', gap, defaultValue: 28));
  }
}

/// The way out of a pushed page or a sheet: a round moulded key.
///
/// ```dart
/// NeumorphicBackButton(onPressed: () {})
/// ```
class NeumorphicBackButton extends StatelessWidget {
  /// Creates a [NeumorphicBackButton].
  const NeumorphicBackButton({
    super.key,
    this.style,
    this.close = false,
    this.onPressed,
  });

  /// Whether to present a close glyph instead of a back arrow.
  final bool close;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// The key's own style, over the theme's [NeumorphicThemeData.iconButtonStyle], as a [NeumorphicRoundButton]'s.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => NeumorphicRoundButton(
    // Back points to where the line starts: left, or right in a right-to-left app (the role is directional).
    neumorphicGlyph(context, close ? RawGlyph.close : RawGlyph.back),
    iconSize: 20,
    style: style,
    semanticLabel: close
        ? NeumorphicLocalizations.of(context).close
        : NeumorphicLocalizations.of(context).back,
    onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<bool>('close', close, defaultValue: false))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}

/// A page's head: on a root, the page's title; on a pushed page or a sheet, the route's way out and its title, at most two actions at the end.
/// A page never authors its own back or close: leave [leading] unset, or pass [autoLeading] to key it.
///
/// ```dart
/// NeumorphicAppBar(title: Text('A page'), leading: NeumorphicAppBar.autoLeading(context, key: const ValueKey('back')))
/// ```
class NeumorphicAppBar extends StatelessWidget {
  /// Creates a [NeumorphicAppBar].
  const NeumorphicAppBar({
    super.key,
    this.style,
    this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  /// The primary heading.
  final Widget? title;

  /// Secondary information displayed beside the heading.
  final Widget? subtitle;

  /// Optional content before the main text.
  final Widget? leading;

  /// Actions displayed after the title.
  final List<Widget> actions;

  /// The route's own exit: the way back on a pushed page, the close on a sheet, nothing on a root.
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final register = RawRoutePresentation.of(context);
    if (register == RawRoutePresentation.root) return null;
    return NeumorphicBackButton(
      key: key,
      close: register == RawRoutePresentation.sheet,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  /// The part's own style, over the theme's [NeumorphicThemeData.appBarStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final exit = leading ?? autoLeading(context);
    final look = neumorphicStyleOf([
      style,
      t.appBarStyle,
    ], NeumorphicStatesScope.of(context));
    // A root's bar is the page's head: the bar's style reaches it over the heads' own.
    final bar = NeumorphicStyle.layered([style, t.appBarStyle]);
    final end = actions.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                actions[i],
              ],
            ],
          );
    if (exit == null) {
      if (title == null) {
        return end == null
            ? const SizedBox.shrink()
            : Align(
                alignment: AlignmentDirectional.centerEnd,
                heightFactor: 1,
                child: end,
              );
      }
      return NeumorphicPageHead(
        title: title!,
        subtitle: subtitle,
        trailing: end,
        style: bar,
      );
    }
    return SafeArea(
      bottom: false,
      child: neumorphicSized(
        look,
        Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              (t.desk
                  ? const EdgeInsets.fromLTRB(48, 16, 48, 0)
                  : const EdgeInsets.fromLTRB(20, 12, 20, 0)),
          child: Row(
            children: [
              exit,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The bar's title is the page's heading, as Material's app bar says it: a reader jumps to it, and the
                    // keys round it are a bar's, not a stepper's.
                    if (title != null)
                      Semantics(
                        header: true,
                        child: neumorphicLabel(
                          neumorphicText(
                            title!,
                            style: t.textTheme.title
                                .merge(look.textStyle)
                                .copyWith(color: look.foregroundColor),
                          ),
                        ),
                      ),
                    if (subtitle != null)
                      neumorphicText(
                        subtitle!,
                        style: t.textTheme.caption
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                      ),
                  ],
                ),
              ),
              if (end != null) ...[const SizedBox(width: 10), end],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      );
  }
}

/// A photograph from [image], on the control radius; until it loads, or if it never does, the wall one
/// step off the card with the look's mark pressed into it: it stays dark in dark mode, so a shelf of them isn't a wall of
/// lit blocks. It takes the width it's given and sets its height by [aspect]. A piece with no photograph of its own is
/// drawn, not missed: [glyph] puts its sign on a raised cap in the same well, so a shelf of them reads as things and
/// not as holes. Keep the missing state for one.
///
/// ```dart
/// NeumorphicMedia(image: AssetImage('images/first.png'), aspect: 1, semanticLabel: 'A piece')
/// ```
///
/// ```dart
/// NeumorphicMedia(glyph: Icon(NeumorphicGlyphs.lamp), semanticLabel: 'A lamp')
/// ```
class NeumorphicMedia extends StatelessWidget {
  /// Creates a [NeumorphicMedia].
  const NeumorphicMedia({
    super.key,
    this.style,
    this.image,
    this.child,
    this.glyph,
    this.aspect = 4 / 3,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
  }) : assert(aspect > 0);

  /// The picture, such as an `AssetImage` or a `NetworkImage`. [child] takes precedence when both are given.
  final ImageProvider? image;

  /// Custom picture content, using the same frame as a photo.
  final Widget? child;

  /// The piece's sign, drawn in place of a photograph.
  final Widget? glyph;

  /// The width divided by the height of the media or placeholder.
  final double aspect;

  /// The text identifying this item or control.
  final String? semanticLabel;

  /// How the image is fitted into its allotted area.
  final BoxFit fit;

  /// Which part of the image remains visible when cropped.
  final AlignmentGeometry alignment;

  /// Only for a thumbnail in a row: 48 to 96. Anywhere else it takes the width it's given.
  final double? width;

  /// The part's own style, over the theme's [NeumorphicThemeData.mediaStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.mediaStyle,
    ], NeumorphicStatesScope.of(context));
    // The frame takes the style's face; a shape the style gives cuts the picture too.
    final face = neumorphicSurfaceStyle([style, t.mediaStyle]);
    final shaped =
        look.shape != null || look.corners != null || look.borderRadius != null;
    final cut = neumorphicCut(context, look, t.shapes.corner(t.shapes.control));
    final small = width != null && width! < 72;
    // The mark grows with the frame: a fixed one in a wide picture read as a stray dot, not as a picture missing.
    Widget mark() => small
        ? const Center(child: NeumorphicMark(size: 24))
        : LayoutBuilder(
            builder: (context, box) => Center(
              child: NeumorphicMark(
                size: (box.biggest.shortestSide * .3).clamp(40.0, 104.0),
              ),
            ),
          );
    final picture = Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: aspect,
        child: NeumorphicSurface(
          cast: NeumorphicSurfaceLevel.well,
          radius: t.shapes.control,
          style: face,
          child: _MediaCut(
            cut: shaped ? cut : null,
            radius: t.shapes.corner(t.shapes.control).radius,
            child:
                child ??
                (image != null
                    ? Image(
                        image: image!,
                        fit: fit,
                        alignment: alignment,
                        errorBuilder: (_, _, _) => mark(),
                        frameBuilder: (context, picture, frame, synchronous) =>
                            frame == null ? mark() : picture,
                      )
                    : glyph != null
                    ? _GlyphArt(glyph!, small: small)
                    : mark()),
          ),
        ),
      ),
    );
    return neumorphicSized(
      look,
      width == null
          ? NeumorphicFill(
              maxWidth: neumorphicMostWidth(look, 720),
              child: picture,
            )
          : neumorphicOwnSize(width: width, child: picture),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('glyph', glyph, defaultValue: null))
      ..add(DoubleProperty('aspect', aspect, defaultValue: 4 / 3))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty<BoxFit>('fit', fit, defaultValue: BoxFit.cover))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.center,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: null));
  }
}

// A picture cut to its frame: the look's round rectangle, or the style's own shape.
class _MediaCut extends StatelessWidget {
  const _MediaCut({
    required this.cut,
    required this.radius,
    required this.child,
  });
  final OutlinedBorder? cut;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shape = cut;
    if (shape == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      );
    }
    return ClipPath(
      clipper: ShapeBorderClipper(
        shape: shape,
        textDirection: Directionality.of(context),
      ),
      child: child,
    );
  }
}

/// A picture over its text, on a slab: one piece of a collection, a destination, a person. The picture is your media slot, or the piece's
/// [glyph] when it has no photograph. Lay them out in `NeumorphicGridOf`, or a `NeumorphicRow` of `[4, 4, 4]`.
///
/// ```dart
/// NeumorphicPictureCard(image: AssetImage('images/first.png'), title: Text('First piece'), subtitle: Text('Kind A'), trailing: const NeumorphicTag(label: Text('New')), onPressed: open)
/// ```
///
/// ```dart
/// NeumorphicPictureCard(glyph: Icon(NeumorphicGlyphs.armchair), title: Text('A chair'), figure: Text('62'))
/// ```
class NeumorphicPictureCard extends StatelessWidget {
  /// Creates a [NeumorphicPictureCard].
  const NeumorphicPictureCard({
    super.key,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.image,
    this.glyph,
    required this.title,
    this.subtitle,
    this.figure,
    this.trailing,
    this.aspect = 4 / 3,
    this.onPressed,
  }) : assert(aspect > 0);

  /// Frame styling before the shared card component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The picture, such as an `AssetImage` or a `NetworkImage`; null draws [glyph], or the look's mark.
  final ImageProvider? image;

  /// The piece's sign, drawn in place of a photograph.
  final Widget? glyph;

  /// The primary heading.
  final Widget title;

  /// Secondary information displayed beside the heading.
  final Widget? subtitle;

  /// A number that belongs to the piece.
  final Widget? figure;

  /// A `NeumorphicTag` or `NeumorphicStatus`.
  final Widget? trailing;

  /// The width divided by the height of the media or placeholder.
  final double aspect;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final card = NeumorphicSlab(
      style: style,
      padding: const EdgeInsets.all(12),
      child: NeumorphicColumn(
        children: [
          NeumorphicMedia(
            image: image,
            glyph: glyph,
            aspect: aspect,
            semanticLabel: neumorphicStringOf(title),
          ),
          // The words start where the picture does: one keyline down the card.
          NeumorphicGrow(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
              child: NeumorphicColumn(
                children: [
                  neumorphicText(title, style: t.textTheme.title),
                  if (subtitle != null)
                    neumorphicText(subtitle!, style: t.textTheme.caption),
                  if (figure != null || trailing != null) ...[
                    const SizedBox(height: 8),
                    NeumorphicSplit(
                      start: figure == null
                          ? const SizedBox.shrink()
                          : neumorphicText(
                              figure!,
                              style: t.textTheme.value.tabular,
                            ),
                      end: trailing ?? const SizedBox.shrink(),
                      gap: 8,
                      runGap: 6,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return NeumorphicFill(
      maxWidth: 480,
      child: onPressed == null
          ? card
          : NeumorphicTap(
              focusNode: focusNode,
              autofocus: autofocus,
              onPressed: onPressed,
              semanticLabel: neumorphicStringOf(title),
              child: card,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('glyph', glyph, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('figure', figure, defaultValue: null))
      ..add(DoubleProperty('aspect', aspect, defaultValue: 4 / 3))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// A piece drawn by its sign: a raised cap in the well with the glyph printed on it, in the text colour. A thumbnail keeps only the glyph.
class _GlyphArt extends StatelessWidget {
  const _GlyphArt(this.glyph, {this.small = false});
  final Widget glyph;
  final bool small;
  @override
  Widget build(BuildContext context) {
    final c = NeumorphicTheme.of(context).colors;
    if (small) {
      return Center(
        child: neumorphicIconSlot(glyph, size: 22, color: c.textSecondary),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final cap = math.min(112.0, box.maxHeight * .56).floorToDouble();
        return Center(
          child: neumorphicOwnSize(
            width: cap,
            height: cap,
            child: NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.part,
              round: true,
              child: Center(
                child: neumorphicIconSlot(
                  glyph,
                  size: cap * .44,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// While a page's data is on its way: the look's mark, quietly.
///
/// ```dart
/// NeumorphicLoadingState(semanticLabel: 'Loading rooms')
/// ```
class NeumorphicLoadingState extends StatelessWidget {
  /// Creates a [NeumorphicLoadingState].
  const NeumorphicLoadingState({super.key, this.style, this.semanticLabel});

  /// An accessible description of the pending operation.
  final String? semanticLabel;

  /// The part's own style, over the theme's [NeumorphicThemeData.stateViewStyle].
  ///
  /// Reads only `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`
  /// and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.stateViewStyle,
    ], NeumorphicStatesScope.of(context));
    return Semantics(
      label: semanticLabel ?? NeumorphicLocalizations.of(context).loading,
      child: Center(
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(40),
          // The state's style moulds and sizes its mark.
          child: NeumorphicMark(
            style: NeumorphicStyle.layered([style, t.stateViewStyle]),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }
}

/// When a page's data could not load: what happened, and a way to try again. The empty state's sibling: the same well
/// and dome, the dome carrying [icon] (the warning mark, in the text colour, as a field that fails carries it), then the text
/// and a key to try again.
///
/// ```dart
/// NeumorphicErrorState(title: Text('Could not load'), message: Text('Check your connection.'), onRetry: retry)
/// ```
class NeumorphicErrorState extends StatelessWidget {
  /// Creates a [NeumorphicErrorState].
  const NeumorphicErrorState({
    super.key,
    this.style,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.icon,
  });

  /// The primary heading.
  final Widget title;

  /// The explanatory message.
  final Widget? message;

  /// Called when the retry action is activated.
  final VoidCallback? onRetry;

  /// The retry action's text; null: Try again.
  final Widget? retryLabel;

  /// The glyph on the dome that says what failed (a lost connection's, a lock's); null: the theme's warning glyph.
  final Widget? icon;

  /// The part's own style, over the theme's [NeumorphicThemeData.stateViewStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.stateViewStyle,
    ], NeumorphicStatesScope.of(context));
    return NeumorphicWell(
      style: style,
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: SizedBox(
        width: double.infinity,
        child: NeumorphicColumn(
          gap: 10,
          children: [
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const NeumorphicMark(size: 44),
                  neumorphicIconSlot(
                    icon ?? neumorphicGlyph(context, RawGlyph.warning),
                    size: look.iconSize ?? 14,
                    color: look.foregroundColor ?? t.colors.textSecondary,
                  ),
                ],
              ),
            ),
            neumorphicText(
              title,
              textAlign: TextAlign.center,
              style: t.textTheme.title
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            if (message != null)
              neumorphicText(
                message!,
                textAlign: TextAlign.center,
                style: t.textTheme.caption
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
            if (onRetry != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  widthFactor: 1,
                  child: NeumorphicButton(
                    onPressed: onRetry,
                    child:
                        retryLabel ??
                        Text(NeumorphicLocalizations.of(context).tryAgain),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<Widget>(
          'retryLabel',
          retryLabel,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null));
  }
}

/// The width of the sidebar an app's destinations stand on from a desktop's width.
const double neumorphicPilasterWidth = 272;

/// An app's frame: its destinations in Neumorphism's raised tab bar along the foot
/// of a phone or a tablet, and on the sidebar down the start edge from a
/// desktop's width (1024), each destination keeping its own stack of pages (as
/// Material's `NavigationBar` and `NavigationDrawer` round a `Scaffold`, or
/// Cupertino's tab scaffold). The destination shown is pressed into the wall. A
/// page pushed in a destination keeps the sidebar beside it while the tab bar
/// steps away ([hideBarOnPush]); back pops it. Toasts keep clear of the tab
/// bar.
///
/// Built on ui_core's [RawAdaptiveShell.branches], which gives the destinations
/// their keys (one tab stop, the arrows along them) and their meaning to a
/// screen reader (tabs in a tab bar, the navigation menu). Each of
/// [destinations] opens its root page from [branches], in order; each page
/// is a [NeumorphicScaffold]. The sidebar heads itself with [header] (the
/// app's [NeumorphicBrandRow]) and ends with [footer]. Under the sidebar's
/// width each destination's root page stands under [header] instead, with the
/// page's [NeumorphicScaffold.actions] at the end of that top and its
/// [NeumorphicScaffold.lead] in the header's place; a pushed page shows its
/// own top bar.
///
/// A page pushes in its own place with `Navigator.of(context).push`; one
/// pushed on the app's root navigator covers the whole frame, as a
/// full-screen editor does.
///
/// ```dart
/// NeumorphicAppShell(header: const NeumorphicBrandRow(name: Text('Shelf')), destinations: const [NeumorphicDestination(label: Text('Books'), icon: Icon(NeumorphicGlyphs.house)), NeumorphicDestination(label: Text('Settings'), icon: Icon(NeumorphicGlyphs.settings))], branches: [(context) => const Text('Books'), (context) => const Text('Settings')])
/// ```
class NeumorphicAppShell extends StatefulWidget {
  /// A frame over [destinations], each opening its page from [branches].
  const NeumorphicAppShell({
    required this.destinations,
    required this.branches,
    this.selectedIndex,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.sidebarWidth = neumorphicPilasterWidth,
    super.key,
    this.style,
  }) : assert(
         destinations.length == branches.length,
         'Each place has its root page.',
       );

  /// The app's destinations, two to five, in order.
  final List<NeumorphicDestination> destinations;

  /// Each destination's root page, in [destinations]' order.
  final List<WidgetBuilder> branches;

  /// The destination shown, when the page keeps it; null: the frame keeps its own,
  /// starting at the first.
  final int? selectedIndex;

  /// Called with the destination chosen (the one shown again included, which pops
  /// it to its root).
  final ValueChanged<int>? onDestinationSelected;

  /// What heads the app: the app's [NeumorphicBrandRow], say. At a desktop's
  /// width it heads the sidebar; under it, the top of each destination's root
  /// page, beside that page's [NeumorphicScaffold.actions]. Null leaves a
  /// root page with no top unless the page brings a lead or actions.
  final Widget? header;

  /// What stands at the sidebar's foot: the account, say.
  final Widget? footer;

  /// The destinations' navigators' keys, to push in a destination from outside (a
  /// notification opening a record); null: the frame's own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a destination at its root page.
  final RawBranchBackBehavior backBehavior;

  /// Whether the tab bar steps away while a page is pushed over a destination's
  /// root (the sidebar stays). False keeps the bar under pushed pages, as
  /// Cupertino's tab scaffold does.
  final bool hideBarOnPush;

  /// How wide the sidebar stands, its own width whatever the page's.
  final double sidebarWidth;

  /// The destinations' style, over the theme's [NeumorphicThemeData.segmentedButtonStyle], as a
  /// [NeumorphicNavigationBar]'s: its surfaces and text; its padding is the tab bar's and the sidebar's space, its most or
  /// fixed width the sidebar's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  State<NeumorphicAppShell> createState() => _NeumorphicAppShellState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        IterableProperty<Widget>('destinations', [
          for (final d in destinations) d.label,
        ]),
      )
      ..add(IntProperty('branches', branches.length))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifFalse: 'bar kept under pushed pages',
        ),
      )
      ..add(
        DoubleProperty(
          'sidebarWidth',
          sidebarWidth,
          defaultValue: neumorphicPilasterWidth,
        ),
      );
  }
}

class _NeumorphicAppShellState extends State<NeumorphicAppShell> {
  int _own = 0;

  int get _selected => widget.selectedIndex ?? _own;

  void _select(int index) {
    if (widget.selectedIndex == null) setState(() => _own = index);
    widget.onDestinationSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      widget.style,
      neumorphicUnsized(t.segmentedButtonStyle),
    ], const {});
    return _ShellTop(
      header: widget.header,
      child: RawAdaptiveShell.branches(
        destinations: [
          for (final d in widget.destinations)
            RawNavigationDestination(
              label: neumorphicStringOf(d.label) ?? '',
              labelWidget: d.label,
              icon: _noGlyph,
              enabled: d.enabled,
              data: d,
            ),
        ],
        branches: widget.branches,
        navigatorKeys: widget.navigatorKeys,
        backBehavior: widget.backBehavior,
        hideBarOnPush: widget.hideBarOnPush,
        selectedIndex: _selected,
        onDestinationSelected: _select,
        // The tab bar to a desktop's width, the pilaster from there.
        modeForWidth: (width) => width < neumorphicDesktopBreakpoint
            ? RawNavigationMode.bar
            : RawNavigationMode.sidebar,
        destinationBuilder: (context, destination, details) => _ShellPlace(
          destination: destination,
          states: details.states,
          bar: details.mode.isHorizontal,
          style: widget.style,
        ),
        navigationBuilder: (context, details) => details.mode.isHorizontal
            ? _ShellBar(
                details: details,
                room: look.padding(Directionality.of(context)),
              )
            : SizedBox(
                width: neumorphicMostWidth(look, widget.sidebarWidth),
                child: _Rail(
                  head: widget.header,
                  places: details.destinations,
                  foot: [?widget.footer],
                  room: look.padding(Directionality.of(context)),
                ),
              ),
      ),
    );
  }
}

/// What a [NeumorphicAppShell] gives its destinations' root pages on a phone or a tablet: the [header] their top stands
/// under. Only the head: at a desktop's width the shell draws the sidebar itself, so a page under it draws none.
class _ShellTop extends InheritedWidget {
  const _ShellTop({required this.header, required super.child});

  final Widget? header;

  static _ShellTop? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShellTop>();

  @override
  bool updateShouldNotify(_ShellTop oldWidget) => header != oldWidget.header;
}

/// The shell's tab bar: the raised slab along the foot, its destinations side by
/// side, the shown one pressed in.
class _ShellBar extends StatelessWidget {
  const _ShellBar({required this.details, this.room});

  final RawNavigationDetails details;

  /// The space round the destinations; null: the plate's inset, over the home indicator.
  final EdgeInsets? room;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    const inset = NeumorphicNavigationBar._plateInset;
    return CustomPaint(
      painter: _TabBarPainter(
        t.colors,
        NeumorphicFlatScope.of(context),
        t.shapes.corner(t.shapes.slab),
      ),
      child: Padding(
        padding:
            room ??
            EdgeInsets.fromLTRB(inset, inset, inset, math.max(bottom, 26)),
        child: details.group(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              for (final destination in details.destinations)
                Expanded(child: destination),
            ],
          ),
        ),
      ),
    );
  }
}

/// A destination of the shell in its states: a tab in the bar, a row on the
/// sidebar; the shown one pressed into the wall.
// The shell's places carry no glyph of their own: each draws its NeumorphicDestination's icon widget.
const Widget _noGlyph = SizedBox.shrink();

class _ShellPlace extends StatelessWidget {
  const _ShellPlace({
    required this.destination,
    required this.states,
    required this.bar,
    this.style,
  });

  final RawNavigationDestination destination;
  final Set<WidgetState> states;
  final bool bar;

  /// The shell's style for its destinations.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final on = states.contains(WidgetState.selected);
    final place = destination.data! as NeumorphicDestination;
    final item = NeumorphicNavItem(
      label: destination.labelWidget ?? Text(destination.label),
      icon: on ? (place.selectedIcon ?? place.icon) : place.icon,
    );
    final radius = bar
        ? math.max(
            NeumorphicRadii.least,
            t.shapes.slab - NeumorphicNavigationBar._plateInset,
          )
        : t.shapes.control;
    return NeumorphicStatesScope(
      states: states,
      child: NeumorphicTapSurface(
        states: states,
        radius: radius,
        style: style,
        themeStyle: neumorphicUnsized(t.segmentedButtonStyle),
        child: bar
            ? _TabFace(item: item, on: on, style: style, radius: radius)
            : _NavRowFace(item: item, on: on, style: style),
      ),
    );
  }
}
