// Which window of the app has the keyboard, by AppKit's own public calls.
import 'dart:convert';
import 'dart:ffi';

typedef _Id = Pointer<Void>;
typedef _Text = Pointer<Uint8>;

final _app = DynamicLibrary.process();
final _claim = _app.lookupFunction<_Text Function(Size), _Text Function(int)>(
  'malloc',
);
final _send = _app
    .lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
      'objc_msgSend',
    );
final _count = _app
    .lookupFunction<Long Function(_Id, _Id), int Function(_Id, _Id)>(
      'objc_msgSend',
    );
final _isTrue = _app
    .lookupFunction<Bool Function(_Id, _Id), bool Function(_Id, _Id)>(
      'objc_msgSend',
    );

final Map<String, _Id> _known = {};
_Id _selector(String name) => _known[name] ??= () {
  final units = utf8.encode(name), at = _claim(units.length + 1);
  at.asTypedList(units.length + 1)
    ..setAll(0, units)
    ..[units.length] = 0;
  return _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
    'sel_registerName',
  )(at);
}();

String _read(_Id text) {
  if (text == nullptr) return 'none';
  final units = _send(text, _selector('UTF8String')).cast<Uint8>();
  var length = 0;
  while (units[length] != 0) {
    length++;
  }
  return utf8.decode(units.asTypedList(length));
}

String _kind(_Id object) => _read(_send(object, _selector('className')));

// What an object of the system's says of itself.
String _told(_Id object) {
  if (object == nullptr) return 'none';
  final title = _selector('title');
  final knows = _app
      .lookupFunction<
        Bool Function(_Id, _Id, _Id),
        bool Function(_Id, _Id, _Id)
      >('objc_msgSend')(object, _selector('respondsToSelector:'), title);
  return '${_kind(object)}${knows ? ' "${_read(_send(object, title))}"' : ''}';
}

/// What the menu bar says of the keyboard and of its open menu.
String menuWithKeys() {
  final menu = _send(_app.lookup<_Id>('NSApp').value, _selector('mainMenu'));
  if (menu == nullptr) return 'no menu bar';
  return 'focused ${_told(_send(menu, _selector('accessibilityFocusedUIElement')))}, '
      'highlighted ${_told(_send(menu, _selector('highlightedItem')))}';
}

/// Its number, class and title, what in it has the keyboard, and whether the app is the one in front.
String windowWithKeys() {
  final app = _app.lookup<_Id>('NSApp').value;
  final isInFront = _isTrue(app, _selector('isActive'))
      ? 'in front'
      : 'not in front';
  final window = _send(app, _selector('keyWindow'));
  if (window == nullptr) return 'none, $isInFront';
  return '${_count(window, _selector('windowNumber'))} ${_kind(window)} '
      '"${_read(_send(window, _selector('title')))}" '
      'in ${_kind(_send(window, _selector('firstResponder')))}, $isInFront';
}
