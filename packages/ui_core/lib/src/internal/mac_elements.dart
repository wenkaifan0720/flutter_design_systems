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
  /// True where the system can't say: a password is better silent than heard.
  bool get hasVoiceOver;

  /// The first element of each of Flutter's views, in every window of the app.
  List<Object> get pages;

  /// Those of them in the window that has the keyboard.
  List<Object> get frontPages;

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

  /// Tells VoiceOver that the keyboard has come to [element]. Whoever asks the app
  /// is told so too, until [leave].
  void goTo(Object element);

  /// Lets the system answer again for where the keyboard is.
  void leave();

  /// The window that has the keyboard, of any kind, or null.
  Object? get window;

  /// The element of the text field that the view for what is being typed belongs
  /// to, or null: as long as nothing is typed in the next field, that is the last
  /// one.
  Object? get typedIn;

  /// Gives the keyboard back to the app, where a text field of the system's has
  /// it. True if one had.
  bool takeKeyboard();

  /// Keeps the view that holds what is being typed from VoiceOver, for as long
  /// as the app runs. A text field is read by its own element all the same.
  ///
  /// False while there is no text field on the screen yet: it is reached by one.
  bool hideEditor();

  /// What the system calls a field for a password, in the user's language. It is
  /// asked as the app runs: none of its words are in this package.
  String get secureField;
}
