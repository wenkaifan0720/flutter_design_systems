/// Sketch's floating paper anchored to a part: a menu under a key, a menu
/// at the pointer, a popover, a hover card and a tooltip, each a sheet of
/// paper with a darker pencil drawn round it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/menu.dart';
import 'pencil.dart';
import 'theme.dart';

/// One item of a [SketchMenu], a [SketchContextMenu] or a
/// [SketchMenuBar]'s menu.
@immutable
class SketchMenuItem {
  /// An item named [label] that does [onPressed]; null shows it off.
  const SketchMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its words.
  final String label;

  /// What it does; null shows it off.
  final VoidCallback? onPressed;

  /// Its glyph, before the words.
  final IconData? icon;

  /// Its keys, as the reader's keyboard writes them (⌘D), after the words.
  final String? shortcut;

  /// Whether it destroys something: its words in the danger ink.
  final bool isDestructiveAction;

  @override
  String toString() => 'SketchMenuItem($label)';
}

/// A menu that floats under the key [builder] makes: a sheet of paper, its
/// items as rows washed under the pointer and the keys. Down on the key
/// opens it; the arrows walk it; Escape closes it.
///
/// ```dart
/// SketchMenu(items: [SketchMenuItem(label: 'Rename', onPressed: rename)], builder: (context, toggle, open) => SketchIconButton(icon: const Icon(LucideIcons.ellipsis), semanticLabel: 'More', onPressed: toggle))
/// ```
class SketchMenu extends StatelessWidget {
  /// A menu of [items] under [builder]'s key.
  const SketchMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
  });

  /// What it holds.
  final List<SketchMenuItem> items;

  /// The key that opens it: given the toggle and whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Whether it lines up with the key's end rather than its start.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => RawPopover(
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: SketchSpacing.tight + 2,
      margin: SketchSpacing.small,
      matchAnchorWidth: false,
    ),
    dampingRatio: SketchMotion.panel.dampingRatio,
    stiffness: SketchMotion.panel.stiffness,
    anchorBuilder: (context, anchor) => _AnchorOpen(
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
    overlayBuilder: (context, info) => SketchPanelReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: sketchMenuMinWidth,
          maxWidth: sketchMenuMaxWidth,
        ),
        child: IntrinsicWidth(
          child: SketchPanel(
            maxHeight: info.maxSize.height.clamp(120.0, 360.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, item) in items.indexed)
                  RawButton(
                    onPressed: item.onPressed == null
                        ? null
                        : () {
                            info.close();
                            item.onPressed!();
                          },
                    autofocus:
                        i == items.indexWhere((x) => x.onPressed != null),
                    semanticLabel: item.label,
                    excludeSemantics: true,
                    builder: (context, states, _) => SketchMenuRow(
                      label: item.label,
                      enabled: item.onPressed != null,
                      isDestructiveAction: item.isDestructiveAction,
                      leading: item.icon == null ? null : Icon(item.icon),
                      trailing: item.shortcut == null
                          ? null
                          : Text(item.shortcut!),
                      focused: states.contains(WidgetState.focused),
                      lit:
                          states.contains(WidgetState.focused) ||
                          states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed),
                    ),
                  ),
              ],
            ),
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
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'end'));
  }
}

/// A menu at the pointer: a right click, a long press or the keyboard's
/// menu key on [child] floats [items] there on a sheet of paper.
///
/// ```dart
/// SketchContextMenu(items: [SketchMenuItem(label: 'Mark as read', onPressed: markRead)], child: const Text('The Salt Orchard'))
/// ```
class SketchContextMenu extends StatelessWidget {
  /// [items] for a menu at the pointer over [child].
  const SketchContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
  });

  /// What it holds.
  final List<SketchMenuItem> items;

  /// What it is the menu of.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    semanticLabel: semanticLabel,
    dampingRatio: SketchMotion.panel.dampingRatio,
    stiffness: SketchMotion.panel.stiffness,
    menuChildren: [
      for (final item in items)
        RawMenuEntry(
          label: item.label,
          onPressed: item.onPressed,
          shortcut: item.shortcut,
          isDestructiveAction: item.isDestructiveAction,
          data: item,
        ),
    ],
    itemBuilder: (context, entry, level, states) =>
        sketchMenuEntryRow(entry, states),
    surfaceBuilder: (context, info, rows) => SketchPanelReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: sketchMenuMinWidth,
          maxWidth: sketchMenuMaxWidth,
        ),
        child: IntrinsicWidth(
          child: SketchPanel(
            maxHeight: info.maxSize.height.clamp(120.0, 420.0),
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
    properties.add(IntProperty('items', items.length));
  }
}

/// A menu entry's row, for ui_core's menus.
Widget sketchMenuEntryRow(RawMenuEntry entry, Set<WidgetState> states) {
  final item = entry.data is SketchMenuItem
      ? entry.data! as SketchMenuItem
      : null;
  return SketchMenuRow(
    label: entry.label,
    enabled: entry.enabled,
    leading: item?.icon == null ? null : Icon(item!.icon),
    trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
    selected: entry.checked ?? false,
    isDestructiveAction: entry.isDestructiveAction,
    focused: states.contains(WidgetState.focused),
    lit:
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed),
  );
}

// A sheet of paper holding [child], [width] wide, its words in print.
class _Card extends StatelessWidget {
  const _Card({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return SizedBox(
      width: width,
      child: SketchPanel(
        padding: const EdgeInsets.all(SketchSpacing.regular),
        child: DefaultTextStyle(
          style: theme.textTheme.body.copyWith(color: theme.colors.ink),
          child: child,
        ),
      ),
    );
  }
}

/// A popover: a sheet of paper floating beside the key [builder] makes,
/// holding [content]; a tap beside it or Escape closes it.
///
/// ```dart
/// SketchPopover(builder: (context, toggle, open) => SketchButton(onPressed: toggle, child: const Text('Streak')), content: (context, close) => const Text('Nine days running'))
/// ```
class SketchPopover extends StatelessWidget {
  /// A popover of [content] beside [builder]'s key.
  const SketchPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.width = 280,
    this.semanticLabel,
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

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      side: side,
      gap: SketchSpacing.tight + 2,
      margin: SketchSpacing.small,
      matchAnchorWidth: false,
    ),
    dampingRatio: SketchMotion.panel.dampingRatio,
    stiffness: SketchMotion.panel.stiffness,
    anchorBuilder: (context, anchor) => _AnchorOpen(
      open: anchor.isOpen,
      child: builder(context, anchor.toggle, anchor.isOpen),
    ),
    overlayBuilder: (context, info) => SketchPanelReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: _Card(
        width: width,
        child: Builder(builder: (context) => content(context, info.close)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawPopoverSide>('side', side))
      ..add(DoubleProperty('width', width));
  }
}

/// A hover card: a sheet of paper that floats under [child] while the
/// pointer rests on it (or the keys are on it), holding [content].
///
/// ```dart
/// SketchHoverCard(content: (context) => const Text('Mira Okafor, b. 1979'), child: SketchLink('Mira Okafor', onPressed: openAuthor))
/// ```
class SketchHoverCard extends StatelessWidget {
  /// A card of [content] over [child].
  const SketchHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 280,
    this.semanticLabel,
  });

  /// What it is the card of.
  final Widget child;

  /// What it holds.
  final WidgetBuilder content;

  /// Its width.
  final double width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    semanticLabel: semanticLabel,
    placement: const RawPopoverPlacement(
      gap: SketchSpacing.tight + 2,
      margin: SketchSpacing.small,
      matchAnchorWidth: false,
    ),
    dampingRatio: SketchMotion.panel.dampingRatio,
    stiffness: SketchMotion.panel.stiffness,
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => SketchPanelReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: _Card(
        width: width,
        child: Builder(builder: content),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A tooltip: a small note in print on raised paper, floating above
/// [child] once the pointer rests on it, or on a long press. Escape hides
/// it. Where no overlay stands over it, it names [child] for a screen
/// reader alone.
///
/// As Material's tooltip, it hides when its control takes a press (a click,
/// or Enter or Space on the focused control) and stays hidden until the
/// pointer or the focus leaves the control; and it never stands over the
/// surface its control opened: a [SketchMenu]'s or a [SketchPopover]'s key
/// keeps its note hidden while the surface is open.
///
/// ```dart
/// SketchTooltip(message: 'Pages read today', child: const Text('42'))
/// ```
class SketchTooltip extends StatelessWidget {
  /// A tooltip saying [message] over [child].
  const SketchTooltip({super.key, required this.message, required this.child});

  /// What it says.
  final String message;

  /// What it is the tooltip of.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Overlay.maybeOf(context) == null) {
      return MergeSemantics(
        child: Semantics(tooltip: message, child: child),
      );
    }
    final theme = SketchTheme.of(context);
    return RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 6,
        margin: SketchSpacing.small,
        matchAnchorWidth: false,
      ),
      builder: (context, positionDelegate) => MergeSemantics(
        child: _TipGuard(
          builder: (context, hidden) => RawTooltip(
            semanticsTooltip: message,
            hoverDelay: const Duration(milliseconds: 500),
            dismissDelay: const Duration(milliseconds: 80),
            positionDelegate: positionDelegate,
            tooltipBuilder: (context, animation) => hidden
                ? const SizedBox.shrink()
                : FadeTransition(
                    opacity: animation,
                    child: ExcludeSemantics(
                      child: SketchTheme(
                        data: theme,
                        child: _Tip(message: message),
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
    properties.add(StringProperty('message', message));
  }
}

// Whether the surface a menu's or a popover's key opened is open, for a
// tooltip round the key: its note stays hidden while it is.
class _AnchorOpen extends InheritedWidget {
  const _AnchorOpen({required this.open, required super.child});

  final bool open;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AnchorOpen>()?.open ?? false;

  @override
  bool updateShouldNotify(_AnchorOpen oldWidget) => open != oldWidget.open;
}

// Hides a tooltip whose control took a press, until the pointer or the focus
// leaves it, and while the surface its control opened is open: a hover that
// comes back over the key (a menu's opening moves what lies under a resting
// pointer) shows no note over the menu.
class _TipGuard extends StatefulWidget {
  const _TipGuard({required this.builder});

  final Widget Function(BuildContext context, bool hidden) builder;

  @override
  State<_TipGuard> createState() => _TipGuardState();
}

class _TipGuardState extends State<_TipGuard> {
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
    final hidden = _pressed || _AnchorOpen.of(context);
    if (hidden && !_hidden) {
      // A note already up goes as the press lands or the surface opens.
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

class _Tip extends StatelessWidget {
  const _Tip({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: SketchFrame(
        seed: sketchSeed('tip$message'),
        ink: SketchInk(
          fill: c.raised,
          edge: c.inkMuted,
          stroke: 1.2,
          wobbleScale: 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SketchSpacing.medium,
            vertical: SketchSpacing.tight + 2,
          ),
          child: Text(
            message,
            style: theme.textTheme.bodySmall.copyWith(color: c.ink),
          ),
        ),
      ),
    );
  }
}
