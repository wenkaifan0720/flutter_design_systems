import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list_tile.dart';

/// A part of a page that belongs together, under a head such as a list has.
///
/// The one that matters most can be [isMain]: its head is blue. Leave 16 pixels
/// between two cards.
///
/// ```dart
/// MacOsXCard(
///   title: const Text('Needs You'),
///   trailing: const Text('1 question'),
///   child: MacOsXButton(onPressed: send, child: const Text('Send Now')),
/// )
/// ```
///
/// {@category Containers}
class MacOsXCard extends StatelessWidget {
  /// A card with [title] over [child].
  const MacOsXCard({
    super.key,
    required this.title,
    this.trailing,
    this.isMain = false,
    this.style,
    required Widget this.child,
  }) : children = const [];

  /// A card with rows, usually [MacOsXListTile]s, and a line between them.
  const MacOsXCard.rows({
    super.key,
    required this.title,
    this.trailing,
    this.isMain = false,
    this.style,
    required this.children,
  }) : child = null;

  /// The title, usually a [Text].
  final Widget title;

  /// A short text at the end of the head, such as a time.
  final Widget? trailing;

  /// Whether its head is blue.
  final bool isMain;

  /// Its style, over [MacOsXThemeData.cardStyle].
  ///
  /// Uses only `backgroundColor`, `padding` round a [child], and
  /// `foregroundColor` and `textStyle` for the title.
  final MacOsXStyle? style;

  /// The content; null for a card with rows.
  final Widget? child;

  /// The rows.
  final List<Widget> children;

  static const MacOsXShadow _shadow = MacOsXShadow([
    (alpha: .28, down: 2, soft: 4, radius: 0),
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final look = RawStyleOf([style, theme.cardStyle], const {});
    final heading = theme.textTheme.heading;
    final words = heading
        .copyWith(
          fontSize: heading.fontSize! * (touched ? 14 / 15 : 1),
          shadows: macOsXCut(c),
        )
        .merge(look.textStyle);
    final head = math.max(
      touched ? 27.0 : 21.0,
      macOsXLineOf(context, words) + 5,
    );
    final side = touched ? 11.0 : 8.0;
    final ink = look.foregroundColor ?? c.text;
    final end = trailing;
    final content = child;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: MacOsXPaint(
        painter: (canvas) {
          final Size(:width, :height) = canvas.size;
          final line = canvas.either(
            const Color(0xFF9A9A9A),
            const Color(0xFF0B0C0E),
          );
          canvas
            ..shadow(0, 0, width, height, _shadow)
            ..rect(0, 0, width, height, line)
            ..rect(1, 1, width - 2, height - 2, look.backgroundColor ?? c.field)
            ..shade(
              1,
              1,
              width - 2,
              head - 1,
              isMain ? MacOsXGels.headSorted : MacOsXGels.head,
            )
            ..rect(
              1,
              head,
              width - 2,
              1,
              isMain
                  ? canvas.either(const Color(0xFF5F83B5), line)
                  : canvas.either(const Color(0xFF9B9B9B), line),
            );
        },
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: head,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Semantics(
                          container: true,
                          header: true,
                          child: macOsXLabel(title, style: words, color: ink),
                        ),
                      ),
                      if (end != null)
                        macOsXLabel(
                          end,
                          style: theme.textTheme.caption,
                          color: ink,
                        ),
                    ],
                  ),
                ),
              ),
              if (content != null)
                Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      EdgeInsets.all(side),
                  child: content,
                )
              else
                MacOsXRowLines(children: children),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isMain', value: isMain, ifTrue: 'main'))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

/// Rows with a line between each and the next.
class MacOsXRowLines extends StatelessWidget {
  /// Shows [children] below each other.
  const MacOsXRowLines({super.key, required this.children});

  /// The rows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = MacOsXTheme.of(context).colors.rowLine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, row) in children.indexed) ...[
          if (i > 0)
            MacOsXPaint(
              minSize: const Size(0, 1),
              painter: (canvas) =>
                  canvas.rect(0, 0, canvas.size.width, 1, line),
            ),
          row,
        ],
      ],
    );
  }
}
