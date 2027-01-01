import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../localizations.dart';
import '../parts/measure.dart';
import '../parts/mobile.dart';
import '../parts/nav_rows.dart';
import '../parts/windows.dart';
import '../theme.dart';
import 'acrylic.dart';
import 'button/button.dart';
import 'nav_bar.dart';
import 'nav_pane.dart';
import '../parts/words.dart';

/// The frame of an app: its navigation and, beside or above it, the pages. The
/// navigation is a tab bar on a phone, a rail of icons from 640 wide and a pane
/// with labels from 1024.
///
/// [Fluent2AppShell.branches] gives each destination its own navigator, so its
/// pages stay open while another is shown; selecting the current destination
/// again goes back to its first page. The plain constructor shows your own
/// [body].
///
/// [action] is the app's main action: a floating button on a phone, otherwise a
/// button above the destinations. For headings, badges and groups, give a
/// [Fluent2NavDestination]: a shell with groups has a page for each destination
/// in them, and none for a group.
///
/// ```dart
/// Fluent2AppShell.branches(destinations: const [Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home'), Fluent2NavItem(Fluent2Icon(Fluent2Icons.settings), 'Settings')], selectedIndex: place, onDestinationSelected: (index) => setState(() => place = index), branches: [(context) => const HomePage(), (context) => const SettingsPage()])
/// ```
class Fluent2AppShell extends StatefulWidget {
  /// A shell around your own [body].
  const Fluent2AppShell({
    super.key,
    required this.destinations,
    this.footer = const [],
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.action,
    this.header,
    this._sidebarWidth,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// A shell where each destination has its own navigator and starts on its
  /// page in [branches].
  const Fluent2AppShell.branches({
    super.key,
    required this.destinations,
    this.footer = const [],
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.action,
    this.header,
    this._sidebarWidth,
  }) : body = null;

  /// The destinations, in order.
  final List<Fluent2NavItem> destinations;

  /// The destinations at the bottom of the rail and the pane, such as Settings. In the tab bar they come last. Their
  /// indexes, and their [branches], follow those of [destinations].
  final List<Fluent2NavItem> footer;

  /// The index of the current destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination, also when it is the
  /// current one. Null disables all of them.
  final ValueChanged<int>? onDestinationSelected;

  /// The page; null with [branches].
  final Widget? body;

  /// The first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// Keys of the destinations' navigators, for pushing pages from outside; null
  /// creates them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// The app's main action, available on every destination.
  final Fluent2ShellAction? action;

  /// Shown at the top of the pane, such as the app's name. The tab bar and the
  /// rail don't show it.
  final Widget? header;

  /// The width of the pane. When not given, [defaultSidebarWidth], or 320 in the design for Windows.
  double get sidebarWidth => _sidebarWidth ?? defaultSidebarWidth;
  final double? _sidebarWidth;

  /// The default [sidebarWidth].
  static const double defaultSidebarWidth = Fluent2ChromeMetrics.paneWidth;

  /// The navigation for a window [width]: a tab bar, a rail from
  /// [Fluent2Layout.medium], a pane from [Fluent2Layout.wide].
  static RawNavigationMode modeFor(double width) => width < Fluent2Layout.medium
      ? RawNavigationMode.bar
      : width < Fluent2Layout.wide
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  @override
  State<Fluent2AppShell> createState() => _Fluent2AppShellState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2NavItem>('destinations', destinations))
      ..add(
        IterableProperty<Fluent2NavItem>(
          'footer',
          footer,
          defaultValue: const <Fluent2NavItem>[],
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>?>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(fluent2WidgetProperty('body', body, defaultValue: null))
      ..add(
        IterableProperty<WidgetBuilder>(
          'branches',
          branches,
          defaultValue: null,
        ),
      )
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
        DiagnosticsProperty<Fluent2ShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(fluent2WidgetProperty('header', header, defaultValue: null))
      ..add(
        DoubleProperty(
          'sidebarWidth',
          sidebarWidth,
          defaultValue: defaultSidebarWidth,
        ),
      );
  }
}

class _Fluent2AppShellState extends State<Fluent2AppShell> {
  /// Keeps the open groups as the rail becomes the pane.
  final GlobalKey _rows = GlobalKey(debugLabel: 'Fluent2AppShell navigation');

  /// The keys of the branches' navigators, unless the app gave them.
  final List<GlobalKey<NavigatorState>> _keys = [];

  List<GlobalKey<NavigatorState>> _navigatorKeys(int count) {
    while (_keys.length < count) {
      _keys.add(
        GlobalKey<NavigatorState>(debugLabel: 'destination ${_keys.length}'),
      );
    }
    return widget.navigatorKeys ?? _keys.sublist(0, count);
  }

  /// Chooses the destination at [index]. The current one goes back to its first
  /// page.
  void _choose(int index) {
    if (widget.branches case final branches?
        when index == widget.selectedIndex) {
      _navigatorKeys(
        branches.length,
      )[index].currentState?.popUntil((route) => route.isFirst);
    }
    widget.onDestinationSelected?.call(index);
  }

  /// The rows of the rail or the pane.
  Widget _navigationRows({required bool collapsed}) => Fluent2NavRows(
    key: _rows,
    items: widget.destinations,
    footer: widget.footer,
    selectedIndex: widget.selectedIndex,
    onSelected: widget.onDestinationSelected == null ? null : _choose,
    collapsed: collapsed,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.fluent2Theme;
      final width = box.hasBoundedWidth
          ? box.maxWidth
          : MediaQuery.sizeOf(context).width;
      // Every tab's label whole, one size across the bar, as the standalone
      // bar sets them.
      final tabs = [...widget.destinations, ...widget.footer];
      final scale = fluent2FitScale(
        context,
        [
          for (final item in tabs)
            fluent2PlainText(item.labelWidget) ?? item.label,
        ],
        Fluent2Mobile.tabLabel(t, selected: true),
        width / math.max(1, tabs.length) -
            2 * Fluent2ChromeMetrics.tabLabelSide,
      );
      final places = [
        for (final item in fluent2Destinations(tabs))
          RawNavigationDestination(
            label: item.label,
            // The rows and the tabs draw the destinations.
            icon: const SizedBox.shrink(),
          ),
      ];
      Widget destination(
        BuildContext context,
        RawNavigationDestination destination,
        RawDestinationDetails details,
      ) => const SizedBox.shrink();
      Widget navigation(BuildContext context, RawNavigationDetails details) =>
          switch (details.mode) {
            // Fluent's widths never ask for a header of places; were one asked
            // for, it would be the tab bar's row.
            RawNavigationMode.bar ||
            RawNavigationMode.top => _bar(context, tabs, scale),
            RawNavigationMode.rail => _rail(context),
            RawNavigationMode.sidebar => _pane(context),
          };
      final branches = widget.branches;
      final shell = branches == null
          ? RawAdaptiveShell(
              destinations: places,
              selectedIndex: widget.selectedIndex,
              onDestinationSelected: widget.onDestinationSelected,
              destinationBuilder: destination,
              navigationBuilder: navigation,
              modeForWidth: Fluent2AppShell.modeFor,
              body: _ActOverPage(child: widget.body!),
            )
          : RawAdaptiveShell.branches(
              destinations: places,
              selectedIndex: widget.selectedIndex,
              onDestinationSelected: widget.onDestinationSelected,
              destinationBuilder: destination,
              navigationBuilder: navigation,
              modeForWidth: Fluent2AppShell.modeFor,
              branches: [
                for (final first in branches)
                  (context) => _ActOverPage(child: first(context)),
              ],
              navigatorKeys: _navigatorKeys(branches.length),
              backBehavior: widget.backBehavior,
            );
      return _ShellScope(
        mode: Fluent2AppShell.modeFor(width),
        action: widget.action,
        child: shell,
      );
    },
  );

  Widget _bar(BuildContext context, List<Fluent2NavItem> tabs, double scale) {
    final t = context.fluent2Theme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final label = Fluent2Mobile.tabLabel(t, selected: true);
    final size = label.fontSize ?? 12;
    // The bar grows by what the labels' line grows.
    final grown = (scale - 1) * size * (label.height ?? 1);
    return Fluent2Acrylic(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: Fluent2Mobile.barLine(t)),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: SizedBox(
            height: Fluent2Mobile.tabBar(t) + math.max(0, grown),
            child: Fluent2NavTabs(
              items: tabs,
              selectedIndex: widget.selectedIndex,
              onSelected: widget.onDestinationSelected == null ? null : _choose,
              scale: scale,
            ),
          ),
        ),
      ),
    );
  }

  Widget _rail(BuildContext context) {
    final t = context.fluent2Theme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final act = widget.action;
    // Under a finger an item spans the rail (48, past the floor's 40).
    final touch = Fluent2Layout.padded(context);
    return Container(
      width: Fluent2ChromeMetrics.paneRail,
      decoration: BoxDecoration(color: t.background),
      // On Windows the pane stands on the ground with no edge of its own:
      // the content layer's hairline parts them.
      foregroundDecoration: fluent2OnWindows(t)
          ? null
          : BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: t.colors.neutralStroke2),
              ),
            ),
      child: SafeArea(
        left: !rtl,
        right: rtl,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: touch ? 0 : t.spacing.xs,
            vertical: t.spacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (act != null)
                Padding(
                  padding: EdgeInsets.only(bottom: t.spacing.s),
                  child: Center(child: _ActButton(action: act, compact: true)),
                ),
              Expanded(child: _navigationRows(collapsed: true)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pane(BuildContext context) {
    final t = context.fluent2Theme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final act = widget.action;
    final head = widget.header;
    return Container(
      width:
          widget._sidebarWidth ??
          Fluent2NavigationDrawer.widthOf(collapsed: false, device: t.device),
      decoration: BoxDecoration(color: t.background),
      // On Windows the pane stands on the ground with no edge of its own:
      // the content layer's hairline parts them.
      foregroundDecoration: fluent2OnWindows(t)
          ? null
          : BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: t.colors.neutralStroke2),
              ),
            ),
      child: SafeArea(
        left: !rtl,
        right: rtl,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Fluent2ChromeMetrics.paneInset,
            Fluent2ChromeMetrics.paneInset,
            Fluent2ChromeMetrics.paneInset,
            t.spacing.s,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The head stands a bar tall, so it lines up with the bar of
              // the page beside it.
              if (head != null)
                SizedBox(
                  height: Fluent2ChromeMetrics.paneHead,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: t.spacing.s),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: DefaultTextStyle.merge(
                        style: t.subtitle2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: head,
                      ),
                    ),
                  ),
                ),
              if (act != null)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: t.spacing.s),
                  child: _ActButton(action: act, compact: false),
                ),
              SizedBox(height: t.spacing.xs),
              Expanded(child: _navigationRows(collapsed: false)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The main action of a [Fluent2AppShell], [Fluent2NavigationBar] or
/// [Fluent2NavigationDrawer].
///
/// ```dart
/// Fluent2ShellAction(icon: Fluent2Icon(Fluent2Icons.edit), label: 'New message', accent: true, onPressed: (context) => Navigator.of(context).push(compose))
/// ```
@immutable
class Fluent2ShellAction with Diagnosticable {
  /// An action with [icon] that calls [onPressed].
  const Fluent2ShellAction({
    this.labelWidget,
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = false,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// Called when pressed, with a context below the app's navigator.
  final void Function(BuildContext context) onPressed;

  /// The label; "Create" in the app's language when null, and then the floating
  /// button on a phone shows only its icon.
  final String? label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// Whether the button in the rail or the pane is a primary button. The
  /// floating button on a phone always has the brand colour.
  final bool accent;

  /// The key of its button.
  final Key? key;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>(
        'labelWidget',
        labelWidget,
        defaultValue: null,
      ),
    );
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(
        ObjectFlagProperty<void Function(BuildContext)>.has(
          'onPressed',
          onPressed,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('accent', value: accent, ifTrue: 'accent'))
      ..add(DiagnosticsProperty<Key>('key', key, defaultValue: null));
  }
}

// The shell's mode and act, for the act a phone's first pages float.
class _ShellScope extends InheritedWidget {
  const _ShellScope({
    required this.mode,
    required this.action,
    required super.child,
  });

  final RawNavigationMode mode;
  final Fluent2ShellAction? action;

  static _ShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShellScope>();

  @override
  bool updateShouldNotify(_ShellScope oldWidget) =>
      mode != oldWidget.mode || action != oldWidget.action;
}

// A place's first page, with the shell's act floating over its end above
// the tab bar while the places stand in the bar.
class _ActOverPage extends StatelessWidget {
  const _ActOverPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = _ShellScope.maybeOf(context);
    final act = scope?.action;
    if (act == null || scope?.mode != RawNavigationMode.bar) return child;
    return Stack(
      children: [
        Positioned.fill(child: child),
        PositionedDirectional(
          end: Fluent2ChromeMetrics.fabInset,
          bottom: Fluent2ChromeMetrics.fabInset,
          child: Builder(
            builder: (context) => Fluent2FloatingActionButton(
              key: act.key,
              icon: act.icon,
              label:
                  act.labelWidget ??
                  (act.label == null ? null : Text(act.label!)),
              onPressed: () => act.onPressed(context),
            ),
          ),
        ),
      ],
    );
  }
}

// The act at the head of the rail (its glyph alone) or under the pane's
// head (the primary or secondary button, its words beside the glyph).
class _ActButton extends StatelessWidget {
  const _ActButton({required this.action, required this.compact});

  final Fluent2ShellAction action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final words = Fluent2Localizations.of(context);
    final appearance = action.accent
        ? Fluent2ButtonAppearance.primary
        : Fluent2ButtonAppearance.secondary;
    return compact
        ? Fluent2IconButton(
            action.icon,
            key: action.key,
            semanticLabel: action.label ?? words.create,
            appearance: appearance,
            size: Fluent2ButtonSize.large,
            onPressed: () => action.onPressed(context),
          )
        : Fluent2Button(
            key: action.key,
            icon: action.icon,
            appearance: appearance,
            size: Fluent2ButtonSize.large,
            expand: true,
            onPressed: () => action.onPressed(context),
            child: action.labelWidget ?? Text(action.label ?? words.create),
          );
  }
}
