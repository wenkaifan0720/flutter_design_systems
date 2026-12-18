import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import 'common.dart';
import 'field.dart';
import 'rim_scroll.dart';

/// The plate a menu or a select's list stands on: enamel in a chrome rim.
/// It drops a little from its anchor as it opens.
///
/// {@category Overlays}
class StreamlineMenuSurface extends StatelessWidget {
  /// A plate holding [child], opening with [animation].
  const StreamlineMenuSurface({super.key, required this.child, this.animation})
    : _rowExtent = null;

  // Rows of one height, padded by 8 in their scroll view: a list that does not
  // fit ends through a row's words.
  const StreamlineMenuSurface._rows(
    this._rowExtent, {
    required this.child,
    this.animation,
  });

  /// The rows.
  final Widget child;

  /// The opening, from the popover.
  final Animation<double>? animation;

  final double? _rowExtent;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    Widget plate = InkPaint(
      painter: _PlatePainter(m, m.theme.shapes.menu),
      child: StreamlineSeat(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 200),
          // Rows that do not all fit slide under the rim, which shades the
          // edge they go on past.
          child: RimScroll(
            inset: 3,
            radius: m.theme.shapes.menu,
            rowExtent: _rowExtent,
            rowLead: 8,
            child: child,
          ),
        ),
      ),
    );
    final a = animation;
    if (a != null && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      plate = SlideTransition(
        position: a.drive(
          Tween(begin: const Offset(0, -0.03), end: Offset.zero),
        ),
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

/// A row of a menu or a select's list: a flush enamel plate. The
/// highlighted row, the one a click or Enter would take, is lit from
/// behind by the lamp, more faintly than keyboard focus lights a key; one
/// row is highlighted at a time, by the pointer or the keys. A press sinks
/// it; the chosen option carries a check in the accent.
///
/// {@category Overlays}
class StreamlineMenuItem extends StatelessWidget {
  /// A row showing [label] in [states].
  const StreamlineMenuItem({
    super.key,
    required this.label,
    required this.states,
    this.highlighted = false,
    this.chosen = false,
    this.icon,
    this.shortcut,
    this.destructive = false,
    this.submenu = false,
  });

  /// Its words.
  final String label;

  /// Its states, from its control.
  final Set<WidgetState> states;

  /// Whether it is the row a click or Enter would take.
  final bool highlighted;

  /// Whether it is the chosen option.
  final bool chosen;

  /// An icon before the words.
  final Widget? icon;

  /// A keyboard shortcut after the words.
  final String? shortcut;

  /// Whether the action destroys something: its words in the error ink.
  final bool destructive;

  /// Whether it opens a submenu: an engraved chevron at its end.
  final bool submenu;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final off = states.contains(WidgetState.disabled);
    final ink = off ? c.inkSoft : (destructive ? c.error : c.ink);
    final keys = shortcut;
    return SizedBox(
      height: menuRowHeight,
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
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: IconTheme.merge(
            data: IconThemeData(color: ink, size: 18),
            child: Row(
              children: [
                if (icon != null) ...[icon!, const Gap(10)],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.body.copyWith(
                      color: ink,
                      fontWeight: chosen ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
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

/// One choice of a [StreamlineSelect].
///
/// {@category Inputs}
@immutable
class StreamlineSelectItem<T> {
  /// A choice of [value], named [label].
  const StreamlineSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its name.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A select: a field's window showing the chosen option, opening a list of
/// options on an enamel plate under it. In the list, the highlighted row is
/// lit from behind, one at a time for the pointer and the keys.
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
  /// A select of [items], [value] chosen.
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
  });

  /// The options, in order.
  final List<StreamlineSelectItem<T>> items;

  /// The chosen value, or null for none.
  final T? value;

  /// Called with the chosen value; null turns it off.
  final ValueChanged<T>? onChanged;

  /// The words above the window.
  final String? label;

  /// Shown in the window while nothing is chosen.
  final String? hintText;

  /// Help below the window.
  final String? helperText;

  /// An error below the window, in place of [helperText].
  final String? errorText;

  /// The focus node.
  final FocusNode? focusNode;

  String _label(T v) => items.firstWhere((i) => i.value == v).label;

  @override
  Widget build(BuildContext context) {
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
        presentation: RawSelectPopover<T>(
          placement: const RawPopoverPlacement(gap: 6),
          surfaceBuilder: (context, info, menu) => StreamlineMenuSurface._rows(
            menuRowHeight,
            animation: info.animation,
            child: menu.buildList(context, padding: const EdgeInsets.all(8)),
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
            ),
          ),
        ),
      ),
    );
  }
}

/// One entry of a [StreamlineMenu]: an action, or a divider.
///
/// {@category Overlays}
@immutable
class StreamlineMenuEntry {
  /// An action named [label].
  const StreamlineMenuEntry({
    required this.label,
    this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
    this.children,
  }) : divider = false;

  /// A line between groups of entries.
  const StreamlineMenuEntry.divider()
    : label = '',
      onPressed = null,
      icon = null,
      shortcut = null,
      isDestructiveAction = false,
      children = null,
      divider = true;

  /// Its words.
  final String label;

  /// Called when chosen; null turns it off.
  final VoidCallback? onPressed;

  /// An icon before the words.
  final Widget? icon;

  /// A keyboard shortcut shown after the words.
  final String? shortcut;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// A submenu's entries, for a [StreamlineMenuBar] or a
  /// [StreamlineContextMenu]; a [StreamlineMenu] opens none.
  final List<StreamlineMenuEntry>? children;

  /// Whether it is a divider.
  final bool divider;

  RawMenuEntry _entry() => divider
      ? const RawMenuEntry.divider()
      : RawMenuEntry(
          label: label,
          leading: icon,
          onPressed: onPressed,
          shortcut: shortcut,
          isDestructiveAction: isDestructiveAction,
          children: children?.map((e) => e._entry()).toList(),
        );
}

/// A menu opened from an anchor: [builder] builds the anchor, usually a
/// button that calls the anchor's `toggle`. Its rows are flush plates on an
/// enamel plate; the highlighted row is lit from behind, one at a time for
/// the pointer and the arrow keys.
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
  /// A menu of [entries] opened from what [builder] builds.
  const StreamlineMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
  });

  /// The entries, in order.
  final List<StreamlineMenuEntry> entries;

  /// Builds the anchor.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((e) => e.children == null),
      'A StreamlineMenu opens no submenus: give them to a '
      'StreamlineContextMenu or a StreamlineMenuBar.',
    );
    return _popover(context);
  }

  Widget _popover(BuildContext context) => RawPopover(
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    role: SemanticsRole.menu,
    placement: const RawPopoverPlacement(
      gap: 6,
      margin: 12,
      matchAnchorWidth: false,
      maxWidth: 320,
    ),
    anchorBuilder: builder,
    // The room bounds the plate, so the rows can end through a row's words.
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: info.maxSize.height),
      child: StreamlineMenuSurface._rows(
        menuRowHeight,
        animation: info.animation,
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
                        role: RawButtonRole.menuItem,
                        semanticLabel: entry.label,
                        excludeSemantics: true,
                        builder: (context, states, _) => _Highlit(
                          builder: (context, lit) => StreamlineMenuItem(
                            label: entry.label,
                            states: states,
                            highlighted: lit,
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

/// A menu row's highlight: the row holding the focus. A mouse pointer
/// coming over a row moves the focus to it, so the pointer and the arrow
/// keys share the one highlighted row.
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
      child: InkPaint(painter: _RulePainter(m)),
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
  const _MenuPlate({required this.info, required this.items});

  final RawPopoverInfo info;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    // The room bounds the plate, so the rows can end through a row's words.
    constraints: BoxConstraints(maxHeight: info.maxSize.height),
    child: StreamlineMenuSurface._rows(
      menuRowHeight,
      animation: info.animation,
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

/// A desktop window's menus: their names on a flush enamel strip in a
/// chrome frame. A name sinks while its menu is open and the lamp behind
/// it lights under the pointer or the keyboard; arrows move along the bar
/// and into the menus, which open submenus of their own.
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
  const StreamlineMenuBar({super.key, required this.menus, this.semanticLabel});

  /// The menus, in order.
  final List<StreamlineMenuEntry> menus;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: [for (final e in menus) e._entry()],
      barBuilder: (context, items) => InkPaint(
        painter: _PlatePainter(m, theme.shapes.row + 4),
        child: StreamlineSeat(
          child: Padding(
            padding: const EdgeInsets.all(6),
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
      surfaceBuilder: (context, info, items) =>
          _MenuPlate(info: info, items: items),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A menu for [child] opened by a right click or a long press, where the
/// pointer is: the same enamel plate as a [StreamlineMenu], and its entries
/// may open submenus.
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
  /// A context menu of [entries] for [child].
  const StreamlineContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
  });

  /// The menu's entries.
  final List<StreamlineMenuEntry> entries;

  /// What the menu is for.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    menuChildren: [for (final e in entries) e._entry()],
    semanticLabel: semanticLabel,
    itemBuilder: (context, entry, level, states) => _row(entry, states),
    dividerBuilder: _menuRule,
    surfaceBuilder: (context, info, items) =>
        _MenuPlate(info: info, items: items),
    child: MouseRegion(cursor: SystemMouseCursors.contextMenu, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// The catalin key a select's chevron is printed on, seated in its window
/// as a field's keys are: a press anywhere on the window drives it in, and
/// it is held while what it opens is open. In a [PartHover] over the window,
/// a mouse anywhere on it lights the key.
class DropKey extends StatelessWidget {
  /// A key as [v] says, with [glyph] on it.
  const DropKey({
    super.key,
    required this.v,
    this.glyph = StreamlineIcons.chevronDown,
  });

  /// How far it is in, and whether it works.
  final PV v;

  /// What is printed on it.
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
          m.frame(c, stadium(Offset.zero & s), 2.6, true),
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

/// A combobox's [DropKey], at the end of the line it is typed in: a press
/// opens its list, or shuts it, and the caret stays in the line. The arrow
/// keys open the list from the line, so Tab passes the key.
class ListKey extends StatelessWidget {
  /// The key that opens [field]'s list.
  const ListKey({super.key, required this.field, required this.enabled});

  /// The combobox's line.
  final RawComboboxField field;

  /// Whether it takes a press.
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

/// A select's window: the chosen words (or the hint) behind the glass, and
/// the chevron on a seated catalin key at its end that a press anywhere on
/// the window drives in, held while the list is open.
class _SelectWindow extends StatelessWidget {
  const _SelectWindow({
    required this.kind,
    required this.states,
    required this.open,
    required this.text,
    required this.hintText,
    required this.error,
  });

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
    final seated = streamlineSeated(context, kind);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return PartHover(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: fieldHeight),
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
                    padding: const EdgeInsets.symmetric(vertical: fieldAir),
                    child: Text(
                      text ?? hintText ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.body.copyWith(
                        fontSize: 16,
                        color: text == null ? c.inkSoft : c.ink,
                      ),
                    ),
                  ),
                ),
                const Gap(8),
                DropKey(
                  v: PV(press: open ? 1 : v.press, enabled: v.enabled),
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

/// A select of several: the window shows the chosen ones' words; its list
/// is a menu plate of rows, each with a push-latch that latches in while
/// its item is chosen. A row's press (or Space and Enter) flips it and the
/// list stays open; Escape or a press outside shuts it.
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
  /// A select of [items], [values] the chosen ones.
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
  });

  /// The items, in order.
  final List<StreamlineSelectItem<T>> items;

  /// The chosen items' values.
  final Set<T> values;

  /// Called with the values chosen after a row flips; null turns it off.
  final ValueChanged<Set<T>>? onChanged;

  /// The engraved label above it.
  final String? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// Help below it.
  final String? helperText;

  /// What is wrong, below it in the error ink, with the red jewel lit.
  final String? errorText;

  /// Its focus.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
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
            ),
          ),
        ),
        // The room bounds the plate, so the rows can end through a row's words.
        overlayBuilder: (context, info) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: info.maxSize.height),
          child: StreamlineMenuSurface._rows(
            _latchRowHeight,
            animation: info.animation,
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

/// A row of a [StreamlineMultiSelect]: a push-latch and its words on a
/// flush plate, lit from behind while highlighted.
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
          height: _latchRowHeight,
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
                ..translate(rtl ? s.width - 46 : 2, (s.height - 44) / 2);
              m.latch(cv, const Size(44, 44), v, v.on);
              cv.restore();
            },
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 54, end: 12),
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

/// Opens a select's list as a mouse goes down on its window, as a desktop's
/// pop-up button does, so the list answers the press itself; the press's
/// release then does nothing. A finger opens it as it lifts, since the same
/// touch may be the start of a scroll. Keys and a screen reader press it as
/// a button: [toggle].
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
