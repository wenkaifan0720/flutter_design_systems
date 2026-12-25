import 'package:flutter/widgets.dart';

import 'app.dart';

/// A page for a router's or a [Navigator.pages] list, which comes and goes as a [GlassPageRoute] does.
///
/// ```dart
/// GoRoute(path: '/settings', pageBuilder: (context, state) => GlassPage(key: state.pageKey, child: const SettingsPage()))
/// ```
class GlassPage<T> extends Page<T> {
  /// Creates it.
  const GlassPage({
    required this.child,
    this.from,
    this.maintainState = true,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    super.canPop,
    super.onPopInvoked,
  });

  /// What is on it.
  final Widget child;

  /// What on the page before it this one grows out of; see [GlassPageRoute.from].
  final Key? from;

  /// Whether it keeps its state while another page covers it.
  final bool maintainState;

  /// Whether it is a full-screen dialog; see [PageRoute.fullscreenDialog].
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) => _GlassPageRoute<T>(this);
}

// Reads the page as it is now, so that one put in its place under the same key shows.
class _GlassPageRoute<T> extends GlassPageRoute<T> {
  _GlassPageRoute(GlassPage<T> page)
    : super(settings: page, builder: (_) => page.child);

  GlassPage<T> get _page => settings as GlassPage<T>;

  @override
  WidgetBuilder get builder =>
      (_) => _page.child;

  @override
  Key? get from => _page.from;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;
}
