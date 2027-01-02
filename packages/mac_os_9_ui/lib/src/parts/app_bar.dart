import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'title_layout.dart';

/// The title bar of a page that fills the screen, on a phone: the title between
/// the lines of a window's bar, with a back button and actions.
///
/// A window on a desktop has its own title bar: see [MacOs9Window].
///
/// ```dart
/// MacOs9AppBar(
///   title: const Text('Today'),
///   actions: [
///     MacOs9IconButton(
///       icon: const MacOs9Icon(MacOs9Icons.add),
///       semanticLabel: 'New task',
///       onPressed: add,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class MacOs9AppBar extends StatelessWidget {
  /// A bar with [title].
  const MacOs9AppBar({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.style,
  });

  /// The title of the page.
  final Widget title;

  /// A picture before the title, 16 pixels large.
  final Widget? icon;

  /// Something before the title, instead of the back button.
  final Widget? leading;

  /// Buttons at the end, usually [MacOs9IconButton]s.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// Its style, over [MacOs9ThemeData.appBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.appBarStyle], const {});
    final words = look.text(theme.textTheme.heading);
    // Room for the title, and for a [MacOs9IconButton] with its edge.
    final icons = 16 * macOs9TimesOf(context, theme.textTheme.body);
    final height = math.max(
      macOs9LineOf(context, words) + 8,
      icons + (MacOs9Theme.isTouched(context) ? 24 : 12),
    );
    // Behind a dialog or a sheet it looks as the title of a window at the back.
    final isActive = ModalRoute.isCurrentOf(context) ?? true;
    Widget buttons(Widget child) =>
        Opacity(opacity: isActive ? 1 : 0, child: child);
    final picture = icon == null ? 0 : 16 * macOs9TimesOf(context, words);
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? MacOs9IconButton(
                icon: const MacOs9Icon(MacOs9Icons.back),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    return MacOs9Paint(
      painter: (canvas) {
        final s = c.shades;
        final w = canvas.width, h = canvas.height;
        // The bar, below the status bar of the phone.
        final top = h - height - 1;
        canvas.rect(0, 0, w, h, look.backgroundColor ?? c.frame);
        if (top > 2) {
          canvas
            ..rect(0, 0, w, top, c.face)
            ..rect(0, top - 2, w, 1, s[9])
            ..rect(0, top - 1, w, 1, s[0]);
        }
        canvas
          ..rect(0, top, w, 1, s[15])
          ..rect(0, h - 2, w, 1, s[9])
          ..rect(0, h - 1, w, 1, s[0]);
      },
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: grid.size(height + 1),
          child: macOs9Padding(
            context,
            CustomMultiChildLayout(
              delegate: MacOs9TitleLayout(
                grid: grid,
                textDirection: Directionality.of(context),
                start: back == null ? 10 : 5,
                end: actions.isEmpty ? 10 : 5,
                gap: (10, 10),
                icon: picture,
              ),
              children: [
                if (back != null)
                  LayoutId(id: MacOs9TitleSlot.leading, child: buttons(back)),
                for (final side in const [
                  MacOs9TitleSlot.start,
                  MacOs9TitleSlot.end,
                ])
                  LayoutId(
                    id: side,
                    child: MacOs9Paint(
                      painter: (canvas) {
                        if (!isActive) return;
                        macOs9Stripes(
                          canvas,
                          height,
                          light: c.shades[15],
                          dark: c.shades[7],
                        );
                      },
                    ),
                  ),
                if (icon case final icon?)
                  LayoutId(
                    id: MacOs9TitleSlot.icon,
                    child: ExcludeSemantics(
                      child: macOs9Icon(context, icon, times: picture ~/ 16),
                    ),
                  ),
                LayoutId(
                  id: MacOs9TitleSlot.title,
                  child: Semantics(
                    container: true,
                    header: true,
                    child: macOs9Label(
                      title,
                      style: words,
                      color:
                          look.foregroundColor ??
                          (isActive ? c.text : c.disabledText),
                    ),
                  ),
                ),
                if (actions.isNotEmpty)
                  LayoutId(
                    id: MacOs9TitleSlot.trailing,
                    child: buttons(
                      MacOs9Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions,
                      ),
                    ),
                  ),
              ],
            ),
            bottom: 1,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifFalse: 'no back button',
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
