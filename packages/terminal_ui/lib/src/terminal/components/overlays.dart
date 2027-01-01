/// Side sheets, action sheets, popovers, tooltips and menus.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/words.dart';
import '../primitives/menu_marks.dart';
import '../primitives/on_ink.dart';
import '../primitives/reveal.dart';
import '../primitives/type_ahead.dart';
import '../primitives/menu.dart';
import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import '../primitives/field_room.dart';
import 'dialog.dart';
import 'key_hint.dart';
import 'pane.dart';
import 'route_theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// A sheet at the side of the screen. Open one with [showTermSideSheet].
class TermSideSheet extends StatelessWidget {
  /// A sheet with [child].
  const TermSideSheet({
    super.key,
    this.title,
    required this.child,
    this.footer = const TermCloseHint(),
    this.style,
  });

  /// Its title.
  final Widget? title;

  /// Its content, which scrolls.
  final Widget child;

  /// The text in the bottom of the frame; it says "esc close" in the app's
  /// language if you give none.
  final Widget? footer;

  /// Its style, over [TermComponentThemes.sheet]. `sideColor` is the colour of
  /// the frame.
  ///
  /// Doesn't use `mouseCursor`. Also uses `shadows`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final lh = context.termGrid.lineHeight;
    final layered = TermStyle.layered([style, theme.components.sheet]);
    return TermPane(
      title: title,
      footer: termKeysShown(context) ? termResolveHint(context, footer) : null,
      raised: true,
      focused: true,
      style: layered,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(top: lh),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('title', title, defaultValue: null),
    );
  }
}

class _TermSideSheetRoute<T> extends RawSideSheetRoute<T> {
  _TermSideSheetRoute({
    required super.builder,
    super.edge,
    super.width,
    super.barrierBuilder,
    super.barrierLabel,
    super.semanticLabel,
    required TermMotion motion,
  }) : super(
         motion: RawMotion.spring(
           dampingRatio: motion.surface.dampingRatio,
           stiffness: motion.surface.stiffness,
         ),
       );

  // Terminal's surfaces come up where they stay: a very short fade on the
  // route's spring, no slide (a finger's drag still moves the pane with
  // it).
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

/// Opens the side sheet of [builder] at the [edge] of the screen, [cols] cells
/// wide. The result is the value it is closed with, or null.
///
/// ```dart
/// showTermSideSheet<void>(
///   context: context,
///   builder: (context) => const TermSideSheet(title: Text('run #1482'), child: RunDetails()),
/// );
/// ```
Future<T?> showTermSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  RawSheetEdge edge = RawSheetEdge.end,
  int cols = 44,
  String? semanticLabel,
  bool useRootNavigator = true,
}) {
  final grid = context.termGrid;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final dressed = termRouteTheme(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    _TermSideSheetRoute<T>(
      motion: context.termTheme.motion,
      edge: edge,
      width: grid.cols(cols),
      barrierBuilder: (context, animation) =>
          dressed(TermVeil(animation: animation)),
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      semanticLabel: semanticLabel,
      builder: (context, info) =>
          dressed(SafeArea(child: Builder(builder: builder))),
    ),
  );
}

/// An action of [showTermActionSheet].
@immutable
class TermSheetAction<T> {
  /// An action called [label].
  const TermSheetAction({
    required this.label,
    required this.value,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final Widget label;

  /// The result when it is chosen.
  final T value;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;
}

/// Shows a few actions at the bottom of the screen. The result is the value of
/// the chosen one, or null.
///
/// From [dialogFrom] wide they are in the middle of the window; null keeps them
/// at the bottom.
///
/// ```dart
/// final what = await showTermActionSheet<String>(
///   context: context,
///   title: Text('run #1482'),
///   actions: const [
///     TermSheetAction(label: Text('rerun'), value: 'rerun'),
///     TermSheetAction(label: Text('delete logs'), value: 'delete', isDestructiveAction: true),
///   ],
/// );
/// ```
/// [style] is that of the sheet, over [TermComponentThemes.sheet].
Future<T?> showTermActionSheet<T>({
  required BuildContext context,
  required List<TermSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  TermStyle? style,
  double? dialogFrom = 600,
}) => showTermSheet<T>(
  context: context,
  dialogFrom: dialogFrom,
  builder: (context) => TermActionSheet<T>(
    title: title,
    message: message,
    actions: actions,
    cancelLabel: cancelLabel,
    style: style,
  ),
);

/// The sheet that [showTermActionSheet] opens.
class TermActionSheet<T> extends StatelessWidget {
  /// A sheet with [actions].
  const TermActionSheet({
    super.key,
    required this.actions,
    this.title,
    this.message,
    this.cancelLabel,
    this.onSelected,
    this.style,
  });

  /// Called with the value of the chosen action, or with null for cancel; null
  /// closes the sheet with it.
  final ValueChanged<T?>? onSelected;

  /// The actions.
  final List<TermSheetAction<T>> actions;

  /// The title.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// The label of the last row; null takes [TermLocalizations.cancelLabel].
  final String? cancelLabel;

  /// Its style, over [TermComponentThemes.sheet]. The rows take
  /// [TermComponentThemes.menu].
  ///
  /// Also uses `shadows`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final lh = context.termGrid.lineHeight;
    void choose(T? value) {
      final take = onSelected;
      if (take != null) {
        take(value);
      } else {
        Navigator.of(context).pop(value);
      }
    }

    Widget row(Widget label, VoidCallback onPressed, {bool danger = false}) =>
        RawButton(
          onPressed: onPressed,
          semanticLabel: termTextOf(label),
          excludeSemantics: termTextOf(label) != null,
          mouseCursor: termMouseCursor([
            style,
            TermTheme.of(context).components.popover,
          ]),
          builder: (context, states, _) =>
              TermMenuRow(label: label, states: states, danger: danger),
        );
    return TermSheet(
      title: title,
      footer: Text(TermLocalizations.of(context).cancelKeyHint),
      style: style,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) ...[
            termLabel(context, message!, style: theme.dimStyle),
            SizedBox(height: lh),
          ],
          for (final a in actions)
            row(a.label, () => choose(a.value), danger: a.isDestructiveAction),
          SizedBox(height: lh / 2),
          row(
            Text(cancelLabel ?? TermLocalizations.of(context).cancelLabel),
            () => choose(null),
          ),
        ],
      ),
    );
  }
}

RawPopoverPlacement _placement(
  BuildContext context, {
  RawPopoverAlign align = RawPopoverAlign.start,
}) {
  final grid = context.termGrid;
  return RawPopoverPlacement(
    align: align,
    gap: 0,
    // Up to the window's edge, to stay in its button's columns.
    margin: 0,
    preferredExtent: grid.lines(6),
    matchAnchorWidth: false,
  );
}

Widget _surface(
  BuildContext context,
  RawPopoverInfo info, {
  required Widget child,
  required int cols,
  Widget? title,
  TermStyle? style,
}) {
  final theme = TermTheme.of(context);
  final grid = context.termGrid;
  final layered = TermStyle.layered([style, theme.components.popover]);
  return TermMenuReveal(
    info: info,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: grid.cols(cols)),
      child: TermPane(
        title: title,
        raised: true,
        focused: true,
        style: layered,
        child: RawScrollingBody(
          minChildHeight: termFieldRoom(context),
          child: child,
        ),
      ),
    ),
  );
}

/// A small frame that opens from a button, such as with details.
///
/// ```dart
/// TermPopover(
///   anchorBuilder: (context, anchor) =>
///       TermButton(label: Text('filters'), onPressed: anchor.toggle),
///   builder: (context) => const FilterForm(),
/// )
/// ```
class TermPopover extends StatelessWidget {
  /// A frame with what [builder] makes, which opens from [anchorBuilder].
  const TermPopover({
    super.key,
    required this.anchorBuilder,
    required this.builder,
    this.title,
    this.cols = 36,
    this.align = RawPopoverAlign.start,
    this.semanticLabel,
    this.style,
  });

  /// Builds the button that opens it; call the anchor's `toggle` when it is
  /// pressed.
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Builds what is in the frame.
  final WidgetBuilder builder;

  /// The title in the frame.
  final Widget? title;

  /// Its greatest width, in cells.
  final int cols;

  /// Which side of the button it is aligned with.
  final RawPopoverAlign align;

  /// The name for a screen reader; null reads the [title].
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.popover]. `sideColor` is the colour
  /// of the frame.
  ///
  /// Also uses `shadows`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: context.termTheme.motion.reveal.dampingRatio,
      stiffness: context.termTheme.motion.reveal.stiffness,
    ),
    placement: _placement(context, align: align),
    semanticLabel: semanticLabel ?? termTextOf(title),
    anchorBuilder: (context, anchor) =>
        _AnchorOpen(open: anchor.isOpen, child: anchorBuilder(context, anchor)),
    overlayBuilder: (context, info) => termOnPage(
      context,
      (context) => _surface(
        context,
        info,
        cols: cols,
        title: title,
        style: style,
        child: Builder(builder: builder),
      ),
    ),
  );
}

/// A small frame that opens while a mouse is over something, such as about a
/// person.
///
/// It also opens by a long press and by the focus. To open it by a tap too,
/// call `open` of your [controller].
///
/// ```dart
/// TermHoverCard(
///   builder: (context) => const Text('4f2a91c fix the cache key'),
///   child: TermLink(label: Text('4f2a91c'), onPressed: openCommit),
/// )
/// ```
class TermHoverCard extends StatelessWidget {
  /// A frame about [child].
  const TermHoverCard({
    super.key,
    required this.child,
    required this.builder,
    this.title,
    this.cols = 36,
    this.controller,
    this.style,
  });

  /// What it is about.
  final Widget child;

  /// Builds what is in the frame.
  final WidgetBuilder builder;

  /// The title in the frame.
  final Widget? title;

  /// Its greatest width, in cells.
  final int cols;

  /// Opens and closes it from your code; null creates one.
  final MenuController? controller;

  /// Its style, over [TermComponentThemes.popover]. `sideColor` is the colour
  /// of the frame.
  ///
  /// Also uses `shadows`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: context.termTheme.motion.reveal.dampingRatio,
      stiffness: context.termTheme.motion.reveal.stiffness,
    ),
    controller: controller,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placement(context),
    semanticLabel: termTextOf(title),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => termOnPage(
      context,
      (context) => _surface(
        context,
        info,
        cols: cols,
        title: title,
        style: style,
        child: Builder(builder: builder),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MenuController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
  }
}

/// A small text about a control, shown by a mouse over it, a long press or the
/// focus.
///
/// ```dart
/// TermTooltip(message: 'rerun (r)', child: TermIconButton(glyph: Text('r'), semanticLabel: 'rerun', onPressed: rerun))
/// ```
class TermTooltip extends StatelessWidget {
  /// Explains [child] with [message].
  const TermTooltip({
    super.key,
    required this.message,
    required this.child,
    this.content,
    this.style,
  });

  /// The text; a screen reader reads it too.
  final String message;

  /// What is shown in place of [message], such as a shortcut with a text.
  final Widget? content;

  /// The control.
  final Widget child;

  /// Its style, over [TermComponentThemes.tooltip].
  ///
  /// Doesn't use `sideColor` and `mouseCursor`. Also uses `iconSize`.
  final TermStyle? style;

  /// How long a mouse is over [child] before the text is shown.
  static const Duration _hoverDelay = Duration(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty && content == null) return child;
    // Over the menu or the popover its control opened, no tip: a press by a
    // screen reader, or by the web's semantics, brings no pointer down to
    // stop the tip a resting pointer asked for.
    final covered = _AnchorOpen.of(context);
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.tooltip], const {});
    final spring = RawMotionPolicy.of(context)
        .effects(dampingRatio: 1, stiffness: 1600);
    // The tip comes and goes on its own spring. RawTooltip's animation says
    // only whether it shows: at once when it shows, and while it hides, as
    // long as the spring takes to close from open, so the tip stays until
    // it has closed.
    final closing = _settleTime(spring);
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        // On the line above, the words a cell in from the screen's edges.
        placement: RawPopoverPlacement(
          side: RawPopoverSide.above,
          gap: 0,
          margin: grid.cellWidth,
          preferredExtent: grid.lineHeight,
          matchAnchorWidth: false,
        ),
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: _hoverDelay,
          animationStyle: AnimationStyle(
            duration: Duration.zero,
            reverseDuration: closing,
          ),
          positionDelegate: positionDelegate,
          ignorePointer: content == null,
          tooltipBuilder: (context, shown) => ExcludeSemantics(
            child: _TipPresence(
              shown: covered ? kAlwaysDismissedAnimation : shown,
              spring: spring,
              builder: (context, presence) => TermReveal(
                presence: presence,
                above:
                    (RawTooltipPlacement.sideOf(context) ??
                        RawPopoverSide.above) ==
                    RawPopoverSide.above,
                child: RawTooltipContent(
                  animation: shown,
                  child: termBackground(
                    own,
                    own.backgroundColor ?? theme.foreground,
                    Padding(
                      padding:
                          own.padding(Directionality.of(context)) ??
                          EdgeInsets.symmetric(horizontal: grid.cellWidth),
                      child: termSized(
                        own,
                        alignment: AlignmentDirectional.center,
                        SizedBox(
                          height: termSizes(own) ? null : grid.lineHeight,
                          child: Center(
                            widthFactor: 1,
                            heightFactor: termSizes(own) ? 1 : null,
                            child: termLabel(
                              context,
                              content ?? Text(message),
                              maxLines: 1,
                              style: theme.textStyle
                                  .merge(own.textStyle)
                                  .copyWith(
                                    color:
                                        own.foregroundColor ?? theme.background,
                                  ),
                              iconSize: own.iconSize,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  // How long [spring] takes to close the tip from open: until its
  // simulation is done, to the millisecond above.
  static Duration _settleTime(SpringDescription spring) {
    final closing = rawSpringSimulation(spring, from: 1, to: 0);
    var ms = 1;
    while (ms < 5000 && !closing.isDone(ms / 1000)) {
      ms++;
    }
    return Duration(milliseconds: ms);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

// A tip's presence, 0 to 1, on [spring]: toward 1 while [shown] runs
// forward or has completed, toward 0 while it runs back.
// Tells the controls round which a [TermMenu] or a [TermPopover] stands that
// it is open, so a [TermTooltip] there shows nothing over it.
class _AnchorOpen extends InheritedWidget {
  const _AnchorOpen({required this.open, required super.child});

  final bool open;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AnchorOpen>()?.open ?? false;

  @override
  bool updateShouldNotify(_AnchorOpen oldWidget) => open != oldWidget.open;
}

class _TipPresence extends StatefulWidget {
  const _TipPresence({
    required this.shown,
    required this.spring,
    required this.builder,
  });

  final Animation<double> shown;
  final SpringDescription spring;
  final Widget Function(BuildContext context, Animation<double> presence)
  builder;

  @override
  State<_TipPresence> createState() => _TipPresenceState();
}

class _TipPresenceState extends State<_TipPresence>
    with SingleTickerProviderStateMixin {
  // Bounded: a tip's presence is a reveal, 0 to 1.
  late final AnimationController _presence = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _presence.addStatusListener(_settled);
    widget.shown.addStatusListener(_follow);
    _follow(widget.shown.status);
  }

  @override
  void didUpdateWidget(_TipPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shown != widget.shown) {
      oldWidget.shown.removeStatusListener(_follow);
      widget.shown.addStatusListener(_follow);
      _follow(widget.shown.status);
    }
  }

  @override
  void dispose() {
    widget.shown.removeStatusListener(_follow);
    _presence.dispose();
    super.dispose();
  }

  void _follow(AnimationStatus status) {
    final target = status.isForwardOrCompleted ? 1.0 : 0.0;
    if (_presence.value == target && !_presence.isAnimating) return;
    _presence.springTo(target, widget.spring);
  }

  // The spring started or came to rest: whether the tip is gone may change.
  void _settled(AnimationStatus status) {
    if (mounted) setState(() {});
  }

  // A hiding tip is gone once its spring has closed it, as ui_core's tooltip
  // took it away then. RawTooltip's own animation can run on (it lasts as
  // long as a close from fully open), and the tip would stay in place,
  // unseen, where a pointer could bring it back.
  bool get _gone =>
      !widget.shown.isForwardOrCompleted &&
      !_presence.isAnimating &&
      _presence.value == 0;

  @override
  Widget build(BuildContext context) =>
      _gone ? const SizedBox.shrink() : widget.builder(context, _presence);
}

/// An entry of a [TermMenu].
@immutable
class TermMenuItem {
  /// An entry called [label].
  const TermMenuItem({
    required this.label,
    required this.onPressed,
    this.leading,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final Widget label;

  /// Whether it is the chosen one; null for an entry that isn't a choice. Where
  /// one entry is a choice, set all of them.
  final bool? checked;

  /// The icon before its label.
  final Widget? leading;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// A shortcut that is shown at its end. It only shows it: set it up yourself.
  final String? shortcut;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;
}

/// A menu that opens from a button.
///
/// ```dart
/// TermMenu(
///   anchorBuilder: (context, anchor) =>
///       TermIconButton(glyph: Text('⋯'), semanticLabel: 'more', onPressed: anchor.toggle),
///   items: [TermMenuItem(label: Text('rerun'), shortcut: 'r', onPressed: rerun)],
/// )
/// ```
class TermMenu extends StatelessWidget {
  /// A menu with [items], which opens from [anchorBuilder].
  const TermMenu({
    super.key,
    required this.anchorBuilder,
    required this.items,
    this.cols = 28,
    this.align = RawPopoverAlign.start,
    this.semanticLabel,
    this.style,
  });

  /// Builds the button that opens it; call the anchor's `toggle` when it is
  /// pressed.
  final RawOverlayAnchorBuilder anchorBuilder;

  /// The entries.
  final List<TermMenuItem> items;

  /// Its width, in cells.
  final int cols;

  /// Which side of the button it is aligned with.
  final RawPopoverAlign align;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.menu]. `backgroundColor` is that of
  /// the highlighted row.
  ///
  /// Also uses `iconSize` and `shadows`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final layered = TermStyle.layered([
      style,
      TermTheme.of(context).components.menu,
    ]);
    TermMenuMarks.watchInput();
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: context.termTheme.motion.reveal.dampingRatio,
        stiffness: context.termTheme.motion.reveal.stiffness,
      ),
      placement: _placement(context, align: align),
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      anchorBuilder: (context, anchor) => _AnchorOpen(
        open: anchor.isOpen,
        child: anchorBuilder(context, anchor),
      ),
      overlayBuilder: (context, info) => termOnPage(
        context,
        (context) => TermMenuReveal(
          info: info,
          child: SizedBox(
            width: grid.cols(cols),
            child: TermPane(
              raised: true,
              focused: true,
              // An app's outline, line and shadows for the menu; its rows
              // take the rest.
              style: termSurfaceOf(layered),
              // A cell inside the frame each side, so a lit row's bar stands
              // clear of the frame's sides as of its top and bottom lines.
              padding: context.termGrid.cells(1),
              // A letter takes the keys to the next item it starts; one row
              // current, shown once the keys or the pointer move.
              child: TermTypeAhead(
                child: TermMenuMarks(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final item in items)
                          RawButton(
                            onPressed: item.onPressed == null
                                ? null
                                : () {
                                    info.close();
                                    item.onPressed!();
                                  },
                            semanticLabel: termTextOf(item.label),
                            excludeSemantics: termTextOf(item.label) != null,
                            checked: item.checked,
                            mouseCursor: termMouseCursor([
                              style,
                              TermTheme.of(context).components.menu,
                            ], enabled: item.onPressed != null),
                            builder: (context, states, _) => TermMenuRow(
                              label: item.label,
                              checked: item.checked,
                              leading: item.leading,
                              states: states,
                              trailing: termKeysShown(context)
                                  ? item.shortcut
                                  : null,
                              danger: item.isDestructiveAction,
                              style: style,
                            ),
                          ),
                      ],
                    ),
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
