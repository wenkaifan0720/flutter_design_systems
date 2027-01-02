import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'link.dart';
import 'menu.dart';

/// One step of [Win95Breadcrumbs].
///
/// {@category Navigation}
@immutable
class Win95Crumb {
  /// Names a page on the way.
  const Win95Crumb({required this.label, this.onPressed});

  /// The page's name.
  final String label;

  /// Goes there. The last crumb, the page one is on, has none.
  final VoidCallback? onPressed;
}

/// The way to this page: the folders it lies in, from the outside in.
///
/// If there is no room for all, the first ones go into a menu.
///
/// ```dart
/// Win95Breadcrumbs(
///   crumbs: [
///     Win95Crumb(label: 'Files', onPressed: openFiles),
///     const Win95Crumb(label: 'Drafts'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class Win95Breadcrumbs extends StatelessWidget {
  /// Draws the way to a page.
  const Win95Breadcrumbs({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The pages, the outermost first.
  final List<Win95Crumb> crumbs;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// The style of the links, over [Win95ThemeData.linkStyle].
  final Win95Style? style;

  static final Win95Bitmap _beside = Win95Bitmap(const [
    '#...',
    '##..',
    '###.',
    '####',
    '###.',
    '##..',
    '#...',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.linkStyle], const {});
    final text = look.text(theme.textTheme.body);
    final times = win95TimesOf(context, text);
    final apart = 16 * times;
    final menu = math.max(
      23 * times,
      grid.ceil(RawTapTargets.of(context).sizeOn().width),
    );

    Widget between() => Win95Paint(
      size: (apart, 7 * times),
      painter: (canvas) => canvas.bitmap(
        _beside,
        6 * times,
        0,
        c.secondaryText,
        times: times,
        directional: true,
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = [
            for (final crumb in crumbs)
              win95WidthOf(context, crumb.label, text),
          ];
          var from = 0;
          int all() =>
              (from > 0 ? menu + apart : 0) +
              wide.skip(from).fold<int>(0, (sum, one) => sum + one) +
              (crumbs.length - from - 1) * apart;
          while (from < crumbs.length - 1 && grid.size(all()) > box.maxWidth) {
            from++;
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (from > 0) ...[
                Win95Menu(
                  entries: [
                    for (final crumb in crumbs.take(from))
                      Win95MenuEntry(
                        label: crumb.label,
                        onPressed: crumb.onPressed,
                      ),
                  ],
                  builder: (context, anchor) => Win95IconButton(
                    onPressed: anchor.toggle,
                    icon: const Win95Icon(Win95Icons.more),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .showMenuTooltip,
                  ),
                ),
                between(),
              ],
              for (var i = from; i < crumbs.length; i++) ...[
                if (i > from) between(),
                if (i == crumbs.length - 1)
                  Flexible(
                    child: _crumb(context, crumbs[i], text, c.text, true),
                  )
                else
                  _crumb(context, crumbs[i], text, c.text, false),
              ],
            ],
          );
        },
      ),
    );
  }

  // On the line of the links beside it.
  static Widget _still(
    BuildContext context,
    Widget label,
    TextStyle text,
    Color ink,
  ) {
    final (above, below) = win95RoomAbout(
      context,
      win95LineOf(context, text),
      0,
      0,
    );
    return win95Padding(
      context,
      win95Label(context, label, style: text, color: ink),
      start: 1,
      top: above,
      end: 1,
      bottom: below,
    );
  }

  Widget _crumb(
    BuildContext context,
    Win95Crumb crumb,
    TextStyle text,
    Color ink,
    bool isHere,
  ) => crumb.onPressed == null
      ? Semantics(
          selected: isHere,
          child: _still(context, Text(crumb.label), text, ink),
        )
      : RawTapTargetScope(
          targets: RawTapTargets.of(context).inLine,
          child: Win95Link(
            onPressed: crumb.onPressed,
            style: style,
            child: Text(crumb.label),
          ),
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('crumbs', crumbs.map((one) => one.label)))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
