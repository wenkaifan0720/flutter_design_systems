/// Keycap's menus, menu bar, command palette, popover, hover card and tooltip.
library;

import 'editing.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'route_theme.dart';
import 'select.dart';
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawOverlayAnchor;
export 'package:ui_core/ui_core.dart' show RawCommand;
export 'package:ui_core/ui_core.dart' show RawMenuEntry;
export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

double _rowHeight(BuildContext context) =>
    KeycapTheme.of(context).controlHeight - KeycapSpacing.tight;

bool _lit(Set<WidgetState> states) =>
    states.contains(WidgetState.focused) ||
    states.contains(WidgetState.hovered) ||
    states.contains(WidgetState.pressed);

/// A row of a menu.
Widget _entryRow(
  BuildContext context,
  RawMenuEntry entry,
  Set<WidgetState> states,
) {
  final enabled = entry.enabled && !states.contains(WidgetState.disabled);
  return KeycapMenuRow(
    label: keycapEntryLabel(entry.label, entry.labelWidget),
    leading: entry.leading,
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

/// A line between groups of rows.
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

/// The panel of a menu.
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

/// A menu that opens from the button of [builder]. The arrow keys move through
/// it, Enter chooses, and Escape closes it.
///
/// ```dart
/// KeycapMenu(entries: [RawMenuEntry(label: 'Rename', onPressed: rename), const RawMenuEntry.divider(), RawMenuEntry(label: 'Delete', isDestructiveAction: true, onPressed: delete)], builder: (context, anchor) => KeycapIconButton(icon: const Icon(LucideIcons.ellipsis), semanticLabel: 'More', onPressed: anchor.toggle))
/// ```
class KeycapMenu extends StatelessWidget {
  /// A menu with [entries] for the button of [builder].
  const KeycapMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// The rows, in order.
  final List<RawMenuEntry> entries;

  /// Builds the button, which opens the menu with the anchor it gets.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it is in line with the start, the middle or the end of the button.
  final RawPopoverAlign align;

  /// The style; it overrides [KeycapThemeData.menuStyle]. `backgroundColor` is
  /// for the panel, `overlayColor` for the highlighted row, and
  /// `foregroundColor` and `textStyle` for the text.
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    closeMotion: keycapListCloses(context),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    // It keeps inside the page's margin, as the page's own rows do.
    placement: RawPopoverPlacement(
      align: align,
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
                leading: entry.leading,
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

/// A menu for [child], opened at the pointer by a right click, a long press or
/// the menu key.
///
/// ```dart
/// KeycapContextMenu(entries: [RawMenuEntry(label: 'Pin', onPressed: pin)], child: row)
/// ```
class KeycapContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const KeycapContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.contextMenuStyle] and
  /// [KeycapThemeData.menuStyle].
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  /// The rows, in order.
  final List<RawMenuEntry> entries;

  /// The widget the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The name for a screen reader of a [child] that holds several things; null
  /// uses the text in it. Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether a screen reader gets [child] and its menu as one item. Set it for
  /// a child that is a single thing, such as a message.
  final bool mergeSemantics;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    closeMotion: keycapListCloses(context),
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

/// A menu bar for a desktop app. The left and right arrow keys move between the
/// menus, up and down inside of one.
///
/// ```dart
/// KeycapMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New note', shortcut: 'Ctrl+N', onPressed: newNote)])])
/// ```
class KeycapMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const KeycapMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.menuBarStyle]. It is for the
  /// buttons of the bar; the menus have [KeycapThemeData.menuStyle].
  ///
  /// Also uses `motion`.
  final KeycapStyle? style;

  /// The menus, in order, each with its rows as `children`.
  final List<RawMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The height of a button.
  static const double height = 36;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return RawMenuBar(
      closeMotion: keycapListCloses(context),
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
                walls: keycapWalls(theme, tall),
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

/// The search field of a command palette.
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
  layoutBuilder: (context, field, results) => RawScrollingBody(
    // A row at least; with less, the field scrolls away with the list.
    minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
    childMayScroll: true,
    top: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        const SizedBox(height: KeycapSpacing.small),
      ],
    ),
    child: results,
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
    leading: command.leading,
    height: _rowHeight(context),
    enabled: command.enabled,
    highlighted: command.enabled && _lit(states),
    trailing: command.shortcut == null ? null : Text(command.shortcut!),
  ),
);

/// A command palette: a search field with a list of commands that gets shorter
/// as the user types. The arrow keys move through the list and Enter runs the
/// highlighted command. To show it over a page, use [showKeycapCommandPalette].
///
/// ```dart
/// KeycapCommandPalette(commands: [RawCommand(label: 'New note', group: 'Notes', shortcut: 'Ctrl+N', onPressed: newNote)])
/// ```
class KeycapCommandPalette extends StatelessWidget {
  /// A search in [commands].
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

  /// The style; it overrides [KeycapThemeData.commandPaletteStyle] and
  /// [KeycapThemeData.menuStyle]. It is for the rows, and `overlayColor` is for
  /// the highlighted one.
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  /// The commands, in order.
  final List<RawCommand> commands;

  /// Called with the command that the user chose.
  final ValueChanged<RawCommand>? onSelected;

  /// Shown while the search field is empty; null says "Search" in the user's
  /// language.
  final String? hintText;

  /// Shown if nothing matches; null says "No results" in the user's language.
  final Widget? empty;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The largest height of the list, from which on it scrolls.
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

/// Opens a [KeycapCommandPalette] with [commands] over the page. Choosing a
/// command closes it and runs the command.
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
  final dressed = keycapRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: c.scrim,
    palette: (run) => _palette(
      commands: commands,
      onSelected: run,
      hint: hintText ?? words.searchFieldLabel,
      empty: empty ?? Text(words.noResultsLabel),
    ),
    surfaceBuilder: (context, palette) => dressed(
      Builder(
        builder: (context) => KeycapMenuLayer(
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
      ),
    ),
  );
}

/// A small panel with [content] that opens beside the button of [builder].
/// Escape or a press outside closes it.
///
/// ```dart
/// KeycapPopover(builder: (context, anchor) => KeycapIconButton(icon: keycapGlyph(context, RawGlyph.info), semanticLabel: 'About sync', onPressed: anchor.toggle), content: (context, close) => const Text('Notes sync when you are online.'))
/// ```
class KeycapPopover extends StatelessWidget {
  /// A popover for the button of [builder].
  const KeycapPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.width = 300,
    this.style,
  });

  /// Builds the button, which opens the panel with the anchor it gets.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds the content, with a function that closes the panel.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it is in line with the start, the middle or the end of the button.
  /// For a button at the end of a page, use [RawPopoverAlign.end].
  final RawPopoverAlign align;

  /// The width.
  final double width;

  /// The style; it overrides [KeycapThemeData.tooltipStyle]. It is for the
  /// panel. Uses only `backgroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    closeMotion: keycapListCloses(context),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: align,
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

/// A small panel with [card] that opens while a mouse is over [child].
///
/// ```dart
/// KeycapHoverCard(card: (context) => const Text('Rosa Vidal · 41 notes'), child: const Text('Rosa'))
/// ```
class KeycapHoverCard extends StatelessWidget {
  /// A hover card for [child].
  const KeycapHoverCard({
    super.key,
    required this.child,
    required this.card,
    this.width = 280,
    this.style,
    this.controller,
  });

  /// The widget that opens it.
  final Widget child;

  /// Builds the content of the panel.
  final WidgetBuilder card;

  /// The width.
  final double width;

  /// The style; it overrides [KeycapThemeData.tooltipStyle]. It is for the
  /// panel. Uses only `backgroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// Opens and closes the card, as with a tap on a phone; null creates one.
  final MenuController? controller;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    closeMotion: keycapListCloses(context),
    controller: controller,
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

/// A tooltip: a short text above [child] while a mouse is over it, when it gets
/// the keyboard focus, or on a long press. A screen reader reads it too.
///
/// For the button of a [KeycapMenu] or a [KeycapPopover], put the tooltip into
/// their `builder`, so that it doesn't show over the open menu.
///
/// ```dart
/// KeycapTooltip(message: 'Bold', child: KeycapIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', onPressed: bold))
/// ```
class KeycapTooltip extends StatelessWidget {
  /// A tooltip for [child] with [message].
  const KeycapTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// The text.
  final String? message;

  /// A widget in place of [message]. A screen reader reads [message], or the
  /// text of this if it is a [Text].
  final Widget? richMessage;

  /// The widget it explains.
  final Widget child;

  /// The style; it overrides [KeycapThemeData.tooltipStyle].
  ///
  /// Doesn't use `sideColor` and `overlayColor`.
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

/// The text of a [KeycapTooltip], while it shows and while it doesn't.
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
      return RawTooltipSemantics(
        child: Semantics(tooltip: message, child: control),
      );
    }
    return RawTooltipSemantics(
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
          ignorePointer: true,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: ExcludeSemantics(
              child: FadeTransition(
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
                      ? RawBoxDecoration(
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
                                  .copyWith(
                                    side: layered.side ?? BorderSide.none,
                                  ),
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
            ),
          ),
          child: control,
        ),
      ),
    );
  }
}

/// Whether the tooltips in it stay hidden, because the menu or the popover of
/// their button is open.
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
