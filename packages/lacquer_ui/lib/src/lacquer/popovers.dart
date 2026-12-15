/// Lacquer's floating surfaces anchored to a part: a menu under a key, a
/// context menu at the pointer, a popover, a hover card and a tooltip, each
/// a small lacquer panel with a brass hairline border.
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

/// One item of a [LacquerMenu], a [LacquerContextMenu] or a menu bar's menu.
@immutable
class LacquerMenuItem {
  /// An item named [label] that does [onPressed]; null shows it off.
  const LacquerMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final Widget label;

  /// What it does; null shows it off.
  final VoidCallback? onPressed;

  /// Its glyph, before the text.
  final Widget? icon;

  /// Its keys, as the reader's keyboard writes them (⌘D), after the text.
  final String? shortcut;

  /// Whether it destroys something: its text in the danger text colour.
  final bool isDestructiveAction;

  @override
  String toString() => 'LacquerMenuItem($label)';
}

/// The narrowest and widest a key's menu stands.
const double _menuMinWidth = 160;
const double _menuMaxWidth = 320;

/// A menu that floats under the key [builder] makes: a lacquer panel, its
/// items as rows that light under the pointer and the keys. Down on the key
/// opens it; the arrows walk it; Escape closes it.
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
  /// A menu of [items] under [builder]'s key.
  const LacquerMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// What it holds.
  final List<LacquerMenuItem> items;

  /// The key that opens it: given the toggle and whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Whether it lines up with the key's end rather than its start.
  final bool alignEnd;

  /// Overrides, over [LacquerThemeData.menuStyle] (which every menu reads, a
  /// select's, a menu bar's and a command palette's too): for the panel `fill`,
  /// `side`, `shape`, `borderRadius`, `corners` and `shadows`; for each row, at
  /// its states, `foreground`, `iconColor`, `textStyle`, `padding` and
  /// `minimumSize`.
  ///
  /// Also `iconSize` its glyphs; `depth` its shadow (1 the design, 0 none); and
  /// `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// A key's menu as a column of rows on the panel: the first item takes the
/// keys as it opens, but no row lights until the keys or the pointer move.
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
                  builder: (context, states, _) => LacquerMenuRow(
                    label: item.label,
                    style: widget.style,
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

/// A menu at the pointer: a right click, a long press, or the keyboard's
/// menu key on [child] floats [items] there on a lacquer panel.
///
/// ```dart
/// LacquerContextMenu(
///   items: [LacquerMenuItem(label: const Text('Mark as read'), onPressed: () {})],
///   child: const Text('Mrs Dalloway'),
/// )
/// ```
class LacquerContextMenu extends StatelessWidget {
  /// [items] for a menu at the pointer over [child].
  const LacquerContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.style,
  });

  /// What it holds.
  final List<LacquerMenuItem> items;

  /// What it is the menu of.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// What a screen reader calls the region the menu opens over, for a
  /// [child] of several parts each heard inside it; null: the words of the
  /// parts in it. Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether [child] and the menu's "Show menu" are heard as one node, the
  /// child's words and actions with the menu's: for a child that is one
  /// thing (a message, a file's tile). False by default.
  final bool mergeSemantics;

  /// Overrides, over [LacquerThemeData.menuStyle], as [LacquerMenu.style] reads
  /// them.
  ///
  /// Also `iconSize` its glyphs; `depth` its shadow (1 the design, 0 none); and
  /// `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// A lacquer panel holding [child], [width] wide, its text in the body text colour.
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

/// A popover: a lacquer panel floating beside the key [builder] makes,
/// holding [content]; a tap beside it or Escape closes it.
///
/// ```dart
/// LacquerPopover(
///   builder: (context, toggle, open) =>
///       LacquerButton(onPressed: toggle, child: const Text('Streak')),
///   content: (context, close) => const Text('Twelve days running'),
/// )
/// ```
class LacquerPopover extends StatelessWidget {
  /// A popover of [content] beside [builder]'s key.
  const LacquerPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// The key that opens it: given the toggle and whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What it holds, given a way to close it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Which side of the key it floats on.
  final RawPopoverSide side;

  /// Its width.
  final double width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.popoverStyle]: `fill`, `side`, `shape`,
  /// `borderRadius`, `corners` and `shadows` its panel, `padding` round what it
  /// holds, `foreground` and `textStyle` its text.
  ///
  /// Also `depth` its shadow (1 the design, 0 none); and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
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
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A hover card: a lacquer panel that floats under [child] while the
/// pointer rests on it (or the keys are on it), holding [content].
///
/// ```dart
/// LacquerHoverCard(
///   content: (context) => const Text('Virginia Woolf, 1882–1941'),
///   child: LacquerLink(const Text('Woolf'), onPressed: () {}),
/// )
/// ```
class LacquerHoverCard extends StatelessWidget {
  /// A card of [content] over [child].
  const LacquerHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// What it is the card of.
  final Widget child;

  /// What it holds.
  final WidgetBuilder content;

  /// Its width.
  final double width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.hoverCardStyle], as
  /// [LacquerPopover.style] reads them.
  ///
  /// Also `depth` its shadow (1 the design, 0 none); and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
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

/// A tooltip: a small raised lacquer plate with [message], floating above
/// [child] once the pointer rests on it, or on a long press. One shows at a
/// time; Escape hides it. Where no overlay stands over it (a toast's key,
/// over the app's navigator) it shows nothing and names [child] for a
/// screen reader alone.
///
/// As Material's tooltip, it hides when its control takes a press (a click,
/// or Enter or Space on the focused control) and stays hidden until the
/// pointer or the focus leaves the control; and it never stands over the
/// surface its control opened: a [LacquerMenu]'s or a [LacquerPopover]'s key
/// keeps its tip hidden while the surface is open.
///
/// ```dart
/// LacquerTooltip(message: 'Pages read today', child: const Text('42'))
/// ```
class LacquerTooltip extends StatelessWidget {
  /// A tooltip saying [message] (or [richMessage]) over [child].
  const LacquerTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  });

  /// What it says.
  final String? message;

  /// What it says in spans of their own styles, in place of [message]; a
  /// screen reader hears its plain text.
  final InlineSpan? richMessage;

  /// What it is the tooltip of.
  final Widget child;

  /// Overrides, over [LacquerThemeData.tooltipStyle]: `fill` the plate, `side`
  /// its border, `shape`, `borderRadius` or `corners` its outline, `shadows` its
  /// depth, `padding` round the text, `foreground` and `textStyle` the text.
  ///
  /// Also `depth` its shadow (1 the design, 0 none); and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final message = richMessage?.toPlainText() ?? this.message ?? '';
    if (Overlay.maybeOf(context) == null) {
      return MergeSemantics(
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
      // One node with the control: a screen reader hears the control and its
      // tip together.
      builder: (context, positionDelegate) => MergeSemantics(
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
            tooltipBuilder: (context, shown) => hidden
                ? const SizedBox.shrink()
                : _TipPresence(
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

/// The tip's presence: to 1 on an effects spring while [shown] says it
/// shows, back to 0 as it goes (Reduce Motion honoured), from wherever it
/// was.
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

/// The tip arriving as Lacquer's menus do: it fades in and settles the last
/// few pixels toward its control. A screen reader hears the text as the
/// control's tooltip, so the tip itself is left out.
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

/// The tip: raised lacquer with a brass hairline border, its text in the
/// secondary type.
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
        decoration: ShapeDecoration(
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
