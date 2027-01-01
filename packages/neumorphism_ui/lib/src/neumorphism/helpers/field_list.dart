// A field's own open list (a select's, a combobox's, a multi-select's): it stands clear of its field, and while it is
// up the field rests, the list showing where the keys are (a risen field's shadow would land on the panel it opened,
// a smudge where the two met).
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCombobox;

/// The space between a field and its open list.
const double neumorphicFieldListGap = 8;

/// Tells a field whether its list is open.
class NeumorphicFieldListOpen extends InheritedWidget {
  /// Tells the field in [child] whether its list is open.
  const NeumorphicFieldListOpen({
    super.key,
    required this.open,
    required super.child,
  });

  /// Whether the list is open.
  final bool open;

  /// Whether the list of the field at [context] is open.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicFieldListOpen>()
          ?.open ??
      false;

  @override
  bool updateShouldNotify(NeumorphicFieldListOpen oldWidget) =>
      open != oldWidget.open;
}

/// A field that opens a list. It puts the list [neumorphicFieldListGap] away from the field, and tells the field that
/// the list is open.
class NeumorphicFieldListOwner extends StatefulWidget {
  /// A field built by [builder].
  const NeumorphicFieldListOwner({super.key, required this.builder});

  /// Builds the field, with whether the list is open and a function to put round the list.
  final Widget Function(
    BuildContext context,
    bool open,
    Widget Function(Widget surface) list,
  )
  builder;

  @override
  State<NeumorphicFieldListOwner> createState() =>
      _NeumorphicFieldListOwnerState();
}

class _NeumorphicFieldListOwnerState extends State<NeumorphicFieldListOwner> {
  var _lists = 0;
  var _open = false;

  // A surface comes and goes while the tree builds; the field follows once the frame is done.
  void _count(int by) {
    _lists += by;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open != _lists > 0) setState(() => _open = _lists > 0);
    });
  }

  Widget _list(Widget surface) => _Surface(
    count: _count,
    // On both sides, as the list opens below the field or above it; the side it does not open on is empty room.
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: neumorphicFieldListGap),
      child: surface,
    ),
  );

  @override
  Widget build(BuildContext context) => NeumorphicFieldListOpen(
    open: _open,
    child: widget.builder(context, _open, _list),
  );
}

class _Surface extends StatefulWidget {
  const _Surface({required this.count, required this.child});

  final void Function(int by) count;
  final Widget child;

  @override
  State<_Surface> createState() => _SurfaceState();
}

class _SurfaceState extends State<_Surface> {
  late final void Function(int by) _count = widget.count;
  Animation<double>? _presence;
  var _open = false;

  // A list on its way out is closed: the keys are in the field again.
  void _follow([AnimationStatus? _]) =>
      _tell(_presence!.status.isForwardOrCompleted);

  void _tell(bool open) {
    if (open == _open) return;
    _open = open;
    _count(open ? 1 : -1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final presence = RawCombobox.animationOf(context);
    if (presence != _presence) {
      _presence?.removeStatusListener(_follow);
      _presence = presence..addStatusListener(_follow);
    }
    _follow();
  }

  @override
  void dispose() {
    _presence?.removeStatusListener(_follow);
    _tell(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
