/// A notifier made for one subtree and disposed with it, a parts helper: what a
/// dialog or a specimen makes for itself (a time picker's controller, a
/// scroll area's controller) rather than takes from its caller.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Makes a [T] with [create] when first built, hands it to [builder] on
/// every build, and disposes it when the subtree goes.
class ExpressiveOwned<T extends ChangeNotifier> extends StatefulWidget {
  /// Owns what [create] makes for [builder].
  const ExpressiveOwned({
    required this.create,
    required this.builder,
    super.key,
  });

  /// Makes the notifier, once.
  final T Function() create;

  /// The subtree, given the notifier.
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<ExpressiveOwned<T>> createState() => _ExpressiveOwnedState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<T Function()>.has('create', create))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T value)>.has(
          'builder',
          builder,
        ),
      );
  }
}

class _ExpressiveOwnedState<T extends ChangeNotifier>
    extends State<ExpressiveOwned<T>> {
  late final T _value = widget.create();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}
