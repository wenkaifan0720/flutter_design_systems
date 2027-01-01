/// Menus, context menus, popovers, hover cards and tooltips.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'keep_in_view.dart';
import 'plate.dart';
import 'type_ahead.dart';
import 'text_field.dart';
import 'theme.dart';

/// An action in a menu.
@immutable
class LacquerMenuItem {
  /// An item labelled [label].
  const LacquerMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final Widget label;

  /// Whether it is the option in use, which shows a check mark; null when it
  /// isn't an option.
  final bool? checked;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// Its keyboard shortcut as a text, such as "⌘D". It only shows it: your app
  /// handles the keys.
  final String? shortcut;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;

  @override
  String toString() => 'LacquerMenuItem($label)';
}

/// The least and the largest width of a menu.
const double _menuMinWidth = 160;
const double _menuMaxWidth = 320;

/// A menu of actions that opens from a button. [builder] builds the button.
///
/// ```dart
/// LacquerMenu(
///   items: [LacquerMenuItem(label: const Text('Rename'), onPressed: () {})],
///   builder: (context, toggle, open) => LacquerIconButton(
///     icon: const Icon(LucideIcons.ellipsis),
///     semanticLabel: 'More',
///     onPressed: toggle,
///   ),
/// )
/// ```
class LacquerMenu extends StatelessWidget {
  /// A menu with [items].
  const LacquerMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// The items.
  final List<LacquerMenuItem> items;

  /// Builds the button. It gets a function that opens and closes the menu, and
  /// whether the menu is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the menu starts from the end of the button instead of its start.
  final bool alignEnd;

  /// Its style, over [LacquerThemeData.menuStyle].
  ///
  /// Also uses `iconColor`, `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
      stiffness: LacquerMotion.of(context).panelSpring.stiffness,
    ),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: LacquerSpacing.tight + 2,
      margin: LacquerSpacing.small,
      matchAnchorWidth: false,
    ),
    // A tooltip round the key stays hidden while the menu is open.
    anchorBuilder: (context, anchor) => _LacquerAnchorOpen(
      open: anchor.isOpen,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent ||
              event.logicalKey != LogicalKeyboardKey.arrowDown ||
              anchor.isOpen) {
            return KeyEventResult.ignored;
          }
          anchor.open();
          return KeyEventResult.handled;
        },
        child: builder(context, anchor.toggle, anchor.isOpen),
      ),
    ),
    overlayBuilder: (context, info) => LacquerMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      // As wide as its widest row, within a menu's measures: a key's menu is
      // not as wide as the window.
      child: ConstrainedBox(
        constraints: lacquerConstraints(
          RawStyleOf([style, LacquerTheme.of(context).menuStyle], const {}),
          minWidth: _menuMinWidth,
          maxWidth: _menuMaxWidth,
        ),
        child: IntrinsicWidth(
          child: _MenuList(
            items: items,
            style: style,
            maxHeight: info.maxSize.height.clamp(120.0, 360.0),
            onChosen: (i) {
              info.close();
              items[i].onPressed?.call();
            },
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'end'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// The rows of a menu. The first one that can be chosen takes the focus, but
/// isn't highlighted until a key or the pointer moves.
class _MenuList extends StatefulWidget {
  const _MenuList({
    required this.items,
    required this.maxHeight,
    required this.onChosen,
    this.style,
  });

  final List<LacquerMenuItem> items;
  final LacquerStyle? style;
  final double maxHeight;
  final ValueChanged<int> onChosen;

  @override
  State<_MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<_MenuList> {
  late final List<FocusNode> _nodes = [
    for (final item in widget.items)
      FocusNode(debugLabel: lacquerTextOf(item.label)),
  ];

  late final int _first = widget.items.indexWhere((i) => i.onPressed != null);

  int? _lit;

  late bool _quiet = _first >= 0;

  @override
  void initState() {
    super.initState();
    lacquerKeepInView(_nodes);
    for (final (i, node) in _nodes.indexed) {
      node.addListener(() {
        if (!node.hasPrimaryFocus) return;
        if (_quiet) {
          _quiet = false;
          if (i == _first) return;
        }
        if (_lit != i) setState(() => _lit = i);
      });
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return LacquerMenuPanel(
      maxHeight: widget.maxHeight,
      style: widget.style,
      child: LacquerTypeAhead(
        labels: [for (final item in items) lacquerTextOf(item.label) ?? ''],
        nodes: [
          for (final (i, item) in items.indexed)
            item.onPressed != null ? _nodes[i] : null,
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              MouseRegion(
                onEnter: item.onPressed != null
                    ? (_) {
                        if (_lit != i) setState(() => _lit = i);
                        _nodes[i].requestFocus();
                      }
                    : null,
                child: RawButton(
                  onPressed: item.onPressed == null
                      ? null
                      : () => widget.onChosen(i),
                  focusNode: _nodes[i],
                  autofocus: i == _first,
                  semanticLabel: lacquerTextOf(item.label),
                  excludeSemantics: lacquerTextOf(item.label) != null,
                  checked: item.checked,
                  builder: (context, states, _) => LacquerMenuRow(
                    label: item.label,
                    style: widget.style,
                    chosen: item.checked ?? false,
                    enabled: item.onPressed != null,
                    isDestructiveAction: item.isDestructiveAction,
                    leading: item.icon,
                    trailing: item.shortcut == null
                        ? null
                        : Text(item.shortcut!),
                    highlighted:
                        item.onPressed != null &&
                        (_lit == i || states.contains(WidgetState.pressed)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A menu for [child] that opens with a right click, a long press or the menu
/// key.
///
/// Not everybody finds it, so put its actions in another place too.
///
/// ```dart
/// LacquerContextMenu(
///   items: [LacquerMenuItem(label: const Text('Mark as read'), onPressed: () {})],
///   child: const Text('Mrs Dalloway'),
/// )
/// ```
class LacquerContextMenu extends StatelessWidget {
  /// A menu with [items] for [child].
  const LacquerContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.style,
  });

  /// The items.
  final List<LacquerMenuItem> items;

  /// What the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The name for a screen reader of a [child] that holds several things; null
  /// uses the text in it. Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether a screen reader gets [child] and its menu as one item. Set it for
  /// a child that is a single thing, such as a message.
  final bool mergeSemantics;

  /// Its style, over [LacquerThemeData.menuStyle].
  ///
  /// Also uses `iconColor`, `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    motion: RawMotion.spring(
      dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
      stiffness: LacquerMotion.of(context).panelSpring.stiffness,
    ),
    semanticLabel: semanticLabel,
    regionLabel: regionLabel,
    mergeSemantics: mergeSemantics,
    menuChildren: [
      for (final item in items)
        RawMenuEntry(
          label: lacquerTextOf(item.label) ?? '',
          onPressed: item.onPressed,
          shortcut: item.shortcut,
          checked: item.checked,
          isDestructiveAction: item.isDestructiveAction,
          data: item,
        ),
    ],
    itemBuilder: (context, entry, level, states) {
      final item = entry.data as LacquerMenuItem?;
      return LacquerMenuRow(
        label: item?.label ?? Text(entry.label),
        style: style,
        enabled: entry.onPressed != null,
        chosen: entry.checked ?? false,
        leading: item?.icon,
        trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
        isDestructiveAction: entry.isDestructiveAction,
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed),
      );
    },
    surfaceBuilder: (context, info, rows) => LacquerMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: ConstrainedBox(
        constraints: lacquerConstraints(
          RawStyleOf([style, LacquerTheme.of(context).menuStyle], const {}),
          minWidth: _menuMinWidth,
          maxWidth: _menuMaxWidth,
        ),
        child: IntrinsicWidth(
          child: LacquerMenuPanel(
            maxHeight: info.maxSize.height.clamp(120.0, 420.0),
            style: style,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
      ),
    ),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifTrue: 'one node with its child',
        ),
      );
    properties
      ..add(IntProperty('items', items.length))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A panel with [child], for a popover or a hover card.
class _Card extends StatelessWidget {
  const _Card({required this.width, required this.child, this.style});

  final double width;
  final Widget child;
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final layered = RawStyleOf([style], const {});
    return ConstrainedBox(
      constraints: lacquerConstraints(
        layered,
        minWidth: width,
        maxWidth: width,
      ),
      child: LacquerMenuPanel(
        style: style,
        menu: false,
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(LacquerSpacing.medium),
          child: DefaultTextStyle(
            style: theme.textTheme.body
                .copyWith(color: layered.foregroundColor ?? theme.colors.text)
                .merge(layered.textStyle),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A panel with a few controls or some text, which opens from a button. A press
/// outside or Escape closes it.
///
/// [builder] builds the button and [content] what is in the panel.
///
/// ```dart
/// LacquerPopover(
///   builder: (context, toggle, open) =>
///       LacquerButton(onPressed: toggle, child: const Text('Streak')),
///   content: (context, close) => const Text('Twelve days running'),
/// )
/// ```
class LacquerPopover extends StatelessWidget {
  /// A popover with [content].
  const LacquerPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.width = 280,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// Builds the button. It gets a function that opens and closes the popover,
  /// and whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// Builds the content. It gets a function that closes the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The side of the button it opens on, when there is room.
  final RawPopoverSide side;

  /// Its width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it lines up with the button's end, as for one at the end of a
  /// page.
  final bool alignEnd;

  /// Its style, over [LacquerThemeData.popoverStyle].
  ///
  /// Doesn't use `iconSize`. Also uses `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
      stiffness: LacquerMotion.of(context).panelSpring.stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      side: side,
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: LacquerSpacing.tight + 2,
      margin: LacquerSpacing.small,
      matchAnchorWidth: false,
    ),
    // A tooltip round the key stays hidden while the popover is open.
    anchorBuilder: (context, anchor) => _LacquerAnchorOpen(
      open: anchor.isOpen,
      child: builder(context, anchor.toggle, anchor.isOpen),
    ),
    overlayBuilder: (context, info) => LacquerMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: _Card(
        width: width,
        style: lacquerStyleOver(style, LacquerTheme.of(context).popoverStyle),
        child: Builder(builder: (context) => content(context, info.close)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawPopoverSide>('side', side))
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows more about [child] while the pointer is on it or it has the keyboard's
/// focus, such as a card about a person.
///
/// It never opens for touch, so show what is important in another place too.
///
/// ```dart
/// LacquerHoverCard(
///   content: (context) => const Text('Virginia Woolf, 1882–1941'),
///   child: LacquerLink(const Text('Woolf'), onPressed: () {}),
/// )
/// ```
class LacquerHoverCard extends StatelessWidget {
  /// A card for [child].
  const LacquerHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// The widget that the card is about.
  final Widget child;

  /// Builds the content.
  final WidgetBuilder content;

  /// Its width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.hoverCardStyle].
  ///
  /// Doesn't use `iconSize`. Also uses `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
      stiffness: LacquerMotion.of(context).panelSpring.stiffness,
    ),
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    semanticLabel: semanticLabel,
    placement: const RawPopoverPlacement(
      gap: LacquerSpacing.tight + 2,
      margin: LacquerSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => LacquerMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: _Card(
        width: width,
        style: lacquerStyleOver(style, LacquerTheme.of(context).hoverCardStyle),
        child: Builder(builder: content),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A short text about a control, shown when the pointer stays on it, on a long
/// press, or when it gets the keyboard's focus.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// LacquerTooltip(message: 'Pages read today', child: const Text('42'))
/// ```
class LacquerTooltip extends StatelessWidget {
  /// A tooltip for [child], with [message] or [richMessage].
  const LacquerTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  });

  /// What it says.
  final String? message;

  /// The text in more than one style, in place of [message]. A screen reader
  /// reads it as plain text.
  final InlineSpan? richMessage;

  /// The control.
  final Widget child;

  /// Its style, over [LacquerThemeData.tooltipStyle].
  ///
  /// Doesn't use `iconSize`. Also uses `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final message = richMessage?.toPlainText() ?? this.message ?? '';
    if (Overlay.maybeOf(context) == null) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: message, child: child),
      );
    }
    return RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 6,
        margin: LacquerSpacing.small,
        matchAnchorWidth: false,
      ),
      builder: (context, positionDelegate) => RawTooltipSemantics(
        child: _LacquerTipGuard(
          builder: (context, hidden) => RawTooltip(
            semanticsTooltip: message,
            // While the key's surface is open or a press is down, no hover
            // brings the tip and one already up goes at once: an open tip,
            // even an unseen one, takes the Escape meant for the surface.
            hoverDelay: hidden ? _tipNever : const Duration(milliseconds: 500),
            dismissDelay: const Duration(milliseconds: 80),
            // The tip arrives and goes on a spring of its own (_TipPresence):
            // the tooltip's animation says only whether it shows, and keeps the
            // tip up while the spring takes it away.
            animationStyle: AnimationStyle(
              duration: Duration.zero,
              reverseDuration: hidden
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
            ),
            positionDelegate: positionDelegate,
            ignorePointer: richMessage == null,
            tooltipBuilder: (context, shown) => ExcludeSemantics(
              child: hidden
                  ? const SizedBox.shrink()
                  : RawTooltipContent(
                      animation: shown,
                      child: _TipPresence(
                        shown: shown,
                        builder: (context, presence) => _TipReveal(
                          presence: presence,
                          above:
                              (RawTooltipPlacement.sideOf(context) ??
                                  RawPopoverSide.above) ==
                              RawPopoverSide.above,
                          child: _Tip(
                            message: message,
                            rich: richMessage,
                            style: lacquerStyleOver(
                              style,
                              LacquerTheme.of(context).tooltipStyle,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            child: RawTooltipFocusTrigger(child: child),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<InlineSpan>(
          'richMessage',
          richMessage,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// A hover delay no pointer waits out.
const Duration _tipNever = Duration(days: 1);

// Whether the surface a menu's or a popover's key opened is open, for a
// tooltip round the key: its tip stays hidden while it is.
class _LacquerAnchorOpen extends InheritedWidget {
  const _LacquerAnchorOpen({required this.open, required super.child});

  final bool open;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LacquerAnchorOpen>()?.open ??
      false;

  @override
  bool updateShouldNotify(_LacquerAnchorOpen oldWidget) =>
      open != oldWidget.open;
}

// Hides a tooltip whose control took a press, until the pointer or the focus
// leaves it, and while the surface its control opened is open: a hover that
// comes back over the key (a menu's opening moves what lies under a resting
// pointer) shows no tip over the menu.
class _LacquerTipGuard extends StatefulWidget {
  const _LacquerTipGuard({required this.builder});

  final Widget Function(BuildContext context, bool hidden) builder;

  @override
  State<_LacquerTipGuard> createState() => _LacquerTipGuardState();
}

class _LacquerTipGuardState extends State<_LacquerTipGuard> {
  // A press since the pointer or the focus came.
  bool _pressed = false;
  bool _hidden = false;
  bool _listening = false;

  void _press() {
    if (_pressed) return;
    setState(() => _pressed = true);
  }

  void _release() {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  KeyEventResult _earlyKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      _press();
    }
    return KeyEventResult.ignored;
  }

  void _focusChanged(bool focused) {
    if (focused && !_listening) {
      _listening = true;
      FocusManager.instance.addEarlyKeyEventHandler(_earlyKey);
    } else if (!focused) {
      _stopListening();
      _release();
    }
  }

  void _stopListening() {
    if (!_listening) return;
    _listening = false;
    FocusManager.instance.removeEarlyKeyEventHandler(_earlyKey);
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hidden = _pressed || _LacquerAnchorOpen.of(context);
    if (hidden && !_hidden) {
      // A tip already up goes as the press lands or the surface opens.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _hidden) RawTooltip.dismissAllToolTips();
      });
    }
    _hidden = hidden;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focusChanged,
      child: MouseRegion(
        opaque: false,
        onExit: (_) => _release(),
        child: Listener(
          onPointerDown: (event) {
            if (event.kind == PointerDeviceKind.mouse) _press();
          },
          child: widget.builder(context, hidden),
        ),
      ),
    );
  }
}

/// Fades a tooltip in and out, as [shown] says.
class _TipPresence extends StatefulWidget {
  const _TipPresence({required this.shown, required this.builder});

  final Animation<double> shown;
  final Widget Function(BuildContext context, Animation<double> presence)
  builder;

  @override
  State<_TipPresence> createState() => _TipPresenceState();
}

class _TipPresenceState extends State<_TipPresence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _presence = AnimationController(vsync: this);
  bool? _showing;

  @override
  void initState() {
    super.initState();
    widget.shown.addStatusListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_showing == null) _follow(widget.shown.status);
  }

  @override
  void didUpdateWidget(_TipPresence old) {
    super.didUpdateWidget(old);
    if (old.shown != widget.shown) {
      old.shown.removeStatusListener(_follow);
      widget.shown.addStatusListener(_follow);
      _follow(widget.shown.status);
    }
  }

  void _follow(AnimationStatus status) {
    final showing = status.isForwardOrCompleted;
    if (showing == _showing) return;
    _showing = showing;
    _presence.springTo(
      showing ? 1 : 0,
      RawMotionPolicy.of(context).effects(dampingRatio: 1, stiffness: 1600),
    );
  }

  @override
  void dispose() {
    widget.shown.removeStatusListener(_follow);
    _presence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _presence);
}

/// Shows a tooltip with [presence]. A screen reader skips it, because the
/// control has the text already.
class _TipReveal extends StatelessWidget {
  const _TipReveal({
    required this.presence,
    required this.above,
    required this.child,
  });

  final Animation<double> presence;
  final bool above;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    child: ExcludeSemantics(child: child),
    builder: (context, child) {
      final t = presence.value.clamp(0.0, 1.0);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * (above ? 4 : -4)),
          child: child,
        ),
      );
    },
  );
}

/// The panel of a tooltip.
class _Tip extends StatelessWidget {
  const _Tip({required this.message, this.rich, this.style});

  final String message;
  final InlineSpan? rich;
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
    final words = theme.textTheme.secondary
        .copyWith(color: layered.foregroundColor ?? c.text)
        .merge(layered.textStyle);
    return ConstrainedBox(
      constraints: lacquerConstraints(layered, maxWidth: 260),
      child: DecoratedBox(
        decoration: RawShapeDecoration(
          color: layered.backgroundColor ?? c.raised,
          shape: lacquerShape(
            theme,
            RawCorner.small,
            side: BorderSide(
              color: Color.lerp(c.line, c.metal, 0.45)!,
              width: theme.stroke,
            ),
            styleSide: layered.side,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          ),
          shadows: lacquerShadows(layered, [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ]),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: LacquerSpacing.medium,
                vertical: LacquerSpacing.small - 2,
              ),
          child: rich == null
              ? Text(message, style: words)
              : Text.rich(rich!, style: words),
        ),
      ),
    );
  }
}
