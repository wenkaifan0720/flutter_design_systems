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

  /// The first elements of the view with this [number].
  List<Object> pagesOf(int number);

  /// Flutter's view that has the keyboard. Null while something else has it: another
  /// window, a menu, or a part of the page that isn't Flutter's.
  ///
  /// It may be another engine's: an app's windows can have one each, and every
  /// one of them runs this.
  Object? get view;

  /// The number that [view] has in this engine, or null if it is another one's.
  int? numberOf(Object view);

  /// Whether a menu of the system's is open, or something else that takes every
  /// key and click until it ends.
  bool get isInMenu;

  /// The first elements in [view].
  List<Object> pagesIn(Object view);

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

  /// Tells VoiceOver that the keyboard has come to [element].
  void goTo(Object element);

  /// Has the app say that the keyboard is at [element], to whoever asks.
  ///
  /// Null is what the system would say by itself at this moment. Once an app was
  /// given an answer, the system has none of its own any more. What another
  /// engine says of its own view stays.
  void answer(Object? element);

  /// Whether the app was ever given one, also before a hot restart.
  bool get hasAnswered;

  /// The element of the text field that what is being typed belongs to, in the
  /// view with this [number], or null: as long as nothing is typed in the next
  /// field, that is the last one.
  Object? typedIn(int number);

  /// Gives the keyboard back to the view with this [number], where a text field
  /// of the system's has it. True if one had.
  bool takeKeyboard(int number);

  /// Keeps what holds the text that is being typed from VoiceOver, for as long
  /// as this engine runs. A text field is read by its own element all the same.
  ///
  /// False while there is no text field on the screen yet: it is reached by one.
  bool hideEditor();

  /// What the system calls a field for a password, in the user's language. It is
  /// asked as the app runs: none of its words are in this package.
  String get secureField;
}
