import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'return_presses.dart';
import 'sizes.dart';

/// Leaves a field the keyboard at a click beside it where it has a Mac's sizes, as AppKit's: measured, a click on an empty place takes neither
/// the keyboard nor the ring from it. With a phone's and an iPad's sizes a tap beside it does what it does to Flutter's fields.
///
/// An app's own action for [EditableTextTapOutsideIntent] above it goes first.
class FieldKeys extends StatelessWidget {
  /// Round the field in [child].
  const FieldKeys({super.key, this.beside, required this.child});

  /// What such a click does there besides, such as closing the field's list.
  final VoidCallback? beside;

  /// The field.
  final Widget child;

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      if (GlassSizes.isDesktopOf(context))
        EditableTextTapOutsideIntent:
            Action<EditableTextTapOutsideIntent>.overridable(
              context: context,
              defaultAction: CallbackAction(
                onInvoke: (_) {
                  beside?.call();
                  return null;
                },
              ),
            ),
    },
    child: child,
  );

  /// What Return does in a field of [words], for its `onEditingComplete` and its `onSubmitted`: with a Mac's sizes the field keeps the keyboard
  /// and all its words are chosen, as AppKit's, once the app has had its say.
  ///
  /// The app's [submitted] isn't the field's own there. After that one Flutter opens the field's connection anew, and in a browser the
  /// keyboard is gone.
  static ({VoidCallback? complete, ValueChanged<String>? submitted}) onReturn(
    BuildContext context,
    TextEditingController words, {
    required TextInputAction? action,
    required VoidCallback? complete,
    required ValueChanged<String>? submitted,
  }) {
    // A browser tells the field of a Return too that has pressed the answer of an alert, and with it has told the app.
    bool told() => context.mounted && ReturnPresses.answers(context);
    if (complete case final does?) complete = () => told() ? null : does();
    if (submitted case final does?) {
      submitted = (words) => told() ? null : does(words);
    }
    if (!GlassSizes.isDesktopOf(context) ||
        // An app that asks for these has Return go on to another field.
        action == TextInputAction.next ||
        action == TextInputAction.previous) {
      return (complete: complete, submitted: submitted);
    }
    return (
      complete: () {
        complete == null ? words.clearComposing() : complete();
        submitted?.call(words.text);
        words.selection = TextSelection(
          baseOffset: 0,
          extentOffset: words.text.length,
        );
      },
      submitted: null,
    );
  }
}
