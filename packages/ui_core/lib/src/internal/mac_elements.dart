/// The elements a Mac has for Flutter's semantics. Not exported.
library;

/// A Mac's elements for the semantics on the screen: each has the children its
/// node has, in the order in which they are read.
///
/// An element is only good until the next turn of the event loop: the system
/// frees it as its node goes.
abstract interface class MacElements {
  /// The first element of each of Flutter's views, in every window of the app.
  List<Object> get pages;

  /// What is in [element].
  List<Object> childrenOf(Object element);

  /// What [element] is called, or an empty text.
  String nameOf(Object element);

  /// Says of a text field that its text [isSecret], or no longer is.
  void keepSecret(Object element, {required bool isSecret});
}
