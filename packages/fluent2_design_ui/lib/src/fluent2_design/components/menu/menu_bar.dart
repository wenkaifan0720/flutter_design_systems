/// The menus of an app in a row: [Fluent2MenuBar].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/cap_label.dart';
import '../../parts/key_tip.dart';
import '../../parts/menu_rows.dart';
import '../../parts/mobile.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../pressable/cursor.dart';
import '../pressable/pressable.dart';
import 'menu.dart';

/// The menus of an app in a row, such as File, Edit and View.
///
/// A press of the mouse opens a menu, and with one open the pointer and the arrow keys go on to the one beside it. Give
/// each menu and each entry a [RawMenuEntry.accessKey], and on Windows Alt with that letter opens it; the letters are
/// shown while Alt is held. The [RawMenuEntry.shortcut] is only shown; set it up with [Shortcuts] or [CallbackShortcuts]. For the menu of one button use
/// [Fluent2Menu.show].
///
/// ```dart
/// Fluent2MenuBar(menus: [RawMenuEntry(label: 'File', accessKey: 'F', children: [RawMenuEntry(label: 'New', shortcut: 'Ctrl+N', onPressed: create), const RawMenuEntry.divider(), RawMenuEntry(label: 'Exit', onPressed: close)])])
/// ```
class Fluent2MenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const Fluent2MenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each with its entries as [RawMenuEntry.children]; [RawMenuEntry.divider] is a line between them.
  final List<RawMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.menuBar], around the whole component; see [Fluent2Styled]. The menus have
  /// that of [Fluent2ThemeData.menuTheme].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.menuBar],
    child: Builder(builder: _buildPart),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final rows = Fluent2MenuRows(menus);
    return RawMenuBar(
      menus: menus,
      semanticLabel: semanticLabel,
      openOnPress: true,
      submenuDelay: rows.submenuDelay(context),
      mouseCursor: fluent2PressCursor,
      placement: RawPopoverPlacement(
        gap: fluent2OnWindows(t) ? 0 : t.spacing.xs,
        // The menu of the first name lines up with it at the window's edge.
        margin: Fluent2WinMetrics.menuBarItemMargin,
        matchAnchorWidth: false,
      ),
      // In a narrow window the names go on in a second line.
      barBuilder: (context, names) => Fluent2KeyTipLevel(
        child: Wrap(
          children: [
            for (final name in names)
              Padding(
                padding: const EdgeInsets.all(
                  Fluent2WinMetrics.menuBarItemMargin,
                ),
                child: name,
              ),
          ],
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        return Fluent2KeyTip(
          entry.enabled ? entry.accessKey : null,
          child: level == RawMenuLevel.bar
              ? _name(context, entry, states)
              : rows.row(context, entry, level, states),
        );
      },
      dividerBuilder: rows.line,
      surfaceBuilder: rows.panel,
    );
  }

  // WinUI's MenuBarItem; elsewhere Fluent's button without a background.
  Widget _name(
    BuildContext context,
    RawMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final t = context.fluent2Theme;
    final open = states.selected;
    final press = open && states.press != Fluent2Press.disabled
        ? Fluent2Press.pressed
        : states.press;
    final windows = fluent2OnWindows(t);
    final look = Fluent2ButtonColors.of(
      t,
      Fluent2ButtonAppearance.subtle,
      press,
    );
    final face = Container(
      constraints: BoxConstraints(
        minHeight: Fluent2Layout.controlExtent(
          context,
          fluent2OnMobile(t)
              ? Fluent2Mobile.pick(t, 40, 36)
              : Fluent2WinMetrics.controlHeight,
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: windows
            ? Fluent2WinMetrics.menuBarItemPadding
            : t.spacing.m,
      ),
      decoration: BoxDecoration(
        color: look.fill,
        borderRadius: BorderRadius.circular(t.radiusMedium),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: fluent2CapCentred(
          DefaultTextStyle.merge(
            style: t.body1.c(
              press == Fluent2Press.disabled
                  ? look.foreground
                  : windows
                  ? Fluent2WinColors.of(t).textFillColorPrimary
                  // A button without a background is blue on a phone.
                  : press.pick(
                      t.colors.neutralForeground2,
                      t.colors.neutralForeground2Hover,
                      t.colors.neutralForeground2Pressed,
                    ),
            ),
            maxLines: 1,
            child: entry.labelWidget ?? Text(entry.label),
          ),
        ),
      ),
    );
    if (!states.focused) return face;
    return Stack(
      children: [
        face,
        const Positioned.fill(child: IgnorePointer(child: Fluent2FocusRing())),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMenuEntry>('menus', menus))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
