/// Messages to the objects of Apple's systems, by Objective-C's public runtime.
/// Not exported.
///
/// An object that gets a message it doesn't know ends the app, and which one it
/// knows differs from one version of a system to the next. So nothing is sent but by [_tell],
/// which asks the object first: where it doesn't know the message, nothing
/// happens, and the answer is nothing.
library;

import 'dart:convert';
import 'dart:ffi';

import 'package:flutter/foundation.dart';

/// An object of the system's, or a class. It is null where there is none.
typedef AppleObject = Pointer<Void>;
typedef _Name = Pointer<Void>;
typedef _Text = Pointer<Uint8>;

final DynamicLibrary _app = DynamicLibrary.process();

/// The class called [name], or null.
AppleObject appleClass(String name) => withText(name, _getClass);

/// The object that the constant [name] holds, or null.
AppleObject appleConstant(String name) =>
    _app.providesSymbol(name) ? _app.lookup<AppleObject>(name).value : nullptr;

/// What [object] answers to [message].
AppleObject ask(AppleObject object, String message) =>
    _tell(object, message, nullptr, (name) => _send(object, name));

/// What [object] answers to [message] about [about].
AppleObject askOf(AppleObject object, String message, AppleObject about) =>
    _tell(object, message, nullptr, (name) => _sendOf(object, name, about));

/// Whether [object] says yes to [message], or [otherwise].
bool says(AppleObject object, String message, {bool otherwise = false}) =>
    _tell(object, message, otherwise, (name) => _isTrue(object, name));

/// Whether [object] says yes to [message] about [about].
bool saysOf(AppleObject object, String message, AppleObject about) =>
    _tell(object, message, false, (name) => _isTrueOf(object, name, about));

/// Whether [object] is a [type].
bool isKind(AppleObject object, AppleObject type) =>
    type != nullptr && saysOf(object, 'isKindOfClass:', type);

/// The number that [object] answers to [message], or null.
int? askNumber(AppleObject object, String message) =>
    _tell(object, message, null, (name) => _number(object, name));

/// Gives [object] the [value].
void give(AppleObject object, String message, AppleObject value) =>
    _tell(object, message, null, (name) => _give(object, name, value));

/// Gives [object] yes or no.
void giveBool(AppleObject object, String message, {required bool value}) =>
    _tell(object, message, null, (name) => _giveBool(object, name, value));

/// Puts [value] in the dictionary [object].
void put(AppleObject object, AppleObject key, AppleObject value) => _tell(
  object,
  'setObject:forKey:',
  null,
  (name) => _giveTo(object, name, value, key),
);

/// Has [centre] call [method] of [object] with each [notification].
void observe(
  AppleObject centre,
  AppleObject object,
  String method,
  String notification,
) {
  final name = appleConstant(notification);
  if (name == nullptr || object == nullptr) return;
  _tell(
    centre,
    'addObserver:selector:name:object:',
    null,
    (add) => _observe(centre, add, object, messageName(method), name, nullptr),
  );
}

/// What is in the list [object].
List<AppleObject> all(AppleObject object) {
  final count = _tell(object, 'count', 0, (name) => _count(object, name));
  return [
    for (var i = 0; i < count; i++)
      if (_tell(
            object,
            'objectAtIndex:',
            nullptr,
            (name) => _sendAt(object, name, i),
          )
          case final AppleObject one when one != nullptr)
        one,
  ];
}

/// [text] for the system. It lasts as long as this turn of the event loop.
AppleObject write(String text) => withText(
  text,
  (text) => _tell(
    _string,
    'stringWithUTF8String:',
    nullptr,
    (name) => _make(_string, name, text),
  ),
);

/// The text that [object] is, or an empty one.
String read(AppleObject object) {
  if (!isKind(object, _string)) return '';
  final bytes = ask(object, 'UTF8String').cast<Uint8>();
  if (bytes == nullptr) return '';
  var length = 0;
  while (bytes[length] != 0) {
    length++;
  }
  return utf8.decode(bytes.asTypedList(length), allowMalformed: true);
}

/// How the runtime knows [message].
Pointer<Void> messageName(String message) =>
    (_messages[message] ??= _Message(withText(message, _register))).name;

// The one way to an object. Everything above goes by it, and nothing else in
// ui_core sends a message.
T _tell<T>(
  AppleObject object,
  String message,
  T otherwise,
  T Function(_Name name) send,
) {
  if (object == nullptr) return otherwise;
  final known = _messages[message] ??= _Message(withText(message, _register));
  return known.isKnownTo(object) ? send(known.name) : otherwise;
}

/// The messages that an object was asked about, each by its name.
final Map<String, _Message> _messages = {};

class _Message {
  _Message(this.name);

  final _Name name;

  // A class knows a message for all its objects. What a proxy forwards depends
  // on the object it speaks for.
  final Set<int> _known = {};

  bool isKnownTo(AppleObject object) {
    final type = _typeOf(object);
    if (_known.contains(type.address)) return true;
    if (!_hasMethod(type, _responds.name) ||
        !_isTrueOf(object, _responds.name, name)) {
      return false;
    }
    if (_hasMethod(type, name)) _known.add(type.address);
    return true;
  }

  static final _responds = _Message(withText('respondsToSelector:', _register));
}

/// Forgets what was asked, so that a test can begin anew.
@visibleForTesting
void forgetAppleMessages() => _messages.clear();

/// Whether [object] says it knows [message].
@visibleForTesting
bool knowsAppleMessage(AppleObject object, String message) =>
    object != nullptr &&
    (_messages[message] ??= _Message(
      withText(message, _register),
    )).isKnownTo(object);

final AppleObject _string = appleClass('NSString');

final _typeOf = _app
    .lookupFunction<
      AppleObject Function(AppleObject),
      AppleObject Function(AppleObject)
    >('object_getClass');
final _hasMethod = _app
    .lookupFunction<
      Bool Function(AppleObject, _Name),
      bool Function(AppleObject, _Name)
    >('class_respondsToSelector');
final _getClass = _app
    .lookupFunction<AppleObject Function(_Text), AppleObject Function(_Text)>(
      'objc_getClass',
    );
final _register = _app
    .lookupFunction<_Name Function(_Text), _Name Function(_Text)>(
      'sel_registerName',
    );

// A message is a call by its own kind of function, so there is one for each.
final Pointer<NativeType> _message = _app.lookup('objc_msgSend');
final _send = _message
    .cast<NativeFunction<AppleObject Function(AppleObject, _Name)>>()
    .asFunction<AppleObject Function(AppleObject, _Name)>();
final _sendOf = _message
    .cast<
      NativeFunction<AppleObject Function(AppleObject, _Name, AppleObject)>
    >()
    .asFunction<AppleObject Function(AppleObject, _Name, AppleObject)>();
final _sendAt = _message
    .cast<NativeFunction<AppleObject Function(AppleObject, _Name, Size)>>()
    .asFunction<AppleObject Function(AppleObject, _Name, int)>();
final _count = _message
    .cast<NativeFunction<Size Function(AppleObject, _Name)>>()
    .asFunction<int Function(AppleObject, _Name)>();
final _number = _message
    .cast<NativeFunction<Int64 Function(AppleObject, _Name)>>()
    .asFunction<int Function(AppleObject, _Name)>();
final _isTrue = _message
    .cast<NativeFunction<Bool Function(AppleObject, _Name)>>()
    .asFunction<bool Function(AppleObject, _Name)>();
final _isTrueOf = _message
    .cast<NativeFunction<Bool Function(AppleObject, _Name, AppleObject)>>()
    .asFunction<bool Function(AppleObject, _Name, AppleObject)>();
final _give = _message
    .cast<NativeFunction<Void Function(AppleObject, _Name, AppleObject)>>()
    .asFunction<void Function(AppleObject, _Name, AppleObject)>();
final _giveBool = _message
    .cast<NativeFunction<Void Function(AppleObject, _Name, Bool)>>()
    .asFunction<void Function(AppleObject, _Name, bool)>();
final _giveTo = _message
    .cast<
      NativeFunction<
        Void Function(AppleObject, _Name, AppleObject, AppleObject)
      >
    >()
    .asFunction<void Function(AppleObject, _Name, AppleObject, AppleObject)>();
final _observe = _message
    .cast<
      NativeFunction<
        Void Function(
          AppleObject,
          _Name,
          AppleObject,
          _Name,
          AppleObject,
          AppleObject,
        )
      >
    >()
    .asFunction<
      void Function(
        AppleObject,
        _Name,
        AppleObject,
        _Name,
        AppleObject,
        AppleObject,
      )
    >();
final _make = _message
    .cast<NativeFunction<AppleObject Function(AppleObject, _Name, _Text)>>()
    .asFunction<AppleObject Function(AppleObject, _Name, _Text)>();

final _malloc = _app.lookupFunction<_Text Function(Size), _Text Function(int)>(
  'malloc',
);
final _free = _app.lookupFunction<Void Function(_Text), void Function(_Text)>(
  'free',
);

/// Calls [use] with [words] as the system writes them.
T withText<T>(String words, T Function(Pointer<Uint8> text) use) {
  final bytes = utf8.encode(words);
  final text = _malloc(bytes.length + 1);
  text.asTypedList(bytes.length + 1)
    ..setAll(0, bytes)
    ..[bytes.length] = 0;
  try {
    return use(text);
  } finally {
    _free(text);
  }
}
