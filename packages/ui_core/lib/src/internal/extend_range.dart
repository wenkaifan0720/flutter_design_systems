/// What is selected once the range that starts at [anchor] ends at [to].
///
/// The range takes the place of the one that ended at [lead], so that going
/// back takes away again what was added. Rows selected outside the range stay.
/// Null when [anchor] or [to] isn't in [order].
Set<K>? extendRange<K>(
  List<K> order,
  Set<K> selected, {
  required K anchor,
  required K? lead,
  required K to,
}) {
  final start = order.indexOf(anchor), end = order.indexOf(to);
  if (start < 0 || end < 0) return null;
  Iterable<K> range(int end) => start < end
      ? order.getRange(start, end + 1)
      : order.getRange(end, start + 1);
  final before = lead == null ? -1 : order.indexOf(lead);
  return {
    ...before < 0 ? selected : selected.difference(range(before).toSet()),
    ...range(end),
  };
}
