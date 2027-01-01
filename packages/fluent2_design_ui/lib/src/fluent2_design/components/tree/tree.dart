import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../parts/chosen.dart';
import '../../parts/mobile.dart';
import '../../parts/subtle.dart';
import '../../parts/windows.dart';
import '../../parts/words.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../checkbox/checkbox.dart';
import '../feedback/spinner.dart';
import '../icon/icon.dart';
import '../pressable/pressable.dart';

/// The height of a tree's rows.
enum Fluent2TreeSize {
  /// 24 tall, with small text.
  small,

  /// 32 tall, the default.
  medium,
}

/// An item of a [Fluent2Tree]. With [children] it can be opened.
///
/// ```dart
/// Fluent2TreeItem('design', 'Design', icon: Fluent2Icon(Fluent2Icons.folder), openIcon: Fluent2Icon(Fluent2Icons.folderFilled), children: [Fluent2TreeItem('brand', 'Brand guidelines.pdf', icon: Fluent2Icon(Fluent2Icons.documentText))])
/// ```
@immutable
class Fluent2TreeItem<T> {
  /// An item for [value] with [label].
  const Fluent2TreeItem(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.openIcon,
    this.aside,
    this.children = const [],
    this.loadsChildren = false,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before [label].
  final Widget? icon;

  /// The icon while the item is open; [icon] when null.
  final Widget? openIcon;

  /// A small text at the end, such as a count.
  final String? aside;

  /// The items inside it.
  final List<Fluent2TreeItem<T>> children;

  /// Whether it can be opened although it has no [children] yet: [Fluent2Tree.onLoad] gets them then.
  final bool loadsChildren;

  /// Whether it can be opened.
  bool get isBranch => children.isNotEmpty || loadsChildren;
}

/// A list of items inside items, such as folders with files. A press opens or closes an item with children and selects one
/// without.
///
/// ```dart
/// Fluent2Tree<String>(items: [Fluent2TreeItem('design', 'Design', children: [Fluent2TreeItem('brand', 'Brand guidelines.pdf')])], value: 'brand', initiallyExpanded: const {'design'}, onChanged: open)
/// ```
///
/// With [selected] each item has a check box, which also checks all items inside it:
///
/// ```dart
/// Fluent2Tree<String>(items: folders, selected: toCopy, onSelectionChanged: (values) => setState(() => toCopy = values))
/// ```
class Fluent2Tree<T> extends StatefulWidget {
  /// A tree of [items].
  const Fluent2Tree({
    required this.items,
    this.value,
    this.onChanged,
    this.selectsBranches = false,
    this.selected,
    this.onSelectionChanged,
    this.expanded,
    this.initiallyExpanded,
    this.onExpansionChanged,
    this.onLoad,
    this.size = Fluent2TreeSize.medium,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The items at the top, in order.
  final List<Fluent2TreeItem<T>> items;

  /// The value of the selected item, such as the document that is shown.
  final T? value;

  /// Called with the value of a pressed item without children. When null, those are disabled, or a press checks them if
  /// they have check boxes ([selected]).
  final ValueChanged<T>? onChanged;

  /// Whether an item with children can be selected too: a press calls [onChanged] with it, and only its arrow opens it.
  final bool selectsBranches;

  /// The values of the checked items. Null shows no check boxes.
  ///
  /// An item with children is checked when all items inside it are, and its box has a dash when only some are. What you
  /// add under a checked item is checked too.
  final Set<T>? selected;

  /// Called with the values of all checked items when the user checks or unchecks one; null disables the boxes.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The values of the open items, to open them from code: update it in [onExpansionChanged]. When null, the tree
  /// remembers what is open.
  final Set<T>? expanded;

  /// The values of the items that are open at first, without [expanded].
  final Set<T>? initiallyExpanded;

  /// Called when an item is opened or closed.
  final void Function(T value, bool open)? onExpansionChanged;

  /// Gets the children of an item with [Fluent2TreeItem.loadsChildren] as it is opened: put them into [items]. A spinner
  /// takes the place of its arrow meanwhile. If this fails, the item closes and can be opened again.
  final Future<void> Function(T value)? onLoad;

  /// The height of the rows, where they aren't those of a phone or of Windows ([Fluent2Device]).
  final Fluent2TreeSize size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.tree], around the whole component;
  /// see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  State<Fluent2Tree<T>> createState() => _Fluent2TreeState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2TreeItem<T>>('items', items))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(
        FlagProperty(
          'selectsBranches',
          value: selectsBranches,
          ifTrue: 'selects branches',
        ),
      )
      ..add(IterableProperty<T>('selected', selected, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty.has('onExpansionChanged', onExpansionChanged))
      ..add(ObjectFlagProperty.has('onLoad', onLoad))
      ..add(
        EnumProperty<Fluent2TreeSize>(
          'size',
          size,
          defaultValue: Fluent2TreeSize.medium,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// What the tree knows an item by, also when the app gives new ones: its value,
// and how many items before it have the same.
typedef _Node<T> = (T, int);

// The behaviour is ui_core's RawTree.
class _Fluent2TreeState<T> extends State<Fluent2Tree<T>> {
  final Map<_Node<T>, Fluent2TreeItem<T>> _items = {};
  final Map<_Node<T>, List<_Node<T>>> _children = {};

  late RawTreeController<_Node<T>> _tree;
  Set<_Node<T>> _open = {};

  // Those of [Fluent2Tree.expanded] that stay closed, as nothing came when they
  // were to load.
  final Set<_Node<T>> _empty = {};

  // Whether the tree takes what the app gives, which the app needn't hear of.
  bool _takes = false;

  List<_Node<T>> _read() {
    _items.clear();
    _children.clear();
    final seen = <T, int>{};
    List<_Node<T>> walk(List<Fluent2TreeItem<T>> items) => [
      for (final item in items)
        () {
          final before = seen[item.value] ?? 0;
          seen[item.value] = before + 1;
          final node = (item.value, before);
          _items[node] = item;
          _children[node] = walk(item.children);
          return node;
        }(),
    ];
    return walk(widget.items);
  }

  Set<_Node<T>> _nodesOf(Set<T>? values) => {
    if (values != null)
      for (final node in _items.keys)
        if (values.contains(node.$1)) node,
  };

  Set<_Node<T>> get _selected {
    if (widget.selected case final values?) return _nodesOf(values);
    return {
      for (final node in _items.keys)
        if (_isShown(node)) node,
    }.take(1).toSet();
  }

  // Whether the app shows it ([Fluent2Tree.value]).
  bool _isShown(_Node<T> node) =>
      widget.value != null &&
      node.$1 == widget.value &&
      (widget.selectsBranches || !_items[node]!.isBranch);

  void _start(List<_Node<T>> roots, Set<_Node<T>> open) {
    _tree = RawTreeController(
      roots: roots,
      childrenOf: (node) => _children[node] ?? const [],
      hasChildrenToLoad: (node) {
        final item = _items[node];
        return widget.onLoad != null &&
            item != null &&
            item.loadsChildren &&
            item.children.isEmpty;
      },
      loadChildren: (node) async {
        try {
          await widget.onLoad?.call(node.$1);
          // The items the app has put in come with its next build.
          if (mounted) await WidgetsBinding.instance.endOfFrame;
        } finally {
          if (_children[node]?.isEmpty ?? true) _empty.add(node);
        }
      },
      expanded: open,
      selected: _selected,
      multiSelectionEnabled: widget.selected != null,
      selectsDescendants: widget.selected != null,
    )..addListener(_changed);
    _open = open;
  }

  void _take() {
    _takes = true;
    if (widget.expanded != null) {
      final open = _nodesOf(widget.expanded);
      _empty.retainAll(open);
      _tree.expanded = _open = open.difference(_empty);
    }
    _tree.selected = _selected;
    _takes = false;
  }

  void _changed() {
    if (_takes) return;
    final was = _open;
    _open = {..._tree.expanded.where(_items.containsKey)};
    _empty.removeAll(_open.difference(was));
    if (widget.onExpansionChanged case final told?) {
      for (final node in _open.difference(was)) {
        told(node.$1, true);
      }
      for (final node in was.difference(_open)) {
        if (_items.containsKey(node)) told(node.$1, false);
      }
    }
    if (widget.selected case final before?) {
      final now = {
        for (final node in _tree.selected)
          if (_items.containsKey(node)) node.$1,
      };
      if (!setEquals(now, before)) widget.onSelectionChanged?.call(now);
    }
    // It shows what the app says, also where that has not changed.
    _take();
  }

  @override
  void initState() {
    super.initState();
    final roots = _read();
    _start(roots, _nodesOf(widget.expanded ?? widget.initiallyExpanded));
  }

  @override
  void didUpdateWidget(Fluent2Tree<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = _tree, roots = _read();
    if ((oldWidget.selected == null) != (widget.selected == null)) {
      _start(roots, _open);
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      return;
    }
    _takes = true;
    _tree.roots = roots;
    _take();
  }

  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  void _press(RawTreeItem<_Node<T>> item) {
    if (item.hasChildren && !widget.selectsBranches) {
      item.toggle();
    } else if (widget.onChanged case final change?) {
      change(item.row.node.$1);
    } else if (widget.selected != null) {
      item.select();
    }
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.tree],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final checks = widget.selected != null;
    final canCheck = checks && widget.onSelectionChanged != null;
    final isDead = widget.onChanged == null && !canCheck;
    return RawTree<_Node<T>>(
      controller: _tree,
      semanticLabel: widget.semanticLabel,
      labelOf: (node) => switch (_items[node]) {
        Fluent2TreeItem(:final label, :final aside?) => '$label, $aside',
        final item => item?.label ?? '',
      },
      onPressed: _press,
      rowBuilder: (context, row) => _TreeRow<T>(
        item: _items[row.row.node]!,
        row: row,
        selected: _isShown(row.row.node),
        checks: checks,
        canCheck: canCheck,
        disabled: !row.hasChildren && isDead,
        size: widget.size,
      ),
    );
  }
}

class _TreeRow<T> extends StatelessWidget {
  const _TreeRow({
    required this.item,
    required this.row,
    required this.selected,
    required this.checks,
    required this.canCheck,
    required this.disabled,
    required this.size,
  });

  final Fluent2TreeItem<T> item;
  final RawTreeItem<_Node<T>> row;
  final bool selected;

  /// Whether it has a check box, and whether that can be pressed.
  final bool checks, canCheck;
  final bool disabled;
  final Fluent2TreeSize size;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final windows = fluent2OnWindows(t), phone = fluent2OnMobile(t);
    final small = size == Fluent2TreeSize.small && !windows && !phone;
    final type = small ? t.caption1 : t.body1;
    final press = disabled ? Fluent2Press.disabled : row.states.press;
    final colors = windows ? _windowsColors(t, press) : _colors(t, press);
    final aside = item.aside;
    final glyph = row.expanded ? (item.openIcon ?? item.icon) : item.icon;
    final insets = windows
        ? Fluent2WinMetrics.treePadding
        : EdgeInsets.symmetric(vertical: t.spacing.xs);
    final face = fluent2EasedColors(colors, (context, inks) {
      final [fill, ink, arrowInk] = inks;
      final box = Container(
        constraints: BoxConstraints(minHeight: _height(context, t)),
        padding: EdgeInsetsDirectional.only(start: _indent(t)),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(t.radiusMedium),
        ),
        child: Row(
          children: [
            if (windows && checks) _check(context, t, press),
            if (row.hasChildren || windows) _arrow(context, t, arrowInk),
            if (!windows && checks) _check(context, t, press),
            if (glyph != null)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  end: small ? t.spacing.xxs : t.spacing.xs,
                ),
                child: fluent2IconSlot(
                  glyph,
                  size: phone ? Fluent2IconSize.i24 : Fluent2IconSize.i20,
                  color: ink,
                ),
              ),
            Expanded(
              // A label longer than the row wraps, as in Fluent UI, clear of the
              // edges, where the focus ring is.
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: windows ? 0 : t.spacing.xxs,
                  end: t.spacing.s,
                  top: insets.top,
                  bottom: insets.bottom,
                ),
                child: fluent2Text(
                  item.labelWidget ?? Text(item.label),
                  style: (selected && !windows ? type.strong : type).c(ink),
                ),
              ),
            ),
            if (aside != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: t.spacing.m),
                child: Text(
                  aside,
                  maxLines: 1,
                  style: t.caption1.c(t.textTertiary),
                ),
              ),
          ],
        ),
      );
      return fluent2ChosenRow(
        row: box,
        chosen: windows && selected,
        colors: t.colors,
        press: press,
        color: windows
            ? disabled
                  ? Fluent2WinColors.of(t).textFillColorDisabled
                  : Fluent2WinAccent.of(t).fill
            : null,
      );
    });
    return Padding(
      padding: windows
          ? Fluent2WinMetrics.treeMargin
          : EdgeInsets.only(bottom: t.spacing.xxs),
      child: !row.states.focused
          ? face
          : Stack(
              fit: StackFit.passthrough,
              children: [
                face,
                const Positioned.fill(
                  child: IgnorePointer(child: Fluent2FocusRing()),
                ),
              ],
            ),
    );
  }

  double _height(BuildContext context, Fluent2ThemeData t) => fluent2OnMobile(t)
      ? Fluent2Layout.rowOf(context, 48)
      : Fluent2Layout.controlExtent(
          context,
          // On Windows the margin makes it 32.
          fluent2OnWindows(t)
              ? 28
              : size == Fluent2TreeSize.small
              ? 24
              : 32,
        );

  double _indent(Fluent2ThemeData t) => fluent2OnWindows(t)
      ? row.row.depth * Fluent2WinMetrics.treeIndent
      // An item without an arrow begins where the others have their label.
      : row.row.depth * t.spacing.xxl + (row.hasChildren ? 0 : _arrowWidth(t));

  double _arrowWidth(Fluent2ThemeData t) => fluent2OnMobile(t)
      // Room for a finger.
      ? 40
      : t.spacing.xxl;

  // The background, the text and the arrow.
  List<Color> _colors(Fluent2ThemeData t, Fluent2Press press) {
    final c = t.colors;
    return [
      selected
          ? fluent2SubtleStep(t, c.subtleBackgroundSelected)
          : press.pick(
              c.subtleBackground,
              fluent2SubtleStep(t, c.subtleBackgroundHover),
              fluent2SubtleStep(t, c.subtleBackgroundPressed),
              c.subtleBackground,
            ),
      disabled
          ? t.textDisabled
          : selected
          ? c.neutralForeground2Selected
          : press.pick(
              c.neutralForeground2,
              c.neutralForeground2Hover,
              c.neutralForeground2Pressed,
            ),
      press.pick(
        c.neutralForeground3,
        c.neutralForeground3Hover,
        c.neutralForeground3Pressed,
      ),
    ];
  }

  // `TreeViewItemBackground*` and `TreeViewItemForeground*`. A checked item has
  // the background of a selected one.
  List<Color> _windowsColors(Fluent2ThemeData t, Fluent2Press press) {
    final w = Fluent2WinColors.of(t);
    final ink = press.pick(
      w.textFillColorPrimary,
      w.textFillColorPrimary,
      w.textFillColorSecondary,
      w.textFillColorDisabled,
    );
    return [
      selected || checks && row.selected
          ? press.pick(
              w.subtleFillColorSecondary,
              w.subtleFillColorTertiary,
              w.subtleFillColorSecondary,
              w.subtleFillColorTransparent,
            )
          : press.pick(
              w.subtleFillColorTransparent,
              w.subtleFillColorSecondary,
              w.subtleFillColorTertiary,
              w.subtleFillColorTransparent,
            ),
      ink,
      ink,
    ];
  }

  // The arrow, which has a press of its own. On Windows its room is there
  // without it too.
  Widget _arrow(BuildContext context, Fluent2ThemeData t, Color ink) {
    final windows = fluent2OnWindows(t);
    final Widget child;
    if (!row.hasChildren) {
      child = const SizedBox(width: Fluent2IconSize.i12);
    } else if (row.loading) {
      child = const Center(
        child: Fluent2Spinner(size: Fluent2SpinnerSize.extraTiny),
      );
    } else {
      child = AnimatedRotation(
        // The mirrored glyph turns the other way right to left, so
        // an open branch points down either way.
        turns: !row.expanded
            ? 0
            : Directionality.of(context) == TextDirection.rtl
            ? -0.25
            : 0.25,
        duration: Fluent2Motion.on(context) && !windows
            ? t.motion.normal
            : Duration.zero,
        curve: t.motion.easyEaseMax,
        child: Icon(
          Fluent2Icons.chevronRight12,
          size: Fluent2IconSize.i12,
          color: ink,
        ),
      );
    }
    const gap = Fluent2WinMetrics.treeArrowGap;
    final cell = SizedBox(
      width: windows
          ? (checks ? 0 : gap) + Fluent2IconSize.i12 + gap
          : _arrowWidth(t),
      height: _height(context, t),
      child: Align(
        alignment: windows && checks
            ? AlignmentDirectional.centerStart
            : Alignment.center,
        child: child,
      ),
    );
    return !row.hasChildren
        ? cell
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: row.toggle,
            child: cell,
          );
  }

  Widget _check(BuildContext context, Fluent2ThemeData t, Fluent2Press press) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canCheck ? row.select : null,
        child: Padding(
          padding: fluent2OnWindows(t)
              ? const EdgeInsetsDirectional.only(
                  start: Fluent2WinMetrics.treeCheckStart,
                  end: Fluent2WinMetrics.treeCheckEnd,
                )
              : EdgeInsets.symmetric(
                  horizontal: fluent2OnMobile(t) ? t.spacing.m : t.spacing.s,
                ),
          child: SizedBox(
            height: _height(context, t),
            child: Center(
              child: Fluent2CheckboxFace(
                value: row.selected
                    ? true
                    : row.partlySelected
                    ? null
                    : false,
                press: canCheck ? press : Fluent2Press.disabled,
              ),
            ),
          ),
        ),
      );
}
