import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text of an action that destroys something, the danger's glyph,
/// `✗`, a cell before them, in their text colour. In a palette of one text colour the
/// danger colour is the text colour, so the glyph is what tells `delete` from
/// `keep`; in the rest it says it again, as nothing is said by colour
/// alone. A screen reader hears the text alone. [marked] false: [child].
class TermDangerMarked extends StatelessWidget {
  /// [child], the text, marked when [marked].
  const TermDangerMarked({
    super.key,
    required this.marked,
    required this.style,
    required this.child,
  });

  /// Whether the action destroys something.
  final bool marked;

  /// The text's style, the glyph's too.
  final TextStyle style;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!marked) return child;
    return Row(
      mainAxisSize: MainAxisSize.min,
      // On the words' first line, when they wrap.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            context.termGlyphs.cross,
            maxLines: 1,
            softWrap: false,
            style: style,
          ),
        ),
        SizedBox(width: context.termGrid.cellWidth),
        Flexible(child: child),
      ],
    );
  }
}
