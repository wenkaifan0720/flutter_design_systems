/// A field's hint as its name, said once. Not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'field_words.dart';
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

  // Whoever names the node does it further out: the field's design, a label or a
  // field round it. Each is asked for its words, never to describe itself: a
  // field does that by what is in it, and so asks this one.
  bool _isSaid(String hint) {
    // Whether the node has ended, and whether one beyond it says the hint.
    // Something further out may take them all in as one.
    var isApart = false;
    var isSaidApart = false;
    for (var outer = parent; outer != null; outer = outer.parent) {
      switch (outer) {
        case final RawFieldSays field:
          final says = field.saysLabel;
          if ((says == hint || isSaidApart) &&
              field.takesIn(isApart: isApart)) {
            return true;
          }
          isApart = isApart || says != null;
        case RenderFieldWordsEntry(:final name):
          if (name == hint) return true;
        case RenderMergeSemantics():
          if (isSaidApart) return true;
          isApart = true;
        case RenderSemanticsAnnotations(:final properties):
          isApart = isApart || outer.explicitChildNodes;
          if ((properties.label ?? properties.attributedLabel?.string) ==
              hint) {
            if (!isApart) return true;
            isSaidApart = true;
          }
          isApart = isApart || outer.container;
      }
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
