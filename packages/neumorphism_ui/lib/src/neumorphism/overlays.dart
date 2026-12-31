// Overlays on ui_core's behaviours: the popover and hover card, the side sheet, the command palette, the menu bar and
// the toaster. ui_core owns focus, keys, semantics and timing; every pixel here is the look's: the raised panel, the
// row pressed in, the keyboard's ring.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'frames.dart';
import 'helpers/panel.dart';
import 'helpers/pointer_depth.dart';
import 'helpers/veil.dart';
import 'localizations.dart';
import 'ornaments.dart';
import 'raised.dart';
import 'chrome_metrics.dart';
import 'route_theme.dart';
import 'theme.dart';
import 'helpers/reach.dart' show neumorphicAtEnd;
import 'helpers/cap_label.dart';
import 'helpers/actions.dart' show NeumorphicActionBar;
import 'helpers/relief.dart';
import 'styled.dart';
import 'helpers/moulded.dart';
import 'helpers/corners.dart';
import 'helpers/field_room.dart';
import 'helpers/slot.dart';
import 'helpers/icon_slot.dart';

/// A small panel with [content] that opens beside a button. [trigger] builds the button, which calls `toggle`. Escape
/// or a press outside closes it.
///
/// ```dart
/// NeumorphicPopover(semanticLabel: 'Opening hours', trigger: (context, toggle) => NeumorphicButton(onPressed: toggle, child: Text('Hours')), content: const Text('Nine to six'))
/// ```
class NeumorphicPopover extends StatelessWidget {
  /// A popover called [semanticLabel].
  const NeumorphicPopover({
    super.key,
    required this.semanticLabel,
    required this.trigger,
    required this.content,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.width = 288,
    this.style,
  }) : assert(width > 0);

  /// The name for a screen reader.
  final String semanticLabel;

  /// Builds the button, with a function that opens and closes the panel.
  final Widget Function(BuildContext context, VoidCallback toggle) trigger;

  /// The content of the panel.
  final Widget content;

  /// The side of the button where it opens; the opposite one when there is no space.
  final RawPopoverSide side;

  /// The side of the button that the panel keeps to.
  final RawPopoverAlign align;

  /// The width. In a narrow window it is smaller.
  final double width;

  /// The style; it overrides [NeumorphicThemeData.menuStyle]. It is for the panel.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    // Words or a small form keep their own width, whatever the trigger's: not a list opened from a field.
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: 10,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => trigger(context, anchor.toggle),
    overlayBuilder: (context, info) => NeumorphicPanel(
      presence: info.animation,
      side: info.side,
      style: style,
      width: math.min(width, info.maxSize.width),
      maxHeight: info.maxSize.height,
      // Where a field would not fit (a phone on its side with its keyboard up) the content has the padding's height too.
      padding: info.maxSize.height < neumorphicFieldRoom(context) + 36
          ? const EdgeInsets.symmetric(horizontal: 18, vertical: 4)
          : const EdgeInsets.all(18),
      child: RawScrollingBody(
        minChildHeight: neumorphicFieldRoom(context),
        child: content,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, VoidCallback toggle)
        >.has('trigger', trigger),
      )
      ..add(
        EnumProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.below,
        ),
      )
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: 288))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A small panel with [content] that opens while the pointer rests on [child]. The keyboard focus and a long press open
/// it too.
///
/// ```dart
/// NeumorphicHoverCard(content: const Text('Host since 2019'), child: NeumorphicLink(onPressed: openMarta, child: Text('Marta')))
/// ```
class NeumorphicHoverCard extends StatelessWidget {
  /// A hover card for [child].
  const NeumorphicHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.semanticLabel,
    this.width = 300,
    this.openDelay = const Duration(milliseconds: 600),
    this.style,
  }) : assert(width > 0);

  /// The widget that opens it.
  final Widget child;

  /// The content of the panel.
  final Widget content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The width. In a narrow window it is smaller.
  final double width;

  /// How long the mouse has to be over [child] before the panel opens.
  final Duration openDelay;

  /// The style; it overrides [NeumorphicThemeData.menuStyle]. It is for the panel.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    hoverOpenDelay: openDelay,
    semanticLabel: semanticLabel,
    // A person's card keeps its own width over a long name.
    placement: const RawPopoverPlacement(gap: 10, matchAnchorWidth: false),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => NeumorphicPanel(
      presence: info.animation,
      side: info.side,
      style: style,
      width: math.min(width, info.maxSize.width),
      maxHeight: info.maxSize.height,
      padding: const EdgeInsets.all(18),
      child: content,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 300))
      ..add(
        DiagnosticsProperty<Duration>(
          'openDelay',
          openDelay,
          defaultValue: const Duration(milliseconds: 600),
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A panel at the side of the page, such as for filters, with a title, a [child] that scrolls and buttons at the
/// bottom. [showNeumorphicSheet] opens one over the page.
///
/// ```dart
/// NeumorphicSheet(title: Text('Filters'), actions: [NeumorphicButton.filled(onPressed: apply, child: Text('Show 12 rooms'))], child: filters)
/// ```
class NeumorphicSheet extends StatelessWidget {
  /// A sheet with [title] and [child].
  const NeumorphicSheet({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.onClose,
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// The content. It scrolls when it is too long.
  final Widget child;

  /// The buttons at the bottom.
  final List<Widget> actions;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onClose;

  /// The style; it overrides [NeumorphicThemeData.sheetStyle].
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: neumorphicStringOf(title),
      child: NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.slab,
        style: style,
        themeStyle: t.sheetStyle,
        radius: t.shapes.slab,
        child: SafeArea(
          child: RawScrollingBody(
            minChildHeight: neumorphicFieldRoom(context),
            top: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  // The close key's face ends on the body's keyline, 24 in, as the title starts on it.
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 24, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: neumorphicLabel(
                            neumorphicText(title, style: t.textTheme.title),
                          ),
                        ),
                      ),
                      if (onClose != null)
                        neumorphicAtEnd(
                          NeumorphicIconButton(
                            neumorphicGlyph(context, RawGlyph.close),
                            semanticLabel: words.close,
                            onPressed: onClose,
                          ),
                        ),
                    ],
                  ),
                ),
                const NeumorphicEngraved(),
              ],
            ),
            bottom: actions.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const NeumorphicEngraved(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
                        child: NeumorphicActionBar(children: actions),
                      ),
                    ],
                  ),
            child: Padding(padding: const EdgeInsets.all(24), child: child),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Opens a [NeumorphicSheet] at the [edge] of the page and completes with the value it is closed with. [builder] gets a
/// function that closes it.
///
/// It is [width] wide, but always leaves 56 of the page visible.
///
/// ```dart
/// showNeumorphicSheet<void>(context, builder: (context, close) => NeumorphicSheet(title: Text('Filters'), onClose: close, child: filters))
/// ```
Future<T?> showNeumorphicSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext context, VoidCallback close) builder,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool useRootNavigator = true,
}) {
  final dressed = neumorphicRouteTheme(
    context,
    rootNavigator: useRootNavigator,
  );
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierBuilder: (context, animation) =>
          dressed(NeumorphicVeil(animation: animation)),
      barrierLabel: NeumorphicLocalizations.of(context).close,
      builder: (inner, sheet) =>
          dressed(Builder(builder: (inner) => builder(inner, sheet.close))),
    ),
  );
}

/// A search field with a list of all commands of the app, which gets shorter as the user types. The arrow keys move
/// through the list, and Enter runs a command. [showNeumorphicCommand] opens one over the page.
///
/// ```dart
/// NeumorphicCommand(commands: [RawCommand(label: 'New booking', group: 'Bookings', onPressed: book)])
/// ```
class NeumorphicCommand extends StatelessWidget {
  /// A search in [commands].
  const NeumorphicCommand({
    super.key,
    this.style,
    required this.commands,
    this.onRun,
    this.hintText,
    this.maxHeight = 360,
    this.autofocus = false,
    this.focusNode,
  }) : assert(maxHeight > 0);

  /// The focus node of the search field; null creates one.
  final FocusNode? focusNode;

  /// The commands, in order.
  final List<RawCommand> commands;

  /// Called with the chosen command, after its own `onRun`.
  final ValueChanged<RawCommand>? onRun;

  /// Shown while the search field is empty; null says "Search" in the user's language.
  final String? hintText;

  /// The largest height of the list, before it scrolls.
  final double maxHeight;

  /// Whether the search field takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.commandStyle]. It is for the rows, but `maximumSize` and `fixedSize`
  /// set the height of the list.
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius` and `corners`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final rows = NeumorphicStyle.layered([style, t.commandStyle]);
    final look = neumorphicStyleOf([rows], const {});
    return _palette(
      commands: commands,
      onRun: onRun,
      hint: hintText ?? NeumorphicLocalizations.of(context).search,
      // The list holds as many rows at any text size: at twice the text a 240 list would show a group's name with
      // its one command cut off under it. A style's most or fixed height is the list's.
      maxHeight: neumorphicSizeConstraints(
        look,
        BoxConstraints(
          maxHeight:
              maxHeight *
              math.max(1.0, MediaQuery.textScalerOf(context).scale(16) / 16),
        ),
      ).maxHeight,
      autofocus: autofocus,
      focusNode: focusNode,
      style: rows,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<RawCommand>('commands', commands))
      ..add(ObjectFlagProperty<ValueChanged<RawCommand>>.has('onRun', onRun))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: 360))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

RawCommandPalette _palette({
  required List<RawCommand> commands,
  required String hint,
  ValueChanged<RawCommand>? onRun,
  double maxHeight = 360,
  bool autofocus = true,
  FocusNode? focusNode,
  NeumorphicStyle? style,
}) => RawCommandPalette(
  commands: commands,
  onSelected: onRun,
  maxHeight: maxHeight,
  autofocus: autofocus,
  focusNode: focusNode,
  fieldBuilder: (context, field) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: NeumorphicTextField(
      controller: field.controller,
      focusNode: field.focusNode,
      hintText: hint,
      autofocus: autofocus,
      // Enter keeps the focus here, so it comes in onEditingComplete with no onSubmitted: a submit that keeps the
      // focus restarts the text input, and in a browser the restarted input takes no typing.
      onEditingComplete: field.submit,
      leading: Builder(
        builder: (context) {
          final look = neumorphicStyleOf([style], const {});
          return neumorphicGlyph(
            context,
            RawGlyph.search,
            size: look.iconSize ?? 18,
            color:
                look.foregroundColor ??
                NeumorphicTheme.of(context).colors.textTertiary,
          );
        },
      ),
    ),
  ),
  groupBuilder: (context, group) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 4),
    child: Semantics(
      header: true,
      child: Text(
        group,
        style: NeumorphicTheme.of(context).textTheme.micro
            .merge(neumorphicStyleOf([style], const {}).textStyle)
            .copyWith(
              color: neumorphicStyleOf([style], const {}).foregroundColor,
            ),
      ),
    ),
  ),
  emptyBuilder: (context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Text(
      NeumorphicLocalizations.of(context).noResults,
      textAlign: TextAlign.center,
      style: NeumorphicTheme.of(context).textTheme.caption
          .merge(neumorphicStyleOf([style], const {}).textStyle)
          .copyWith(
            color: neumorphicStyleOf([style], const {}).foregroundColor,
          ),
    ),
  ),
  itemBuilder: (context, command, states) => NeumorphicPanelRow(
    label: command.labelWidget ?? Text(command.label),
    // The palette's lit row is its active one, and the pointer moving onto a row makes it active: the pointer's row
    // standing up besides read as a second lit row when the page scrolled a row under a still pointer.
    states: {
      ...states.difference(const {WidgetState.hovered}),
      if (!command.enabled) WidgetState.disabled,
    },
    icon:
        command.leading ??
        (command.data is Widget ? command.data! as Widget : null),
    trailing: neumorphicTextOf(command.shortcut),
    style: style,
  ),
);

/// Opens a [NeumorphicCommand] with [commands] over the page. Escape or a press outside closes it.
///
/// ```dart
/// showNeumorphicCommand(context, commands: commands)
/// ```
Future<void> showNeumorphicCommand(
  BuildContext context, {
  required List<RawCommand> commands,
  String? hint,
}) {
  final words = NeumorphicLocalizations.of(context);
  final dressed = neumorphicRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierBuilder: (context, animation) =>
        dressed(NeumorphicVeil(animation: animation)),
    barrierLabel: words.close,
    palette: (run) =>
        _palette(commands: commands, onRun: run, hint: hint ?? words.search),
    surfaceBuilder: (context, palette) => dressed(
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: NeumorphicPanel(child: palette),
      ),
    ),
  );
}

/// A menu bar for a desktop app. The left and right arrow keys move between the menus, up and down inside of one.
///
/// ```dart
/// NeumorphicMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', onPressed: create)])])
/// ```
class NeumorphicMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const NeumorphicMenuBar({
    super.key,
    this.style,
    required this.menus,
    this.semanticLabel,
  });

  /// The menus, in order.
  final List<RawMenuEntry> menus;

  /// The name for a screen reader; null uses a text in the user's language.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.menuBarStyle].
  ///
  /// Also uses `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = NeumorphicLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.menuBarStyle,
    ], NeumorphicStatesScope.of(context));
    return RawMenuBar(
      menus: menus,
      semanticLabel: semanticLabel ?? words.menu,
      barBuilder: (context, items) => Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(horizontal: 4),
        // A column too narrow for every menu runs them on to a second line.
        child: Wrap(children: items),
      ),
      dividerBuilder: _menuDivider,
      surfaceBuilder: (context, info, items) =>
          _menuPanel(context, info, items, menus, style: style),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return _menuRow(entry, states, style: style);
        }
        final open = states.contains(WidgetState.selected);
        final sunk =
            entry.enabled && (open || states.contains(WidgetState.pressed));
        final own = neumorphicStyleOf([style, t.menuBarStyle], states);
        final shape = neumorphicCut(
          context,
          own,
          t.shapes.corner(t.shapes.control),
        );
        final floor =
            own.tapTargetSize ?? NeumorphicChromeMetrics.targetOf(context);
        return ConstrainedBox(
          constraints: neumorphicSizeConstraints(
            own,
            BoxConstraints(minWidth: floor.width, minHeight: floor.height),
          ),
          child: Center(
            widthFactor: 1,
            child: CustomPaint(
              painter: sunk
                  ? NeumorphicPanelRowRelief(
                      c,
                      neumorphicElevation(t, own),
                      own.backgroundColor,
                      shape,
                    )
                  : null,
              foregroundPainter: states.contains(WidgetState.focused)
                  ? neumorphicFocusLift(t, shape)
                  : sunk
                  ? null
                  : neumorphicPointerSwell(t, shape, states),
              // A style's side outlines the item.
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: shape.copyWith(side: own.side ?? BorderSide.none),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: neumorphicLabel(
                    neumorphicText(
                      entry.labelWidget ?? Text(entry.label),
                      style: t.textTheme.body
                          .copyWith(
                            color: entry.enabled ? c.text : c.textTertiary,
                            fontWeight: open
                                ? FontWeight.w700
                                : FontWeight.w500,
                          )
                          .merge(own.textStyle)
                          .copyWith(
                            color: entry.enabled ? own.foregroundColor : null,
                          ),
                    ),
                  ),
                ),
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
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<RawMenuEntry>('menus', menus))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// A menu's painting, the bar's and the context menu's: a divider is an engraved line.
Widget _menuDivider(BuildContext context) => const Padding(
  padding: EdgeInsets.symmetric(vertical: 6),
  child: NeumorphicEngraved(),
);

// The raised panel round a menu's rows. One lit row (the keys' or the pointer's, whichever moved last), sunk in the
// panel, which keeps a tight even inset round its flat rows, inside the scroll. It is as wide as its words, from 180 to
// 284, or 284 where one of the menu's [entries] is drawn, which may not say how wide it is.
Widget _menuPanel(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
  List<RawMenuEntry> entries, {
  NeumorphicStyle? style,
}) {
  final most = math.min(284.0, info.maxSize.width);
  final hugs = _onlyWords(entries);
  final rows = SingleChildScrollView(
    padding: const EdgeInsets.all(neumorphicMenuInset),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    ),
  );
  return NeumorphicPanel(
    style: style,
    presence: info.animation,
    side: info.side,
    width: hugs ? null : most,
    maxHeight: info.maxSize.height,
    padding: EdgeInsets.zero,
    menu: true,
    child: hugs
        ? ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: math.min(180, most),
              maxWidth: most,
            ),
            child: IntrinsicWidth(child: rows),
          )
        : rows,
  );
}

bool _onlyWords(List<RawMenuEntry> entries) => entries.every(
  (entry) =>
      (entry.labelWidget == null ||
          neumorphicStringOf(entry.labelWidget) != null) &&
      _onlyWords(entry.children ?? const []),
);

// One row of a menu: its glyph, its words (in the danger ink for one that destroys something), its keys at the end, its
// check or its submenu's chevron.
Widget _menuRow(
  RawMenuEntry entry,
  Set<WidgetState> states, {
  NeumorphicStyle? style,
}) => NeumorphicPanelRow(
  style: style,
  icon: entry.leading,
  label: entry.labelWidget ?? Text(entry.label),
  states: {...states, if (!entry.enabled) WidgetState.disabled},
  trailing: neumorphicTextOf(entry.shortcut),
  checked: entry.checked ?? false,
  danger: entry.isDestructiveAction,
  submenu: entry.isSubmenu,
);

/// A menu for [child], opened at the pointer by a right click, a long press or the menu key.
///
/// ```dart
/// NeumorphicContextMenu(menuChildren: [RawMenuEntry(label: 'Rename', onPressed: rename)], child: const Text('Hall lamp'))
/// ```
class NeumorphicContextMenu extends StatelessWidget {
  /// A menu with [menuChildren] for [child].
  const NeumorphicContextMenu({
    super.key,
    this.style,
    required this.menuChildren,
    required this.child,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.controller,
    this.onOpenChanged,
  });

  /// The menu's items. When empty, no menu opens.
  final List<RawMenuEntry> menuChildren;

  /// The widget the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The name for a screen reader of a [child] that holds several things; null uses the text in it. Not used with
  /// [mergeSemantics].
  final String? regionLabel;

  /// Whether a screen reader gets [child] and its menu as one item. Set it for a child that is a single thing, such as
  /// a message.
  final bool mergeSemantics;

  /// Opens the menu at a point of [child] with `open(position:)`, and closes it. Null creates one.
  final MenuController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The style; it overrides [NeumorphicThemeData.menuStyle]. It is for the panel and its rows.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => RawContextMenu(
    menuChildren: menuChildren,
    semanticLabel: semanticLabel,
    regionLabel: regionLabel,
    mergeSemantics: mergeSemantics,
    controller: controller,
    onOpenChanged: onOpenChanged,
    dividerBuilder: _menuDivider,
    surfaceBuilder: (context, info, items) =>
        _menuPanel(context, info, items, menuChildren, style: style),
    itemBuilder: (context, entry, level, states) =>
        _menuRow(entry, states, style: style),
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<RawMenuEntry>('menuChildren', menuChildren))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      );
  }
}

/// Shows snack bars over [child]: short messages at the bottom of the screen. Call `showNeumorphicSnackBar` to show
/// one. A `NeumorphicHost` has a toaster already.
///
/// ```dart
/// NeumorphicToaster(child: child)
/// ```
class NeumorphicToaster extends StatelessWidget {
  /// Shows snack bars over [child].
  const NeumorphicToaster({
    super.key,
    this.style,
    required this.child,
    this.maxVisible = 3,
  }) : assert(maxVisible >= 1);

  /// The app.
  final Widget child;

  /// How many are visible at once; the others wait.
  final int maxVisible;

  /// The style; it overrides [NeumorphicThemeData.snackBarStyle]. `maximumSize` or `fixedSize` sets the width of all of
  /// them.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.snackBarStyle,
    ], NeumorphicStatesScope.of(context));
    return RawToaster(
      maxVisible: maxVisible,
      regionLabel: NeumorphicLocalizations.of(context).notifications,
      constraints: neumorphicSizeConstraints(
        look,
        const BoxConstraints(maxWidth: 520),
      ),
      toastBuilder: (context, v) => FadeTransition(
        // The spring can pass 1; the slide may overshoot, the fade can't.
        opacity: v.animation.drive(
          Animatable<double>.fromCallback((x) => x.clamp(0.0, 1.0)),
        ),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .35),
            end: Offset.zero,
          ).animate(v.animation),
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Stack(
              children: [
                NeumorphicSnackBar(
                  message: v.toast.messageWidget ?? Text(v.toast.message),
                  title: v.toast.titleWidget ?? neumorphicTextOf(v.toast.title),
                  tone: v.toast.data is NeumorphicTone
                      ? v.toast.data! as NeumorphicTone
                      : NeumorphicTone.info,
                  actionLabel: neumorphicTextOf(v.toast.actionLabel),
                  onAction: v.toast.actionLabel == null ? null : v.runAction,
                  onDismiss: v.dismiss,
                  style: style,
                  live: false,
                ),
                // The time left: a line along the foot that shortens, and holds while the toast is paused.
                PositionedDirectional(
                  start: 18,
                  end: 18,
                  bottom: 6,
                  child: ValueListenableBuilder<double>(
                    valueListenable: v.remaining,
                    builder: (context, left, _) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: left.clamp(0.0, 1.0),
                        child: SizedBox(
                          height: 2,
                          child: ColoredBox(
                            color: c.mark.withValues(alpha: v.paused ? .4 : .8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(IntProperty('maxVisible', maxVisible, defaultValue: 3));
  }
}
