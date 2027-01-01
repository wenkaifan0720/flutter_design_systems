/// Closes the route of a dialog or a sheet ([rawCloseRoute]).
library;

import 'package:flutter/widgets.dart';

import 'internal/route_requests.dart';
import 'open_request.dart';

/// Closes the dialog or the sheet around [context], for a close button in it.
/// Returns whether it was asked, as `Navigator.maybePop` does.
///
/// A `Navigator.maybePop` in its place is a step back, such as in a
/// `RawWizard`. On a page this is one too.
///
/// ```dart
/// RawButton(
///   onPressed: () => rawCloseRoute(context),
///   builder: (context, states, _) => const Text('Close'),
/// )
/// ```
///
/// {@category Overlays & routes}
Future<bool> rawCloseRoute(BuildContext context) {
  final route = ModalRoute.of(context);
  return route is RawRouteCloseRequests<Object?>
      ? route.requestClose(RawOpenChangeReason.close)
      : Navigator.of(context).maybePop();
}
