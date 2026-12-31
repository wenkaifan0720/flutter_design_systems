/// Deals the values of several things out, so that any two values of two of them
/// come together at least once: each window with each page, each page with each
/// language, but not every page in every window in every language.
///
/// [sizes] says how many values each thing has; a row holds one of each, by its
/// place. The same [sizes] and [turn] give the same rows, always. Another [turn]
/// puts other threes together: 34 design systems, each with a turn of its own, see
/// more of what they share than one of them does.
List<List<int>> deal(List<int> sizes, {int turn = 0}) {
  final things = sizes.length;
  // What has not come together yet: by the first thing, its value and the second.
  final open = {
    for (var a = 0; a < things; a++)
      for (var b = 0; b < things; b++)
        if (a != b)
          (a, b): [
            for (var i = 0; i < sizes[a]; i++)
              {for (var j = 0; j < sizes[b]; j++) j},
          ],
  };
  final rows = <List<int>>[];
  // Where to begin to look, another place each time and for each turn.
  var mark = 1 + turn;
  int begin(int size) {
    mark = (mark * 48271) % 0x7fffffff;
    return mark % size;
  }

  while (true) {
    // The two things with the most left begin the row.
    var most = 0, first = (0, 1);
    for (final MapEntry(:key, :value) in open.entries) {
      final left = value.fold(0, (sum, set) => sum + set.length);
      if (left > most) (most, first) = (left, key);
    }
    if (most == 0) return rows;
    final row = List<int?>.filled(things, null);
    final (a, b) = first;
    final from = begin(sizes[a]);
    for (var i = 0; i < sizes[a]; i++) {
      final at = (from + i) % sizes[a];
      if (open[first]![at].isEmpty) continue;
      final left = open[first]![at].toList();
      row[a] = at;
      row[b] = left[begin(left.length)];
      break;
    }
    // Every other thing has the value with the most that is new.
    for (var c = 0; c < things; c++) {
      if (row[c] != null) continue;
      var best = -1, value = 0;
      final from = begin(sizes[c]);
      for (var i = 0; i < sizes[c]; i++) {
        final at = (from + i) % sizes[c];
        var fresh = 0;
        for (var d = 0; d < things; d++) {
          if (row[d] case final other? when open[(c, d)]![at].contains(other)) {
            fresh++;
          }
        }
        if (fresh > best) (best, value) = (fresh, at);
      }
      row[c] = value;
    }
    for (var c = 0; c < things; c++) {
      for (var d = 0; d < things; d++) {
        if (c != d) open[(c, d)]![row[c]!].remove(row[d]);
      }
    }
    rows.add([for (final value in row) value!]);
  }
}

/// The turn of a [design] system in what is dealt out.
int turnOf(String design) =>
    design.codeUnits.fold(7, (sum, unit) => (sum * 31 + unit) % 9973);
