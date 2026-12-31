/// Sketch's menus, popovers, hover cards and tooltips.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/words.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'theme.dart';

/// An action in a menu.
///
/// {@category Overlays}
@immutable
class SketchMenuItem {
  /// An action with [label].
  const SketchMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final String label;

  /// Whether it is checked, with a tick at its end; null for an action that is
  /// no choice.
  final bool? checked;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show at the end, such as "⌘D". The menu doesn't
  /// listen for it.
  final String? shortcut;

  /// Whether it destroys something. Its label is then red.
  final bool isDestructiveAction;

  @override
  String toString() => 'SketchMenuItem($label)';
}

/// A menu that opens below a button. [builder] makes the button, which calls
/// `toggle`.
///
/// The down arrow key opens it too. The arrow keys move through the items, and
/// Escape closes it.
///
/// ```dart
/// SketchMenu(items: [SketchMenuItem(label: 'Rename', onPressed: rename)], builder: (context, toggle, open) => SketchIconButton(icon: const SketchIcon(SketchIcons.ellipsis), semanticLabel: 'More', onPressed: toggle))
/// ```
///
/// {@category Overlays}
class SketchMenu extends StatelessWidget {
  /// A menu with [items].
  const SketchMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// The items, in order.
  final List<SketchMenuItem> items;

  /// Builds the button, with a function that opens and closes the menu and
  /// whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the menu is at the end of the button instead of its start.
  final bool alignEnd;

  // The item the keys start on: the choice in force, else the first that can
  // be chosen.
  int get _first {
    final chosen = items.indexWhere(
      (x) => x.onPressed != null && (x.checked ?? false),
    );
    return chosen < 0 ? items.indexWhere((x) => x.onPressed != null) : chosen;
  }

  /// The style; it overrides [SketchThemeData.menuStyle]. `overlayColor`,
  /// `foregroundColor`, `textStyle`, `iconColor`, `iconSize`, `padding` and
  /// `mouseCursor` are for the items, in each state.
  ///
  /// Doesn't use `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final menu = [style, SketchTheme.of(context).menuStyle];
    final panel = RawStyleOf(menu, const {});
    final spring = sketchSpring(panel) ?? SketchMotion.of(context).panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: SketchSpacing.tight + 2,
        margin: SketchSpacing.small,
        matchAnchorWidth: false,
      ),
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
          constraints: sketchConstraints(
            panel,
            minWidth: sketchMenuMinWidth,
            maxWidth: sketchMenuMaxWidth,
          ),
          child: IntrinsicWidth(
            child: SketchPanel(
              style: panel,
              maxHeight: sketchMenuHeight(panel, info.maxSize.height),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, item) in items.indexed)
                    RawButton(
                      mouseCursor: sketchCursor(menu),
                      onPressed: item.onPressed == null
                          ? null
                          : () {
                              info.close();
                              item.onPressed!();
                            },
                      autofocus: i == _first,
                      checked: item.checked,
                      semanticLabel: item.label,
                      excludeSemantics: true,
                      builder: (context, states, _) => SketchMenuRow(
                        styles: menu,
                        label: item.label,
                        enabled: item.onPressed != null,
                        isDestructiveAction: item.isDestructiveAction,
                        selected: item.checked ?? false,
                        leading: item.icon == null
                            ? null
                            : sketchIconSlot(item.icon!),
                        trailing: item.shortcut == null
                            ? null
                            : Text(item.shortcut!),
                        focused: states.contains(WidgetState.focused),
                        highlighted:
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
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'end'));
  }
}

/// A menu for [child], opened at the pointer by a right click, a long press or
/// the menu key.
///
/// ```dart
/// SketchContextMenu(items: [SketchMenuItem(label: 'Mark as read', onPressed: markRead)], child: const Text('The Salt Orchard'))
/// ```
///
/// {@category Overlays}
class SketchContextMenu extends StatelessWidget {
  /// A menu of [items] for [child].
  const SketchContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.style,
  });

  /// The items, in order.
  final List<SketchMenuItem> items;

  /// The widget the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The name for a screen reader of a [child] that holds several things; null
  /// uses the text in it. Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether a screen reader gets [child] and its menu as one item. Set it for
  /// a child that is a single thing, such as a message.
  final bool mergeSemantics;

  /// The style; it overrides [SketchThemeData.menuStyle]. `overlayColor`,
  /// `foregroundColor`, `textStyle`, `iconColor`, `iconSize` and `padding` are
  /// for the items, in each state.
  ///
  /// Doesn't use `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final menu = [style, SketchTheme.of(context).menuStyle];
    final panel = RawStyleOf(menu, const {});
    final spring = sketchSpring(panel) ?? SketchMotion.of(context).panelSpring;
    return RawContextMenu(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      semanticLabel: semanticLabel,
      regionLabel: regionLabel,
      mergeSemantics: mergeSemantics,
      menuChildren: [
        for (final item in items)
          RawMenuEntry(
            label: item.label,
            onPressed: item.onPressed,
            shortcut: item.shortcut,
            checked: item.checked,
            isDestructiveAction: item.isDestructiveAction,
            data: item,
          ),
      ],
      itemBuilder: (context, entry, level, states) =>
          sketchMenuEntryRow(entry, states, styles: menu),
      surfaceBuilder: (context, info, rows) => SketchPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: sketchConstraints(
            panel,
            minWidth: sketchMenuMinWidth,
            maxWidth: sketchMenuMaxWidth,
          ),
          child: IntrinsicWidth(
            child: SketchPanel(
              style: panel,
              maxHeight: sketchMenuHeight(panel, info.maxSize.height, 420),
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
  }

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
    properties.add(IntProperty('items', items.length));
  }
}

// A sheet of paper holding [child], [width] wide (the style's, else 280),
// its words in print.
class _Card extends StatelessWidget {
  const _Card({required this.width, required this.style, required this.child});

  final double? width;
  final RawStyleOf style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return SizedBox(
      width: width ?? style.fixedSize?.width ?? 280,
      child: SketchPanel(
        style: style,
        padding: sketchPadding(
          style,
          context,
          const EdgeInsets.all(SketchSpacing.regular),
        ),
        child: RawScrollingBody(
          childMayScroll: true,
          minChildHeight: sketchFieldRoom(context),
          child: DefaultTextStyle(
            style: theme.textTheme.body
                .merge(style.textStyle)
                .copyWith(color: style.foregroundColor ?? theme.colors.text),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A small panel with [content] that opens beside a button. [builder] makes the
/// button, which calls `toggle`. Escape or a press outside closes it.
///
/// ```dart
/// SketchPopover(builder: (context, toggle, open) => SketchButton(onPressed: toggle, child: const Text('Streak')), content: (context, close) => const Text('Nine days running'))
/// ```
///
/// {@category Overlays}
class SketchPopover extends StatelessWidget {
  /// A popover that opens from the button of [builder].
  const SketchPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.alignEnd = false,
    this.width,
    this.semanticLabel,
    this.style,
  });

  /// Builds the button, with a function that opens and closes the panel and
  /// whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// Builds the content, with a function that closes the panel.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The side of the button where it opens; the opposite one when there is no
  /// space.
  final RawPopoverSide side;

  /// Whether the panel is at the end of the button instead of its start.
  final bool alignEnd;

  /// The width; null uses the style's, or else 280.
  final double? width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.popoverStyle]. `overlayColor`
  /// does nothing.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final sheet = RawStyleOf([
      style,
      SketchTheme.of(context).popoverStyle,
    ], const {});
    final spring = sketchSpring(sheet) ?? SketchMotion.of(context).panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        side: side,
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: SketchSpacing.tight + 2,
        margin: SketchSpacing.small,
        matchAnchorWidth: false,
      ),
      anchorBuilder: (context, anchor) => _AnchorOpen(
        open: anchor.isOpen,
        child: builder(context, anchor.toggle, anchor.isOpen),
      ),
      overlayBuilder: (context, info) => SketchPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: _Card(
          width: width,
          style: sheet,
          child: Builder(builder: (context) => content(context, info.close)),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawPopoverSide>('side', side))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'end'))
      ..add(DoubleProperty('width', width));
  }
}

/// A small panel with [content] that opens while the pointer rests on [child].
/// The keyboard focus and a long press open it too.
///
/// ```dart
/// SketchHoverCard(content: (context) => const Text('Mira Okafor, b. 1979'), child: SketchLink(const Text('Mira Okafor'), onPressed: openAuthor))
/// ```
///
/// {@category Overlays}
class SketchHoverCard extends StatelessWidget {
  /// A hover card for [child].
  const SketchHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width,
    this.semanticLabel,
    this.style,
  });

  /// The widget that opens it.
  final Widget child;

  /// Builds the content.
  final WidgetBuilder content;

  /// The width; null uses the style's, or else 280.
  final double? width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.popoverStyle]. `overlayColor`
  /// does nothing.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final sheet = RawStyleOf([
      style,
      SketchTheme.of(context).popoverStyle,
    ], const {});
    final spring = sketchSpring(sheet) ?? SketchMotion.of(context).panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      semanticLabel: semanticLabel,
      placement: const RawPopoverPlacement(
        gap: SketchSpacing.tight + 2,
        margin: SketchSpacing.small,
        matchAnchorWidth: false,
      ),
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) => SketchPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: _Card(
          width: width,
          style: sheet,
          child: Builder(builder: content),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A tooltip: a short text above [child] when the pointer rests on it, when it
/// gets the keyboard focus, or on a long press. Escape and a press on [child]
/// hide it.
///
/// It needs an [Overlay] above it; without one, only a screen reader gets the
/// text.
///
/// ```dart
/// SketchTooltip(message: 'Pages read today', child: const Text('42'))
/// ```
///
/// {@category Overlays}
class SketchTooltip extends StatelessWidget {
  /// A tooltip for [child] with [message].
  const SketchTooltip({
    super.key,
    required this.message,
    required this.child,
    this.content,
    this.style,
  });

  /// The text, which a screen reader reads too.
  final String message;

  /// A widget to show in place of [message], such as a text with a keyboard
  /// shortcut. A screen reader still reads [message].
  final Widget? content;

  /// The widget it explains.
  final Widget child;

  /// The style; it overrides [SketchThemeData.tooltipStyle]. A tooltip is at
  /// most 260 wide by default. `overlayColor` and `motion` do nothing.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    if (Overlay.maybeOf(context) == null) {
      return RawTooltipSemantics(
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
      builder: (context, positionDelegate) => RawTooltipSemantics(
        child: _TipGuard(
          builder: (context, hidden) => RawTooltip(
            semanticsTooltip: message,
            hoverDelay: const Duration(milliseconds: 500),
            dismissDelay: const Duration(milliseconds: 80),
            positionDelegate: positionDelegate,
            ignorePointer: content == null,
            tooltipBuilder: (context, animation) => hidden
                ? const SizedBox.shrink()
                : FadeTransition(
                    opacity: animation,
                    child: ExcludeSemantics(
                      child: SketchTheme(
                        data: theme,
                        child: _Tip(
                          message: message,
                          content: content,
                          style: RawStyleOf([
                            style,
                            theme.tooltipStyle,
                          ], const {}),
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
  const _Tip({
    required this.message,
    required this.content,
    required this.style,
  });

  final String message;
  final Widget? content;
  final RawStyleOf style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return ConstrainedBox(
      constraints: sketchConstraints(style, maxWidth: 260),
      child: SketchFrame(
        seed: sketchSeed('tip$message'),
        decoration: sketchDecoration(
          theme,
          style,
          SketchDecoration(
            fill: c.raised,
            edge: c.textMuted,
            stroke: 1.2,
            wobbleScale: 0.8,
          ),
          corners: const RawCorners.all(RawCorner.small),
          size: const Size(160, 32),
        ),
        child: Padding(
          padding: sketchPadding(
            style,
            context,
            const EdgeInsets.symmetric(
              horizontal: SketchSpacing.medium,
              vertical: SketchSpacing.tight + 2,
            ),
          ),
          child: sketchSlotText(
            content ?? Text(message),
            style: theme.textTheme.bodySmall
                .merge(style.textStyle)
                .copyWith(color: style.foregroundColor ?? c.text),
          ),
        ),
      ),
    );
  }
}
