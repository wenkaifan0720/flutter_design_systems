/// A field's hint as its name, said once. Not exported.
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'semantics_proxy.dart';

/// Adds [hint] to the name of the node that [child] is a part of, unless the
/// node is called so already: "Email, Email" tells nobody more.
class HintName extends SingleChildRenderObjectWidget {
  /// Adds [hint], if there is one.
  const HintName({super.key, required this.hint, required super.child});

  /// The hint while it shows; null otherwise.
  final String? hint;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHintName(hint, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHintName)
        ..hint = hint
        ..direction = Directionality.of(context);
}

class _RenderHintName extends RenderSemanticsProxy {
  _RenderHintName(this._hint, this._direction);

  String? _hint;
  set hint(String? value) {
    if (value == _hint) return;
    _hint = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsSemanticsUpdate();
  }

  // Whoever names the node, the field's design or a label round it, does it
  // further out.
  bool _isSaid(String hint) {
    for (var outer = parent; outer != null; outer = outer.parent) {
      final config = SemanticsConfiguration();
      outer.describeSemanticsConfiguration(config);
      if (config.label == hint) return true;
      if (config.isSemanticBoundary) break;
    }
    return false;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final hint = _hint;
    if (hint == null || _isSaid(hint)) return;
    config
      ..label = hint
      ..textDirection = _direction;
  }
}
