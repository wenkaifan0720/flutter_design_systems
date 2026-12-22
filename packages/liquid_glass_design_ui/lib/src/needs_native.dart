import 'dart:ffi';

import 'package:flutter/foundation.dart';

import 'needs.dart';

typedef _Id = Pointer<Void>;
typedef _Text = Pointer<Uint8>;

final _app = DynamicLibrary.process();

// Only Apple's systems have a setting for transparency, and Flutter doesn't pass it on. An app may present itself as on another system than
// it runs on, so what is asked has to be there too; on a Mac that takes an app, not only its libraries.
bool get _onPhone =>
    defaultTargetPlatform == TargetPlatform.iOS &&
    _app.providesSymbol('UIAccessibilityIsReduceTransparencyEnabled');
bool get _onMac =>
    defaultTargetPlatform == TargetPlatform.macOS &&
    _app.providesSymbol('NSApp') &&
    _app.lookup<_Id>('NSApp').value != nullptr;

/// What the system's settings ask for.
Needs readNeeds() {
  if (_onPhone) {
    return Needs(
      dense: _app.lookupFunction<Bool Function(), bool Function()>(
        'UIAccessibilityIsReduceTransparencyEnabled',
      )(),
    );
  }
  if (!_onMac) return const Needs();
  final ask = _app
      .lookupFunction<Bool Function(_Id, _Id), bool Function(_Id, _Id)>(
        'objc_msgSend',
      );
  bool on(String setting) => ask(_workspace, _selector(setting));
  return Needs(
    dense: on('accessibilityDisplayShouldReduceTransparency'),
    contrast: on('accessibilityDisplayShouldIncreaseContrast'),
  );
}

/// Calls [changed] when they change, also while the app stays in front: on an iPhone a click of its side button can do that, and on a Mac the
/// settings may lie beside it.
void watchNeeds(void Function() changed) {
  if (_onPhone) {
    _Ear.listen(
      _send(_class('NSNotificationCenter'), 'defaultCenter'),
      'UIAccessibilityReduceTransparencyStatusDidChangeNotification',
      changed,
    );
  } else if (_onMac) {
    _Ear.listen(
      _send(_workspace, 'notificationCenter'),
      'NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification',
      changed,
    );
  }
}

// An object of the system's that hears a notification and passes it on. The notification centre holds it only weakly. It is freed when Dart
// ends, as at a hot restart or where an app closes its engine, and the centre then no longer calls what isn't there any more.
class _Ear implements Finalizable {
  _Ear._(_Id object) {
    _free.attach(this, object);
  }

  static final _free = NativeFinalizer(_app.lookup('CFRelease'));
  static final _ears = <_Ear>[];

  static void listen(_Id centre, String notification, void Function() changed) {
    final heard = NativeCallable<Void Function(_Id, _Id, _Id)>.listener(
      (_Id _, _Id _, _Id _) => changed(),
    )..keepIsolateAlive = false;
    final method = _selector('changed:'),
        name = 'GlassNeeds${heard.nativeFunction.address}';
    // One with this name is left from before a restart and has the same method.
    var type = _class(name);
    if (type == nullptr) {
      type = _named(
        name,
        (name) =>
            _app.lookupFunction<
              _Id Function(_Id, _Text, Size),
              _Id Function(_Id, _Text, int)
            >('objc_allocateClassPair')(_class('NSObject'), name, 0),
      );
      _named(
        'v@:@',
        (signature) =>
            _app.lookupFunction<
              Bool Function(_Id, _Id, _Id, _Text),
              bool Function(_Id, _Id, _Id, _Text)
            >('class_addMethod')(
              type,
              method,
              heard.nativeFunction.cast(),
              signature,
            ),
      );
      _app.lookupFunction<Void Function(_Id), void Function(_Id)>(
        'objc_registerClassPair',
      )(type);
    }
    final object = _send(type, 'new');
    _ears.add(_Ear._(object));
    _app.lookupFunction<
      Void Function(_Id, _Id, _Id, _Id, _Id, _Id),
      void Function(_Id, _Id, _Id, _Id, _Id, _Id)
    >('objc_msgSend')(
      centre,
      _selector('addObserver:selector:name:object:'),
      object,
      method,
      _app.lookup<_Id>(notification).value,
      nullptr,
    );
  }
}

// Objective-C's public runtime, as far as it is needed here.
final _Id _workspace = _send(_class('NSWorkspace'), 'sharedWorkspace');
final _send0 = _app
    .lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
      'objc_msgSend',
    );
_Id _send(_Id to, String message) => _send0(to, _selector(message));
_Id _class(String name) => _named(
  name,
  _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
    'objc_getClass',
  ),
);
_Id _selector(String name) => _named(
  name,
  _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
    'sel_registerName',
  ),
);

T _named<T>(String name, T Function(_Text name) use) {
  final text = _app.lookupFunction<_Text Function(Size), _Text Function(int)>(
    'malloc',
  )(name.length + 1);
  text.asTypedList(name.length + 1)
    ..setAll(0, name.codeUnits)
    ..[name.length] = 0;
  try {
    return use(text);
  } finally {
    _app.lookupFunction<Void Function(_Text), void Function(_Text)>('free')(
      text,
    );
  }
}
