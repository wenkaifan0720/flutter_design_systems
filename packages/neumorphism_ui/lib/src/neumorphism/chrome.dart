// The page's chrome. A desktop stands on a 272 flush pilaster (brand, act, places, the page's sets, a foot) and a 12-column main; a phone
// has the brand or a way back at the top and a raised tab bar whose current tab is pressed with the pigment in its glyph.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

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
import 'helpers/page_foot.dart';
import 'helpers/part_layout.dart';
import 'ornaments.dart';
import 'chrome_metrics.dart';
import 'theme.dart';
import 'host.dart';
import 'helpers/cap_label.dart';
import 'helpers/moulded.dart';
import 'helpers/relief.dart';
import 'helpers/corners.dart';
import 'helpers/slot.dart';
import 'rows.dart' show NeumorphicListPosition;
import 'helpers/inner_shade.dart';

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

/// The name of an app with its mark, such as at the top of the sidebar.
///
/// ```dart
/// NeumorphicBrandRow(name: Text('Your home'))
/// ```
class NeumorphicBrandRow extends StatelessWidget {
  /// A brand with [name].
  const NeumorphicBrandRow({
    required this.name,
    super.key,
    this.style,
    this.mark,
  });

  /// The mark before the name, such as your logo; null shows Neumorphism's.
  final Widget? mark;

  /// The name of the app.
  final Widget name;

  /// The style; it overrides [NeumorphicThemeData.railStyle]. Uses only `foregroundColor` and `textStyle`.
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
  _RailPainter(
    this.c,
    this.flat,
    this.rule,
    this.elevation, {
    this.rtl = false,
  });
  final NeumorphicColors c;
  final bool flat;

  /// The relief, for the shadow of the sidebar on the page.
  final NeumorphicReliefDepth elevation;

  /// Whether the sidebar is at the right, as in a right-to-left language.
  final bool rtl;

  /// The width of the line beside the page; zero shows only the shadow.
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

  /// Draws the sidebar for light from the top left, at the right with [rtl].
  void _paintLitFromLeft(Canvas canvas, Size s, bool rtl) {
    final box = Offset.zero & s;
    if (!flat && elevation.depth > 0 && elevation.strength > 0) {
      // The rail casts its shade away from the light, to the right. At the left of the window that falls on the
      // page; at its right it falls off the window, and toward the page it casts the light instead, as any raised
      // part does on its lit side: its blurred shade leaked onto the page there, a dark band against the light.
      canvas.save();
      canvas.clipRect(
        rtl
            ? Rect.fromLTRB(-64, 0, s.width, s.height)
            : Rect.fromLTRB(0, 0, s.width + 64, s.height),
      );
      final shade = rtl ? c.highlight : c.shadow;
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(box, 0, 0),
        color: shade.withValues(
          alpha: math.min(1, shade.a * elevation.strength),
        ),
        sigma: 18 * elevation.depth * elevation.blur,
        offset: Offset((rtl ? -16 : 16) * elevation.depth, 0),
      );
      canvas.restore();
    }
    canvas.drawRect(
      box,
      Paint()
        ..shader = neumorphicLinearGradient(box, 90, [
          elevation.wall(c.surfaceStart, c),
          elevation.wall(c.surfaceEnd, c),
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
    if (!flat && elevation.outline > 0) {
      canvas.drawRect(
        Rect.fromLTWH(rtl ? 0 : s.width - 1, 0, 1, s.height),
        neumorphicFillPaint(
          c.quiet.withValues(alpha: c.quiet.a * elevation.outline),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_RailPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.rule != rule ||
      o.elevation != elevation ||
      o.rtl != rtl;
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

/// The sidebar beside a page.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.head,
    required this.places,
    this.action,
    this.rail = const [],
    this.foot = const [],
    this.room,
  });

  /// The space round its content; null uses 20 at the sides, and 32 at the top and the bottom.
  final EdgeInsets? room;

  /// The widget at the top, such as the app's brand.
  final Widget? head;

  /// The app's destinations.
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
        t.reliefDepth,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      child: RawNavigationSafeArea(
        child: LayoutBuilder(
          // The pilaster scrolls up and down, so it cuts only there: at its sides a focused or hovered place's lift
          // falls over the page's wall, as the pilaster's own shadow does (cut at its edge 20 pt out, it stopped flat).
          builder: (context, box) => ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: ClipRect(
              clipper: const NeumorphicOneAxisClipper(Axis.vertical),
              child: SingleChildScrollView(
                primary: false,
                clipBehavior: Clip.none,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: box.hasBoundedHeight ? box.maxHeight : 0,
                  ),
                  child: Padding(
                    padding:
                        room ??
                        const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 32,
                        ),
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
      ),
    );
  }
}

/// A section of the sidebar, with a label above its rows.
///
/// ```dart
/// NeumorphicRailSet(label: Text('People'), children: [NeumorphicWhoRow(initials: 'MA', name: Text('A name'))])
/// ```
class NeumorphicRailSet extends StatelessWidget {
  /// A section with [children].
  const NeumorphicRailSet({
    super.key,
    this.style,
    this.label,
    this.trailing,
    this.gap = 10,
    required this.children,
  }) : assert(gap >= 0);

  /// The label above the rows.
  final Widget? label;

  /// A widget at the end of the label, such as a button.
  final Widget? trailing;

  /// The space between the rows.
  final double gap;

  /// The rows, such as [NeumorphicRailLink]s.
  final List<Widget> children;

  /// The style; it overrides [NeumorphicThemeData.railStyle]. Uses only `foregroundColor`, `padding` and `textStyle`.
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

/// A row of a list in the sidebar, such as a room or a project, with a number at its end.
///
/// ```dart
/// NeumorphicRailLink(label: Text('A destination'), figure: Text('21.0'), live: true, selected: true, onPressed: () {})
/// ```
class NeumorphicRailLink extends StatelessWidget {
  /// A row with [label].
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

  /// The style; it overrides [NeumorphicThemeData.segmentedButtonStyle]. The theme's sizes aren't used here.
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The label.
  final Widget label;

  /// A number or a short text at the end.
  final Widget? figure;

  /// Whether an LED shows before the label, for something that is on.
  final bool live;

  /// Whether it is selected.
  final bool selected;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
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
          final face = selected || _drawsFace(look);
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

/// The app's destinations as a list at the side of a wide window, with icons and labels. For a tablet, use a
/// [NeumorphicNavigationRail].
///
/// A [NeumorphicAppShell] has a sidebar of its own.
///
/// ```dart
/// NeumorphicNavigationDrawer(items: destinations, selectedIndex: selected, onDestinationSelected: open)
/// ```
class NeumorphicNavigationDrawer extends StatelessWidget {
  /// A list of [items].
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

  /// The style; it overrides [NeumorphicThemeData.segmentedButtonStyle]. It is for the destinations; the theme's sizes
  /// aren't used here.
  ///
  /// Also uses `iconColor`, `overlayColor`, `alignment`, `mouseCursor`, `tapTargetSize`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// The destinations, in order.
  final List<NeumorphicNavItem> items;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int>? onDestinationSelected;

  /// A widget above the destinations, such as the app's brand.
  final Widget? header;

  /// A widget below the destinations, such as the account.
  final Widget? footer;

  /// The name for a screen reader; null uses a text in the user's language.
  final String? semanticLabel;

  /// The width. In a narrow window, 56 always stay free beside it.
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
            RawNavigationItem(
              index: i,
              child: _NavRow(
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
            ),
          ],
        ],
      ),
    );
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: items.length,
      semanticLabel:
          semanticLabel ?? NeumorphicLocalizations.of(context).mainNavigation,
      child: SizedBox(
        width:
            math.min(width, math.max(0, MediaQuery.widthOf(context) - 56)) +
            RawNavigationSafeArea.widthOf(context),
        child: CustomPaint(
          painter: _RailPainter(
            t.colors,
            NeumorphicFlatScope.of(context),
            neumorphicRuleWidth,
            t.reliefDepth,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          child: RawNavigationSafeArea(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, box) {
                  final head = header == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.all(20),
                          child: header,
                        );
                  final foot = footer == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.all(20),
                          child: footer,
                        );
                  return SingleChildScrollView(
                    primary: false,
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

/// A narrow column with the app's destinations, for the side of a tablet. For a wide window, use a
/// [NeumorphicNavigationDrawer].
///
/// ```dart
/// NeumorphicNavigationRail(items: destinations, selectedIndex: selected, onDestinationSelected: open)
/// ```
class NeumorphicNavigationRail extends StatelessWidget {
  /// A rail with [items].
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

  /// The style; it overrides [NeumorphicThemeData.segmentedButtonStyle]. It is for the destinations; the theme's sizes
  /// aren't used here.
  ///
  /// Also uses `iconColor`, `overlayColor`, `alignment`, `mouseCursor`, `tapTargetSize`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// The destinations, in order.
  final List<NeumorphicNavItem> items;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int>? onDestinationSelected;

  /// A widget at the top, such as a menu button or a logo.
  final Widget? leading;

  /// A widget at the bottom, such as the account.
  final Widget? trailing;

  /// The name for a screen reader; null uses a text in the user's language.
  final String? semanticLabel;

  /// The width. It is larger if the longest word of a label needs it.
  final double width;

  static const _side = 10.0;

  /// The width that the longest word of its labels needs.
  double _roomForWords(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf(
      [style, neumorphicUnsized(t.segmentedButtonStyle)],
      const {WidgetState.selected},
    );
    final words = t.textTheme.micro
        .copyWith(fontWeight: FontWeight.w700)
        .merge(look.textStyle);
    var widest = 0.0;
    for (final item in items) {
      widest = math.max(
        widest,
        neumorphicWidestWord(
          neumorphicStringOf(item.short ?? item.label) ?? '',
          words,
          textScaler: MediaQuery.textScalerOf(context),
        ),
      );
    }
    final pad = t.density.padding(_TabFace.inset);
    return widest.ceilToDouble() + pad.horizontal + 2 * _side;
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: items.length,
      semanticLabel:
          semanticLabel ?? NeumorphicLocalizations.of(context).mainNavigation,
      child: SizedBox(
        width:
            math.max(width, _roomForWords(context)) +
            RawNavigationSafeArea.widthOf(context),
        child: CustomPaint(
          painter: _RailPainter(
            t.colors,
            NeumorphicFlatScope.of(context),
            neumorphicRuleWidth,
            t.reliefDepth,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          child: RawNavigationSafeArea(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  primary: false,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: box.hasBoundedHeight ? box.maxHeight : 0,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _side,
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
                            RawNavigationItem(
                              index: i,
                              child: _Tab(
                                style: style,
                                item: items[i],
                                on: i == selectedIndex,
                                onPressed: onDestinationSelected == null
                                    ? null
                                    : () => onDestinationSelected!(i),
                              ),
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

/// A bar with the app's destinations, for the bottom of a phone. A [NeumorphicAppShell] has such a bar itself, and a
/// sidebar in a wide window.
///
/// ```dart
/// NeumorphicNavigationBar(items: const [NeumorphicNavItem(label: Text('Home'), icon: Icon(NeumorphicGlyphs.house))], onDestinationSelected: (index) {})
/// ```
class NeumorphicNavigationBar extends StatelessWidget {
  /// A bar with [items].
  const NeumorphicNavigationBar({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.style,
    this.onDestinationSelected,
    this.action,
    this.header,
  }) : assert(selectedIndex >= 0);

  /// The style; it overrides [NeumorphicThemeData.segmentedButtonStyle]. It is for the destinations; the theme's sizes
  /// aren't used here.
  ///
  /// Also uses `iconColor`, `overlayColor`, `alignment`, `mouseCursor`, `tapTargetSize`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// A widget above the destinations in the same bar, such as the total of a cart with its button.
  final Widget? header;

  /// The destinations, in order.
  final List<NeumorphicNavItem> items;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int>? onDestinationSelected;

  /// The main action of the app, as a button in the middle of the bar.
  final NeumorphicShellAction? action;

  /// The space round the destinations, at the top and at the ends.
  static const double _plateInset = 12;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final safe = MediaQuery.paddingOf(context);
    // The chosen plate stands one inset in from the bar's shoulders, the same at the top and the ends, and rounds by the
    // shoulders' corner less that inset: concentric in the bar, as a face moved in from its holder is. At 16 in from the
    // ends under 12 from the top, a control's 12 corner sat inside the shoulders' 20 out of round with them.
    const inset = _plateInset;
    final tabs = RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: items.length,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          inset + safe.left,
          inset,
          inset + safe.right,
          math.max(safe.bottom, 26),
        ),
        child: _BarRow(
          labels: [for (final item in items) item.short ?? item.label],
          style: style,
          act: action == null || items.isEmpty
              ? null
              : _ActKey(action: action!),
          places: [
            for (final (i, item) in items.indexed)
              RawNavigationItem(
                index: i,
                child: _Tab(
                  style: style,
                  radius: math.max(
                    NeumorphicRadii.least,
                    t.shapes.slab - inset,
                  ),
                  item: item,
                  on: i == selectedIndex,
                  onPressed: onDestinationSelected == null
                      ? null
                      : () => onDestinationSelected!(i),
                ),
              ),
          ],
        ),
      ),
    );
    // Toasts stand above the bar (ui_core's RawToasterKeepClear), and follow it as it slides in or away.
    return RawToasterKeepClear(
      child: CustomPaint(
        painter: _TabBarPainter(
          c,
          NeumorphicFlatScope.of(context),
          t.shapes.corner(t.shapes.slab),
          t.reliefDepth,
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

/// The destinations of a bar in one row, with [act] in the middle.
class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.labels,
    required this.places,
    this.style,
    this.act,
  });

  final List<Widget> labels;
  final List<Widget> places;
  final NeumorphicStyle? style;
  final Widget? act;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final t = NeumorphicTheme.of(context);
      final target = NeumorphicChromeMetrics.targetOf(context).width;
      final scaler = MediaQuery.textScalerOf(context);
      final look = neumorphicStyleOf(
        [style, neumorphicUnsized(t.segmentedButtonStyle)],
        const {WidgetState.selected},
      );
      // As heavy as the chosen one: a choice moves nothing.
      final words = t.textTheme.micro
          .copyWith(fontWeight: FontWeight.w700)
          .merge(look.textStyle);
      final names = [
        for (final label in labels)
          TextPainter.computeWidth(
            text: TextSpan(text: neumorphicStringOf(label) ?? '', style: words),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          ).ceilToDouble(),
      ];
      final n = places.length;
      // The act's key is its 44 face, never under the touch floor ([_ActKey]).
      final actWidth = act == null ? 0.0 : math.max(target, 44.0);
      double room(double gap) =>
          constraints.maxWidth -
          actWidth -
          math.max(0, n - (act == null ? 1 : 0)) * gap;
      double place(double name, double sides) =>
          math.max(target, math.max(name, look.iconSize ?? 22) + sides);
      final widest = names.fold(0.0, math.max);
      final easy =
          room(6) >=
          n * place(widest, t.density.padding(_TabFace.inset).horizontal);
      final gap = easy ? 6.0 : 2.0;
      // A hair over what they need, for what smaller letters round to.
      final sides = _TabFace.tightInset.horizontal + 1;
      var size = 1.0;
      List<double>? widths;
      if (!easy && room(gap) < n * place(widest, sides)) {
        double all(double size) =>
            names.fold(0, (sum, name) => sum + place(name * size, sides));
        if (all(1) > room(gap)) {
          var least = 0.0, most = 1.0;
          for (var i = 0; i < 16; i++) {
            size = (least + most) / 2;
            all(size) > room(gap) ? most = size : least = size;
          }
          size = least;
        }
        final over = (room(gap) - all(size)) / n;
        widths = [for (final name in names) place(name * size, sides) + over];
      }
      Widget row = _BarRoom(
        tight: !easy,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            for (final (i, place) in places.indexed) ...[
              if (i == (n + 1) ~/ 2 && act != null)
                Padding(padding: const EdgeInsets.only(top: 4), child: act),
              if (widths == null)
                Expanded(child: place)
              else
                SizedBox(width: math.max(0, widths[i]), child: place),
            ],
          ],
        ),
      );
      if (size < 1) {
        final points = words.fontSize ?? 11;
        row = MediaQuery.withClampedTextScaling(
          maxScaleFactor: scaler.scale(points) / points * size,
          child: row,
        );
      }
      return row;
    },
  );
}

/// Whether a bar has little space beside its destinations, as on a small phone.
class _BarRoom extends InheritedWidget {
  const _BarRoom({required this.tight, required super.child});

  final bool tight;

  static bool tightOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarRoom>()?.tight ?? false;

  @override
  bool updateShouldNotify(_BarRoom oldWidget) => tight != oldWidget.tight;
}

/// What a destination in the bar shows.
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

  // A word keeps a breath from its well's walls: 2 in, at large text 'Account' ran from wall to wall.
  static const inset = EdgeInsets.fromLTRB(6, 8, 6, 6);
  static const tightInset = EdgeInsets.fromLTRB(2, 8, 2, 6);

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
              color: look.foregroundColor ?? (on ? c.mark : c.textTertiary),
            ),
            // Held by its foot on the icon's shoulder, so a larger text grows it up and away from the icon: held
            // by its top, twice the text hung it down over the whole icon. It lies over the icon's corner alone.
            if (item.badge != null)
              PositionedDirectional(
                bottom: (look.iconSize ?? 22) - 12,
                start: (look.iconSize ?? 22) - 6,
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
    final dense = t.density.padding(inset);
    final pad = _BarRoom.tightOf(context)
        ? tightInset.copyWith(top: dense.top, bottom: dense.bottom)
        : dense;
    return on || _drawsFace(look)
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
        : neumorphicSized(
            look,
            Padding(
              padding: look.padding(Directionality.of(context)) ?? pad,
              child: Center(heightFactor: 1, child: column),
            ),
          );
  }
}

/// Whether a destination that isn't selected has a surface, by its style.
bool _drawsFace(RawStyleOf look) =>
    look.backgroundColor != null ||
    look.side != null ||
    look.sideColor != null ||
    look.shape != null ||
    look.depth != null ||
    look.shadows != null ||
    look.backgroundBuilder != null;

/// What a destination in the sidebar shows.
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
          color: look.foregroundColor ?? (on ? c.mark : c.textSecondary),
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
    return ConstrainedBox(
      key: item.key,
      constraints: BoxConstraints(minHeight: t.density.height(48)),
      child: on || _drawsFace(look)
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
          : neumorphicSized(
              look,
              Padding(
                padding: look.padding(Directionality.of(context)) ?? pad,
                child: row,
              ),
            ),
    );
  }
}

class _TabBarPainter extends CustomPainter {
  _TabBarPainter(this.c, this.flat, this.border, this.elevation, {this.side});

  /// The relief, or the shadows from a style.
  final NeumorphicReliefDepth elevation;

  /// The outline from a style.
  final BorderSide? side;

  /// The shape: round corners at the top, unless a style has its own.
  final OutlinedBorder border;
  final NeumorphicColors c;
  final bool flat;
  @override
  void paint(Canvas canvas, Size s) {
    final box = Offset.zero & s;
    final edge = border;
    final shape = edge is NeumorphicRoundedBorder
        ? neumorphicRound(
            RRect.fromRectAndCorners(
              box,
              topLeft: Radius.circular(edge.radius),
              topRight: Radius.circular(edge.radius),
            ),
          )
        : edge.neumorphicPath(box);
    final cast = elevation.shadows;
    if (cast != null) {
      for (final shadow in cast) {
        neumorphicPaintSoft(
          canvas,
          shape,
          shadow.offset,
          shadow.color,
          blur: shadow.blurSigma,
        );
      }
    } else if (!flat && elevation.depth > 0 && elevation.strength > 0) {
      final up = elevation.depth;
      // The bar's top edge faces the light: it casts the light up the page, as a raised part's lit side does, and
      // parts from the page by it. A dark shade cast upward would be against the light, and float the bar over the page
      // at rest (laws 2 and 6).
      neumorphicPaintSoft(
        canvas,
        shape,
        Offset(0, -10 * up),
        c.highlight.withValues(
          alpha: math.min(1, c.highlight.a * elevation.strength),
        ),
        blur: 13 * up * elevation.blur,
      );
    }
    canvas.drawPath(
      shape,
      Paint()
        ..isAntiAlias = true
        ..shader = neumorphicLinearGradient(box, 180, [
          elevation.wall(c.surfaceStart, c),
          elevation.wall(c.surfaceEnd, c),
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
      if (elevation.outline > 0 && side == null) {
        canvas.drawPath(
          shape,
          neumorphicStrokePaint(
            c.quiet.withValues(alpha: c.quiet.a * elevation.outline),
            2,
          ),
        );
      }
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
      o.elevation != elevation ||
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

  /// The corner radius; null uses the theme's for a control.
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
      hoverRelief: false,
      child: _TabFace(item: item, on: on, style: style, radius: radius),
    );
  }
}

/// The app's main action, as a round button in the bar.
class _ActKey extends StatelessWidget {
  const _ActKey({required this.action});
  final NeumorphicShellAction action;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context), c = t.colors;
    final held = neumorphicHeldKey(t);
    return NeumorphicTap(
      key: action.key,
      onPressed: () => action.onPressed(context),
      semanticLabel: action.label,
      round: true,
      shape: held,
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
                decoration: ShapeDecoration(
                  gradient: RawLinearGradient(
                    begin: c.light,
                    end: -c.light,
                    colors: [c.pigment, c.pigmentDk],
                  ),
                  shape: held ?? t.shapes.circle(44),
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
                  shape: held,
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

/// A page, with a [topBar], a [body] that scrolls and a [footer]. The [body] is usually a [NeumorphicSections].
///
/// For an app with several destinations, put its pages into a [NeumorphicAppShell].
///
/// ```dart
/// NeumorphicScaffold(topBar: NeumorphicAppBar(title: Text('A page')), body: NeumorphicSections(children: [NeumorphicRow(spans: const [7, 5], children: [a, b])]))
/// ```
class NeumorphicScaffold extends StatelessWidget {
  /// A page with [body].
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
    this.railAction,
    this.lead,
    this.actions = const [],
    this.maxWidth = neumorphicPageMaxWidth,
  }) : assert(maxWidth > 0);

  /// The content of the page.
  final Widget body;

  /// The bar at the top, usually a [NeumorphicAppBar].
  final Widget? topBar;

  /// What stays at the bottom of the page, such as a Save button. A [NeumorphicButton] in it is as wide as the page on
  /// a phone, and as wide as its label in a wider window.
  final Widget? footer;

  /// Whether the page scrolls; if false, [body] fills the height and scrolls itself.
  final bool scroll;

  /// Whether [body] takes the whole width, without margins.
  final bool fullBleed;

  /// The controller for the scrolling of the page; null creates one.
  final ScrollController? scrollController;

  /// Sections in the sidebar for this page, below the destinations, such as [NeumorphicRailSet]s. They show only in a
  /// [NeumorphicChromeScope], in a window of 1024 or wider.
  final List<Widget> rail;

  /// Widgets at the bottom of the sidebar; see [rail].
  final List<Widget> railFoot;

  /// A wide button in the sidebar, in place of the app's main action; see [rail].
  final Widget? railAction;

  /// A widget at the top of the first page on a phone or a tablet, in place of the brand, such as a back button. In a
  /// window of 1024 or wider it doesn't show.
  final Widget? lead;

  /// Buttons at the end of the top of the first page on a phone or a tablet. For a window of 1024 or wider, put them
  /// into the [topBar].
  final List<Widget> actions;

  /// The largest width of the page, with its margins. In a wider window the page is in the middle. For text and forms,
  /// 760 is a good width.
  final double maxWidth;

  /// The style; it overrides [NeumorphicThemeData.scaffoldStyle]. `padding` is for the margins of the page,
  /// `maximumSize` or `fixedSize` for its width in place of [maxWidth], and `shape` for the footer.
  ///
  /// Doesn't use `sideColor`.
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
    // What a phone's status bar takes of the page. A bar above the page keeps clear of it itself, and a page that fills
    // the window under no bar has that edge to itself.
    final status =
        sheet || barAbove || fullBleed && topBar == null && !phoneRoot
        ? 0.0
        : MediaQuery.paddingOf(context).top;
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
                padding: phoneRoot
                    ? inset
                    : inset.copyWith(top: inset.top + status),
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
                status + 12,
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
    final ground = look.backgroundColor ?? t.colors.background;
    Widget content;
    if (scroll) {
      content = ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: t.desk),
        child: SingleChildScrollView(
          controller: scrollController,
          child: NeumorphicColumn(children: [?phoneHead, column]),
        ),
      );
      if (!sheet && !barAbove) {
        // Scrolled, the page goes out under the status bar: its words never run through the clock.
        content = Stack(
          fit: StackFit.passthrough,
          children: [
            content,
            if (status > 0)
              Positioned(
                left: 0,
                top: 0,
                right: 0,
                height: status + 8,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RawLinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [ground, ground.withValues(alpha: 0)],
                        stops: [(status - 6) / (status + 8), 1],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      }
    } else {
      final head = [
        ?phoneHead,
        if (barInside)
          Padding(
            padding: EdgeInsets.fromLTRB(
              inset.left,
              inset.top + (phoneRoot ? 0 : status),
              inset.right,
              0,
            ),
            child: topBar,
          ),
      ];
      final below = fullBleed
          ? body
          : Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: measure),
                child: Padding(
                  padding: head.isEmpty
                      ? inset.copyWith(top: inset.top + status)
                      : inset,
                  child: body,
                ),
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
    if (barAbove || status > 0) {
      // The room under the status bar is taken.
      final below = content;
      content = Builder(
        builder: (context) => MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: below,
        ),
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
                neumorphicElevation(t, look),
                side: look.side,
              ),
              child: SafeArea(
                top: false,
                // From a tablet on its acts end where the page's words end, a key as wide as its words, as a slab's keys
                // stand at its end; across a phone they take the width. What fills a width, a field or a row of keys,
                // fills the column, on a desktop 360 of it.
                child: MediaQuery.widthOf(context) >= 600
                    ? onMeasure(
                        Padding(
                          padding: sheet
                              ? const EdgeInsets.fromLTRB(20, 12, 20, 12)
                              : EdgeInsets.fromLTRB(
                                  inset.left,
                                  12,
                                  inset.right,
                                  12,
                                ),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            heightFactor: 1,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: t.desk && !sheet
                                    ? 360
                                    : double.infinity,
                              ),
                              child: NeumorphicPageFoot(
                                whole: false,
                                child: footer!,
                              ),
                            ),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        child: NeumorphicPageFoot(whole: true, child: footer!),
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
    page = RawAboveKeyboard(child: page);
    return RawStatusBarScrollToTop(
      child: ColoredBox(
        color: ground,
        // The pilaster and the page are two traversal groups: Tab walks the pilaster, then the page from its top, and never
        // jumps across between rows that happen to stand level (a page's second field beside a pilaster's place).
        child: showRail
            ? Stack(
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 272 + RawNavigationSafeArea.widthOf(context),
                    ),
                    child: FocusTraversalGroup(
                      policy: RawReadingOrderTraversalPolicy(
                        requestFocusCallback: FocusTraversalGroup.maybeOf(
                          context,
                        )?.requestFocusCallback,
                      ),
                      child: page,
                    ),
                  ),
                  // Second in the tree, so its shadow falls over the page's wall.
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: 272 + RawNavigationSafeArea.widthOf(context),
                    child: FocusTraversalGroup(
                      policy: RawReadingOrderTraversalPolicy(
                        requestFocusCallback: FocusTraversalGroup.maybeOf(
                          context,
                        )?.requestFocusCallback,
                      ),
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

/// Puts a header above a page, and paints the page first.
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

  /// The brand from a [NeumorphicChromeScope].
  final NeumorphicBrand? brand;

  /// The header of a [NeumorphicAppShell], in place of the brand.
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

/// The sections of a page below each other, with the same space between them.
///
/// ```dart
/// NeumorphicSections(children: [NeumorphicPageHead(title: Text('A page')), NeumorphicRow(spans: const [7, 5], children: [a, b])])
/// ```
class NeumorphicSections extends StatelessWidget {
  /// A column of [children].
  const NeumorphicSections({super.key, required this.children, this.gap = 28})
    : assert(gap >= 0);

  /// The sections, from top to bottom.
  final List<Widget> children;

  /// The space between them.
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

/// A round back button, or with [close] a close button. A [NeumorphicAppBar] shows it by itself.
///
/// ```dart
/// NeumorphicBackButton(onPressed: () {})
/// ```
class NeumorphicBackButton extends StatelessWidget {
  /// A back button.
  const NeumorphicBackButton({
    super.key,
    this.style,
    this.close = false,
    this.onPressed,
  });

  /// Whether it closes a sheet instead of going back.
  final bool close;

  /// Called when it is pressed; null goes back.
  final VoidCallback? onPressed;

  /// The style; it overrides [NeumorphicThemeData.iconButtonStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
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

/// The bar at the top of a page, with its [title] and [actions]. A back button, or a close button in a sheet, shows by
/// itself.
///
/// ```dart
/// NeumorphicAppBar(title: Text('A page'), leading: NeumorphicAppBar.autoLeading(context, key: const ValueKey('back')))
/// ```
class NeumorphicAppBar extends StatelessWidget {
  /// An app bar with [title].
  const NeumorphicAppBar({
    super.key,
    this.style,
    this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  /// The title of the page.
  final Widget? title;

  /// A second text with the title.
  final Widget? subtitle;

  /// A widget at the start; null shows the button from [autoLeading].
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// The button for [leading] that the route needs: back on a page that was opened from another, close in a sheet, and
  /// null on the first page.
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final register = RawRoutePresentation.of(context);
    if (register == RawRoutePresentation.root) return null;
    return NeumorphicBackButton(
      key: key,
      close: register == RawRoutePresentation.sheet,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  /// The style; it overrides [NeumorphicThemeData.appBarStyle]. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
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
                // Large text in a narrow window: a key takes the room there
                // is, and its words with it.
                Flexible(child: actions[i]),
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
          child: NeumorphicFitRow(
            fill: 1,
            gap: 10,
            // The title keeps some of the line beside large words.
            fillShare: .3,
            children: [
              exit,
              Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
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
              ?end,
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

/// A picture with round corners, as wide as its place and as high as [aspect] says. While it loads, or if it can't be
/// loaded, it shows a mark in its place. For something without a picture, set [glyph].
///
/// ```dart
/// NeumorphicMedia(image: AssetImage('images/first.png'), aspect: 1, semanticLabel: 'A piece')
/// ```
///
/// ```dart
/// NeumorphicMedia(glyph: Icon(NeumorphicGlyphs.lamp), semanticLabel: 'A lamp')
/// ```
class NeumorphicMedia extends StatelessWidget {
  /// The picture [image].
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

  /// The picture, such as an `AssetImage` or a `NetworkImage`. If there is a [child], it isn't used.
  final ImageProvider? image;

  /// A picture of your own, such as an [Image].
  final Widget? child;

  /// An icon in place of a picture.
  final Widget? glyph;

  /// The width divided by the height.
  final double aspect;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// What stays in view when the picture is cropped.
  final AlignmentGeometry alignment;

  /// The width, for a small picture in a row; null takes the width it is given.
  final double? width;

  /// The style; it overrides [NeumorphicThemeData.mediaStyle].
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

/// A card with a picture above its text, such as for a product or a person. Put several into a `NeumorphicGridOf`.
///
/// ```dart
/// NeumorphicPictureCard(image: AssetImage('images/first.png'), title: Text('First piece'), subtitle: Text('Kind A'), trailing: const NeumorphicTag(label: Text('New')), onPressed: open)
/// ```
///
/// ```dart
/// NeumorphicPictureCard(glyph: Icon(NeumorphicGlyphs.armchair), title: Text('A chair'), figure: Text('62'))
/// ```
class NeumorphicPictureCard extends StatelessWidget {
  /// A card with [title].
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

  /// The style; it overrides [NeumorphicThemeData.cardStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The picture, such as an `AssetImage` or a `NetworkImage`; null shows [glyph].
  final ImageProvider? image;

  /// An icon in place of a picture.
  final Widget? glyph;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? subtitle;

  /// A number below the text, such as a price.
  final Widget? figure;

  /// A widget at the end of the last line, such as a `NeumorphicTag` or a `NeumorphicStatus`.
  final Widget? trailing;

  /// The width of the picture divided by its height.
  final double aspect;

  /// Called when it is pressed; null for a card that can't be pressed.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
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

/// Draws an icon in place of a picture.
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

/// What a page shows while it loads.
///
/// ```dart
/// NeumorphicLoadingState(semanticLabel: 'Loading rooms')
/// ```
class NeumorphicLoadingState extends StatelessWidget {
  /// A page that is loading.
  const NeumorphicLoadingState({super.key, this.style, this.semanticLabel});

  /// The name for a screen reader; null uses a text in the user's language.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.stateViewStyle]. Uses only `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `depth` and `shadows`.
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

/// What a page shows when it couldn't be loaded, with a button to try again.
///
/// ```dart
/// NeumorphicErrorState(title: Text('Could not load'), message: Text('Check your connection.'), onRetry: retry)
/// ```
class NeumorphicErrorState extends StatelessWidget {
  /// A page that says [title].
  const NeumorphicErrorState({
    super.key,
    this.style,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.icon,
  });

  /// What happened.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// Called when "Try again" is pressed; null shows no such button.
  final VoidCallback? onRetry;

  /// The label of the button; null says "Try again" in the user's language.
  final Widget? retryLabel;

  /// The icon; null shows a warning mark.
  final Widget? icon;

  /// The style; it overrides [NeumorphicThemeData.stateViewStyle].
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

/// The width of the sidebar.
const double neumorphicPilasterWidth = 272;

/// The app's navigation round its pages: a bar at the bottom of a phone or a tablet, and a sidebar in a window of 1024
/// or wider.
///
/// Each destination keeps its own pages, usually [NeumorphicScaffold]s. `Navigator.of(context).push` opens a page
/// inside the destination, and the root navigator opens one over the whole window.
///
/// ```dart
/// NeumorphicAppShell(header: const NeumorphicBrandRow(name: Text('Shelf')), destinations: const [NeumorphicDestination(label: Text('Books'), icon: Icon(NeumorphicGlyphs.house)), NeumorphicDestination(label: Text('Settings'), icon: Icon(NeumorphicGlyphs.settings))], branches: [(context) => const Text('Books'), (context) => const Text('Settings')])
/// ```
class NeumorphicAppShell extends StatefulWidget {
  /// A navigation for [destinations], each with its first page from [branches].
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

  /// The app's destinations, from two to five.
  final List<NeumorphicDestination> destinations;

  /// The first page of each destination, in the order of [destinations].
  final List<WidgetBuilder> branches;

  /// The index of the selected destination; null lets the shell keep it itself.
  final int? selectedIndex;

  /// Called with the index of the chosen destination. If it is open already, the shell goes back to its first page.
  final ValueChanged<int>? onDestinationSelected;

  /// What is at the top of the sidebar, usually a [NeumorphicBrandRow]. Without a sidebar, it is at the top of the
  /// first page of each destination.
  final Widget? header;

  /// What is at the bottom of the sidebar, such as the account.
  final Widget? footer;

  /// The keys of the destinations' navigators, to open a page from elsewhere, such as from a notification.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where "back" leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar is hidden while a page is open over the first one of a destination. The sidebar always stays.
  final bool hideBarOnPush;

  /// The width of the sidebar.
  final double sidebarWidth;

  /// The style; it overrides [NeumorphicThemeData.segmentedButtonStyle]. It is for the destinations. `padding` is the
  /// space in the bar and in the sidebar, and `maximumSize` or `fixedSize` sets the width of the sidebar.
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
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
                labels: [for (final d in widget.destinations) d.label],
                style: widget.style,
                room: look.padding(Directionality.of(context)),
              )
            : SizedBox(
                width:
                    neumorphicMostWidth(look, widget.sidebarWidth) +
                    RawNavigationSafeArea.widthOf(context),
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

/// The header of a [NeumorphicAppShell], for the first page of each destination on a phone or a tablet.
class _ShellTop extends InheritedWidget {
  const _ShellTop({required this.header, required super.child});

  final Widget? header;

  static _ShellTop? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShellTop>();

  @override
  bool updateShouldNotify(_ShellTop oldWidget) => header != oldWidget.header;
}

/// The bar of a [NeumorphicAppShell].
class _ShellBar extends StatelessWidget {
  const _ShellBar({
    required this.details,
    required this.labels,
    this.style,
    this.room,
  });

  final RawNavigationDetails details;

  /// The labels of the destinations, and their style.
  final List<Widget> labels;
  final NeumorphicStyle? style;

  /// The space round the destinations; null uses the default.
  final EdgeInsets? room;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final safe = MediaQuery.paddingOf(context);
    const inset = NeumorphicNavigationBar._plateInset;
    return CustomPaint(
      painter: _TabBarPainter(
        t.colors,
        NeumorphicFlatScope.of(context),
        t.shapes.corner(t.shapes.slab),
        t.reliefDepth,
      ),
      child: Padding(
        padding:
            room ??
            EdgeInsets.fromLTRB(
              inset + safe.left,
              inset,
              inset + safe.right,
              math.max(safe.bottom, 26),
            ),
        child: details.group(
          _BarRow(labels: labels, style: style, places: details.destinations),
        ),
      ),
    );
  }
}

/// A destination of a [NeumorphicAppShell], in the bar or in the sidebar.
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

  /// The style of the destinations.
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
