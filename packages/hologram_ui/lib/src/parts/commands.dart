import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/merge.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dialog.dart';
import 'menu.dart';
import 'text_field.dart';

/// A command of a [HologramMenuBarMenu]; [HologramMenuBarItem.divider] is a
/// rule between groups.
///
/// {@category Navigation}
@immutable
class HologramMenuBarItem {
  /// A command called [label] that does [onPressed]; null disables it.
  const HologramMenuBarItem({
    required this.label,
    this.onPressed,
    this.shortcut,
    this.checked,
    this.leading,
    this.isDestructiveAction = false,
  }) : _divider = false;

  /// A rule between groups of commands.
  const HologramMenuBarItem.divider()
    : label = '',
      onPressed = null,
      shortcut = null,
      checked = null,
      leading = null,
      isDestructiveAction = false,
      _divider = true;

  /// Its name.
  final String label;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// Its shortcut's label, shown at the row's end.
  final String? shortcut;

  /// Whether it is on, for a command that toggles; null for one that
  /// doesn't.
  final bool? checked;

  /// A glyph before its name.
  final Widget? leading;

  /// Whether it destroys something: its words in the danger light.
  final bool isDestructiveAction;

  final bool _divider;
}

/// A menu of a [HologramMenuBar].
///
/// {@category Navigation}
@immutable
class HologramMenuBarMenu {
  /// A menu called [label] of [items].
  const HologramMenuBarMenu({required this.label, required this.items});

  /// Its name on the bar.
  final String label;

  /// Its commands.
  final List<HologramMenuBarItem> items;
}

/// A desktop app's menus in a bar under its title, as a Mac's or a
/// Windows window's: each opens a panel of commands; arrows move along the
/// bar and down a menu, as the platform's do. Built on ui_core's
/// `RawMenuBar`.
///
/// {@category Navigation}
class HologramMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const HologramMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus.
  final List<HologramMenuBarMenu> menus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.menuBarStyle]: `backgroundColor`
  /// (the bar's ground), `sideColor` (its light), `foregroundColor` and
  /// `textStyle` (the menus' names, per state).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.menuBarStyle];
    final rest = RawStyleOf(layers, const {});
    // A glyph on one row gives every row its room.
    final lead = menus.any((m) => m.items.any((i) => i.leading != null));
    return RawMenuBar(
      semanticLabel: semanticLabel,
      mouseCursor: hologramCursor(layers),
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.label,
            children: [
              for (final item in menu.items)
                if (item._divider)
                  const RawMenuEntry.divider()
                else
                  RawMenuEntry(
                    label: item.label,
                    onPressed: item.onPressed,
                    shortcut: item.shortcut,
                    checked: item.checked,
                    leading: item.leading,
                    isDestructiveAction: item.isDestructiveAction,
                  ),
            ],
          ),
      ],
      barBuilder: (context, items) => ColoredBox(
        color: rest.backgroundColor ?? c.room,
        child: HologramSurface(
          kind: HologramSurfaceKind.header,
          color: rest.sideColor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 5),
            // The bar fills its width; its menus start at the start.
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(spacing: 2, children: items),
            ),
          ),
        ),
      ),
      dividerBuilder: (context) => const MenuRule(),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return HologramMenuRow(
            label: entry.labelWidget ?? Text(entry.label),
            states: states,
            chosen: entry.checked ?? false,
            leading: entry.leading ?? (lead ? const SizedBox() : null),
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
            isDestructiveAction: entry.isDestructiveAction,
          );
        }
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final look = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        return RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: HologramSurface(
            kind: HologramSurfaceKind.segment,
            states: {...states, if (open) WidgetState.selected},
            color: look.sideColor,
            radius: 7,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: theme.textTheme.label
                      .copyWith(
                        // A title waits in full ink, as a command does; the
                        // open one is lit, an off one faint.
                        color: off
                            ? c.inkFaint
                            : (look.foregroundColor ?? c.ink),
                      )
                      .merge(look.textStyle),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
        child: HologramPanel(
          animation: info.animation,
          buildDown: info.side == RawPopoverSide.below,
          child: MenuColumn(maxHeight: info.maxSize.height, items: items),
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

/// A command of a [HologramCommandPalette].
///
/// {@category Navigation}
@immutable
class HologramCommand {
  /// A command called [label] that does [onPressed]; null disables it.
  const HologramCommand({
    required this.label,
    this.onPressed,
    this.group,
    this.keywords = const [],
    this.shortcut,
    this.icon,
  });

  /// Its name, what the search matches first.
  final String label;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// The heading it sits under.
  final String? group;

  /// Other words the search matches.
  final List<String> keywords;

  /// Its shortcut's label, at the row's end.
  final String? shortcut;

  /// A glyph before its name.
  final Widget? icon;
}

/// A search over an app's commands: a field over the matches, grouped,
/// the best first; arrows move through them and Enter runs one. Open it
/// over the page with [showHologramCommandPalette]. Built on ui_core's
/// `RawCommandPalette`.
///
/// {@category Navigation}
class HologramCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const HologramCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// The commands.
  final List<HologramCommand> commands;

  /// Called with the command chosen, over its own
  /// [HologramCommand.onPressed].
  final ValueChanged<HologramCommand>? onSelected;

  /// The search field's hint: the localized Search by default.
  final String? hintText;

  /// What it says when nothing matches.
  final String? emptyText;

  /// Whether the field takes the focus when the palette appears.
  final bool autofocus;

  /// Its style over [HologramThemeData.commandPaletteStyle]: `sideColor`
  /// (the window's light), `maximumSize` (its width).
  final RawStyle? style;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final said = hintText ?? l.searchFieldLabel;
    return RawCommandPalette(
      mouseCursor: hologramCursor([style, theme.commandPaletteStyle]),
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            onPressed: command.onPressed,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.shortcut,
            enabled: command.onPressed != null,
            leading: command.icon,
            data: command,
          ),
      ],
      autofocus: autofocus,
      onSelected: run,
      fieldBuilder: (context, field) => HologramTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: said,
        semanticLabel: said,
        leading: HologramTheme.glyph(context, RawGlyph.search),
        onEditingComplete: field.submit,
      ),
      itemBuilder: (context, command, states) => HologramMenuRow(
        label: Text(command.label),
        leading: command.leading,
        trailing: command.shortcut == null ? null : Text(command.shortcut!),
        states: {...states, if (!command.enabled) WidgetState.disabled},
      ),
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 4),
        child: Semantics(
          header: true,
          child: Text(
            group,
            maxLines: 1,
            style: theme.textTheme.caption.copyWith(color: c.inkMuted),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          emptyText ?? l.noResultsLabel,
          style: theme.textTheme.body.copyWith(color: c.inkMuted),
        ),
      ),
      layoutBuilder: (context, field, results) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.all(10), child: field),
          Flexible(child: results),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _paletteWindow(
    context,
    style,
    _body(
      context,
      onSelected == null
          ? null
          : (c) => onSelected!(c.data! as HologramCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

Widget _paletteWindow(BuildContext context, RawStyle? style, Widget child) {
  final theme = HologramTheme.of(context);
  final look = RawStyleOf([style, theme.commandPaletteStyle], const {});
  final widest = look.maximumSize?.width;
  return ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: widest == null || widest.isInfinite ? 560 : widest,
    ),
    child: HologramSurface(
      kind: HologramSurfaceKind.float,
      color: look.sideColor,
      radius: hologramRadiusOf(look, theme.panelRadius + 2),
      build:
          HologramMerge.resolve(context, kind: HologramCommandPalette) ==
              HologramMerge.merge
          ? HologramMaterialize.maybeOf(context)
          : null,
      child: child,
    ),
  );
}

/// Opens a [HologramCommandPalette] of [commands] over the page, on the
/// dialog's scrim, materializing as a dialog does. Choosing a command closes
/// it, then runs the command; Escape or a tap on the scrim closes it.
///
/// {@category Navigation}
Future<void> showHologramCommandPalette(
  BuildContext context, {
  required List<HologramCommand> commands,
  String? hintText,
  String? emptyText,
  RawStyle? style,
}) async {
  final theme = HologramTheme.of(context);
  final l = RawWidgetsLocalizations.of(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<RawCommand>(
        RawModalDialogRoute<RawCommand>(
          motion: theme.motion.materialize,
          closeMotion: const RawMotion.timed(
            duration: Duration(milliseconds: 160),
            curve: Curves.easeInQuad,
          ),
          semanticLabel: l.commandPaletteLabel,
          barrierBuilder: (context, animation) =>
              HologramScrim(animation: animation, theme: theme),
          builder: (context, details) => HologramTheme(
            data: theme,
            child: HologramMaterialize(
              animation: details.animation,
              child: SafeArea(
                child: Align(
                  alignment: const Alignment(0, -0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Builder(
                      builder: (context) => _paletteWindow(
                        context,
                        style,
                        HologramCommandPalette(
                          commands: commands,
                          hintText: hintText,
                          emptyText: emptyText,
                          autofocus: true,
                          style: style,
                        )._body(context, (c) => Navigator.of(context).pop(c)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}
