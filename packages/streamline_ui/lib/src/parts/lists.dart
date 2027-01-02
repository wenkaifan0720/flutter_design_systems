import 'dart:math' as math;

import 'package:flutter/foundation.dart';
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

/// A row of a list, with a title and widgets before and after it. A [selected]
/// one stays down, tinted in the accent colour.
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
  /// A row with [title].
  const StreamlineListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.focusNode,
    this.style,
  });

  /// The main text of the row.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// A widget before the text, as a [StreamlineSocket].
  final Widget? leading;

  /// A widget after the text, as a value or a switch. It moves below the text
  /// when the title has too little space beside it.
  final Widget? trailing;

  /// Called when the row is pressed; null for a row that can't be.
  final VoidCallback? onTap;

  /// Whether the row is the chosen one.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [StreamlineThemeData.listRowStyle]. Uses `backgroundColor`
  /// for the tint of a chosen one, `foregroundColor`, `textStyle`,
  /// `borderRadius`, `padding`, `minimumSize` for the height, `mouseCursor` and
  /// its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).listRowStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final layers = [style, theme.listRowStyle];
    final look = RawStyleOf(layers, const {});
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: heightOf(context, look, 58)),
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            theme.density.padding(
              const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            ),
        child: Row(
          children: [
            if (leading != null) ...[
              AppContent.orWords(leading!),
              const Gap(14),
            ],
            Expanded(
              child: RawBesideOrUnder(
                spacing: 12,
                underSpacing: 4,
                end: trailing == null
                    ? null
                    : IconTheme.merge(
                        data: IconThemeData(color: c.inkSoft, size: 20),
                        child: AppContent.orWords(trailing!),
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
                        // small type's soft ink is too faint on it in light
                        // mode; the subtitle takes the ink, as the title does.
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
      focusNode: focusNode,
      mouseCursor: cursorOf(layers),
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
          // current place takes its ink: apart from the rows round it in
          // light and dark mode.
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

/// An icon in a small round recess, for the start of a list row.
///
/// {@category Lists}
class StreamlineSocket extends StatelessWidget {
  /// A recess with [icon].
  const StreamlineSocket(this.icon, {super.key, this.color});

  /// The icon, usually a [StreamlineIcon].
  final Widget icon;

  /// The icon's colour; null uses the text colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return SizedBox.square(
      dimension: 38,
      child: StreamlinePaint(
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
      m.seat(c, m.end(Offset.zero & s), depth: 0.45);

  @override
  bool shouldRepaint(_SocketPainter old) => old.m != m;
}

/// A line between rows or sections.
///
/// {@category Lists}
class StreamlineDivider extends StatelessWidget {
  /// A line that begins [indent] after the start and ends [endIndent] before
  /// the end.
  const StreamlineDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  });

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// Its style, over [StreamlineThemeData.dividerStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).dividerStyle,
  ], _build);

  Widget _build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
    child: SizedBox(
      height: 2,
      width: double.infinity,
      child: StreamlinePaint(painter: _GroovePainter(Metal.of(context))),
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

/// A list whose rows can be moved. Drag a row by the handle at its end, or
/// anywhere after a long press. With the focus on the handle, Alt and the arrow
/// keys move it, and a screen reader offers it as an action.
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
  /// A list of [items].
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
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// The name of an item, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a row; null shows its name.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// A key for each item; null uses the item itself.
  final Object Function(T item)? keyOf;

  /// Whether a long press anywhere on a row lifts it.
  final bool longPressToDrag;

  /// Whether the list is only as high as its rows.
  final bool shrinkWrap;

  /// The scroll controller.
  final ScrollController? controller;

  /// Its style, over [StreamlineThemeData.reorderableListStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).reorderableListStyle,
  ], _build);

  Widget _build(BuildContext context) {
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
      // The row taken up is a plate which slides along the rail over the others,
      // the lamp behind it lit: no lift, no shadow.
      proxyDecorator: (child, index, animation) => StreamlinePaint(
        painter: _HeldRowPainter(m, theme.shapes.row),
        child: _HeldRow(child: child),
      ),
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
                          switch (itemBuilder?.call(context, item)) {
                            final own? => AppContent.orWords(own),
                            null => null,
                          } ??
                          Text(
                            labelOf(item),
                            style: theme.textTheme.body.copyWith(color: c.ink),
                          ),
                    ),
                    const Gap(8),
                    reorder.buildHandle(
                      (context, states, _) => _Handle(states: states),
                    ),
                  ],
                ),
              ),
            ),
            if (reorder.index < reorder.count - 1) const _RowLine(),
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

// A row's handle: at rest its dots alone, so a list of rows stays a list; its
// catalin key comes under the pointer, a finger or the focus.
class _Handle extends StatelessWidget {
  const _Handle({required this.states});

  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.theme.colors;
    final held = states.contains(WidgetState.dragged);
    final shown =
        held ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.focused);
    return SizedBox(
      width: 30,
      height: 40,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: shown ? 1 : 0),
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : m.theme.motion.release,
        curve: Curves.easeOut,
        builder: (context, there, _) => MetalPart(
          states: {...states, if (held) WidgetState.pressed},
          paint: (cv, s, v) {
            if (there == 0) return;
            if (there < 1) {
              cv.saveLayer(
                (Offset.zero & s).inflate(4),
                Paint()..color = Color.fromRGBO(0, 0, 0, there),
              );
            }
            final face = m.frame(
              cv,
              m.end(Offset.zero & s),
              2.4,
              true,
              focus: v.focus,
            );
            m.catalin(cv, face, c.neutral, v);
            if (there < 1) cv.restore();
          },
          travel: (v) => 1.4 * v.press,
          child: Center(
            child: StreamlineIcon(
              StreamlineIcons.dragHandle,
              size: 18,
              applyTextScaling: false,
              color: Color.lerp(c.inkSoft, c.onNeutral, there),
            ),
          ),
        ),
      ),
    );
  }
}

// The row that is taken up.
class _HeldRow extends InheritedWidget {
  const _HeldRow({required super.child});

  @override
  bool updateShouldNotify(_HeldRow old) => false;
}

// The line under a row. It stays behind as the row is taken up.
class _RowLine extends StatelessWidget {
  const _RowLine();

  @override
  Widget build(BuildContext context) => Visibility.maintain(
    visible: context.dependOnInheritedWidgetOfExactType<_HeldRow>() == null,
    child: const StreamlineDivider(indent: 8, endIndent: 8),
  );
}

class _HeldRowPainter extends CustomPainter {
  _HeldRowPainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, radius);
    c.rrect(r, Ink(m.enamel));
    m.flush(c, r, PV.rest, lamp: 1);
  }

  @override
  bool shouldRepaint(_HeldRowPainter old) => old.m != m || old.radius != radius;
}

/// An action behind a row of a [StreamlineSwipeActions].
///
/// {@category Lists}
typedef StreamlineSwipeAction = RawSwipeAction;

/// Opens and closes a [StreamlineSwipeActions] and tells whether it is open.
///
/// {@category Lists}
typedef StreamlineSwipeActionsController = RawSwipeActionsController;

/// A row with actions behind it, which a swipe shows. A swipe all the way does
/// the outermost one. A screen reader offers them as actions of the row.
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
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions that a swipe toward the end shows.
  final List<StreamlineSwipeAction> startActions;

  /// The actions that a swipe toward the start shows.
  final List<StreamlineSwipeAction> endActions;

  /// Whether a swipe all the way does the outermost action.
  final bool fullSwipe;

  /// Opens and closes it.
  final StreamlineSwipeActionsController? controller;

  /// Called when the actions show or hide.
  final ValueChanged<bool>? onOpenChanged;

  /// Its style, over [StreamlineThemeData.swipeActionsStyle]. Uses
  /// `backgroundColor` and `foregroundColor` for the buttons, `textStyle` and
  /// its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).swipeActionsStyle],
    _build,
    ground: DressedGround.cast,
  );

  Widget _build(BuildContext context) {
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
      child: AppContent(child: child),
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

/// The heading of a section, in small capitals, with an optional action at its
/// end.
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
  /// A heading with [title].
  const StreamlineSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The heading.
  final String title;

  /// A widget at its end, as a [StreamlineLink].
  final Widget? trailing;

  /// Its style, over [StreamlineThemeData.sectionHeaderStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).sectionHeaderStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final shown = theme.textTheme.caps(
      title,
      Localizations.maybeLocaleOf(context),
    );
    return RawContentsHeading(
      label: title,
      includeSemantics: false,
      child: Semantics(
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
              if (trailing case final t?) ...[
                const Gap(12),
                AppContent.orWords(t),
              ],
            ],
          ),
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

/// Rows on one card with lines between them, with a heading above and a note
/// below.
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
  /// A group of [children].
  const StreamlineListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows, usually [StreamlineListTile]s.
  final List<Widget> children;

  /// What stands above the card, usually a [StreamlineSectionHeader].
  final Widget? header;

  /// A note below the card.
  final Widget? footer;

  /// Its style, over [StreamlineThemeData.listGroupStyle]. Uses
  /// `backgroundColor` for the surface, `foregroundColor`, `textStyle`,
  /// `borderRadius` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).listGroupStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    // Its header and its footer stand on the page, not on the plate.
    final page = pageThemeOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header case final h?) AppContent(child: h),
        StreamlinePaint(
          painter: _GroupPainter(m, theme.shapes.card),
          child: StreamlineSeat(
            child: Padding(
              padding: m.rimRoom(3) + const EdgeInsets.all(6),
              child: AppContent.partWords(
                context,
                RawStyleOf([style, theme.listGroupStyle], const {}),
                Column(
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
        ),
        if (footer case final f?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DefaultTextStyle.merge(
              style: page.textTheme.small.copyWith(color: page.colors.inkSoft),
              child: AppContent(child: f),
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

/// The nodes of a [StreamlineTree], and which are open and selected.
typedef StreamlineTreeController<T extends Object> = RawTreeController<T>;

/// A tree: rows that open to show the rows inside them. The arrow keys move
/// through it, right opens a row and left closes it, and Enter calls
/// [onActivate].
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
  /// A tree of the nodes of [controller].
  const StreamlineTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, and which are open and selected. You create it, keep it between
  /// builds and dispose it.
  final StreamlineTreeController<T> controller;

  /// The label of a node.
  final String Function(T node) labelOf;

  /// The icon of a node, usually a [StreamlineIcon]; null for none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when a row without others inside is pressed, and with Enter on any
  /// row.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.treeViewStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).treeViewStyle,
  ], _build);

  Widget _build(BuildContext context) => RawTree<T>(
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
    final reduce = rawReduceMotionOf(context);
    final icon = this.icon;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: theme.density.height(44, least: 24),
      ),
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
