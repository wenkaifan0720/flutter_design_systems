/// Studio's menus: [StudioMenuItem] (one action), [StudioMenu] (a list of
/// them that a key opens), [StudioMenuBar] (a desktop's row of menus on a
/// faceplate) and [StudioCommandPalette] (find an action by typing, as a
/// panel or with [showStudioCommandPalette]). Every open list is glass in a
/// bezel ([StudioListBezel]) with [StudioMenuRow] rows.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/corners.dart';
import 'parts/strip.dart';
import 'select.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'words.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

/// One action in a menu: text, a glyph, its keys.
///
/// ```dart
/// StudioMenuItem(label: Text('Rename'), icon: const Icon(LucideIcons.pencil), onPressed: rename)
/// ```
@immutable
class StudioMenuItem {
  /// An action [label]led; a null [onPressed] disables it.
  const StudioMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final Widget label;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// A glyph before its text.
  final Widget? icon;

  /// The keys that do it too, printed at its end (`⌘ R`).
  final String? shortcut;

  /// Whether it destroys something: its text in the danger colour.
  final bool isDestructiveAction;
}

/// A menu: [builder] draws what opens it (a key, given `toggle` and
/// whether it is `open`), and [items] open in a glass list under it. Down
/// on the opener opens it too; the arrows walk the rows, a letter jumps to
/// the next row starting with it, Escape closes it.
///
/// ```dart
/// StudioMenu(items: [StudioMenuItem(label: Text('Rename'), onPressed: rename)], builder: (context, toggle, open) => StudioIconButton(icon: const Icon(LucideIcons.ellipsis), tooltip: 'More', selected: open, onPressed: toggle))
/// ```
class StudioMenu extends StatelessWidget {
  /// A menu of [items].
  const StudioMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.menu].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// The actions.
  final List<StudioMenuItem> items;

  /// The opener.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Whether the list lines up with the opener's end, not its start.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.menu,
    child: _build(context),
  );

  Widget _build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
      stiffness: StudioTheme.of(context).motion.overlay.stiffness,
    ),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: StudioSpacing.tight,
      margin: StudioSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => Focus(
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
    overlayBuilder: (context, info) => FadeTransition(
      opacity: info.animation,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
        child: IntrinsicWidth(
          child: StudioMenuList<int>(
            showLamps: false,
            items: [
              for (final (i, item) in items.indexed)
                StudioMenuEntry(
                  value: i,
                  label: item.label,
                  icon: item.icon,
                  shortcut: item.shortcut,
                  enabled: item.onPressed != null,
                  isDestructiveAction: item.isDestructiveAction,
                ),
            ],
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
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'));
  }
}

/// One menu of a [StudioMenuBar]: its title and its actions.
///
/// ```dart
/// StudioMenuBarMenu(Text('Episode'), [StudioMenuItem(label: Text('New'), shortcut: '⌘ N', onPressed: create)])
/// ```
@immutable
class StudioMenuBarMenu {
  /// A menu titled [label].
  const StudioMenuBarMenu(this.label, this.items);

  /// Its title in the bar.
  final Widget label;

  /// Its actions.
  final List<StudioMenuItem> items;
}

/// A desktop's menu bar: the menus' titles engraved along a brushed
/// faceplate; the open menu's title sits in a slot with its text lit, its
/// list hanging below it. The arrows cross the bar and walk the lists.
///
/// Built on ui_core's RawMenuBar.
///
/// Reads [style]'s `fill` (the plate), `minimumSize` (its height) and
/// `textStyle`, then [StudioComponentThemes.menuBar].
///
/// ```dart
/// StudioMenuBar(menus: [StudioMenuBarMenu(Text('Episode'), [StudioMenuItem(label: Text('New'), onPressed: create)])])
/// ```
class StudioMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const StudioMenuBar({super.key, required this.menus, this.style});

  /// The menus, in order.
  final List<StudioMenuBarMenu> menus;

  /// Its style, over [StudioComponentThemes.menuBar].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.components.menuBar];
    final bar = RawStyleOf(layers, const {});
    // Its titles stand a recess inset in from the bar's edges; where a finger
    // reaches them the bar grows so each title is a finger's floor tall.
    final height = math.max(
      bar.heightOf(40.0),
      RawTapTargets.of(context).sizeOn().height + 2 * StudioMetrics.recessInset,
    );
    // A style's widths hold the bar; its height is the one above.
    final sized = bar.box(Size.zero);
    return RawMenuBar(
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: (studioPlainText(menu.label) ?? ''),
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: (studioPlainText(item.label) ?? ''),
                  onPressed: item.onPressed,
                  shortcut: item.shortcut,
                  isDestructiveAction: item.isDestructiveAction,
                  data: item,
                ),
            ],
          ),
      ],
      barBuilder: (context, items) => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: sized.minWidth,
          maxWidth: sized.maxWidth,
        ),
        child: StudioSurface(
          decoration: bar.frameOn(
            c.panelDecoration.copyWith(
              radius: theme.radiusSmall,
              fill: bar.backgroundColor,
              brushed: true,
            ),
          ),
          child: SizedBox(
            height: height,
            child: Padding(
              padding:
                  bar.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: StudioSpacing.tight,
                    vertical: StudioMetrics.recessInset,
                  ),
              child: StudioStrip(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          final item = entry.data as StudioMenuItem?;
          return StudioMenuRow(
            label: Text(entry.label),
            icon: item?.icon,
            isDestructiveAction: entry.isDestructiveAction,
            states: states,
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          );
        }
        final layered = RawStyleOf(layers, states);
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final ink = open ? c.litLegend : layered.foregroundColor ?? c.legend;
        return AnimatedStudioSurface(
          style: layered,
          states: states,
          motion: StudioTheme.of(context).motion.lamp,
          decoration: c.recessDecoration.copyWith(
            radius: theme.radiusSmall - 1,
            presence: open || states.contains(WidgetState.hovered) ? 1 : 0,
            focus: studioEdgeLight(c, states),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StudioSpacing.medium,
            ),
            child: Center(
              widthFactor: 1,
              child: RawCapCenter(
                capHeightFactor: theme.capHeightFactor,
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: layered.text(
                    theme.textTheme.label.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => FadeTransition(
        opacity: info.animation,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 220,
            maxWidth: 320,
            maxHeight: info.maxSize.height,
          ),
          child: StudioListBezel(
            child: IntrinsicWidth(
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A command a [StudioCommandPalette] finds.
///
/// ```dart
/// StudioCommand(label: 'New episode', group: 'Episodes', shortcut: '⌘ N', onPressed: create)
/// ```
@immutable
class StudioCommand {
  /// A command [label]led; a null [onPressed] disables it.
  const StudioCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// Its text.
  final String label;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// The heading it lists under.
  final String? group;

  /// A glyph before its text.
  final Widget? icon;

  /// The keys that do it too.
  final String? shortcut;

  /// Other text that find it.
  final List<String> keywords;
}

/// A command palette: a search window over a glass list of commands,
/// grouped under printed headings, that narrows as you type. The arrows
/// walk the list and Enter runs the highlighted command; the search keeps the
/// keyboard throughout (Enter is taken in its editing-complete, never its
/// submit, so on the web typing carries on).
///
/// Built on ui_core's RawCommandPalette. Show it over a page with
/// [showStudioCommandPalette].
///
/// Reads [style]'s `fill` (the panel), then
/// [StudioComponentThemes.commandPalette].
///
/// ```dart
/// StudioCommandPalette(commands: commands, onSelected: (c) => c.onPressed?.call())
/// ```
class StudioCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const StudioCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hint,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// What it finds.
  final List<StudioCommand> commands;

  /// Called with the command taken.
  final ValueChanged<StudioCommand>? onSelected;

  /// What the search says while empty; when null, the localized
  /// [StudioLocalizations.commandPaletteHintText] ("Type a command or
  /// search").
  final String? hint;

  /// What the list says when nothing matches; when null, the localized
  /// [StudioLocalizations.commandPaletteEmptyLabel] ("No commands match").
  final String? emptyText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.commandPalette].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final StudioStyle? style;

  RawCommandPalette _body(ValueChanged<RawCommand>? run) => RawCommandPalette(
    commands: [
      for (final c in commands)
        RawCommand(
          label: c.label,
          onPressed: c.onPressed,
          group: c.group,
          keywords: c.keywords,
          shortcut: c.shortcut,
          enabled: c.onPressed != null,
          data: c,
        ),
    ],
    autofocus: autofocus,
    onSelected: run,
    fieldBuilder: (context, field) => StudioTextField(
      controller: field.controller,
      focusNode: field.focusNode,
      hintText: hint ?? StudioLocalizations.of(context).commandPaletteHintText,
      semanticLabel:
          hint ?? StudioLocalizations.of(context).commandPaletteHintText,
      textCapitalization: TextCapitalization.none,
      prefixIcon: const StudioGlyph(RawGlyph.search),
      // Enter runs the lit command and the search keeps the keyboard.
      onEditingComplete: field.submit,
    ),
    itemBuilder: (context, command, states) {
      final c = command.data! as StudioCommand;
      return StudioMenuRow(
        label: Text(c.label),
        icon: c.icon,
        states: states,
        trailing: c.shortcut == null ? null : Text(c.shortcut!),
      );
    },
    groupBuilder: (context, group) {
      final theme = StudioTheme.of(context);
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          StudioSpacing.medium,
          StudioSpacing.medium,
          StudioSpacing.medium,
          StudioSpacing.tight,
        ),
        child: StudioLegend(Text(group), color: theme.colors.onDisplayMuted),
      );
    },
    emptyBuilder: (context) {
      final theme = StudioTheme.of(context);
      return Padding(
        padding: const EdgeInsets.all(StudioSpacing.medium),
        child: Text(
          emptyText ?? StudioLocalizations.of(context).commandPaletteEmptyLabel,
          style: theme.textTheme.secondary.copyWith(
            color: theme.colors.onDisplayMuted,
          ),
        ),
      );
    },
    layoutBuilder: (context, field, results) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        const SizedBox(height: StudioSpacing.small),
        Flexible(
          child: StudioSurface(
            decoration: StudioTheme.of(context).colors.displayDecoration
                .copyWith(radius: StudioTheme.of(context).radiusBank),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                StudioTheme.of(context).radiusBank,
              ),
              child: Padding(
                padding: const EdgeInsets.all(StudioMetrics.recessInset),
                child: results,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => _panel(
    context,
    style,
    _body(
      onSelected == null ? null : (c) => onSelected!(c.data! as StudioCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(StringProperty('hint', hint));
  }
}

Widget _panel(BuildContext context, StudioStyle? style, Widget child) {
  final theme = StudioTheme.of(context);
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  final layered = RawStyleOf([
    style,
    theme.components.commandPalette,
  ], const {});
  final outer = studioOuterCorners(
    theme,
    layered,
    theme.radiusPanel,
    Directionality.of(context),
  );
  return ConstrainedBox(
    constraints: layered.within(const BoxConstraints(maxWidth: 560)),
    child: DecoratedBox(
      decoration: studioShadowed(
        radii: outer,
        own: BorderRadius.circular(theme.radiusPanel),
        shadows: [
          BoxShadow(
            color: c.shadow.withValues(alpha: night ? 0.6 : 0.3),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: StudioSurface(
        decoration: layered.on(
          c.panelDecoration.copyWith(radius: theme.radiusPanel, brushed: true),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(StudioSpacing.medium),
          // A style's `textStyle` over the palette's words.
          // The palette is a plate: a key on it sits in a socket.
          child: StudioGroundScope(
            ground: StudioGround.plate,
            child: DefaultTextStyle.merge(
              style: layered.textStyle,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Shows a [StudioCommandPalette] of [commands] over the page, under a
/// dimmed barrier, and runs the command taken. Its search says [hint] while
/// empty; when null, the localized
/// [StudioLocalizations.commandPaletteHintText].
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `depth` and `shadows`.
///
/// ```dart
/// showStudioCommandPalette(context, commands: commands)
/// ```
Future<void> showStudioCommandPalette(
  BuildContext context, {
  required List<StudioCommand> commands,
  String? hint,
  StudioStyle? style,
}) {
  final theme = StudioTheme.of(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => StudioCommandPalette(
      commands: commands,
      hint: hint,
      autofocus: true,
      style: style,
    )._body(run),
    // The theme round the button that opens it, as the look's dialogs take.
    surfaceBuilder: (context, palette) => StudioTheme(
      data: theme,
      child: Padding(
        padding: const EdgeInsets.all(StudioSpacing.regular),
        child: Builder(builder: (context) => _panel(context, style, palette)),
      ),
    ),
  ).then((_) {});
}
