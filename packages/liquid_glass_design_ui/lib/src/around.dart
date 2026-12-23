import 'dart:ui';

/// The page that an app shows in where that isn't its own, such as an article with examples.
abstract interface class Around {
  /// Whether the app is what people come to that page for, as [isMain] tells. That is settled as the app starts.
  bool get main;

  /// Calls [stirred] whenever somebody scrolls, touches or types there, also in another app of ours on that page, until [leave].
  void listen(void Function() stirred);

  /// Takes the turn: of our apps on that page one at a time works ahead. False while another has it, and while nothing of this one is in view,
  /// which gives it back.
  bool turn();

  /// Gives the turn back.
  void rest();

  /// Hears nothing more, and gives the turn back.
  void leave();
}

/// Whether an app that shows in [frame] is the main thing in a [window], and no example in an article: it covers half of it or more.
bool isMain(Rect frame, Size window) {
  final seen = frame.intersect(Offset.zero & window);
  return !seen.isEmpty &&
      seen.width * seen.height >= window.width * window.height / 2;
}
