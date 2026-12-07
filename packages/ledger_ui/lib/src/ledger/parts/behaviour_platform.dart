import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The platform whose behaviour the parts under a `LedgerHost` follow (a
/// scroll's physics, a page's motion and its back gesture): the host's
/// `platform`, else the device's.
class LedgerBehaviourPlatform extends InheritedWidget {
  /// [child] behaving as [platform].
  const LedgerBehaviourPlatform({
    required this.platform,
    required super.child,
    super.key,
  });

  /// The platform.
  final TargetPlatform platform;

  /// The nearest host's platform, else [defaultTargetPlatform].
  static TargetPlatform of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LedgerBehaviourPlatform>()
          ?.platform ??
      defaultTargetPlatform;

  @override
  bool updateShouldNotify(LedgerBehaviourPlatform oldWidget) =>
      oldWidget.platform != platform;
}
