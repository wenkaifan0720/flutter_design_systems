import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The platform whose behaviour Retro Desktop's parts follow (a control's reach,
/// a text menu's layout) under a host given one, a preview of a phone on a
/// desktop, say. Not exported; where none stands above, the app's scrolling
/// platform (`ScrollConfiguration`), as a `MaterialApp`'s theme sets it.
class RetroDesktopBehaviourPlatform extends InheritedWidget {
  /// [platform] for the parts under [child].
  const RetroDesktopBehaviourPlatform({
    super.key,
    required this.platform,
    required super.child,
  });

  /// The platform the parts behave as.
  final TargetPlatform platform;

  /// The platform in force at [context]: the host's, else the app's scrolling
  /// platform (the device's unless the app sets one).
  static TargetPlatform of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<RetroDesktopBehaviourPlatform>()
          ?.platform ??
      ScrollConfiguration.of(context).getPlatform(context);

  @override
  bool updateShouldNotify(RetroDesktopBehaviourPlatform old) =>
      old.platform != platform;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<TargetPlatform>('platform', platform));
  }
}
