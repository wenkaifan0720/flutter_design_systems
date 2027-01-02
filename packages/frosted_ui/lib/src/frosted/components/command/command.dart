import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/cap.dart';
import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/bare_field.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/solid.dart';
import '../../parts/keys.dart';
import '../../parts/menu_wake.dart';
import '../../parts/panel.dart';
import '../../parts/soft_routes.dart';
import '../../theme.dart';
import '../host.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart' show frostedText;

export 'package:ui_core/ui_core.dart' show RawCommand;
export 'package:ui_core/ui_core.dart' show RawMenuEntry;

// ---------------------------------------------------------------------------
// Shortcuts
// ---------------------------------------------------------------------------

/// The text for the keys of a [shortcut], for [RawMenuEntry.shortcut] or
/// [RawCommand.shortcut]: "⇧⌘Z" on macOS and iOS, and "Ctrl+Shift+Z" elsewhere.
/// Without a [platform] it uses the real one.
///
/// ```dart
/// RawMenuEntry(label: 'Redo', shortcut: frostedShortcutLabel(context, const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true)), onPressed: redo)
/// ```
String frostedShortcutLabel(
  BuildContext context,
  MenuSerializableShortcut shortcut, {
  TargetPlatform? platform,
}) {
  final on = platform ?? defaultTargetPlatform;
  final apple = on == TargetPlatform.macOS || on == TargetPlatform.iOS;
  return rawShortcutKeys(
    context,
    shortcut,
    platform: on,
  ).join(apple ? '' : '+');
}

// ---------------------------------------------------------------------------
// Menu bar
// ---------------------------------------------------------------------------

/// The menu bar of a desktop app: File, Edit, View.
///
/// While a menu is open the pointer opens the others too. The arrow keys move
/// through the bar and the menus, Enter runs an item, and Escape closes the
/// menu. An item can have a check mark and a shortcut, written with
/// [frostedShortcutLabel].
///
/// ```dart
/// FrostedMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', shortcut: '⌘N', onPressed: create), RawMenuEntry.divider(), RawMenuEntry(label: 'Close', onPressed: close)])])
/// ```
class FrostedMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const FrostedMenuBar({
    required this.menus,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The menus.
  final List<RawMenuEntry> menus;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.menuBar], for its surface, its
  /// size, its text and its icons. Its items keep their own surfaces.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.menuBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    // Its menus tell a key's opening from a pointer's (FrostedMenuWake).
    FrostedLastInput.watch();
    final t = context.frostedTheme;
    // The bar is drawn at its 32 high items and the inset round them; each
    // item's target (the floor, 40) overhangs it, centred.
    const item = 32.0, inset = FrostedSpacing.s4;
    final target = FrostedBreakpoints.hitTargetOf(context);
    final reach = math.max(item + 2 * inset, target);
    final bar = FrostedStyleLayers(
      style,
      t.components.menuBar,
      const <WidgetState>{},
      t,
    );
    // The style's padding is the room round the items, over the bar's face.
    final room =
        bar.paddingIn(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: inset);
    // An app's outline for the bar: each item's plate runs concentric inside
    // it, the bar's inset less; nothing given, the look's own.
    final own = t.corner(RawCorner.small, FrostedCorners.r10);
    final itemCut = bar.within(FrostedCorners.medium, own: own, by: inset);
    final itemRadius = FrostedStyleLayers.radiusOf(itemCut, item, own);
    return RawMenuBar(
      menus: menus,
      // Frosted's rows follow a moving pointer (FrostedPanelRow.followsPointer,
      // woken by FrostedMenuWake); ui_core's follow lights the row a menu
      // opens under a resting pointer, so a menu the keys open would light
      // that row rather than the first.
      highlightFollowsPointer: false,
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).menuBarLabel,
      barBuilder: (context, items) => SizedBox(
        height: reach,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              top: (reach - item) / 2 - inset,
              bottom: (reach - item) / 2 - inset,
              child: FrostedGlass(
                material: FrostedMaterial.paint,
                radius: BorderRadius.circular(
                  t.corner(RawCorner.medium, FrostedCorners.r12),
                ),
                color: frostedWash(context, t.glass.fill),
                ring: frostedLitEdge(t, t.colorScheme.border),
              ),
            ),
            // Its items stand on the bar's glass: the glass's ink where the
            // page's takes the backdrop's (FrostedPageForeground).
            FrostedPageForegroundScope.onFill(
              context,
              Padding(
                padding: room,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: FrostedSpacing.s2,
                  children: items,
                ),
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.bar) {
          final on =
              states.contains(WidgetState.selected) ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final face = SizedBox(
            height: item,
            child: FrostedGlass(
              material: FrostedMaterial.paint,
              radius: BorderRadius.circular(itemRadius),
              shape: itemCut,
              color: on ? t.glass.tint : null,
              padding: const EdgeInsets.symmetric(
                horizontal: FrostedSpacing.s10,
              ),
              child: Center(
                widthFactor: 1,
                child: frostedText(
                  context,
                  entry.labelWidget ?? Text(entry.label),
                  t.textTheme.labelLarge.c(
                    states.contains(WidgetState.disabled)
                        ? t.colorScheme.textTertiary
                        : t.colorScheme.textPrimary,
                  ),
                ),
              ),
            ),
          );
          return SizedBox(
            height: reach,
            child: Center(
              widthFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: target),
                // The bar's style is its face's alone: an item keeps its own.
                child: FrostedPartSurface.taken(
                  child: frostedRingFor(
                    states,
                    face,
                    radius: itemRadius,
                    shape: itemCut,
                  ),
                ),
              ),
            ),
          );
        }
        return _menuRow(
          context,
          entry,
          states,
          glyphs: _glyphsBeside(entry, menus),
        );
      },
      dividerBuilder: frostedMenuDivider,
      surfaceBuilder: frostedMenuSurface,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<RawMenuEntry>('menus', menus))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// An item of a menu: a check mark or an icon, the label, and at the end the
/// shortcut or the arrow of a submenu. When one item of the menu has an icon
/// ([glyphs]), the others keep its space.
Widget _menuRow(
  BuildContext context,
  RawMenuEntry entry,
  Set<WidgetState> states, {
  required bool glyphs,
}) {
  final t = context.frostedTheme;
  final shortcut = entry.shortcut;
  return ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth:
          FrostedChromeMetrics.menuLeast - 2 * FrostedChromeMetrics.menuInset,
      maxWidth: 240 - 2 * FrostedChromeMetrics.menuInset,
    ),
    child: FrostedPanelRow(
      label: entry.labelWidget ?? Text(entry.label),
      leading: entry.leading,
      followsPointer: true,
      isDestructiveAction: entry.isDestructiveAction,
      states: {...states, if (entry.checked ?? false) WidgetState.selected},
      checkable: glyphs || entry.checked != null,
      trailing: entry.isSubmenu
          ? FrostedGlyph(
              RawGlyph.chevronEnd,
              size: FrostedChromeMetrics.menuItemGlyph,
              color: t.colorScheme.textTertiary,
            )
          : shortcut == null
          ? null
          : FrostedKeys(shortcut),
    ),
  );
}

// Whether a glyph stands in the menu of [entries], or of one of its submenus,
// that [entry] is in.
bool _glyphsBeside(RawMenuEntry entry, List<RawMenuEntry> entries) =>
    entries.contains(entry)
    ? entries.any((e) => e.leading != null)
    : entries.any((e) => _glyphsBeside(entry, e.children ?? const []));

/// The thin line between groups of items.
Widget frostedMenuDivider(BuildContext context) => Padding(
  padding: const EdgeInsets.symmetric(vertical: FrostedSpacing.s4),
  child: SizedBox(
    height: FrostedStrokes.hairline,
    child: ColoredBox(color: context.frostedTheme.colorScheme.border),
  ),
);

/// The panel of a menu with its [items], which scroll when there is little
/// space.
Widget frostedMenuSurface(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
) => FrostedPanel(
  presence: info.animation,
  // As wide as its rows: a context menu's overlay offers the window's
  // width, which a stretched column would take.
  child: IntrinsicWidth(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: info.maxSize.height),
      child: SingleChildScrollView(
        child: FrostedMenuWake(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.menuItemsGap,
            children: items,
          ),
        ),
      ),
    ),
  ),
);

// ---------------------------------------------------------------------------
// Context menu
// ---------------------------------------------------------------------------

/// A menu that opens over [child] with a right click or a long press, with
/// Shift+F10 or the menu key, or with an action of the screen reader.
///
/// Its items are those of a [FrostedMenuBar]. Escape, a press outside or the
/// back button closes it, and the focus goes back. On the web the menu of the
/// browser doesn't open.
///
/// ```dart
/// FrostedContextMenu(items: [RawMenuEntry(label: 'Copy', onPressed: copy), RawMenuEntry.divider(), RawMenuEntry(label: 'Delete', onPressed: delete)], child: card)
/// ```
class FrostedContextMenu extends StatelessWidget {
  /// A menu with [items] for [child].
  const FrostedContextMenu({
    required this.items,
    required this.child,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The items: actions, submenus and dividers. With none there is no menu.
  final List<RawMenuEntry> items;

  /// What opens the menu.
  final Widget child;

  /// The name of the menu for a screen reader; null for none.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.contextMenu], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.contextMenu],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    // Its menu tells a key's opening from a pointer's (FrostedMenuWake).
    FrostedLastInput.watch();
    return RawContextMenu(
      menuChildren: items,
      // Frosted's rows follow a moving pointer (FrostedPanelRow.followsPointer,
      // woken by FrostedMenuWake); ui_core's follow lights the row a menu
      // opens under a resting pointer, so a menu the keys open would light
      // that row rather than the first.
      highlightFollowsPointer: false,
      semanticLabel: semanticLabel,
      itemBuilder: (context, entry, level, states) =>
          _menuRow(context, entry, states, glyphs: _glyphsBeside(entry, items)),
      dividerBuilder: frostedMenuDivider,
      surfaceBuilder: frostedMenuSurface,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<RawMenuEntry>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Command palette
// ---------------------------------------------------------------------------

/// A list of [commands] with a search field, in groups by [RawCommand.group].
///
/// The arrow keys move through the matches, Enter runs one, and Escape closes
/// the list. A screen reader reads how many there are.
///
/// Use it on a page, or open it over the app with [show]. For Ctrl+K or ⌘K use
/// ui_core's `RawCommandShortcut`.
///
/// ```dart
/// FrostedCommand.show(context, commands: [RawCommand(label: 'New payment', group: 'Money', shortcut: '⌘P', onPressed: pay), RawCommand(label: 'Settings', onPressed: openSettings)])
/// ```
class FrostedCommand extends StatelessWidget {
  /// A list of [commands].
  const FrostedCommand({
    required this.commands,
    this.onSelected,
    this.hintText,
    this.width = 520,
    this.maxHeight = 360,
    this.labelText,
    this.style,
    super.key,
  });

  /// The commands.
  final List<RawCommand> commands;

  /// Called with the command that runs, besides its own `onPressed`.
  final ValueChanged<RawCommand>? onSelected;

  /// The hint in the search field; null uses "Type a command or search".
  final String? hintText;

  /// Its width.
  final double width;

  /// The greatest height of the matches, before they scroll.
  final double maxHeight;

  /// Its name for a screen reader.
  final String? labelText;

  /// Opens a list of [commands] over the whole app. Running a command closes
  /// it.
  static Future<void> show(
    BuildContext context, {
    required List<RawCommand> commands,
    String? hintText,
  }) {
    final t = context.frostedTheme;
    final navigator = FrostedHost.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return showRawCommandPalette(
      context: navigator.context,
      // The page under the palette dims and softens, as under every raised
      // slab.
      barrierBuilder: frostedSoftBarrier(
        color: t.colorScheme.overlay,
        soften: t.materials.soften,
      ),
      barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
      transitionBuilder: (context, animation, _, child) =>
          frostedForming(animation, child),
      palette: (run) => _palette(
        context,
        commands: commands,
        onSelected: run,
        hint: hintText,
        maxHeight: 360,
        label: null,
      ),
      surfaceBuilder: (dialogContext, palette) => themes.wrap(
        FrostedPanel(width: 520, padding: EdgeInsets.zero, child: palette),
      ),
    );
  }

  static RawCommandPalette _palette(
    BuildContext context, {
    required List<RawCommand> commands,
    required ValueChanged<RawCommand>? onSelected,
    required String? hint,
    required double maxHeight,
    required String? label,
  }) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    return RawCommandPalette(
      commands: commands,
      onSelected: onSelected,
      maxHeight: maxHeight,
      semanticLabel: label ?? words.searchCommands,
      // At least the field's height, growing with larger text; the line
      // stands on its centre by the row's alignment.
      fieldBuilder: (context, field) => frostedFieldFloor(
        context,
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: frostedFieldHeight(context)),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FrostedChromeMetrics.fieldInset,
            ),
            // The line answers taps from the field's top to its bottom.
            child: FrostedFieldLineBox(
              child: Row(
                spacing: FrostedSpacing.s10,
                children: [
                  FrostedGlyph(
                    RawGlyph.search,
                    size: FrostedIconSize.i18,
                    color: t.colorScheme.textTertiary,
                  ),
                  Expanded(
                    child: FrostedBareField(
                      controller: field.controller,
                      focusNode: field.focusNode,
                      hintText: hint ?? words.searchCommands,
                      labelText: label ?? words.searchCommands,
                      // Return runs the command and the search keeps the
                      // focus, as the combobox's.
                      onEditingComplete: field.submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      layoutBuilder: (context, field, results) => RawScrollingBody(
        // A row at least; with less, the field scrolls away with the list.
        minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
        childMayScroll: true,
        top: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            field,
            SizedBox(
              height: FrostedStrokes.hairline,
              child: ColoredBox(color: t.colorScheme.border),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(FrostedChromeMetrics.menuInset),
          child: FrostedNested.inset(
            context,
            FrostedChromeMetrics.menuInset,
            results,
          ),
        ),
      ),
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsets.fromLTRB(
          FrostedChromeMetrics.menuHeadSide,
          FrostedSpacing.s8,
          FrostedChromeMetrics.menuHeadSide,
          FrostedSpacing.s4,
        ),
        child: Text(group, style: t.textTheme.labelMedium.line(15.6)),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(FrostedSpacing.s24),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          textAlign: TextAlign.center,
          style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
        ),
      ),
      itemBuilder: (context, command, states) {
        final shortcut = command.shortcut;
        return FrostedPanelRow(
          label: Text(command.label),
          states: {...states, if (!command.enabled) WidgetState.disabled},
          checkable: false,
          trailing: shortcut == null ? null : FrostedKeys(shortcut),
        );
      },
    );
  }

  /// Its style, over [FrostedComponentThemes.command], for its surface, its
  /// size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.command],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => FrostedPanel(
    width: width,
    padding: EdgeInsets.zero,
    inPlace: true,
    child: _palette(
      context,
      commands: commands,
      onSelected: onSelected,
      hint: hintText,
      maxHeight: maxHeight,
      label: labelText,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<RawCommand>('commands', commands))
      ..add(
        ObjectFlagProperty<ValueChanged<RawCommand>>.has(
          'onSelected',
          onSelected,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 520))
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: 360))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}
