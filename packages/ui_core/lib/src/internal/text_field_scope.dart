import 'package:flutter/widgets.dart';

/// Marks what a RawTextField's builder lays out: a tap anywhere in it reaches
/// the field's own gestures. A RawInputDecorator inside it leaves its label's
/// tap to the field, which places the caret as a tap on the text does (as a tap
/// on a TextField's decoration does), rather than only asking for focus.
class TextFieldDecorationScope extends InheritedWidget {
  /// Marks [child] as a text field's decoration.
  const TextFieldDecorationScope({super.key, required super.child});

  /// Whether [context] is inside a text field's decoration.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TextFieldDecorationScope>() != null;

  @override
  bool updateShouldNotify(TextFieldDecorationScope oldWidget) => false;
}
