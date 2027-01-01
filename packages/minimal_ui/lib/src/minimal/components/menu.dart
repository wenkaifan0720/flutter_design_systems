/// A menu, and the card that opens beside a control.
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

/// An item of a [MinimalMenu].
///
/// ```dart
/// MinimalMenuItem('Rename', icon: Icon(LucideIcons.pencil), shortcut: const SingleActivator(LogicalKeyboardKey.keyR), onPressed: rename)
/// ```
@immutable
class MinimalMenuItem {
  /// An item labelled [label].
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

  /// The label. Typing its first letter goes to the item.
  final String label;

  /// Something to show in place of [label], which a screen reader still reads.
  final Widget? labelWidget;

  /// Called when it is chosen, after the menu has closed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it is the chosen one, in a menu to choose from. It has a check
  /// mark.
  final bool selected;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;

  /// Whether it starts a new group, with a line above it.
  final bool startsGroup;

  /// Its shortcut, shown at the end. Your app sets up the shortcut itself.
  final MenuSerializableShortcut? shortcut;
}

/// What opens a [MinimalMenu].
enum MinimalMenuTrigger {
  /// A tap.
  tap,

  /// A long press or a right click. A tap is still the child's own.
  longPress,
}

/// A menu that opens beside its [child], with things to do or to choose from.
///
/// [MinimalMenu.button] has a button of its own. For the menu of a long press
/// or a right click, set [trigger]. To open a menu from any other control use
/// [showMinimalMenu].
///
/// ```dart
/// MinimalMenu(semanticLabel: 'Habit actions', items: [MinimalMenuItem('Rename', onPressed: rename)], child: moreGlyph)
/// ```
class MinimalMenu extends StatefulWidget {
  /// A menu that opens from [child].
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

  /// A menu with a button: only [icon], or [icon] and [text].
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

  /// The items.
  final List<MinimalMenuItem> items;

  /// With [MinimalMenuTrigger.longPress], the name for a screen reader of a
  /// [child] that holds several things; null reads those. Not used with
  /// [mergeSemantics].
  final String? regionLabel;

  /// With [MinimalMenuTrigger.longPress], whether a screen reader reads [child]
  /// as one thing, such as a message.
  final bool mergeSemantics;

  /// What the menu opens from, such as an icon. With [MinimalMenuTrigger.tap]
  /// the menu makes it a button, so don't pass one.
  final Widget? child;

  /// What opens it.
  final MinimalMenuTrigger trigger;

  /// The name for a screen reader, of the control and of the open menu;
  /// [MinimalLocalizations.moreActions] when null.
  final String? semanticLabel;

  /// The icon of a [MinimalMenu.button].
  final Widget? icon;

  /// The label of a [MinimalMenu.button]; null shows only the icon.
  final Widget? text;

  /// Whether a [MinimalMenu.button] has the height of a small button.
  final bool small;

  /// The style of the menu, over [MinimalComponentThemes.menu].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// Opens a card beside [anchor] with what [builder] returns, and returns what
  /// it was closed with; null when it was dismissed. For a card with a button
  /// use a `MinimalPopover`.
  ///
  /// [anchor] is where the control is on the screen.
  static Future<T?> popover<T>(
    BuildContext context, {
    required Rect anchor,
    required String semanticLabel,
    required WidgetBuilder builder,
    double width = _MenuMetrics.width,
    MinimalStyle? style,
  }) => minimalPopover(
    context,
    anchor: anchor,
    semanticLabel: semanticLabel,
    builder: builder,
    width: width,
    style: style,
  );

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

/// Opens a menu beside [anchor], the place of a control on the screen. The
/// chosen item is called after the menu has closed.
///
/// It is [width] wide, or as wide as [anchor] when that is wider. [style] is as
/// [MinimalMenu.style].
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
  final chosen = await minimalPopover<int>(
    context,
    isMenu: true,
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
    setState(() => _open = true);
    await showMinimalMenu(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      items: widget.items,
      semanticLabel:
          widget.semanticLabel ?? MinimalLocalizations.of(context).moreActions,
      style: widget.style,
    );
    if (mounted) setState(() => _open = false);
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
        child: RawOpener(
          isOpen: _open,
          child: MinimalPressable(
            onPressed: _show,
            enabled: widget.items.isNotEmpty,
            semanticLabel:
                widget.semanticLabel ??
                MinimalLocalizations.of(context).moreActions,
            shape: text == null ? t.shapes.small : _pill(t),
            child: child,
          ),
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

/// The shape of a button with a label.
OutlinedBorder _pill(MinimalThemeData t) =>
    MinimalShapes.inset(t.shapes.small, 1);

/// The menu of a right click or a held finger on [child], which has places of
/// its own for the keyboard, such as the cells of a table. [region] names that
/// area for a screen reader.
Widget minimalContextMenuOf({
  required List<MinimalMenuItem> items,
  required String label,
  required String? region,
  required Widget child,
}) => _MinimalContextMenu(
  items: items,
  regionLabel: region,
  mergeSemantics: false,
  label: label,
  style: null,
  takesFocus: false,
  child: child,
);

/// The menu of a long press or a right click on [child].
class _MinimalContextMenu extends StatefulWidget {
  const _MinimalContextMenu({
    required this.items,
    required this.regionLabel,
    required this.mergeSemantics,
    required this.label,
    required this.style,
    this.takesFocus = true,
    required this.child,
  });

  final List<MinimalMenuItem> items;
  final String? regionLabel;
  final bool mergeSemantics;
  final String label;
  final MinimalStyle? style;

  /// Whether Tab reaches [child] itself, which then shows that it is held.
  final bool takesFocus;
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
      child: !widget.takesFocus
          ? widget.child
          : Listener(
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
                    overlayColor: t.foreground.withValues(
                      alpha: _held ? 0.08 : 0,
                    ),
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

/// Sizes of a menu.
abstract final class _MenuMetrics {
  static const double itemHeight = 32;
  static const double width = 232;
  static const double gap = 4;
  static const double edge = 8;
  static const double chevron = 13;
}

/// [MinimalMenu.popover]. With [isWhole] the card may cover its control when
/// neither side has enough room. With [isMenu] Tab closes it. [opener] is where
/// the control stands that opens it; [context] when null. [tallest] is the height
/// of a card that gets shorter while it is open: its place is chosen for it, so
/// that its top stays where it is.
Future<T?> minimalPopover<T>(
  BuildContext context, {
  required Rect anchor,
  required String semanticLabel,
  required WidgetBuilder builder,
  double width = _MenuMetrics.width,
  MinimalStyle? style,
  bool isWhole = false,
  bool isMenu = false,
  BuildContext? opener,
  double tallest = 0,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  // The route mounts on the ROOT navigator, which may sit above a host
  // that knows nothing of Minimal; carry the inherited themes across,
  // as showDialog and showModalBottomSheet do. The card itself is built
  // inside them too, so its surface and its content read one scope.
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  // From a control in a popover (a select in a filter popover), the popover
  // stays open under it.
  return minimalFocusBack(
    opener ?? context,
    () => RawPopover.stayOpenWhile(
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
          isWhole: isWhole,
          tabCloses: isMenu,
          tallest: tallest,
        ),
      ),
    ),
  );
}

/// Gives the keys back where they were once what [open] opened is closed. A
/// finger or a mouse leaves the control at [opener], which opened it, without
/// them: Escape gives them to it.
Future<T?> minimalFocusBack<T>(
  BuildContext opener,
  Future<T?> Function() open,
) {
  final returnTo = FocusManager.instance.primaryFocus;
  final control = _openerAt(opener);
  return open().whenComplete(() {
    final escaped = HardwareKeyboard.instance.isLogicalKeyPressed(
      LogicalKeyboardKey.escape,
    );
    final to = escaped && returnTo is FocusScopeNode ? control : returnTo;
    if (to != null && (to.context?.mounted ?? false) && to.canRequestFocus) {
      to.requestFocus();
    }
  });
}

/// The control at [context], which opens something: the first in it that takes
/// the focus, or the one it stands in.
FocusNode? _openerAt(BuildContext context) {
  final around = Focus.maybeOf(context, scopeOk: true, createDependency: false);
  if (around == null) return null;
  bool takes(FocusNode node) =>
      node is! FocusScopeNode && node.canRequestFocus && !node.skipTraversal;
  bool isIn(FocusNode node) {
    var found = false;
    node.context?.visitAncestorElements((element) {
      found = identical(element, context);
      return !found;
    });
    return found;
  }

  for (final node in around.descendants) {
    if (takes(node) && isIn(node)) return node;
  }
  return takes(around) ? around : null;
}

class _PopoverRoute<T> extends PopupRoute<T> with RawMenuRoute<T> {
  _PopoverRoute({
    required this.anchor,
    required this.label,
    required this.dismissLabel,
    required this.width,
    required this.duration,
    required this.themes,
    required this.builder,
    this.style,
    this.isWhole = false,
    this.tabCloses = false,
    this.tallest = 0,
  });

  final Rect anchor;
  final String label;

  /// The name of the area around the card, where a tap closes it.
  final String dismissLabel;
  final double width;
  final Duration duration;
  final CapturedThemes themes;
  final WidgetBuilder builder;
  final MinimalStyle? style;
  final bool isWhole;
  final double tallest;

  // For a menu; in another card Tab moves on.
  @override
  final bool tabCloses;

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
          // What is typed stays in view over an on-screen keyboard.
          isWhole: isWhole && m.viewInsets.bottom == 0,
          tallest: tallest,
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

/// Places the card below its control, or above it when there is more room.
class _PopoverLayout extends SingleChildLayoutDelegate {
  const _PopoverLayout({
    required this.anchor,
    required this.width,
    required this.direction,
    required this.isWhole,
    required this.tallest,
    required this.safe,
  });

  final Rect anchor;
  final double width;
  final TextDirection direction;
  final bool isWhole;
  final double tallest;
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
      maxHeight: isWhole
          ? whole
          : room.clamp(math.min(MinimalChromeMetrics.row, whole), whole),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final top = _top();
    final most = getConstraintsForChild(BoxConstraints.tight(size)).maxHeight;
    final height = math.max(childSize.height, math.min(tallest, most));
    final lowest = math.max(top, _bottom(size) - height);
    final y = height <= _below(size) || _below(size) >= _above()
        ? anchor.bottom + _MenuMetrics.gap
        : anchor.top - _MenuMetrics.gap - height;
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
      isWhole != old.isWhole ||
      tallest != old.tallest ||
      safe != old.safe;
}

/// The items of the menu, and its keys.
class _MenuSurface extends StatefulWidget {
  const _MenuSurface({required this.items, required this.fromKeys, this.style});

  final MinimalStyle? style;

  final List<MinimalMenuItem> items;

  /// Whether a key opened it; it then starts at the chosen item.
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

  final RawTypedLetters _letters = RawTypedLetters(inMenu: true);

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
      final start = widget.fromKeys ? _chosen ?? _next(-1, 1) : null;
      if (start == null) {
        _card.requestFocus();
      } else {
        _go(start, ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
    });
  }

  @override
  void dispose() {
    _letters.dispose();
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

  /// The index of the chosen item, unless it is disabled.
  int? get _chosen {
    final chosen = widget.items.indexWhere((item) => item.selected);
    return chosen >= 0 && _enabled(chosen) ? chosen : null;
  }

  /// The item an arrow key goes to.
  int? _step(int direction) => _next(
    _place ?? _chosen ?? (direction > 0 ? -1 : widget.items.length),
    direction,
  );

  /// The next item from [from] that isn't disabled, starting again at the other
  /// end; null when all are.
  int? _next(int from, int direction) {
    final n = widget.items.length;
    for (var step = 1; step <= n; step++) {
      final i = (from + direction * step) % n;
      if (_enabled(i)) return i;
    }
    return null;
  }

  /// The item that the letter of [event] goes to.
  int? _typed(KeyEvent event) {
    final letter = RawTypedLetters.letterOf(event);
    if (letter == null) return null;
    return _letters.next(letter, [
      for (final (i, item) in widget.items.indexed)
        _enabled(i) ? item.label.trim() : null,
    ], _place ?? -1);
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
    final key = event.logicalKey;
    final (
      int? to,
      ScrollPositionAlignmentPolicy policy,
    ) = key == LogicalKeyboardKey.arrowDown
        ? (_step(1), end)
        : key == LogicalKeyboardKey.arrowUp
        ? (_step(-1), start)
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
        policy: ReadingOrderTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
        child: Padding(
          padding: room,
          child: RawMenuSemantics(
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
                      style: widget.style,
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
      ),
    );
  }
}

/// An item. [place] says whether it is the current one, [ring] whether it shows
/// the focus.
class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.item,
    required this.shape,
    required this.style,
    required this.choosing,
    required this.focusNode,
    required this.place,
    required this.ring,
    required this.onPressed,
  });

  final MinimalMenuItem item;
  final OutlinedBorder shape;
  final MinimalStyle? style;
  final bool choosing;
  final FocusNode focusNode;
  final bool place;
  final bool ring;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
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
          builder: (context, states) {
            // A menu that picks one says its choice as Minimal says one: the
            // chosen item's words in the full ink at medium weight, with its
            // check, and the others muted. Held, an item is darker, and its words
            // are in the full ink too.
            final ink = item.isDestructiveAction
                ? t.destructiveText
                : choosing &&
                      !item.selected &&
                      !states.contains(WidgetState.pressed)
                ? t.mutedForeground
                : t.foreground;
            final so = RawStyleOf([style, t.components.menu], states);
            final type = so.text(
              item.selected ? t.bodySmall.medium : t.bodySmall,
              ink,
            );
            return Container(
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
                        size: so.iconSize ?? MinimalIconSize.i16,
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
                            style: type,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            semanticsLabel: item.label,
                          ),
                        ),
                        final words? => minimalText(
                          words,
                          style: type,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          semanticsLabel: item.label,
                        ),
                        null => minimalCapLabel(
                          Text(
                            item.label,
                            style: type,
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
            );
          },
        ),
      ),
    );
  }
}
