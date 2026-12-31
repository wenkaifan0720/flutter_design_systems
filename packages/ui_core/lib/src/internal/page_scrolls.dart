import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/widgets.dart';

/// The scrollables round [context], from the nearest outwards.
Iterable<ScrollableState> scrollablesRound(BuildContext context) sync* {
  for (
    var s = Scrollable.maybeOf(context);
    s != null;
    s = Scrollable.maybeOf(s.context)
  ) {
    yield s;
  }
}

/// Puts the menu of the text field in [child] away as the page round it
/// scrolls, as phones do.
///
/// On iOS the menu goes for good once a finger scrolls the page, and moves with
/// the field if the page scrolls by itself, as when the keyboard comes. On
/// Android it is there again when the page rests: Flutter's field does that if
/// a [ScrollNotificationObserver] round the page tells it. Flutter's Scaffold
/// has one, and with it this does nothing.
class PageScrolls extends StatefulWidget {
  /// Round one text field.
  const PageScrolls({super.key, required this.hideMenu, required this.child});

  /// Puts the menu away, if it is open.
  final VoidCallback hideMenu;

  /// The text field.
  final Widget child;

  @override
  State<PageScrolls> createState() => _PageScrollsState();
}

class _PageScrollsState extends State<PageScrolls> {
  final _field = GlobalKey();
  final _ends = <VoidCallback>[];
  var _tells = false;
  // What it tells the field, which goes no further up.
  ScrollNotification? _told;

  void _tell(ScrollableState around) {
    final position = around.position,
        metrics = position.copyWith(),
        context = around.notificationContext;
    if (context == null) return;
    _told = position.isScrollingNotifier.value
        ? ScrollStartNotification(metrics: metrics, context: context)
        : ScrollEndNotification(metrics: metrics, context: context);
    _told!.dispatch(_field.currentContext);
    _told = null;
  }

  void _hear(Listenable what, VoidCallback heard) {
    what.addListener(heard);
    _ends.add(() => what.removeListener(heard));
  }

  void _stop() {
    for (final end in _ends) {
      end();
    }
    _ends.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stop();
    final phone =
        ScrollNotificationObserver.maybeOf(context) == null &&
        switch (defaultTargetPlatform) {
          TargetPlatform.iOS || TargetPlatform.android => true,
          _ => false,
        };
    _tells = phone && defaultTargetPlatform == TargetPlatform.android;
    if (!phone) return;
    for (final around in scrollablesRound(context)) {
      final position = around.position;
      if (_tells) {
        _hear(position.isScrollingNotifier, () => _tell(around));
      } else {
        _hear(position, () {
          if (position.userScrollDirection != ScrollDirection.idle) {
            widget.hideMenu();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _tells
      ? NotificationListener<ScrollNotification>(
          onNotification: (it) => identical(it, _told),
          child: ScrollNotificationObserver(
            child: KeyedSubtree(key: _field, child: widget.child),
          ),
        )
      : widget.child;
}
