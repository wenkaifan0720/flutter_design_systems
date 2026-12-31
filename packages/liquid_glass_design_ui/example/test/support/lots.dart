import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

// Room kept at the top and the foot of the screen round a part being read.
const _margin = 16.0;

/// The catalogue's parts by name, each with its element. Looked up once: a search goes through the whole page.
Map<String, Element> catalogueParts() {
  final parts = <String, Element>{};
  for (final e
      in find
          .byWidgetPredicate(
            (w) => w.key is ValueKey<(String, String)>,
            skipOffstage: false,
          )
          .evaluate()) {
    if ((e.widget.key! as ValueKey<(String, String)>).value case (
      'part',
      final name,
    )) {
      expect(parts, isNot(contains(name)), reason: '$name is there twice');
      parts[name] = e;
    }
  }
  return parts;
}

/// Finds an element that is known, without a search through the whole page.
class TheVery extends Finder {
  /// Finds [element].
  TheVery(this.element);

  /// The element.
  final Element element;

  @override
  Iterable<Element> get allCandidates => [element];

  @override
  Iterable<Element> findInCandidates(Iterable<Element> candidates) =>
      candidates;

  @override
  String get description => '${element.widget}';
}

Rect _rectOf(Element e) {
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Brings the [parts] of the catalogue into view on a screen of [size], as many at a time as it holds whole, and hands each lot to [look]. A
/// part taller than the screen comes alone, in steps of half a screen from its top to its foot, so that each of its controls is wholly in view
/// at one of them.
Future<void> lookAtLots(
  WidgetTester t,
  Map<String, Element> parts,
  Size size,
  Future<void> Function(Map<String, Element> lot) look,
) async {
  final left = {...parts}, room = size.height - 2 * _margin;
  final page = Scrollable.of(parts.values.first).position;
  Future<void> go(double by) async {
    page.jumpTo(
      (page.pixels + by).clamp(page.minScrollExtent, page.maxScrollExtent),
    );
    await t.pump(const Duration(milliseconds: 600));
  }

  while (left.isNotEmpty) {
    final next = left.entries.reduce(
      (a, b) => _rectOf(a.value).top <= _rectOf(b.value).top ? a : b,
    );
    await go(_rectOf(next.value).top - _margin);
    final high = _rectOf(next.value).height;
    if (high > room) {
      var at = 0.0;
      for (final y in [
        for (var y = 0.0; y < high - room; y += room / 2) y,
        high - room,
      ]) {
        if (y != at) await go(y - at);
        at = y;
        await look({next.key: next.value});
      }
      left.remove(next.key);
      continue;
    }
    // The first and the last on the page may come closer to its ends.
    final top = page.pixels <= page.minScrollExtent ? 0.0 : _margin - 1,
        foot = page.pixels >= page.maxScrollExtent ? 0.0 : _margin - 1;
    final lot = {
      for (final MapEntry(key: part, value: e) in left.entries)
        if (_rectOf(e) case final r
            when r.top >= top && r.bottom <= size.height - foot)
          part: e,
    };
    expect(
      lot,
      contains(next.key),
      reason: '${next.key} at ${_rectOf(next.value)}',
    );
    await look(lot);
    lot.keys.forEach(left.remove);
  }
}

/// What [check] finds in each part of [lot], which is in view.
///
/// The parts stand in rows, and a row is asked first: what a check finds in a part it finds in the row as well, for one picture of the screen.
/// Only where it finds something are the parts asked, those that [asks] picks for it.
Future<Map<String, List<String>>> findIn(
  WidgetTester t,
  DesignCheck check,
  Map<String, Element> lot, {
  bool Function(String part, List<String> problems)? asks,
}) async {
  final rows = <Element, List<String>>{};
  for (final MapEntry(key: part, value: element) in lot.entries) {
    element.visitAncestorElements((e) {
      if (e.widget is! Row) return true;
      (rows[e] ??= []).add(part);
      return false;
    });
  }
  Future<List<String>> ask(Element at) async =>
      (await check.checkOn(t, at: TheVery(at))).problems;
  final found = <String, List<String>>{};
  for (final MapEntry(key: row, value: parts) in rows.entries) {
    final all = parts.length > 1 ? await ask(row) : null;
    if (all != null && all.isEmpty) continue;
    for (final part in parts) {
      if (all != null && asks != null && !asks(part, all)) continue;
      found[part] = await ask(lot[part]!);
    }
  }
  return found;
}
