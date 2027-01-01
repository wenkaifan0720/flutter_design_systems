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
  const DrawnChoice(this.before, {required bool this.adds});

  /// A drag that turns over each thing it covers: what was chosen [before] it
  /// takes out, and the rest it chooses.
  const DrawnChoice.turning(this.before) : adds = null;

  /// What was chosen as the drag began.
  final Set<K> before;

  /// Whether it chooses what it covers or takes it out; null when it turns each
  /// thing over.
  final bool? adds;

  /// What is chosen while the drag covers [covered].
  Set<K> over(Iterable<K> covered) => switch (adds) {
    true => {...before, ...covered},
    false => before.difference({...covered}),
    null => {
      ...before.difference({...covered}),
      ...covered.where((thing) => !before.contains(thing)),
    },
  };
}

/// All of [order] from [a] to [b], whichever comes first; null when one of them
/// isn't in it.
Iterable<K>? allBetween<K>(List<K> order, K a, K b) {
  final from = order.indexOf(a), to = order.indexOf(b);
  if (from < 0 || to < 0) return null;
  return order.getRange(math.min(from, to), math.max(from, to) + 1);
}
