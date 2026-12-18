/// Carbon's floating planes anchored to a part: a menu under a key, a menu
/// at the pointer, a popover, a hover card and a tooltip, each a plane on
/// the one shadow.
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
import 'button.dart' show CarbonButton, CarbonIconButton;
import 'layer.dart';
import 'theme.dart';

/// One item of a [CarbonMenu], a [CarbonContextMenu] or a
/// [CarbonMenuBar]'s menu.
///
/// {@category Overlays}
@immutable
class CarbonMenuItem {
  /// An item named [label] that does [onPressed]; null shows it off.
  const CarbonMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final String label;

  /// What it does; null shows it off.
  final VoidCallback? onPressed;

  /// Its glyph, before the text.
  final Widget? icon;

  /// Its keys, as the reader's keyboard writes them (⌘D), after the text.
  final String? shortcut;

  /// Whether it destroys something: its text in the danger text colour.
  final bool isDestructiveAction;

  @override
  String toString() => 'CarbonMenuItem($label)';
}

/// A menu that floats under the key [builder] makes: a floating plane, its
/// items as rows washed under the pointer and the keys. Down on the key
/// opens it; the arrows walk it; Escape closes it.
///
/// ```dart
/// CarbonMenu(items: [CarbonMenuItem(label: 'Rename', onPressed: rename)], builder: (context, toggle, open) => CarbonIconButton(icon: const CarbonIcon(CarbonIcons.overflowMenuHorizontal), semanticLabel: 'More', onPressed: toggle))
/// ```
///
/// {@category Overlays}
class CarbonMenu extends StatelessWidget {
  /// A menu of [items] under [builder]'s key.
  const CarbonMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// What it holds.
  final List<CarbonMenuItem> items;

  /// The key that opens it: given the toggle and whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Whether it lines up with the key's end rather than its start.
  final bool alignEnd;

  /// Overrides, over [CarbonThemeData.menuStyle]: the sheet's fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize]; 168 to 320 wide and
  /// 360 tall at most of its own) and the spring it opens on
  /// ([RawStyle.motion]); and each row's, for its state (disabled, focused,
  /// hovered): its overlay ([RawStyle.overlayColor]) and corners
  /// ([RawStyle.borderRadius]), its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its glyphs ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its space ([RawStyle.padding]), its height
  /// ([RawStyle.minimumSize]) and its pointer ([RawStyle.mouseCursor]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows` and `motion`.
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
            maxWidth: carbonMenuMaxWidth,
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
                      builder: (context, states, _) => CarbonMenuRow(
                        styles: menu,
                        label: item.label,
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

/// A menu at the pointer: a right click, a long press or the keyboard's
/// menu key on [child] floats [items] there on a floating plane.
///
/// ```dart
/// CarbonContextMenu(items: [CarbonMenuItem(label: 'Mark as read', onPressed: markRead)], child: const Text('The Salt Orchard'))
/// ```
///
/// {@category Overlays}
class CarbonContextMenu extends StatelessWidget {
  /// [items] for a menu at the pointer over [child].
  const CarbonContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// What it holds.
  final List<CarbonMenuItem> items;

  /// What it is the menu of.
  final Widget child;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.menuStyle]: the sheet's fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize]; 168 to 320 wide and
  /// 420 tall at most of its own) and the spring it opens on
  /// ([RawStyle.motion]); and each row's, for its state (disabled, focused,
  /// hovered): its overlay ([RawStyle.overlayColor]) and corners
  /// ([RawStyle.borderRadius]), its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its glyphs ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), its space ([RawStyle.padding]) and its height
  /// ([RawStyle.minimumSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows` and
  /// `motion`.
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
            isDestructiveAction: item.isDestructiveAction,
            data: item,
          ),
      ],
      itemBuilder: (context, entry, level, states) =>
          carbonMenuEntryRow(entry, states, styles: menu),
      surfaceBuilder: (context, info, rows) => CarbonPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: ConstrainedBox(
          constraints: carbonConstraints(
            panel,
            minWidth: carbonMenuMinWidth,
            maxWidth: carbonMenuMaxWidth,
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
// [width], or the style's), its words in body-01. With [caret] (the side it
// floats on), a 12 by 6 caret in its fill points back at the key.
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
  final RawPopoverSide? caret;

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
    final side = caret;
    if (side != RawPopoverSide.below && side != RawPopoverSide.above) {
      return card;
    }
    final below = side == RawPopoverSide.below;
    final tip = CustomPaint(
      size: const Size(12, 6),
      painter: _TipCaret(color: plane, up: below),
    );
    // The card takes the room the caret leaves.
    final room = Flexible(child: card);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: below ? [tip, room] : [room, tip],
    );
  }
}

/// A popover: a floating plane floating beside the key [builder] makes,
/// holding [content]; a tap beside it or Escape closes it.
///
/// ```dart
/// CarbonPopover(builder: (context, toggle, open) => CarbonButton(onPressed: toggle, child: const Text('Streak')), content: (context, close) => const Text('Nine days running'))
/// ```
///
/// {@category Overlays}
class CarbonPopover extends StatelessWidget {
  /// A popover of [content] beside [builder]'s key.
  const CarbonPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.width,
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

  /// Its width; null: the style's [RawStyle.fixedSize] width, else as wide
  /// as what it holds, up to Carbon's 368.
  final double? width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.popoverStyle]: the sheet's fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], its space
  /// ([RawStyle.padding]), its size, the text in it
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]) and the spring it
  /// opens on ([RawStyle.motion]). `overlay` doesn't apply: a floating plane
  /// takes no press.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `shadows` and `motion`.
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
        align: RawPopoverAlign.center,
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
              ? info.side
              : null,
          // Taller than its room (long words, large text), what it holds
          // scrolls inside the plane.
          child: SingleChildScrollView(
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
      ..add(DoubleProperty('width', width));
  }
}

/// A hover card: a floating plane that floats under [child] while the
/// pointer rests on it (or the keys are on it), holding [content].
///
/// ```dart
/// CarbonHoverCard(content: (context) => const Text('Mira Okafor, b. 1979'), child: CarbonLink(const Text('Mira Okafor'), onPressed: openAuthor))
/// ```
///
/// {@category Overlays}
class CarbonHoverCard extends StatelessWidget {
  /// A card of [content] over [child].
  const CarbonHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width,
    this.semanticLabel,
    this.style,
  });

  /// What it is the card of.
  final Widget child;

  /// What it holds.
  final WidgetBuilder content;

  /// Its width; null: the style's [RawStyle.fixedSize] width, else as wide
  /// as what it holds, up to Carbon's 368.
  final double? width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.popoverStyle]: the sheet's fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], its space
  /// ([RawStyle.padding]), its size, the text in it
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]) and the spring it
  /// floats in on ([RawStyle.motion]). `overlay` doesn't apply: a floating plane
  /// takes no press.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `shadows` and `motion`.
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

/// Carbon's tooltip: a note in `body-01` and `text-inverse` on
/// `background-inverse`, 16 round, with a 12 by 6 caret toward [child],
/// above it once the pointer rests on it, or on a long press. Escape hides
/// it. Where no overlay stands over it, it names [child] for a screen
/// reader alone.
///
/// As Material's tooltip, it hides when its control takes a press (a click,
/// or Enter or Space on the focused control) and stays hidden until the
/// pointer or the focus leaves the control; and it never stands over the
/// surface its control opened: a [CarbonMenu]'s or a [CarbonPopover]'s key
/// keeps its note hidden while the surface is open.
///
/// ```dart
/// CarbonTooltip(message: 'Pages read today', child: const Text('42'))
/// ```
///
/// {@category Overlays}
class CarbonTooltip extends StatelessWidget {
  /// A tooltip saying [message] over [child].
  const CarbonTooltip({
    super.key,
    required this.message,
    required this.child,
    this.content,
    this.style,
  });

  /// What it says: what a screen reader hears, and what the note shows
  /// unless [content] is given.
  final String message;

  /// What the note shows instead of [message] (a [Text] takes the small
  /// reading hand): rich words, a key's shortcut beside them.
  final Widget? content;

  /// What it is the tooltip of.
  final Widget child;

  /// Overrides, over [CarbonThemeData.tooltipStyle]: the note's fill
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], its space
  /// ([RawStyle.padding]), its size (288 wide at most of its own, as
  /// Carbon's) and its text ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  /// The caret takes the note's fill. `overlay` and
  /// `motion` don't apply: the note takes no press, and fades.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    // An icon key's tip that says the key's own name adds nothing for a
    // screen reader: the web joins a node's name and its tooltip, so the key
    // would be named twice. Its tip still shows.
    final key = child;
    final said = key is CarbonIconButton && key.semanticLabel == message
        ? null
        : message;
    if (Overlay.maybeOf(context) == null) {
      return said == null
          ? child
          : MergeSemantics(
              child: Semantics(tooltip: said, child: child),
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
      builder: (context, positionDelegate) => MergeSemantics(
        child: _TipGuard(
          builder: (context, hidden) => RawTooltip(
            semanticsTooltip: said,
            hoverDelay: const Duration(milliseconds: 500),
            dismissDelay: const Duration(milliseconds: 80),
            positionDelegate: positionDelegate,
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
      decoration: BoxDecoration(color: c.layer01, boxShadow: c.dropShadow),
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
    final below = RawTooltipPlacement.sideOf(context) == RawPopoverSide.below;
    final caret = CustomPaint(
      size: const Size(12, 6),
      painter: _TipCaret(color: plane, up: below),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: below ? [caret, note] : [note, caret],
    );
  }
}

class _TipCaret extends CustomPainter {
  const _TipCaret({required this.color, required this.up});

  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
            ..moveTo(0, size.height)
            ..lineTo(size.width / 2, 0)
            ..lineTo(size.width, size.height))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width / 2, size.height)
            ..lineTo(size.width, 0));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TipCaret old) => old.color != color || old.up != up;
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// One step of a [CarbonTour]: the part it points at and what its card says.
///
/// {@category Overlays}
@immutable
class CarbonTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const CarbonTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part the step points at; null: no part.
  final GlobalKey? target;

  /// What the step is about: its card's title, and the name a screen reader
  /// hears with the step's place ("Search, Step 1 of 3").
  final String title;

  /// What the card says.
  final String body;

  /// A picture over the title; null: none.
  final Widget? media;

  /// The side of the target the card stands on; it flips to the other side
  /// when that one lacks room.
  final RawPopoverSide side;

  /// Whether the target takes pointers through the spotlight.
  final bool targetInteractive;
}

/// A tour: walks a person through a screen a step at a time, each part it points at cut out of the
/// `overlay` in a square spotlight, and the popover's plane beside it with
/// the step's place, its title and words, and Skip, Back and Next as
/// Carbon's small ghost, secondary and primary buttons.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [CarbonTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// CarbonTour(steps: [CarbonTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
///
/// {@category Overlays}
class CarbonTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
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

  /// The step shown; null: no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done ends the tour on its last step.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour early.
  final VoidCallback? onSkip;

  /// The screen the tour walks.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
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
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: c.overlay),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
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
