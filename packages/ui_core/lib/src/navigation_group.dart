/// The destinations of an app's navigation, as the keyboard and a screen reader
/// find them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'adaptive_shell.dart';
import 'internal/navigation_tab.dart';
import 'internal/tab_bar_semantics.dart';
import 'localizations.dart';
import 'pressable.dart';
import 'roving_focus.dart';

/// Makes a navigation bar, a rail or a sidebar behave as the one in a
/// [RawAdaptiveShell], for one that stands without a shell.
///
/// Put each destination in a [RawNavigationItem]. Tab reaches the navigation
/// once, at the selected destination. The arrow keys, Home and End move between
/// the destinations, and Enter opens one. A screen reader hears tabs, with
/// their position. Other controls in [child] stay as they are. In the navigation
/// of a shell it does nothing.
///
/// ```dart
/// RawNavigationGroup(
///   mode: RawNavigationMode.rail,
///   selectedIndex: 0,
///   count: 2,
///   child: Column(
///     children: [
///       for (final (i, name) in ['Home', 'Search'].indexed)
///         RawNavigationItem(
///           index: i,
///           child: RawButton(
///             onPressed: () {},
///             builder: (context, states, _) => Text(name),
///           ),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawNavigationGroup extends StatelessWidget {
  /// A navigation of [count] destinations in [child].
  const RawNavigationGroup({
    super.key,
    required this.mode,
    required this.selectedIndex,
    required this.count,
    this.semanticLabel,
    required this.child,
  });

  /// Whether it is a bar, a rail or a sidebar.
  final RawNavigationMode mode;

  /// The index of the selected destination.
  final int? selectedIndex;

  /// How many destinations there are.
  final int count;

  /// What a screen reader says for the navigation. By default a sidebar says
  /// that it is the navigation menu, and a bar and a rail say nothing.
  final String? semanticLabel;

  /// The navigation, with a [RawNavigationItem] round each destination.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (ShellNavigation.isIn(context)) return child;
    final group = RawRovingFocusGroup(
      orientation: mode.isHorizontal ? Axis.horizontal : Axis.vertical,
      child: _GroupScope(
        selectedIndex: selectedIndex,
        count: count,
        child: child,
      ),
    );
    if (mode.isHorizontal) {
      return TabBarSemantics(
        label: semanticLabel,
        textDirection: Directionality.maybeOf(context),
        explicitChildNodes: true,
        child: group,
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          semanticLabel ??
          (mode == RawNavigationMode.sidebar
              ? RawWidgetsLocalizations.of(context).drawerLabel
              : null),
      child: group,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawNavigationMode>('mode', mode))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('count', count))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GroupScope extends InheritedWidget {
  const _GroupScope({
    required this.selectedIndex,
    required this.count,
    required super.child,
  });

  final int? selectedIndex;
  final int count;

  @override
  bool updateShouldNotify(_GroupScope old) =>
      selectedIndex != old.selectedIndex || count != old.count;
}

/// A destination of a [RawNavigationGroup]: the first [RawButton] in [child].
///
/// It gives the button its focus node, unless the button has one, and the role
/// of a tab. A control that isn't a [RawButton] takes both from [maybeOf].
/// Outside a group it does nothing.
///
/// {@category Navigation & shell}
class RawNavigationItem extends StatefulWidget {
  /// The destination at [index].
  const RawNavigationItem({
    super.key,
    required this.index,
    required this.child,
  });

  /// Its place among the destinations, from 0.
  final int index;

  /// The destination.
  final Widget child;

  /// What the item round [context] tells its control; null outside an item, and
  /// inside the button that is one.
  static RawNavigationItemDetails? maybeOf(BuildContext context) =>
      NavigationTab.maybeOf(context);

  @override
  State<RawNavigationItem> createState() => _RawNavigationItemState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('index', index));
  }
}

class _RawNavigationItemState extends State<RawNavigationItem> {
  final FocusNode _node = FocusNode(debugLabel: 'RawNavigationItem');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final group = context.dependOnInheritedWidgetOfExactType<_GroupScope>();
    if (group == null) return widget.child;
    final selected = widget.index == group.selectedIndex;
    return RawRovingFocusItem(
      focusNode: _node,
      selected: selected,
      order: widget.index,
      child: NavigationTab(
        details: RawNavigationItemDetails(
          focusNode: _node,
          index: widget.index,
          count: group.count,
          selected: selected,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Keeps a rail or a sidebar clear of the notch of a phone held sideways.
///
/// Put it inside the background, which then goes on under the notch, and round the
/// fixed width. It makes room at the side of the window that the navigation stands
/// at: the left, or the right in a language that is read from there. A background
/// that has the fixed width itself grows by [widthOf].
///
/// ```dart
/// const ColoredBox(
///   color: Color(0xFFEEEEEE),
///   child: RawNavigationSafeArea(
///     child: SizedBox(width: 80, child: Text('Today')),
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawNavigationSafeArea extends StatelessWidget {
  /// Keeps [child] clear of the notch.
  const RawNavigationSafeArea({super.key, required this.child});

  /// The navigation, without its background.
  final Widget child;

  /// The width it takes at the side of the window: 0 without a notch there.
  static double widthOf(BuildContext context) {
    final room = MediaQuery.paddingOf(context);
    return Directionality.of(context) == TextDirection.ltr
        ? room.left
        : room.right;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: widthOf(context)),
    // At its other side is the page.
    child: MediaQuery.removePadding(
      context: context,
      removeLeft: true,
      removeRight: true,
      child: child,
    ),
  );
}

/// What a [RawNavigationItem] tells the control in it.
///
/// {@category Navigation & shell}
@immutable
class RawNavigationItemDetails {
  /// The destination at [index].
  const RawNavigationItemDetails({
    required this.focusNode,
    required this.index,
    required this.count,
    required this.selected,
  });

  /// The focus node for the control. You don't dispose it.
  final FocusNode focusNode;

  /// Its place among the destinations, from 0.
  final int index;

  /// How many destinations there are.
  final int count;

  /// Whether it is the selected one.
  final bool selected;

  /// What a screen reader says after the name, such as "Tab 2 of 3".
  String label(BuildContext context) =>
      RawWidgetsLocalizations.of(context)
          .tabLabel(tabIndex: index + 1, tabCount: count);

  @override
  bool operator ==(Object other) =>
      other is RawNavigationItemDetails &&
      other.focusNode == focusNode &&
      other.index == index &&
      other.count == count &&
      other.selected == selected;

  @override
  int get hashCode => Object.hash(focusNode, index, count, selected);
}
