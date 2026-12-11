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
import 'theme.dart';
import 'helpers/reach.dart' show neumorphicAtEnd;
import 'helpers/cap_label.dart';
import 'helpers/actions.dart' show NeumorphicActionBar;
import 'helpers/relief.dart';
import 'styled.dart';
import 'helpers/moulded.dart';
import 'helpers/corners.dart';
import 'helpers/slot.dart';
import 'helpers/icon_slot.dart';

/// Words or a small form on a raised panel beside its trigger, opened and closed by a press on it. Escape, a press
/// outside and Tab out close it, and focus goes back to the trigger.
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

  /// What a screen reader calls it.
  final String semanticLabel;

  /// Builds the control that opens it; call `toggle` from its press.
  final Widget Function(BuildContext context, VoidCallback toggle) trigger;

  /// What the popover holds.
  final Widget content;

  /// The side of the trigger it opens on; it flips when there is no space.
  final RawPopoverSide side;

  /// How it lines up with the trigger along that side.
  final RawPopoverAlign align;

  /// Its width, clamped to the screen.
  final double width;

  /// The panel's own style, before the menu theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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
    anchorBuilder: (context, anchor) => Semantics(
      expanded: anchor.isOpen,
      child: trigger(context, anchor.toggle),
    ),
    overlayBuilder: (context, info) => NeumorphicPanel(
      presence: info.animation,
      side: info.side,
      style: style,
      width: math.min(width, info.maxSize.width),
      maxHeight: info.maxSize.height,
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(child: content),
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

/// A preview on a raised panel while the pointer rests on [child] (or focus reaches it), gone when both leave: a
/// person's card over their name. Touch has no hover: give the same text a page of their own.
///
/// ```dart
/// NeumorphicHoverCard(content: const Text('Host since 2019'), child: NeumorphicLink(onPressed: openMarta, child: Text('Marta')))
/// ```
class NeumorphicHoverCard extends StatelessWidget {
  /// A preview, [content], over [child].
  const NeumorphicHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.semanticLabel,
    this.width = 300,
    this.openDelay = const Duration(milliseconds: 600),
    this.style,
  }) : assert(width > 0);

  /// What the pointer rests on.
  final Widget child;

  /// The preview.
  final Widget content;

  /// What a screen reader calls the preview.
  final String? semanticLabel;

  /// Its width, clamped to the screen.
  final double width;

  /// How long the pointer rests before it shows.
  final Duration openDelay;

  /// The panel's own style, before the menu theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// A panel standing on one side of the page for filters, details or a form beside the work: a heading with a close
/// action, the body scrolling under it, the actions at its foot. A slab, every corner round as the look's every
/// corner is; [showNeumorphicSheet] stands it on the page's side. [showNeumorphicSheet] opens one on a route that traps
/// focus, closes on Escape, a press on the scrim or a drag toward its edge, and gives focus back.
///
/// ```dart
/// NeumorphicSheet(title: Text('Filters'), actions: [NeumorphicButton.filled(onPressed: apply, child: Text('Show 12 rooms'))], child: filters)
/// ```
class NeumorphicSheet extends StatelessWidget {
  /// A sheet headed [title].
  const NeumorphicSheet({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.onClose,
    this.style,
  });

  /// The heading, also what a screen reader calls the panel.
  final Widget title;

  /// The body; it scrolls when taller than the panel.
  final Widget child;

  /// The actions at the panel's foot.
  final List<Widget> actions;

  /// The close action; null leaves it out.
  final VoidCallback? onClose;

  /// The panel's own style, before the sheet theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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
          child: Column(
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
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: child,
                ),
              ),
              if (actions.isNotEmpty) ...[
                const NeumorphicEngraved(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
                  child: NeumorphicActionBar(children: actions),
                ),
              ],
            ],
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

/// Opens a [NeumorphicSheet] from [builder] on the page's [edge], [width] wide (never wider than leaves 56 of the page
/// showing). The builder gets the sheet's close; the future completes with the value it closes with.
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
  final t = NeumorphicTheme.of(context);
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierColor: neumorphicVeil(t.colors),
      barrierLabel: NeumorphicLocalizations.of(context).close,
      builder: (inner, sheet) =>
          NeumorphicTheme(data: t, child: builder(inner, sheet.close)),
    ),
  );
}

/// A command palette: a search field over every command the app has, filtered as one types, grouped, with their
/// shortcuts; arrows move the highlight, Enter runs it. [showNeumorphicCommand] opens one over the page.
///
/// ```dart
/// NeumorphicCommand(commands: [RawCommand(label: 'New booking', group: 'Bookings', onPressed: book)])
/// ```
class NeumorphicCommand extends StatelessWidget {
  /// A palette of [commands].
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

  /// The search field's keyboard focus; its own when null.
  final FocusNode? focusNode;

  /// Every command, in the order they list before a search.
  final List<RawCommand> commands;

  /// Called with the command run, after its own `onRun`.
  final ValueChanged<RawCommand>? onRun;

  /// The field's placeholder; null: the localized Search.
  final String? hintText;

  /// The tallest the result list grows before it scrolls.
  final double maxHeight;

  /// Whether its field takes focus once built. Inline on a page it waits to be reached, so false by default.
  final bool autofocus;

  /// The palette's own style, over the theme's [NeumorphicThemeData.commandStyle]: its rows take it over the menu
  /// style, its most or fixed height is the list's, its text the group names' and the empty note's, its icon size and
  /// text colour the search glyph's.
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
    icon: command.data is Widget ? command.data! as Widget : null,
    trailing: neumorphicTextOf(command.shortcut),
    style: style,
  ),
);

/// Opens a [NeumorphicCommand] of [commands] on a raised panel over the page; Escape or a press outside closes it, and
/// focus goes back.
///
/// ```dart
/// showNeumorphicCommand(context, commands: commands)
/// ```
Future<void> showNeumorphicCommand(
  BuildContext context, {
  required List<RawCommand> commands,
  String? hint,
}) {
  final t = NeumorphicTheme.of(context);
  final words = NeumorphicLocalizations.of(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: neumorphicVeil(t.colors),
    barrierLabel: words.close,
    palette: (run) =>
        _palette(commands: commands, onRun: run, hint: hint ?? words.search),
    surfaceBuilder: (context, palette) => NeumorphicTheme(
      data: t,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: NeumorphicPanel(child: palette),
      ),
    ),
  );
}

/// A desktop menu bar: titles in a row along a window's top, each opening its menu of commands, checks and submenus.
/// Arrows move along the bar and through menus, Escape closes, and a letter jumps. A title whose menu is open, or which
/// is held, is pressed in.
///
/// ```dart
/// NeumorphicMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', onPressed: create)])])
/// ```
class NeumorphicMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const NeumorphicMenuBar({
    super.key,
    this.style,
    required this.menus,
    this.semanticLabel,
  });

  /// The bar's menus, each with its entries.
  final List<RawMenuEntry> menus;

  /// What a screen reader calls the bar; null: the localized Menu.
  final String? semanticLabel;

  /// The part's own style, over the theme's [NeumorphicThemeData.menuBarStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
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
          _menuPanel(context, info, items, style: style),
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
                    Text(
                      entry.label,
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
// panel, which keeps a tight even inset round its flat rows, inside the scroll.
Widget _menuPanel(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items, {
  NeumorphicStyle? style,
}) => NeumorphicPanel(
  style: style,
  presence: info.animation,
  side: info.side,
  width: math.min(284, info.maxSize.width),
  maxHeight: info.maxSize.height,
  padding: EdgeInsets.zero,
  menu: true,
  child: SingleChildScrollView(
    padding: const EdgeInsets.all(neumorphicMenuInset),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    ),
  ),
);

// One row of a menu: its words (in the danger ink for one that destroys something), its keys at the end, its check
// or its submenu's chevron.
Widget _menuRow(
  RawMenuEntry entry,
  Set<WidgetState> states, {
  NeumorphicStyle? style,
}) => NeumorphicPanelRow(
  style: style,
  label: entry.labelWidget ?? Text(entry.label),
  states: {...states, if (!entry.enabled) WidgetState.disabled},
  trailing: neumorphicTextOf(entry.shortcut),
  checked: entry.checked ?? false,
  danger: entry.isDestructiveAction,
  submenu: entry.isSubmenu,
);

/// A menu of commands over [child], where the user asks for one: a right click or a long press opens it at the pointer,
/// Shift+F10 or the Menu key at the focused control inside, and a screen reader finds Show menu among the region's
/// actions. Its rows are a menu bar's: commands with their keys, checks, submenus and engraved dividers; the pointer's
/// row is the highlighted one, and a letter jumps. Escape or a tap outside closes it and the focus goes back; a command closes it,
/// then runs. On the web the browser's own menu stays shut over [child].
///
/// ```dart
/// NeumorphicContextMenu(menuChildren: [RawMenuEntry(label: 'Rename', onPressed: rename)], child: const Text('Hall lamp'))
/// ```
class NeumorphicContextMenu extends StatelessWidget {
  /// A menu of [menuChildren] over [child].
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

  /// The menu's rows: commands, checks, submenus and dividers. Empty: no menu.
  final List<RawMenuEntry> menuChildren;

  /// The region that opens it.
  final Widget child;

  /// What a screen reader calls the menu; null: none.
  final String? semanticLabel;

  /// What a screen reader calls the region the menu opens over, for a
  /// [child] of several parts each heard inside it; null: the words of the
  /// parts in it. Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether [child] and the menu's "Show menu" are heard as one node, the
  /// child's words and actions with the menu's: for a child that is one
  /// thing (a message, a file's tile). False by default.
  final bool mergeSemantics;

  /// Opens it at a point of [child] from outside (`open(position:)`) and closes it; null: it makes its own.
  final MenuController? controller;

  /// Told when it opens (true) and when it has closed (false).
  final ValueChanged<bool>? onOpenChanged;

  /// The menu's own style, over the theme's [NeumorphicThemeData.menuStyle]: its panel and its rows take it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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
        _menuPanel(context, info, items, style: style),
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

/// The place transient messages queue in, above the whole app: up to three snack bars stacked at the foot, the newest
/// nearest, each with its time running out as a thin line of the pigment, held while pointed at or focused; F6 reaches
/// them from anywhere. [NeumorphicHost] installs one, so an app on the look has it;
/// [showNeumorphicSnackBar] queues into it from anywhere below.
///
/// ```dart
/// NeumorphicToaster(child: child)
/// ```
class NeumorphicToaster extends StatelessWidget {
  /// A toaster over [child].
  const NeumorphicToaster({
    super.key,
    this.style,
    required this.child,
    this.maxVisible = 3,
  }) : assert(maxVisible >= 1);

  /// The app.
  final Widget child;

  /// How many show at once; the rest wait their turn.
  final int maxVisible;

  /// The toasts' own style, over the theme's [NeumorphicThemeData.snackBarStyle], as a [NeumorphicSnackBar]'s; its most
  /// or fixed width is the stack's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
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
                            color: c.pigment.withValues(
                              alpha: v.paused ? .4 : .8,
                            ),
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
