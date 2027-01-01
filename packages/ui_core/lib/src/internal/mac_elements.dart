/// The elements a Mac has for Flutter's semantics. Not exported.
library;

/// A Mac's elements for the semantics on the screen: each has the children its
/// node has, in the order in which they are read.
///
/// An element is only good until the next turn of the event loop: the system
/// frees it as its node goes.
abstract interface class MacElements {
  /// Whether VoiceOver runs. The semantics alone don't say so: window managers
  /// and password managers ask for them too.
  ///
  /// True where the system can't say.
  bool get hasVoiceOver;

  /// The first element of each of Flutter's views, in every window of the app.
  List<Object> get pages;

  /// What is in [element].
  List<Object> childrenOf(Object element);

  /// What [element] is called, or an empty text.
  String nameOf(Object element);

  /// Whether [element] is a text field.
  bool isField(Object element);

  /// Calls [element] so.
  void name(Object element, String name);

  /// Gives the text field [element] its text, if it has another one.
  void fill(Object element, String text);

  /// The element of the text field that the view for what is being typed belongs
  /// to, or null: as long as nothing is typed in the next field, that is the last
  /// one.
  Object? get typedIn;
}
