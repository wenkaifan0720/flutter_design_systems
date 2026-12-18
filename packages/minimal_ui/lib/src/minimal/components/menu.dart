/// Anchored action menus and their items, and the anchored popover every
/// Minimal control that opens in place shares (a picker's menu, a date
/// picker's calendar).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kTouchSlop;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/menu_keys.dart';
import '../helpers/styled.dart';
import '../helpers/row_trailing.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'code.dart';
import 'pressable.dart';

/// One menu action, optionally checked, destructive, disabled, carrying a
/// keyboard shortcut or starting a new group; a null [onPressed] disables it.
///
/// ```dart
/// MinimalMenuItem('Rename', icon: Icon(LucideIcons.pencil), shortcut: const SingleActivator(LogicalKeyboardKey.keyR), onPressed: rename)
/// ```
@immutable
class MinimalMenuItem {
  /// A menu item saying [label].
  const MinimalMenuItem(
    this.label, {
    this.labelWidget,
    this.onPressed,
    this.icon,
    this.selected = false,
    this.isDestructiveAction = false,
    this.startsGroup = false,
    this.shortcut,
  });

  /// What it says: the text drawn, heard and found by a letter key.
  final String label;

  /// A widget drawn in [label]'s place (as Flutter's
  /// `DropdownMenuEntry.labelWidget`), in the item's type and colour; [label]
  /// stays what a screen reader hears and a letter key finds.
  final Widget? labelWidget;

  /// What the item performs once the menu has closed; null disables it.
  final VoidCallback? onPressed;

  /// A glyph before the label.
  final Widget? icon;

  /// The current choice of a menu that picks one: its text in the full text colour
  /// at medium weight and a check at the end, the other items muted.
  final bool selected;

  /// The destructive register: the label and glyph in the destructive colour.
  final bool isDestructiveAction;

  /// Draw a hairline above this item, opening a new group.
  final bool startsGroup;

  /// The keys that perform it elsewhere, printed as key caps at the end in
  /// the platform's order and the reader's words (`⌘ D` on a Mac, `Ctrl D`
  /// elsewhere; ui_core's [rawShortcutKeys]): a hint, not a binding.
  final MenuSerializableShortcut? shortcut;
}

/// How a [MinimalMenu] opens: a tap on its child, or as a context menu that
/// leaves the child's ordinary tap to the child (a row's context menu).
enum MinimalMenuTrigger {
  /// A tap on the child.
  tap,

  /// A context menu: a long press or a right click at the pointer, leaving
  /// the child's tap to the child.
  longPress,
}

/// Anchored actions and checked choices: a compact card on the surface, a
/// hairline all round and a menu's shadow, of 32 px items — a glyph, the
/// label, a mono shortcut, a check for the current choice. It opens under
/// the control (above it when the space is below is short), aligned to the
/// control's nearer edge, fades in over [MinimalMotion.fast], and closes on a
/// choice, a tap outside or Escape, handing the keys back to the control.
///
/// Its keys are a menu button's. Opened from a key (Enter, Space or Down)
/// it starts on the chosen item, else the first enabled one; opened by the
/// pointer it starts on none, and the first arrow lands there. The arrows
/// walk the enabled items round, Home and End go to the ends, a letter to
/// the next item it starts, and Enter or Space takes the item. The item the
/// pointer or the keyboard is on takes the muted fill: a place, never a
/// second choice. The keyboard's item also wears the accent focus ring,
/// inside its edge so it fits between its neighbours.
///
/// `trigger: longPress` adds a context menu to content while its ordinary
/// tap stays the content's own: a long press of a finger or a right click
/// opens it at the pointer, the content taking the pressed overlay while held;
/// from the keyboard the content is a focus stop that Shift+F10 or the
/// context-menu key opens; a screen reader finds "Show menu" among its
/// actions. The context menu is ui_core's ([RawContextMenu]): its rows
/// are a menu bar's, one lit, which the pointer moves too; Minimal paints
/// them as this card's items.
///
/// [MinimalMenu.button] draws Minimal's own trigger, so a page never draws
/// one: a glyph alone is the 32 px outlined square a bar action wears (in a
/// [MinimalListTile]'s trailing slot, the glyph alone, ghost); a
/// glyph with [text] is a pill of the same height holding the current choice
/// and a disclosure chevron (`Sort: Streak ▾`). `small` takes both to 28,
/// level with small buttons, chips and filters.
///
/// Menu items are 32 px and abut, so each takes its whole row of the card,
/// not a square padded to the minimum tap target: the dense list's exception.
///
/// [style] dresses this menu's card, `components.menu` every one: fill,
/// edge or side and shape (else `shapes.medium`). The items keep their
/// own register. Minimal's trigger reads `shapes.small` and
/// `t.borderWidth`, as a button does.
///
/// ```dart
/// MinimalMenu(semanticLabel: 'Habit actions', items: [MinimalMenuItem('Rename', onPressed: rename)], child: moreGlyph)
/// ```
class MinimalMenu extends StatefulWidget {
  /// A menu of [items] opened from [child].
  const MinimalMenu({
    super.key,
    required this.items,
    required Widget this.child,
    this.trigger = MinimalMenuTrigger.tap,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.style,
  }) : icon = null,
       text = null,
       small = false;

  /// A menu on Minimal's own trigger: [icon] alone in the outlined 32 px
  /// square, or with [text] a 32 px pill of the glyph and the text; 28 with
  /// [small].
  ///
  /// ```dart
  /// MinimalMenu.button(Icon(LucideIcons.arrowDownUp), text: Text('Sort: $sort'), semanticLabel: 'Sort habits', items: sorts)
  /// ```
  const MinimalMenu.button(
    Widget this.icon, {
    super.key,
    required this.items,
    this.text,
    this.semanticLabel,
    this.small = false,
    this.style,
  }) : child = null,
       trigger = MinimalMenuTrigger.tap,
       regionLabel = null,
       mergeSemantics = false;

  /// The items, top to bottom.
  final List<MinimalMenuItem> items;

  /// With [MinimalMenuTrigger.longPress], what a screen reader calls the
  /// region the menu opens over, for a [child] of several parts each heard
  /// inside it; null: the words of the parts in it. Not used with
  /// [mergeSemantics].
  final String? regionLabel;

  /// With [MinimalMenuTrigger.longPress], whether [child] and the menu's
  /// "Show menu" are heard as one node, the child's words and actions with
  /// the menu's: for a child that is one thing (a message, a file's tile).
  /// False by default.
  final bool mergeSemantics;

  /// What opens the menu. Draw it plainly (a glyph, a line of text): the
  /// menu supplies the press feedback and the control semantics. Null on a
  /// [MinimalMenu.button], which draws its own.
  final Widget? child;

  /// What opens it: a tap or a long press.
  final MinimalMenuTrigger trigger;

  /// What the control announces, and what the open menu is named.
  final String? semanticLabel;

  /// The glyph of a [MinimalMenu.button].
  final Widget? icon;

  /// The text of a [MinimalMenu.button]'s pill; null draws the square.
  final Widget? text;

  /// Whether a [MinimalMenu.button]'s square or pill is the small height
  /// (28, a small button's) rather than a button's (32).
  final bool small;

  /// The card's style, over `components.menu`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  /// The anchored card itself, holding whatever [builder] draws: the
  /// surface every Minimal control that opens in place shares (a menu, a
  /// calendar). Pops with a value through `Navigator.pop`; a tap outside or
  /// Escape pops with null. Mounted on the root navigator, carrying the
  /// caller's theme across.
  static Future<T?> popover<T>(
    BuildContext context, {
    required Rect anchor,
    required String semanticLabel,
    required WidgetBuilder builder,
    double width = _MenuMetrics.width,
    MinimalStyle? style,
  }) {
    final navigator = Navigator.of(context, rootNavigator: true);
    // The route mounts on the ROOT navigator, which may sit above a host
    // that knows nothing of Minimal; carry the inherited themes across,
    // as showDialog and showModalBottomSheet do. The card itself is built
    // inside them too, so its surface and its content read one scope.
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    // Closed, the keys go back where they were: the control that opened it.
    final returnTo = FocusManager.instance.primaryFocus;
    // From a control in a popover (a select in a filter popover), the popover
    // stays open under it.
    return RawPopover.stayOpenWhile(
      context,
      navigator.push<T>(
        _PopoverRoute<T>(
          anchor: anchor,
          label: semanticLabel,
          dismissLabel:
              '${MinimalLocalizations.of(context).dismiss} $semanticLabel',
          width: width,
          duration: MinimalMotion.of(context).fast,
          themes: themes,
          builder: builder,
          style: style,
        ),
      ),
    ).whenComplete(() {
      if (returnTo != null &&
          (returnTo.context?.mounted ?? false) &&
          returnTo.canRequestFocus) {
        returnTo.requestFocus();
      }
    });
  }

  @override
  State<MinimalMenu> createState() => _MinimalMenuState();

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
      ..add(IterableProperty<MinimalMenuItem>('items', items))
      ..add(
        EnumProperty<MinimalMenuTrigger>(
          'trigger',
          trigger,
          defaultValue: MinimalMenuTrigger.tap,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('text', text, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('small', small))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Present a [MinimalMenu]'s anchored menu from any control — a picker row, a
/// property pill, a button whose [anchor] the caller measured. The card is
/// [width] wide, or as wide as [anchor] where that is wider. Runs the
/// chosen item's [MinimalMenuItem.onPressed] after the menu has closed.
/// Its style reads `edge`, `side`, `shape`, `borderRadius` and `corners`.
/// Its style also reads `padding`.
Future<void> showMinimalMenu(
  BuildContext context, {
  required Rect anchor,
  required List<MinimalMenuItem> items,
  String? semanticLabel,
  double width = _MenuMetrics.width,
  MinimalStyle? style,
}) async {
  if (items.isEmpty) return;
  final fromKeys = minimalOpenedByKeys();
  final chosen = await MinimalMenu.popover<int>(
    context,
    anchor: anchor,
    semanticLabel: semanticLabel ?? MinimalLocalizations.of(context).actions,
    // Never narrower than what opened it: a list from a select's value or
    // an expanded button covers that control's width.
    width: math.max(width, anchor.width),
    style: style,
    builder: (context) =>
        _MenuSurface(items: items, fromKeys: fromKeys, style: style),
  );
  if (chosen != null) items[chosen].onPressed?.call();
}

class _MinimalMenuState extends State<MinimalMenu> {
  bool _open = false;

  Future<void> _show() async {
    if (_open || widget.items.isEmpty) return;
    final box = context.findRenderObject()! as RenderBox;
    _open = true;
    await showMinimalMenu(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      items: widget.items,
      semanticLabel:
          widget.semanticLabel ?? MinimalLocalizations.of(context).moreActions,
      style: widget.style,
    );
    _open = false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final icon = widget.icon;
    final text = widget.text;
    final ghost = MinimalRowTrailing.inRow(context);
    final side = widget.small
        ? MinimalChromeMetrics.controlSm
        : MinimalChromeMetrics.barControl;
    final child =
        widget.child ??
        (text == null
            // The icon button's square, at the theme's density: a hairline
            // on whatever it stands on, so a selected row's wash runs under
            // it. In a list row's trailing slot it is ghost, the glyph alone
            // in the row's quiet ink: the row's hairlines frame it already.
            ? Container(
                width: t.density.height(side),
                height: t.density.height(side),
                decoration: ghost
                    ? null
                    : minimalFrame(
                        t.shapes.small,
                        side: minimalLineSide(t.border, t.borderWidth),
                      ),
                child: minimalGlyph(
                  icon!,
                  color: ghost ? t.mutedForeground : t.foreground,
                ),
              )
            // The square's height, at the theme's density: the pill stands
            // level with the squares and buttons beside it.
            : Container(
                constraints: BoxConstraints(minHeight: t.density.height(side)),
                padding: const EdgeInsets.symmetric(
                  horizontal: MinimalControlMetrics.pillPadGlyph,
                ),
                // A trigger in a hairline on the ground, as the menu's
                // square is; no grey well.
                decoration: minimalFrame(
                  _pill(t),
                  side: minimalLineSide(t.border, t.borderWidth),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    minimalGlyph(
                      icon!,
                      size: MinimalIconSize.i14,
                      color: t.foreground,
                    ),
                    const SizedBox.square(
                      dimension: MinimalChromeMetrics.iconGap,
                    ),
                    Flexible(
                      child: minimalCapLabel(
                        minimalText(
                          text,
                          style: t.control.copyWith(
                            fontSize: MinimalControlMetrics.pillLabel,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    // The disclosure mark: the pill opens a menu.
                    const SizedBox.square(dimension: MinimalSpacing.s4),
                    MinimalGlyph(
                      RawGlyph.expand,
                      size: _MenuMetrics.chevron,
                      color: t.textTertiary,
                    ),
                  ],
                ),
              ));
    if (widget.trigger == MinimalMenuTrigger.tap) {
      final trigger = minimalOpensOnDown(
        open: widget.items.isEmpty ? null : _show,
        child: MinimalPressable(
          onPressed: _show,
          enabled: widget.items.isNotEmpty,
          semanticLabel:
              widget.semanticLabel ??
              MinimalLocalizations.of(context).moreActions,
          shape: text == null ? t.shapes.small : _pill(t),
          child: child,
        ),
      );
      // Minimal's own square or pill keeps the width of what it shows,
      // whatever stretches it, from the compact width up, as a button does.
      return widget.child == null
          ? MinimalLayout.holdWidth(context, trigger)
          : trigger;
    }
    return _MinimalContextMenu(
      items: widget.items,
      regionLabel: widget.regionLabel,
      mergeSemantics: widget.mergeSemantics,
      label:
          widget.semanticLabel ?? MinimalLocalizations.of(context).moreActions,
      style: widget.style,
      child: child,
    );
  }
}

/// A pill's outline: a hair inside `shapes.small`, as a chip's.
OutlinedBorder _pill(MinimalThemeData t) =>
    MinimalShapes.inset(t.shapes.small, 1);

/// A context menu over [child] ([MinimalMenuTrigger.longPress]): ui_core's
/// [RawContextMenu] opens it (a long press or a right click at the
/// pointer, Shift+F10 or the context-menu key at the focus, a screen
/// reader's "Show menu"), and Minimal paints it as [MinimalMenu]'s card. The
/// content is a focus stop that draws Minimal's ring under keyboard focus,
/// so the keys reach a region with no control of its own, and it takes the
/// pressed overlay while a finger is held on it.
class _MinimalContextMenu extends StatefulWidget {
  const _MinimalContextMenu({
    required this.items,
    required this.regionLabel,
    required this.mergeSemantics,
    required this.label,
    required this.style,
    required this.child,
  });

  final List<MinimalMenuItem> items;
  final String? regionLabel;
  final bool mergeSemantics;
  final String label;
  final MinimalStyle? style;
  final Widget child;

  @override
  State<_MinimalContextMenu> createState() => _MinimalContextMenuState();
}

class _MinimalContextMenuState extends State<_MinimalContextMenu> {
  // Focus shows as ui_core's parts show it: after a key, not after a
  // click (on the web, a click that focuses through semantics too).
  late final RawFocusShown _shown = RawFocusShown((shown) {
    if (mounted) setState(() => _focus = shown);
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  bool _held = false;
  bool _focus = false;
  Offset? _downAt;

  void _hold(bool held) {
    if (_held != held) setState(() => _held = held);
  }

  // The wash while a finger rests: gone once it moves past a tap's slop (a
  // scroll), lifts or is cancelled.
  void _down(PointerDownEvent event) {
    _downAt = event.position;
    _hold(event.kind != PointerDeviceKind.mouse);
  }

  void _move(PointerMoveEvent event) {
    final from = _downAt;
    if (from != null && (event.position - from).distance > kTouchSlop) {
      _hold(false);
    }
  }

  void _up(PointerEvent _) {
    _downAt = null;
    _hold(false);
  }

  List<RawMenuEntry> _entries(BuildContext context) => [
    for (final (i, item) in widget.items.indexed) ...[
      if (i > 0 && item.startsGroup) const RawMenuEntry.divider(),
      RawMenuEntry(
        label: item.label,
        onPressed: item.onPressed,
        checked: item.selected ? true : null,
        // What a screen reader adds: the keys in words.
        shortcut: switch (item.shortcut) {
          final keys? => rawShortcutLabel(context, keys, appleSymbols: false),
          null => null,
        },
        data: item,
      ),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = widget.items.isNotEmpty;
    final choosing = widget.items.any((item) => item.selected);
    return RawContextMenu(
      // The arrow, as over every Minimal control but a link.
      mouseCursor: SystemMouseCursors.basic,
      menuChildren: enabled ? _entries(context) : const [],
      semanticLabel: widget.label,
      regionLabel: widget.regionLabel,
      mergeSemantics: widget.mergeSemantics,
      itemBuilder: (context, entry, level, states) {
        final item = entry.data! as MinimalMenuItem;
        final keys = item.shortcut;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _MenuMetrics.itemHeight),
          child: MinimalKitRow(
            states: states,
            label: item.labelWidget ?? Text(item.label),
            icon: item.icon,
            checked: item.selected,
            choosing: choosing,
            destructive: item.isDestructiveAction,
            style: widget.style,
            trailing: keys == null ? null : MinimalKbd.shortcut(keys),
            ring: true,
          ),
        );
      },
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
        child: Container(height: t.hairline, color: t.border),
      ),
      surfaceBuilder: (context, info, items) => minimalKitPresence(
        context,
        info,
        MinimalKitPanel(
          style: widget.style,
          padding: const EdgeInsets.all(MinimalSpacing.s4),
          width: _MenuMetrics.width,
          maxHeight: info.maxSize.height,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
      child: Listener(
        onPointerDown: enabled ? _down : null,
        onPointerMove: enabled ? _move : null,
        onPointerUp: enabled ? _up : null,
        onPointerCancel: enabled ? _up : null,
        child: FocusableActionDetector(
          enabled: enabled,
          onFocusChange: _shown.onFocusChange,
          child: AnimatedContainer(
            duration: MinimalMotion.of(context).fast,
            curve: MinimalMotion.of(context).curve,
            foregroundDecoration: minimalRingFrame(
              t.shapes.small,
              overlayColor: t.foreground.withValues(alpha: _held ? 0.08 : 0),
              ring: _focus && enabled ? t.ring : null,
              gapColor: minimalBackgroundColor(context),
              width: t.focusWidth,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// The menu card's geometry: an item's height, the card's width when a
/// caller states none, the space between the control and the card, and
/// between the card and the screen's edges.
abstract final class _MenuMetrics {
  static const double itemHeight = 32;
  static const double width = 232;
  static const double gap = 4;
  static const double edge = 8;
  static const double chevron = 13;
}

/// The popover's route: a transparent, dismissible barrier and the card
/// laid out against the control that opened it. Minimal motion is a fade,
/// never a scale.
class _PopoverRoute<T> extends PopupRoute<T> {
  _PopoverRoute({
    required this.anchor,
    required this.label,
    required this.dismissLabel,
    required this.width,
    required this.duration,
    required this.themes,
    required this.builder,
    this.style,
  });

  final Rect anchor;
  final String label;

  /// What the scrim is called: a tap on it closes the card.
  final String dismissLabel;
  final double width;
  final Duration duration;
  final CapturedThemes themes;
  final WidgetBuilder builder;
  final MinimalStyle? style;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => dismissLabel;

  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final m = MediaQuery.of(context);
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: CustomSingleChildLayout(
        delegate: _PopoverLayout(
          anchor: anchor,
          width: width,
          direction: Directionality.of(context),
          safe: EdgeInsets.fromLTRB(
            m.padding.left,
            m.padding.top,
            m.padding.right,
            math.max(m.padding.bottom, m.viewInsets.bottom),
          ),
        ),
        child: Semantics(
          container: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: label,
          child: themes.wrap(
            Builder(
              builder: (context) {
                final t = context.minimalTheme;
                final so = RawStyleOf([style, t.components.menu], const {});
                final shape = so.outline(t, RawCorner.medium);
                final type = so.textStyle;
                // The card's [width], or a style's `minimumSize`,
                // `fixedSize` and `maximumSize`, within the room the screen
                // leaves.
                return ConstrainedBox(
                  constraints: so.boxConstraints(
                    BoxConstraints.tightFor(width: width),
                  ),
                  child: DefaultTextStyle(
                    style: minimalMaterialBody(context.minimalTheme),
                    child: Container(
                      decoration: minimalFrame(
                        shape,
                        fill: so.backgroundColor ?? t.card,
                        side: so.borderSide(t.border, t.borderWidth),
                        shadows: so.lift(t, t.shadowMd),
                      ),
                      child: minimalClip(
                        shape,
                        child: DefaultTextStyle(
                          style: type == null ? t.body : t.body.merge(type),
                          child: SingleChildScrollView(child: builder(context)),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(
      CurveTween(curve: MinimalMotion.of(context).curve),
    ),
    child: child,
  );
}

/// Places the card under the control, or above it when the space below is
/// short and the space above is larger; aligned to the control's nearer
/// edge; never past the safe area or the keyboard.
class _PopoverLayout extends SingleChildLayoutDelegate {
  const _PopoverLayout({
    required this.anchor,
    required this.width,
    required this.direction,
    required this.safe,
  });

  final Rect anchor;
  final double width;
  final TextDirection direction;
  final EdgeInsets safe;

  double _top() => safe.top + _MenuMetrics.edge;
  double _bottom(Size size) => size.height - safe.bottom - _MenuMetrics.edge;
  double _below(Size size) => _bottom(size) - anchor.bottom - _MenuMetrics.gap;
  double _above() => anchor.top - _MenuMetrics.gap - _top();

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    // The card sets its own width ([width], or its style's sizes) within
    // the screen's room.
    final w = size.width - safe.horizontal - 2 * _MenuMetrics.edge;
    final room = math.max(_below(size), _above());
    // At least a row's height, unless the screen itself has less room.
    final whole = math.max(0.0, _bottom(size) - _top());
    return BoxConstraints(
      maxWidth: math.max(0, w),
      maxHeight: room.clamp(math.min(MinimalChromeMetrics.row, whole), whole),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final top = _top();
    final lowest = math.max(top, _bottom(size) - childSize.height);
    final y = childSize.height <= _below(size) || _below(size) >= _above()
        ? anchor.bottom + _MenuMetrics.gap
        : anchor.top - _MenuMetrics.gap - childSize.height;
    final minX = safe.left + _MenuMetrics.edge;
    final maxX = math.max(
      minX,
      size.width - safe.right - _MenuMetrics.edge - childSize.width,
    );
    // On the control's leading edge wherever the card fits there (a list
    // from a field starts where the field does), its left in a
    // left-to-right page and its right in a right-to-left one; else ending
    // on its far edge, as from a toolbar's last button.
    final x = direction == TextDirection.ltr
        ? (anchor.left <= maxX ? anchor.left : anchor.right - childSize.width)
        : (anchor.right - childSize.width >= minX
              ? anchor.right - childSize.width
              : anchor.left);
    return Offset(x.clamp(minX, maxX), y.clamp(top, lowest));
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      anchor != old.anchor ||
      width != old.width ||
      direction != old.direction ||
      safe != old.safe;
}

/// The menu's items in the card, and its keys: a menu button's (see
/// [MinimalMenu]). One item at most is the place, the one with the keys,
/// which the pointer moves too; it takes the muted fill, and when a key
/// moved it last the accent ring.
class _MenuSurface extends StatefulWidget {
  const _MenuSurface({required this.items, required this.fromKeys, this.style});

  final MinimalStyle? style;

  final List<MinimalMenuItem> items;

  /// Whether a key opened it: it then starts on the chosen item.
  final bool fromKeys;

  @override
  State<_MenuSurface> createState() => _MenuSurfaceState();
}

class _MenuSurfaceState extends State<_MenuSurface> {
  // The card's own stop, holding the keys while no item has them (a menu
  // the pointer opened, or the pointer gone off the items). Never a Tab
  // stop.
  final FocusNode _card = FocusNode(debugLabel: 'menu', skipTraversal: true);
  late final List<FocusNode> _items = [
    for (final item in widget.items) FocusNode(debugLabel: item.label),
  ];

  // The item with the keys, or null.
  int? _place;

  // Whether the pointer moved the place last: its item keeps the muted fill
  // alone. A key's item adds the accent ring.
  bool _pointer = false;

  @override
  void initState() {
    super.initState();
    for (final (i, node) in _items.indexed) {
      node.addListener(() => _focusMoved(i));
    }
    // Once laid out, so the item can scroll into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final start = widget.fromKeys ? _start(1) : null;
      if (start == null) {
        _card.requestFocus();
      } else {
        _go(start, ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
    });
  }

  @override
  void dispose() {
    _card.dispose();
    for (final node in _items) {
      node.dispose();
    }
    super.dispose();
  }

  void _focusMoved(int i) {
    final has = _items[i].hasPrimaryFocus;
    if (has && _place != i) {
      setState(() => _place = i);
    } else if (!has && _place == i) {
      setState(() => _place = null);
    }
  }

  bool _enabled(int i) => widget.items[i].onPressed != null;

  /// Where the first arrow lands: the chosen item, else the first enabled
  /// one going down, the last going up.
  int? _start(int direction) {
    final chosen = widget.items.indexWhere((item) => item.selected);
    if (chosen >= 0 && _enabled(chosen)) return chosen;
    return _next(direction > 0 ? -1 : widget.items.length, direction);
  }

  /// The next enabled item from [from] in [direction], round the ends; null
  /// when none is enabled.
  int? _next(int from, int direction) {
    final n = widget.items.length;
    for (var step = 1; step <= n; step++) {
      final i = (from + direction * step) % n;
      if (_enabled(i)) return i;
    }
    return null;
  }

  /// The next enabled item after the place whose label starts with the
  /// letter [event] types.
  int? _typed(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return null;
    }
    final letter = event.character?.trim().toLowerCase() ?? '';
    if (letter.isEmpty) return null;
    final from = _place ?? -1;
    final n = widget.items.length;
    for (var step = 1; step <= n; step++) {
      final i = (from + step) % n;
      if (_enabled(i) &&
          widget.items[i].label.trim().toLowerCase().startsWith(letter)) {
        return i;
      }
    }
    return null;
  }

  void _go(int i, ScrollPositionAlignmentPolicy policy) {
    final node = _items[i];
    node.requestFocus();
    final context = node.context;
    if (context != null) {
      Scrollable.ensureVisible(context, alignmentPolicy: policy);
    }
  }

  // Enter and Space take the item through its own press; Escape is the
  // route's.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (_pointer) setState(() => _pointer = false);
    const end = ScrollPositionAlignmentPolicy.keepVisibleAtEnd;
    const start = ScrollPositionAlignmentPolicy.keepVisibleAtStart;
    final place = _place;
    final key = event.logicalKey;
    final (
      int? to,
      ScrollPositionAlignmentPolicy policy,
    ) = key == LogicalKeyboardKey.arrowDown
        ? (place == null ? _start(1) : _next(place, 1), end)
        : key == LogicalKeyboardKey.arrowUp
        ? (place == null ? _start(-1) : _next(place, -1), start)
        : key == LogicalKeyboardKey.home
        ? (_next(-1, 1), start)
        : key == LogicalKeyboardKey.end
        ? (_next(widget.items.length, -1), end)
        : (_typed(event), end);
    if (to == null) {
      return key == LogicalKeyboardKey.arrowDown ||
              key == LogicalKeyboardKey.arrowUp ||
              key == LogicalKeyboardKey.home ||
              key == LogicalKeyboardKey.end
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    _go(to, policy);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final items = widget.items;
    final panel = RawStyleOf([widget.style, t.components.menu], const {});
    // The card's room round its items: a style's `padding`, else 4 px; the
    // rows' corners shrink by it (and the rim) to stay concentric.
    final room =
        panel.paddingIn(context) ?? const EdgeInsets.all(MinimalSpacing.s4);
    final rowShape = MinimalShapes.inset(
      panel.outline(t, RawCorner.medium),
      room.top + panel.borderSide(t.border, t.borderWidth).strokeInset,
    );
    // A menu that picks one announces every item's selected state; a menu
    // of plain actions announces none.
    final choosing = items.any((item) => item.selected);
    return Focus(
      focusNode: _card,
      includeSemantics: false,
      onKeyEvent: _key,
      child: FocusTraversalGroup(
        child: Padding(
          padding: room,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0 && item.startsGroup)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: MinimalSpacing.s4,
                    ),
                    child: Container(height: t.hairline, color: t.border),
                  ),
                // The pointer moves the place: one place, whichever moved
                // it last; off the items, none.
                MouseRegion(
                  onEnter: (_) {
                    if (!mounted || !_enabled(i)) return;
                    if (!_pointer) setState(() => _pointer = true);
                    _items[i].requestFocus();
                  },
                  onExit: (_) {
                    if (mounted && _items[i].hasPrimaryFocus) {
                      _card.requestFocus();
                    }
                  },
                  child: _MenuAction(
                    shape: rowShape,
                    item: item,
                    choosing: choosing,
                    focusNode: _items[i],
                    place: _place == i,
                    ring: _place == i && !_pointer,
                    onPressed: () => Navigator.of(context).pop(i),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One 32 px item. Its box clips the pressable's padded hit area, so two
/// abutting items never take each other's taps. The [place] (the item the
/// keys or the pointer are on) takes the muted fill; the keys' place also
/// the accent [ring], inside its edge so it fits between its neighbours.
class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.item,
    required this.shape,
    required this.choosing,
    required this.focusNode,
    required this.place,
    required this.ring,
    required this.onPressed,
  });

  final MinimalMenuItem item;
  final OutlinedBorder shape;
  final bool choosing;
  final FocusNode focusNode;
  final bool place;
  final bool ring;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // A menu that picks one says its choice as Minimal says one: the chosen
    // item's words in the full ink at medium weight, with its check, and the
    // others muted.
    final ink = item.isDestructiveAction
        ? t.destructiveText
        : choosing && !item.selected
        ? t.mutedForeground
        : t.foreground;
    final enabled = item.onPressed != null;
    final shortcut = item.shortcut;
    final icon = item.icon;
    final rowHeight = math.max(
      _MenuMetrics.itemHeight,
      minimalTapTargetHeight(context),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: rowHeight),
      child: MinimalPaintsFocus(
        child: MinimalPressable(
          focusNode: focusNode,
          tapTarget: false,
          onPressed: enabled ? onPressed : null,
          enabled: enabled,
          shape: shape,
          selected: choosing ? item.selected : null,
          child: Container(
            constraints: BoxConstraints(minHeight: rowHeight),
            decoration: minimalFrame(shape, fill: place ? t.muted : null),
            foregroundDecoration: minimalFrame(
              shape,
              side: ring
                  ? minimalLineSide(
                      t.ring,
                      t.focusWidth,
                    ).copyWith(strokeAlign: BorderSide.strokeAlignInside)
                  : BorderSide.none,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MinimalSpacing.s8,
                vertical: MinimalSpacing.s4,
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    minimalGlyph(
                      icon,
                      size: MinimalIconSize.i16,
                      color: item.isDestructiveAction
                          ? t.destructiveText
                          : t.mutedForeground,
                    ),
                    const SizedBox.square(dimension: MinimalSpacing.s8),
                  ],
                  Expanded(
                    child: switch (item.labelWidget) {
                      final Text words => minimalCapLabel(
                        minimalText(
                          words,
                          style:
                              (item.selected ? t.bodySmall.medium : t.bodySmall)
                                  .c(ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          semanticsLabel: item.label,
                        ),
                      ),
                      final words? => minimalText(
                        words,
                        style:
                            (item.selected ? t.bodySmall.medium : t.bodySmall)
                                .c(ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        semanticsLabel: item.label,
                      ),
                      null => minimalCapLabel(
                        Text(
                          item.label,
                          style:
                              (item.selected ? t.bodySmall.medium : t.bodySmall)
                                  .c(ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    },
                  ),
                  if (shortcut != null) ...[
                    const SizedBox.square(dimension: MinimalSpacing.s8),
                    MinimalKbd.shortcut(shortcut),
                  ],
                  if (item.selected) ...[
                    const SizedBox.square(dimension: MinimalSpacing.s8),
                    // The chosen row's check is in its words' ink, not the accent's.
                    MinimalGlyph(
                      RawGlyph.check,
                      size: MinimalIconSize.i16,
                      color: ink,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
