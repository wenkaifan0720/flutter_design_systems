/// Menus, popovers, menu bars, command palettes and multi-select fields.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
// Material's words where ui_core has none: a popup menu's name, which an app
// without Material's localizations goes without.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../icons.dart';
import '../parts/cap_label.dart';
import '../parts/part_style.dart';
import '../parts/group_tap_target.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/chips_tokens.g.dart';
import '../internal/tokens/divider_tokens.g.dart';
import '../internal/tokens/input_chip_tokens.g.dart';
import '../internal/tokens/list_tokens.g.dart';
import '../internal/tokens/menu_tokens.g.dart';
import '../internal/tokens/segmented_menu_tokens.g.dart';
import '../internal/tokens/standard_menu_tokens.g.dart';
import '../internal/tokens/vibrant_menu_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../spacing.dart';
import '../states.dart';
import '../strings.dart';
import '../parts/styled_content.dart';
import '../parts/state_container.dart';
import '../theme.dart';
import 'overlays.dart';
import '../parts/style_layers.dart';
import 'chips.dart' show ExpressiveChip;
import 'progress.dart' show ExpressiveCircularProgressIndicator;
import 'select.dart' show ExpressiveSelectOption;
import 'selection.dart' show ExpressiveCheckbox;
import '../parts/child_widgets.dart';
import '../parts/entering.dart';
import '../parts/field_room.dart';

import '../glyphs.dart';

// ---------------------------------------------------------------------------
// Entries.

/// One row of a menu, such as an [ExpressiveMenuItem] or an
/// [ExpressiveMenuDivider].
sealed class ExpressiveMenuEntry {
  const ExpressiveMenuEntry({this.style});

  /// The style of this row.
  ///
  /// Doesn't use `corners`, `padding`, `minimumSize`, `textStyle` and
  /// `iconSize`. Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;
}

/// An action in a menu. The menu closes, and then [onPressed] is called.
class ExpressiveMenuItem extends ExpressiveMenuEntry {
  /// An action with [label].
  const ExpressiveMenuItem(
    this.label, {
    super.style,
    this.onPressed,
    this.icon,
    this.supportingText,
    this.trailingText,
    this.trailingIcon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors, except in a vibrant menu.
  final bool isDestructiveAction;

  /// An icon before the label.
  final Widget? icon;

  /// A second line under the label.
  final Widget? supportingText;

  /// A text at the end, such as a shortcut.
  final Widget? trailingText;

  /// An icon at the end, when there is no [trailingText].
  final Widget? trailingIcon;

  /// Whether it can be chosen.
  bool get enabled => onPressed != null;
}

/// A row that is on or off. The menu stays open unless [closesMenu] is true.
class ExpressiveMenuCheckItem extends ExpressiveMenuEntry {
  /// A row with [label].
  const ExpressiveMenuCheckItem(
    this.label, {
    super.style,
    required this.value,
    required this.onChanged,
    this.icon,
    this.checkedIcon,
    this.supportingText,
    this.trailingText,
    this.closesMenu = false,
  });

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// An icon before the label.
  final Widget? icon;

  /// The icon while on; when null, the [icon] or else a check mark.
  final Widget? checkedIcon;

  /// A second line under the label.
  final Widget? supportingText;

  /// A text at the end, such as a shortcut.
  final Widget? trailingText;

  /// Whether the menu closes when it is pressed.
  final bool closesMenu;

  /// Whether it can be changed.
  bool get enabled => onChanged != null;
}

/// One of several options, of which one is chosen.
class ExpressiveMenuRadioItem extends ExpressiveMenuEntry {
  /// An option with [label].
  const ExpressiveMenuRadioItem(
    this.label, {
    super.style,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.selectedIcon,
    this.supportingText,
    this.trailingText,
    this.closesMenu = true,
    this.check = true,
  });

  /// The label.
  final Widget label;

  /// Whether it is the chosen one.
  final bool selected;

  /// Whether the check mark is before the label. If false, it is at the end.
  final bool check;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onSelected;

  /// An icon before the label.
  final Widget? icon;

  /// The icon while chosen; when null, the [icon] or else a check mark.
  final Widget? selectedIcon;

  /// A second line under the label.
  final Widget? supportingText;

  /// A text at the end, such as a shortcut.
  final Widget? trailingText;

  /// Whether the menu closes when it is chosen.
  final bool closesMenu;

  /// Whether it can be chosen.
  bool get enabled => onSelected != null;
}

/// A row that opens another menu beside it.
class ExpressiveMenuSubmenu extends ExpressiveMenuEntry {
  /// A row with [label] that opens a menu of [groups].
  const ExpressiveMenuSubmenu(
    this.label, {
    super.style,
    required this.groups,
    this.icon,
    this.supportingText,
  });

  /// The label.
  final Widget label;

  /// The groups of the menu that it opens.
  final List<ExpressiveMenuGroup> groups;

  /// An icon before the label.
  final Widget? icon;

  /// A second line under the label.
  final Widget? supportingText;

  /// Whether it can be opened.
  bool get enabled => groups.isNotEmpty;
}

/// A line between two rows.
class ExpressiveMenuDivider extends ExpressiveMenuEntry {
  /// A line between two rows.
  const ExpressiveMenuDivider();
}

/// A line of text in a menu that can't be chosen, such as "No results". A
/// screen reader reads it when it changes.
class ExpressiveMenuNote extends ExpressiveMenuEntry {
  /// A text from [builder].
  const ExpressiveMenuNote(this.builder, {super.style});

  /// Builds the text.
  final WidgetBuilder builder;
}

/// Rows of a menu that belong together, with an optional [label] above them.
@immutable
class ExpressiveMenuGroup {
  /// A group of [entries].
  const ExpressiveMenuGroup(this.entries, {this.label});

  /// The rows, in order.
  final List<ExpressiveMenuEntry> entries;

  /// The label above the rows.
  final Widget? label;
}

// ---------------------------------------------------------------------------
// The menu surface.

/// The surface of an open menu with its rows, for a place on a page.
///
/// To open a menu from a button use an [ExpressiveMenu].
class ExpressiveMenuSurface extends StatelessWidget {
  /// A surface with [groups].
  const ExpressiveMenuSurface({
    required this.groups,
    this.style,
    this.vibrant = false,
    super.key,
  }) : _exposed = false;

  const ExpressiveMenuSurface._popup({
    required this.groups,
    this.style,
    required this.vibrant,
    this._exposed = false,
  });

  /// Its style, over [ExpressiveThemeData.menuTheme].
  final ExpressiveComponentThemeData? style;

  /// The groups, from top to bottom.
  final List<ExpressiveMenuGroup> groups;

  /// Whether it has stronger colours.
  final bool vibrant;

  /// Whether it is the list of a field, which has other corners.
  final bool _exposed;

  @override
  Widget build(BuildContext context) {
    final visible = <ExpressiveMenuGroup>[
      for (final group in groups)
        if (group.entries.isNotEmpty || group.label != null) group,
    ];
    Widget menu = ExpressiveTheme(
      data: context.expressiveTheme.copyWith(
        menuTheme: context.expressiveTheme.menuTheme.layeredUnder(style),
      ),
      child: IntrinsicWidth(
        // One group scrolls its items inside its own padding, its container
        // standing still round them; several scroll together.
        child: visible.length == 1
            ? _MenuGroup(
                group: visible.single,
                shapes: _exposed
                    ? _exposedShapes(context)
                    : _groupShapes(context, 0, 1),
                vibrant: vibrant,
                scrolls: true,
              )
            : SingleChildScrollView(
                primary: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ExpressiveSegmentedMenuTokens.segmentedGap,
                  children: <Widget>[
                    for (var i = 0; i < visible.length; i++)
                      _MenuGroup(
                        group: visible[i],
                        shapes: _groupShapes(context, i, visible.length),
                        reach: ExpressiveOuterCorners.inColumn(
                          i,
                          visible.length,
                        ),
                        vibrant: vibrant,
                      ),
                  ],
                ),
              ),
      ),
    );
    // Laid out on a page: one lit row of its own, the pointer's under the
    // pointer (it takes no focus from the page), else the keys'.
    if (_LeadScope.read(context) == null) {
      menu = _LeadHost(initial: _Lead.keys, followsPointer: false, child: menu);
    }
    return RawMenuSemantics(child: menu);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<ExpressiveMenuGroup>('groups', groups))
      ..add(FlagProperty('vibrant', value: vibrant, ifTrue: 'vibrant'));
  }
}

/// The corners of a field's list.
({ExpressiveCornerBorder rest, ExpressiveCornerBorder inactive}) _exposedShapes(
  BuildContext context,
) {
  final shape = context.expressiveTheme.shapes.of(
    ExpressiveMenuTokens.containerShape,
  );
  return (rest: shape, inactive: shape);
}

/// The corners of group [index] of [count].
({ExpressiveCornerBorder rest, ExpressiveCornerBorder inactive}) _groupShapes(
  BuildContext context,
  int index,
  int count,
) {
  final shapes = context.expressiveTheme.shapes;
  final inactive = shapes.of(
    ExpressiveSegmentedMenuTokens.inactiveContainerShape,
  );
  if (count == 1) {
    return (
      rest: shapes.of(ExpressiveSegmentedMenuTokens.containerShape),
      inactive: inactive,
    );
  }
  final outer = shapes.large.topStart;
  final inner = shapes.small.topStart;
  final style = shapes.large.style;
  final rest = index == 0
      ? ExpressiveCornerBorder(
          topStart: outer,
          topEnd: outer,
          bottomEnd: inner,
          bottomStart: inner,
          style: style,
          keepsBody: true,
        )
      : index == count - 1
      ? ExpressiveCornerBorder(
          topStart: inner,
          topEnd: inner,
          bottomEnd: outer,
          bottomStart: outer,
          style: style,
          keepsBody: true,
        )
      : shapes.of(ExpressiveSegmentedMenuTokens.groupShape);
  return (rest: rest, inactive: inactive);
}

typedef _MenuRowGeometry = ({
  ExpressivePressShapes shapes,
  bool first,
  bool last,
});

/// The shape of a row, whose corners fit those of its group.
_MenuRowGeometry _itemGeometry(
  BuildContext context,
  ExpressiveCornerBorder panel, {
  required bool first,
  required bool last,
}) {
  final shapes = context.expressiveTheme.shapes;
  ExpressiveCornerSize inset(ExpressiveCornerSize corner) =>
      corner.fraction == 0
      ? ExpressiveCornerSize.dp(
          math.max(0.0, corner.dp - ExpressiveMenuBehavior.itemInset),
        )
      : corner;
  ExpressiveCornerBorder row(ExpressiveShapeKey token) {
    final inner = shapes.of(token);
    return ExpressiveCornerBorder(
      topStart: first ? inset(panel.topStart) : inner.topStart,
      topEnd: first ? inset(panel.topEnd) : inner.topEnd,
      bottomStart: last ? inset(panel.bottomStart) : inner.bottomStart,
      bottomEnd: last ? inset(panel.bottomEnd) : inner.bottomEnd,
      style: panel.style,
      keepsBody: panel.keepsBody,
    );
  }

  return (
    first: first,
    last: last,
    shapes: ExpressivePressShapes.all(
      row(ExpressiveSegmentedMenuTokens.itemSelectedShape),
    ),
  );
}

/// A group with its surface.
class _MenuGroup extends StatefulWidget {
  const _MenuGroup({
    required this.group,
    required this.shapes,
    required this.vibrant,
    this.scrolls = false,
    this.reach = ExpressiveOuterCorners.all,
  });

  final ExpressiveMenuGroup group;
  final ({ExpressiveCornerBorder rest, ExpressiveCornerBorder inactive}) shapes;
  final bool vibrant;

  /// Whether its rows scroll when there is too little height.
  final bool scrolls;

  /// The corners that a style's `corners` change.
  final ExpressiveOuterCorners reach;

  @override
  State<_MenuGroup> createState() => _MenuGroupState();
}

class _MenuGroupState extends State<_MenuGroup> {
  bool _hovered = false;
  bool _hasBeenHovered = false;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final container = ExpressiveComponentThemeData.resolve(
      t.menuTheme.backgroundColor,
      const <WidgetState>{},
      c.role(
        widget.vibrant
            ? ExpressiveVibrantMenuTokens.containerColor
            : ExpressiveStandardMenuTokens.containerColor,
      ),
    );
    final entries = widget.group.entries;
    final label = widget.group.label;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = _hasBeenHovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ExpressiveSpringShape(
        value: _hasBeenHovered && !_hovered
            ? widget.shapes.inactive
            : widget.shapes.rest,
        motion: ExpressiveMenuBehavior.groupShapeMotion,
        builder: (context, shape, _) => ExpressiveSurface(
          componentStyle: t.menuTheme,
          states: {if (_hovered) WidgetState.hovered},
          outerCorners: widget.reach,
          shape: shape,
          color: container,
          shadowElevation: ExpressiveMenuTokens.containerElevation,
          child: _menuInset(
            scrolls: widget.scrolls,
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (label != null)
                  _GroupLabel(
                    label,
                    vibrant: widget.vibrant,
                    states: {if (_hovered) WidgetState.hovered},
                  ),
                for (final (index, entry) in entries.indexed)
                  if (entry is ExpressiveMenuDivider)
                    const _MenuDivider()
                  else if (entry is ExpressiveMenuNote)
                    _MenuNote(entry, vibrant: widget.vibrant)
                  else
                    _MenuEntryTile(
                      entry: entry,
                      geometry: _itemGeometry(
                        context,
                        shape as ExpressiveCornerBorder,
                        first: label == null && index == 0,
                        last: index == entries.length - 1,
                      ),
                      vibrant: widget.vibrant,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The space between the rows and the edge of the menu.
Widget _menuInset(
  Widget list, {
  bool scrolls = false,
  bool rowsInset = false,
}) => Builder(
  builder: (context) => Padding(
    padding: EdgeInsets.symmetric(
      vertical:
          rowsInset || ExpressiveMinimumInteractiveSize.enforcedAt(context)
          ? _rowGap
          : ExpressiveSegmentedMenuTokens.groupPadding,
    ),
    child: scrolls ? SingleChildScrollView(primary: false, child: list) : list,
  ),
);

/// Half of the space between two rows.
const double _rowGap = ExpressiveSegmentedMenuTokens.groupPadding / 2;

/// The height of a row with its tap target.
const double _row = ExpressiveHostBehavior.minimumInteractiveComponentSize;

/// The least height of a row as it is drawn.
const double _rowFace = _row - 2 * _rowGap;

/// A line of text that can't be chosen.
class _MenuNote extends StatelessWidget {
  const _MenuNote(this.note, {required this.vibrant});

  final ExpressiveMenuNote note;
  final bool vibrant;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    const states = <WidgetState>{};
    final style = t.type.bodyMedium
        .merge(t.menuTheme.textStyle?.resolve(states))
        .merge(note.style?.textStyle?.resolve(states))
        .copyWith(
          color:
              note.style?.foregroundColor?.resolve(states) ??
              t.colors.role(
                vibrant
                    ? ExpressiveVibrantMenuTokens.itemSupportingTextColor
                    : ExpressiveStandardMenuTokens.itemSupportingTextColor,
              ),
        );
    return Semantics(
      container: true,
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: ExpressiveMenuBehavior.itemMinWidth,
          maxWidth: ExpressiveMenuBehavior.itemMaxWidth,
          minHeight: ExpressiveSegmentedMenuTokens.item,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal:
                ExpressiveMenuBehavior.itemInset +
                ExpressiveMenuBehavior.itemHorizontalPadding,
            vertical: ExpressiveMenuBehavior.itemVerticalPadding,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: DefaultTextStyle.merge(
              style: style,
              child: Builder(builder: note.builder),
            ),
          ),
        ),
      ),
    );
  }
}

/// The label of a group.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(
    this.label, {
    required this.vibrant,
    this.states = const {},
  });

  final Widget label;
  final bool vibrant;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Semantics(
      header: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: ExpressiveMenuBehavior.itemMinWidth,
          maxWidth: ExpressiveMenuBehavior.itemMaxWidth,
          minHeight: ExpressiveMenuBehavior.groupLabelMinHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ExpressiveMenuBehavior.groupLabelPaddingStart,
            end: ExpressiveMenuBehavior.groupLabelPaddingEnd,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: expressiveTextChild(
              expressiveTextChild(label),
              style: t.type.labelLarge
                  .merge(t.menuTheme.textStyle?.resolve(states))
                  .copyWith(
                    color: ExpressiveComponentThemeData.resolve(
                      t.menuTheme.foregroundColor,
                      states,
                      t.colors.role(
                        vibrant
                            ? ExpressiveVibrantMenuTokens.itemLabelTextColor
                            : ExpressiveStandardMenuTokens.itemLabelTextColor,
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

/// The line between two rows.
class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ExpressiveMenuBehavior.dividerHorizontalPadding,
      vertical: ExpressiveMenuBehavior.dividerVerticalPadding,
    ),
    child: SizedBox(
      height: ExpressiveDividerTokens.thickness,
      child: ColoredBox(
        color: context.expressiveTheme.colors.role(
          ExpressiveDividerTokens.color,
        ),
      ),
    ),
  );
}

/// The colours of a row in one state.
typedef _ItemColors = ({
  Color container,
  Color text,
  Color leading,
  Color trailing,
});

/// [colors] with the colour of errors, for an action that destroys something.
_ItemColors _lossColors(
  BuildContext context,
  _ItemColors colors, {
  required bool loss,
}) {
  if (!loss) return colors;
  final error = context.expressiveTheme.colors.error;
  return (
    container: colors.container,
    text: error,
    leading: error,
    trailing: error,
  );
}

/// The colours of a row, with those of the menu's style.
_ItemColors _itemColors(
  BuildContext context, {
  required bool selectable,
  required bool vibrant,
  required bool enabled,
  required bool selected,
}) {
  final colors = _tokenItemColors(
    context,
    selectable: selectable,
    vibrant: vibrant,
    enabled: enabled,
    selected: selected,
  );
  final theme = context.expressiveTheme.menuTheme;
  if (theme.isEmpty) return colors;
  final chosen = selectable && selected;
  final states = expressiveComponentStates(enabled: enabled, selected: chosen);
  Color on(Color fallback) => ExpressiveComponentThemeData.resolve(
    theme.foregroundColor,
    states,
    fallback,
  );
  return (
    container: enabled && chosen
        ? ExpressiveComponentThemeData.resolve(
            theme.backgroundColor,
            states,
            colors.container,
          )
        : colors.container,
    text: on(colors.text),
    leading: on(colors.leading),
    trailing: on(colors.trailing),
  );
}

_ItemColors _tokenItemColors(
  BuildContext context, {
  required bool selectable,
  required bool vibrant,
  required bool enabled,
  required bool selected,
}) {
  final c = context.expressiveTheme.colors;
  if (vibrant) {
    final container = c.role(ExpressiveVibrantMenuTokens.containerColor);
    if (!enabled) {
      return (
        container: container,
        text: c.onSurfaceVariant,
        leading: c.onSurfaceVariant,
        trailing: c.onSurfaceVariant,
      );
    }
    if (selectable && selected) {
      return (
        container: c.role(
          ExpressiveVibrantMenuTokens.itemSelectedContainerColor,
        ),
        text: c.role(ExpressiveVibrantMenuTokens.itemSelectedLabelTextColor),
        leading: c.role(
          ExpressiveVibrantMenuTokens.itemSelectedLeadingIconColor,
        ),
        trailing: c.role(
          ExpressiveVibrantMenuTokens.itemSelectedTrailingIconColor,
        ),
      );
    }
    return (
      container: container,
      text: c.role(ExpressiveVibrantMenuTokens.itemLabelTextColor),
      leading: c.role(ExpressiveVibrantMenuTokens.itemLeadingIconColor),
      trailing: c.role(ExpressiveVibrantMenuTokens.itemTrailingIconColor),
    );
  }
  if (!selectable) {
    // `defaultMenuItemColors`: the list item's colours on no container.
    final container = c.role(ExpressiveStandardMenuTokens.containerColor);
    if (!enabled) {
      return (
        container: container.withValues(alpha: 0),
        text: c.onSurfaceVariant,
        leading: c.onSurfaceVariant,
        trailing: c.onSurfaceVariant,
      );
    }
    return (
      container: container.withValues(alpha: 0),
      text: c.role(ExpressiveListTokens.itemLabelTextColor),
      leading: c.role(ExpressiveListTokens.itemLeadingIconColor),
      trailing: c.role(ExpressiveListTokens.itemTrailingIconColor),
    );
  }
  final container = c.role(ExpressiveStandardMenuTokens.containerColor);
  if (!enabled) {
    return (
      container: container,
      text: c.onSurfaceVariant,
      leading: c.onSurfaceVariant,
      trailing: c.onSurfaceVariant,
    );
  }
  if (selected) {
    return (
      container: c.role(
        ExpressiveStandardMenuTokens.itemSelectedContainerColor,
      ),
      text: c.role(ExpressiveStandardMenuTokens.itemSelectedLabelTextColor),
      leading: c.role(
        ExpressiveStandardMenuTokens.itemSelectedLeadingIconColor,
      ),
      trailing: c.role(
        ExpressiveStandardMenuTokens.itemSelectedTrailingIconColor,
      ),
    );
  }
  return (
    container: container,
    text: c.role(ExpressiveStandardMenuTokens.itemLabelTextColor),
    leading: c.role(ExpressiveStandardMenuTokens.itemLeadingIconColor),
    trailing: c.role(ExpressiveStandardMenuTokens.itemTrailingIconColor),
  );
}

// ---------------------------------------------------------------------------
// One lit row.

/// Whether the pointer or the keyboard last moved in the menu.
enum _Lead {
  /// The pointer.
  pointer,

  /// The keyboard, or something else that moved the focus.
  keys,
}

/// How a row is highlighted.
enum _Light {
  /// Not at all.
  off,

  /// As under the pointer.
  plate,

  /// With a focus ring.
  ring,
}

/// Which one row of the menu is highlighted, by the pointer or by the keyboard.
class _MenuLead extends ValueNotifier<_Lead> {
  _MenuLead(super.value, {required this.followsPointer});

  /// Whether the pointer takes the focus to the row under it.
  final bool followsPointer;

  /// The focus node around the rows.
  FocusNode? rows;

  /// The row to which the pointer last took the focus.
  FocusNode? pointerFocus;

  /// The highlighted row, or null.
  final ValueNotifier<Object?> lit = ValueNotifier<Object?>(null);

  bool _disposed = false;

  /// Notes that [row] is highlighted, or no longer.
  void lightChanged(Object row, {required bool on}) {
    if (_disposed) return;
    if (on) {
      lit.value = row;
    } else if (lit.value == row) {
      lit.value = null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    lit.dispose();
    super.dispose();
  }

  /// How to highlight a row in this state.
  _Light lightOf({required bool focused, required bool hovered}) =>
      switch (value) {
        _Lead.pointer =>
          (followsPointer ? focused : hovered) ? _Light.plate : _Light.off,
        _Lead.keys => focused ? _Light.ring : _Light.off,
      };

  /// Highlights the row under the pointer, whose focus node is [focus].
  void pointerOver(FocusNode? focus) {
    value = _Lead.pointer;
    pointerFocus = focus;
    if ((followsPointer || (rows?.hasFocus ?? false)) &&
        focus != null &&
        focus.canRequestFocus &&
        !focus.hasPrimaryFocus) {
      focus.requestFocus();
    }
  }
}

/// How to highlight a row outside a menu.
_Light _lightAlone({required bool focused, required bool hovered}) => hovered
    ? _Light.plate
    : focused
    ? _Light.ring
    : _Light.off;

/// Gives the rows the menu's highlight.
class _LeadScope extends InheritedNotifier<_MenuLead> {
  const _LeadScope({required _MenuLead lead, required super.child})
    : super(notifier: lead);

  /// The highlight of the menu around [context]; it follows its changes.
  static _MenuLead? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LeadScope>()?.notifier;

  /// The highlight of the menu around [context], read once.
  static _MenuLead? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_LeadScope>()?.notifier;
}

/// Keys such as Shift, which do nothing here.
final Set<LogicalKeyboardKey> _modifierKeys = <LogicalKeyboardKey>{
  LogicalKeyboardKey.shift,
  LogicalKeyboardKey.shiftLeft,
  LogicalKeyboardKey.shiftRight,
  LogicalKeyboardKey.control,
  LogicalKeyboardKey.controlLeft,
  LogicalKeyboardKey.controlRight,
  LogicalKeyboardKey.alt,
  LogicalKeyboardKey.altLeft,
  LogicalKeyboardKey.altRight,
  LogicalKeyboardKey.meta,
  LogicalKeyboardKey.metaLeft,
  LogicalKeyboardKey.metaRight,
  LogicalKeyboardKey.capsLock,
  LogicalKeyboardKey.fn,
};

/// Keeps the highlight of a menu, and hands it to the keyboard when a key is
/// pressed.
class _LeadHost extends StatefulWidget {
  const _LeadHost({
    required this.initial,
    required this.followsPointer,
    required this.child,
  });

  /// Whether the pointer or the keyboard has the highlight at first.
  final _Lead initial;

  /// As [_MenuLead.followsPointer].
  final bool followsPointer;

  final Widget child;

  @override
  State<_LeadHost> createState() => _LeadHostState();
}

class _LeadHostState extends State<_LeadHost> {
  final FocusNode _rows = FocusNode(
    debugLabel: 'ExpressiveMenu rows',
    canRequestFocus: false,
    skipTraversal: true,
  );
  late final _MenuLead _lead = _MenuLead(
    widget.initial,
    followsPointer: widget.followsPointer,
  )..rows = _rows;

  @override
  void initState() {
    super.initState();
    // A menu that does not hold the focus itself: the focus coming into it
    // other than by the pointer (Tab, a key that opened it) is the keys'.
    if (!widget.followsPointer) _rows.addListener(_focusMoved);
  }

  void _focusMoved() {
    if (_rows.hasFocus &&
        FocusManager.instance.primaryFocus != _lead.pointerFocus) {
      _lead.value = _Lead.keys;
    }
  }

  @override
  void dispose() {
    _rows.removeListener(_focusMoved);
    _lead.dispose();
    _rows.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _modifierKeys.contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    _lead.value = _Lead.keys;
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => _LeadScope(
    lead: _lead,
    child: Focus(
      focusNode: _rows,
      includeSemantics: false,
      onKeyEvent: _onKey,
      child: widget.child,
    ),
  );
}

/// One entry as a row.
class _MenuEntryTile extends StatefulWidget {
  const _MenuEntryTile({
    required this.entry,
    required this.geometry,
    required this.vibrant,
  });

  final ExpressiveMenuEntry entry;
  final _MenuRowGeometry geometry;
  final bool vibrant;

  @override
  State<_MenuEntryTile> createState() => _MenuEntryTileState();
}

class _MenuEntryTileState extends State<_MenuEntryTile> {
  /// The new value after a press, until the app gives one.
  bool? _checked;

  bool _submenuOpen = false;

  @override
  void didUpdateWidget(_MenuEntryTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.entry;
    final entry = widget.entry;
    if (old is ExpressiveMenuCheckItem &&
        entry is ExpressiveMenuCheckItem &&
        old.value != entry.value) {
      _checked = null;
    }
  }

  /// Closes the menu, and those that opened it.
  void _closeMenu() => _closeEnclosingMenu(context, chosen: true);

  Future<void> _openSubmenu(ExpressiveMenuSubmenu submenu) async {
    final route = ModalRoute.of(context);
    setState(() => _submenuOpen = true);
    final chosen = await _showMenuRoute(
      context,
      anchor: null,
      position: ExpressiveMenuPosition.end,
      label: expressiveChildText(submenu.label),
      listKeys: true,
      focusItem: _openKeyHeld(),
      content: (context) => ExpressiveMenuSurface._popup(
        groups: submenu.groups,
        vibrant: widget.vibrant,
      ),
    );
    if (!mounted) return;
    setState(() => _submenuOpen = false);
    if (chosen != true) return;
    if (route is _MenuRoute && route.isActive) {
      route.close(chosen: true);
    } else if (mounted) {
      _closeEnclosingMenu(context, chosen: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    switch (entry) {
      case ExpressiveMenuItem():
        final enabled = entry.enabled && entry.onPressed != null;
        return _MenuItemTile(
          style: entry.style,
          label: entry.label,
          supportingText: entry.supportingText,
          icon: entry.icon,
          trailing: _trailing(entry.trailingText, entry.trailingIcon),
          geometry: widget.geometry,
          colors: _lossColors(
            context,
            _itemColors(
              context,
              selectable: false,
              vibrant: widget.vibrant,
              enabled: enabled,
              selected: false,
            ),
            loss: entry.isDestructiveAction && enabled && !widget.vibrant,
          ),
          role: ExpressivePressRole.button,
          onPressed: enabled
              ? () {
                  _closeMenu();
                  entry.onPressed!();
                }
              : null,
        );
      case ExpressiveMenuCheckItem():
        final enabled = entry.enabled && entry.onChanged != null;
        final checked = _checked ?? entry.value;
        return _MenuItemTile(
          style: entry.style,
          label: entry.label,
          supportingText: entry.supportingText,
          icon: entry.icon,
          selectedIcon:
              entry.checkedIcon ??
              (entry.icon == null
                  ? const ExpressiveGlyph(RawGlyph.check)
                  : null),
          selected: checked,
          trailing: _trailing(entry.trailingText, null),
          geometry: widget.geometry,
          colors: _itemColors(
            context,
            selectable: true,
            vibrant: widget.vibrant,
            enabled: enabled,
            selected: checked,
          ),
          restColors: _restColors(context, enabled: enabled),
          role: ExpressivePressRole.checkbox,
          onPressed: enabled
              ? () {
                  setState(() => _checked = !checked);
                  if (entry.closesMenu) _closeMenu();
                  entry.onChanged!(!checked);
                }
              : null,
        );
      case ExpressiveMenuRadioItem():
        final enabled = entry.enabled && entry.onSelected != null;
        return _MenuItemTile(
          style: entry.style,
          label: entry.label,
          supportingText: entry.supportingText,
          icon: entry.icon,
          selectedIcon:
              entry.selectedIcon ??
              (entry.icon == null && entry.check
                  ? const ExpressiveGlyph(RawGlyph.check)
                  : null),
          selected: entry.selected,
          // A select's list marks its choice at the row's end, where it
          // stays while another row is lit.
          trailing:
              _trailing(entry.trailingText, null) ??
              (!entry.check && entry.selected && entry.icon == null
                  ? const ExpressiveGlyph(RawGlyph.check)
                  : null),
          geometry: widget.geometry,
          colors: _itemColors(
            context,
            selectable: true,
            vibrant: widget.vibrant,
            enabled: enabled,
            selected: entry.selected,
          ),
          restColors: _restColors(context, enabled: enabled),
          role: ExpressivePressRole.radio,
          onPressed: enabled
              ? () {
                  if (entry.closesMenu) _closeMenu();
                  entry.onSelected!();
                }
              : null,
        );
      case ExpressiveMenuSubmenu():
        final enabled = entry.enabled && entry.groups.isNotEmpty;
        final forward = Directionality.of(context) == TextDirection.ltr
            ? ExpressiveSymbols.keyboardArrowRight
            : ExpressiveSymbols.keyboardArrowLeft;
        return RawOpener(
          isOpen: _submenuOpen,
          child: _MenuItemTile(
            style: entry.style,
            label: entry.label,
            supportingText: entry.supportingText,
            icon: entry.icon,
            selected: _submenuOpen,
            trailing: Icon(forward),
            geometry: widget.geometry,
            colors: _itemColors(
              context,
              selectable: true,
              vibrant: widget.vibrant,
              enabled: enabled,
              selected: _submenuOpen,
            ),
            restColors: _restColors(context, enabled: enabled),
            role: ExpressivePressRole.button,
            onPressed: enabled ? () => _openSubmenu(entry) : null,
          ),
        );
      case ExpressiveMenuDivider():
        return const SizedBox.shrink();
      case ExpressiveMenuNote():
        return _MenuNote(entry, vibrant: widget.vibrant);
    }
  }

  /// The colours of a row that isn't chosen.
  _ItemColors _restColors(BuildContext context, {required bool enabled}) =>
      _itemColors(
        context,
        selectable: true,
        vibrant: widget.vibrant,
        enabled: enabled,
        selected: false,
      );

  Widget? _trailing(Widget? text, Widget? icon) {
    if (text != null) {
      // A shortcut's keys on the item's middle, by their capitals, as its
      // label is.
      return expressiveCapLabel(text);
    }
    if (icon != null) {
      return expressivePlainIconChild(icon);
    }
    return null;
  }
}

/// A row with its icon, its label and what is at its end.
class _MenuItemTile extends StatelessWidget {
  const _MenuItemTile({
    required this.label,
    this.style,
    required this.geometry,
    required this.colors,
    _ItemColors? restColors,
    required this.role,
    required this.onPressed,
    this.supportingText,
    this.icon,
    this.selectedIcon,
    this.selected = false,
    this.trailing,
  }) : restColors = restColors ?? colors;

  final Widget label;
  final ExpressiveComponentThemeData? style;
  final Widget? supportingText;
  final Widget? icon;
  final Widget? selectedIcon;
  final bool selected;
  final Widget? trailing;
  final _MenuRowGeometry geometry;
  final _ItemColors colors;

  /// The colours while not chosen.
  final _ItemColors restColors;
  final ExpressivePressRole role;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final enabled = onPressed != null;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ExpressiveMenuBehavior.itemInset,
        vertical: supportingText == null
            ? 0
            : ExpressiveMenuBehavior.itemInsetVerticalWithSupportingText,
      ),
      child: _LitItem(
        enabled: enabled,
        builder: (focus, states, light, yielded) {
          // Another row lit: the chosen row lends it the light, keeping its
          // mark (its check) and its words on the menu's own colours, so
          // one row at a time reads as current.
          final colors = yielded ? restColors : this.colors;
          final hover =
              t.menuTheme.overlayColor?.resolve(const {WidgetState.hovered}) ??
              t.stateLayers.layerOf(colors.text, const {WidgetState.hovered});
          // The pointer's light is the container's own colour, springing
          // from row to row; the hover and focus layers stay off, so a
          // pointer resting where the menu opened, or a row the keys left,
          // lights nothing. A press keeps its ripple.
          Color lit(Color base) => light == _Light.plate && hover != null
              ? Color.alphaBlend(hover, base)
              : base;
          final item = ExpressivePressable(
            style: style,
            componentStyle: t.menuTheme.copyWith(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                final own = selected && enabled && !yielded
                    ? t.menuTheme.backgroundColor?.resolve(states)
                    : null;
                return own == null ? null : lit(own);
              }),
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? t.menuTheme.overlayColor?.resolve(states)
                    : const Color(0x00000000),
              ),
            ),
            focusNode: focus,
            statesController: states,
            shapes: geometry.shapes,
            motion: ExpressiveMenuBehavior.itemShapeMotion,
            colorMotion: ExpressiveMenuBehavior.itemColorMotion,
            color: lit(colors.container),
            contentColor: colors.text,
            selected: selected,
            role: role,
            onPressed: onPressed,
            // The keys' light is the focus indicator alone, inside the item:
            // the item stands 4dp in from the menu's edges, and a ring 2dp
            // out would lie under its neighbours.
            focusInward: true,
            focusRing: light == _Light.ring,
            // Every row centred in its target, its container [_rowFace] at
            // least: 4dp between containers and from the menu's ends, as at its
            // sides, at every density.
            child: ExpressiveMinimumInteractiveSize.enforcedAt(context)
                ? ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: _rowFace),
                    child: _itemContent(context, colors),
                  )
                : _itemContent(context, colors),
          );
          // The row round the container where targets are kept ([_row], or an
          // app's higher minimum): a tap in the 2dp between two containers takes
          // the nearer row.
          if (!ExpressiveMinimumInteractiveSize.enforcedAt(context)) {
            return item;
          }
          return ExpressiveGroupTapTarget(
            minSize: Size(
              0,
              math.max(
                _row,
                ExpressiveMinimumInteractiveSize.minimumSizeAt(context).height,
              ),
            ),
            child: item,
          );
        },
      ),
    );
  }

  /// The content of the row.
  Widget _itemContent(BuildContext context, _ItemColors colors) {
    final t = context.expressiveTheme;
    return Builder(
      builder: (context) {
        final scope = ExpressiveStyleScope.maybeOf(context)!;
        final scoped = scope.style;
        final states = scope.states;
        final hasLeading = icon != null || selectedIcon != null;
        final iconSize =
            scoped.iconSize?.resolve(states) ??
            ExpressiveSegmentedMenuTokens.itemLeadingIconSize;
        // Under a field's list, the words where the field's value starts
        // and an icon under the field's leading icon (centred 28dp
        // before the words); else the item's own padding.
        double start = ExpressiveMenuBehavior.itemHorizontalPadding;
        double gap = ExpressiveMenuBehavior.itemIconSpacing;
        final words = _WordsStart.of(context);
        if (words != null) {
          // Density widens or narrows the padding by this much; the
          // measured field already has it.
          final density = t.density.horizontal * 2;
          final iconStart = words - 28 - iconSize / 2;
          if (!hasLeading) {
            start = math.max(
              0.0,
              words - ExpressiveMenuBehavior.itemInset - density,
            );
          } else if (iconStart - ExpressiveMenuBehavior.itemInset - density >=
              4) {
            start = iconStart - ExpressiveMenuBehavior.itemInset - density;
            gap = words - iconStart - iconSize;
          }
        }
        final textStyle = t.type.labelLarge.merge(
          scoped.textStyle?.resolve(states),
        );
        final Widget text = supportingText == null
            ? expressiveCapLabel(expressiveTextChild(label, style: textStyle))
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  expressiveTextChild(label, style: textStyle),
                  expressiveTextChild(
                    expressiveTextChild(supportingText!),
                    style: t.type.bodyMedium.merge(
                      scoped.textStyle?.resolve(states),
                    ),
                  ),
                ],
              );
        return _ItemWidth(
          child: ExpressiveStyledContent(
            center: false,
            minimumSize: const Size(
              ExpressiveMenuBehavior.itemMinWidth,
              ExpressiveSegmentedMenuTokens.item,
            ),
            textStyle: textStyle,
            iconSize: ExpressiveSegmentedMenuTokens.itemLeadingIconSize,
            padding: EdgeInsetsDirectional.fromSTEB(
              start,
              ExpressiveMenuBehavior.itemVerticalPadding,
              ExpressiveMenuBehavior.itemHorizontalPadding,
              ExpressiveMenuBehavior.itemVerticalPadding,
            ),
            child: Row(
              children: <Widget>[
                if (hasLeading) ...<Widget>[
                  IconTheme.merge(
                    data: IconThemeData(
                      color:
                          scoped.iconColor?.resolve(states) ??
                          scoped.foregroundColor?.resolve(states) ??
                          colors.leading,
                      size:
                          scoped.iconSize?.resolve(states) ??
                          ExpressiveSegmentedMenuTokens.itemLeadingIconSize,
                    ),
                    child: _Leading(
                      icon: icon,
                      selectedIcon: selectedIcon,
                      selected: selected,
                    ),
                  ),
                  SizedBox(width: gap),
                ],
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color:
                          scoped.foregroundColor?.resolve(states) ??
                          colors.text,
                    ),
                    child: text,
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: ExpressiveMenuBehavior.itemIconSpacing),
                  IconTheme.merge(
                    data: IconThemeData(
                      size:
                          scoped.iconSize?.resolve(states) ??
                          ExpressiveSegmentedMenuTokens.itemTrailingIconSize,
                      color:
                          scoped.foregroundColor?.resolve(states) ??
                          colors.trailing,
                    ),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color:
                            scoped.foregroundColor?.resolve(states) ??
                            colors.trailing,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: ExpressiveSegmentedMenuTokens
                              .itemTrailingIconSize,
                        ),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: trailing,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A row that can be highlighted.
class _LitItem extends StatefulWidget {
  const _LitItem({required this.enabled, required this.builder});

  final bool enabled;

  /// Builds the row. `yielded` is whether another row is highlighted.
  final Widget Function(
    FocusNode focus,
    WidgetStatesController states,
    _Light light,
    bool yielded,
  )
  builder;

  @override
  State<_LitItem> createState() => _LitItemState();
}

class _LitItemState extends State<_LitItem> {
  final FocusNode _focus = FocusNode(debugLabel: 'ExpressiveMenu item');
  final WidgetStatesController _states = WidgetStatesController();
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
    _states.addListener(_statesChanged);
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  // Only the hover matters here; the pressable sets the rest as it builds.
  void _statesChanged() {
    final hovered = _states.value.contains(WidgetState.hovered);
    if (hovered == _hovered) return;
    _hovered = hovered;
    if (mounted) setState(() {});
  }

  /// The menu that knows whether this row is highlighted.
  _MenuLead? _told;
  bool _toldOn = false;

  /// Tells the menu whether this row is highlighted.
  void _tell(_MenuLead? lead, {required bool on}) {
    if (identical(lead, _told) && on == _toldOn) return;
    final before = _told;
    _told = lead;
    _toldOn = on;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!identical(before, lead)) before?.lightChanged(this, on: false);
      if (mounted && identical(_told, lead)) lead?.lightChanged(this, on: on);
    });
  }

  @override
  void dispose() {
    final told = _told;
    if (told != null && _toldOn) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => told.lightChanged(this, on: false),
      );
    }
    _focus
      ..removeListener(_focusChanged)
      ..dispose();
    _states
      ..removeListener(_statesChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lead = _LeadScope.of(context);
    final focused = _focus.hasPrimaryFocus;
    final light = !widget.enabled
        ? _Light.off
        : lead?.lightOf(focused: focused, hovered: _hovered) ??
              _lightAlone(focused: focused, hovered: _hovered);
    _tell(lead, on: light != _Light.off);
    return MouseRegion(
      // Not a finger's hover: the web sends one as a finger lifts, and no
      // exit follows it.
      onHover: widget.enabled && lead != null
          ? (event) {
              if (event.kind != PointerDeviceKind.touch) {
                lead.pointerOver(_focus);
              }
            }
          : null,
      child: lead == null
          ? widget.builder(_focus, _states, light, false)
          : ValueListenableBuilder<Object?>(
              valueListenable: lead.lit,
              builder: (context, lit, _) => widget.builder(
                _focus,
                _states,
                light,
                light == _Light.off && lit != null && !identical(lit, this),
              ),
            ),
    );
  }
}

/// The icon of a row, or its check mark.
class _Leading extends StatelessWidget {
  const _Leading({
    required this.icon,
    required this.selectedIcon,
    required this.selected,
  });

  final Widget? icon;
  final Widget? selectedIcon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final selectedIcon = this.selectedIcon;
    // `WrappedLeadingIcon`: the leading widget's minimum width is inside the
    // animated visibility, so an unchecked check collapses to nothing.
    Widget wrapped(Widget glyph) => ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: ExpressiveSegmentedMenuTokens.itemLeadingIconSize,
      ),
      child: glyph,
    );
    if (icon != null) {
      return wrapped(
        selected && selectedIcon != null
            ? expressivePlainIconChild(selectedIcon)
            : expressiveIconChild(icon, selected: selected),
      );
    }
    final target = selected ? 1.0 : 0.0;
    return ExpressiveSpringValue(
      value: target,
      motion: ExpressiveMenuBehavior.checkIconSizeMotion,
      builder: (context, width, child) => ExpressiveSpringValue(
        value: target,
        motion: ExpressiveMenuBehavior.checkIconFadeMotion,
        builder: (context, alpha, _) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: clampDouble(width, 0, 1),
            child: Opacity(opacity: clampDouble(alpha, 0, 1), child: child),
          ),
        ),
      ),
      child: wrapped(
        expressivePlainIconChild(selectedIcon ?? const Icon(null)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The popup.

/// Where a menu or a popover opens. When it doesn't fit there, it opens on
/// another side.
enum ExpressiveMenuPosition {
  /// Below, starting at the same edge.
  below,

  /// Above, starting at the same edge.
  above,

  /// Before it, starting at the same height.
  start,

  /// After it, starting at the same height.
  end,
}

/// What opens a menu or a popover from its `child`.
enum ExpressiveMenuTrigger {
  /// A press.
  tap,

  /// A long press or a right click.
  longPress,
}

/// Opens and closes an [ExpressiveMenu] or an [ExpressivePopover]. Dispose it
/// yourself.
class ExpressiveMenuController extends ChangeNotifier {
  _MenuAnchorState? _anchor;

  /// Whether the menu is open.
  bool get isOpen => _anchor?._isOpen ?? false;

  /// Opens it.
  void open() => _anchor?._open();

  /// Closes the menu.
  void close() => _anchor?._close();

  /// Opens it, or closes it when it is open.
  void toggle() => isOpen ? close() : open();

  /// Moves the focus to the first row of the open menu.
  void focusFirstItem() => _anchor?._focusFirstItem();

  /// Moves the focus to the chosen row of the open menu, or else to the first.
  void focusChosenItem() => _anchor?._focusChosenItem();

  void _changed() => notifyListeners();
}

/// Lets what is in the menu close it.
class _MenuCloser extends InheritedWidget {
  const _MenuCloser({required this.close, required super.child});

  final void Function({bool chosen}) close;

  @override
  bool updateShouldNotify(_MenuCloser oldWidget) => close != oldWidget.close;
}

/// Closes the menu around [context], if there is one.
void _closeEnclosingMenu(BuildContext context, {bool chosen = false}) {
  final closer = context.getInheritedWidgetOfExactType<_MenuCloser>();
  if (closer != null) {
    closer.close(chosen: chosen);
    return;
  }
  final route = ModalRoute.of(context);
  if (route is _MenuRoute && route.isActive) route.close(chosen: chosen);
}

/// The route of an open menu.
class _MenuRoute extends ExpressivePopupRoute<bool> with RawMenuRoute<bool> {
  _MenuRoute({
    required super.builder,
    required super.spring,
    required super.capturedThemes,
    required super.barrierLabel,
    required this.tabCloses,
  }) : super(
         transitionBuilder: (context, animation, child) =>
             FadeTransition(opacity: animation, child: child),
       );

  /// False where it holds something else than rows: there Tab moves on.
  @override
  final bool tabCloses;

  /// Called when it starts to close.
  VoidCallback? _onClosing;

  @override
  bool didPop(bool? result) {
    // False when an overlay held open in the popup took the pop.
    if (!super.didPop(result)) return false;
    _onClosing?.call();
    return true;
  }

  /// Closes the menu. [chosen] is whether something was chosen in it.
  void close({bool chosen = false}) {
    final navigator = this.navigator;
    if (navigator == null || !isActive) return;
    if (isCurrent) {
      navigator.pop(chosen);
    } else {
      navigator.removeRoute(this, chosen);
    }
  }
}

/// Opens [content] beside [anchor]. Returns whether something was chosen in it.
Future<bool?> _showMenuRoute(
  BuildContext context, {
  required Rect? anchor,
  required ExpressiveMenuPosition position,
  required WidgetBuilder content,
  required String? label,
  ValueChanged<_MenuRoute>? onRoute,
  bool matchAnchorWidth = false,
  double? maxHeight,
  FocusScopeNode? focusScope,
  bool listKeys = false,
  bool focusItem = false,
  VoidCallback? onShown,
  bool clearOfAnchor = false,
  bool isWhole = false,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final ground = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final Rect local;
  if (anchor != null) {
    local = Rect.fromPoints(
      ground.globalToLocal(anchor.topLeft),
      ground.globalToLocal(anchor.bottomRight),
    );
  } else {
    final box = context.findRenderObject()! as RenderBox;
    local = MatrixUtils.transformRect(
      box.getTransformTo(ground),
      Offset.zero & box.size,
    );
  }
  final motion = ExpressiveMotion.of(context);
  final direction = Directionality.of(context);
  final route = _MenuRoute(
    spring: motion.spring(ExpressiveMenuBehavior.openAlphaMotion),
    capturedThemes: InheritedTheme.capture(
      from: context,
      to: navigator.context,
    ),
    barrierLabel: RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
    tabCloses: listKeys,
    builder: (context) => _MenuPopup(
      anchor: local,
      position: position,
      label: label,
      spring: motion.spring(ExpressiveMenuBehavior.openScaleMotion),
      textDirection: direction,
      matchAnchorWidth: matchAnchorWidth,
      maxHeight: maxHeight,
      focusScope: focusScope,
      listKeys: listKeys,
      focusItem: focusItem,
      onShown: onShown,
      clearOfAnchor: clearOfAnchor,
      isWhole: isWhole,
      child: Builder(builder: content),
    ),
  );
  onRoute?.call(route);
  // From a control in a popover (a select in a filter popover), the popover
  // stays open under it.
  return RawPopover.stayOpenWhile(context, navigator.push<bool>(route));
}

/// The focus nodes of the rows, from top to bottom.
List<FocusNode> _menuItems(FocusNode root) {
  final seen = Set<_MenuItemTile>.identity();
  final items = <FocusNode>[];
  for (final node in root.descendants) {
    if (node.context == null || !node.canRequestFocus || node.skipTraversal) {
      continue;
    }
    final tile = _tileOf(node);
    if (tile == null || !seen.add(tile)) continue;
    items.add(node);
  }
  items.sort((a, b) => a.rect.top.compareTo(b.rect.top));
  return items;
}

_MenuItemTile? _tileOf(FocusNode node) =>
    node.context?.findAncestorWidgetOfExactType<_MenuItemTile>();

/// Whether the row of [node] is the chosen one.
bool _isChosen(FocusNode node) {
  final tile = _tileOf(node);
  return tile != null &&
      tile.role == ExpressivePressRole.radio &&
      tile.selected;
}

/// The chosen row, or else the first.
FocusNode? _chosenOrFirst(List<FocusNode> items) => items.isEmpty
    ? null
    : items.firstWhere(_isChosen, orElse: () => items.first);

/// Scrolls the menu so that the row of [node] can be seen.
void _keepInView(FocusNode node) {
  final context = node.context;
  if (context == null || !context.mounted) return;
  for (final policy in const [
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  ]) {
    Scrollable.ensureVisible(context, alignmentPolicy: policy);
  }
}

/// Moves the focus to the row of [node], and scrolls to it.
void _focusInView(FocusNode? node) {
  if (node == null) return;
  final context = node.context;
  if (context != null) _LeadScope.read(context)?.value = _Lead.keys;
  node.requestFocus();
  _keepInView(node);
}

/// Whether a key opened the menu.
bool _openKeyHeld() => HardwareKeyboard.instance.logicalKeysPressed.any(
  (key) =>
      key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter ||
      key == LogicalKeyboardKey.space ||
      key == LogicalKeyboardKey.select ||
      key == LogicalKeyboardKey.arrowDown ||
      key == LogicalKeyboardKey.arrowUp,
);

/// The open menu in its place, with its keys.
class _MenuPopup extends StatefulWidget {
  const _MenuPopup({
    required this.anchor,
    required this.position,
    required this.label,
    required this.spring,
    required this.textDirection,
    required this.child,
    this.matchAnchorWidth = false,
    this.maxHeight,
    this.focusScope,
    this.closing,
    this.listKeys = false,
    this.focusItem = false,
    this.onShown,
    this.onEscape,
    this.clearOfAnchor = false,
    this.isWhole = false,
  });

  final Rect anchor;
  final ExpressiveMenuPosition position;
  final String? label;

  /// Whether it can cover what opened it when there is no room beside that.
  final bool isWhole;

  /// Whether it never covers what opened it.
  final bool clearOfAnchor;

  /// Whether it is as wide as what opened it.
  final bool matchAnchorWidth;

  /// The largest height; null for the height of the window.
  final double? maxHeight;

  /// The focus of the rows.
  final FocusScopeNode? focusScope;

  /// Whether it is closing.
  final ValueListenable<bool>? closing;

  /// Whether the keyboard moves through its rows.
  final bool listKeys;

  /// Whether a row takes the focus at once.
  final bool focusItem;

  /// Called after its first frame.
  final VoidCallback? onShown;

  /// Called on Escape.
  final VoidCallback? onEscape;

  /// The spring with which it opens.
  final SpringDescription spring;

  /// The reading direction.
  final TextDirection textDirection;

  final Widget child;

  @override
  State<_MenuPopup> createState() => _MenuPopupState();
}

class _MenuPopupState extends State<_MenuPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: ExpressiveMenuBehavior.closedScale,
  );
  _MenuRoute? _route;

  /// The focus node that hears the keys.
  final FocusNode _keys = FocusNode(
    debugLabel: 'ExpressiveMenu keys',
    skipTraversal: true,
  );

  /// The letters that were typed, to find a row.
  final RawTypedLetters _letters = RawTypedLetters(inMenu: true);

  @override
  void initState() {
    super.initState();
    _scale.springTo(1, widget.spring);
    widget.closing?.addListener(_closingChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _revealChosen();
      if (widget.focusItem) _focusInView(_chosenOrFirst(_menuItems(_keys)));
      widget.onShown?.call();
    });
  }

  /// Scrolls to the chosen row.
  void _revealChosen() {
    final chosen = _menuItems(widget.focusScope ?? _keys).where(_isChosen);
    final context = chosen.isEmpty ? null : chosen.first.context;
    if (context == null) return;
    Scrollable.ensureVisible(context, alignment: 0.5);
  }

  /// Moves through the rows with the keyboard.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null) return KeyEventResult.ignored;
    final items = _menuItems(_keys);
    if (items.isEmpty) return KeyEventResult.ignored;
    final at = items.indexWhere(
      (item) => item == primary || primary.ancestors.contains(item),
    );
    // Focus on something else the popup holds: its own keys.
    if (at < 0 && primary != _keys) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      final escape = widget.onEscape;
      if (escape == null) return KeyEventResult.ignored;
      escape();
      return KeyEventResult.handled;
    }
    final n = items.length;
    // Where the keys count from: the item with focus, else the chosen one.
    final from = at >= 0 ? at : items.indexWhere(_isChosen);
    final int? to;
    if (key == LogicalKeyboardKey.arrowDown) {
      to = from < 0 ? 0 : (from + 1) % n;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      to = from < 0 ? n - 1 : (from - 1 + n) % n;
    } else if (key == LogicalKeyboardKey.home) {
      to = 0;
    } else if (key == LogicalKeyboardKey.end) {
      to = n - 1;
    } else if (RawTypedLetters.letterOf(event) case final letter?) {
      to = _letters.next(letter, [
        for (final item in items) expressiveChildText(_tileOf(item)?.label),
      ], from);
      if (to == null) return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }
    _focusInView(items[to]);
    return KeyEventResult.handled;
  }

  void _closingChanged() => _scale.springTo(
    widget.closing!.value ? ExpressiveMenuBehavior.closedScale : 1,
    widget.spring,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is _MenuRoute && route != _route) {
      _route = route
        .._onClosing = () =>
            _scale.springTo(ExpressiveMenuBehavior.closedScale, widget.spring);
    }
  }

  @override
  void dispose() {
    _letters.dispose();
    _route?._onClosing = null;
    widget.closing?.removeListener(_closingChanged);
    _scale.dispose();
    _keys.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget child = Directionality(
      textDirection: widget.textDirection,
      // A menu's surface scrolls its own list inside its padding, its
      // container standing still; other content scrolls whole.
      child: widget.listKeys
          ? widget.child
          : SingleChildScrollView(child: widget.child),
    );
    if (widget.listKeys) {
      // One lit row: under a route's popup the pointer takes the focus to
      // the row it moves over; a non-modal popup's field keeps it.
      child = _LeadHost(
        initial: _Lead.keys,
        followsPointer: widget.closing == null,
        child: child,
      );
    }
    final scope = widget.focusScope;
    if (scope != null) child = FocusScope(node: scope, child: child);
    if (widget.listKeys) {
      child = Focus(
        focusNode: _keys,
        // A route's popup takes the keyboard as it opens; a non-modal one
        // leaves it on its field.
        autofocus: widget.closing == null,
        onKeyEvent: _onKey,
        child: child,
      );
    }
    return _popupFrame(context, child);
  }

  Widget _popupFrame(BuildContext context, Widget child) {
    final label =
        widget.label ?? RawWidgetsLocalizations.of(context).popupMenuLabel;
    final popup = _popup(context, child);
    // A menu gives its first row the focus.
    if (widget.closing == null && !widget.listKeys) {
      return RawPageSemantics(label: label, child: popup);
    }
    return Semantics(
      scopesRoute: widget.closing == null,
      namesRoute: widget.closing == null,
      explicitChildNodes: true,
      label: label,
      child: popup,
    );
  }

  Widget _popup(BuildContext context, Widget child) => Shortcuts(
    shortcuts: const <ShortcutActivator, Intent>{
      SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
        TraversalDirection.down,
      ),
      SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
        TraversalDirection.up,
      ),
    },
    child: FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: _MenuPlacement(
        anchor: widget.anchor,
        position: widget.position,
        scale: _scale,
        textDirection: widget.textDirection,
        matchAnchorWidth: widget.matchAnchorWidth,
        maxHeight: widget.maxHeight,
        clearOfAnchor: widget.clearOfAnchor,
        isWhole: widget.isWhole,
        keyboard: MediaQuery.viewInsetsOf(context).bottom,
        child: child,
      ),
    ),
  );
}

/// Places the menu beside what opened it.
class _MenuPlacement extends SingleChildRenderObjectWidget {
  const _MenuPlacement({
    required this.anchor,
    required this.position,
    required this.scale,
    required this.textDirection,
    required this.matchAnchorWidth,
    required this.maxHeight,
    required this.clearOfAnchor,
    required this.isWhole,
    required this.keyboard,
    super.child,
  });

  final Rect anchor;
  final ExpressiveMenuPosition position;
  final Animation<double> scale;
  final TextDirection textDirection;
  final bool matchAnchorWidth;
  final double? maxHeight;
  final bool clearOfAnchor;
  final bool isWhole;

  /// The height of the on-screen keyboard.
  final double keyboard;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMenuPlacement(anchor, position, scale, textDirection)
        .._matchAnchorWidth = matchAnchorWidth
        .._maxHeight = maxHeight
        .._clearOfAnchor = clearOfAnchor
        .._isWhole = isWhole
        .._keyboard = keyboard;

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMenuPlacement renderObject,
  ) {
    renderObject
      ..anchor = anchor
      ..position = position
      ..scale = scale
      ..textDirection = textDirection
      ..matchAnchorWidth = matchAnchorWidth
      ..maxHeight = maxHeight
      ..clearOfAnchor = clearOfAnchor
      ..isWhole = isWhole
      ..keyboard = keyboard;
  }
}

class _RenderMenuPlacement extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  _RenderMenuPlacement(
    this._anchor,
    this._position,
    this._scale,
    this._textDirection,
  );

  Rect _anchor;
  set anchor(Rect value) {
    if (value == _anchor) return;
    _anchor = value;
    markNeedsLayout();
  }

  ExpressiveMenuPosition _position;
  set position(ExpressiveMenuPosition value) {
    if (value == _position) return;
    _position = value;
    markNeedsLayout();
  }

  Animation<double> _scale;
  set scale(Animation<double> value) {
    if (value == _scale) return;
    if (attached) _scale.removeListener(_scaled);
    _scale = value;
    if (attached) _scale.addListener(_scaled);
    markNeedsPaint();
  }

  // The scale moves what a screen reader reads as each item's box as well
  // as its pixels: without a semantics update the items keep the boxes of
  // the first frame the semantics read, small and off their rows.
  void _scaled() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _matchAnchorWidth = false;
  set matchAnchorWidth(bool value) {
    if (value == _matchAnchorWidth) return;
    _matchAnchorWidth = value;
    markNeedsLayout();
  }

  double? _maxHeight;
  set maxHeight(double? value) {
    if (value == _maxHeight) return;
    _maxHeight = value;
    markNeedsLayout();
  }

  bool _clearOfAnchor = false;
  set clearOfAnchor(bool value) {
    if (value == _clearOfAnchor) return;
    _clearOfAnchor = value;
    markNeedsLayout();
  }

  bool _isWhole = false;
  set isWhole(bool value) {
    if (value == _isWhole) return;
    _isWhole = value;
    markNeedsLayout();
  }

  double _keyboard = 0;
  set keyboard(double value) {
    if (value == _keyboard) return;
    _keyboard = value;
    markNeedsLayout();
  }

  Offset _offset = Offset.zero;
  Offset _origin = Offset.zero;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scale.addListener(_scaled);
  }

  @override
  void detach() {
    _scale.removeListener(_scaled);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) return;
    const h = ExpressiveMenuBehavior.horizontalMargin;
    const v = ExpressiveMenuBehavior.verticalMargin;
    // The window over the on-screen keyboard, and the anchor's part in it: a
    // popup whose anchor went behind the keyboard stands on the keyboard.
    final height = math.max(size.height - _keyboard, 0.0);
    final a = _keyboard > 0
        ? Rect.fromLTRB(
            _anchor.left,
            math.min(_anchor.top, math.max(height - v, 0.0)),
            _anchor.right,
            math.min(_anchor.bottom, height),
          )
        : _anchor;
    final maxWidth = math.max(size.width - h - h, 0.0);
    final maxHeight = math.min(
      math.max(height - v - v, 0.0),
      _maxHeight ?? double.infinity,
    );
    double? width;
    if (_matchAnchorWidth) {
      // A list from a field: the field's width, wider only as far as its
      // widest item needs (an item stops at ExpressiveMenuBehavior.itemMaxWidth),
      // never past the window's margins; set before the first frame.
      final least = math.min(a.width, maxWidth);
      width = clampDouble(_widest(child, maxHeight) ?? least, least, maxWidth);
    }
    child.layout(
      BoxConstraints(
        minWidth: width ?? 0,
        maxWidth: width ?? maxWidth,
        maxHeight: maxHeight,
      ),
      parentUsesSize: true,
    );
    var menu = child.size;
    // A popover keeps clear of its anchor: on a side where it fits whole,
    // else on the roomier side, held to that side's room, never over what
    // opened it. A picker with buttons stays whole, over it; what is typed
    // stays in view over an on-screen keyboard.
    final clear =
        _clearOfAnchor &&
        (_position == ExpressiveMenuPosition.below ||
            _position == ExpressiveMenuPosition.above);
    final roomBelow = height - v - a.bottom;
    final roomAbove = a.top - v;
    if (clear &&
        !(_isWhole && _keyboard == 0) &&
        menu.height > roomBelow &&
        menu.height > roomAbove) {
      child.layout(
        BoxConstraints(
          minWidth: width ?? 0,
          maxWidth: width ?? maxWidth,
          maxHeight: math.min(
            maxHeight,
            math.max(math.max(roomBelow, roomAbove), 0.0),
          ),
        ),
        parentUsesSize: true,
      );
      menu = child.size;
    }
    final ltr = _textDirection == TextDirection.ltr;
    // The window-edge candidate on the anchor's side of the window.
    final windowX = a.center.dx < size.width / 2
        ? 0.0
        : size.width - menu.width;
    final windowY = a.center.dy < height / 2 ? 0.0 : height - menu.height;
    final startToAnchorStart = ltr ? a.left : a.right - menu.width;
    final endToAnchorEnd = ltr ? a.right - menu.width : a.left;
    final startToAnchorEnd = ltr ? a.right : a.left - menu.width;
    final endToAnchorStart = ltr ? a.left - menu.width : a.right;
    final (xs, ys) = switch (_position) {
      ExpressiveMenuPosition.below => (
        <double>[startToAnchorStart, endToAnchorEnd, windowX],
        <double>[
          a.bottom,
          a.top - menu.height,
          a.top - menu.height / 2,
          windowY,
        ],
      ),
      ExpressiveMenuPosition.above => (
        <double>[startToAnchorStart, endToAnchorEnd, windowX],
        <double>[
          a.top - menu.height,
          a.bottom,
          a.top - menu.height / 2,
          windowY,
        ],
      ),
      ExpressiveMenuPosition.end => (
        <double>[startToAnchorEnd, endToAnchorStart, windowX],
        <double>[a.top, a.bottom - menu.height, windowY],
      ),
      ExpressiveMenuPosition.start => (
        <double>[endToAnchorStart, startToAnchorEnd, windowX],
        <double>[a.top, a.bottom - menu.height, windowY],
      ),
    };
    final x = _pick(xs, menu.width, size.width, h);
    final y = _pick(
      clear ? _clearSides(a, menu.height, roomBelow, roomAbove) : ys,
      menu.height,
      height,
      v,
    );
    _offset = Offset(x, y);
    final placed = _offset & menu;
    _origin = expressiveMenuOrigin(a, placed);
  }

  /// The places above and below [a], the wanted one first.
  List<double> _clearSides(
    Rect a,
    double height,
    double roomBelow,
    double roomAbove,
  ) {
    const slack = 0.01;
    final fitsBelow = height <= roomBelow + slack;
    final fitsAbove = height <= roomAbove + slack;
    final belowFirst = _position == ExpressiveMenuPosition.below;
    if (!fitsBelow && !fitsAbove) {
      return [if (roomBelow >= roomAbove) a.bottom else a.top - height];
    }
    return [
      if (belowFirst && fitsBelow) a.bottom,
      if (fitsAbove) a.top - height,
      if (!belowFirst && fitsBelow) a.bottom,
    ];
  }

  /// The width that [child] needs, or null when it can't say.
  static double? _widest(RenderBox child, double height) {
    var says = true;
    void visit(RenderObject node) {
      if (!says) return;
      if (node is RenderViewportBase) {
        says = false;
        return;
      }
      node.visitChildren(visit);
    }

    visit(child);
    if (!says) return null;
    try {
      final widest = child.getMaxIntrinsicWidth(height);
      return widest.isFinite ? widest : null;
    } on Object {
      return null;
    }
  }

  /// The first place that fits in the window, or the last one moved into it.
  static double _pick(
    List<double> candidates,
    double extent,
    double space,
    double margin,
  ) {
    for (final candidate in candidates) {
      if (candidate >= margin && candidate + extent <= space - margin) {
        return candidate;
      }
    }
    if (extent >= space - 2 * margin) return (space - extent) / 2;
    return clampDouble(candidates.last, margin, space - margin - extent);
  }

  Matrix4 get _transform {
    final s = _scale.value;
    return Matrix4.translationValues(
        _offset.dx + _origin.dx,
        _offset.dy + _origin.dy,
        0,
      )
      ..scaleByDouble(s, s, 1, 1)
      ..translateByDouble(-_origin.dx, -_origin.dy, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}

// ---------------------------------------------------------------------------
// The anchors.

/// A menu that opens from [child], or from what [builder] builds.
///
/// Give it [groups], or [entries] for a single group. Inside it, the arrow
/// keys, Home, End and letters move through the rows.
class ExpressiveMenu extends StatefulWidget {
  /// A menu of [groups] or of [entries].
  const ExpressiveMenu({
    this.groups,
    this.style,
    this.entries,
    this.child,
    this.builder,
    this.trigger = ExpressiveMenuTrigger.tap,
    this.vibrant = false,
    this.position = ExpressiveMenuPosition.below,
    this.label,
    this.controller,
    this.matchAnchorWidth = false,
    this.maxHeight,
    this.textStart,
    this.modal = true,
    super.key,
  }) : assert(
         (groups == null) != (entries == null),
         'groups or entries, one of them',
       ),
       assert(
         (child == null) != (builder == null),
         'child or builder, one of them',
       );

  /// Its style, over [ExpressiveThemeData.menuTheme].
  final ExpressiveComponentThemeData? style;

  /// The groups of the menu.
  final List<ExpressiveMenuGroup>? groups;

  /// The rows, when there is only one group.
  final List<ExpressiveMenuEntry>? entries;

  /// What the menu opens from.
  final Widget? child;

  /// Builds the button, which opens the menu with `menu.toggle`.
  final Widget Function(BuildContext context, ExpressiveMenuController menu)?
  builder;

  /// What opens the menu from [child].
  final ExpressiveMenuTrigger trigger;

  /// Whether it has stronger colours, for the one menu that should stand out.
  final bool vibrant;

  /// Where the menu opens.
  final ExpressiveMenuPosition position;

  /// The name for a screen reader.
  final String? label;

  /// Opens and closes the menu; null creates one.
  final ExpressiveMenuController? controller;

  /// Whether the menu is as wide as what opened it, or wider when a row needs
  /// more.
  final bool matchAnchorWidth;

  /// The largest height; null for the height of the window.
  final double? maxHeight;

  /// Where the text of the rows starts, from the edge of the menu, so that it
  /// lines up with the text of a field; null keeps the usual place.
  final double? textStart;

  /// Whether the menu takes the focus and a press outside only closes it. When
  /// false, the focus stays where it is, as in a field that shows a list while
  /// typing.
  final bool modal;

  /// The groups, also when [entries] are given.
  List<ExpressiveMenuGroup> get resolvedGroups =>
      groups ?? <ExpressiveMenuGroup>[ExpressiveMenuGroup(entries!)];

  @override
  State<ExpressiveMenu> createState() => _ExpressiveMenuState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<ExpressiveMenuGroup>(
          'groups',
          groups,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<ExpressiveMenuEntry>(
          'entries',
          entries,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveMenuTrigger>(
          'trigger',
          trigger,
          defaultValue: ExpressiveMenuTrigger.tap,
        ),
      )
      ..add(FlagProperty('vibrant', value: vibrant, ifTrue: 'vibrant'))
      ..add(
        EnumProperty<ExpressiveMenuPosition>(
          'position',
          position,
          defaultValue: ExpressiveMenuPosition.below,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveMenuController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'matchAnchorWidth',
          value: matchAnchorWidth,
          ifTrue: 'matchAnchorWidth',
        ),
      )
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: null))
      ..add(DoubleProperty('textStart', textStart, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('modal', modal, defaultValue: true));
  }
}

/// What a menu and a popover have in common.
abstract class _MenuAnchorState<W extends StatefulWidget> extends State<W>
    with SingleTickerProviderStateMixin {
  _MenuRoute? _route;
  ExpressiveMenuController? _ownController;

  /// The focus of the rows.
  final FocusScopeNode _itemsScope = FocusScopeNode(
    debugLabel: 'ExpressiveMenu items',
  );

  // Hears the keys while the menu is closed. On a page with a select alone
  // nothing else does, and after a press the key that opens the menu wouldn't
  // show the focus in it.
  final RawFocusShown _keysHeard = RawFocusShown((_) {});

  // The non-modal popup: shown through the root overlay, faded by
  // [_alpha], scaled back when [_closing] is set.
  final OverlayPortalController _portal = OverlayPortalController();
  late final AnimationController _alpha = AnimationController.unbounded(
    vsync: this,
  );
  final ValueNotifier<bool> _closing = ValueNotifier<bool>(false);
  bool _portalOpen = false;
  // A non-modal popup closes on a back, and under a route pushed over its
  // anchor's (or the focus leaving that route).
  late final ExpressiveBackHandle _back = ExpressiveBackHandle(
    onBack: _close,
    onEscape: _escape,
    closeWhenCovered: true,
  );

  ExpressiveMenuController? get widgetController;
  ExpressiveMenuTrigger get trigger;
  ExpressiveMenuPosition get position;
  String? get label;
  bool get canOpen;

  /// Whether it never covers what opened it.
  bool get clearOfAnchor => false;
  Widget? get anchorChild;
  Widget Function(BuildContext, ExpressiveMenuController)? get anchorBuilder;
  WidgetBuilder get popupContent;
  bool get vibrant => false;
  bool get matchAnchorWidth => false;
  double? get maxHeight => null;
  bool get modal => true;

  ExpressiveMenuController get _controller =>
      widgetController ?? (_ownController ??= ExpressiveMenuController());

  @override
  void initState() {
    super.initState();
    _controller._anchor = this;
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller._anchor = this;
  }

  @override
  void dispose() {
    _route?.close();
    _portalOpen = false;
    _back.dispose();
    if (_controller._anchor == this) _controller._anchor = null;
    _ownController?.dispose();
    _keysHeard.dispose();
    _itemsScope.dispose();
    _alpha.dispose();
    _closing.dispose();
    super.dispose();
  }

  bool get _isOpen => _route != null || _portalOpen;

  void _focusFirstItem() {
    if (!_isOpen) return;
    final context = _itemsScope.context;
    if (context == null) return;
    FocusTraversalGroup.of(context).findFirstFocus(_itemsScope)?.requestFocus();
  }

  /// Whether a row takes the focus when the menu appears.
  bool _wantsItem = false;

  /// What gets the focus when it closes: what opened it, or where the focus was
  /// when a press on an area opened it.
  FocusNode? _opener;

  /// Whether the keyboard moves through its rows.
  bool get listKeys => false;

  void _focusChosenItem() {
    final items = _isOpen ? _menuItems(_itemsScope) : const <FocusNode>[];
    if (items.isEmpty) {
      // Not open yet, or not laid out: on its first frame.
      _wantsItem = true;
      return;
    }
    _wantsItem = false;
    _focusInView(_chosenOrFirst(items));
  }

  void _shown() {
    if (_wantsItem) _focusChosenItem();
  }

  /// Closes it on Escape, and gives the focus back.
  void _escape() {
    _close();
    _focusOpener();
  }

  void _focusOpener() {
    final opener = _opener;
    if (opener != null && opener.context != null && opener.canRequestFocus) {
      opener.requestFocus();
    }
  }

  Future<void> _open() async {
    if (_isOpen || !canOpen || !mounted) return;
    if (listKeys && _openKeyHeld()) _wantsItem = true;
    final focused = FocusManager.instance.primaryFocus;
    _opener = trigger == ExpressiveMenuTrigger.tap
        ? _openerUnder(context) ?? focused
        : focused;
    if (!modal) {
      _portalOpen = true;
      _closing.value = false;
      _portal.show();
      unawaited(
        _alpha.springTo(
          1,
          ExpressiveMotion.of(context)
              .spring(ExpressiveMenuBehavior.openAlphaMotion),
        ),
      );
      _controller._changed();
      setState(() {});
      return;
    }
    final done = _showMenuRoute(
      context,
      anchor: null,
      position: position,
      label: label,
      content: popupContent,
      matchAnchorWidth: matchAnchorWidth,
      maxHeight: maxHeight,
      focusScope: _itemsScope,
      listKeys: listKeys,
      onShown: _shown,
      onRoute: (route) => _route = route,
      clearOfAnchor: clearOfAnchor,
    );
    _controller._changed();
    if (mounted) setState(() {});
    final chosen = await done;
    final escaped = HardwareKeyboard.instance.isLogicalKeyPressed(
      LogicalKeyboardKey.escape,
    );
    _route = null;
    if (!mounted) return;
    _controller._changed();
    setState(() {});
    if (chosen == true ||
        !escaped ||
        !(ModalRoute.isCurrentOf(context) ?? true)) {
      return;
    }
    // What closed it may have moved the focus on, such as to a field.
    FocusManager.instance.applyFocusChangesIfNeeded();
    final now = FocusManager.instance.primaryFocus;
    if (now == null ||
        now is FocusScopeNode ||
        identical(now, focused) ||
        now.ancestors.contains(_itemsScope)) {
      _focusOpener();
    }
  }

  void _close({bool chosen = false}) {
    _wantsItem = false;
    _route?.close(chosen: chosen);
    if (!_portalOpen) return;
    _portalOpen = false;
    _back.release();
    _closing.value = true;
    final spring = ExpressiveMotion.of(context)
        .spring(ExpressiveMenuBehavior.openAlphaMotion);
    _alpha.springTo(0, spring).whenCompleteOrCancel(() {
      if (!_portalOpen && mounted) _portal.hide();
    });
    _controller._changed();
    setState(() {});
  }

  /// The open menu, when it isn't modal.
  Widget _portalPopup(BuildContext overlayContext) {
    final overlay =
        Overlay.of(context, rootOverlay: true).context.findRenderObject()!
            as RenderBox;
    final box = context.findRenderObject()! as RenderBox;
    final anchor = MatrixUtils.transformRect(
      box.getTransformTo(overlay),
      Offset.zero & box.size,
    );
    return _MenuCloser(
      close: _close,
      child: AnimatedBuilder(
        animation: _alpha,
        builder: (context, child) => Opacity(
          opacity: clampDouble(_alpha.value, 0, 1),
          child: IgnorePointer(ignoring: !_portalOpen, child: child),
        ),
        child: _MenuPopup(
          anchor: anchor,
          position: position,
          label: label,
          spring: ExpressiveMotion.of(context)
              .spring(ExpressiveMenuBehavior.openScaleMotion),
          textDirection: Directionality.of(context),
          matchAnchorWidth: matchAnchorWidth,
          maxHeight: maxHeight,
          focusScope: _itemsScope,
          closing: _closing,
          listKeys: listKeys,
          onShown: _shown,
          clearOfAnchor: clearOfAnchor,
          onEscape: _escape,
          // In a popover's group too: a pick in it leaves a popover the
          // menu's anchor is in open.
          child: RawPopoverTapRegion(
            child: TapRegion(
              groupId: this,
              onTapOutside: (_) => _close(),
              child: Builder(builder: popupContent),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final anchor = _buildAnchor(context);
    _back.sync(context, open: !modal && _portalOpen);
    if (modal) return anchor;
    return OverlayPortal(
      overlayLocation: OverlayChildLocation.rootOverlay,
      controller: _portal,
      overlayChildBuilder: _portalPopup,
      child: TapRegion(groupId: this, child: anchor),
    );
  }

  Widget _buildAnchor(BuildContext context) {
    final builder = anchorBuilder;
    if (builder != null) {
      return RawOpener(
        isOpen: trigger == ExpressiveMenuTrigger.tap ? _isOpen : null,
        child: builder(context, _controller),
      );
    }
    final child = anchorChild!;
    final open = _isOpen;
    if (trigger == ExpressiveMenuTrigger.longPress) {
      // A context menu: a long press opens it, a tap does not, so it says no
      // collapsed state (a screen reader would offer a tap that opens
      // nothing); it says a long press shows a menu.
      final showMenu = RawWidgetsLocalizations.of(context).showMenuTooltip;
      return Semantics(
        label: label,
        onLongPress: canOpen ? _open : null,
        onLongPressHint: canOpen ? showMenu : null,
        child: GestureDetector(
          excludeFromSemantics: true,
          onLongPress: canOpen ? _open : null,
          onSecondaryTap: canOpen ? _open : null,
          child: child,
        ),
      );
    }
    return Semantics(
      button: true,
      enabled: canOpen,
      expanded: open,
      label: label,
      onTap: canOpen ? _open : null,
      child: FocusableActionDetector(
        enabled: canOpen,
        mouseCursor: canOpen ? SystemMouseCursors.click : MouseCursor.defer,
        // Enter and Space: a browser maps Enter to a button's press alone
        // (ButtonActivateIntent), as ui_core's pressable takes it.
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _open(),
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) => _open(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: canOpen ? _open : null,
          child: child,
        ),
      ),
    );
  }
}

class _ExpressiveMenuState extends _MenuAnchorState<ExpressiveMenu> {
  /// The groups that the open menu shows.
  late final ValueNotifier<List<ExpressiveMenuGroup>> _groups =
      ValueNotifier<List<ExpressiveMenuGroup>>(widget.resolvedGroups);

  @override
  void didUpdateWidget(ExpressiveMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The open popup is another route's subtree: it follows after the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _groups.value = widget.resolvedGroups;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _groups.dispose();
  }

  @override
  ExpressiveMenuController? get widgetController => widget.controller;

  @override
  bool get listKeys => true;

  @override
  ExpressiveMenuTrigger get trigger => widget.trigger;

  @override
  ExpressiveMenuPosition get position => widget.position;

  @override
  String? get label => widget.label;

  @override
  bool get canOpen =>
      widget.resolvedGroups.any((group) => group.entries.isNotEmpty);

  @override
  bool get vibrant => widget.vibrant;

  @override
  bool get matchAnchorWidth => widget.matchAnchorWidth;

  @override
  double? get maxHeight => widget.maxHeight;

  @override
  bool get modal => widget.modal;

  @override
  Widget? get anchorChild => widget.child;

  @override
  Widget Function(BuildContext, ExpressiveMenuController)? get anchorBuilder =>
      widget.builder;

  @override
  WidgetBuilder get popupContent =>
      (context) => _WordsStart(
        start: widget.textStart,
        child: _LiveGroups(
          groups: _groups,
          vibrant: widget.vibrant,
          style: widget.style,
          exposed: widget.matchAnchorWidth,
        ),
      );
}

/// Limits the width that a row asks for.
class _ItemWidth extends SingleChildRenderObjectWidget {
  const _ItemWidth({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderItemWidth();
}

class _RenderItemWidth extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => math.min(
    super.computeMinIntrinsicWidth(height),
    ExpressiveMenuBehavior.itemMaxWidth,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.min(
    super.computeMaxIntrinsicWidth(height),
    ExpressiveMenuBehavior.itemMaxWidth,
  );
}

/// Where the text of the rows starts.
class _WordsStart extends InheritedWidget {
  const _WordsStart({required this.start, required super.child});

  final double? start;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WordsStart>()?.start;

  @override
  bool updateShouldNotify(_WordsStart oldWidget) => start != oldWidget.start;
}

class _LiveGroups extends StatelessWidget {
  const _LiveGroups({
    required this.groups,
    required this.vibrant,
    this.style,
    this.exposed = false,
  });

  final ValueListenable<List<ExpressiveMenuGroup>> groups;
  final bool vibrant;
  final ExpressiveComponentThemeData? style;
  final bool exposed;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<List<ExpressiveMenuGroup>>(
        valueListenable: groups,
        builder: (context, groups, _) => ExpressiveMenuSurface._popup(
          groups: groups,
          vibrant: vibrant,
          style: style,
          exposed: exposed,
        ),
      );
}

// ---------------------------------------------------------------------------
// Popovers.

/// The surface of a popover, for a place on a page.
///
/// To open it from a button use an [ExpressivePopover].
class ExpressivePopoverSurface extends StatelessWidget {
  /// A surface around [child].
  const ExpressivePopoverSurface({
    required this.child,
    this.style,
    this.padding = const EdgeInsets.all(ExpressiveSpacing.s16),
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.popoverTheme].
  final ExpressiveComponentThemeData? style;

  /// The content.
  final Widget child;

  /// The space around [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return ExpressiveSurface(
      style: style,
      componentStyle: t.popoverTheme,
      padding: padding,
      shape: t.shapes.of(ExpressiveSegmentedMenuTokens.containerShape),
      color: t.colors.role(ExpressiveStandardMenuTokens.containerColor),
      contentColor: t.colors.role(
        ExpressiveStandardMenuTokens.itemLabelTextColor,
      ),
      shadowElevation: ExpressiveMenuTokens.containerElevation,
      child: RawScrollingBody(
        minChildHeight: expressiveFieldRoom(context),
        childMayScroll: true,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(ExpressiveSpacing.s16),
        ),
      );
  }
}

/// A panel with a few controls or some text that opens from [child], or from
/// what [builder] builds.
///
/// A press outside, Escape or the back button closes it, and so does
/// [ExpressivePopover.close].
class ExpressivePopover extends StatefulWidget {
  /// A popover with [content].
  const ExpressivePopover({
    required this.content,
    this.style,
    this.child,
    this.builder,
    this.trigger = ExpressiveMenuTrigger.tap,
    this.position = ExpressiveMenuPosition.below,
    this.padding = const EdgeInsets.all(ExpressiveSpacing.s16),
    this.label,
    this.controller,
    super.key,
  }) : assert(
         (child == null) != (builder == null),
         'child or builder, one of them',
       );

  /// Its style, over [ExpressiveThemeData.popoverTheme].
  final ExpressiveComponentThemeData? style;

  /// Builds the content.
  final WidgetBuilder content;

  /// What the popover opens from.
  final Widget? child;

  /// Builds the button, which opens the popover with `popover.toggle`.
  final Widget Function(BuildContext context, ExpressiveMenuController popover)?
  builder;

  /// What opens the popover from [child].
  final ExpressiveMenuTrigger trigger;

  /// Where the popover opens.
  final ExpressiveMenuPosition position;

  /// The space around the content.
  final EdgeInsetsGeometry padding;

  /// The name for a screen reader.
  final String? label;

  /// Opens and closes the popover; null creates one.
  final ExpressiveMenuController? controller;

  /// Closes the popover or the menu around [context], if there is one.
  static void close(BuildContext context) {
    _closeEnclosingMenu(context);
  }

  @override
  State<ExpressivePopover> createState() => _ExpressivePopoverState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<WidgetBuilder>.has('content', content))
      ..add(
        EnumProperty<ExpressiveMenuTrigger>(
          'trigger',
          trigger,
          defaultValue: ExpressiveMenuTrigger.tap,
        ),
      )
      ..add(
        EnumProperty<ExpressiveMenuPosition>(
          'position',
          position,
          defaultValue: ExpressiveMenuPosition.below,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(ExpressiveSpacing.s16),
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveMenuController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}

/// Opens a popover beside [anchor], an area of the screen, or beside [context]
/// when null. Returns when it closes.
///
/// ```dart
/// showExpressivePopover(context, builder: (context) => const Text('Saved to your library'))
/// ```
Future<void> showExpressivePopover(
  BuildContext context, {
  required WidgetBuilder builder,
  ExpressiveComponentThemeData? style,
  Rect? anchor,
  ExpressiveMenuPosition position = ExpressiveMenuPosition.below,
  EdgeInsetsGeometry padding = const EdgeInsets.all(ExpressiveSpacing.s16),
  String? label,
}) async {
  await _showMenuRoute(
    context,
    anchor: anchor,
    position: position,
    label: label,
    clearOfAnchor: true,
    content: (context) => ExpressivePopoverSurface(
      padding: padding,
      style: style,
      child: builder(context),
    ),
  );
}

/// Opens a popover with a picker, which can cover what opened it when there is
/// little room.
Future<void> showExpressivePickerPopover(
  BuildContext context, {
  required WidgetBuilder builder,
  String? label,
}) async {
  await _showMenuRoute(
    context,
    anchor: null,
    position: ExpressiveMenuPosition.below,
    label: label,
    clearOfAnchor: true,
    isWhole: true,
    content: (context) => ExpressivePopoverSurface(
      padding: EdgeInsets.zero,
      child: builder(context),
    ),
  );
}

class _ExpressivePopoverState extends _MenuAnchorState<ExpressivePopover> {
  @override
  ExpressiveMenuController? get widgetController => widget.controller;

  @override
  ExpressiveMenuTrigger get trigger => widget.trigger;

  @override
  ExpressiveMenuPosition get position => widget.position;

  @override
  String? get label => widget.label;

  @override
  bool get canOpen => true;

  @override
  bool get clearOfAnchor => true;

  @override
  Widget? get anchorChild => widget.child;

  @override
  Widget Function(BuildContext, ExpressiveMenuController)? get anchorBuilder =>
      widget.builder;

  @override
  WidgetBuilder get popupContent =>
      (context) => ExpressivePopoverSurface(
        style: widget.style,
        padding: widget.padding,
        child: Builder(builder: widget.content),
      );
}

/// Opens a menu beside [anchor], an area of the screen, or beside [context]
/// when null. Returns when it closes.
///
/// Give it [groups], or [entries] for a single group.
///
/// ```dart
/// showExpressiveMenu(context, entries: [ExpressiveMenuItem(const Text('Rename'), onPressed: rename)])
/// ```
Future<void> showExpressiveMenu(
  BuildContext context, {
  Rect? anchor,
  List<ExpressiveMenuGroup>? groups,
  List<ExpressiveMenuEntry>? entries,
  bool vibrant = false,
  ExpressiveComponentThemeData? style,
  ExpressiveMenuPosition position = ExpressiveMenuPosition.below,
  String? label,
  bool matchAnchorWidth = false,
  double? maxHeight,
}) async {
  assert((groups == null) != (entries == null));
  final resolved =
      groups ?? <ExpressiveMenuGroup>[ExpressiveMenuGroup(entries!)];
  final opener = _openerUnder(context);
  final chosen = await _showMenuRoute(
    context,
    anchor: anchor,
    position: position,
    label: label,
    matchAnchorWidth: matchAnchorWidth,
    maxHeight: maxHeight,
    listKeys: true,
    focusItem: _openKeyHeld(),
    content: (context) => ExpressiveMenuSurface._popup(
      groups: resolved,
      vibrant: vibrant,
      style: style,
      exposed: matchAnchorWidth,
    ),
  );
  if (chosen == true || opener == null || !context.mounted) return;
  if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
  if (opener.context?.mounted == true && opener.canRequestFocus) {
    opener.requestFocus();
  }
}

/// What opened a menu from [context], to give the focus back to.
FocusNode? _openerUnder(BuildContext context) {
  bool under(FocusNode node) {
    final at = node.context;
    if (at == null) return false;
    if (identical(at, context)) return true;
    var found = false;
    at.visitAncestorElements((element) {
      found = identical(element, context);
      return !found;
    });
    return found;
  }

  final primary = FocusManager.instance.primaryFocus;
  if (primary != null && under(primary)) return primary;
  final around =
      Focus.maybeOf(context, createDependency: false) ??
      FocusManager.instance.rootScope;
  for (final node in around.descendants) {
    if (node.canRequestFocus && !node.skipTraversal && under(node)) {
      return node;
    }
  }
  return null;
}

// ---------------------------------------------------------------------------
// ui_core's lists, painted as menus: the option container and the panel every
// behaviour row here shares (the multi-select's suggestions, the command
// palette's results, the menu bar's menus).
// ---------------------------------------------------------------------------

/// The states of an option, with a focus ring only when the keyboard is used.
Set<WidgetState> _highlightStates(
  Set<WidgetState> states, {
  bool keyboard = true,
}) {
  if (!states.contains(WidgetState.focused)) return states;
  final ring =
      keyboard &&
      !states.contains(WidgetState.hovered) &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
  if (ring) return states;
  return <WidgetState>{...states}
    ..remove(WidgetState.focused)
    ..add(WidgetState.hovered);
}

/// One option in the list of a multi-select or in a command palette.
Widget _optionFace(
  BuildContext context, {
  required Set<WidgetState> states,
  required String label,
  String? supporting,
  IconData? icon,
  Widget? leading,
  Widget? trailing,
  bool selectable = true,
  bool keyboard = true,
  bool resolved = false,
  bool loss = false,
  bool checked = true,
  bool keepsCheckRoom = false,
}) {
  final shown = resolved
      ? states
      : _highlightStates(states, keyboard: keyboard);
  final t = context.expressiveTheme;
  final enabled = !shown.contains(WidgetState.disabled);
  final selected = shown.contains(WidgetState.selected);
  final colors = _lossColors(
    context,
    _itemColors(
      context,
      selectable: selectable,
      vibrant: false,
      enabled: enabled,
      selected: selected,
    ),
    loss: loss && enabled,
  );
  // A standalone option sits 4 dp inside the large popover on every side.
  final shape = _itemGeometry(
    context,
    t.shapes.of(ExpressiveSegmentedMenuTokens.containerShape),
    first: true,
    last: true,
  ).shapes.shape;
  final glyph =
      icon ??
      (selectable && selected && checked ? ExpressiveSymbols.check : null);
  final text = expressiveTextChild(
    Text(label),
    style: t.type.labelLarge.copyWith(color: colors.text),
  );
  // A 48dp row, its container [_rowGap] in from either end ([_menuInset]
  // `rowsInset`): 4dp between containers and from the panel's ends, as at its
  // sides.
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ExpressiveMenuBehavior.itemInset,
      vertical: _rowGap,
    ),
    child: ExpressiveStateContainer(
      states: shown,
      shape: shape,
      color: colors.container,
      contentColor: colors.text,
      motion: ExpressiveMenuBehavior.itemShapeMotion,
      // The keys' place is the focus indicator alone, so it never reads as
      // the pointer's fill.
      focusInward: true,
      focusLayer: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _rowFace),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ExpressiveSpacing.s12,
          ),
          child: Row(
            children: <Widget>[
              if (glyph != null) ...<Widget>[
                Icon(glyph, size: ExpressiveSpacing.s20, color: colors.leading),
                const SizedBox(width: ExpressiveSpacing.s12),
              ] else if (leading != null) ...<Widget>[
                leading,
                const SizedBox(width: ExpressiveSpacing.s12),
              ] else if (keepsCheckRoom)
                const SizedBox(
                  width: ExpressiveSpacing.s20 + ExpressiveSpacing.s12,
                ),
              Expanded(
                child: supporting == null
                    ? text
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          text,
                          Text(
                            supporting,
                            style: t.type.bodyMedium.copyWith(
                              color: colors.trailing,
                            ),
                          ),
                        ],
                      ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: ExpressiveSpacing.s12),
                IconTheme.merge(
                  data: IconThemeData(color: colors.trailing),
                  child: DefaultTextStyle.merge(
                    style: t.type.labelLarge.copyWith(color: colors.trailing),
                    child: trailing,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// A row of a menu that the keyboard and a pointer share, such as that of an
/// [ExpressiveMenuBar] or of the cells in a data grid.
///
/// Set [hasChecks] for a list of things that are on or off, most of them on, such
/// as the columns of a table. Only the check mark says so then, and all labels
/// stand in a line.
Widget expressiveMenuRow(
  BuildContext context,
  RawMenuEntry entry,
  Set<WidgetState> states, {
  bool hasChecks = false,
}) {
  final shortcut = entry.shortcut;
  return _optionFace(
    context,
    // A check item's check is its own glyph; an open submenu wears
    // the selected item's container, without a check mark.
    states: <WidgetState>{
      ...states,
      if (!hasChecks && (entry.checked ?? false)) WidgetState.selected,
    },
    resolved: true,
    loss: entry.isDestructiveAction,
    label: entry.label,
    selectable: entry.checked != null || entry.isSubmenu,
    checked: !entry.isSubmenu,
    keepsCheckRoom: hasChecks,
    icon: entry.checked ?? false ? ExpressiveSymbols.check : null,
    trailing: entry.isSubmenu
        ? const ExpressiveGlyph(
            RawGlyph.chevronEnd,
            size: ExpressiveSpacing.s20,
          )
        : shortcut == null
        ? null
        : expressiveCapLabel(
            // Its keys on the row's middle, by their capitals, in the
            // order they are pressed in either direction: right to
            // left, "⌘ N" would otherwise read "N ⌘".
            expressiveTextChild(
              Text(shortcut),
              style: context.expressiveTheme.type.labelMedium,
              textDirection: TextDirection.ltr,
            ),
          ),
  );
}

/// A row of a list of choices in a popover or a sheet, such as that of a filter.
///
/// What is chosen is filled, as in the menu of an [ExpressiveSelect]; with
/// [hasCheckbox] the checkbox says so.
Widget expressiveChoiceRow(
  BuildContext context,
  Set<WidgetState> states, {
  required String label,
  required bool isChosen,
  bool hasCheckbox = false,
  Widget? leading,
  Widget? trailing,
}) => _optionFace(
  context,
  states: {...states, if (isChosen && !hasCheckbox) WidgetState.selected},
  resolved: true,
  label: label,
  checked: false,
  leading: hasCheckbox
      ? Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ExpressiveSpacing.s12,
          children: <Widget>[
            ExpressiveCheckbox.mark(
              value: isChosen,
              enabled: !states.contains(WidgetState.disabled),
            ),
            ?leading,
          ],
        )
      : leading,
  trailing: trailing,
);

/// The line between the rows of such a menu.
Widget expressiveMenuLine(BuildContext context) => const _MenuDivider();

/// The surface of such a menu round its [items], which scroll when they don't
/// fit.
Widget expressiveMenuPane(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
) => expressiveEntering(
  info.animation,
  ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: ExpressiveMenuBehavior.itemMinWidth,
      maxWidth: ExpressiveMenuBehavior.itemMaxWidth,
      maxHeight: info.maxSize.height,
    ),
    child: _panel(
      SingleChildScrollView(
        primary: false,
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    ),
  ),
);

/// The surface of a list around [child].
Widget _panel(Widget child) => ExpressivePopoverSurface(
  padding: EdgeInsets.zero,
  child: _menuInset(child, rowsInset: true),
);

// ---------------------------------------------------------------------------
// The multi-select
// ---------------------------------------------------------------------------

/// A field that holds several values as chips, and suggests [options] while the
/// user types.
///
/// With [onCreate], other texts can be added too. Give it a [search] when the
/// options come from a server. Backspace in the empty field goes to the last
/// chip, and once more removes it.
///
/// ```dart
/// ExpressiveMultiSelect<String>(labelText: 'Tags', options: const [ExpressiveSelectOption('red', 'Red'), ExpressiveSelectOption('blue', 'Blue')], values: tags, onChanged: setTags)
/// ```
class ExpressiveMultiSelect<T extends Object> extends StatefulWidget {
  /// A field with [values] chosen from [options].
  const ExpressiveMultiSelect({
    required this.options,
    required this.values,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.maxValues,
    this.onCreate,
    this.isError = false,
    this.focusNode,
    this.autofocus = false,
    this.search,
    this.debounceDuration,
    this.style,
    super.key,
  }) : assert(
         maxValues == null || maxValues > 0,
         'maxValues allows at least one value',
       );

  /// The style of the field, over [ExpressiveThemeData.multiSelectTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The options, in order. With a [search], those that give the chosen values
  /// their labels.
  final List<ExpressiveSelectOption<T>> options;

  /// Finds the options for a text, in place of [options]. While it runs, and
  /// when it fails, the list says so.
  final FutureOr<Iterable<ExpressiveSelectOption<T>>> Function(String query)?
  search;

  /// How long to wait after the last key before [search] runs; null runs it on
  /// every change.
  final Duration? debounceDuration;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The chosen values, in order.
  final List<T> values;

  /// Called with the new values; null disables it.
  final ValueChanged<List<T>>? onChanged;

  /// The name for a screen reader. It isn't shown.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The most values that can be chosen; null for no limit.
  final int? maxValues;

  /// Makes a value from a typed text; when null, only [options] can be chosen.
  final T? Function(String text)? onCreate;

  /// Whether the value is wrong.
  final bool isError;

  @override
  State<ExpressiveMultiSelect<T>> createState() =>
      _ExpressiveMultiSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveSelectOption<T>>('options', options))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>?>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(IntProperty('maxValues', maxValues, defaultValue: null))
      ..add(
        ObjectFlagProperty<T? Function(String text)?>.has('onCreate', onCreate),
      )
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(
        ObjectFlagProperty<
          FutureOr<Iterable<ExpressiveSelectOption<T>>> Function(String)?
        >.has('search', search),
      )
      ..add(
        DiagnosticsProperty<Duration?>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveMultiSelectState<T extends Object>
    extends State<ExpressiveMultiSelect<T>> {
  /// The heights and distances of the chips in the field.
  ({
    double chipHeight,
    double inset,
    double side,
    double tagLine,
    double vertical,
  })
  _chip(BuildContext context) {
    final t = context.expressiveTheme;
    final states = <WidgetState>{
      if (widget.onChanged == null) WidgetState.disabled,
    };
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    double lineHeight(TextStyle style) {
      final line = TextPainter(
        text: TextSpan(text: 'M', style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final height = line.height;
      line.dispose();
      return height;
    }

    final padding = t.density
        .padding(const EdgeInsets.all(ExpressiveSpacing.s8))
        .top;
    final type = t.type
        .of(ExpressiveInputChipTokens.labelTextFont)
        .merge(t.chipTheme.textStyle?.resolve(states));
    final minimum =
        t.chipTheme.minimumSize?.resolve(states)?.height ??
        t.density.height(ExpressiveChipsTokens.height, minimum: 0);
    final content = math.max(
      lineHeight(type),
      t.chipTheme.iconSize?.resolve(states) ??
          ExpressiveInputChipTokens.trailingIconSize,
    );
    final chipHeight = math.max(
      minimum,
      content + (t.chipTheme.padding?.resolve(states)?.vertical ?? 0),
    );
    final row = math.max(
      ExpressiveHostBehavior.minimumInteractiveComponentSize,
      lineHeight(t.type.bodyLarge),
    );
    final side = padding + math.max(0.0, (row - chipHeight) / 2);
    // One line of tags in a field as high as a text field.
    final inset = math.max(
      padding / 2,
      (expressiveFieldHeight(context) - chipHeight) / 2,
    );
    final tagLine = math.max(
      chipHeight,
      ExpressiveMinimumInteractiveSize.minimumSizeAt(context).height,
    );
    // The entry's own words, taller than the tags at large sizes.
    final line = math.max(tagLine, lineHeight(t.type.bodyLarge));
    return (
      chipHeight: chipHeight,
      side: side,
      inset: inset,
      tagLine: tagLine,
      vertical: math.max(0.0, inset - (line - chipHeight) / 2),
    );
  }

  FocusNode? _ownNode;

  /// The focus node you gave, or one of its own.
  FocusNode get _node =>
      widget.focusNode ??
      (_ownNode ??= FocusNode(debugLabel: 'ExpressiveMultiSelect'));

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _node.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  /// The options that [ExpressiveMultiSelect.search] found.
  final Map<T, ExpressiveSelectOption<T>> _found =
      <T, ExpressiveSelectOption<T>>{};

  ExpressiveSelectOption<T>? _option(T value) {
    for (final option in widget.options) {
      if (option.value == value) return option;
    }
    return _found[value];
  }

  String _label(T value) => _option(value)?.label ?? value.toString();

  /// Whether [value] can be chosen.
  bool _enabled(T value) => _option(value)?.enabled ?? true;

  /// Runs [ExpressiveMultiSelect.search] and keeps what it found.
  FutureOr<Iterable<T>> _search(String query) {
    Iterable<T> keep(Iterable<ExpressiveSelectOption<T>> found) {
      final list = found.toList();
      for (final option in list) {
        _found[option.value] = option;
      }
      return <T>[for (final option in list) option.value];
    }

    final found = widget.search!(query);
    return found is Future<Iterable<ExpressiveSelectOption<T>>>
        ? found.then(keep)
        : keep(found);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final onChanged = widget.onChanged;
    final enabled = onChanged != null;
    final (:chipHeight, :inset, :side, :tagLine, :vertical) = _chip(context);
    final shape = ExpressiveCornerBorder.all(
      ExpressiveCornerSize.dp(
        t.shapes.of(ExpressiveInputChipTokens.containerShape).topStart.dp +
            inset,
      ),
    );
    // A field: it takes its column's width, as a select does.
    return RawInputGroup(
      focusNode: _node,
      enabled: enabled,
      isError: widget.isError || RawInputDecorator.isErrorOf(context),
      // The frame's inset lies inside the tags' layout ([layoutBuilder]):
      // the suggestions open from the field's outline, its width.
      builder: (context, states, child) => ExpressiveFieldFrame(
        states: states,
        shape: shape,
        padding: EdgeInsets.zero,
        style: ExpressivePartStyle(t.multiSelectTheme, widget.style).forParts,
        child: child,
      ),
      child: RawTagInput<T>(
        values: widget.values,
        onChanged: onChanged ?? (_) {},
        focusNode: _node,
        options: <T>[for (final option in widget.options) option.value],
        search: widget.search == null ? null : _search,
        debounceDuration: widget.debounceDuration,
        // The search's states as menu rows on the same panel: a spinner
        // while it runs, and a failure the arrows can reach to try again.
        loadingBuilder: (context) => _optionFace(
          context,
          states: const <WidgetState>{},
          label: RawWidgetsLocalizations.of(context).loadingLabel,
          selectable: false,
          trailing: const SizedBox.square(
            dimension: ExpressiveSpacing.s20,
            child: FittedBox(child: ExpressiveCircularProgressIndicator()),
          ),
        ),
        // Pressed as the options above it are (ui_core's pressable), and
        // lit when the arrows reach it.
        errorBuilder: (context, error) => RawButton(
          onPressed: error.retry,
          builder: (context, states, _) => _optionFace(
            context,
            states: <WidgetState>{
              ...states,
              if (error.focused) WidgetState.focused,
            },
            // What to do, over what went wrong: a two-line row, wrapping
            // as a narrow panel needs.
            label: RawWidgetsLocalizations.of(context).retryButtonLabel,
            supporting: RawWidgetsLocalizations.of(context).searchFailedMessage,
            icon: ExpressiveSymbols.refresh,
            selectable: false,
          ),
        ),
        isOptionEnabled: _enabled,
        // One place: the pointer moves ui_core's highlight. After a pointer
        // opens the list, the highlight draws as the hover layer
        // ([_highlightStates]), so a second, the pointer's own, would read
        // as two current options.
        highlightFollowsPointer: true,
        displayStringForOption: _label,
        onCreate: widget.onCreate,
        maxTags: widget.maxValues,
        semanticLabel: widget.labelText,
        deleteLabel: ExpressiveLocalizations.of(context).removeTag,
        // Its own width (what is typed, or the placeholder), at least
        // 120dp: beside the chips while it fits, under them only when it
        // does not. A field that fills the row always sat on a line of its
        // own, an empty line under the chips.
        // Its line is the tags' touch target, and the tag group reads the
        // tags' container on its middle ([_TagFieldChips]): a line it shares
        // with tags keeps their 8dp rhythm.
        fieldBuilder: (context, field) => _TagFieldChips(
          chipHeight: chipHeight,
          child: IntrinsicWidth(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 120),
              child: ExpressiveBareField(
                controller: field.controller,
                focusNode: field.focusNode,
                enabled: enabled,
                minHeight: tagLine,
                hintText: widget.values.isEmpty ? widget.hintText : null,
                semanticLabel: widget.labelText,
                // The entry says whether its list stands open.
                expanded: field.isOpen,
                // Enter adds a value and the field keeps the focus for the
                // next: onEditingComplete, never onSubmitted, whose restart
                // of the text input a browser types into no more.
                onEditingComplete: field.submit,
              ),
            ),
          ),
        ),
        // The tags' containers stand [inset] from the outline on every side:
        // above and below, the frame's padding is what their lines leave.
        layoutBuilder: (context, tags, field) => Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: tags.isEmpty ? side : inset,
            vertical: vertical,
          ),
          child: RawChipGroup(
            spacing: ExpressiveSpacing.s8,
            runSpacing: ExpressiveSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[...tags, field],
          ),
        ),
        // The ring round the chip's container, not its taller touch target:
        // inside the field's outline.
        tagBuilder: (context, value, tag) => ExpressiveFocusRingBox(
          focused: tag.focused,
          containerHeight: chipHeight,
          shape: t.shapes.small,
          // A disabled chip keeps its remove glyph, dimmed and inert (M3's
          // disabled input chip): the field keeps its size.
          child: ExpressiveChip(
            Text(_label(value)),
            onDeleted: tag.onDeleted,
            enabled: enabled,
          ),
        ),
        optionBuilder: (context, option, states) =>
            _optionFace(context, states: states, label: _label(option)),
        // Clear of the outline below it, as a select's menu stands.
        // 4dp from the field on whichever side the list opens: below it,
        // or above it when the screen has no room under the field. The
        // other 4dp is clear and takes no taps.
        motion: _listMotion,
        surfaceBuilder: (context, list) => Padding(
          padding: const EdgeInsets.symmetric(vertical: ExpressiveSpacing.s4),
          child: expressiveEntering(
            RawCombobox.animationOf(context),
            _panel(list),
            above: RawCombobox.sideOf(context) == RawPopoverSide.above,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The hover card
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The command palette
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// The menu bar
// ---------------------------------------------------------------------------

/// A menu of an [ExpressiveMenuBar], or an entry in one of its menus.
@immutable
class ExpressiveMenuBarEntry {
  /// An entry with [label].
  const ExpressiveMenuBarEntry(
    this.label, {
    this.onPressed,
    this.children,
    this.shortcut,
    this.checked,
    this.isDestructiveAction = false,
  }) : _divider = false;

  /// A line between two groups.
  const ExpressiveMenuBarEntry.divider()
    : label = '',
      onPressed = null,
      children = null,
      shortcut = null,
      checked = null,
      isDestructiveAction = false,
      _divider = true;

  /// The label.
  final String label;

  /// Called when it is chosen.
  final VoidCallback? onPressed;

  /// The entries of its menu.
  final List<ExpressiveMenuBarEntry>? children;

  /// Its shortcut as text, such as `Ctrl S`. Your app has to handle the keys.
  final String? shortcut;

  /// Whether it has a check mark; null for an entry that is never checked.
  final bool? checked;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;

  /// Whether it can be chosen: it needs [onPressed] or [children].
  bool get enabled => !_divider && (onPressed != null || children != null);

  final bool _divider;

  RawMenuEntry _design() => _divider
      ? const RawMenuEntry.divider()
      : RawMenuEntry(
          label: label,
          onPressed: onPressed,
          children: children == null
              ? null
              : <RawMenuEntry>[for (final child in children!) child._design()],
          shortcut: shortcut,
          checked: checked,
          isDestructiveAction: isDestructiveAction,
        );
}

/// The menus of a desktop app, such as File, Edit and View.
///
/// The left and right arrow keys move between the menus, and up and down in
/// one.
///
/// ```dart
/// ExpressiveMenuBar(menus: [ExpressiveMenuBarEntry('File', children: [ExpressiveMenuBarEntry('New', onPressed: create, shortcut: 'Ctrl N')])])
/// ```
class ExpressiveMenuBar extends StatelessWidget {
  /// A bar with [menus].
  const ExpressiveMenuBar({required this.menus, this.style, super.key});

  /// The menus, from the start to the end.
  final List<ExpressiveMenuBarEntry> menus;

  /// Its style, over [ExpressiveThemeData.menuBarTheme].
  ///
  /// `padding`, `side` and `shape` are for the bar, `textStyle` and
  /// `foregroundColor` for the titles. The title of an open menu is
  /// `WidgetState.selected`. Doesn't use `overlayColor`, `iconColor`,
  /// `alignment`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final bar = ExpressivePartStyle(t.menuBarTheme, style);
    final layered = t.menuBarTheme.layeredUnder(style);
    return RawMenuBar(
      menus: <RawMenuEntry>[for (final menu in menus) menu._design()],
      semanticLabel: RawWidgetsLocalizations.of(context).menuBarLabel,
      // The titles stand on a bar of their own: the menus' container tone
      // on the full corner, so the row reads as one control.
      barBuilder: (context, items) => ExpressiveSurface(
        color:
            bar.background ??
            t.colors.role(ExpressiveMenuTokens.containerColor),
        shape: bar.shape ?? t.shapes.full,
        padding: bar.padding ?? const EdgeInsets.all(ExpressiveSpacing.s4),
        // The rest of a style's properties for the bar's container: its side,
        // corners, sizes, glyphs and shadows.
        style: ExpressiveComponentThemeData(
          side: layered.side,
          outline: layered.outline,
          corners: layered.corners,
          borderRadius: layered.borderRadius,
          minimumSize: layered.minimumSize,
          maximumSize: layered.maximumSize,
          fixedSize: layered.fixedSize,
          iconSize: layered.iconSize,
          elevation: layered.elevation,
          shadows: layered.shadows,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ExpressiveSpacing.s4,
          children: items,
        ),
      ),
      dividerBuilder: expressiveMenuLine,
      // One lit row per menu, ui_core's (highlightFollowsPointer): a menu
      // the pointer opened lights none until a key or the pointer moves, a
      // key-opened one its first row.
      surfaceBuilder: expressiveMenuPane,
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.bar) {
          final open = states.contains(WidgetState.selected);
          final enabled = !states.contains(WidgetState.disabled);
          final title = ExpressivePartStyle(t.menuBarTheme, style, states);
          final words = title.text(
            t.type.labelLarge,
            color: !enabled
                ? t.colors.onSurfaceVariant
                : open
                ? t.colors.onSecondaryContainer
                : t.colors.onSurfaceVariant,
          );
          final content = words.color ?? t.colors.onSurfaceVariant;
          final openGround = open ? title.background : null;
          // A text button's 40dp in its touch target.
          return ExpressiveMinimumInteractiveSize(
            child: ExpressiveStateContainer(
              states: states,
              shape: t.shapes.full,
              color:
                  openGround ??
                  (open
                      ? t.colors.secondaryContainer
                      : t.colors.secondaryContainer.withValues(alpha: 0)),
              contentColor: content,
              child: SizedBox(
                height: ExpressiveSpacing.s40,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ExpressiveSpacing.s12,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: expressiveTextChild(Text(entry.label), style: words),
                  ),
                ),
              ),
            ),
          );
        }
        return expressiveMenuRow(context, entry, states);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveMenuBarEntry>('menus', menus))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Lines up the text of the field with the chips.
class _TagFieldChips extends SingleChildRenderObjectWidget {
  const _TagFieldChips({required this.chipHeight, required super.child});

  /// The height of a chip.
  final double chipHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTagFieldChips(chipHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTagFieldChips renderObject,
  ) => renderObject.chipHeight = chipHeight;
}

class _RenderTagFieldChips extends RenderTapTargetPadding {
  _RenderTagFieldChips(this._face) : super(Size.zero);

  double _face;
  set chipHeight(double value) {
    if (value == _face) return;
    _face = value;
    markNeedsLayout();
  }

  // Set in its own layout: the tag group reads it in its layout, where the
  // entry's size is not its to read.
  Rect? _faceBand;

  @override
  Rect? get faceRect => _faceBand;

  @override
  void performLayout() {
    super.performLayout();
    _faceBand = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width,
      height: math.min(_face, size.height),
    );
  }

  // The entry's own node stands.
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {}

  // A tap lands where it falls on the entry (no reach past it to move).
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position) ||
        !hitTestChildren(result, position: position)) {
      return false;
    }
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}

// As a menu of an ExpressiveMenuBar.
const RawMotion _listMotion = RawMotion.spring(
  dampingRatio: 1,
  stiffness: 1400,
);
