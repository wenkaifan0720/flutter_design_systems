/// The rows of a [Fluent2NavigationDrawer], a [Fluent2NavigationRail] and a
/// [Fluent2AppShell], with their headings, lines and groups.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../components/menu/menu.dart';
import '../components/nav_bar.dart';
import '../components/nav_pane.dart';
import '../components/pressable/pressable.dart';
import '../components/tooltip/tooltip.dart';
import '../styled.dart';
import '../theme.dart';
import 'corners.dart';
import 'nav_faces.dart';
import 'relief.dart';
import 'rise.dart';
import 'windows.dart';
import 'words.dart';

/// The destinations in [items] and in their groups, from the top.
List<Fluent2NavItem> fluent2Destinations(Iterable<Fluent2NavItem> items) => [
  for (final item in items)
    if (_childrenOf(item) case final children when children.isNotEmpty)
      ...fluent2Destinations(children)
    else
      item,
];

List<Fluent2NavItem> _childrenOf(Fluent2NavItem item) =>
    item is Fluent2NavDestination ? item.children : const [];

Widget? _badgeOf(Fluent2NavItem item) =>
    item is Fluent2NavDestination ? item.badge : null;

/// What the navigation tells a [Fluent2NavigationDrawerItem] in it.
class Fluent2PanePlace extends InheritedWidget {
  /// The place of the item in [child].
  const Fluent2PanePlace({
    super.key,
    required this.focusNode,
    required this.position,
    required this.depth,
    required this.badge,
    required super.child,
  });

  /// The focus node of the item.
  final FocusNode focusNode;

  /// What a screen reader says after its name, such as "Tab 2 of 3".
  final String position;

  /// How many groups it is in.
  final int depth;

  /// Its badge.
  final Widget? badge;

  /// The place of the item at [context]; null outside a navigation.
  static Fluent2PanePlace? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2PanePlace>();

  @override
  bool updateShouldNotify(Fluent2PanePlace old) =>
      focusNode != old.focusNode ||
      position != old.position ||
      depth != old.depth ||
      badge != old.badge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(StringProperty('position', position))
      ..add(IntProperty('depth', depth, defaultValue: 0))
      ..add(fluent2WidgetProperty('badge', badge, defaultValue: null));
  }
}

/// The rows of a navigation: [items], which scroll, and [footer] below them.
///
/// Tab reaches them once, at the selected one. The up and down arrows, Home and
/// End go through the rows that show, the right arrow opens a group and the left
/// one closes it.
class Fluent2NavRows extends StatefulWidget {
  /// The rows of [items] and [footer].
  const Fluent2NavRows({
    super.key,
    required this.items,
    this.footer = const [],
    required this.selectedIndex,
    required this.onSelected,
    required this.collapsed,
    this.first = 0,
    this.count,
    this.inFlyout = false,
  });

  /// The destinations and groups.
  final List<Fluent2NavItem> items;

  /// Those at the bottom.
  final List<Fluent2NavItem> footer;

  /// The index of the selected destination; null for none.
  final int? selectedIndex;

  /// Called with the index of the pressed destination; null disables them all.
  final ValueChanged<int>? onSelected;

  /// Whether only the icons show.
  final bool collapsed;

  /// The index of the first destination in [items].
  final int first;

  /// How many destinations the navigation has; null for those in here.
  final int? count;

  /// Whether they stand in the flyout of a group and are as tall as they need.
  final bool inFlyout;

  @override
  State<Fluent2NavRows> createState() => _Fluent2NavRowsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2NavItem>('items', items))
      ..add(
        IterableProperty<Fluent2NavItem>(
          'footer',
          footer,
          defaultValue: const [],
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>?>.has('onSelected', onSelected),
      )
      ..add(FlagProperty('collapsed', value: collapsed, ifTrue: 'collapsed'))
      ..add(IntProperty('first', first, defaultValue: 0))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(FlagProperty('inFlyout', value: inFlyout, ifTrue: 'in a flyout'));
  }
}

class _Fluent2NavRowsState extends State<Fluent2NavRows> {
  /// The open groups, by their key or their label.
  late final Set<Object> _open = {
    ..._around(widget.items, widget.first),
    ..._around(
      widget.footer,
      widget.first + fluent2Destinations(widget.items).length,
    ),
  };

  static Object _idOf(Fluent2NavItem group) => group.key ?? group.label;

  /// The groups round the selected destination, for [items] from index [first].
  Iterable<Object> _around(List<Fluent2NavItem> items, int first) sync* {
    for (final item in items) {
      final children = _childrenOf(item);
      final length = children.isEmpty
          ? 1
          : fluent2Destinations(children).length;
      if (children.isNotEmpty && _selectedIn(first, length)) {
        yield _idOf(item);
        yield* _around(children, first);
      }
      first += length;
    }
  }

  bool _selectedIn(int first, int length) {
    final selected = widget.selectedIndex;
    return selected != null && selected >= first && selected < first + length;
  }

  void _toggle(Object id) => setState(() {
    if (!_open.remove(id)) _open.add(id);
  });

  /// The rows of [items], [depth] groups deep, from the place [at].
  List<Widget> _rows(List<Fluent2NavItem> items, int depth, _Place at) => [
    for (final item in items) ...[
      if (item case Fluent2NavDestination(divider: true)) const _Line(),
      if (item case Fluent2NavDestination(:final heading?)
          when !widget.collapsed)
        _Heading(heading),
      if (_childrenOf(item).isEmpty)
        _destination(item, depth, at)
      else
        _group(item, depth, at),
    ],
  ];

  Widget _destination(Fluent2NavItem item, int depth, _Place at) {
    final index = at.index++;
    final go = widget.onSelected;
    return _Destination(
      item: item,
      order: at.order++,
      position: RawWidgetsLocalizations.of(context)
          .tabLabel(tabIndex: index + 1, tabCount: at.count),
      depth: depth,
      selected: index == widget.selectedIndex,
      collapsed: widget.collapsed,
      // The flyout of a group opens on the selected one.
      autofocus: widget.inFlyout && index == widget.selectedIndex,
      onPressed: go == null ? null : () => go(index),
    );
  }

  Widget _group(Fluent2NavItem group, int depth, _Place at) {
    final children = _childrenOf(group);
    final first = at.index;
    final length = fluent2Destinations(children).length;
    final holdsSelected = _selectedIn(first, length);
    final order = at.order++;
    final id = _idOf(group);
    if (widget.collapsed) {
      at.index += length;
      return _RailGroup(
        key: ValueKey(id),
        group: group,
        order: order,
        holdsSelected: holdsSelected,
        enabled: widget.onSelected != null,
        rows: (close) => Fluent2NavRows(
          items: children,
          first: first,
          count: at.count,
          selectedIndex: widget.selectedIndex,
          onSelected: (index) {
            close();
            widget.onSelected?.call(index);
          },
          collapsed: false,
          inFlyout: true,
        ),
      );
    }
    return _PaneGroup(
      key: ValueKey(id),
      group: group,
      order: order,
      depth: depth,
      open: _open.contains(id),
      holdsSelected: holdsSelected,
      onToggle: widget.onSelected == null ? null : () => _toggle(id),
      children: _rows(children, depth + 1, at),
    );
  }

  @override
  Widget build(BuildContext context) {
    final at = _Place(
      index: widget.first,
      count:
          widget.count ??
          fluent2Destinations(widget.items).length +
              fluent2Destinations(widget.footer).length,
    );
    final items = SingleChildScrollView(
      child: _RowColumn(_rows(widget.items, 0, at)),
    );
    final footer = _rows(widget.footer, 0, at);
    return RawRovingFocusGroup(
      orientation: Axis.vertical,
      child: Fluent2PaneTrack(
        mark: (widget.selectedIndex, Object.hashAllUnordered(_open)),
        child: Column(
          mainAxisSize: widget.inFlyout ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.inFlyout)
              Flexible(child: items)
            else
              Expanded(child: items),
            if (footer.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: _rowGap(context)),
                child: _RowColumn(footer),
              ),
          ],
        ),
      ),
    );
  }
}

/// Where the next row stands: the index of the next destination, its turn for
/// the arrow keys, and how many destinations there are.
class _Place {
  _Place({required this.index, required this.count});

  int index;
  int order = 0;
  final int count;
}

/// The space between two rows. On Windows it is in the rows.
double _rowGap(BuildContext context) {
  final t = context.fluent2Theme;
  return fluent2OnWindows(t) ? 0 : t.spacing.xxs;
}

class _RowColumn extends StatelessWidget {
  const _RowColumn(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _rowGap(context),
    children: rows,
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final onWindows = fluent2OnWindows(t);
    return Semantics(
      header: true,
      child: Container(
        height: onWindows ? Fluent2WinMetrics.paneHeading : null,
        alignment: onWindows ? AlignmentDirectional.centerStart : null,
        padding: onWindows
            ? const EdgeInsetsDirectional.only(
                start:
                    Fluent2WinMetrics.paneHeadingStart -
                    Fluent2ChromeMetrics.paneInset,
              )
            : const EdgeInsetsDirectional.only(
                start: Fluent2ChromeMetrics.paneItemStart,
                top: Fluent2ChromeMetrics.paneHeadingSpace,
                bottom: Fluent2ChromeMetrics.paneHeadingSpace,
              ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: onWindows
              ? t.body1Strong.c(Fluent2WinColors.of(t).textFillColorSecondary)
              : t.caption1Strong.c(t.colors.neutralForeground1),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final onWindows = fluent2OnWindows(t);
    return Padding(
      padding: onWindows
          ? Fluent2WinMetrics.paneLineMargin
          : EdgeInsets.symmetric(vertical: t.spacing.xs),
      child: SizedBox(
        height: Fluent2ChromeMetrics.hairline,
        child: ColoredBox(
          color: onWindows
              ? Fluent2WinColors.of(t).dividerStrokeColorDefault
              : t.colors.neutralStroke2,
        ),
      ),
    );
  }
}

class _Destination extends StatefulWidget {
  const _Destination({
    required this.item,
    required this.order,
    required this.position,
    required this.depth,
    required this.selected,
    required this.collapsed,
    required this.autofocus,
    required this.onPressed,
  });

  final Fluent2NavItem item;
  final int order;
  final String position;
  final int depth;
  final bool selected;
  final bool collapsed;
  final bool autofocus;
  final VoidCallback? onPressed;

  @override
  State<_Destination> createState() => _DestinationState();
}

class _DestinationState extends State<_Destination> {
  final FocusNode _node = FocusNode(debugLabel: 'navigation destination');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final row = RawRovingFocusItem(
      focusNode: _node,
      order: widget.order,
      enabled: widget.onPressed != null,
      selected: widget.selected,
      child: Fluent2PanePlace(
        focusNode: _node,
        position: widget.position,
        depth: widget.depth,
        badge: _badgeOf(item),
        child: Fluent2NavigationDrawerItem(
          key: item.key,
          icon: item.icon,
          selectedIcon: item.selectedIcon,
          label: item.label,
          labelWidget: item.labelWidget,
          selected: widget.selected,
          collapsed: widget.collapsed,
          autofocus: widget.autofocus,
          onPressed: widget.onPressed,
        ),
      ),
    );
    return widget.collapsed ? _named(item, row) : row;
  }
}

/// [sign] with the name of [item] in a tooltip beside it.
Widget _named(Fluent2NavItem item, Widget sign) => Fluent2Tooltip(
  message: item.label,
  position: Fluent2TooltipPosition.after,
  child: sign,
);

/// The button of a group.
class _GroupButton extends StatelessWidget {
  const _GroupButton({
    required this.group,
    required this.order,
    required this.focusNode,
    required this.depth,
    required this.open,
    required this.marked,
    required this.holdsSelected,
    required this.collapsed,
    required this.onPressed,
  });

  final Fluent2NavItem group;
  final int order;
  final FocusNode focusNode;
  final int depth;
  final bool open;

  /// Whether the mark of the selected destination is on it.
  final bool marked;
  final bool holdsSelected;
  final bool collapsed;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawRovingFocusItem(
    focusNode: focusNode,
    order: order,
    enabled: onPressed != null,
    selected: marked,
    child: RawButton(
      key: group.key,
      focusNode: focusNode,
      onPressed: onPressed,
      semanticLabel: group.label,
      expanded: open,
      enableFeedback: false,
      builder: (context, states, _) => Fluent2PressTarget(
        states: states,
        child: Fluent2PaneItemSurface(
          icon: group.icon,
          selectedIcon: group.selectedIcon,
          label: group.label,
          content: group.labelWidget,
          selected: false,
          holdsSelected: holdsSelected,
          marked: marked,
          collapsed: collapsed,
          depth: depth,
          badge: _badgeOf(group),
          open: open,
          states: states,
        ),
      ),
    ),
  );
}

const _toStart = SingleActivator(LogicalKeyboardKey.arrowLeft);
const _toEnd = SingleActivator(LogicalKeyboardKey.arrowRight);

/// Whether [event] is the arrow that opens a group, to the end of the line.
bool _opens(BuildContext context, KeyEvent event) =>
    (Directionality.of(context) == TextDirection.rtl ? _toStart : _toEnd)
        .accepts(event, HardwareKeyboard.instance);

/// Whether [event] is the arrow that closes a group, to the start of the line.
bool _closes(BuildContext context, KeyEvent event) =>
    (Directionality.of(context) == TextDirection.rtl ? _toEnd : _toStart)
        .accepts(event, HardwareKeyboard.instance);

/// A group in a pane, with its destinations below it while it is open.
class _PaneGroup extends StatefulWidget {
  const _PaneGroup({
    super.key,
    required this.group,
    required this.order,
    required this.depth,
    required this.open,
    required this.holdsSelected,
    required this.onToggle,
    required this.children,
  });

  final Fluent2NavItem group;
  final int order;
  final int depth;
  final bool open;
  final bool holdsSelected;
  final VoidCallback? onToggle;
  final List<Widget> children;

  @override
  State<_PaneGroup> createState() => _PaneGroupState();
}

class _PaneGroupState extends State<_PaneGroup>
    with SingleTickerProviderStateMixin {
  final FocusNode _button = FocusNode(debugLabel: 'navigation group');
  final FocusNode _inside = FocusNode(
    debugLabel: 'navigation group children',
    canRequestFocus: false,
    skipTraversal: true,
  );
  late final AnimationController _shown = AnimationController(
    vsync: this,
    value: widget.open ? 1 : 0,
  );

  @override
  void didUpdateWidget(_PaneGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open == oldWidget.open) return;
    // Closed round the focus, the group takes it.
    if (!widget.open && _inside.hasFocus) _button.requestFocus();
    final duration = Fluent2Motion.of(
      context,
      context.fluent2Theme.motion.normal,
    );
    _shown.duration = duration;
    widget.open ? _shown.forward() : _shown.reverse();
  }

  @override
  void dispose() {
    _shown.dispose();
    _inside.dispose();
    _button.dispose();
    super.dispose();
  }

  // The arrows of a tree: one opens the group and then goes to its first
  // destination, the other goes from a destination to the group and closes it.
  KeyEventResult _key(FocusNode _, KeyEvent event) {
    final toggle = widget.onToggle;
    if (toggle == null) return KeyEventResult.ignored;
    if (_closes(context, event)) {
      if (!_button.hasPrimaryFocus) {
        _button.requestFocus();
      } else if (widget.open) {
        toggle();
      } else {
        return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    if (_button.hasPrimaryFocus && _opens(context, event)) {
      if (widget.open) {
        Actions.maybeInvoke(
          _button.context!,
          const RawRovingFocusIntent(RawRovingFocusMove.next),
        );
      } else {
        toggle();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final ease = context.fluent2Theme.motion.decelerateMid;
    final gap = _rowGap(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GroupButton(
            group: widget.group,
            order: widget.order,
            focusNode: _button,
            depth: widget.depth,
            open: widget.open,
            marked: widget.holdsSelected && !widget.open,
            holdsSelected: widget.holdsSelected,
            collapsed: false,
            onPressed: widget.onToggle,
          ),
          AnimatedBuilder(
            animation: _shown,
            builder: (context, children) => _shown.isDismissed
                ? const SizedBox.shrink()
                : ClipRect(
                    // Open, the mark may slide in from a row above.
                    clipBehavior: _shown.isCompleted
                        ? Clip.none
                        : Clip.hardEdge,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      heightFactor: ease.transform(_shown.value),
                      child: children,
                    ),
                  ),
            child: ExcludeFocus(
              excluding: !widget.open,
              child: Focus(
                focusNode: _inside,
                child: Padding(
                  padding: EdgeInsets.only(top: gap),
                  child: _RowColumn(widget.children),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A group in a rail, whose destinations open in a flyout beside it.
class _RailGroup extends StatefulWidget {
  const _RailGroup({
    super.key,
    required this.group,
    required this.order,
    required this.holdsSelected,
    required this.enabled,
    required this.rows,
  });

  final Fluent2NavItem group;
  final int order;
  final bool holdsSelected;
  final bool enabled;

  /// The rows in the flyout, which call its argument to close it.
  final Widget Function(VoidCallback close) rows;

  @override
  State<_RailGroup> createState() => _RailGroupState();
}

class _RailGroupState extends State<_RailGroup> {
  final FocusNode _button = FocusNode(debugLabel: 'navigation group');

  @override
  void dispose() {
    _button.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _RailFlyout(
    label: widget.group.label,
    rows: widget.rows,
    builder: (context, flyout) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (!widget.enabled || flyout.isOpen || !_opens(context, event)) {
          return KeyEventResult.ignored;
        }
        flyout.open();
        return KeyEventResult.handled;
      },
      child: _named(
        widget.group,
        _GroupButton(
          group: widget.group,
          order: widget.order,
          focusNode: _button,
          depth: 0,
          open: flyout.isOpen,
          marked: widget.holdsSelected,
          holdsSelected: widget.holdsSelected,
          collapsed: true,
          onPressed: widget.enabled ? flyout.toggle : null,
        ),
      ),
    ),
  );
}

/// The tabs of a tab bar. The destinations of a group open in a menu above its
/// tab.
class Fluent2NavTabs extends StatelessWidget {
  /// The tabs of [items].
  const Fluent2NavTabs({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.scale,
  });

  /// The destinations and groups.
  final List<Fluent2NavItem> items;

  /// The index of the selected destination; null for none.
  final int? selectedIndex;

  /// Called with the index of the pressed destination; null disables them all.
  final ValueChanged<int>? onSelected;

  /// The text scale of all labels.
  final double scale;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2NavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>?>.has('onSelected', onSelected),
      )
      ..add(DoubleProperty('scale', scale));
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final selected = selectedIndex;
    final tabs = <Widget>[];
    var index = 0;
    for (final (i, item) in items.indexed) {
      tabs.add(
        Expanded(
          child: _Tab(
            item: item,
            order: i,
            position: words.tabLabel(tabIndex: i + 1, tabCount: items.length),
            first: index,
            selectedIndex: selected,
            scale: scale,
            onSelected: onSelected,
          ),
        ),
      );
      index += fluent2Destinations([item]).length;
    }
    return RawRovingFocusGroup(
      orientation: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: tabs,
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab({
    required this.item,
    required this.order,
    required this.position,
    required this.first,
    required this.selectedIndex,
    required this.scale,
    required this.onSelected,
  });

  final Fluent2NavItem item;
  final int order;
  final String position;

  /// Its index, or for a group that of the first destination in it.
  final int first;
  final int? selectedIndex;
  final double scale;
  final ValueChanged<int>? onSelected;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  final FocusNode _node = FocusNode(debugLabel: 'navigation tab');

  /// Whether the menu of the group is open; null for a destination.
  late bool? _open = _childrenOf(widget.item).isEmpty ? null : false;

  @override
  void didUpdateWidget(_Tab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _open = _childrenOf(widget.item).isEmpty ? null : _open ?? false;
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  Future<void> _openMenu() async {
    setState(() => _open = true);
    final chosen = await Fluent2Menu.show<int>(
      context,
      align: RawPopoverAlign.center,
      semanticLabel: widget.item.label,
      items: [
        for (final (i, item) in fluent2Destinations([widget.item]).indexed)
          Fluent2MenuItem(
            widget.first + i,
            item.label,
            labelWidget: _withBadge(item),
            icon: item.icon,
            checked: widget.first + i == widget.selectedIndex,
            key: item.key,
          ),
      ],
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (chosen != null) widget.onSelected?.call(chosen);
  }

  /// The label of [item] with its badge; null for a label alone.
  static Widget? _withBadge(Fluent2NavItem item) {
    final badge = _badgeOf(item);
    if (badge == null) return item.labelWidget;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Fluent2Spacing.s,
      children: [
        Flexible(child: item.labelWidget ?? Text(item.label)),
        badge,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final go = widget.onSelected;
    final selected = switch (widget.selectedIndex) {
      final index? =>
        index >= widget.first &&
            index < widget.first + fluent2Destinations([item]).length,
      null => false,
    };
    return RawRovingFocusItem(
      focusNode: _node,
      order: widget.order,
      enabled: go != null,
      selected: selected,
      child: RawButton(
        key: item.key,
        focusNode: _node,
        onPressed: go == null
            ? null
            : _open == null
            ? () => go(widget.first)
            : _openMenu,
        role: RawButtonRole.tab,
        selected: selected,
        semanticSelected: selected,
        semanticLabel: '${item.label}\n${widget.position}',
        expanded: _open,
        enableFeedback: false,
        builder: (context, states, _) => Fluent2PressTarget(
          states: states,
          child: Fluent2TabSurface(
            icon: item.icon,
            selectedIcon: item.selectedIcon,
            content: item.labelWidget,
            label: item.label,
            selected: selected,
            scale: widget.scale,
            badge: _badgeOf(item),
            states: states,
          ),
        ),
      ),
    );
  }
}

/// The flyout with the destinations of a group, beside its button in a rail.
class _RailFlyout extends StatelessWidget {
  const _RailFlyout({
    required this.label,
    required this.rows,
    required this.builder,
  });

  /// Its name for a screen reader.
  final String label;

  /// The rows in it, which call its argument to close it.
  final Widget Function(VoidCallback close) rows;

  /// Builds the button that opens it.
  final RawOverlayAnchorBuilder builder;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: label,
    placement: const RawPopoverPlacement(
      side: RawPopoverSide.end,
      gap: Fluent2Spacing.s,
      matchAnchorWidth: false,
    ),
    anchorBuilder: builder,
    overlayBuilder: (context, info) {
      final t = context.fluent2Theme;
      final onWindows = fluent2OnWindows(t);
      final look = Fluent2StyleOf([t.menuTheme], const {});
      void close() => info.closeFor(RawOpenChangeReason.itemPress);
      return fluent2Rise(
        info.animation,
        info.side,
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: info.maxSize.width,
            maxHeight: info.maxSize.height,
          ),
          child: IntrinsicWidth(
            child: fluent2MenuPlate(
              t,
              look,
              fill: look.backgroundColor ?? t.colors.neutralBackground1,
              side: fluent2Border(
                t,
                look,
                fluent2FloatingLine(t, t.shadows.shadow16),
              ),
              radius: BorderRadius.circular(t.radiusMedium),
              shape: look.outline(t, RawCorner.small),
              shadows: t.shadows.shadow16,
              padding: EdgeInsets.symmetric(
                horizontal: Fluent2ChromeMetrics.paneInset,
                vertical: onWindows
                    ? Fluent2Spacing.xxs
                    : Fluent2ChromeMetrics.paneInset,
              ),
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                // Beside the rail, the arrow back closes it as it closes a
                // group in a pane.
                onKeyEvent: (_, event) {
                  if (!_closes(context, event)) return KeyEventResult.ignored;
                  info.closeFor(RawOpenChangeReason.escape);
                  return KeyEventResult.handled;
                },
                child: rows(close),
              ),
            ),
          ),
        ),
      );
    },
  );
}
