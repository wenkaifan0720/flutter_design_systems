/// What the user has set on the device and Flutter doesn't tell an app
/// ([RawSystemSettings]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/readers.dart';
import 'internal/system_settings_none.dart'
    if (dart.library.io) 'internal/system_settings_native.dart'
    if (dart.library.js_interop) 'internal/system_settings_page.dart'
    as system;
import 'motion.dart' show rawReduceMotionOf;

/// What the user has set on the device and Flutter doesn't tell an app.
///
/// ```dart
/// final solid = RawSystemSettings.of(context).reduceTransparency;
/// final color = Color(solid ? 0xFF202020 : 0x80202020);
/// ```
///
/// {@category Styles & themes}
@immutable
class RawSystemSettings {
  /// Settings for a test; an app reads them with [of].
  const RawSystemSettings({
    this.reduceMotion = false,
    this.reduceTransparency = false,
    this.highContrast = false,
  });

  /// Whether "Animation effects" is off in Windows. Ask [rawReduceMotionOf]: it
  /// knows this and the settings of the other systems.
  final bool reduceMotion;

  /// Whether the user wants solid surfaces in place of see-through ones: Reduce
  /// Transparency on iOS, macOS and in a browser, "Transparency effects" off in
  /// Windows. Android and Linux have no such setting.
  final bool reduceTransparency;

  /// Whether the user wants stronger contrast, on macOS and in a browser.
  /// `MediaQuery.highContrastOf` tells it on the other systems.
  final bool highContrast;

  /// The settings now. [context] is rebuilt when they change.
  ///
  /// On Windows a change is heard once the user comes back to the app.
  static RawSystemSettings of(BuildContext context) =>
      SystemSettings.instance.of(context);

  /// The settings now, and every change of them, for code without a context.
  static ValueListenable<RawSystemSettings> get listenable =>
      SystemSettings.instance;

  /// Settings for a test, in place of the device's; null for the device's.
  @visibleForTesting
  static set debugOverride(RawSystemSettings? settings) =>
      SystemSettings.instance.testValue = settings;

  @override
  bool operator ==(Object other) =>
      other is RawSystemSettings &&
      other.reduceMotion == reduceMotion &&
      other.reduceTransparency == reduceTransparency &&
      other.highContrast == highContrast;

  @override
  int get hashCode =>
      Object.hash(reduceMotion, reduceTransparency, highContrast);

  @override
  String toString() =>
      'RawSystemSettings(reduceMotion: $reduceMotion, '
      'reduceTransparency: $reduceTransparency, highContrast: $highContrast)';
}

/// Whether the device's own setting reduces motion, as far as MediaQuery
/// doesn't tell it. Not exported.
bool get reducesMotion =>
    WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .reduceMotion ||
    SystemSettings.reducesMotion;

/// Reads the settings, and reads them again when they may have changed. Not
/// exported.
///
/// It lives as long as the app. So it is no [ChangeNotifier], which a check for
/// leaks wants to see disposed.
class SystemSettings
    with WidgetsBindingObserver
    implements ValueListenable<RawSystemSettings> {
  SystemSettings._() : _value = system.readSettings() {
    WidgetsBinding.instance.addObserver(this);
    system.watchSettings(_read);
  }

  static SystemSettings? _instance;

  /// The only one. Nothing is read before somebody asks for it.
  static SystemSettings get instance => _instance ??= SystemSettings._();

  /// Whether motion is off in Windows. It reads nothing on another system.
  static bool get reducesMotion =>
      (system.tellsMotion || _instance != null) && instance.value.reduceMotion;

  /// Called with every change, for who doesn't want to have them read.
  static VoidCallback? onChanged;

  RawSystemSettings _value;
  final Readers _readers = Readers();
  final List<VoidCallback> _listeners = [];
  RawSystemSettings? _testValue;

  @override
  RawSystemSettings get value => _value;

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  /// The settings, for [context] to hear of a change.
  RawSystemSettings of(BuildContext context) {
    _readers.add(context);
    return value;
  }

  /// What a test has set; null for the device's.
  set testValue(RawSystemSettings? settings) {
    _testValue = settings;
    _read();
  }

  void _read() {
    final now = _testValue ?? system.readSettings();
    if (now == _value) return;
    _value = now;
    _readers.tell();
    onChanged?.call();
    for (final listener in [..._listeners]) {
      listener();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _read();

  @override
  void didChangeAccessibilityFeatures() => _read();
}
