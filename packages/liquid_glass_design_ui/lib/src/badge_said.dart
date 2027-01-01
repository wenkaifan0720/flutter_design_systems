import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

// A badge stands before the name it marks: a tab's sign, and under it "Today". What it says is heard after that: "Today, 3 questions".
const _badge = SemanticsTag('GlassBadge');

/// Says [words] of the badge that [child] draws, within a [NameFirst]: as a value, and on a Mac, where Flutter leaves out the value of much, in
/// the name.
class BadgeSaid extends SingleChildRenderObjectWidget {
  /// Says [words]; nothing when they are null or empty.
  const BadgeSaid({super.key, required this.words, super.child});

  /// The badge's words for a screen reader.
  final String? words;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBadgeSaid(words ?? '', Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderBadgeSaid).says(
        words ?? '',
        Directionality.of(context),
      );
}

class _RenderBadgeSaid extends RenderProxyBox implements RawPaintsNothing {
  _RenderBadgeSaid(this._words, this._way);

  String _words;
  TextDirection _way;

  void says(String words, TextDirection way) {
    if (_words == words && _way == way) return;
    _words = words;
    _way = way;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_words.isEmpty) return;
    config
      ..textDirection = _way
      ..addTagForChildren(_badge);
    defaultTargetPlatform == TargetPlatform.macOS && !kIsWeb
        ? config.label = _words
        : config.value = _words;
  }
}

/// Puts what the badges in [child] say after all the rest of it: round what makes up one name.
class NameFirst extends StatelessWidget {
  /// Orders what [child] says.
  const NameFirst({super.key, required this.child}) : _only = false;

  /// Leaves out all but the badges: round a picture whose name is beside it.
  const NameFirst.badgeOnly({super.key, required this.child}) : _only = true;

  /// What makes up the name.
  final Widget child;

  final bool _only;

  /// Whether a badge here is ordered so.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ordered>() != null;

  @override
  Widget build(BuildContext context) => _Ordered(
    child: _Order(only: _only, child: child),
  );
}

class _Ordered extends InheritedWidget {
  const _Ordered({required super.child});

  @override
  bool updateShouldNotify(_Ordered old) => false;
}

class _Order extends SingleChildRenderObjectWidget {
  const _Order({required this.only, super.child});

  final bool only;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOrder(only);
}

class _RenderOrder extends RenderProxyBox implements RawPaintsNothing {
  _RenderOrder(this._only);

  final bool _only;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.childConfigurationsDelegate = (said) {
      final result = ChildSemanticsConfigurationsResultBuilder();
      bool marks(SemanticsConfiguration one) => one.tagsChildrenWith(_badge);
      if (!_only) {
        said.where((one) => !marks(one)).forEach(result.markAsMergeUp);
      }
      said.where(marks).forEach(result.markAsMergeUp);
      return result.build();
    };
  }
}
