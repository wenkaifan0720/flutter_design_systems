import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import '../page_turn.dart';
import 'studio.dart';

/// What a page shows once the studio's work is there: until then that it is
/// being fetched, and when that failed, the way to try again.
class WhenReady extends StatelessWidget {
  const WhenReady(this.host, {super.key, required this.builder});

  final StudioHost host;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => switch (host.c.state) {
    DataState.ready => builder(context),
    DataState.error => host.kit.failed(
      context,
      title: host.w.loadError,
      help: host.w.retryHelp,
      onRetry: host.c.refresh,
    ),
    DataState.loading => host.kit.loading(context, host.w.loading),
  };
}

/// A place whose list opens pages. Beside the look's own list of rooms and
/// chats, which has the same names, the opened page stands in the place itself;
/// elsewhere it comes in over the list, or over the page it was opened from, and a
/// finger from the edge takes it out again. A talk opened on Today keeps Today under
/// it ([StudioHost.talkFrom]).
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
      final from = host.talkFrom;
      return OpensOver(
        place: this,
        navigator: navigator,
        opened: id,
        leadsBack: from == null ? null : () => host.c.place == from,
        close: close,
        route: host.kit.route,
        list: (_) => list(),
        page: (_, id) => page(id, close),
      );
    },
  );
}
