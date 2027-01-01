import 'package:flutter/widgets.dart';

/// The words of a control, [child]: where the page's words can be marked ([GlassSelectionArea]) they stay out of it, as a button's do. Not exported.
///
/// [GlassSelectionArea]: selection_area.dart
Widget unmarked(BuildContext context, Widget child) =>
    SelectionContainer.maybeOf(context) == null
    ? child
    : SelectionContainer.disabled(child: child);
