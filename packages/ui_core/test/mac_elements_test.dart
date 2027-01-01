// What AppKit's own elements answer. It makes no window and needs no app.
@TestOn('mac-os')
library;

import 'dart:convert';
import 'dart:ffi';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/mac_elements_native.dart';

typedef _Id = Pointer<Void>;

final _app = DynamicLibrary.process();

final _claim = _app
    .lookupFunction<
      Pointer<Uint8> Function(Size),
      Pointer<Uint8> Function(int)
    >('malloc');

T _with<T>(String text, T Function(Pointer<Uint8> text) use) {
  final units = utf8.encode(text), at = _claim(units.length + 1);
  at.asTypedList(units.length + 1)
    ..setAll(0, units)
    ..[units.length] = 0;
  return use(at);
}

final _classOf = _app
    .lookupFunction<_Id Function(Pointer<Uint8>), _Id Function(Pointer<Uint8>)>(
      'objc_getClass',
    );
final _selectorOf = _app
    .lookupFunction<_Id Function(Pointer<Uint8>), _Id Function(Pointer<Uint8>)>(
      'sel_registerName',
    );
final _send = _app
    .lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
      'objc_msgSend',
    );

final _set = _app
    .lookupFunction<
      Void Function(_Id, _Id, Bool),
      void Function(_Id, _Id, bool)
    >('objc_msgSend');

final _isTrue = _app
    .lookupFunction<Bool Function(_Id, _Id), bool Function(_Id, _Id)>(
      'objc_msgSend',
    );

extension on Pointer<Uint8> {
  String get asText {
    var length = 0;
    while (this[length] != 0) {
      length++;
    }
    return utf8.decode(asTypedList(length));
  }
}

_Id _new(String name) {
  final kind = _with(name, _classOf);
  expect(kind, isNot(nullptr), reason: name);
  return _send(kind, _with('new', _selectorOf));
}

void main() {
  setUpAll(() {
    DynamicLibrary.open('/System/Library/Frameworks/AppKit.framework/AppKit');
  });

  test('the system says whether VoiceOver runs', () {
    final workspace = _send(
      _with('NSWorkspace', _classOf),
      _with('sharedWorkspace', _selectorOf),
    );
    expect(
      macElementsWithoutApp().hasVoiceOver,
      _isTrue(workspace, _with('isVoiceOverEnabled', _selectorOf)),
    );
  });

  // AppKit gives the cell of a text field among its page's parts, and not the
  // field.
  test('the cell of a text field is a text field, and takes a name', () {
    final mac = macElementsWithoutApp(), cell = _new('NSTextFieldCell');
    _set(cell, _with('setEditable:', _selectorOf), true);
    expect(mac.isField(cell), isTrue);
    mac.name(cell, 'Zoë');
    expect(mac.nameOf(cell), 'Zoë');
  });

  test('a text field takes a text', () {
    final mac = macElementsWithoutApp(), cell = _new('NSTextFieldCell');
    _set(cell, _with('setEditable:', _selectorOf), true);
    String text() => _with(
      'UTF8String',
      (what) => _send(
        _send(cell, _with('stringValue', _selectorOf)),
        _selectorOf(what),
      ),
    ).cast<Uint8>().asText;
    mac.fill(cell, 'Zoë');
    expect(text(), 'Zoë');
    mac.fill(cell, '');
    expect(text(), '');
  });

  test('a button and a text that is only read are none', () {
    final mac = macElementsWithoutApp();
    expect(mac.isField(_new('NSButtonCell')), isFalse);
    expect(mac.isField(_new('NSTextFieldCell')), isFalse);
  });
}
