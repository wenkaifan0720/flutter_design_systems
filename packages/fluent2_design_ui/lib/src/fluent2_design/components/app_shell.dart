import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../localizations.dart';
import '../parts/measure.dart';
import '../parts/nav_faces.dart';
import '../parts/windows.dart';
import '../theme.dart';
import 'acrylic.dart';
import 'button/button.dart';
import 'nav_bar.dart';
import 'pressable/pressable.dart';
import 'tooltip/tooltip.dart';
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
/// button above the destinations.
///
/// ```dart
/// Fluent2AppShell.branches(destinations: const [Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home'), Fluent2NavItem(Fluent2Icon(Fluent2Icons.settings), 'Settings')], selectedIndex: place, onDestinationSelected: (index) => setState(() => place = index), branches: [(context) => const HomePage(), (context) => const SettingsPage()])
/// ```
class Fluent2AppShell extends StatelessWidget {
  /// A shell around your own [body].
  const Fluent2AppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.action,
    this.header,
    this.sidebarWidth = defaultSidebarWidth,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// A shell where each destination has its own navigator and starts on its
  /// page in [branches].
  const Fluent2AppShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.action,
    this.header,
    this.sidebarWidth = defaultSidebarWidth,
  }) : body = null;

  /// The destinations, in order.
  final List<Fluent2NavItem> destinations;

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

  /// The width of the pane.
  final double sidebarWidth;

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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.fluent2Theme;
      final width = box.hasBoundedWidth
          ? box.maxWidth
          : MediaQuery.sizeOf(context).width;
      // Every tab's label whole, one size across the bar, as the standalone
      // bar sets them.
      final scale = fluent2FitScale(
        context,
        [
          for (final item in destinations)
            fluent2PlainText(item.labelWidget) ?? item.label,
        ],
        t.caption1Strong,
        width / math.max(1, destinations.length) -
            2 * Fluent2ChromeMetrics.tabLabelSide,
      );
      final places = [
        for (final item in destinations)
          RawNavigationDestination(
            label: item.label,
            // ui_core draws no destination's icon of its own: the face
            // draws the item's widget.
            icon: const SizedBox.shrink(),
            data: item,
          ),
      ];
      Widget destination(
        BuildContext context,
        RawNavigationDestination destination,
        RawDestinationDetails details,
      ) => _destination(context, details, scale);
      Widget navigation(BuildContext context, RawNavigationDetails details) =>
          _navigation(context, details, scale);
      final branches = this.branches;
      final shell = branches == null
          ? RawAdaptiveShell(
              destinations: places,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinationBuilder: destination,
              navigationBuilder: navigation,
              modeForWidth: modeFor,
              body: _ActOverPage(child: body!),
            )
          : RawAdaptiveShell.branches(
              destinations: places,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinationBuilder: destination,
              navigationBuilder: navigation,
              modeForWidth: modeFor,
              branches: [
                for (final first in branches)
                  (context) => _ActOverPage(child: first(context)),
              ],
              navigatorKeys: navigatorKeys,
              backBehavior: backBehavior,
            );
      return _ShellScope(mode: modeFor(width), action: action, child: shell);
    },
  );

  Widget _destination(
    BuildContext context,
    RawDestinationDetails details,
    double scale,
  ) {
    final item = destinations[details.index];
    final states = details.states;
    final selected = states.contains(WidgetState.selected);
    final face = switch (details.mode) {
      RawNavigationMode.bar || RawNavigationMode.top => Fluent2TabSurface(
        icon: item.icon,
        selectedIcon: item.selectedIcon,
        content: item.labelWidget,
        label: item.label,
        selected: selected,
        scale: scale,
        states: states,
      ),
      // The rail's glyphs are named in a tooltip after them, as the
      // standalone rail names them.
      RawNavigationMode.rail => Fluent2Tooltip(
        message: item.label,
        position: Fluent2TooltipPosition.after,
        child: Fluent2PaneItemSurface(
          icon: item.icon,
          selectedIcon: item.selectedIcon,
          content: item.labelWidget,
          label: item.label,
          selected: selected,
          collapsed: true,
          states: states,
        ),
      ),
      RawNavigationMode.sidebar => Fluent2PaneItemSurface(
        icon: item.icon,
        selectedIcon: item.selectedIcon,
        content: item.labelWidget,
        label: item.label,
        selected: selected,
        states: states,
      ),
    };
    return KeyedSubtree(
      key: item.key,
      child: Fluent2PressTarget(states: states, padded: false, child: face),
    );
  }

  Widget _navigation(
    BuildContext context,
    RawNavigationDetails details,
    double scale,
  ) => switch (details.mode) {
    // Fluent's widths never ask for a header of places; were one asked
    // for, it would be the tab bar's row.
    RawNavigationMode.bar ||
    RawNavigationMode.top => _bar(context, details, scale),
    RawNavigationMode.rail => _rail(context, details),
    RawNavigationMode.sidebar => _pane(context, details),
  };

  Widget _bar(
    BuildContext context,
    RawNavigationDetails details,
    double scale,
  ) {
    final t = context.fluent2Theme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final size = t.caption1.fontSize ?? 12;
    // The bar grows by what the labels' line grows.
    final grown = (scale - 1) * size * (t.caption1.height ?? 1);
    return Fluent2Acrylic(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: t.colors.neutralStroke2)),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: SizedBox(
            height: Fluent2ChromeMetrics.tabBarHeight + math.max(0, grown),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final place in details.destinations)
                  Expanded(child: place),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rail(BuildContext context, RawNavigationDetails details) {
    final t = context.fluent2Theme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final act = action;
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
              Expanded(
                child: SingleChildScrollView(
                  child: Fluent2PaneTrack(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: t.spacing.xxs,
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

  Widget _pane(BuildContext context, RawNavigationDetails details) {
    final t = context.fluent2Theme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final act = action;
    final head = header;
    return Container(
      width: sidebarWidth,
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
              Expanded(
                child: SingleChildScrollView(
                  child: Fluent2PaneTrack(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: t.spacing.xxs,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2NavItem>('destinations', destinations))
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
