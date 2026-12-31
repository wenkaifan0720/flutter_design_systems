/// What a drag over the rows of a list chooses, and how the list scrolls on
/// while the drag is near one of its ends. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// What is chosen while a drag goes over things.
///
/// Every step is counted from what was chosen before, so that a drag that turns
/// back gives each thing back as it was.
@immutable
class DrawnChoice<K> {
  /// A drag that begins with [before] chosen. With [adds] it chooses what it
  /// covers, else it takes it out.
  const DrawnChoice(this.before, {required this.adds});

  /// What was chosen as the drag began.
  final Set<K> before;

  /// Whether it chooses what it covers.
  final bool adds;

  /// What is chosen while the drag covers [covered].
  Set<K> over(Iterable<K> covered) =>
      adds ? {...before, ...covered} : before.difference({...covered});
}

/// All of [order] from [a] to [b], whichever comes first; null when one of them
/// isn't in it.
Iterable<K>? allBetween<K>(List<K> order, K a, K b) {
  final from = order.indexOf(a), to = order.indexOf(b);
  if (from < 0 || to < 0) return null;
  return order.getRange(math.min(from, to), math.max(from, to) + 1);
}
