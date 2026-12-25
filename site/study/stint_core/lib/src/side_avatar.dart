import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

/// An account's avatar in a sidebar list tile's leading slot, set on the
/// places' two edges: the avatar starts where their glyphs do, [start] in
/// from where the tile sets its leading, and the tile's words start where
/// theirs do, as the slot is [start] and [width] wide. An avatar wider than
/// [width] runs on into the gap the tile keeps before its words.
class StintSideAvatar extends StatelessWidget {
  /// Creates a [StintSideAvatar].
  const StintSideAvatar({
    super.key,
    this.start = 0,
    required this.width,
    required this.child,
  });

  /// How far the places' glyphs start past where the tile sets its leading.
  final double start;

  /// The places' words' edge less their glyphs' edge and the tile's gap.
  final double width;

  /// The avatar.
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: start),
    child: SizedBox(
      width: width,
      child: OverflowBox(
        alignment: AlignmentDirectional.centerStart,
        maxWidth: double.infinity,
        fit: OverflowBoxFit.deferToChild,
        // At its own size in larger text too: grown with the words it would
        // stand under them.
        child: MediaQuery.withNoTextScaling(child: child),
      ),
    ),
  );
}
