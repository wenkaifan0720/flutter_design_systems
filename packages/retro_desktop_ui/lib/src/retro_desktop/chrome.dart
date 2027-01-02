// The machine around the windows: the menu bar, the phone's strip, the desk's strip and marks, and the screen that puts
// any page on a desktop so that it has a window and that window is active.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';

import 'press.dart';
import 'component_themes.dart';
import 'parts/caps.dart';
import 'parts/face.dart';

import 'package:ui_core/ui_core.dart';

import 'glyphs.dart';

import 'controls.dart';
import 'frames.dart';
import 'heads.dart';
import 'parts/layout.dart';
import 'pixels.dart';
import 'tell.dart' show RetroDesktopCircularProgressIndicator;
import 'theme.dart';
import 'desk.dart' show RetroDesktopDesk;
import 'acts.dart' show RetroDesktopButton, RetroDesktopButtonSize;
import 'localizations.dart';
import 'host.dart';
import 'places.dart';
import 'tokens.dart';
import 'parts/glyph.dart';
import 'parts/shape_clip.dart';
import 'parts/status_bar.dart';
import 'parts/words.dart';

class _MarkPainter extends RetroDesktopPixelPainter {
  const _MarkPainter(this.c);
  final RetroDesktopColors c;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final u = s.width / 16;
    void box(double x, double y, double w, double h, Color color) =>
        px.fill(Rect.fromLTWH(x * u, y * u, w * u, h * u), color);
    box(0, 1, 11, 10, c.text);
    box(1, 2, 9, 8, c.paper);
    box(1, 2, 9, 2, c.textSecondary);
    box(5, 6, 11, 10, c.text);
    box(6, 7, 9, 8, c.paper);
    box(6, 7, 9, 2, c.textSecondary);
    box(8, 11, 5, 1, c.textSecondary);
    box(8, 13, 3, 1, c.textSecondary);
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.c != c;
}

/// Retro Desktop's logo, two windows, for beside an app's name.
///
/// ```dart
/// RetroDesktopSystemMark(size: 24)
/// ```
class RetroDesktopSystemMark extends StatelessWidget {
  /// The logo.
  const RetroDesktopSystemMark({super.key, this.size = 16});

  /// Its width and height.
  final double size;
  @override
  Widget build(BuildContext context) => retroDesktopOwnSize(
    width: size,
    height: size,
    child: RetroDesktopPixelPaint(
      painter: _MarkPainter(RetroDesktopTheme.of(context).colors),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size, defaultValue: 16));
  }
}

class _BarPainter extends RetroDesktopPixelPainter {
  const _BarPainter(this.c);
  final RetroDesktopColors c;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final r = px.snap(Offset.zero & s);
    final h = px.hair;
    px.fillExact(r.left, r.top, r.right, r.bottom, c.platinumLight);
    px.fillExact(r.left, r.top, r.right, r.top + h, c.bevelLight);
    px.fillExact(r.left, r.bottom - 2 * h, r.right, r.bottom - h, c.bevelDark);
    px.fillExact(r.left, r.bottom - h, r.right, r.bottom, c.outline);
  }

  @override
  bool shouldRepaint(_BarPainter o) => o.c != c;
}

class _InBar extends InheritedWidget {
  const _InBar({required super.child});
  @override
  bool updateShouldNotify(_InBar old) => false;
}

class _MenuCell extends StatelessWidget {
  const _MenuCell({
    required this.child,
    this.on = false,
    this.onPressed,
    this.label,
    this.cellKey,
  });
  final Widget child;
  final bool on;
  final VoidCallback? onPressed;
  final String? label;
  final Key? cellKey;
  @override
  Widget build(BuildContext context) {
    final c = RetroDesktopTheme.of(context).colors;
    final cell = DecoratedBox(
      decoration: ShapeDecoration(
        shape: RetroDesktopTheme.of(context).shapes.small,
        color: on ? c.highlight : const Color(0x00000000),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
        ),
        child: Center(widthFactor: 1, child: child),
      ),
    );
    if (onPressed == null) return KeyedSubtree(key: cellKey, child: cell);
    final shape = RetroDesktopTheme.of(context).shapes.small;
    return RetroDesktopPressable(
      button: true,
      selected: on,
      label: label,
      key: cellKey,
      onPressed: onPressed,
      // The cells stand side by side across the bar, the bar's edges at their
      // top and foot: the ring keeps inside the cell, in the words' ink on the
      // chosen place's highlight, so it shows whole and crosses no neighbour.
      builder: (context, states) => retroDesktopJoinedRing(
        shape: shape,
        insideColor: on ? c.onHighlight : null,
        child: cell,
      ),
    );
  }
}

class _MenuBar extends StatelessWidget {
  const _MenuBar({
    required this.brand,
    this.chrome,
    this.active = 0,
    this.utility = const [],
    this.who,
    this.action,
    this.leading,
    this.actions = const [],
    this.places,
  });
  final String brand;

  /// What the app's frame gives to this bar.
  final RetroDesktopChromeScope? chrome;
  final int active;
  final List<RetroDesktopUtility> utility;
  final String? who;
  final RetroDesktopAppAction? action;
  final Widget? leading;
  final List<Widget> actions;

  /// The pages as the app's frame has built them, in place of the bar's own.
  final Widget? places;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final nav = chrome?.nav ?? const [];
    final top = MediaQuery.paddingOf(context).top;
    final room = math.max(
      RetroDesktopReach.least(context),
      MediaQuery.textScalerOf(context).scale(18) + 8,
    );
    final menu = t.textTheme.chrome;
    Widget? fact(RetroDesktopUtility u) {
      final icon = u.icon == null
          ? null
          : retroDesktopGlyph(
              u.icon,
              size: 15,
              color: u.highlighted ? c.highlight : c.text,
            );
      if (!t.desk && icon != null) return _MenuCell(child: icon);
      return _MenuCell(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              icon,
              const SizedBox(width: RetroDesktopSpacing.s6),
            ],
            RetroDesktopCaps(
              Text(u.text, style: menu, maxLines: 1, softWrap: false),
            ),
          ],
        ),
      );
    }

    final name = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const RetroDesktopSystemMark(),
        if (brand.isNotEmpty) ...[
          const SizedBox(width: RetroDesktopSpacing.s6),
          Flexible(
            child: Text(
              brand,
              style: t.textTheme.pixel(17, 16),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
    final start = <Widget>[
      if (leading != null) _InBar(child: leading!),
      Padding(
        padding: const EdgeInsetsDirectional.only(
          start: RetroDesktopSpacing.s6,
          end: RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
        ),
        child: name,
      ),
      if (places != null)
        places!
      else if (t.desk)
        for (var i = 0; i < nav.length; i++)
          _MenuCell(
            cellKey: nav[i].key,
            on: i == active,
            label: nav[i].label,
            onPressed: nav[i].onPressed,
            child: RetroDesktopCaps(
              Text(
                nav[i].label,
                style: menu.copyWith(
                  color: i == active ? c.onHighlight : c.text,
                ),
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
    ];
    final end = <Widget>[
      for (final u in utility) ?fact(u),
      for (final a in actions) _InBar(child: a),
      if (action != null && t.desk)
        _MenuCell(
          cellKey: action!.key,
          label: action!.label,
          onPressed: action!.onPressed,
          child: retroDesktopGlyph(
            action!.icon,
            size: 15,
            color: action!.accent ? c.highlight : c.text,
          ),
        ),
      if (who != null)
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
            end: RetroDesktopSpacing.s4,
          ),
          child: Center(child: RetroDesktopMonogram(who!)),
        ),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: retroDesktopStatusBarOver(c.platinumLight),
      child: RetroDesktopPixelPaint(
        painter: _BarPainter(c),
        child: Padding(
          padding: EdgeInsets.only(top: top, bottom: RetroDesktopSpacing.px),
          child: SizedBox(
            height: room,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: t.desk ? 10 : 6,
                end: t.desk ? 8 : 6,
              ),
              child: DefaultTextStyle(
                style: menu,
                child: RetroDesktopFitRow(
                  fill: 0,
                  gap: 0,
                  fillShare: .4,
                  children: [
                    // A bar too narrow for its menus cuts them off rather than overflow.
                    SizedBox(
                      height: room,
                      child: ClipRect(child: _StartRow(children: start)),
                    ),
                    if (end.isNotEmpty)
                      SizedBox(
                        height: room,
                        // No scrollbar over the controls, as over a strip of tabs.
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(scrollbars: false),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: end,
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
      ),
    );
  }
}

class _StartRow extends StatelessWidget {
  const _StartRow({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => OverflowBox(
    alignment: AlignmentDirectional.centerStart,
    maxWidth: double.infinity,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _StripPainter extends RetroDesktopPixelPainter {
  const _StripPainter(this.c);
  final RetroDesktopColors c;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final r = px.snap(Offset.zero & s);
    final h = px.hair;
    px.fillExact(r.left, r.top, r.right, r.bottom, c.platinum);
    px.fillExact(r.left, r.top, r.right, r.top + h, c.outline);
    px.fillExact(r.left, r.top + h, r.right, r.top + 2 * h, c.bevelLight);
  }

  @override
  bool shouldRepaint(_StripPainter o) => o.c != c;
}

class _GripPainter extends RetroDesktopPixelPainter {
  const _GripPainter(this.c, {this.width = 4});
  final RetroDesktopColors c;
  final double width;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    px.bevel(Offset.zero & s, c.bevelLight, c.bevelDark);
    final line = c.brightness == Brightness.dark
        ? const Color(0xFF000000)
        : c.bevelDarker;
    final h = px.hair;
    final x0 = px.x((s.width - width) / 2);
    final x1 = px.x((s.width + width) / 2);
    var y = px.y(s.height / 2 - 5);
    for (var i = 0; i < 3; i++) {
      px.fillExact(x0, y, x1, y + h, line);
      px.fillExact(x0, y + h, x1, y + 2 * h, c.bevelLight);
      y = px.y(s.height / 2 - 5 + (i + 1) * 4);
    }
  }

  @override
  bool shouldRepaint(_GripPainter o) => o.c != c || o.width != width;
}

/// The app's pages in a bar at the bottom of a phone.
///
/// A [RetroDesktopAppShell] shows it by itself, and has them in the menu bar on a wide window.
///
/// ```dart
/// RetroDesktopNavigationBar(items: const [RetroDesktopNavItem(label: 'Files', short: 'Files', icon: Icon(RetroDesktopGlyphs.folder))], onDestinationSelected: (_) {})
/// ```
class RetroDesktopNavigationBar extends StatelessWidget {
  /// A bar with [items].
  const RetroDesktopNavigationBar({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.action,
    this.onDestinationSelected,
    this.style,
  }) : assert(selectedIndex >= 0);

  /// The pages.
  final List<RetroDesktopNavItem> items;

  /// Called with the page that is pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// The open page.
  final int selectedIndex;

  /// The main action of the app, a button in the middle of the bar.
  final RetroDesktopAppAction? action;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    Widget destination(RetroDesktopNavItem item, int index) =>
        RawNavigationItem(
          index: index,
          child: RetroDesktopPressable(
            key: item.key,
            label: item.label,
            value: item.badgeLabel,
            selected: index == selectedIndex,
            onPressed: onDestinationSelected == null
                ? item.onPressed
                : () => onDestinationSelected!(index),
            builder: (context, states) => retroDesktopSurface(
              states: states,
              style: style,
              component: t.navigationBarTheme.over(
                RetroDesktopStyle(
                  textStyle: WidgetStatePropertyAll(t.textTheme.pixel(16, 14)),
                  minimumSize: const WidgetStatePropertyAll(Size(0, 50)),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: RetroDesktopSpacing.s2,
                vertical: RetroDesktopSpacing.s4,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  retroDesktopGlyph(item.icon),
                  const SizedBox(height: RetroDesktopSpacing.s4),
                  Text(item.short, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        );
    Widget actionButton(RetroDesktopAppAction a) => RetroDesktopIconButton(
      a.icon,
      semanticLabel: a.label,
      key: a.key,
      onPressed: a.onPressed,
    );
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (action != null && i == (items.length + 1) ~/ 2) {
        children.add(actionButton(action!));
      }
      children.add(Expanded(child: destination(items[i], i)));
    }
    if (action != null && items.length <= 1) {
      children.add(actionButton(action!));
    }
    // Notices stand above the bar (ui_core's RawToasterKeepClear), and follow it as it comes and goes.
    return RawToasterKeepClear(
      child: RawNavigationGroup(
        mode: RawNavigationMode.bar,
        selectedIndex: selectedIndex,
        count: items.length,
        child: retroDesktopSurface(
          states: const {},
          style: style,
          component: t.navigationBarTheme.over(
            RetroDesktopStyle(
              backgroundColor: WidgetStatePropertyAll(c.platinum),
            ),
          ),
          scale: RetroDesktopSurfaceScale.surface,
          padding: EdgeInsets.fromLTRB(
            8,
            7,
            8,
            8 + MediaQuery.paddingOf(context).bottom,
          ),
          // On a wide screen the destinations keep a phone's spacing, centred,
          // rather than each spreading a third of the screen.
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 168.0 * (items.length + (action == null ? 0 : 1)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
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
      ..add(IterableProperty<RetroDesktopNavItem>('items', items))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        DiagnosticsProperty<RetroDesktopAppAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A fact in a [RetroDesktopDeskStrip].
class RetroDesktopStripItem {
  /// A fact that says [text].
  const RetroDesktopStripItem(this.text, {this.icon, this.highlighted = false});

  /// Its text.
  final String text;

  /// Its icon.
  final Widget? icon;

  /// Whether it is highlighted.
  final bool highlighted;
}

class _ModulePainter extends RetroDesktopPixelPainter {
  const _ModulePainter(this.c);
  final RetroDesktopColors c;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    // Its rule at its end, beside the next module (its padding's end side).
    final r = px.snap(Offset.zero & s);
    final w = px.hairX;
    px.lit(r, () {
      px.fillExact(r.right - w, r.top, r.right, r.bottom, c.control);
      px.bevel(
        Rect.fromLTRB(r.left, r.top, r.right - w, r.bottom),
        c.bevelLight,
        c.bevelDark,
      );
    });
  }

  @override
  bool shouldRepaint(_ModulePainter o) => o.c != c;
}

/// A bar at the bottom of a desktop with three to five facts about the app, such as whether it is online.
///
/// It isn't shown on a phone, so put important facts into a window too.
///
/// ```dart
/// RetroDesktopDeskStrip(items: const [RetroDesktopStripItem('Sunrise 07:22', icon: Icon(RetroDesktopGlyphs.sunrise), highlighted: true), RetroDesktopStripItem('SW 24 km/h', icon: Icon(RetroDesktopGlyphs.wind))])
/// ```
class RetroDesktopDeskStrip extends StatelessWidget {
  /// A bar with [items].
  const RetroDesktopDeskStrip({super.key, required this.items, this.style});

  /// The facts.
  final List<RetroDesktopStripItem> items;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    // No shadow: the strip lies on the desk, and only a window casts one (the light law). It is as long as its modules
    // and ends at its grip tab, as the period's strip did: stretched across its column, the tab stood mid-way as a
    // stray mark before an empty run.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: retroDesktopSurface(
        states: const {},
        component: t.toolbarTheme,
        style: style,
        scale: RetroDesktopSurfaceScale.surface,
        padding: EdgeInsets.zero,
        // No scrollbar over the controls, as over a strip of tabs.
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: RetroDesktopSpacing.px,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: 25 * t.density.vertical),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final m in items)
                      RetroDesktopPixelPaint(
                        painter: _ModulePainter(c),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            9,
                            0,
                            11,
                            0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (m.icon != null) ...[
                                retroDesktopGlyph(
                                  m.icon,
                                  size: 14,
                                  color: m.highlighted
                                      ? c.highlight
                                      : c.textSecondary,
                                ),
                                const SizedBox(width: RetroDesktopSpacing.s6),
                              ],
                              Text(
                                m.text,
                                style: t.textTheme.chrome,
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ],
                          ),
                        ),
                      ),
                    SizedBox(
                      width: 13,
                      child: RetroDesktopPixelPaint(
                        painter: _GripPainter(c, width: 5),
                      ),
                    ),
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
      ..add(IterableProperty<RetroDesktopStripItem>('items', items))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// --- An app's tabs, page and shell. ---

/// The app's navigation: a bar at the bottom of a phone, and a menu bar at the top of a window from 1024 wide.
///
/// [RetroDesktopAppShell.branches] gives each destination pages of its own; the other one is for a [body] of yours,
/// such as that of a router. For another width, or a rail or a sidebar, set [modeForWidth].
///
/// ```dart
/// RetroDesktopAppShell.branches(brand: 'Shelf', destinations: const [RetroDesktopNavItem(label: 'Books', short: 'Books', icon: Icon(RetroDesktopGlyphs.folder)), RetroDesktopNavItem(label: 'Settings', short: 'Settings', icon: Icon(RetroDesktopGlyphs.settings))], selectedIndex: place, onDestinationSelected: (index) => setState(() => place = index), branches: [(context) => const Text('Books'), (context) => const Text('Settings')])
/// ```
class RetroDesktopAppShell extends StatelessWidget {
  /// A navigation around [body].
  const RetroDesktopAppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.brand,
    this.action,
    this.utility = const [],
    this.initials,
    this.modeForWidth = RetroDesktopAppShell.modeFor,
    this.showNavigation = true,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// A navigation whose destinations each keep their own pages. A page pushed with `Navigator.of(context).push` opens
  /// inside it.
  const RetroDesktopAppShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.brand,
    this.action,
    this.utility = const [],
    this.initials,
    this.modeForWidth = RetroDesktopAppShell.modeFor,
    this.showNavigation = true,
  }) : body = null;

  /// The default of [modeForWidth]: a bar at the bottom below 1024, and a menu bar from there.
  static RawNavigationMode modeFor(double width) =>
      width < retroDesktopDeskWidth
      ? RawNavigationMode.bar
      : RawNavigationMode.top;

  /// The app's pages. The menu bar and a screen reader use the `label` of each, a phone's bar its `short` one. Its
  /// `onPressed` isn't called.
  final List<RetroDesktopNavItem> destinations;

  /// The open page.
  final int selectedIndex;

  /// Called with the page that is chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The content; null with [RetroDesktopAppShell.branches].
  final Widget? body;

  /// Builds the first page of each destination; null with a [body].
  final List<WidgetBuilder>? branches;

  /// The keys of the destinations' navigators, to open a page from elsewhere, such as from a notification.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where "back" leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar at the bottom of a phone is hidden while another page is open.
  final bool hideBarOnPush;

  /// The app's name, at the start of the menu bar.
  final String? brand;

  /// The main action of the app.
  final RetroDesktopAppAction? action;

  /// Small facts at the end of the menu bar, such as whether the app is synced.
  final List<RetroDesktopUtility> utility;

  /// The initials of the user, at the end of the menu bar.
  final String? initials;

  /// Which navigation there is at a width; null takes [modeFor].
  final RawNavigationModeForWidth modeForWidth;

  /// Whether the bar at the bottom of a phone is shown.
  final bool showNavigation;

  @override
  Widget build(BuildContext context) {
    final places = [
      for (final d in destinations)
        RawNavigationDestination(
          label: d.badgeLabel == null ? d.label : '${d.label}, ${d.badgeLabel}',
          // The look draws each place from its item (destination below); the shell draws nothing of this glyph.
          icon: const SizedBox.shrink(),
        ),
    ];
    Widget destination(
      BuildContext context,
      RawNavigationDestination place,
      RawDestinationDetails details,
    ) {
      final item = destinations[details.index];
      return KeyedSubtree(
        key: item.key,
        child: details.mode == RawNavigationMode.top
            ? _MenuPlace(item: item, states: details.states)
            : _StripPlace(
                item: item,
                states: details.states,
                wide: details.mode == RawNavigationMode.sidebar,
              ),
      );
    }

    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        switch (details.mode) {
          RawNavigationMode.top => _MenuBar(
            brand: brand ?? '',
            action: action,
            utility: utility,
            who: initials,
            places: details.group(
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: details.destinations,
              ),
            ),
          ),
          RawNavigationMode.bar => _ShellStrip(
            details: details,
            action: action,
          ),
          RawNavigationMode.rail || RawNavigationMode.sidebar => _ShellColumn(
            details: details,
            action: action,
            width: details.mode == RawNavigationMode.rail ? 96 : 220,
          ),
        };
    final branches = this.branches;
    return RetroDesktopDesk(
      child: RetroDesktopChromeScope(
        brand: brand ?? '',
        nav: destinations,
        active: selectedIndex,
        action: action,
        utility: utility,
        initials: initials,
        shellDrawn: true,
        child: branches == null
            ? RawAdaptiveShell(
                destinations: places,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinationBuilder: destination,
                navigationBuilder: navigation,
                modeForWidth: modeForWidth,
                showNavigation: showNavigation,
                body: body!,
              )
            : RawAdaptiveShell.branches(
                destinations: places,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinationBuilder: destination,
                navigationBuilder: navigation,
                modeForWidth: modeForWidth,
                showNavigation: showNavigation,
                hideBarOnPush: hideBarOnPush,
                backBehavior: backBehavior,
                navigatorKeys: navigatorKeys,
                branches: branches,
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RetroDesktopNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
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
          ifTrue: 'bar hidden on push',
        ),
      )
      ..add(StringProperty('brand', brand, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopAppAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<RetroDesktopUtility>(
          'utility',
          utility,
          defaultValue: const [],
        ),
      )
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawNavigationModeForWidth>(
          'modeForWidth',
          modeForWidth,
          ifPresent: modeForWidth == RetroDesktopAppShell.modeFor
              ? null
              : 'custom',
        ),
      )
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
          defaultValue: true,
        ),
      );
  }
}

// A place in the menu bar: its label, in the highlight while it is the current one; the keyboard's ring inside the
// cell.
class _MenuPlace extends StatelessWidget {
  const _MenuPlace({required this.item, required this.states});
  final RetroDesktopNavItem item;
  final Set<WidgetState> states;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final on = states.contains(WidgetState.selected);
    final menu = t.textTheme.chrome;
    return retroDesktopJoinedRing(
      shape: t.shapes.small,
      focused: states.contains(WidgetState.focused),
      insideColor: on ? c.onHighlight : null,
      child: _MenuCell(
        on: on,
        child: RetroDesktopCaps(
          Text(
            item.label,
            style: menu.copyWith(color: on ? c.onHighlight : c.text),
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ),
    );
  }
}

// A place in the strip: a raised button, its glyph over its short name, lit like a pressed key while it is the current
// one; in a sidebar its glyph beside its name.
class _StripPlace extends StatelessWidget {
  const _StripPlace({
    required this.item,
    required this.states,
    this.wide = false,
  });
  final RetroDesktopNavItem item;
  final Set<WidgetState> states;
  final bool wide;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final words = Text(
      wide ? item.label : item.short,
      textAlign: wide ? TextAlign.start : TextAlign.center,
      maxLines: wide ? 1 : null,
      overflow: wide ? TextOverflow.ellipsis : null,
    );
    // The keyboard's ring inside the place, as a folder tab draws it: the places stand side by side, and the shell's
    // pressable stands no highlight claim for the surface to answer. In the lit place it takes the colour on the
    // highlight, so it shows.
    return retroDesktopJoinedRing(
      shape: t.shapes.small,
      focused: states.contains(WidgetState.focused),
      outlineWidth: retroDesktopEdgeWidth(t),
      insideColor: states.contains(WidgetState.selected)
          ? t.colors.onHighlight
          : null,
      child: retroDesktopSurface(
        states: states,
        component: t.navigationBarTheme.over(
          RetroDesktopStyle(
            textStyle: WidgetStatePropertyAll(t.textTheme.pixel(16, 14)),
            minimumSize: const WidgetStatePropertyAll(Size(0, 50)),
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: wide ? RetroDesktopSpacing.s10 : RetroDesktopSpacing.s2,
          vertical: RetroDesktopSpacing.s4,
        ),
        child: wide
            ? Row(
                children: [
                  retroDesktopGlyph(item.icon),
                  const SizedBox(width: RetroDesktopSpacing.s8),
                  Expanded(child: words),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  retroDesktopGlyph(item.icon),
                  const SizedBox(height: RetroDesktopSpacing.s4),
                  words,
                ],
              ),
      ),
    );
  }
}

// The shell's strip at a phone's foot: the places' buttons across it, the act a square button over a gap in their
// middle, outside the tab bar a screen reader hears (which holds the places alone). Notices stand above it.
class _ShellStrip extends StatelessWidget {
  const _ShellStrip({required this.details, required this.action});
  final RawNavigationDetails details;
  final RetroDesktopAppAction? action;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final act = action;
    final count = details.destinations.length;
    final middle = (count + 1) ~/ 2;
    final slots = act == null ? count : count + 1;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (act != null && i == middle) const Spacer(),
          Expanded(child: details.destinations[i]),
        ],
        if (act != null && middle >= count) const Spacer(),
      ],
    );
    return RawToasterKeepClear(
      child: retroDesktopSurface(
        states: const {},
        component: t.navigationBarTheme.over(
          RetroDesktopStyle(
            backgroundColor: WidgetStatePropertyAll(c.platinum),
          ),
        ),
        scale: RetroDesktopSurfaceScale.surface,
        padding: EdgeInsets.fromLTRB(
          8,
          7,
          8,
          8 + MediaQuery.paddingOf(context).bottom,
        ),
        // On a wide screen the places keep a phone's spacing, centred, rather than each spreading over the screen.
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 168.0 * slots),
            child: act == null
                ? details.group(row)
                : LayoutBuilder(
                    builder: (context, box) {
                      final slot = box.maxWidth / slots;
                      return Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [
                          details.group(row),
                          PositionedDirectional(
                            start: slot * middle,
                            width: slot,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: RetroDesktopIconButton(
                                act.icon,
                                semanticLabel: act.label,
                                key: act.key,
                                onPressed: act.onPressed,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

// A rail or a sidebar, when an app's modeForWidth picks one: the strip's buttons down the start on the platinum
// surface, the act at the head.
class _ShellColumn extends StatelessWidget {
  const _ShellColumn({
    required this.details,
    required this.action,
    required this.width,
  });
  final RawNavigationDetails details;
  final RetroDesktopAppAction? action;
  final double width;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final act = action;
    return SizedBox(
      width: width + RawNavigationSafeArea.widthOf(context),
      child: retroDesktopSurface(
        states: const {},
        component: t.navigationBarTheme.over(
          RetroDesktopStyle(
            backgroundColor: WidgetStatePropertyAll(c.platinum),
          ),
        ),
        scale: RetroDesktopSurfaceScale.surface,
        padding: EdgeInsets.fromLTRB(
          8,
          8 + MediaQuery.paddingOf(context).top,
          8,
          8,
        ),
        child: RawNavigationSafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (act != null) ...[
                Center(
                  child: RetroDesktopIconButton(
                    act.icon,
                    semanticLabel: act.label,
                    key: act.key,
                    onPressed: act.onPressed,
                  ),
                ),
                const SizedBox(height: RetroDesktopSpacing.s12),
              ],
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  child: details.group(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: RetroDesktopSpacing.s6,
                      children: details.destinations,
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

// A page's fact in its own bar under the shell's menu bar: its glyph, then its words.
class _PageFact extends StatelessWidget {
  const _PageFact(this.fact);
  final RetroDesktopUtility fact;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final style = t.textTheme.meta;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: RetroDesktopSpacing.s8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (fact.icon != null) ...[
            retroDesktopGlyph(
              fact.icon,
              size: 15,
              color: fact.highlighted ? c.highlight : c.text,
            ),
            const SizedBox(width: RetroDesktopSpacing.s4),
          ],
          Text(fact.text, style: style, maxLines: 1, softWrap: false),
        ],
      ),
    );
  }
}

/// A page: a menu bar with a desktop of windows below it.
///
/// Its [body] is usually a [RetroDesktopDesktop]. Anything else is put into one window, with the title of [appBar]. In
/// a sheet there is only the content.
///
/// ```dart
/// RetroDesktopScaffold(appBar: RetroDesktopAppBar(title: Text('Today')), body: RetroDesktopDesktop(active: 'Today', tiles: [RetroDesktopWindowColumn(span: 8, windows: [RetroDesktopWindow(title: Text('Today'), child: hero)]), RetroDesktopWindowColumn(span: 4, windows: [RetroDesktopWindow(title: Text('Recent'), child: list)])]))
/// ```
class RetroDesktopScaffold extends StatelessWidget {
  /// A page with [body].
  const RetroDesktopScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.scrollController,
    this.initials,
    this.utility = const [],
  });

  /// The content.
  final Widget body;

  /// Usually a [RetroDesktopAppBar], with the page's title and its buttons. Any other widget is shown above the page.
  final Widget? appBar;

  /// What stays at the bottom of the page, such as a Save button.
  final Widget? footer;

  /// Whether the page scrolls; if false, [body] fills the height and scrolls itself.
  final bool scroll;

  /// Whether [body] takes the whole width, without a window around it.
  final bool fullBleed;

  /// Scrolls the page from your code.
  final ScrollController? scrollController;

  /// The initials of the user, at the end of the page's bar. For the whole app, use [RetroDesktopAppShell.initials].
  final String? initials;

  /// Small facts at the end of the page's bar. For the whole app, use [RetroDesktopAppShell.utility].
  final List<RetroDesktopUtility> utility;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final chrome = RetroDesktopChromeScope.maybeOf(context);
    final presentation = RawRoutePresentation.of(context);
    final sheet = presentation == RawRoutePresentation.sheet;
    final bar = appBar is RetroDesktopAppBar
        ? appBar! as RetroDesktopAppBar
        : null;
    if (sheet) return _sheetBody(context, t);

    final leading =
        bar?.leading ??
        (presentation == RawRoutePresentation.root
            ? null
            : RetroDesktopAppBar.autoLeading(context));
    final actions = bar?.actions ?? const <Widget>[];
    final who = initials ?? chrome?.initials;
    final facts = [...?chrome?.utility, ...utility];
    // Under a RetroDesktopAppShell on a desk the shell draws the menu bar: the page's own bar stands under it with its
    // way back, its title and subtitle, its actions and its facts, when it has any of them.
    final underShell = chrome != null && chrome.shellDrawn && t.desk;
    // The scaffold draws the page's window unless the page brings its own (a window or a desk of them) or none: its
    // subtitle then stands in the window's info strip, under its title, as a file browser window's count did.
    final drawsWindow =
        !fullBleed &&
        body is! RetroDesktopWindow &&
        body is! RetroDesktopDesktop;
    final barSubtitle = drawsWindow ? null : bar?.subtitle;
    // On a desk, where the page's window stands (a desk of them: where its windows stand): the page's bar and its
    // footer keep to it.
    final desk = body;
    final (double, double) Function(double width)? column = fullBleed
        ? null
        : !scroll
        ? (w) => (RetroDesktopSpacing.s24, w - RetroDesktopSpacing.s24)
        : desk is RetroDesktopDesktop
        ? (w) => _deskColumn(w, desk)
        : _pageColumn;
    final showBar =
        chrome != null ||
        leading != null ||
        actions.isNotEmpty ||
        who != null ||
        facts.isNotEmpty;
    final Widget? head;
    if (underShell) {
      final own =
          leading != null ||
          actions.isNotEmpty ||
          initials != null ||
          utility.isNotEmpty ||
          barSubtitle != null;
      final pageBar = RetroDesktopAppBar(
        // The window the scaffold draws carries the page's title in its title bar: the bar over it says it once.
        title: drawsWindow ? null : bar?.title,
        subtitle: barSubtitle,
        leading: leading,
        style: bar?.style,
        actions: [
          ...actions,
          for (final u in utility) _PageFact(u),
          if (initials != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: RetroDesktopSpacing.s8,
              ),
              child: Center(child: RetroDesktopMonogram(initials!)),
            ),
        ],
      );
      head = !own
          ? null
          : column == null
          ? pageBar
          : LayoutBuilder(
              builder: (context, box) {
                final (start, end) = column(box.maxWidth);
                return _PageInset(
                  width: box.maxWidth,
                  start: start,
                  end: end,
                  child: pageBar,
                );
              },
            );
    } else {
      head = !showBar
          ? null
          : _MenuBar(
              brand: chrome?.brand ?? '',
              chrome: chrome,
              active: chrome?.active ?? 0,
              action: chrome?.action,
              who: who,
              utility: facts,
              leading: leading,
              actions: actions,
            );
    }
    final other = bar == null ? appBar : null;
    final Widget windowTitle = bar?.title ?? Text(chrome?.brand ?? '');

    // With no bar over it, the page's window keeps clear of the phone's status bar.
    final clear = head == null && other == null && chrome == null && !fullBleed
        ? MediaQuery.paddingOf(context).top
        : 0.0;

    Widget content;
    if (!scroll || fullBleed && !scroll) {
      // The window fills what's left, for a body that scrolls itself.
      content = fullBleed
          ? body
          : Padding(
              padding: t.desk
                  ? const EdgeInsets.all(RetroDesktopSpacing.s24)
                  : const EdgeInsets.all(RetroDesktopSpacing.s12),
              child: RetroDesktopWindowScope(
                active: true,
                compact: true,
                child: body is RetroDesktopWindow
                    ? body
                    : RetroDesktopWindow(
                        title: windowTitle,
                        info: bar?.subtitle,
                        fills: true,
                        child: body,
                      ),
              ),
            );
    } else {
      final Widget page = fullBleed
          ? body
          : switch (body) {
              RetroDesktopDesktop() => body,
              RetroDesktopWindow() => RetroDesktopDesktop(
                tiles: [
                  RetroDesktopWindowColumn(span: 8, windows: [body]),
                ],
              ),
              _ => RetroDesktopDesktop(
                tiles: [
                  RetroDesktopWindowColumn(
                    span: 8,
                    windows: [
                      RetroDesktopWindow(
                        title: windowTitle,
                        info: bar?.subtitle,
                        // Keeps its state where a phone's page becomes a desk.
                        child: KeyedSubtree(
                          key: GlobalObjectKey(context),
                          child: body,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            };
      content = _PageScroll(fill: t.desk && !fullBleed, child: page);
    }
    // The page under a bar, which has kept clear of the status bar, or under the room left for it.
    if (clear > 0 || head != null || other != null) {
      final page = content;
      content = Builder(
        builder: (context) => MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: page,
        ),
      );
    }
    final screen = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(child: _DesktopBackground(colors: c)),
        ),
        RawAboveKeyboard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?head,
              ?other,
              if (clear > 0) SizedBox(height: clear),
              Expanded(
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    // No soft shadow under the menu bar: the bar ends in its
                    // one-pixel rule, and the only shadow in the look is a
                    // window's hard one.
                    Positioned.fill(child: content),
                  ],
                ),
              ),
              if (footer != null) _Foot(column: column, child: footer!),
            ],
          ),
        ),
      ],
    );
    return scroll
        ? _ScrollingPage(controller: scrollController, child: screen)
        : RawStatusBarScrollToTop(child: screen);
  }

  Widget _sheetBody(BuildContext context, RetroDesktopThemeData t) {
    final inset = t.desk
        ? const EdgeInsets.fromLTRB(
            RetroDesktopSpacing.s16,
            RetroDesktopSpacing.s14,
            RetroDesktopSpacing.s16,
            RetroDesktopSpacing.s18,
          )
        : const EdgeInsets.fromLTRB(
            RetroDesktopSpacing.s12,
            RetroDesktopSpacing.s12,
            RetroDesktopSpacing.s12,
            RetroDesktopSpacing.s18,
          );
    final inner = fullBleed ? body : Padding(padding: inset, child: body);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?appBar,
        Flexible(
          child: scroll
              ? ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: inner,
                  ),
                )
              : inner,
        ),
        if (footer != null) _Foot(child: footer!),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifFalse: 'scroll: false'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(
        IterableProperty<RetroDesktopUtility>(
          'utility',
          utility,
          defaultValue: const [],
        ),
      );
  }
}

/// Where the window of a page starts and ends on a desktop.
(double, double) _pageColumn(double width, {int span = 8}) {
  const pad = 24.0, gutter = 24.0, most = 1680.0;
  final grid = math.min(width - 2 * pad, most);
  final unit = (grid + gutter) / 12;
  return (pad, (pad + span * unit - gutter).roundToDouble());
}

/// Where the windows of a [RetroDesktopDesktop] start and end.
(double, double) _deskColumn(double width, RetroDesktopDesktop desk) {
  const pad = 24.0, gutter = 24.0, most = 1680.0, rail = 96.0;
  final room = desk.marks == null ? gutter : rail + gutter;
  final grid = math.min(width - pad - room, most);
  final sum = desk.tiles.fold<int>(0, (a, tile) => a + tile.span);
  if (sum == 0) return (pad, pad + grid);
  final columns = desk.tiles.length == 1 && sum < 12 ? 12 : sum;
  final unit = (grid + gutter) / columns;
  return (pad, (pad + sum * unit - gutter).roundToDouble());
}

/// Tells a page's bar where its window is.
class _PageInset extends InheritedWidget {
  const _PageInset({
    required this.width,
    required this.start,
    required this.end,
    required super.child,
  });

  /// The width of the bar, and where the window starts and ends.
  final double width, start, end;
  @override
  bool updateShouldNotify(_PageInset old) =>
      old.width != width || old.start != start || old.end != end;
}

class _Foot extends StatelessWidget {
  const _Foot({required this.child, this.column});
  final Widget child;

  /// Where the window starts and ends for a width; null for a page without one.
  final (double, double) Function(double width)? column;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final keys = Align(
      alignment: AlignmentDirectional.centerEnd,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: child,
      ),
    );
    // Notices stand above a page's footer, as above the navigation bar.
    return RawToasterKeepClear(
      child: RetroDesktopPixelPaint(
        painter: _StripPainter(t.colors),
        child: SafeArea(
          top: false,
          child: !t.desk
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                    RetroDesktopSpacing.s12,
                    RetroDesktopSpacing.s10,
                    RetroDesktopSpacing.s12,
                    RetroDesktopSpacing.s10,
                  ),
                  // At its end, as on a desk and as a dialog's buttons stand at its end.
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    heightFactor: 1,
                    child: child,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: RetroDesktopSpacing.s24,
                    vertical: RetroDesktopSpacing.s10,
                  ),
                  // At the end of the page's window, as the page's bar keeps to it: the keys stand under the form they
                  // act on, a button its own width, a row of them at most 360, as a dialog's buttons stand at its end.
                  // A page with no window of its own (full bleed, a sheet) keeps them at the strip's end.
                  child: column == null
                      ? keys
                      : LayoutBuilder(
                          builder: (context, box) {
                            final width =
                                box.maxWidth + 2 * RetroDesktopSpacing.s24;
                            final (_, end) = column!(width);
                            return Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: math.max(
                                  0,
                                  width - end - RetroDesktopSpacing.s24,
                                ),
                              ),
                              child: keys,
                            );
                          },
                        ),
                ),
        ),
      ),
    );
  }
}

/// Lets a page scroll. Its windows are at least as high as the screen.
class _PageScroll extends StatelessWidget {
  const _PageScroll({required this.child, required this.fill});
  final Widget child;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final scroller = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        primary: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: fill ? box.maxHeight : 0),
          child: child,
        ),
      ),
    );
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: t.desk
          ? RawScrollbar(
              controller: PrimaryScrollController.of(context),
              thumbColor: c.bevelDarker,
              thickness: 8,
              radius: Radius.zero,
              child: scroller,
            )
          : scroller,
    );
  }
}

/// Scrolls a page to its top when the status bar of an iPhone is tapped.
class _ScrollingPage extends StatefulWidget {
  const _ScrollingPage({required this.controller, required this.child});
  final ScrollController? controller;
  final Widget child;
  @override
  State<_ScrollingPage> createState() => _ScrollingPageState();
}

class _ScrollingPageState extends State<_ScrollingPage> {
  ScrollController? _own;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PrimaryScrollController(
    controller: widget.controller ?? (_own ??= ScrollController()),
    automaticallyInheritForPlatforms: const {},
    child: RawStatusBarScrollToTop(child: widget.child),
  );
}

/// The back button of a page, or the close button of a sheet.
///
/// A page has it by itself.
///
/// ```dart
/// RetroDesktopBackButton(onPressed: () => Navigator.maybePop(context))
/// ```
class RetroDesktopBackButton extends StatelessWidget {
  /// A back button.
  const RetroDesktopBackButton({
    super.key,
    this.close = false,
    this.onPressed,
    this.style,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// Whether it closes a sheet instead of going back.
  final bool close;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final label = close
        ? RawWidgetsLocalizations.of(context).closeButtonLabel
        : RawWidgetsLocalizations.of(context).backButtonTooltip;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final inBar = context.getInheritedWidgetOfExactType<_InBar>() != null;
    final button = close
        ? RetroDesktopIconButton(
            const RetroDesktopGlyph(RawGlyph.close),
            semanticLabel: label,
            style: style,
            onPressed: onPressed,
            size: inBar && t.desk
                ? RetroDesktopButtonSize.small
                : RetroDesktopButtonSize.medium,
          )
        : RetroDesktopIconButton.triangle(
            rtl ? AxisDirection.right : AxisDirection.left,
            semanticLabel: label,
            style: style,
            onPressed: onPressed,
            size: inBar && t.desk
                ? RetroDesktopButtonSize.small
                : RetroDesktopButtonSize.medium,
          );
    return button;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('close', value: close, ifTrue: 'close'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}

/// The title of a page, with its buttons. In a [RetroDesktopScaffold] the title is on the page's window.
///
/// The back button comes by itself: leave [leading] out.
///
/// ```dart
/// RetroDesktopAppBar(title: Text('Build plan'), leading: RetroDesktopAppBar.autoLeading(context, key: const ValueKey('back')))
/// ```
class RetroDesktopAppBar extends StatelessWidget {
  /// A bar with [title].
  const RetroDesktopAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.style,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// The title.
  final Widget? title;

  /// A second text about the page, below the title.
  final Widget? subtitle;

  /// What is before the title; null shows the back button where one can go back.
  final Widget? leading;

  /// The buttons at the end.
  final List<Widget> actions;

  /// The back button of a page that can go back, or the close button of a sheet; null on the first page.
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final presentation = RawRoutePresentation.of(context);
    if (presentation == RawRoutePresentation.root) return null;
    return RetroDesktopBackButton(
      key: key,
      close: presentation == RawRoutePresentation.sheet,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final ink = RetroDesktopStyle.first(
      [style, t.appBarTheme],
      (s) => s.foregroundColor,
      const {},
    );
    final words = RetroDesktopStyle.first(
      [style, t.appBarTheme],
      (s) => s.textStyle,
      const {},
    );
    final exit = leading ?? autoLeading(context);
    // Under the shell's menu bar on a desk, the page's bar keeps to the page's window: its way back starts where the
    // window starts.
    final column = context.dependOnInheritedWidgetOfExactType<_PageInset>();
    // Counted from the bar's edges: inside its rim the room is that much narrower on each side.
    Widget onColumn(Widget row) => column == null
        ? row
        : LayoutBuilder(
            builder: (context, box) {
              final rim = (column.width - box.maxWidth) / 2;
              return Padding(
                padding: EdgeInsetsDirectional.only(
                  start: math.max(0, column.start - rim),
                  end: math.max(0, column.width - column.end - rim),
                ),
                child: row,
              );
            },
          );
    return retroDesktopSurface(
      states: const {},
      style: style,
      scale: RetroDesktopSurfaceScale.surface,
      component: t.appBarTheme.over(
        RetroDesktopStyle(
          backgroundColor: WidgetStatePropertyAll(t.colors.platinumLight),
        ),
      ),
      padding: EdgeInsets.zero,
      child: onColumn(
        Padding(
          padding: t.density.apply(
            EdgeInsetsDirectional.only(
              start: column != null
                  ? 0
                  : exit == null
                  ? 12
                  : 2,
              end: column != null ? 0 : 8,
              top: 2,
              bottom: 3,
            ),
            Directionality.of(context),
          ),
          child: Row(
            children: [
              // An icon-only way back fills its box to its edge, so it stands 8 clear of the title; a worded button
              // keeps its own room.
              if (exit != null) ...[
                exit,
                if (exit is RetroDesktopBackButton ||
                    exit is RetroDesktopIconButton)
                  const SizedBox(width: RetroDesktopSpacing.s8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      RetroDesktopSlotText(
                        title!,
                        style: t.textTheme.sub
                            .merge(words)
                            .copyWith(color: ink),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (subtitle != null)
                      RetroDesktopSlotText(
                        subtitle!,
                        style: t.textTheme.meta
                            .merge(words)
                            .copyWith(color: ink),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              ...actions,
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
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'subtitle',
          retroDesktopPlainText(subtitle),
          defaultValue: null,
        ),
      );
  }
}

class _PhotoEdge extends RetroDesktopPixelPainter {
  const _PhotoEdge(this.color, {this.onlyBottom = false});
  final Color color;
  final bool onlyBottom;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final r = Offset.zero & s;
    if (onlyBottom) {
      px.ruleAcross(0, s.width, s.height - 1, color);
    } else {
      px.frame(r, color);
    }
  }

  @override
  bool shouldRepaint(_PhotoEdge o) =>
      o.color != color || o.onlyBottom != onlyBottom;
}

/// A picture in a thin frame. While it loads, and if it fails, [placeholder] is shown.
///
/// It takes the width it is given.
///
/// ```dart
/// RetroDesktopMedia(image: AssetImage('images/bench.png'), aspect: 4 / 3, semanticLabel: 'The bench')
/// ```
class RetroDesktopMedia extends StatelessWidget {
  /// Shows [image].
  const RetroDesktopMedia({
    super.key,
    this.style,
    this.image,
    this.placeholder,
    this.aspect = 4 / 3,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.width,
    this.bare = false,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Uses only `sideColor`, `side`, `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize` and `fixedSize`.
  final RetroDesktopStyle? style;

  /// The picture; null shows only the [placeholder].
  final ImageProvider? image;

  /// What is shown until the picture has loaded; null takes a grey panel with Retro Desktop's logo.
  final Widget? placeholder;

  /// The width divided by the height.
  final double aspect;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How the picture fills its frame.
  final BoxFit fit;

  /// Its width, for a small one in a row; null takes the width it is given.
  final double? width;

  /// Whether it has no frame.
  final bool bare;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, t.cardTheme], get, const {});
    final border =
        slot((s) => s.side) ??
        BorderSide(
          color: slot((s) => s.sideColor) ?? c.control,
          width: t.strokes.regular,
        );
    final shape = t.shapes
        .styled(
          slot((s) => s.shape),
          t.shapes.medium,
          radius: slot((s) => s.borderRadius),
          corners: slot((s) => s.corners),
          textDirection: Directionality.of(context),
        )
        .copyWith(side: border);
    final small = width != null && width! < 72;
    final fallback =
        placeholder ??
        ColoredBox(
          color: c.platinumDark,
          child: Center(child: RetroDesktopSystemMark(size: small ? 16 : 32)),
        );
    final picture = Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: aspect,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: bare
              ? BoxDecoration(border: Border(bottom: border))
              : ShapeDecoration(shape: shape),
          child: RetroDesktopShapeClip(
            // Bare in a card, it meets the card's top corners concentrically.
            shape: bare
                ? retroDesktopEdgeShape(
                    context,
                    top: true,
                    bottom: false,
                    inset: 1,
                    kind: RetroDesktopMedia,
                  )
                : shape,
            child: switch (image) {
              final picture? => Image(
                image: picture,
                fit: fit,
                excludeFromSemantics: true,
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, synchronous) =>
                    synchronous || frame != null ? child : fallback,
                errorBuilder: (context, error, stackTrace) => fallback,
              ),
              null => fallback,
            },
          ),
        ),
      ),
    );
    // A style's sizes (as a button's: at least, at most, fixed) hold the picture's box.
    final sizes = retroDesktopStyleSizes([style, t.cardTheme], const {});
    final held = sizes == const BoxConstraints()
        ? picture
        : ConstrainedBox(constraints: sizes, child: picture);
    return width == null
        ? RetroDesktopFill(maxWidth: 1200, child: held)
        : retroDesktopOwnSize(width: width, child: held);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('aspect', aspect, defaultValue: 4 / 3))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty<BoxFit>('fit', fit, defaultValue: BoxFit.cover))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(FlagProperty('bare', value: bare, ifTrue: 'bare'));
  }
}

/// A card with a picture above its text, such as in a collection.
///
/// Put several into a [RetroDesktopGridOf]. For something without a picture, give a drawing as [art].
///
/// ```dart
/// RetroDesktopPictureCard(image: AssetImage('images/first.png'), title: Text('First piece'), subtitle: Text('Oak'), trailing: const RetroDesktopFlag(Text('new')), onPressed: open)
/// ```
class RetroDesktopPictureCard extends StatelessWidget {
  /// A card with [title].
  const RetroDesktopPictureCard({
    super.key,
    this.style,
    this.image,
    this.art,
    required this.title,
    this.subtitle,
    this.figure,
    this.trailing,
    this.aspect = 4 / 3,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// The picture; without it and without [art] Retro Desktop's logo is shown.
  final ImageProvider? image;

  /// A drawing in place of the picture.
  final Widget? art;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? subtitle;

  /// A number below the text.
  final Widget? figure;

  /// What is at the end of the last line, such as a [RetroDesktopFlag] or a [RetroDesktopChip].
  final Widget? trailing;

  /// The width of the picture divided by its height.
  final double aspect;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// {@template retro_desktop.ownFocusNode}
  /// The focus node; null creates one.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    Widget card(Set<WidgetState> states) => retroDesktopSurface(
      states: states,
      component: t.cardTheme,
      style: style,
      scale: RetroDesktopSurfaceScale.surface,
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RetroDesktopSpacing.px),
        child: RetroDesktopColumn(
          children: [
            if (art case final drawn?)
              AspectRatio(
                aspectRatio: aspect,
                child: RetroDesktopPixelPaint(
                  painter: _PhotoEdge(t.colors.control, onlyBottom: true),
                  foreground: true,
                  // Concentric with the card where it meets its top corners.
                  child: Builder(
                    builder: (context) => RetroDesktopShapeClip(
                      shape: retroDesktopEdgeShape(
                        context,
                        top: true,
                        bottom: false,
                        inset: 1,
                      ),
                      child: ColoredBox(color: t.colors.paper, child: drawn),
                    ),
                  ),
                ),
              )
            else
              RetroDesktopMedia(
                image: image,
                aspect: aspect,
                semanticLabel: retroDesktopPlainText(title),
                bare: true,
              ),
            RetroDesktopGrow(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
                  RetroDesktopSpacing.s8,
                  RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
                  RetroDesktopSpacing.s10,
                ),
                child: RetroDesktopColumn(
                  gap: 2,
                  children: [
                    RetroDesktopSlotText(title, style: t.textTheme.row),
                    if (subtitle != null)
                      RetroDesktopSlotText(subtitle!, style: t.textTheme.meta),
                    if (figure != null || trailing != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: RetroDesktopSpacing.s6,
                        ),
                        child: RetroDesktopSplit(
                          start: figure == null
                              ? const SizedBox.shrink()
                              : RetroDesktopSlotText(
                                  figure!,
                                  style: t.textTheme.small,
                                ),
                          end: trailing ?? const SizedBox.shrink(),
                          gap: 8,
                          runGap: 6,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onPressed == null) return card(const {});
    return RetroDesktopPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      button: true,
      label: retroDesktopPlainText(title),
      onPressed: onPressed,
      builder: (context, states) => card(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'subtitle',
          retroDesktopPlainText(subtitle),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'figure',
          retroDesktopPlainText(figure),
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('aspect', aspect, defaultValue: 4 / 3))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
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

/// What is shown in place of a page while it loads.
///
/// ```dart
/// RetroDesktopLoadingState(title: Text('Opening documents'))
/// ```
class RetroDesktopLoadingState extends StatelessWidget {
  /// A page that is loading.
  const RetroDesktopLoadingState({
    super.key,
    this.style,
    this.title,
    this.message,
    this.action,
  });

  /// What is loading; null says "Loading" in the app's language.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// A button below the text.
  final Widget? action;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).statusTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final Widget name =
        title ?? Text(RawWidgetsLocalizations.of(context).loadingLabel);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(RetroDesktopSpacing.s24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The pointer the machine showed while it worked: the
                    // wristwatch, or Chisel's hourglass, turning. It says
                    // "busy" alone; a bar under it said it twice.
                    const ExcludeSemantics(
                      child: RetroDesktopCircularProgressIndicator(size: 32),
                    ),
                    const SizedBox(height: RetroDesktopSpacing.s10),
                    RetroDesktopSlotText(
                      name,
                      style: t.textTheme.head,
                      textAlign: TextAlign.center,
                    ),
                    if (message != null)
                      RetroDesktopSlotText(
                        message!,
                        style: t.textTheme.body,
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
              if (action != null)
                Padding(
                  padding: const EdgeInsets.only(top: RetroDesktopSpacing.s16),
                  child: Center(child: action),
                ),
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
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      );
  }
}

/// What is shown in place of a page that couldn't be loaded.
///
/// ```dart
/// RetroDesktopErrorState(title: Text('Could not load'), message: Text('Check your connection.'), onRetry: retry)
/// ```
class RetroDesktopErrorState extends StatelessWidget {
  /// A page that says [title].
  const RetroDesktopErrorState({
    super.key,
    this.style,
    required this.title,
    this.message,
    this.onRetry,
    this.action,
  });

  /// What happened.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// Called when "Try again" is pressed; null shows no such button.
  final VoidCallback? onRetry;

  /// Another button.
  final Widget? action;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).statusTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(RetroDesktopSpacing.s12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: RetroDesktopAlert(
          // In the window's content: no window's shadow.
          floating: false,
          icon: const RetroDesktopGlyph(RawGlyph.error),
          title: title,
          body: message,
          actions: [
            ?action,
            if (onRetry != null)
              RetroDesktopButton(
                Text(RetroDesktopLocalizations.of(context).tryAgain),
                onPressed: onRetry,
              ),
          ],
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry));
  }
}

// Cache the viewport weave as pixels: web engines can replay retained pictures
// on every frame, even when a repaint boundary keeps its display list.
class _DesktopBackground extends StatefulWidget {
  const _DesktopBackground({required this.colors});

  final RetroDesktopColors colors;

  @override
  State<_DesktopBackground> createState() => _DesktopBackgroundState();
}

class _DesktopBackgroundState extends State<_DesktopBackground> {
  _DesktopRasterPainter? _painter;

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    if (_painter?.colors != widget.colors || _painter?.ratio != ratio) {
      _painter?.dispose();
      _painter = _DesktopRasterPainter(widget.colors, ratio);
    }
    return CustomPaint(painter: _painter);
  }

  @override
  void dispose() {
    _painter?.dispose();
    super.dispose();
  }
}

class _DesktopRasterPainter extends RetroDesktopDeskPainter {
  _DesktopRasterPainter(super.c, this.ratio);

  final double ratio;
  ui.Image? _image;
  Size? _size;

  /// The greatest size of a desktop that is kept as a picture, in pixels.
  static const _most = 8192;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (size.width * ratio > _most || size.height * ratio > _most) {
      dispose();
      _size = null;
      super.paint(canvas, size);
      return;
    }
    if (_image == null || _size != size) {
      _image?.dispose();
      final recorder = ui.PictureRecorder();
      final recording = Canvas(recorder)..scale(ratio);
      super.paint(recording, size);
      final picture = recorder.endRecording();
      _image = picture.toImageSync(
        (size.width * ratio).ceil(),
        (size.height * ratio).ceil(),
      );
      picture.dispose();
      _size = size;
    }
    canvas.drawImageRect(
      _image!,
      Rect.fromLTWH(0, 0, size.width * ratio, size.height * ratio),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  @override
  bool shouldRepaint(covariant _DesktopRasterPainter old) =>
      colors != old.colors || ratio != old.ratio;

  void dispose() {
    _image?.dispose();
    _image = null;
  }
}
