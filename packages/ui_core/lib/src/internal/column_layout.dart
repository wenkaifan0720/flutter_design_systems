// The widths, the order and the places of a table's columns, for everything
// whose columns people make wider, move and hide.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../table_columns.dart' show RawTableColumn, RawTableLayout;

extension on RawTableColumn {
  double within(double width) => width.clamp(minWidth, maxWidth);
}

/// Where the columns are now. The lines listen, and are laid out anew when it
/// changes.
class ColumnLayout extends ChangeNotifier {
  /// The [columns] with the layout that people gave them.
  ColumnLayout(
    this.columns,
    this._layout, {
    this.zones = const [],
    this.gives = const [],
  }) {
    assert(_named(columns));
    _resolve();
  }

  static bool _named(List<RawTableColumn> columns) {
    assert(
      {for (final column in columns) column.id}.length == columns.length,
      'Two columns of a table have the same id.',
    );
    return true;
  }

  /// The columns, in the order of the app.
  List<RawTableColumn> columns;
  RawTableLayout _layout;
  double _room = 0;

  /// Where each of the [columns] belongs: below 0 before the others, and above 0
  /// after them. No column leaves its zone. Without them all are one.
  List<int> zones;

  /// See [zones].
  int zoneOf(int i) => zones.isEmpty ? 0 : zones[i];

  /// How much narrower each of the [columns] may be than the app says, where all
  /// fit then. Without them none is.
  List<double> gives;

  /// All columns in their order, the hidden ones too. A column is its place in
  /// [columns].
  List<int> all = const [];

  /// Those that don't show.
  final hidden = ValueNotifier<Set<int>>(const {});

  /// The columns as they show.
  final orders = ValueNotifier<List<int>>(const []);

  /// See [orders].
  List<int> get order => orders.value;

  /// See [orders].
  set order(List<int> value) {
    if (!listEquals(value, orders.value)) orders.value = value;
  }

  /// The width of each column, and where it starts, by its place in [columns].
  List<double> widths = const [], starts = const [];

  /// How wide all that show are together.
  double total = 0;

  /// How the column that is moved looks. The lines hear of this and of what
  /// follows from [moves], and only paint.
  HeldLook look = (behind: null, opacity: 1, offset: Offset.zero);

  /// How far a column is from where it starts, while it is moved or on its way.
  final shifts = <int, double>{};

  /// The column that is moved, or on its way after that.
  int? held;

  /// How much of its [look] the held column has.
  double strength = 0;

  /// Tells of [shifts], [held] and [strength].
  final moves = _Moves();

  /// Tells [moves].
  void moved() => moves.tell();

  /// Where each column is now.
  Map<int, double> get places => {
    for (final i in order) i: starts[i] + (shifts[i] ?? 0),
  };

  /// Whether nothing differs from [layout], such as after a press that moved
  /// nothing.
  bool settled(RawTableLayout layout) {
    final other = ColumnLayout(columns, layout, zones: zones, gives: gives)
      ..room(_room);
    final same =
        listEquals(other.all, all) &&
        setEquals(other.hidden.value, hidden.value) &&
        listEquals(other.widths, widths);
    other.dispose();
    return same;
  }

  @override
  void dispose() {
    hidden.dispose();
    orders.dispose();
    moves.dispose();
    super.dispose();
  }

  /// What says how wide a cell of a column would like to be, for each line that
  /// is built.
  final wants = <double Function(int column)>{};

  /// The layout as it is.
  RawTableLayout get now => RawTableLayout(
    order: [for (final i in all) columns[i].id],
    // A hidden one is as wide as it was when it comes back.
    widths: {
      for (final (i, RawTableColumn(:id)) in columns.indexed)
        id: ?hidden.value.contains(i) ? _layout.widths[id] : widths[i],
    },
    room: _room,
    shown: _layout.shown,
  );

  /// Until people change a width or a place, the columns go on sharing the room
  /// by themselves.
  RawTableLayout get told => _layout.widths.isEmpty ? _layout : now;

  /// Shows the columns [which], or hides them.
  void show(Iterable<int> which, {required bool on}) {
    _layout = which.fold(
      told,
      (layout, i) => layout.withColumn(columns[i].id, shown: on),
    );
    _resolve();
    notifyListeners();
  }

  /// Takes other columns and another layout; null keeps the one that is.
  void set(
    List<RawTableColumn> columns,
    RawTableLayout? layout, {
    List<int> zones = const [],
    List<double> gives = const [],
  }) {
    final same =
        listEquals(columns, this.columns) &&
        listEquals(zones, this.zones) &&
        listEquals(gives, this.gives);
    if (same && (layout == null || layout == _layout)) return;
    assert(_named(columns));
    final before = (order, widths, hidden.value);
    // Columns that change while one is dragged keep the widths they have.
    _layout = layout ?? now;
    this.columns = columns;
    this.zones = zones;
    this.gives = gives;
    _resolve();
    if (!same ||
        !listEquals(order, before.$1) ||
        !listEquals(widths, before.$2) ||
        !setEquals(hidden.value, before.$3)) {
      notifyListeners();
    }
  }

  /// Takes the room that there is, told while the table is laid out and before
  /// its lines are.
  void room(double value) {
    if (value == _room) return;
    _room = value;
    _resolve();
  }

  /// Makes the column [i] as wide as its limits let it.
  void size(int i, double width) {
    final to = columns[i].within(width);
    if (to == widths[i]) return;
    widths[i] = to;
    _layout = now;
    _place();
    notifyListeners();
  }

  /// Gives those that show another [order].
  void arrange(List<int> order) {
    // The hidden ones keep their places between the others.
    final shown = order.iterator;
    all = [
      for (final i in all)
        hidden.value.contains(i) ? i : (shown..moveNext()).current,
    ];
    _layout = now;
    _place();
    notifyListeners();
  }

  /// The width of the widest cell of the column among the lines that are built.
  double fitting(int i) =>
      wants.fold(0, (most, wanted) => math.max(most, wanted(i)));

  void _resolve() {
    final known = _layout.widths, room = _layout.room;
    final away = {
      for (final (i, column) in columns.indexed)
        if (!(_layout.shown[column.id] ?? !column.startsHidden)) i,
    };
    // Check boxes alone wouldn't say which row was which.
    if (away.isNotEmpty) {
      final named = columns.asMap().keys.where((i) => columns[i].label != '');
      if (named.isEmpty) {
        if (away.length == columns.length) away.remove(0);
      } else if (named.every(away.contains)) {
        away.remove(named.first);
      }
    }
    if (!setEquals(away, hidden.value)) hidden.value = away;
    final there = [
      for (var i = 0; i < columns.length; i++)
        if (!away.contains(i)) i,
    ];
    double? wide(int i) {
      final RawTableColumn(:id, :width, :resizable) = columns[i];
      return resizable ? known[id] ?? width : width ?? known[id];
    }

    // Those that people showed for the first time, among others that have their widths.
    final fresh = {
      if (known.isNotEmpty)
        for (final i in there)
          if (!known.containsKey(columns[i].id) &&
              (_layout.shown[columns[i].id] ?? false))
            i,
    };
    widths = [
      for (final (i, column) in columns.indexed)
        switch (wide(i) ?? (fresh.contains(i) ? 100 : null)) {
          null => 0,
          final width => column.within(width),
        },
    ];
    final open = [
      for (final i in there)
        if (wide(i) == null && !fresh.contains(i)) i,
    ];
    double sum(Iterable<int> of) => of.fold(0, (sum, i) => sum + widths[i]);
    final taken = sum(there);
    // As wide as the layout says they were, before their limits.
    final said = there.fold<double>(
      0,
      (sum, i) =>
          fresh.contains(i) ? sum : sum + (known[columns[i].id] ?? widths[i]),
    );
    if (open.isNotEmpty) {
      // A new one beside others that have their widths isn't squeezed in between them.
      final least = known.isEmpty ? 0.0 : 100.0 * open.length;
      _share(open, math.max(_room - taken, least));
    } else if (room != null && (said - room).abs() < .5) {
      final sizable = [
        for (final i in there)
          if (columns[i].resizable && !fresh.contains(i)) i,
      ];
      _share(sizable, _room - taken + sum(sizable));
    }
    if (known.isEmpty && gives.isNotEmpty) {
      final spare = {
        for (final i in there)
          i: math.min(gives[i], widths[i] - columns[i].minWidth),
      };
      final most = spare.values.fold<double>(0, (sum, one) => sum + one),
          over = sum(there) - _room;
      if (over > 0 && over <= most) {
        spare.forEach((i, one) => widths[i] -= over * one / most);
      }
    }
    _place();
  }

  // Makes the columns [among] [room] wide together, each by the same more or less, as far as its limits let it.
  void _share(List<int> among, double room) {
    var open = among, left = room;
    while (open.isNotEmpty) {
      final from = open.fold<double>(0, (sum, i) => sum + widths[i]),
          each = (left - from) / open.length;
      final to = {for (final i in open) i: columns[i].within(widths[i] + each)};
      // What the limits add or take away in all: those who stop there keep that, and the rest share anew.
      final over =
          to.values.fold<double>(0, (sum, width) => sum + width) - left;
      final next = <int>[];
      for (final MapEntry(key: i, value: width) in to.entries) {
        final own = width - widths[i] - each;
        if (over.abs() < .01 || own * over > 0) {
          widths[i] = width;
          left -= width;
        } else {
          next.add(i);
        }
      }
      open = next;
    }
  }

  void _place() {
    final at = {for (var i = 0; i < columns.length; i++) columns[i].id: i};
    final to = [
      for (final id in {..._layout.order}) ?at[id],
    ];
    // One the layout doesn't know stands after the one the app gives before it.
    for (var i = 0; i < columns.length; i++) {
      if (!to.contains(i)) {
        to.insert(i == 0 ? 0 : to.indexOf(i - 1) + 1, i);
      }
    }
    all = zones.isEmpty
        ? to
        : [
            for (final side in const [-1, 0, 1])
              for (final i in to)
                if (zoneOf(i).sign == side) i,
          ];
    order = [
      for (final i in all)
        if (!hidden.value.contains(i)) i,
    ];
    starts = List.filled(columns.length, 0);
    total = 0;
    for (final i in order) {
      starts[i] = total;
      total += widths[i];
    }
  }
}

/// How a held column looks.
typedef HeldLook = ({Decoration? behind, double opacity, Offset offset});

/// Paints a held column.
extension HeldLookPaint on HeldLook {
  /// For a layer of it, with [strength] of the way from its place in the table.
  Paint paintAt(double strength) => Paint()
    ..color = Color.from(
      alpha: 1 - (1 - opacity) * strength,
      red: 0,
      green: 0,
      blue: 0,
    );
}

/// Paints a decoration, for as long as it is the same with one painter.
class HeldGround {
  /// Calls [changed] when the decoration has to be painted anew.
  HeldGround(this.changed);

  /// See [HeldGround.new].
  final VoidCallback changed;
  BoxPainter? _painter;
  Decoration? _of;

  /// Paints the decoration [of] in [box].
  void paint(Canvas canvas, Decoration of, Rect box, TextDirection way) {
    if (of != _of) {
      _painter?.dispose();
      _painter = (_of = of).createBoxPainter(changed);
    }
    _painter!.paint(
      canvas,
      box.topLeft,
      ImageConfiguration(size: box.size, textDirection: way),
    );
  }

  /// Lets the painter go.
  void dispose() => _painter?.dispose();
}

class _Moves extends ChangeNotifier {
  void tell() => notifyListeners();
}
