import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells [builder] of an on-screen keyboard only once a field in it has the focus: until then it belongs to what lies underneath, and goes.
/// As its route goes it keeps what it told last, as the keyboard goes with it.
class OwnKeyboard extends StatefulWidget {
  /// Builds under a [MediaQuery] of its own.
  const OwnKeyboard({super.key, required this.builder});

  /// What may hold a field.
  final WidgetBuilder builder;

  @override
  State<OwnKeyboard> createState() => _OwnKeyboardState();
}

class _OwnKeyboardState extends State<OwnKeyboard> {
  bool _own = false;
  EdgeInsets _told = EdgeInsets.zero;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_look);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_look);
    super.dispose();
  }

  void _look() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (_own || focused == null || !focused.mounted) return;
    if (focused.findAncestorStateOfType<EditableTextState>() == null) return;
    var inside = false;
    focused.visitAncestorElements((e) {
      inside = e == context;
      return !inside;
    });
    if (inside) setState(() => _own = true);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (ModalRoute.of(context)?.isActive ?? true) {
      _told = _own ? media.viewInsets : EdgeInsets.zero;
    }
    // What the home indicator takes comes back where no keyboard covers it.
    final padding = media.viewInsets == _told
        ? media.padding
        : media.padding.copyWith(
            bottom: math.max(media.viewPadding.bottom - _told.bottom, 0),
          );
    return MediaQuery(
      data: media.copyWith(viewInsets: _told, padding: padding),
      child: Builder(builder: widget.builder),
    );
  }
}
