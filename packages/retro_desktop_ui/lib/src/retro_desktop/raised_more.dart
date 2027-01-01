// More raised parts: a menu bar, a side sheet, an action sheet, a popover, a hover card and the toaster that
// stacks snack bars. All but the action sheet stand on ui_core's behaviour (menus and their keys, the sheet's route,
// the anchored overlay, the toast queue); this file paints them as the period's
// desktop raised things: the machine's grey, an outline, the hard shadow, the highlight for the keyboard's row.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:ui_core/ui_core.dart';

import 'acts.dart';
import 'behavior.dart' show RetroDesktopMotion;
import 'controls.dart';
import 'frames.dart';

import 'glyphs.dart';
import 'parts/common.dart';
import 'parts/presence.dart';
import 'parts/modal.dart';
import 'parts/layout.dart'
    show RetroDesktopReach, retroDesktopHugMost, retroDesktopHugs;
import 'press.dart';
import 'raised.dart';
import 'route_theme.dart';
import 'theme.dart';
import 'parts/caps.dart';
import 'parts/glyph.dart' show retroDesktopGlyph;
import 'tokens.dart';
import 'parts/words.dart';
import 'component_themes.dart' show RetroDesktopStyle;
import 'parts/face.dart' show retroDesktopPartStyled;
import 'parts/status_bar.dart';

/// The panel of a menu.
Widget _panel(
  BuildContext context,
  RawPopoverInfo info,
  Widget child, {
  double minWidth = 180,
  double? maxWidth,
  EdgeInsetsGeometry padding = const EdgeInsets.all(RetroDesktopSpacing.s4),
}) => RetroDesktopPresence(
  animation: info.animation,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: minWidth,
      maxWidth: maxWidth == null
          ? info.maxSize.width
          : maxWidth.clamp(0, info.maxSize.width),
      maxHeight: info.maxSize.height,
    ),
    child: retroDesktopPanel(context, padding: padding, child: child),
  ),
);

/// A menu bar at the top of an app or a window. Each label opens its menu, and one can move through them with the arrow
/// keys.
///
/// ```dart
/// RetroDesktopMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', shortcut: 'Ctrl+N', onPressed: () {})])])
/// ```
class RetroDesktopMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const RetroDesktopMenuBar({
    super.key,
    this.style,
    required this.menus,
    this.semanticLabel,
    this.leading,
    this.trailing,
  });

  /// The menus.
  final List<RawMenuEntry> menus;

  /// The name for a screen reader; null takes one in the app's language.
  final String? semanticLabel;

  /// What is before the menus, such as the app's logo.
  final Widget? leading;

  /// What is at the end, such as a button.
  final Widget? trailing;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).menuBarTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    // An alert that opens closes the bar's open menu.
    return RetroDesktopClosesUnderModal(child: _bar(context, t, c));
  }

  Widget _bar(
    BuildContext context,
    RetroDesktopThemeData t,
    RetroDesktopColors c,
  ) {
    final ground = t.chisel ? c.platinum : c.paper;
    // Across the top of a phone's screen it stands under the status bar, its paper behind it; in a window it stands
    // where the window has it.
    final under = RetroDesktopWindowScope.maybeOf(context) == null
        ? MediaQuery.paddingOf(context).top
        : 0.0;
    return RawMenuBar(
      menus: menus,
      // One row lit, the keys' or the pointer's, whichever moved last (retroDesktopMenuRowHighlighted,
      // RetroDesktopPointerFocus): ui_core's own highlight also hands the keys to a row that comes to stand under a
      // resting pointer, so a menu opened from the keys would light the row under the mouse, not its first; the
      // period's menus (and a desktop's today) wait for the pointer to move.
      highlightFollowsPointer: false,
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).menuBarLabel,
      // An alert stands below the bar, however many rows it wraps to.
      barBuilder: (context, items) => RetroDesktopBarFoot(
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: retroDesktopStatusBarOver(ground),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ground,
              border: Border(bottom: BorderSide(color: c.control)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                RetroDesktopSpacing.s4,
                under,
                RetroDesktopSpacing.s4,
                0,
              ),
              // Where the titles outrun the bar (large text on a phone), they wrap onto a second row between the mark
              // and the trailing action, as a narrow window's menu bar did: scrolled across, the last titles stood out of
              // sight with nothing to say they were there.
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  children: [
                    if (leading case final leading?)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: RetroDesktopSpacing.s6,
                          end: RetroDesktopSpacing.s6,
                        ),
                        child: leading,
                      ),
                    if (box.hasBoundedWidth)
                      Expanded(child: Wrap(children: items))
                    else
                      ...items,
                    // A button in the bar stands off its edges, whatever the text size,
                    // as far in from its end as the mark stands from its start.
                    if (trailing case final trailing?)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: RetroDesktopSpacing.s2,
                          bottom: RetroDesktopSpacing.s2,
                          end: RetroDesktopSpacing.s6,
                        ),
                        child: trailing,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s4),
        child: SizedBox(height: 1, child: ColoredBox(color: c.outline)),
      ),
      // A menu is as wide as its longest item and its keys, under its title; a row's label takes what is left of
      // that, so without the measure every menu ran the screen's width.
      // A bar's menu hangs from the bar itself, its top line the bar's bottom line (ui_core leaves 4 between an anchor
      // and its surface, which showed a sliver of the page between bar and menu; 4 up, the two lines stood as one 2 px
      // edge).
      surfaceBuilder: (context, info, items) => Transform.translate(
        offset: switch (info.side) {
          RawPopoverSide.below => const Offset(0, -5),
          RawPopoverSide.above => const Offset(0, 5),
          _ => Offset.zero,
        },
        child: _panel(
          context,
          info,
          maxWidth: 360,
          // The lit row runs from rim to rim, the period's bar across the menu (inset 4, it was a modern chip).
          padding: const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s4),
          IntrinsicWidth(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        final enabled = !states.contains(WidgetState.disabled);
        // In a menu one row is lit, the keyboard's or the pointer's, whichever moved last
        // (retroDesktopMenuRowHighlighted): opened by a click, the focus ui_core puts on the first row lit it before the
        // pointer came near, and it read as chosen; and the pointer resting on one row while the keys moved to
        // another lit both.
        final lit =
            states.contains(WidgetState.selected) ||
            (level == RawMenuLevel.bar &&
                states.contains(WidgetState.pressed)) ||
            (level == RawMenuLevel.menu &&
                retroDesktopMenuRowHighlighted(states, enabled: enabled));
        if (level == RawMenuLevel.bar) {
          return RetroDesktopHighlight(
            shape: retroDesktopItemShape(t),
            focused: states.contains(WidgetState.focused) && !lit,
            inside: true,
            child: retroDesktopHighlightRow(
              context,
              highlighted: lit,
              enabled: enabled,
              padding: const EdgeInsets.symmetric(
                horizontal: RetroDesktopSpacing.s10,
                vertical: RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
              ),
              // A short title ("File") still spans a finger's width, centred.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: math.max(0, RetroDesktopReach.least(context) - 20),
                ),
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  style: t.textTheme.chrome.copyWith(
                    color: lit
                        ? c.onHighlight
                        : (enabled ? c.text : c.textTertiary),
                  ),
                  child: RetroDesktopCaps(
                    entry.labelWidget ?? Text(entry.label),
                  ),
                ),
              ),
            ),
          );
        }
        // A menu with a choice: its checked row, unlit, stands in the look's held well, as a chosen toggle does,
        // seen at a glance beside the row the pointer or the keyboard lights in the highlight's bar. The pointer
        // takes the keys' place as it moves, so the keys go on from the row it lit.
        final ink = lit ? c.onHighlight : (enabled ? c.text : c.textTertiary);
        return RetroDesktopPointerFocus(
          enabled: enabled,
          child: retroDesktopHeldWell(
            t,
            held: entry.checked == true && !lit,
            sink: false,
            child: retroDesktopHighlightRow(
              context,
              highlighted: lit,
              enabled: enabled,
              shape: const RoundedRectangleBorder(),
              padding: const EdgeInsets.symmetric(
                horizontal: RetroDesktopSpacing.s12,
                vertical: RetroDesktopSpacing.s6 + RetroDesktopSpacing.px,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    child: entry.checked == true
                        ? const RetroDesktopGlyph(RawGlyph.check, size: 14)
                        : null,
                  ),
                  if (entry.leading case final leading?) ...[
                    retroDesktopGlyph(leading, size: 18, color: ink),
                    const SizedBox(width: RetroDesktopSpacing.s8),
                  ] else if (_glyphsBeside(entry, menus))
                    // The glyph column's room: a glyph (18) and its gap.
                    const SizedBox(width: 18 + RetroDesktopSpacing.s8),
                  // A menu's rows in the chrome's face, as every other menu's and the bar's titles are.
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: t.textTheme.chrome.copyWith(color: ink),
                      child: RetroDesktopCaps(
                        entry.labelWidget ?? Text(entry.label),
                      ),
                    ),
                  ),
                  if (entry.shortcut != null) ...[
                    const SizedBox(width: RetroDesktopSpacing.s16),
                    Text(
                      entry.shortcut!,
                      style: t.textTheme.small.copyWith(
                        color: lit ? c.onHighlight : c.textSecondary,
                      ),
                    ),
                  ],
                  if (entry.children != null) ...[
                    const SizedBox(width: RetroDesktopSpacing.s8),
                    RetroDesktopTriangleMark(
                      Directionality.of(context) == TextDirection.rtl
                          ? AxisDirection.left
                          : AxisDirection.right,
                      size: 8,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<RawMenuEntry>('menus', menus))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// Whether a glyph stands in the menu of [entries], or of one of its submenus, that [entry] is in.
bool _glyphsBeside(RawMenuEntry entry, List<RawMenuEntry> entries) =>
    entries.contains(entry)
    ? entries.any((e) => e.leading != null)
    : entries.any((e) => _glyphsBeside(entry, e.children ?? const []));

/// A panel at the side of the screen, such as for filters. Open it with [showRetroDesktopSheet].
///
/// What is behind it can't be used while it is open.
///
/// ```dart
/// RetroDesktopSheet(title: Text('Filters'), child: filters)
/// ```
class RetroDesktopSheet extends StatelessWidget {
  /// A panel called [title].
  const RetroDesktopSheet({
    super.key,
    this.style,
    required this.title,
    required this.child,
    this.onClose,
    this.icon,
  });

  /// The title.
  final Widget title;

  /// What is in it; it scrolls when it is too high.
  final Widget child;

  /// Called when the close button is pressed; null shows no such button.
  final VoidCallback? onClose;

  /// The icon before the title.
  final Widget? icon;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) => RetroDesktopWindowScope(
    active: true,
    compact: false,
    child: RetroDesktopWindow(
      title: title,
      icon: icon,
      onClose: onClose,
      // The window's height is what it is given (a phone's screen, a desk's up to the screen): what it holds scrolls
      // inside it. Laid out at its own height it ran past the screen with nothing to scroll.
      fills: true,
      child: SingleChildScrollView(child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null));
  }
}

/// Opens a [RetroDesktopSheet] at the [edge] of the screen, and returns what it was closed with.
///
/// [icon] is before the title.
Future<T?> showRetroDesktopSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 360,
  Widget? icon,
}) {
  // The theme round the button that opens it, in the page's colours, as the look's other windows take.
  final dressed = retroDesktopRouteTheme(context, rootNavigator: false);
  return Navigator.of(context).push<T>(
    _SideSheetRoute<T>(
      edge: edge,
      width: width,
      semanticLabel: title,
      // Nothing behind a window is dimmed (the look's stacking law).
      barrierColor: const Color(0x00000000),
      time: RetroDesktopMotion.of(context).travel,
      // A window standing on the desk, 8 off the screen's edges and the bar above it, its shadow showing: against the
      // top bar its top line doubled the bar's into one heavy rule. On a desk it is as tall as what it holds, from the
      // top, up to the screen's height (stretched to the foot, a short form stood over a tall empty grey window); on a
      // phone it runs the screen's height, as a phone's sheet does. Where a menu bar runs across the screen it stands
      // 8 below the bar, as an alert does: nothing the look raises covers the bar.
      builder: (context, sheet) => dressed(
        Builder(
          builder: (context) {
            final window = RetroDesktopSheet(
              title: Text(title),
              icon: icon,
              onClose: sheet.close,
              child: builder(context),
            );
            return ValueListenableBuilder<double>(
              valueListenable: retroDesktopBarFoot,
              builder: (context, foot, child) => Padding(
                padding: EdgeInsets.fromLTRB(
                  RetroDesktopSpacing.s8,
                  foot + RetroDesktopSpacing.s8,
                  RetroDesktopSpacing.s8,
                  RetroDesktopSpacing.s8,
                ),
                child: child,
              ),
              child: RetroDesktopTheme.of(context).desk
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(child: _AsTallAsItHolds(child: window)),
                      ],
                    )
                  : window,
            );
          },
        ),
      ),
    ),
  );
}

// The window at its own height, up to the height it is given: measured once with room to spare, then laid out at the
// lesser. (IntrinsicHeight can't ask the title bar, a LayoutBuilder.)
class _AsTallAsItHolds extends SingleChildRenderObjectWidget {
  const _AsTallAsItHolds({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAsTallAsItHolds();
}

class _RenderAsTallAsItHolds extends RenderProxyBox {
  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    final height = constraints.constrainHeight(child.size.height);
    child.layout(constraints.tighten(height: height), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final natural = child.getDryLayout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
    );
    return constraints.constrain(
      child.getDryLayout(
        constraints.tighten(
          height: constraints.constrainHeight(natural.height),
        ),
      ),
    );
  }
}

// A side sheet is one of the look's modal windows: the window under it is no longer the front one. It stands at once,
// or with a travel set, moves on ui_core's spring within it.
class _SideSheetRoute<T> extends RawSideSheetRoute<T>
    with RetroDesktopModalRoute<T>, RetroDesktopRouteStill<T> {
  _SideSheetRoute({
    required super.builder,
    super.edge,
    super.width,
    super.barrierColor,
    super.semanticLabel,
    required Duration time,
  }) : retroDesktopTime = time,
       super(
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: retroDesktopRouteStiffness(time),
         ),
       );

  @override
  final Duration retroDesktopTime;
}

/// An action of a [RetroDesktopActionSheet].
@immutable
class RetroDesktopActionSheetAction {
  /// An action called [label].
  const RetroDesktopActionSheetAction(
    this.label, {
    required this.onPressed,
    this.destructive = false,
    this.icon,
  });

  /// Its label.
  final String label;

  /// Called when pressed.
  final VoidCallback onPressed;

  /// Whether it deletes something.
  final bool destructive;

  /// The icon before its label.
  final Widget? icon;
}

/// A few actions for one thing, at the bottom of a phone, or in a window from 1024 wide. Open it with
/// [showRetroDesktopActionSheet].
///
/// ```dart
/// RetroDesktopActionSheet(title: Text('Project notes'), actions: [RetroDesktopActionSheetAction('Duplicate', onPressed: () {}), RetroDesktopActionSheetAction('Delete', destructive: true, onPressed: () {})], cancelLabel: Text('Cancel'), onCancel: () {})
/// ```
class RetroDesktopActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const RetroDesktopActionSheet({
    super.key,
    this.style,
    required this.actions,
    this.title,
    this.message,
    this.cancelLabel,
    this.onCancel,
  });

  /// The actions.
  final List<RetroDesktopActionSheetAction> actions;

  /// What they are for.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// The label of the cancel button; null shows none.
  final Widget? cancelLabel;

  /// Called when the cancel button is pressed.
  final VoidCallback? onCancel;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Semantics(
            header: true,
            child: RetroDesktopSlotText(
              title!,
              textAlign: TextAlign.center,
              style: t.textTheme.chrome.copyWith(color: t.colors.text),
            ),
          ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: RetroDesktopSpacing.s2),
            child: RetroDesktopSlotText(
              message!,
              textAlign: TextAlign.center,
              style: t.textTheme.meta,
            ),
          ),
        if (title != null || message != null)
          const SizedBox(height: RetroDesktopSpacing.s12),
        for (final a in actions)
          Padding(
            padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s6),
            // A destructive action is never the sheet's default: a plain button with the stop sign.
            child: a.destructive
                ? RetroDesktopButton(
                    Text(a.label),
                    isDestructiveAction: true,
                    icon: a.icon,
                    wide: true,
                    onPressed: a.onPressed,
                  )
                : RetroDesktopButton(
                    Text(a.label),
                    wide: true,
                    icon: a.icon,
                    onPressed: a.onPressed,
                  ),
          ),
        if (cancelLabel != null) ...[
          const SizedBox(height: RetroDesktopSpacing.s6),
          RetroDesktopButton(cancelLabel!, wide: true, onPressed: onCancel),
        ],
      ],
    );
    // From 600 up the choices stand in one column a form cell wide, in the
    // middle of the sheet, not across it.
    if (!retroDesktopHugs(context)) return column;
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: retroDesktopHugMost),
        child: column,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<RetroDesktopActionSheetAction>('actions', actions))
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'cancelLabel',
          retroDesktopPlainText(cancelLabel),
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel));
  }
}

/// Opens a [RetroDesktopActionSheet], which closes when an action is chosen, before that is called.
///
/// [cancelLabel] is the label of the cancel button; null says "Cancel" in the app's language.
Future<void> showRetroDesktopActionSheet(
  BuildContext context, {
  required List<RetroDesktopActionSheetAction> actions,
  String? title,
  String? message,
  String? cancelLabel,
}) => showRetroDesktopBottomSheet<void>(
  context,
  // In the sheet's own window (its plate, rim and hard shadow, at the foot or a wide screen's centre): the choices
  // alone stood bare over the page, at its top, with nothing behind them.
  builder: (sheet) => RetroDesktopBottomSheet(
    child: RetroDesktopActionSheet(
      title: switch (title) {
        final v? => Text(v),
        _ => null,
      },
      message: switch (message) {
        final v? => Text(v),
        _ => null,
      },
      cancelLabel: Text(
        cancelLabel ?? RawWidgetsLocalizations.of(sheet).cancelButtonLabel,
      ),
      onCancel: () => Navigator.of(sheet).pop(),
      actions: [
        for (final a in actions)
          RetroDesktopActionSheetAction(
            a.label,
            icon: a.icon,
            destructive: a.destructive,
            onPressed: () {
              Navigator.of(sheet).pop();
              a.onPressed();
            },
          ),
      ],
    ),
  ),
);

/// A panel with a few controls or a text, which opens beside a button.
///
/// A press outside or Escape closes it.
///
/// ```dart
/// RetroDesktopPopover(label: Text('Share'), content: (context) => const Text('Anyone with the link can view'))
/// ```
class RetroDesktopPopover extends StatelessWidget {
  /// A panel that shows [content].
  const RetroDesktopPopover({
    super.key,
    this.style,
    required this.content,
    this.label,
    this.icon,
    this.anchorBuilder,
    this.width = 280,
    this.align = RawPopoverAlign.start,
    this.semanticLabel,
  }) : assert(label != null || anchorBuilder != null);

  /// Builds what is in the panel.
  final WidgetBuilder content;

  /// The label of the button; null with an [anchorBuilder].
  final Widget? label;

  /// The icon of the button.
  final Widget? icon;

  /// Builds a button of your own; call `toggle` when it is pressed.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)?
  anchorBuilder;

  /// The greatest width of the panel.
  final double width;

  /// The side of the button that the panel keeps to.
  final RawPopoverAlign align;

  /// The name of the panel for a screen reader; null reads the [label].
  final String? semanticLabel;

  // An alert that opens closes the popover.

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).popoverTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) =>
      RetroDesktopClosesUnderModal(child: _popover(context));

  Widget _popover(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel ?? retroDesktopPlainText(label),
    // The panel keeps its own width under a wide anchor.
    placement: RawPopoverPlacement(align: align, matchAnchorWidth: false),
    anchorBuilder: (context, a) =>
        anchorBuilder?.call(context, a.toggle, a.isOpen) ??
        RetroDesktopButton(label!, wide: true, icon: icon, onPressed: a.toggle),
    overlayBuilder: (context, info) => _panel(
      context,
      info,
      SingleChildScrollView(child: content(context)),
      minWidth: 0,
      maxWidth: width,
      padding: const EdgeInsets.all(RetroDesktopSpacing.s12),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(ObjectFlagProperty<WidgetBuilder>.has('content', content))
      ..add(
        StringProperty(
          'label',
          retroDesktopPlainText(label),
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 280))
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
