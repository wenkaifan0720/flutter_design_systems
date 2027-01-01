/// What a screen reader hears of a [RawAutocomplete] that shows more than what
/// was found, such as that it searches. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'announce.dart';

/// Keeps [RawAutocomplete]'s own "Search results found" back while [isQuiet].
/// It says so of any row, also of one that tells of a search or its failure.
class ListWords extends StatelessWidget {
  /// Goes round the [RawAutocomplete].
  const ListWords({super.key, required this.isQuiet, required this.child});

  /// Round what one of its builders returns, which may announce as before.
  static Widget inside(Widget child) => _Inside(child: child);

  /// Whether a [FoundWords] speaks in its place.
  final bool isQuiet;

  /// The [RawAutocomplete].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    if (media == null) return child;
    return _Outside(
      media: media,
      child: MediaQuery(
        data: isQuiet ? media.copyWith(supportsAnnounce: false) : media,
        child: child,
      ),
    );
  }
}

class _Outside extends InheritedWidget {
  const _Outside({required this.media, required super.child});

  final MediaQueryData media;

  @override
  bool updateShouldNotify(_Outside old) => media != old.media;
}

class _Inside extends StatelessWidget {
  const _Inside({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outside = context.dependOnInheritedWidgetOfExactType<_Outside>();
    return outside == null
        ? child
        : MediaQuery(data: outside.media, child: child);
  }
}

/// Announces that a search has found something, or nothing, where that is new.
class FoundWords {
  bool _any = false;

  /// Takes what the search has come to. An empty list that [saysNone] has a
  /// text of its own for it.
  void told(BuildContext context, {required bool any, bool saysNone = false}) {
    if (any == _any) return;
    _any = any;
    if (!any && saysNone) return;
    if (!(MediaQuery.maybeSupportsAnnounceOf(context) ?? false)) return;
    final words = WidgetsLocalizations.of(context);
    rawAnnounce(context, any ? words.searchResultsFound : words.noResultsFound);
  }

  /// Takes that the search has failed, which is said elsewhere.
  void failed() => _any = false;
}
