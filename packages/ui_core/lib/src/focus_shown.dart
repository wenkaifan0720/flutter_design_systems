/// Whether a design system's own part shows its focus, as ui_core's parts
/// decide it: [RawFocusShown].
library;

import 'package:flutter/widgets.dart';

import 'internal/focus_visible.dart';

/// Whether a part shows its focus, as ui_core's own parts decide it and a
/// browser's `:focus-visible` does: shown after a key, hidden after a
/// pointer's press (a mouse, a finger, a pen) and after a click that reaches
/// the app as a semantics action (on the web with semantics on), until the
/// next key.
///
/// `RawButton` and the other ui_core parts show their focus by it, and a
/// design system's own pressable on a [FocusableActionDetector] takes it
/// too. The detector's [FocusableActionDetector.onShowFocusHighlight]
/// follows Flutter's focus highlight mode, which a mouse leaves traditional,
/// so a row a click focused, or one a click-opened menu gives the focus back
/// to, keeps its ring after use. And the detector reads that mode as it is
/// built: a mouse that connects before any input (a trackpad on an iPad, a
/// mouse on Android) turns it traditional without telling the detector, so
/// its highlight never comes, even for a Tab. Give the detector's
/// [FocusableActionDetector.onFocusChange] to [onFocusChange], paint the
/// focus by what [onChanged] hears, and [dispose] it with the part's state.
///
/// Make it as the part's state is made, in `initState`: it hears which input
/// came last from then on. Made at the part's first focus (a `late final`
/// field with an initializer, first read in a focus callback), it misses
/// the key that brought that focus, or the press that did: on a page where
/// nothing else hears the input, the first Tab onto the part shows nothing
/// and a click's focus can show.
///
/// ```dart
/// class LookPressable extends StatefulWidget {
///   const LookPressable({super.key, required this.child});
///
///   final Widget child;
///
///   @override
///   State<LookPressable> createState() => _LookPressableState();
/// }
///
/// class _LookPressableState extends State<LookPressable> {
///   bool _ring = false;
///
///   late final RawFocusShown _focus;
///
///   @override
///   void initState() {
///     super.initState();
///     _focus = RawFocusShown((shown) => setState(() => _ring = shown));
///   }
///
///   @override
///   void dispose() {
///     _focus.dispose();
///     super.dispose();
///   }
///
///   @override
///   Widget build(BuildContext context) => FocusableActionDetector(
///     onFocusChange: _focus.onFocusChange,
///     child: DecoratedBox(
///       decoration: BoxDecoration(
///         border: _ring ? Border.all(width: 2) : null,
///       ),
///       child: widget.child,
///     ),
///   );
/// }
/// ```
///
/// {@category Accessibility}
class RawFocusShown {
  /// Tells [onChanged] whether the part shows its focus, hearing the input
  /// until [dispose].
  RawFocusShown(this.onChanged) : _hearing = RawFocusVisible.hold();

  /// Hears whether the part shows its focus, as it changes.
  final ValueChanged<bool> onChanged;

  RawFocusHearing? _hearing;

  bool _focused = false;
  bool _value = false;

  /// Whether the part shows its focus.
  bool get value => _value;

  /// Whether the part has the focus: what a
  /// [FocusableActionDetector.onFocusChange] or a [Focus.onFocusChange]
  /// says. [onChanged] hears whether it shows, as the last input decides.
  void onFocusChange(bool on) {
    if (on != _focused) {
      _focused = on;
      on
          ? RawFocusVisible.addListener(_update)
          : RawFocusVisible.removeListener(_update);
    }
    _value = on && RawFocusVisible.shown;
    onChanged(_value);
  }

  void _update() {
    final value = _focused && RawFocusVisible.shown;
    if (value == _value) return;
    _value = value;
    onChanged(value);
  }

  /// Stops hearing the input.
  void dispose() {
    RawFocusVisible.removeListener(_update);
    _hearing?.release();
    _hearing = null;
  }
}
