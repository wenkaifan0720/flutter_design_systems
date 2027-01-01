/// A title read before the words it belongs to. Not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'semantics_proxy.dart';

/// Has a screen reader read [title] before the first words of [child], in one
/// go: "Total $48". Nothing where [child] says nothing by itself, such as an
/// empty cell or one with a button.
class TitledWords extends SingleChildRenderObjectWidget {
  /// Puts [title] before the words of [child].
  const TitledWords({super.key, required this.title, required super.child});

  /// Puts [title] before the words of [cell] and leaves it its key and its place
  /// in a [Row], which an [Expanded] has to say by itself.
  static Widget of(String title, Widget cell) => switch (cell) {
    Flexible(:final key, :final flex, :final fit, :final child) => Flexible(
      key: key,
      flex: flex,
      fit: fit,
      child: TitledWords(title: title, child: child),
    ),
    ParentDataWidget() => cell,
    Widget(:final key) => TitledWords(
      key: key == null ? null : ValueKey(key),
      title: title,
      child: cell,
    ),
  };

  /// What the words are, such as the heading of their column.
  final String title;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitledWords(title);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTitledWords).title = title;
}

class _RenderTitledWords extends RenderSemanticsProxy {
  _RenderTitledWords(this._title);

  String _title;
  set title(String value) {
    if (value == _title) return;
    _title = value;
    markNeedsSemanticsUpdate();
  }

  ChildSemanticsConfigurationsResult _titled(
    List<SemanticsConfiguration> words,
  ) {
    final result = ChildSemanticsConfigurationsResultBuilder();
    var isSaid = _title.isEmpty;
    for (final one in words) {
      if (isSaid || one.label.trim().isEmpty) {
        result.markAsMergeUp(one);
        continue;
      }
      isSaid = true;
      result.markAsMergeUp(
        one.copy()
          ..attributedLabel =
              AttributedString('$_title ') + one.attributedLabel,
      );
    }
    return result.build();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.childConfigurationsDelegate = _titled;
  }
}
