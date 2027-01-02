/// What a control says of itself in the form field round it. Not exported.
library;

import 'package:flutter/widgets.dart';

/// What is wrong with a control, or a word of advice that isn't an error.
typedef Fluent2ControlMessage = ({String text, bool isError});

/// Builds a form field with what a [Fluent2ControlSays] in it says.
class Fluent2ControlHears extends StatefulWidget {
  /// Calls [builder] with the message, or null.
  const Fluent2ControlHears({super.key, required this.builder});

  /// Builds the form field.
  final Widget Function(BuildContext context, Fluent2ControlMessage? message)
  builder;

  /// Whether one is round [context], so that it shows the message.
  static bool isRound(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Hearing>() != null;

  @override
  State<Fluent2ControlHears> createState() => _Fluent2ControlHearsState();
}

class _Fluent2ControlHearsState extends State<Fluent2ControlHears> {
  final _said = <Object, Fluent2ControlMessage>{};

  void _hear(Object control, Fluent2ControlMessage? message) {
    // The control is built after the form field that shows its message.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _said[control] == message) return;
      setState(() {
        if (message == null) {
          _said.remove(control);
        } else {
          _said[control] = message;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) => _Hearing(
    state: this,
    child: Builder(
      builder: (context) => widget.builder(context, _said.values.firstOrNull),
    ),
  );
}

class _Hearing extends InheritedWidget {
  const _Hearing({required this.state, required super.child});

  final _Fluent2ControlHearsState state;

  @override
  bool updateShouldNotify(_Hearing oldWidget) => state != oldWidget.state;
}

/// Gives [message] to the form field round it, which shows it under [child] and
/// says it with its name.
class Fluent2ControlSays extends StatefulWidget {
  /// Says [message]; null for nothing.
  const Fluent2ControlSays({
    super.key,
    required this.message,
    required this.child,
  });

  /// The message.
  final Fluent2ControlMessage? message;

  /// The control.
  final Widget child;

  @override
  State<Fluent2ControlSays> createState() => _Fluent2ControlSaysState();
}

class _Fluent2ControlSaysState extends State<Fluent2ControlSays> {
  _Fluent2ControlHearsState? _field;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final field = context.dependOnInheritedWidgetOfExactType<_Hearing>()?.state;
    if (field == _field) return;
    _field?._hear(this, null);
    _field = field;
    if (widget.message != null) field?._hear(this, widget.message);
  }

  @override
  void didUpdateWidget(Fluent2ControlSays oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.message != oldWidget.message) {
      _field?._hear(this, widget.message);
    }
  }

  @override
  void dispose() {
    if (widget.message != null) _field?._hear(this, null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
