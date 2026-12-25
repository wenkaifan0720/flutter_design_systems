import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import 'common.dart';

/// A list row: a flush enamel plate. Pressed, it sinks; chosen
/// ([selected]), it stays latched in; keyboard focus lights it from below.
///
/// ```dart
/// StreamlineListTile(
///   leading: const StreamlineSocket(StreamlineIcon(StreamlineIcons.calendar)),
///   title: const Text('Departure'),
///   subtitle: const Text('Friday 10:40'),
///   onTap: pickDeparture,
/// )
/// ```
///
/// {@category Lists}
class StreamlineListTile extends StatelessWidget {
  /// A row showing [title].
  const StreamlineListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
  });

  /// The row's main words.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// A widget before the words, such as a [StreamlineSocket].
  final Widget? leading;

  /// A widget after the words, such as a value or a switch, or under them
  /// where it leaves the title no room for its longest word.
  final Widget? trailing;

  /// Called when the row is pressed; null for a row that takes no press.
  final VoidCallback? onTap;

  /// Whether the row is the chosen one: its plate stays latched in.
  final bool selected;

  /// Whether it takes input.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 58),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const Gap(14)],
            Expanded(
              child: RawBesideOrUnder(
                spacing: 12,
                underSpacing: 4,
                end: trailing == null
                    ? null
                    : IconTheme.merge(
                        data: IconThemeData(color: c.inkSoft, size: 20),
                        child: trailing!,
                      ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DefaultTextStyle.merge(
                      style: theme.textTheme.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      child: title,
                    ),
                    if (subtitle != null)
                      DefaultTextStyle.merge(
                        // Chosen, the plate is latched in and tinted, and the
                        // small type's soft ink fell under 4.5:1 on it by day;
                        // the subtitle takes the ink, as the title does.
                        style: selected
                            ? theme.textTheme.small.copyWith(color: c.ink)
                            : theme.textTheme.small,
                        child: subtitle!,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final tap = onTap;
    if (tap == null) {
      return MergeSemantics(child: content);
    }
    return RawButton(
      onPressed: enabled ? tap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      // A control at the row's end (a "more" key) keeps a node of its own,
      // which Tab and a screen reader reach apart from the row. Merged into
      // the row's node, Tab stopped on it while a screen reader and the
      // browser's focus stayed on the row.
      mergeSemantics: trailing == null,
      builder: (context, states, _) => MetalPart(
        states: states,
        on: selected ? 1 : 0,
        onCurve: Curves.easeOutCubic,
        travel: (v) => v.press + 0.6 * v.on,
        paint: (cv, s, v) {
          final r = rr(Offset.zero & s, theme.shapes.row);
          m.flush(cv, r, v, latch: v.on);
          // Chosen, the plate takes the accent's tint, as the sidebar's
          // current place takes its ink: apart from the rows round it by
          // day and by night.
          if (v.on > 0) {
            cv.rrect(
              r,
              Ink(withA(m.accent, (m.night ? 0.3 : 0.12) * v.on)),
              within: r,
            );
          }
        },
        child: content,
      ),
    );
  }
}

/// A small seat in the enamel holding an icon: a list row's leading mark.
///
/// {@category Lists}
class StreamlineSocket extends StatelessWidget {
  /// A socket holding [icon].
  const StreamlineSocket(this.icon, {super.key, this.color});

  /// The icon, usually a [StreamlineIcon].
  final Widget icon;

  /// The icon's colour; the ink when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return SizedBox.square(
      dimension: 38,
      child: InkPaint(
        painter: _SocketPainter(m),
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(color: color ?? m.colors.ink, size: 20),
            child: icon,
          ),
        ),
      ),
    );
  }
}

class _SocketPainter extends CustomPainter {
  _SocketPainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) =>
      m.seat(c, stadium(Offset.zero & s), depth: 0.45);

  @override
  bool shouldRepaint(_SocketPainter old) => old.m != m;
}

/// A divider: a line engraved in the enamel.
///
/// {@category Lists}
class StreamlineDivider extends StatelessWidget {
  /// A divider, [indent] in from the start and [endIndent] from the end.
  const StreamlineDivider({super.key, this.indent = 0, this.endIndent = 0});

  /// Room before the line.
  final double indent;

  /// Room after the line.
  final double endIndent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
    child: SizedBox(
      height: 2,
      width: double.infinity,
      child: InkPaint(painter: _GroovePainter(Metal.of(context))),
    ),
  );
}

class _GroovePainter extends CustomPainter {
  _GroovePainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) => m.groove(c, Offset.zero, s.width);

  @override
  bool shouldRepaint(_GroovePainter old) => old.m != m;
}

/// A list whose rows can be put in another order: each row a flush enamel
/// plate with a catalin grip at its end, ribbed for the finger. Drag the
/// grip (or long-press the row) and the row slides along the list's rail;
/// with focus on the grip, a screen reader's actions or Alt and the arrow
/// keys move it.
///
/// ```dart
/// StreamlineReorderableList<String>(
///   items: stops,
///   labelOf: (s) => s,
///   onReorder: (from, to) => setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Lists}
class StreamlineReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items] in their order.
  const StreamlineReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.longPressToDrag = true,
    this.shrinkWrap = true,
    this.controller,
  });

  /// The rows' items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// An item's name, for the row and for a screen reader.
  final String Function(T item) labelOf;

  /// Builds a row's content; its name in body type when null.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// A key for each item; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Whether a long press anywhere on a row picks it up.
  final bool longPressToDrag;

  /// Whether the list is as tall as its rows.
  final bool shrinkWrap;

  /// Its scroll controller.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      longPressToDrag: longPressToDrag,
      shrinkWrap: shrinkWrap,
      controller: controller,
      mouseCursor: WidgetStateMouseCursor.resolveWith(
        (states) => states.contains(WidgetState.dragged)
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab,
      ),
      // The row taken up slides along the rail, the lamp behind it lit: no
      // lift, no shadow.
      proxyDecorator: (child, index, animation) =>
          InkPaint(painter: _HeldRowPainter(m, theme.shapes.row), child: child),
      itemBuilder: (context, item, reorder) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
                child: Row(
                  children: [
                    Expanded(
                      child:
                          itemBuilder?.call(context, item) ??
                          Text(
                            labelOf(item),
                            style: theme.textTheme.body.copyWith(color: c.ink),
                          ),
                    ),
                    const Gap(8),
                    reorder.buildHandle(
                      (context, states, _) => SizedBox(
                        width: 30,
                        height: 40,
                        child: MetalPart(
                          states: {
                            ...states,
                            if (states.contains(WidgetState.dragged))
                              WidgetState.pressed,
                          },
                          paint: (cv, s, v) {
                            final face = m.frame(
                              cv,
                              stadium(Offset.zero & s),
                              2.4,
                              true,
                              focus: v.focus,
                            );
                            m.catalin(cv, face, c.neutral, v);
                          },
                          travel: (v) => 1.4 * v.press,
                          child: Center(
                            child: StreamlineIcon(
                              StreamlineIcons.dragHandle,
                              size: 18,
                              applyTextScaling: false,
                              color: c.onNeutral,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (reorder.index < reorder.count - 1)
              const StreamlineDivider(indent: 8, endIndent: 8),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

class _HeldRowPainter extends CustomPainter {
  _HeldRowPainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) =>
      m.flush(c, rr(Offset.zero & s, radius), PV.rest, lamp: 1);

  @override
  bool shouldRepaint(_HeldRowPainter old) => old.m != m || old.radius != radius;
}

/// An action behind a row of a [StreamlineSwipeActions].
///
/// {@category Lists}
typedef StreamlineSwipeAction = RawSwipeAction;

/// Opens, shuts and reads a [StreamlineSwipeActions].
///
/// {@category Lists}
typedef StreamlineSwipeActionsController = RawSwipeActionsController;

/// A row with actions behind it: swipe the row along its rail and catalin
/// keys seated in the rail come into view, a destructive one as the stop
/// key. A full swipe runs the outermost action. A screen reader offers the
/// actions as the row's own.
///
/// ```dart
/// StreamlineSwipeActions(
///   endActions: [
///     StreamlineSwipeAction(label: 'Archive', onPressed: archive),
///     StreamlineSwipeAction(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: StreamlineListTile(title: const Text('Porto, Friday')),
/// )
/// ```
///
/// {@category Lists}
class StreamlineSwipeActions extends StatelessWidget {
  /// [child] with actions behind it.
  const StreamlineSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = true,
    this.controller,
    this.onOpenChanged,
  });

  /// The row.
  final Widget child;

  /// Actions shown by a swipe toward the end edge.
  final List<StreamlineSwipeAction> startActions;

  /// Actions shown by a swipe toward the start edge.
  final List<StreamlineSwipeAction> endActions;

  /// Whether a full swipe runs the outermost action.
  final bool fullSwipe;

  /// Opens and shuts it.
  final StreamlineSwipeActionsController? controller;

  /// Called as the actions show or hide.
  final ValueChanged<bool>? onOpenChanged;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final words = theme.textTheme.small.copyWith(fontWeight: FontWeight.w600);
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      controller: controller,
      onOpenChanged: onOpenChanged,
      // As wide as the widest action's words at any text size, within a
      // floor and a ceiling; past the ceiling the words take two lines.
      actionExtent: _extent(context, words),
      actionBuilder: (context, action, details) {
        final stop = action.isDestructiveAction;
        final ink = stop ? c.stopLegend : c.onNeutral;
        final lead = action.leading;
        final style = words.copyWith(color: ink);
        // While the row is part way open the key is narrower than its
        // words: they show once they fit, the icon alone before that.
        final face = LayoutBuilder(
          builder: (context, box) {
            final room = box.maxWidth - 12;
            final open = details.reveal >= 1;
            final wordsFit =
                open ||
                action.labelWidget != null ||
                _width(context, action.label, style) <= room;
            final glyphFits =
                lead != null &&
                room >= MediaQuery.textScalerOf(context).scale(20);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (glyphFits)
                  IconTheme.merge(
                    data: IconThemeData(color: ink, size: 20),
                    child: lead,
                  ),
                if (glyphFits && wordsFit) const Gap(4),
                if (wordsFit)
                  action.labelWidget ??
                      Text(
                        action.label,
                        maxLines: open ? 2 : 1,
                        softWrap: open,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: style,
                      ),
              ],
            );
          },
        );
        return Padding(
          padding: const EdgeInsets.all(3),
          child: MetalPart(
            states: {...details.states, if (details.armed) WidgetState.pressed},
            paint: (cv, s, v) {
              final key = m.frame(
                cv,
                rr(Offset.zero & s, theme.shapes.row),
                2.6,
                true,
                focus: v.focus,
              );
              m.catalin(cv, key, stop ? c.stop : c.neutral, v);
            },
            travel: (v) => 1.6 * v.press,
            child: Center(child: face),
          ),
        );
      },
      child: child,
    );
  }

  static double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  double _extent(BuildContext context, TextStyle style) {
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final a in [...startActions, ...endActions]) {
      if (a.labelWidget == null) {
        widest = math.max(widest, _width(context, a.label, style));
      }
    }
    final floor = math.max(84.0, scaler.scale(14) * 5);
    return (widest + 30).clamp(floor, math.max(floor, scaler.scale(14) * 11));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length))
      ..add(IntProperty('endActions', endActions.length));
  }
}

/// A section's heading over a group of rows: its name engraved in small
/// capitals, with an optional action at its end.
///
/// ```dart
/// StreamlineSectionHeader(
///   title: 'Upcoming',
///   trailing: StreamlineLink(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Lists}
class StreamlineSectionHeader extends StatelessWidget {
  /// A heading named [title].
  const StreamlineSectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  /// The section's name.
  final String title;

  /// An action at its end, such as a [StreamlineLink].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final shown = theme.textTheme.caps(
      title,
      Localizations.maybeLocaleOf(context),
    );
    return Semantics(
      header: true,
      child: Padding(
        // On the edge of the panel under it, as a field's label is.
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                shown,
                semanticsLabel: shown == title ? null : title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.overline.copyWith(
                  color: theme.colors.inkSoft,
                ),
              ),
            ),
            if (trailing case final t?) ...[const Gap(12), t],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title));
  }
}

/// Rows grouped on one enamel panel in a chrome frame, an engraved groove
/// between each, with a [StreamlineSectionHeader] above and a note below.
///
/// ```dart
/// StreamlineListGroup(
///   header: const StreamlineSectionHeader(title: 'Seat'),
///   children: [
///     StreamlineListTile(title: const Text('Window'), onTap: pickWindow),
///     StreamlineListTile(title: const Text('Aisle'), onTap: pickAisle),
///   ],
/// )
/// ```
///
/// {@category Lists}
class StreamlineListGroup extends StatelessWidget {
  /// A group of [children] rows.
  const StreamlineListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
  });

  /// The rows, usually [StreamlineListTile]s.
  final List<Widget> children;

  /// Above the panel, usually a [StreamlineSectionHeader].
  final Widget? header;

  /// A note below the panel.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        InkPaint(
          painter: _GroupPainter(m, theme.shapes.card),
          child: StreamlineSeat(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, row) in children.indexed) ...[
                    if (i > 0)
                      const StreamlineDivider(indent: 12, endIndent: 12),
                    row,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (footer case final f?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.small.copyWith(
                color: theme.colors.inkSoft,
              ),
              child: f,
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('children', children.length));
  }
}

class _GroupPainter extends CustomPainter {
  _GroupPainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), 3);

  @override
  bool shouldRepaint(_GroupPainter old) => old.m != m || old.radius != radius;
}

/// A [StreamlineTree]'s nodes and which are open and selected.
typedef StreamlineTreeController<T extends Object> = RawTreeController<T>;

/// A tree view: each node a flush row on the panel, indented by its depth,
/// a chevron at its start that turns to open it, the selected row held in
/// like the current place of a rail. Arrows walk it, Right opens and Left
/// closes, Enter activates.
///
/// ```dart
/// final tree = StreamlineTreeController<String>(
///   roots: const ['Trips', 'Tickets'],
///   childrenOf: (n) => n == 'Trips' ? const ['Porto', 'Seville'] : const [],
/// );
///
/// StreamlineTree<String>(controller: tree, labelOf: (n) => n)
/// ```
///
/// {@category Lists}
class StreamlineTree<T extends Object> extends StatelessWidget {
  /// A tree view of [controller].
  const StreamlineTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
  });

  /// The nodes, and which are open and selected. The caller makes it, keeps
  /// it across rebuilds and disposes it.
  final StreamlineTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// A node's icon, usually a [StreamlineIcon]; null for none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// A row's Enter, or a press on a leaf.
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls the tree.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawTree<T>(
    controller: controller,
    labelOf: labelOf,
    onActivate: onActivate,
    semanticLabel: semanticLabel,
    rowBuilder: (context, item) => _TreeRow(
      item: item,
      label: labelOf(item.row.node),
      icon: iconOf?.call(item.row.node, expanded: item.expanded),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}

class _TreeRow<T extends Object> extends StatelessWidget {
  const _TreeRow({required this.item, required this.label, this.icon});

  final RawTreeItem<T> item;
  final String label;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final icon = this.icon;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: MetalPart(
        states: item.states,
        on: item.selected ? 1 : 0,
        onDuration: const Duration(milliseconds: 90),
        offDuration: const Duration(milliseconds: 200),
        onCurve: Curves.easeOutCubic,
        travel: (v) => v.press,
        paint: (cv, s, v) =>
            m.flush(cv, rr(Offset.zero & s, theme.shapes.row), v, latch: v.on),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: 4 + item.row.depth * 20.0,
            end: 12,
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 36,
                child: item.hasChildren
                    ? GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: item.toggle,
                        child: AnimatedRotation(
                          // Points to the end; turns down to open.
                          turns: item.expanded ? (rtl ? -0.25 : 0.25) : 0,
                          duration: reduce
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          child: Center(
                            child: StreamlineIcon(
                              StreamlineIcons.chevronEnd,
                              size: 18,
                              color: c.engraved,
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
              if (icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: c.inkSoft, size: 18),
                  child: icon,
                ),
                const Gap(10),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.body.copyWith(
                    color: c.ink,
                    fontWeight: item.selected
                        ? FontWeight.w600
                        : FontWeight.w400,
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
