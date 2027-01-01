import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import '../page_turn.dart';
import 'studio.dart';
import 'timer_row.dart';

/// What a page shows once the studio's work is there: until then that it is
/// being fetched, and when that failed, the way to try again.
class WhenReady extends StatelessWidget {
  const WhenReady(
    this.host, {
    super.key,
    this.timed = false,
    required this.builder,
  });

  final StudioHost host;

  /// Whether it begins with the timer that runs ([TimerRow]), as Time does.
  final bool timed;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => switch (host.c.state) {
    DataState.ready when timed => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const TimerRow(), builder(context)],
    ),
    DataState.ready => builder(context),
    DataState.error => host.kit.failed(
      context,
      title: host.w.loadError,
      help: host.w.retryHelp,
      onRetry: host.c.refresh,
    ),
    // A page that doesn't scroll shows as much of it as there is room for.
    DataState.loading => ClipRect(
      clipper: const UpAndDown(),
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        fit: OverflowBoxFit.deferToChild,
        child: host.kit.loading(context, host.w.loading),
      ),
    ),
  };
}

/// Cuts what has more than its room at its top and foot, and leaves edges and
/// shadows whole at the sides.
class UpAndDown extends CustomClipper<Rect> {
  const UpAndDown();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-32, 0, size.width + 32, size.height);

  @override
  bool shouldReclip(UpAndDown oldClipper) => false;
}

/// A place whose list opens pages. Beside the look's own list of rooms and
/// chats, which has the same names, the opened page stands in the place itself;
/// elsewhere it comes in over the list, or over the page it was opened from, and a
/// finger from the edge takes it out again.
class PlaceThatOpens extends StatelessWidget {
  const PlaceThatOpens({
    super.key,
    required this.host,
    this.navigator,
    required this.opened,
    required this.close,
    required this.list,
    required this.page,
  });

  final StudioHost host;

  /// The key of its navigator, for a look that asks it for something.
  final GlobalKey<NavigatorState>? navigator;
  final String? Function() opened;
  final VoidCallback close;
  final Widget Function() list;
  final Widget Function(String id, VoidCallback? back) page;

  @override
  Widget build(BuildContext context) => WhatIsOpen(
    changes: host.crew,
    opened: opened,
    builder: (context, id) {
      if (host.beside) {
        return PageFocus(
          key: ValueKey(id),
          child: id == null ? list() : OpenedPage(child: page(id, null)),
        );
      }
      return OpensOver(
        place: this,
        navigator: navigator,
        opened: id,
        close: close,
        route: host.kit.route,
        listRoute: host.kit.listRoute,
        list: (_) => list(),
        page: (_, id) => page(id, close),
      );
    },
  );
}
