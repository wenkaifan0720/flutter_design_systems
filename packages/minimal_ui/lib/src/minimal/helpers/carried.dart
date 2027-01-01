/// What goes along with the pointer as something is dragged.
library;

import 'package:flutter/widgets.dart';

import '../components/badge.dart';
import '../components/tag.dart';
import '../theme.dart';
import 'slots.dart';
import 'styled.dart';

/// What goes along as something is dragged: a small card with the name of what was
/// taken, and how many go along.
class MinimalCarried extends StatelessWidget {
  /// A card for [count] things, one of them called [label].
  const MinimalCarried({
    super.key,
    required this.label,
    this.icon,
    required this.count,
  });

  /// The name of what was taken.
  final String label;

  /// Its icon; null for none.
  final Widget? icon;

  /// How many go along, which shows from two on.
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    Widget paper({Widget? child}) => DecoratedBox(
      decoration: minimalFrame(
        t.shapes.small,
        fill: t.card,
        side: minimalLineSide(t.borderStrong, t.borderWidth),
        shadows: t.shadowMd,
      ),
      child: child,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The others lie under it.
          if (count > 1)
            PositionedDirectional(
              start: MinimalSpacing.s4,
              end: -MinimalSpacing.s4,
              top: MinimalSpacing.s4,
              bottom: -MinimalSpacing.s4,
              child: paper(),
            ),
          paper(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MinimalSpacing.s12,
                vertical: MinimalSpacing.s8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: MinimalSpacing.s8,
                children: [
                  if (icon case final icon?)
                    minimalGlyph(
                      icon,
                      size: MinimalIconSize.i16,
                      color: t.foreground,
                    ),
                  Flexible(
                    child: Text(
                      label,
                      style: t.bodySmall.medium.c(t.foreground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (count > 1)
                    MinimalBadge(count: count, tone: MinimalTone.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
