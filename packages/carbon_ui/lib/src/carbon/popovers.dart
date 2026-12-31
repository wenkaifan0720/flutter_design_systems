/// Menus, popovers, tooltips and a tour: what opens beside another widget.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/caret.dart';
import 'parts/words.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'button.dart' show CarbonButton, CarbonIconButton;
import 'layer.dart';
import 'parts/field_room.dart';
import 'theme.dart';

/// An item of a [CarbonMenu], a [CarbonContextMenu] or a [CarbonMenuBar].
///
/// {@category Overlays}
@immutable
class CarbonMenuItem {
  /// An item labelled [label].
  const CarbonMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final String label;

  /// Whether it has a checkmark, for a menu of choices; null for an item that
  /// isn't a choice.
  final bool? checked;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// Its keyboard shortcut as a text, such as "⌘D". It only shows it: your app
  /// handles the keys.
  final String? shortcut;

  /// Whether it deletes something: it is red under the mouse.
  final bool isDestructiveAction;

  @override
  String toString() => 'CarbonMenuItem($label)';
}

/// A menu that opens below a button. [builder] makes the button, which calls
/// the toggle it is given.
///
/// For a choice in a form use a [CarbonSelect]; for a right click or a long
/// press a [CarbonContextMenu].
///
/// ```dart
/// CarbonMenu(items: [CarbonMenuItem(label: 'Rename', onPressed: rename)], builder: (context, toggle, open) => CarbonIconButton(icon: const CarbonIcon(CarbonIcons.overflowMenuHorizontal), semanticLabel: 'More', onPressed: toggle))
/// ```
///
/// {@category Overlays}
class CarbonMenu extends StatelessWidget {
  /// A menu with [items], opened by what [builder] returns.
  const CarbonMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// The items.
  final List<CarbonMenuItem> items;

  /// Builds the button. It gets a function that opens and closes the menu, and
  /// whether the menu is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the menu starts from the end of the button instead of its start.
  final bool alignEnd;

  /// The style of the menu and its items, over [CarbonThemeData.menuStyle].
  /// `backgroundColor`, `side`, `shape`, `corners` and `shadows` are the
  /// menu's; `overlayColor`, `foregroundColor`, `textStyle`, `iconColor` and
  /// `padding` are an item's.
  ///
  /// Also uses `mouseCursor` and `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final menu = [style, CarbonTheme.of(context).menuStyle];
    final panel = RawStyleOf(menu, const {});
    final spring = carbonSpring(panel) ?? CarbonMotion.of(context).panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      arrowKeyNavigation: true,
      // Carbon's own menu has no such key.
      typeToFind: false,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        // Carbon's overflow menu hangs from its key's edge.
        gap: 0,
        margin: CarbonSpacing.spacing03,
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
          child: _OverflowPlate(
            open: anchor.isOpen,
            child: builder(context, anchor.toggle, anchor.isOpen),
          ),
        ),
      ),
      overlayBuilder: (context, info) => CarbonPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: carbonConstraints(
            panel,
            minWidth: carbonMenuMinWidth,
            maxWidth: carbonRem(context, carbonMenuMaxWidth),
          ),
          child: IntrinsicWidth(
            child: CarbonPanel(
              style: panel,
              padding: EdgeInsets.zero,
              maxHeight: carbonMenuHeight(panel, info.maxSize.height),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, item) in items.indexed)
                    RawButton(
                      mouseCursor: carbonCursor(menu),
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
                      checked: item.checked,
                      builder: (context, states, _) => CarbonMenuRow(
                        styles: menu,
                        label: item.label,
                        checked: carbonMenuMark(items, item),
                        enabled: item.onPressed != null,
                        isDestructiveAction: item.isDestructiveAction,
                        // Carbon parts a danger action from the rest.
                        divider:
                            item.isDestructiveAction &&
                            i > 0 &&
                            !items[i - 1].isDestructiveAction,
                        leading: item.icon == null
                            ? null
                            : carbonIconSlot(item.icon!),
                        trailing: item.shortcut == null
                            ? null
                            : Text(item.shortcut!),
                        focused: states.contains(WidgetState.focused),
                        // Carbon's menu: focus draws the rule alone; the
                        // pointer lights the row.
                        highlighted:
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

/// A menu that opens where people right-click or long-press on [child]. The
/// keyboard's menu key opens it too.
///
/// ```dart
/// CarbonContextMenu(items: [CarbonMenuItem(label: 'Mark as read', onPressed: markRead)], child: const Text('The Salt Orchard'))
/// ```
///
/// {@category Overlays}
class CarbonContextMenu extends StatelessWidget {
  /// A menu with [items] on [child].
  const CarbonContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The items.
  final List<CarbonMenuItem> items;

  /// What the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the menu and its items, over [CarbonThemeData.menuStyle], as
  /// [CarbonMenu.style].
  ///
  /// Also uses `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final menu = [style, CarbonTheme.of(context).menuStyle];
    final panel = RawStyleOf(menu, const {});
    final spring = carbonSpring(panel) ?? CarbonMotion.of(context).panelSpring;
    return RawContextMenu(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      semanticLabel: semanticLabel,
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
          carbonMenuEntryRow(entry, states, items: items, styles: menu),
      surfaceBuilder: (context, info, rows) => CarbonPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: carbonConstraints(
            panel,
            minWidth: carbonMenuMinWidth,
            maxWidth: carbonRem(context, carbonMenuMaxWidth),
          ),
          child: IntrinsicWidth(
            child: CarbonPanel(
              style: panel,
              maxHeight: carbonMenuHeight(panel, info.maxSize.height, 420),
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
    properties.add(IntProperty('items', items.length));
  }
}

// A floating plane holding [child]: Carbon's popover, on `$layer` with
// corners of 2 and its drop shadow, as wide as what it holds up to 368 (or
// [width], or the style's), its words in body-01. With [caret] (where it
// floats), a 12 by 6 caret in its fill points back at the key.
class _Card extends StatelessWidget {
  const _Card({
    required this.width,
    required this.style,
    required this.child,
    this.caret,
  });

  final double? width;
  final RawStyleOf style;
  final Widget child;
  final RawPopoverInfo? caret;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final plane = style.backgroundColor ?? c.layer01;
    final fixed = width ?? style.fixedSize?.width;
    final body = CarbonFrame(
      decoration: carbonStyledDecoration(
        theme,
        style,
        CarbonDecoration(
          fill: plane,
          edge: plane,
          stroke: 0,
          // Carbon's `popover-border-radius` and `popover-drop-shadow`
          // (CSS drop-shadow(0 2px 2px), a Gaussian of sigma 1).
          radii: const BorderRadius.all(Radius.circular(2)),
          shadows: const [
            BoxShadow(
              color: Color(0x33000000),
              offset: Offset(0, 2),
              blurRadius: 0.87,
            ),
          ],
        ),
        size: const Size(240, 120),
      ),
      child: Padding(
        padding: carbonPadding(
          style,
          context,
          const EdgeInsets.all(CarbonSpacing.spacing05),
        ),
        child: DefaultTextStyle(
          style: theme.textTheme.body01
              .merge(style.textStyle)
              .copyWith(color: style.foregroundColor ?? c.textPrimary),
          child: child,
        ),
      ),
    );
    final card = fixed != null
        ? SizedBox(width: fixed, child: body)
        : ConstrainedBox(
            constraints: carbonConstraints(style, maxWidth: 368),
            child: IntrinsicWidth(child: body),
          );
    final place = caret;
    if (place == null) return card;
    return CarbonCaret.of(place, color: plane, child: card);
  }
}

/// A panel with any content that opens beside a button. [builder] makes the
/// button, which calls the toggle it is given; Escape or a press beside the
/// panel closes it.
///
/// ```dart
/// CarbonPopover(builder: (context, toggle, open) => CarbonButton(onPressed: toggle, child: const Text('Streak')), content: (context, close) => const Text('Nine days running'))
/// ```
///
/// {@category Overlays}
class CarbonPopover extends StatelessWidget {
  /// A popover with [content], opened by what [builder] returns.
  const CarbonPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.center,
    this.width,
    this.semanticLabel,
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

  /// How it is aligned with the button. For a button at the end of the page use
  /// [RawPopoverAlign.end], so that a wide panel stays over the page.
  final RawPopoverAlign align;

  /// Its width; null uses the style's, or as much as the content needs, up to
  /// 368.
  final double? width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.popoverStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`. Also uses
  /// `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final sheet = RawStyleOf([
      style,
      CarbonTheme.of(context).popoverStyle,
    ], const {});
    final spring = carbonSpring(sheet) ?? CarbonMotion.of(context).panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      semanticLabel: semanticLabel,
      // Carbon's popover: centred on its key, its caret's tip 4 from it and
      // the plane 10 (`popover-offset`); beside the key, 10 with no caret.
      placement: RawPopoverPlacement(
        side: side,
        align: align,
        gap: side == RawPopoverSide.below || side == RawPopoverSide.above
            ? 4
            : 10,
        margin: CarbonSpacing.spacing03,
        matchAnchorWidth: false,
      ),
      anchorBuilder: (context, anchor) => _AnchorOpen(
        open: anchor.isOpen,
        child: builder(context, anchor.toggle, anchor.isOpen),
      ),
      overlayBuilder: (context, info) => CarbonPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: _Card(
          width: width,
          style: sheet,
          caret: side == RawPopoverSide.below || side == RawPopoverSide.above
              ? info
              : null,
          // Taller than its room (long words, large text), what it holds
          // scrolls inside the plane.
          child: RawScrollingBody(
            minChildHeight: carbonFieldRoom(context),
            child: Builder(builder: (context) => content(context, info.close)),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawPopoverSide>('side', side))
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.center,
        ),
      )
      ..add(DoubleProperty('width', width));
  }
}

/// A panel that opens while the mouse is over [child], or while it has the
/// focus, such as a preview of a person. For a short text use a
/// [CarbonTooltip].
///
/// ```dart
/// CarbonHoverCard(content: (context) => const Text('Mira Okafor, b. 1979'), child: CarbonLink(const Text('Mira Okafor'), onPressed: openAuthor))
/// ```
///
/// {@category Overlays}
class CarbonHoverCard extends StatelessWidget {
  /// A panel with [content] for [child].
  const CarbonHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width,
    this.semanticLabel,
    this.style,
  });

  /// What the panel is about.
  final Widget child;

  /// Builds the content.
  final WidgetBuilder content;

  /// Its width; null uses the style's, or as much as the content needs, up to
  /// 368.
  final double? width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.popoverStyle], as [CarbonPopover.style].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`. Also uses
  /// `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final sheet = RawStyleOf([
      style,
      CarbonTheme.of(context).popoverStyle,
    ], const {});
    final spring = carbonSpring(sheet) ?? CarbonMotion.of(context).panelSpring;
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      semanticLabel: semanticLabel,
      placement: const RawPopoverPlacement(
        gap: CarbonSpacing.spacing02 + 2,
        margin: CarbonSpacing.spacing03,
        matchAnchorWidth: false,
      ),
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) => CarbonPanelReveal(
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

/// A short text about [child] that shows while the mouse is over it, when it
/// has the focus, or on a long press. A screen reader reads it too.
///
/// A [CarbonIconButton] doesn't have one by itself: put a tooltip around it.
///
/// ```dart
/// CarbonTooltip(message: 'Pages read today', child: const Text('42'))
/// ```
///
/// {@category Overlays}
class CarbonTooltip extends StatelessWidget {
  /// A tooltip on [child] that says [message].
  const CarbonTooltip({
    super.key,
    required this.message,
    required this.child,
    this.content,
    this.style,
  });

  /// The text. A screen reader reads it even when there is a [content].
  final String message;

  /// What it shows in place of [message], such as a text with a shortcut.
  final Widget? content;

  /// What the tooltip is about.
  final Widget child;

  /// Its style, over [CarbonThemeData.tooltipStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    if (Overlay.maybeOf(context) == null) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: message, child: child),
      );
    }
    final theme = CarbonTheme.of(context);
    return RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 6,
        margin: CarbonSpacing.spacing03,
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
                      child: CarbonTheme(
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

// Carbon's overflow menu trigger: an icon key stands on `$layer` with the
// menu's shadow while its menu is open (`.cds--overflow-menu--open`); any
// other key is drawn as it is.
class _OverflowPlate extends StatelessWidget {
  const _OverflowPlate({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!open || child is! CarbonIconButton) return child;
    final c = CarbonTheme.of(context).colors;
    return DecoratedBox(
      decoration: RawBoxDecoration(color: c.layer01, boxShadow: c.dropShadow),
      child: child,
    );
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final plane = style.backgroundColor ?? c.backgroundInverse;
    // Carbon's tooltip: body-01 in text-inverse on background-inverse, 16
    // round, 288 wide at most, a 12 by 6 caret toward the control.
    final note = ConstrainedBox(
      constraints: carbonConstraints(style, maxWidth: 288),
      child: CarbonFrame(
        decoration: carbonStyledDecoration(
          theme,
          style,
          // Carbon's popover radius: 2.
          CarbonDecoration(
            fill: plane,
            edge: plane,
            stroke: 0,
            radii: const BorderRadius.all(Radius.circular(2)),
          ),
          size: const Size(160, 52),
        ),
        child: Padding(
          padding: carbonPadding(
            style,
            context,
            const EdgeInsets.all(CarbonSpacing.spacing05),
          ),
          child: carbonText(
            content ?? Text(message),
            style: theme.textTheme.body01
                .merge(style.textStyle)
                .copyWith(color: style.foregroundColor ?? c.textInverse),
          ),
        ),
      ),
    );
    return CarbonCaret(
      color: plane,
      below: RawTooltipPlacement.sideOf(context) == RawPopoverSide.below,
      at: RawTooltipPlacement.anchorOf(context),
      child: note,
    );
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// A step of a [CarbonTour].
///
/// {@category Overlays}
@immutable
class CarbonTourStep {
  /// A step about [target], or one in the middle of the screen without it.
  const CarbonTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it points at; null shows it in the middle of the
  /// screen.
  final GlobalKey? target;

  /// The title.
  final String title;

  /// The text below the title.
  final String body;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target it is on, when there is room.
  final RawPopoverSide side;

  /// Whether the target can be pressed during this step.
  final bool targetInteractive;
}

/// Shows people around a screen, step by step. Each step darkens the page
/// except for its target, and shows a card beside it with "Skip", "Back" and
/// "Next".
///
/// Your app keeps the current [step] and sets it in [onStepChanged].
///
/// ```dart
/// CarbonTour(steps: [CarbonTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
///
/// {@category Overlays}
class CarbonTour extends StatelessWidget {
  /// A tour of [child] in [steps].
  const CarbonTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<CarbonTourStep> steps;

  /// The index of the current step; null while there is no tour.
  final int? step;

  /// Called with the index of the step to show, or null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when people press "Done" on the last step.
  final VoidCallback? onFinish;

  /// Called when people leave the tour early, with "Skip" or Escape.
  final VoidCallback? onSkip;

  /// The screen that the tour is about.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final spring =
        carbonSpring(
          RawStyleOf([CarbonTheme.of(context).popoverStyle], const {}),
        ) ??
        CarbonMotion.of(context).panelSpring;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: CarbonSpacing.spacing03,
              margin: CarbonSpacing.spacing03,
            ),
            padding: const EdgeInsets.all(CarbonSpacing.spacing03),
            radius: 0,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: c.overlay),
      cardBuilder: (context, tour) => CarbonPanelReveal(
        animation: tour.animation,
        below: tour.side != RawPopoverSide.above,
        child: _TourCard(step: steps[tour.step], tour: tour),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<CarbonTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// The widest a tour's card stands.
const double _tourWidth = 320;

// A step's card: the popover's plane (`layer-01`, its 2 px corners and drop
// shadow) holding the step's place, its title and words, and its buttons.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final CarbonTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In a short window the words scroll, the buttons stay in view.
        Flexible(
          child: SingleChildScrollView(
            // Each step starts at its top.
            key: ValueKey(tour.step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tour.stepLabel,
                  style: theme.textTheme.label01.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: CarbonSpacing.spacing02),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: CarbonSpacing.spacing03),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: theme.textTheme.headingCompact02.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: CarbonSpacing.spacing02),
                Text(
                  step.body,
                  style: theme.textTheme.body01.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: CarbonSpacing.spacing05),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: CarbonSpacing.spacing03,
          runSpacing: CarbonSpacing.spacing03,
          children: [
            if (!tour.isLast)
              CarbonButton.text(
                key: const ValueKey('skip'),
                small: true,
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              CarbonButton(
                key: const ValueKey('back'),
                small: true,
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            CarbonButton.primary(
              key: const ValueKey('next'),
              small: true,
              autofocus: true,
              onPressed: tour.next,
              child: Text(
                tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth < _tourWidth ? box.maxWidth : _tourWidth;
        return _Card(
          width: width,
          style: RawStyleOf([theme.popoverStyle], const {}),
          child: content,
        );
      },
    );
  }
}
