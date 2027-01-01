/// What Apple's systems and Windows have a setting for and Flutter doesn't pass
/// on, read with their own public calls. Not exported.
library;

import 'dart:ffi';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../system_settings.dart';

typedef _Id = Pointer<Void>;
typedef _Text = Pointer<Uint8>;

final DynamicLibrary _app = DynamicLibrary.process();

// An app may present itself as on another system than it runs on, so what is
// asked has to be there too. On a Mac that takes an app, not only its
// libraries, and on Windows a test doesn't read the settings of its machine.
bool get _onPhone =>
    defaultTargetPlatform == TargetPlatform.iOS &&
    _app.providesSymbol('UIAccessibilityIsReduceTransparencyEnabled');
bool get _onMac =>
    defaultTargetPlatform == TargetPlatform.macOS &&
    _app.providesSymbol('NSApp') &&
    _app.lookup<_Id>('NSApp').value != nullptr;
final bool _isWindows =
    Platform.isWindows && !Platform.environment.containsKey('FLUTTER_TEST');
bool get _onWindows =>
    defaultTargetPlatform == TargetPlatform.windows && _isWindows;

/// Whether the system has a setting for motion that Flutter doesn't pass on.
bool get tellsMotion => _onWindows;

/// The settings now.
RawSystemSettings readSettings() {
  if (_onPhone) {
    return RawSystemSettings(
      reduceTransparency: _app.lookupFunction<Bool Function(), bool Function()>(
        'UIAccessibilityIsReduceTransparencyEnabled',
      )(),
    );
  }
  if (_onWindows) {
    return RawSystemSettings(
      reduceMotion: !_animations,
      reduceTransparency: !_transparency,
    );
  }
  if (!_onMac) return const RawSystemSettings();
  final ask = _app
      .lookupFunction<Bool Function(_Id, _Id), bool Function(_Id, _Id)>(
        'objc_msgSend',
      );
  bool on(String setting) => ask(_workspace, _selector(setting));
  return RawSystemSettings(
    reduceTransparency: on('accessibilityDisplayShouldReduceTransparency'),
    highContrast: on('accessibilityDisplayShouldIncreaseContrast'),
  );
}

/// Calls [changed] when they change, also while the app stays in front: on an
/// iPhone a click of its side button can do that, and on a Mac the settings may
/// lie beside it. On Windows they are read again once the app is clicked.
void watchSettings(void Function() changed) {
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

// Windows' "Animation effects", asked as Chrome asks it. Where the call fails
// they count as on.
bool get _animations {
  final on = Uint32List.fromList([1]);
  _systemParametersInfo(_getClientAreaAnimation, 0, on.address, 0);
  return on.single != 0;
}

const int _getClientAreaAnimation = 0x1042;

@Native<Int32 Function(Uint32, Uint32, Pointer<Uint32>, Uint32)>(
  symbol: 'SystemParametersInfoW',
  isLeaf: true,
)
external int _systemParametersInfo(
  int action,
  int number,
  Pointer<Uint32> value,
  int change,
);

// Windows' "Transparency effects", which are on where nobody has touched them.
// This is where Chrome reads them, beside the light and dark that Flutter reads
// there.
bool get _transparency {
  final on = Uint32List.fromList([1]);
  _regGetValue(
    _currentUser,
    _wide(r'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize')
        .address,
    _wide('EnableTransparency').address,
    _dword,
    nullptr,
    on.address,
    Uint32List.fromList([4]).address,
  );
  return on.single != 0;
}

const int _currentUser = -0x7FFFFFFF;
const int _dword = 0x10;

Uint16List _wide(String text) => Uint16List.fromList([...text.codeUnits, 0]);

@Native<
  Int32 Function(
    IntPtr,
    Pointer<Uint16>,
    Pointer<Uint16>,
    Uint32,
    Pointer<Uint32>,
    Pointer<Uint32>,
    Pointer<Uint32>,
  )
>(symbol: 'RegGetValueW', isLeaf: true)
external int _regGetValue(
  int key,
  Pointer<Uint16> path,
  Pointer<Uint16> name,
  int kind,
  Pointer<Uint32> found,
  Pointer<Uint32> value,
  Pointer<Uint32> bytes,
);

// An object of the system's that hears a notification and passes it on. The
// notification centre holds it only weakly. It is freed when Dart ends, as at a
// hot restart or where an app closes its engine, and the centre then no longer
// calls what isn't there any more.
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
        name = 'RawSystemSettings${heard.nativeFunction.address}';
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
