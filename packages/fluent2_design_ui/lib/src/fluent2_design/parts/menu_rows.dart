import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/menu/menu.dart' show Fluent2MenuRowSurface;
import '../styled.dart';
import '../theme.dart';
import 'key_tip.dart';
import 'menu_surface.dart';
import 'windows.dart';

/// Draws menus of [RawMenuEntry]s and their submenus: the rows, the lines
/// between them and the panel round them.
class Fluent2MenuRows {
  /// Draws the menu [entries]. Without [keepsIconRoom] a row without an icon
  /// starts with its label beside rows that have one.
  Fluent2MenuRows(
    List<RawMenuEntry> entries, {
    this.keepsIconRoom = true,
    this.style,
  }) {
    _look(entries);
  }

  /// The style of the menus, over [Fluent2ThemeData.menuTheme].
  final Fluent2Style? style;

  /// Whether all rows of a menu leave room for an icon when one of them has an
  /// icon.
  final bool keepsIconRoom;

  // Which columns the menu of each entry has.
  final Map<RawMenuEntry, ({bool checks, bool icons})> _columns = {};

  void _look(List<RawMenuEntry> menu) {
    final columns = (
      checks: menu.any((entry) => entry.checked != null),
      icons: keepsIconRoom && menu.any((entry) => entry.leading != null),
    );
    for (final entry in menu) {
      _columns.putIfAbsent(entry, () => columns);
      _look(entry.children ?? const []);
    }
  }

  /// How long the pointer rests on an entry before its submenu opens.
  Duration? submenuDelay(BuildContext context) =>
      fluent2OnWindows(context.fluent2Theme)
      ? Fluent2WinMetrics.submenuDelay
      : null;

  /// The row of [entry], with its [RawMenuEntry.data] as its key.
  Widget row(
    BuildContext context,
    RawMenuEntry entry,
    RawMenuLevel level,
    Set<WidgetState> states,
  ) => Fluent2MenuRowSurface(
    key: switch (entry.data) {
      final Key key => key,
      _ => null,
    },
    content: entry.labelWidget,
    label: entry.label,
    icon: entry.leading,
    icons: _columns[entry]?.icons ?? false,
    secondary: entry.shortcut,
    submenu: entry.isSubmenu,
    checks: _columns[entry]?.checks ?? false,
    checked: entry.checked ?? false,
    radio: entry.isRadio,
    danger: entry.isDestructiveAction,
    states: {...states, if (!entry.enabled) WidgetState.disabled},
    ring: true,
    textStyle: Fluent2StyleOf([
      style,
      context.fluent2Theme.menuTheme,
    ], const {}).textStyle,
  );

  /// The line between two entries.
  Widget line(BuildContext context) => const Fluent2MenuLine();

  /// The panel round [rows].
  Widget panel(BuildContext context, RawPopoverInfo info, List<Widget> rows) {
    final panel = Fluent2KeyTipLevel(
      child: Fluent2MenuSurface(info: info, items: rows, style: style),
    );
    final over = switch (info.side) {
      RawPopoverSide.end => -Fluent2WinMetrics.submenuShift,
      RawPopoverSide.start => Fluent2WinMetrics.submenuShift,
      RawPopoverSide.above || RawPopoverSide.below => 0.0,
    };
    if (over == 0 || !fluent2OnWindows(context.fluent2Theme)) return panel;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.translate(
      offset: Offset(rtl ? -over : over, 0),
      child: panel,
    );
  }
}

/// The line between two entries of a menu.
class Fluent2MenuLine extends StatelessWidget {
  /// A line across the menu.
  const Fluent2MenuLine({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final windows = fluent2OnWindows(t);
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: windows ? Fluent2WinMetrics.menuLineMargin : t.spacing.xxs,
      ),
      child: SizedBox(
        height: 1,
        child: ColoredBox(
          color: windows
              ? Fluent2WinColors.of(t).dividerStrokeColorDefault
              : t.colors.neutralStroke2,
        ),
      ),
    );
  }
}
