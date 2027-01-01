/// Keeps the browser's own field and the focus together. Inside ui_core; not
/// exported.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsBinding;
import 'package:flutter/widgets.dart';

import 'web_semantics.dart';

/// While a screen reader is on, a browser has a field of its own for the one that
/// [child] draws. A press beside it takes the keyboard from that one, also where
/// [focusNode] keeps the focus: in a grid, or on a row of an open list. Nothing
/// that is typed or pasted would arrive any more.
///
/// The engine gives it the keyboard back as soon as it hears anything new of a
/// field with the focus. So it hears something after each press.
class KeepsBrowserFocus extends StatefulWidget {
  /// Around the field of [focusNode].
  const KeepsBrowserFocus({
    super.key,
    required this.focusNode,
    required this.child,
  });

  /// The focus of the field.
  final FocusNode focusNode;

  /// The field.
  final Widget child;

  static final _all = <_KeepsBrowserFocusState>{};

  /// Gives the field with the focus the keyboard, after a screen reader has
  /// pressed something else: of that no pointer tells.
  static void again() {
    for (final state in _all) {
      state._again();
    }
  }

  @override
  State<KeepsBrowserFocus> createState() => _KeepsBrowserFocusState();
}

class _KeepsBrowserFocusState extends State<KeepsBrowserFocus> {
  final _inBrowser = RawWebSemantics.inBrowser;
  var _isOdd = false;
  Timer? _later;

  @override
  void initState() {
    super.initState();
    if (_inBrowser) {
      KeepsBrowserFocus._all.add(this);
      GestureBinding.instance.pointerRouter.addGlobalRoute(_pressed);
    }
  }

  @override
  void dispose() {
    _later?.cancel();
    if (_inBrowser) {
      KeepsBrowserFocus._all.remove(this);
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_pressed);
    }
    super.dispose();
  }

  void _pressed(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerUpEvent) _again();
  }

  void _again() {
    if (!widget.focusNode.hasPrimaryFocus ||
        !SemanticsBinding.instance.semanticsEnabled) {
      return;
    }
    // The browser moves the keyboard after this event, and the engine lets go of
    // its field in a timer that begins then. What comes before that is undone.
    _later?.cancel();
    _later = Timer(Duration.zero, () {
      _later = Timer(Duration.zero, () => setState(() => _isOdd = !_isOdd));
    });
  }

  @override
  Widget build(BuildContext context) => _inBrowser
      // Nothing reads this to people: a field has no value to step to.
      ? Semantics(increasedValue: _isOdd ? ' ' : '', child: widget.child)
      : widget.child;
}
