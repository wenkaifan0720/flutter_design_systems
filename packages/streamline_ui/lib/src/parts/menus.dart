import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'latch.dart';
import 'rim_scroll.dart';

/// The surface of a menu or a select's list. It slides down a little as it
/// opens.
///
/// {@category Overlays}
class StreamlineMenuSurface extends StatelessWidget {
  /// A surface with [child], opened by [animation].
  const StreamlineMenuSurface({
    super.key,
    required this.child,
    this.animation,
    this.style,
  }) : _rowExtent = null;

  // Rows of one height, padded by 8 in their scroll view: a list that does not
  // fit ends through a row's words.
  const StreamlineMenuSurface._rows(
    this._rowExtent, {
    required this.child,
    this.animation,
    this.style,
  });

  /// The rows.
  final Widget child;

  /// The animation of the popover that opens it.
  final Animation<double>? animation;

  final double? _rowExtent;

  /// Its style, over [StreamlineThemeData.menuStyle]. Uses `backgroundColor`
  /// for the surface, `foregroundColor`, `textStyle`, `borderRadius` and its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).menuStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    Widget plate = StreamlinePaint(
      painter: _PlatePainter(m, m.theme.shapes.menu),
      child: StreamlineSeat(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 200),
          // Rows that do not all fit slide under the rim, which shades the
          // edge they go on past.
          child: Padding(
            padding: m.rimRoom(3),
            child: RimScroll(
              inset: math.min(3, m.rim(3)),
              radius: m.theme.shapes.menu - m.rimRoom(3).left,
              rowExtent: _rowExtent,
              rowLead: 8,
              child: child,
            ),
          ),
        ),
      ),
    );
    final a = animation;
    if (a != null) {
      plate = SlidingPlate(
        animation: a,
        from: const Offset(0, -0.03),
        child: plate,
      );
    }
    return plate;
  }
}

class _PlatePainter extends CustomPainter {
  _PlatePainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), 3);

  @override
  bool shouldRepaint(_PlatePainter old) => old.m != m || old.radius != radius;
}

/// A row of a menu or a select's list. A light behind it marks the one that a
/// click or Enter takes, one at a time for the pointer and the keys. The
/// [chosen] one has a check mark.
///
/// {@category Overlays}
class StreamlineMenuItem extends StatelessWidget {
  /// A row with [label] in [states].
  const StreamlineMenuItem({
    super.key,
    required this.label,
    this.labelWidget,
    required this.states,
    this.highlighted = false,
    this.chosen = false,
    this.icon,
    this.shortcut,
    this.destructive = false,
    this.submenu = false,
  });

  /// Its text.
  final String label;

  /// A widget in place of [label]. The row grows with it.
  final Widget? labelWidget;

  /// Its states, from the control it is in.
  final Set<WidgetState> states;

  /// Whether it is the row that a click or Enter takes.
  final bool highlighted;

  /// Whether it is the chosen option.
  final bool chosen;

  /// An icon before the text.
  final Widget? icon;

  /// A keyboard shortcut after the text.
  final String? shortcut;

  /// Whether the action destroys something; the text is then in the error
  /// colour.
  final bool destructive;

  /// Whether it opens a submenu, shown by an arrow at its end.
  final bool submenu;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final off = states.contains(WidgetState.disabled);
    final ink = off ? c.inkSoft : (destructive ? c.error : c.ink);
    final keys = shortcut;
    final words = theme.textTheme.body.copyWith(
      color: ink,
      fontWeight: chosen ? FontWeight.w600 : FontWeight.w400,
    );
    final given = labelWidget;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: menuRowHeightOf(context),
        maxHeight: given == null ? menuRowHeightOf(context) : double.infinity,
      ),
      child: MetalPart(
        // The lamp is the highlight: focus and the pointer both bring it,
        // never both at once.
        states: states.difference({WidgetState.focused, WidgetState.hovered}),
        reactive: false,
        on: highlighted && !off ? 1 : 0,
        onDuration: const Duration(milliseconds: 80),
        offDuration: const Duration(milliseconds: 150),
        onCurve: Curves.easeOut,
        travel: (v) => v.press,
        paint: (cv, s, v) =>
            m.flush(cv, rr(Offset.zero & s, theme.shapes.row), v, lamp: v.on),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: StreamlineFieldRows.insetOf(
              context,
              menu: 12,
              field: 10,
            ),
            vertical: given == null ? 0 : 5,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: ink, size: 18),
            child: Row(
              children: [
                if (icon != null) ...[icon!, const Gap(10)],
                Expanded(
                  child: given == null
                      ? Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: words,
                        )
                      : DefaultTextStyle.merge(style: words, child: given),
                ),
                if (keys != null) ...[
                  const Gap(16),
                  Text(
                    keys,
                    style: theme.textTheme.small.copyWith(color: c.inkSoft),
                  ),
                ],
                if (chosen) ...[
                  const Gap(8),
                  StreamlineIcon(StreamlineIcons.check, color: c.accent),
                ],
                if (submenu) ...[
                  const Gap(8),
                  StreamlineIcon(
                    StreamlineIcons.chevronEnd,
                    size: 16,
                    color: off ? c.inkSoft : c.engraved,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One option of a [StreamlineSelect].
///
/// {@category Inputs}
@immutable
class StreamlineSelectItem<T> {
  /// The option [value], labelled [label].
  const StreamlineSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list of options below it and shows the chosen one.
///
/// ```dart
/// StreamlineSelect<Fare>(
///   label: 'Fare',
///   items: const [
///     StreamlineSelectItem(value: Fare.economy, label: 'Economy'),
///     StreamlineSelectItem(value: Fare.first, label: 'First'),
///   ],
///   value: fare,
///   onChanged: (f) => setState(() => fare = f),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineSelect<T extends Object> extends StatelessWidget {
  /// A select with [items], of which [value] is chosen.
  const StreamlineSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final List<StreamlineSelectItem<T>> items;

  /// The chosen value; null when none is.
  final T? value;

  /// Called with the value the user chose; null disables the select.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  String _label(T v) => items.firstWhere((i) => i.value == v).label;

  /// Its style, over [StreamlineThemeData.selectStyle]. Uses `backgroundColor`
  /// for the field, `foregroundColor`, `textStyle`, `borderRadius`,
  /// `minimumSize` for the height, and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  /// The style of its list, over [StreamlineThemeData.menuStyle].
  final StreamlineStyle? menuStyle;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).selectStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final enabled = onChanged != null;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      labelCursor: SystemMouseCursors.click,
      window: RawSelect<T>(
        options: [for (final i in items) i.value],
        value: value,
        onChanged: onChanged,
        focusNode: focusNode,
        semanticLabel: label,
        displayStringForOption: _label,
        isOptionEnabled: (o) => items.firstWhere((i) => i.value == o).enabled,
        // The first arrow key goes on from the chosen option, as a combobox's.
        pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
        presentation: RawSelectPopover<T>(
          placement: const RawPopoverPlacement(gap: 6),
          surfaceBuilder: (context, info, menu) => AppContent(
            child: StreamlineMenuSurface._rows(
              menuRowHeightOf(context),
              animation: info.animation,
              style: menuStyle,
              child: StreamlineFieldRows(
                child: menu.buildList(
                  context,
                  padding: const EdgeInsets.all(8),
                ),
              ),
            ),
          ),
        ),
        optionBuilder: (context, option, states) => StreamlineMenuItem(
          label: _label(option),
          states: states,
          highlighted:
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered),
          chosen: option == value,
        ),
        fieldBuilder: (context, field) => _OpensOnPress(
          isOpen: field.isOpen,
          open: enabled ? field.toggle : null,
          toggle: enabled ? field.toggle : null,
          builder: (context, onPressed) => RawButton(
            focusNode: field.focusNode,
            onPressed: onPressed,
            expanded: field.isOpen,
            semanticValue: field.label,
            isError: errorText != null,
            builder: (context, states, _) => _SelectWindow(
              kind: StreamlineSelect,
              states: states,
              open: field.isOpen,
              text: field.label,
              hintText: hintText,
              error: errorText != null,
              style: style,
            ),
          ),
        ),
      ),
    );
  }
}

/// One entry of a [StreamlineMenu]: an action, or a line between groups.
///
/// {@category Overlays}
@immutable
class StreamlineMenuEntry {
  /// An action with [label].
  const StreamlineMenuEntry({
    required this.label,
    this.labelWidget,
    this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
    this.children,
  }) : divider = false;

  /// A line between groups of entries.
  const StreamlineMenuEntry.divider()
    : label = '',
      labelWidget = null,
      onPressed = null,
      icon = null,
      checked = null,
      shortcut = null,
      isDestructiveAction = false,
      children = null,
      divider = true;

  /// Its text.
  final String label;

  /// A widget in place of [label], as a [StreamlineSwap] that changes while the
  /// menu is open. A screen reader still reads [label].
  final Widget? labelWidget;

  /// Called when chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the text.
  final Widget? icon;

  /// Whether it is the option in use, shown by a check mark and told by a
  /// screen reader. Null for an entry that is no option.
  final bool? checked;

  /// A keyboard shortcut after the text.
  final String? shortcut;

  /// Whether the action destroys something; the text is then in the error
  /// colour.
  final bool isDestructiveAction;

  /// The entries of a submenu, in a [StreamlineMenuBar] or a
  /// [StreamlineContextMenu]. A [StreamlineMenu] has none.
  final List<StreamlineMenuEntry>? children;

  /// Whether it is a line between groups.
  final bool divider;

  RawMenuEntry _entry() => divider
      ? const RawMenuEntry.divider()
      : RawMenuEntry(
          label: label,
          labelWidget: labelWidget,
          leading: icon,
          onPressed: onPressed,
          checked: checked,
          shortcut: shortcut,
          isDestructiveAction: isDestructiveAction,
          children: children?.map((e) => e._entry()).toList(),
        );
}

/// A menu of actions that a button opens. [builder] builds the button, which
/// calls `anchor.toggle`.
///
/// ```dart
/// StreamlineMenu(
///   entries: [
///     StreamlineMenuEntry(label: 'Rename', onPressed: rename),
///     StreamlineMenuEntry(label: 'Delete', onPressed: delete,
///         isDestructiveAction: true),
///   ],
///   builder: (context, anchor) => StreamlineIconButton(
///     icon: const StreamlineIcon(StreamlineIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class StreamlineMenu extends StatelessWidget {
  /// A menu of [entries], opened by what [builder] builds.
  const StreamlineMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.align = RawPopoverAlign.start,
    this.semanticLabel,
    this.style,
  });

  /// The entries, in order.
  final List<StreamlineMenuEntry> entries;

  /// Builds the button that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The edge of the button that the menu lines up with. Use the end for a
  /// button at the end of a row or a page.
  final RawPopoverAlign align;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.menuStyle]. Uses the same as
  /// [StreamlineMenuSurface.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((e) => e.children == null),
      'A StreamlineMenu opens no submenus: give them to a '
      'StreamlineContextMenu or a StreamlineMenuBar.',
    );
    return _popover(context);
  }

  // The choice in force, which the keys start on.
  StreamlineMenuEntry? get _chosen => entries
      .where((e) => (e.checked ?? false) && e.onPressed != null)
      .firstOrNull;

  Widget _popover(BuildContext context) => RawPopover(
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    role: SemanticsRole.menu,
    placement: RawPopoverPlacement(
      align: align,
      gap: 6,
      margin: 12,
      matchAnchorWidth: false,
      maxWidth: 320,
    ),
    anchorBuilder: (context, anchor) => RawOpener(
      isOpen: anchor.isOpen,
      child: Builder(builder: (context) => builder(context, anchor)),
    ),
    // The room bounds the plate, so the rows can end through a row's words.
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: info.maxSize.height),
      child: StreamlineMenuSurface._rows(
        menuRowHeightOf(context),
        animation: info.animation,
        style: style,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: IntrinsicWidth(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries)
                    if (entry.divider)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 8,
                        ),
                        child: _Rule(),
                      )
                    else
                      RawButton(
                        onPressed: switch (entry.onPressed) {
                          final run? => () {
                            info.closeFor(RawOpenChangeReason.itemPress);
                            run();
                          },
                          null => null,
                        },
                        autofocus: identical(entry, _chosen),
                        role: entry.checked == null
                            ? RawButtonRole.menuItem
                            : RawButtonRole.button,
                        checked: entry.checked,
                        semanticLabel: entry.label,
                        excludeSemantics: true,
                        builder: (context, states, _) => _Highlit(
                          builder: (context, lit) => StreamlineMenuItem(
                            label: entry.label,
                            labelWidget: entry.labelWidget,
                            states: states,
                            highlighted: lit,
                            chosen: entry.checked ?? false,
                            icon: entry.icon,
                            shortcut: entry.shortcut,
                            destructive: entry.isDestructiveAction,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// Tells a row of a menu whether it has the focus. A mouse over a row gives it
/// the focus, so the pointer and the arrow keys share one highlighted row.
class _Highlit extends StatefulWidget {
  const _Highlit({required this.builder});

  final Widget Function(BuildContext context, bool lit) builder;

  @override
  State<_Highlit> createState() => _HighlitState();
}

class _HighlitState extends State<_Highlit> {
  FocusNode? _node;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final node = Focus.maybeOf(context);
    if (node != _node) {
      _node?.removeListener(_changed);
      _node = node?..addListener(_changed);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _node?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) {
      final node = _node;
      if (node != null && node.canRequestFocus && !node.hasPrimaryFocus) {
        node.requestFocus();
      }
    },
    child: widget.builder(context, _node?.hasPrimaryFocus ?? false),
  );
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: StreamlinePaint(painter: _RulePainter(m)),
    );
  }
}

class _RulePainter extends CustomPainter {
  _RulePainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) => m.groove(c, Offset.zero, s.width);

  @override
  bool shouldRepaint(_RulePainter old) => old.m != m;
}

Widget _row(RawMenuEntry entry, Set<WidgetState> states) => _Highlit(
  builder: (context, lit) => StreamlineMenuItem(
    label: entry.label,
    labelWidget: entry.labelWidget,
    states: {
      ...states,
      if (entry.onPressed == null && entry.children == null)
        WidgetState.disabled,
    },
    highlighted:
        lit ||
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.selected),
    chosen: entry.checked ?? false,
    icon: entry.leading,
    shortcut: entry.shortcut,
    destructive: entry.isDestructiveAction,
    submenu: entry.children != null,
  ),
);

class _MenuPlate extends StatelessWidget {
  const _MenuPlate({required this.info, required this.items, this.style});

  /// The menu's own style.
  final StreamlineStyle? style;

  final RawPopoverInfo info;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    // The room bounds the plate, so the rows can end through a row's words.
    constraints: BoxConstraints(maxHeight: info.maxSize.height),
    child: StreamlineMenuSurface._rows(
      menuRowHeightOf(context),
      animation: info.animation,
      style: style,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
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
}

Widget _menuRule(BuildContext context) => const Padding(
  padding: EdgeInsets.symmetric(vertical: 5, horizontal: 8),
  child: _Rule(),
);

/// The menus of a desktop window, side by side. The arrow keys move along the
/// bar and into the menus, which can have submenus.
///
/// ```dart
/// StreamlineMenuBar(
///   menus: [
///     StreamlineMenuEntry(
///       label: 'Trip',
///       children: [
///         StreamlineMenuEntry(label: 'New trip', shortcut: '⌘N', onPressed: newTrip),
///         const StreamlineMenuEntry.divider(),
///         StreamlineMenuEntry(label: 'Close', shortcut: '⌘W', onPressed: close),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Menus}
class StreamlineMenuBar extends StatelessWidget {
  /// A bar of [menus], each an entry with [StreamlineMenuEntry.children].
  const StreamlineMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<StreamlineMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.menuBarStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).menuBarStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: [for (final e in menus) e._entry()],
      barBuilder: (context, items) => StreamlinePaint(
        painter: _PlatePainter(m, theme.shapes.row + 4),
        child: StreamlineSeat(
          child: Padding(
            padding: m.rimRoom(3) + const EdgeInsets.all(6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: items,
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level != RawMenuLevel.bar) return _row(entry, states);
        final off = states.contains(WidgetState.disabled);
        final open = states.contains(WidgetState.selected) && !off;
        final lit =
            !off &&
            (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered));
        return SizedBox(
          // At least the reach a finger needs.
          height: math.max(38, RawTapTargets.of(context).sizeOn().height),
          child: MetalPart(
            states: states.difference({
              WidgetState.focused,
              WidgetState.hovered,
              WidgetState.selected,
            }),
            reactive: false,
            on: open ? 1 : 0,
            onCurve: Curves.easeOutCubic,
            travel: (v) => v.press + 0.6 * v.on,
            paint: (cv, s, v) => m.flush(
              cv,
              rr(Offset.zero & s, theme.shapes.row),
              v,
              latch: 0.6 * v.on,
              lamp: lit || open ? 1 : 0,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                widthFactor: 1,
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: theme.textTheme.label.copyWith(
                    color: off ? c.inkSoft : c.ink,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      dividerBuilder: _menuRule,
      surfaceBuilder: (context, info, items) => AppContent(
        child: _MenuPlate(info: info, items: items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A menu for [child], opened at the pointer by a right click or a long press.
/// Its entries can have submenus.
///
/// ```dart
/// StreamlineContextMenu(
///   entries: [
///     StreamlineMenuEntry(label: 'Copy', onPressed: copy),
///     StreamlineMenuEntry(label: 'Delete', isDestructiveAction: true, onPressed: delete),
///   ],
///   child: const TripCard(),
/// )
/// ```
///
/// {@category Menus}
class StreamlineContextMenu extends StatelessWidget {
  /// A menu of [entries] for [child].
  const StreamlineContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The entries, in order.
  final List<StreamlineMenuEntry> entries;

  /// What the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.menuStyle]. Uses the same as
  /// [StreamlineMenuSurface.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    menuChildren: [for (final e in entries) e._entry()],
    semanticLabel: semanticLabel,
    itemBuilder: (context, entry, level, states) => _row(entry, states),
    dividerBuilder: _menuRule,
    surfaceBuilder: (context, info, items) =>
        _MenuPlate(info: info, items: items, style: style),
    child: MouseRegion(cursor: SystemMouseCursors.contextMenu, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// The button with an arrow at the end of a select. It goes down with a press
/// anywhere on the field and stays down while the list is open. In a
/// [PartHover] round the field, a mouse anywhere on it lights the button.
class DropKey extends StatelessWidget {
  /// A button with [glyph], drawn as [v] says.
  const DropKey({
    super.key,
    required this.v,
    this.glyph = StreamlineIcons.chevronDown,
  });

  /// How far it is pressed and has the focus, and whether it is enabled.
  final PV v;

  /// The icon on it.
  final StreamlineIconData glyph;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return SizedBox(
      width: 34,
      height: 34,
      child: MetalPart(
        states: const {},
        reactive: v.enabled,
        paint: (c, s, over) => m.catalin(
          c,
          m.frame(c, m.key(Offset.zero & s), 2.6, true, focus: v.focus),
          m.colors.neutral,
          PV(press: v.press, enabled: v.enabled, touch: over.touch),
        ),
        child: Transform.translate(
          offset: Offset(0, 1.4 * v.press),
          child: Center(
            child: KeyIcon(
              size: 18,
              most: 22,
              color: m.colors.onNeutral,
              child: StreamlineIcon(glyph),
            ),
          ),
        ),
      ),
    );
  }
}

/// A [DropKey] at the end of a combobox. A press opens or closes its list and
/// leaves the cursor in the text. Tab skips it, as the arrow keys open the list
/// from the text.
class ListKey extends StatelessWidget {
  /// The button that opens the list of [field].
  const ListKey({super.key, required this.field, required this.enabled});

  /// The combobox's text field.
  final RawComboboxField field;

  /// Whether it can be used.
  final bool enabled;

  void _press(BuildContext context) {
    // The list opens as the line takes the focus.
    if (!field.focusNode.hasFocus) return field.focusNode.requestFocus();
    Actions.maybeInvoke<Intent>(
      context,
      field.isOpen
          ? const DismissIntent()
          : const AutocompleteNextOptionIntent(),
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    child: RawButton(
      onPressed: enabled ? () => _press(context) : null,
      semanticLabel: RawWidgetsLocalizations.of(context).showMenuTooltip,
      expanded: field.isOpen,
      minimumSize: const Size.square(40),
      builder: (context, states, _) => MetalPart(
        // The window dims the key with the rest of it.
        states: enabled ? states : const {},
        // The key in it answers the mouse.
        reactive: false,
        paint: (c, s, v) {},
        builder: (context, v) => DropKey(
          v: PV(press: field.isOpen ? 1 : v.press, enabled: enabled),
        ),
      ),
    ),
  );
}

/// The field of a select, with the chosen option or the hint, and a [DropKey]
/// at its end.
class _SelectWindow extends StatelessWidget {
  const _SelectWindow({
    required this.kind,
    required this.states,
    required this.open,
    required this.text,
    required this.hintText,
    required this.error,
    required this.style,
  });

  final StreamlineStyle? style;

  // The kind of part it is drawn for, whose choice to sit in a seat it
  // follows (StreamlineMerges.byKind).
  final Type kind;

  final Set<WidgetState> states;
  final bool open;
  final String? text;
  final String? hintText;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final look = RawStyleOf([style, theme.selectStyle], const {});
    final seated = streamlineSeated(context, kind);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return PartHover(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: heightOf(context, look, fieldHeight),
        ),
        child: MetalPart(
          states: {...states, if (open) WidgetState.focused},
          // Its key answers the mouse, not its glass.
          reactive: false,
          travel: (v) => 0,
          paint: (cv, s, v) => m.window(
            cv,
            rr(Offset.zero & s, theme.shapes.field),
            v,
            seated,
            error: error,
            rtl: rtl,
          ),
          builder: (context, v) => Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              18,
              0,
              windowKeyEnd(error: error),
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: airOf(theme)),
                    child: RawCapCenter(
                      child: Text(
                        text ?? hintText ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.body.copyWith(
                          fontSize: look.textStyle?.fontSize ?? 16,
                          color: text == null ? c.inkSoft : c.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                const Gap(8),
                AppContent.lit(
                  child: DropKey(
                    v: PV(press: open ? 1 : v.press, enabled: v.enabled),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A multi-select's row: a latch key and its label.
const double _latchRowHeight = 48;

/// A select for several options at once. The field shows the chosen ones, and
/// each row of the list has a checkbox. The list stays open until Escape or a
/// press outside closes it.
///
/// ```dart
/// StreamlineMultiSelect<String>(
///   label: 'Extras',
///   items: const [
///     StreamlineSelectItem(value: 'meal', label: 'Meal'),
///     StreamlineSelectItem(value: 'bike', label: 'Bike'),
///   ],
///   values: extras,
///   onChanged: (v) => setState(() => extras = v),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineMultiSelect<T extends Object> extends StatelessWidget {
  /// A select with [items], of which [values] are chosen.
  const StreamlineMultiSelect({
    super.key,
    required this.items,
    required this.values,
    required this.onChanged,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final List<StreamlineSelectItem<T>> items;

  /// The chosen values.
  final Set<T> values;

  /// Called with the new set of values; null disables the select.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above it.
  final String? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [StreamlineThemeData.selectStyle]. Uses the same as
  /// [StreamlineSelect.style].
  final StreamlineStyle? style;

  /// The style of its list, over [StreamlineThemeData.menuStyle].
  final StreamlineStyle? menuStyle;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).selectStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final enabled = onChanged != null;
    final chosen = [
      for (final i in items)
        if (values.contains(i.value)) i.label,
    ];
    final text = chosen.isEmpty ? null : chosen.join(', ');
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      labelCursor: SystemMouseCursors.click,
      window: RawPopover(
        arrowKeyNavigation: true,
        semanticLabel: label,
        placement: const RawPopoverPlacement(gap: 6, matchAnchorWidth: true),
        anchorBuilder: (context, anchor) => _OpensOnPress(
          isOpen: anchor.isOpen,
          open: enabled ? anchor.open : null,
          toggle: enabled ? anchor.toggle : null,
          builder: (context, onPressed) => RawButton(
            focusNode: focusNode,
            onPressed: onPressed,
            expanded: anchor.isOpen,
            semanticValue: text,
            isError: errorText != null,
            builder: (context, states, _) => _SelectWindow(
              kind: StreamlineMultiSelect,
              states: states,
              open: anchor.isOpen,
              text: text,
              hintText: hintText,
              error: errorText != null,
              style: style,
            ),
          ),
        ),
        // The room bounds the plate, so the rows can end through a row's words.
        overlayBuilder: (context, info) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: info.maxSize.height),
          child: AppContent(
            child: StreamlineMenuSurface._rows(
              menuRowHeightOf(context, _latchRowHeight),
              animation: info.animation,
              style: menuStyle,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      _LatchRow(
                        label: item.label,
                        checked: values.contains(item.value),
                        enabled: enabled && item.enabled,
                        onPressed: () {
                          final next = {...values};
                          if (!next.remove(item.value)) next.add(item.value);
                          onChanged?.call(next);
                        },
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
      ..add(IntProperty('items', items.length))
      ..add(IterableProperty<T>('values', values));
  }
}

/// A row of a [StreamlineMultiSelect], with a checkbox and a label.
class _LatchRow extends StatelessWidget {
  const _LatchRow({
    required this.label,
    required this.checked,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool checked;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: enabled ? onPressed : null,
    role: RawButtonRole.checkbox,
    checked: checked,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) => _Highlit(
      builder: (context, lit) {
        final m = Metal.of(context);
        final theme = m.theme;
        final c = theme.colors;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final off = states.contains(WidgetState.disabled);
        final glow = lit || states.contains(WidgetState.hovered);
        return SizedBox(
          height: menuRowHeightOf(context, _latchRowHeight),
          child: MetalPart(
            states: states.difference({
              WidgetState.focused,
              WidgetState.hovered,
            }),
            reactive: false,
            on: checked ? 1 : 0,
            onDuration: const Duration(milliseconds: 90),
            offDuration: const Duration(milliseconds: 200),
            onCurve: Curves.easeOutCubic,
            paint: (cv, s, v) {
              m.flush(
                cv,
                rr(Offset.zero & s, theme.shapes.row),
                PV(enabled: v.enabled),
                lamp: glow && !off ? 1 : 0,
              );
              cv
                ..save()
                ..translate(rtl ? s.width - 24 : 24, s.height / 2)
                ..scale(latchScale);
              cv.translate(-22, -22);
              m.latch(cv, const Size(44, 44), v, v.on);
              cv.restore();
            },
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 48, end: 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.body.copyWith(
                    color: off ? c.inkSoft : c.ink,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Opens a select's list when a mouse button goes down on it, as on a desktop,
/// and ignores the release after it. A finger opens it when it lifts, as the
/// touch may be the beginning of a scroll. Keys and a screen reader use
/// [toggle].
class _OpensOnPress extends StatefulWidget {
  const _OpensOnPress({
    required this.isOpen,
    required this.open,
    required this.toggle,
    required this.builder,
  });

  final bool isOpen;
  final VoidCallback? open;
  final VoidCallback? toggle;
  final Widget Function(BuildContext context, VoidCallback? onPressed) builder;

  @override
  State<_OpensOnPress> createState() => _OpensOnPressState();
}

class _OpensOnPressState extends State<_OpensOnPress> {
  // Set by a press that opened the list, until that press's release.
  bool _openedByDown = false;

  void _down(PointerDownEvent e) {
    final open = widget.open;
    if (open == null || widget.isOpen) return;
    if (e.kind != PointerDeviceKind.mouse || e.buttons != kPrimaryButton) {
      return;
    }
    _openedByDown = true;
    // After the whole down event: the select first notes that a pointer
    // pressed its field, so the list opens as a pointer's list.
    scheduleMicrotask(() {
      if (mounted && !widget.isOpen) open();
    });
  }

  void _pressed() {
    if (_openedByDown) {
      _openedByDown = false;
      return;
    }
    widget.toggle?.call();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    // A press that opened the list and was then dragged off ends here.
    onPointerCancel: (_) => _openedByDown = false,
    onPointerUp: (_) => WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openedByDown = false,
    ),
    child: widget.builder(context, widget.toggle == null ? null : _pressed),
  );
}
