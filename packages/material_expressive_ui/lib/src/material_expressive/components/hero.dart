/// Scopes and shapes for a page’s prominent action or illustration.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// One hero moment: an optional grouping round the one place on a page that
/// spends the app's expression — the primary action's L/XL button, a shaped
/// hero image, the FAB menu. Material's guidance is one moment per page and
/// no more per app than the theme's [ExpressiveExpression] allows; that is
/// advice for the app's design, not a check: a hero part draws the same in a
/// moment or out of one, and moments may nest. A page's moments are counted
/// on its route ([countOn]) for an app's own lint.
class ExpressiveHeroMoment extends StatefulWidget {
  /// A hero scope around [child].
  const ExpressiveHeroMoment({required this.child, this.label, super.key});

  /// The hero moment.
  final Widget child;

  /// What the moment is, for the budget's report (`primary action`,
  /// `cover art`); optional.
  final String? label;

  /// The hero scope above [context], or null outside any.
  static ExpressiveHeroMomentScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ExpressiveHeroMomentScope>();

  /// Whether [context] is inside a hero moment.
  static bool isInside(BuildContext context) => maybeOf(context) != null;

  static final Expando<List<_HeroEntry>> _heroesByRoute =
      Expando<List<_HeroEntry>>('ExpressiveHeroMoment');

  static final List<_HeroEntry> _unrouted = <_HeroEntry>[];

  /// How many hero moments are mounted on [route] now (every
  /// [ExpressiveHeroMoment] below it, on screen or not): the per-page count the
  /// budget's gallery lint and tests read. A null [route] counts the heroes
  /// mounted outside any route.
  static int countOn(Route<Object?>? route) =>
      route == null ? _unrouted.length : (_heroesByRoute[route]?.length ?? 0);

  /// The labels of the hero moments mounted on [route] (null for unlabelled
  /// ones), in mount order.
  static List<String?> labelsOn(Route<Object?>? route) =>
      <_HeroEntry>[...?(route == null ? _unrouted : _heroesByRoute[route])]
          .map((entry) => entry.label)
          .toList(growable: false);

  /// How many hero moments are mounted on the page (route) that holds
  /// [context].
  static int countOnPageOf(BuildContext context) =>
      countOn(ModalRoute.of(context));

  @override
  State<ExpressiveHeroMoment> createState() => _ExpressiveHeroMomentState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label, defaultValue: null));
  }
}

class _ExpressiveHeroMomentState extends State<ExpressiveHeroMoment> {
  Route<Object?>? _route;
  bool _counted = false;
  late final _HeroEntry _entry = _HeroEntry(widget.label);

  List<_HeroEntry> _listFor(Route<Object?>? route) => route == null
      ? ExpressiveHeroMoment._unrouted
      : (ExpressiveHeroMoment._heroesByRoute[route] ??= <_HeroEntry>[]);

  @override
  void didUpdateWidget(ExpressiveHeroMoment oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry.label = widget.label;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (_counted && route == _route) return;
    _uncount();
    _route = route;
    _listFor(route).add(_entry);
    _counted = true;
  }

  void _uncount() {
    if (!_counted) return;
    _listFor(_route).remove(_entry);
    _counted = false;
  }

  @override
  void dispose() {
    _uncount();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ExpressiveHeroMomentScope._(label: widget.label, child: widget.child);
}

/// The mounted scope of one [ExpressiveHeroMoment]: what a hero widget finds
/// above it.
class ExpressiveHeroMomentScope extends InheritedWidget {
  const ExpressiveHeroMomentScope._({
    required this.label,
    required super.child,
  });

  /// The moment's label, if its [ExpressiveHeroMoment] gave one.
  final String? label;

  @override
  bool updateShouldNotify(ExpressiveHeroMomentScope oldWidget) =>
      label != oldWidget.label;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label, defaultValue: null));
  }
}

/// One mounted hero moment, as its route's count holds it.
class _HeroEntry {
  _HeroEntry(this.label);

  String? label;
}
