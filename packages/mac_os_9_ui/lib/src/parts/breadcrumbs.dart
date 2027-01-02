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
import 'link.dart';
import 'menu.dart';

/// One step of [MacOs9Breadcrumbs].
///
/// {@category Navigation}
@immutable
class MacOs9Crumb {
  /// Names a page on the way.
  const MacOs9Crumb({required this.label, this.onPressed});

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
/// MacOs9Breadcrumbs(
///   crumbs: [
///     MacOs9Crumb(label: 'Files', onPressed: openFiles),
///     const MacOs9Crumb(label: 'Drafts'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class MacOs9Breadcrumbs extends StatelessWidget {
  /// Draws the way to a page.
  const MacOs9Breadcrumbs({
    super.key,
    required this.crumbs,
    this.semanticLabel,
    this.style,
  });

  /// The pages, the outermost first.
  final List<MacOs9Crumb> crumbs;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// The style of the labels where it differs from [MacOs9ThemeData.linkStyle].
  final MacOs9Style? style;

  static final MacOs9Picture _beside = MacOs9Picture(const [
    'I...',
    'II..',
    'III.',
    'IIII',
    'III.',
    'II..',
    'I...',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.linkStyle], const {});
    final text = look.text(theme.textTheme.body);
    final times = macOs9TimesOf(context, text);
    final apart = 16 * times;
    final menu = math.max(
      23 * times,
      grid.ceil(RawTapTargets.of(context).sizeOn().width),
    );

    Widget between() => MacOs9Paint(
      size: (apart, 7 * times),
      painter: (canvas) => canvas.picture(
        _beside,
        6 * times,
        0,
        c,
        color: c.secondaryText,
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
              macOs9WidthOf(context, crumb.label, text),
          ];
          var from = 0;
          int all() =>
              (from > 0 ? menu + apart : 0) +
              wide.skip(from).fold<int>(0, (sum, one) => sum + one) +
              (crumbs.length - from - 1) * apart;
          while (from < crumbs.length - 1 && grid.size(all()) > box.maxWidth) {
            from++;
          }
          return MacOs9Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (from > 0) ...[
                MacOs9Menu(
                  entries: [
                    for (final crumb in crumbs.take(from))
                      MacOs9MenuEntry(
                        label: crumb.label,
                        onPressed: crumb.onPressed,
                      ),
                  ],
                  builder: (context, anchor) => MacOs9IconButton(
                    onPressed: anchor.toggle,
                    icon: const MacOs9Icon(MacOs9Icons.more),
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

  Widget _crumb(
    BuildContext context,
    MacOs9Crumb crumb,
    TextStyle text,
    Color ink,
    bool isHere,
  ) => crumb.onPressed == null
      ? Semantics(
          selected: isHere,
          child: macOs9Label(Text(crumb.label), style: text, color: ink),
        )
      : RawTapTargetScope(
          targets: RawTapTargets.of(context).inLine,
          child: MacOs9Link(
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
