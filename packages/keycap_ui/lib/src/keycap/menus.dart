/// Keycap's menus and small panels over the keyboard: [KeycapMenu] (a
/// key's list of actions), [KeycapContextMenu] (a secondary click's or a
/// long press's), [KeycapMenuBar] (a row of small keys, as a keyboard's
/// function row, each opening its menu), [KeycapCommandPalette] (a search
/// over every command), [KeycapPopover], [KeycapHoverCard] and
/// [KeycapTooltip]. Every open list is a [KeycapMenuPanel] of
/// [KeycapMenuRow]s, the one highlighted row on a plate inset in it.
library;

import 'editing.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'select.dart';
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawOverlayAnchor;
export 'package:ui_core/ui_core.dart' show RawCommand;
export 'package:ui_core/ui_core.dart' show RawMenuEntry;

double _rowHeight(BuildContext context) =>
    KeycapTheme.of(context).controlHeight - KeycapSpacing.tight;

bool _lit(Set<WidgetState> states) =>
    states.contains(WidgetState.focused) ||
    states.contains(WidgetState.hovered) ||
    states.contains(WidgetState.pressed);

/// A menu entry's row: its text (in the danger text colour when the entry
/// destroys something), its shortcut or a chevron to its submenu at the
/// end, a tick when it is checked.
Widget _entryRow(
  BuildContext context,
  RawMenuEntry entry,
  Set<WidgetState> states,
) {
  final enabled = entry.enabled && !states.contains(WidgetState.disabled);
  return KeycapMenuRow(
    label: keycapEntryLabel(entry.label, entry.labelWidget),
    height: _rowHeight(context),
    enabled: enabled,
    chosen: entry.checked ?? false,
    isDestructiveAction: entry.isDestructiveAction,
    highlighted:
        enabled && (_lit(states) || states.contains(WidgetState.selected)),
    trailing: entry.children != null
        ? keycapGlyph(context, RawGlyph.chevronEnd)
        : entry.shortcut == null
        ? null
        : Text(entry.shortcut!),
  );
}

/// A hairline between groups of rows.
Widget _divider(BuildContext context) {
  final c = KeycapTheme.of(context).colors;
  return Padding(
    padding: const EdgeInsets.symmetric(
      vertical: KeycapSpacing.tight,
      horizontal: KeycapSpacing.small,
    ),
    child: SizedBox(height: 1, child: ColoredBox(color: c.hairline)),
  );
}

/// The panel a menu's rows stand on, revealed as [info] runs.
Widget _panel(
  RawPopoverInfo info,
  List<Widget> items, {
  KeycapStyle? style,
  KeycapStyle? family,
}) => KeycapMenuLayer(
  style: style,
  child: KeycapMenuReveal(
    animation: info.animation,
    below: info.side != RawPopoverSide.above,
    child: ConstrainedBox(
      // The panel's size from the menu's style.
      constraints: keycapConstraints(
        RawStyleOf([style, family], const {}),
        minWidth: 200,
      ),
      child: KeycapMenuPanel(
        maxHeight: info.maxSize.height,
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    ),
  ),
);

KeycapStyle? _over(KeycapStyle? style, KeycapStyle? family) =>
    style?.merge(family) ?? family;

/// A key's menu: its actions in a panel laid over the keyboard. [builder]
/// draws the key (usually a [KeycapIconButton] with a "More" glyph) and
/// gets the anchor to open it with. The arrows move the highlighted row; Enter
/// runs it; Escape closes the menu and gives the key back its focus. An
/// entry marked [RawMenuEntry.isDestructiveAction] prints in the danger
/// text colour.
///
/// ```dart
/// KeycapMenu(entries: [RawMenuEntry(label: 'Rename', onPressed: rename), const RawMenuEntry.divider(), RawMenuEntry(label: 'Delete', isDestructiveAction: true, onPressed: delete)], builder: (context, anchor) => KeycapIconButton(icon: const Icon(LucideIcons.ellipsis), semanticLabel: 'More', onPressed: anchor.toggle))
/// ```
class KeycapMenu extends StatelessWidget {
  /// A menu of [entries].
  const KeycapMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.style,
  });

  /// The rows.
  final List<RawMenuEntry> entries;

  /// Draws the key that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The menu's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides, over [KeycapThemeData.menuStyle]: [RawStyle.backgroundColor] the
  /// panel, [RawStyle.overlayColor] the highlighted row's plate, [RawStyle.foregroundColor]
  /// and [RawStyle.textStyle] the rows' text, [RawStyle.padding] the
  /// panel's inset.
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    // It keeps inside the page's margin, as the page's own rows do.
    placement: RawPopoverPlacement(
      gap: KeycapSpacing.tight + 2,
      margin: KeycapSpacing.pageMargin(MediaQuery.widthOf(context)),
      matchAnchorWidth: false,
      maxWidth: 320,
    ),
    // While it is open the key's tooltip stays away: the menu is in sight.
    anchorBuilder: (context, anchor) =>
        _TooltipsHeld(held: anchor.isOpen, child: builder(context, anchor)),
    overlayBuilder: (context, info) => _panel(
      style: style,
      family: KeycapTheme.of(context).menuStyle,
      info,
      [
        for (final entry in entries)
          if (entry.divider)
            _divider(context)
          else
            RawButton(
              onPressed: entry.onPressed == null
                  ? null
                  : () {
                      info.close();
                      entry.onPressed!();
                    },
              checked: entry.checked,
              semanticLabel: entry.label,
              excludeSemantics: true,
              builder: (context, states, _) => KeycapMenuRow(
                label: keycapEntryLabel(entry.label, entry.labelWidget),
                height: _rowHeight(context),
                enabled: entry.onPressed != null,
                chosen: entry.checked ?? false,
                isDestructiveAction: entry.isDestructiveAction,
                highlighted: entry.onPressed != null && _lit(states),
                trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
              ),
            ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A menu that opens where a secondary click or a long press lands on
/// [child] (a note's row, a folder). Built on ui_core's
/// `RawContextMenu`. An entry marked [RawMenuEntry.isDestructiveAction]
/// prints in the danger text colour.
///
/// ```dart
/// KeycapContextMenu(entries: [RawMenuEntry(label: 'Pin', onPressed: pin)], child: row)
/// ```
class KeycapContextMenu extends StatelessWidget {
  /// A context menu over [child].
  const KeycapContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.style,
  });

  /// Overrides, over [KeycapThemeData.contextMenuStyle] and
  /// [KeycapThemeData.menuStyle]: as [KeycapMenu.style].
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// The rows.
  final List<RawMenuEntry> entries;

  /// What it opens over.
  final Widget child;

  /// The menu's name, for a screen reader.
  final String? semanticLabel;

  /// What a screen reader calls the region the menu opens over, for a
  /// [child] of several parts each heard inside it; null: the words of the
  /// parts in it. Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether [child] and the menu's "Show menu" are heard as one node, the
  /// child's words and actions with the menu's: for a child that is one
  /// thing (a message, a file's tile). False by default.
  final bool mergeSemantics;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    menuChildren: entries,
    semanticLabel: semanticLabel,
    regionLabel: regionLabel,
    mergeSemantics: mergeSemantics,
    itemBuilder: (context, entry, level, states) =>
        _entryRow(context, entry, states),
    surfaceBuilder: (context, info, items) => _panel(
      info,
      items,
      style: _over(style, KeycapTheme.of(context).contextMenuStyle),
    ),
    dividerBuilder: _divider,
    child: MouseRegion(
      cursor: SystemMouseCursors.contextMenu,
      hitTestBehavior: HitTestBehavior.opaque,
      child: child,
    ),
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
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A row of menus, as a keyboard's function row: small modifier keys set
/// side by side, each opening its menu in a panel under it and staying part
/// way down while it is open. The arrows move along the row and through a
/// menu. Built on ui_core's `RawMenuBar`.
///
/// ```dart
/// KeycapMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New note', shortcut: 'Ctrl+N', onPressed: newNote)])])
/// ```
class KeycapMenuBar extends StatelessWidget {
  /// A menubar of [menus].
  const KeycapMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// Overrides for the bar's keys, over [KeycapThemeData.menuBarStyle], as
  /// a key's: fill (the cap's top), foreground (its text), edge, side,
  /// shape. Its menus take [KeycapThemeData.menuStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `motion`.
  final KeycapStyle? style;

  /// The menus, each with its rows as children.
  final List<RawMenuEntry> menus;

  /// The bar's name, for a screen reader.
  final String? semanticLabel;

  /// A key's height.
  static const double height = 36;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return RawMenuBar(
      menus: menus,
      semanticLabel: semanticLabel,
      barBuilder: (context, items) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const SizedBox(width: KeycapMetrics.keyGap),
            item,
          ],
        ],
      ),
      dividerBuilder: _divider,
      surfaceBuilder: (context, info, items) => _panel(info, items),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return _entryRow(context, entry, states);
        }
        final open = states.contains(WidgetState.selected);
        final keyStates = {...states, if (!entry.enabled) WidgetState.disabled};
        var face = RawStyleOf([style, theme.menuBarStyle], keyStates).on(
          keycapKeyDecoration(
            theme,
            KeycapKind.modifier,
            keyStates,
            radius: theme.radius(RawCorner.extraSmall),
          ),
          theme.shapeScheme.corners,
          RawCorner.extraSmall,
        );
        if (open && !states.contains(WidgetState.pressed)) {
          face = face.copyWith(travel: keycapLatchTravel);
        }
        final sized = RawStyleOf([style, theme.menuBarStyle], keyStates);
        final tall = keycapControlSize(
          sized,
          Size(
            0,
            KeycapMetrics.grown(context, height, theme.textTheme.secondary),
          ),
        ).height;
        return RawTapTargetPadding(
          child: keycapSized(
            sized,
            SizedBox(
              height: tall,
              child: AnimatedKeycapCap(
                motion: RawStyleOf([
                  style,
                  theme.menuBarStyle,
                ], keyStates).motion,
                decoration: face,
                walls: theme.profile.walls(tall),
                child: Padding(
                  padding:
                      sized.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: KeycapSpacing.medium,
                      ),
                  child: Center(
                    widthFactor: 1,
                    child: RawCapCenter(
                      child: keycapEntryLabel(
                        entry.label,
                        entry.labelWidget,
                        maxLines: 1,
                        style: theme.textTheme.secondary
                            .merge(sized.textStyle)
                            .copyWith(
                              color: face.legend,
                              fontWeight:
                                  sized.textStyle?.fontWeight ??
                                  FontWeight.w500,
                            ),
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
    properties.add(IntProperty('menus', menus.length));
  }
}

/// The palette's search well.
class _PaletteWell extends StatelessWidget {
  const _PaletteWell({required this.field, required this.hint});

  final RawComboboxField field;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final focused = field.focusNode.hasFocus;
    final words = theme.textTheme.body.copyWith(color: c.text);
    return KeycapWell(
      radius: BorderRadius.circular(theme.radius(RawCorner.small)),
      borderColor: focused ? keycapFocusLight(c) : null,
      clip: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.medium),
        child: Row(
          children: [
            keycapGlyph(context, RawGlyph.search, size: 20, color: c.textMuted),
            const SizedBox(width: KeycapSpacing.small),
            Expanded(
              child: RawCapCenter(
                child: Semantics(
                  container: true,
                  label: hint,
                  child: RawTextEntryBox(
                    minHeight: theme.controlHeight,
                    controller: field.controller,
                    hint: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: words.copyWith(color: c.textMuted),
                    ),
                    child: RawTextField(
                      controller: field.controller,
                      focusNode: field.focusNode,
                      // What Material's field laid under the look's words, the words winning.
                      style: _materialBody.merge(words),
                      cursorColor: c.accent.top,
                      cursorWidth: 2,
                      onEditingComplete: field.submit,
                      keyboardAppearance: c.brightness,
                      contextMenuBuilder: KeycapTextContextMenu.editable,
                      selectionControls: KeycapTextSelectionControls.of(
                        defaultTargetPlatform,
                      ),
                      magnifierConfiguration: KeycapTextMagnifier.configuration,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

RawCommandPalette _palette({
  required List<RawCommand> commands,
  required ValueChanged<RawCommand>? onSelected,
  required String hint,
  required Widget empty,
  bool autofocus = true,
  double maxHeight = 360,
}) => RawCommandPalette(
  commands: commands,
  onSelected: onSelected,
  autofocus: autofocus,
  maxHeight: maxHeight,
  layoutBuilder: (context, field, results) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      field,
      const SizedBox(height: KeycapSpacing.small),
      results,
    ],
  ),
  fieldBuilder: (context, field) => ListenableBuilder(
    listenable: field.focusNode,
    builder: (context, _) => _PaletteWell(field: field, hint: hint),
  ),
  groupBuilder: (context, group) {
    final theme = KeycapTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: KeycapSpacing.medium,
        top: KeycapSpacing.small,
        bottom: KeycapSpacing.tight,
      ),
      child: Text(
        upperCaseFor(group, Localizations.maybeLocaleOf(context)),
        semanticsLabel: group,
        style: theme.textTheme.legend.copyWith(color: theme.colors.textMuted),
      ),
    );
  },
  emptyBuilder: (context) {
    final theme = KeycapTheme.of(context);
    return SizedBox(
      height: theme.controlHeight,
      child: Center(
        child: keycapText(
          empty,
          style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
        ),
      ),
    );
  },
  itemBuilder: (context, command, states) => KeycapMenuRow(
    label: keycapEntryLabel(command.label, command.labelWidget),
    height: _rowHeight(context),
    enabled: command.enabled,
    highlighted: command.enabled && _lit(states),
    trailing: command.shortcut == null ? null : Text(command.shortcut!),
  ),
);

/// A search over every command: a well to type in over the commands that
/// fit, grouped, the highlighted one run by Enter. Inline here; laid over the
/// screen by [showKeycapCommandPalette]. Built on ui_core's
/// `RawCommandPalette`.
///
/// ```dart
/// KeycapCommandPalette(commands: [RawCommand(label: 'New note', group: 'Notes', shortcut: 'Ctrl+N', onPressed: newNote)])
/// ```
class KeycapCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const KeycapCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.empty,
    this.autofocus = false,
    this.maxHeight = 320,
    this.style,
  });

  /// Overrides for the rows, over [KeycapThemeData.commandPaletteStyle] and
  /// [KeycapThemeData.menuStyle]: [RawStyle.overlayColor] the highlighted row's plate,
  /// [RawStyle.foregroundColor] and [RawStyle.textStyle] the rows' text.
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// What can be run.
  final List<RawCommand> commands;

  /// Called with the command run.
  final ValueChanged<RawCommand>? onSelected;

  /// What the empty well says; Keycap's "Search" when null.
  final String? hintText;

  /// What the list says when nothing fits; Keycap's "No results" when
  /// null.
  final Widget? empty;

  /// Whether the well takes focus when it first appears.
  final bool autofocus;

  /// The tallest the list stands.
  final double maxHeight;

  @override
  Widget build(BuildContext context) => KeycapMenuLayer(
    style: _over(style, KeycapTheme.of(context).commandPaletteStyle),
    child: keycapSized(
      RawStyleOf([
        style,
        KeycapTheme.of(context).commandPaletteStyle,
      ], const {}),
      _palette(
        commands: commands,
        onSelected: onSelected,
        hint: hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel,
        empty:
            empty ?? Text(RawWidgetsLocalizations.of(context).noResultsLabel),
        autofocus: autofocus,
        maxHeight: maxHeight,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('commands', commands.length));
  }
}

/// Lays a [KeycapCommandPalette] over the screen on a panel, the keyboard
/// dimmed under it; the command chosen runs once it has closed.
///
/// ```dart
/// showKeycapCommandPalette(context: context, commands: commands)
/// ```
Future<void> showKeycapCommandPalette({
  required BuildContext context,
  required List<RawCommand> commands,
  String? hintText,
  Widget? empty,
}) {
  final c = KeycapTheme.of(context).colors;
  final words = RawWidgetsLocalizations.of(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: c.scrim,
    palette: (run) => _palette(
      commands: commands,
      onSelected: run,
      hint: hintText ?? words.searchFieldLabel,
      empty: empty ?? Text(words.noResultsLabel),
    ),
    surfaceBuilder: (context, palette) => KeycapMenuLayer(
      style: KeycapTheme.of(context).commandPaletteStyle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KeycapSpacing.regular,
          ),
          child: KeycapPanel(
            child: Padding(
              padding: const EdgeInsets.all(KeycapSpacing.medium),
              child: palette,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A small panel of keycap plastic laid over the keyboard by its key
/// ([builder] draws the key and gets the anchor): a few words, a short
/// form. Escape or a tap outside closes it.
///
/// ```dart
/// KeycapPopover(builder: (context, anchor) => KeycapIconButton(icon: keycapGlyph(context, RawGlyph.info), semanticLabel: 'About sync', onPressed: anchor.toggle), content: (context, close) => const Text('Notes sync when you are online.'))
/// ```
class KeycapPopover extends StatelessWidget {
  /// A popover.
  const KeycapPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 300,
    this.style,
  });

  /// Draws the key that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What it holds; `close` puts it away.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its name, for a screen reader.
  final String? semanticLabel;

  /// Its width.
  final double width;

  /// Overrides, over [KeycapThemeData.tooltipStyle]: [RawStyle.backgroundColor] its
  /// plastic.
  ///
  /// Reads only `fill`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      gap: KeycapSpacing.small,
      margin: KeycapSpacing.pageMargin(MediaQuery.widthOf(context)),
      matchAnchorWidth: false,
      maxWidth: width,
      preferredExtent: 240,
    ),
    // While it is open the key's tooltip stays away: the menu is in sight.
    anchorBuilder: (context, anchor) =>
        _TooltipsHeld(held: anchor.isOpen, child: builder(context, anchor)),
    overlayBuilder: (context, info) => KeycapMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: _Card(
        width: width,
        style: style,
        maxHeight: info.maxSize.height,
        child: content(context, info.close),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    required this.width,
    this.style,
    this.maxHeight,
  });

  final Widget child;
  final double width;
  final KeycapStyle? style;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    return SizedBox(
      width: keycapControlSize(layered, Size(width, 0)).width,
      child: Padding(
        padding: const EdgeInsets.only(bottom: KeycapSpacing.small),
        child: KeycapPanel(
          radius: BorderRadius.circular(KeycapMenuPanel.radius),
          color: layered.backgroundColor,
          child: ConstrainedBox(
            constraints: keycapConstraints(
              layered,
              maxHeight: maxHeight ?? double.infinity,
            ),
            child: SingleChildScrollView(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(KeycapSpacing.regular),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body
                    .merge(layered.textStyle)
                    .copyWith(
                      color: layered.textStyle?.color ?? theme.colors.text,
                    ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card laid over the keyboard while a pointer rests on [child] (a
/// person's name, a linked note): more about it, read not pressed. Touch
/// and keyboards reach the same through [child]'s own action.
///
/// ```dart
/// KeycapHoverCard(card: (context) => const Text('Rosa Vidal · 41 notes'), child: const Text('Rosa'))
/// ```
class KeycapHoverCard extends StatelessWidget {
  /// A hover card over [child].
  const KeycapHoverCard({
    super.key,
    required this.child,
    required this.card,
    this.width = 280,
    this.style,
  });

  /// What a pointer rests on.
  final Widget child;

  /// What the card says.
  final WidgetBuilder card;

  /// Its width.
  final double width;

  /// Overrides, over [KeycapThemeData.tooltipStyle].
  ///
  /// Reads only `fill`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: RawPopoverPlacement(
      gap: KeycapSpacing.small,
      margin: KeycapSpacing.pageMargin(MediaQuery.widthOf(context)),
      matchAnchorWidth: false,
      maxWidth: width,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => KeycapMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: _Card(
        width: width,
        style: style,
        child: Builder(builder: card),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A key's name in a few words, on a small dark tab over it while a
/// pointer rests on it, a finger holds it or the keyboard's focus is on
/// it. Built on Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusTrigger`
/// and `RawTooltipPlacement`.
///
/// Over the key that opens a [KeycapMenu] or a [KeycapPopover], put it in
/// their `builder`, round the key. There it holds its tab back while the
/// menu is open, so Escape closes the menu at once. A tooltip round the
/// whole menu can't tell that the menu is open: its tab can show over the
/// open menu and, on Flutter 3.50, take the first Escape.
///
/// ```dart
/// KeycapTooltip(message: 'Bold', child: KeycapIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', onPressed: bold))
/// ```
class KeycapTooltip extends StatelessWidget {
  /// A tooltip over [child].
  const KeycapTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// Its text, and what a screen reader hears.
  final String? message;

  /// Its text as a widget, shown in place of [message] (a screen reader
  /// hears [message], or the widget's text when it is a [Text]).
  final Widget? richMessage;

  /// What it names.
  final Widget child;

  /// Overrides, over [KeycapThemeData.tooltipStyle]: [RawStyle.backgroundColor] the
  /// tab, [RawStyle.foregroundColor] its text, [RawStyle.fixedSize],
  /// [RawStyle.minimumSize] and [RawStyle.maximumSize] its box.
  ///
  /// `depth` doesn't apply: the tab is flat, with no walls to raise.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => _KeycapTooltipBody(
    message: message ?? keycapTextOf(richMessage) ?? '',
    shown: richMessage ?? Text(message ?? ''),
    style: style,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message, defaultValue: null));
  }
}

/// [KeycapTooltip]'s state: whether its tooltip is there, and the key kept
/// the same as it comes and goes.
class _KeycapTooltipBody extends StatefulWidget {
  const _KeycapTooltipBody({
    required this.message,
    required this.shown,
    required this.style,
    required this.child,
  });

  final String message;
  final Widget shown;
  final KeycapStyle? style;
  final Widget child;

  @override
  State<_KeycapTooltipBody> createState() => _KeycapTooltipState();
}

class _KeycapTooltipState extends State<_KeycapTooltipBody> {
  // The key keeps its own state (its focus, its press, its hover) as the
  // tooltip round it comes and goes.
  final GlobalKey _control = GlobalKey();

  // Whether the key's menu or popover is open (see build).
  bool _held = false;

  // Whether a mouse is over the key.
  bool _hovered = false;

  // No tooltip round the key: while it is held, and after it while a mouse
  // still rests on the key. A press had put the tab away as the menu opened,
  // and a tooltip mounted under a resting pointer would show it again with no
  // pointer coming back, so it waits for the pointer to leave.
  bool _bare = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _held =
        context.dependOnInheritedWidgetOfExactType<_TooltipsHeld>()?.held ??
        false;
    _bare = _held || (_bare && _hovered);
  }

  void _enter(PointerEnterEvent event) => _hovered = true;

  void _exit(PointerExitEvent event) {
    _hovered = false;
    if (_bare && !_held && mounted) setState(() => _bare = false);
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.tooltipStyle], const {});
    final outline = keycapStyledOutline(theme, layered, RawCorner.extraSmall);
    // A tip the style sizes takes that box; the placement's width yields to
    // it.
    final sized =
        layered.fixedSize != null ||
        layered.minimumSize != null ||
        layered.maximumSize != null;
    final fixedWidth = layered.fixedSize?.width;
    final widest = fixedWidth != null && fixedWidth.isFinite
        ? fixedWidth
        : layered.maximumSize?.width ??
              math.max(260.0, layered.minimumSize?.width ?? 0);
    final cast =
        layered.shadows ??
        [
          BoxShadow(
            color: c.shadow.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ];
    // It shows on the keyboard's focus as well.
    final control = KeyedSubtree(
      key: _control,
      child: MouseRegion(
        opaque: false,
        onEnter: _enter,
        onExit: _exit,
        child: RawTooltipFocusTrigger(child: widget.child),
      ),
    );
    // Over a key whose menu or popover is open the tab is held back, as a
    // modal menu's barrier keeps a pointer from the key under it: no
    // tooltip at all, not an empty one. An open tooltip takes the first
    // Escape (Flutter 3.50's RawTooltip dismisses the open tips before
    // anything else hears it), so an empty one would keep the menu open.
    // The key's name is still said.
    if (_bare) {
      return MergeSemantics(
        child: Semantics(tooltip: message, child: control),
      );
    }
    // One node, the tooltip on its control, as the published look read.
    return MergeSemantics(
      child: RawTooltipPlacement(
        placement: RawPopoverPlacement(
          side: RawPopoverSide.above,
          align: RawPopoverAlign.center,
          gap: KeycapSpacing.tight + 2,
          matchAnchorWidth: false,
          maxWidth: widest,
          preferredExtent: 48,
        ),
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, animation) => FadeTransition(
            opacity: animation,
            child: Container(
              constraints: sized ? keycapConstraints(layered) : null,
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: KeycapSpacing.small + 2,
                    vertical: KeycapSpacing.tight + 2,
                  ),
              decoration: outline == null && layered.side == null
                  ? BoxDecoration(
                      color: layered.backgroundColor ?? c.toast,
                      borderRadius: BorderRadius.circular(
                        theme.radius(RawCorner.extraSmall),
                      ),
                      boxShadow: cast,
                    )
                  : ShapeDecoration(
                      color: layered.backgroundColor ?? c.toast,
                      shape:
                          (outline ??
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      theme.radius(RawCorner.extraSmall),
                                    ),
                                  ))
                              .copyWith(side: layered.side ?? BorderSide.none),
                      shadows: cast,
                    ),
              child: keycapText(
                widget.shown,
                style: theme.textTheme.secondary
                    .merge(layered.textStyle)
                    .copyWith(
                      color:
                          layered.foregroundColor ??
                          layered.textStyle?.color ??
                          c.onToast,
                    ),
              ),
            ),
          ),
          child: control,
        ),
      ),
    );
  }
}

/// Whether the [KeycapTooltip]s under it hold their tabs back: the key's own
/// menu or popover is open.
class _TooltipsHeld extends InheritedWidget {
  const _TooltipsHeld({required this.held, required super.child});

  final bool held;

  @override
  bool updateShouldNotify(_TooltipsHeld oldWidget) => held != oldWidget.held;
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
