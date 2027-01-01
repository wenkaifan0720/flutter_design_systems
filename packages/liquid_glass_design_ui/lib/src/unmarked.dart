import 'package:flutter/widgets.dart';

// Out of a GlassSelectionArea's words, as a button's are on Apple's pages.
/// The words of a control, [child]: where the page's words can be marked they stay out of it. Not exported.
Widget unmarked(BuildContext context, Widget child) =>
    SelectionContainer.maybeOf(context) == null
    ? child
    : SelectionContainer.disabled(child: child);
