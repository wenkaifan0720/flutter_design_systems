import 'package:flutter/widgets.dart';

import 'needs_none.dart'
    if (dart.library.io) 'needs_native.dart'
    if (dart.library.js_interop) 'needs_web.dart';
import 'programs.dart';

/// What somebody has set in their system that changes what glass looks like.
@immutable
class Needs {
  /// Creates it.
  const Needs({this.dense = false, this.contrast = false});

  /// Reduce Transparency.
  final bool dense;

  /// Increase Contrast.
  final bool contrast;

  /// What holds for glass at [context].
  static Needs of(BuildContext context) {
    final set = context.dependOnInheritedWidgetOfExactType<_Set>();
    return Needs(
      dense:
          GlassPrograms.plain ||
          (set?.dense ?? set?.notifier!.value.dense ?? false),
      contrast:
          (MediaQuery.maybeHighContrastOf(context) ?? false) ||
          (set?.notifier!.value.contrast ?? false),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Needs && other.dense == dense && other.contrast == contrast;

  @override
  int get hashCode => Object.hash(dense, contrast);
}

/// Tells the glass in [child] what the system asks for, and what the app does instead.
class NeedsScope extends StatelessWidget {
  /// Creates it.
  const NeedsScope({super.key, this.dense, required this.child});

  /// Whether transparency is reduced; as around it, or as in the system, when null.
  final bool? dense;

  /// Where the glass is.
  final Widget child;

  @override
  Widget build(BuildContext context) => _Set(
    dense: dense ?? context.dependOnInheritedWidgetOfExactType<_Set>()?.dense,
    notifier: SystemNeeds.instance,
    child: child,
  );
}

class _Set extends InheritedNotifier<SystemNeeds> {
  const _Set({
    required this.dense,
    required super.notifier,
    required super.child,
  });

  final bool? dense;

  @override
  bool updateShouldNotify(_Set oldWidget) =>
      dense != oldWidget.dense || super.updateShouldNotify(oldWidget);
}

/// What Flutter itself doesn't tell of the system's settings. It is read again whenever the app comes back to the front.
class SystemNeeds extends ValueNotifier<Needs> with WidgetsBindingObserver {
  SystemNeeds._() : super(readNeeds()) {
    WidgetsBinding.instance.addObserver(this);
    watchNeeds(_read);
  }

  /// The only one.
  static final instance = SystemNeeds._();

  void _read() => value = readNeeds();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _read();

  @override
  void didChangeAccessibilityFeatures() => _read();
}
