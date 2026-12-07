import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The platform Expressive's parts behave as under an [ExpressiveHost] given
/// one (a preview's): a page's motion and back gesture, a sheet's swipe, a
/// ripple's splash, when a scroll hides the keyboard. Not exported; where no
/// host stands above, the app's scrolling platform (`ScrollConfiguration`),
/// as a `MaterialApp`'s theme sets it.
class ExpressiveBehaviourPlatform extends InheritedWidget {
  /// [platform] for the parts under [child].
  const ExpressiveBehaviourPlatform({
    super.key,
    required this.platform,
    required super.child,
  });

  /// The platform the parts behave as.
  final TargetPlatform platform;

  /// The host's platform at [context], or null where no host stands above.
  static TargetPlatform? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveBehaviourPlatform>()
      ?.platform;

  /// The platform in force at [context]: the host's, else the app's scrolling
  /// platform (the device's unless the app sets one).
  static TargetPlatform of(BuildContext context) =>
      maybeOf(context) ?? ScrollConfiguration.of(context).getPlatform(context);

  @override
  bool updateShouldNotify(ExpressiveBehaviourPlatform old) =>
      old.platform != platform;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<TargetPlatform>('platform', platform));
  }
}
