/// Glyphs by role: the back arrow, the close cross, a chevron, a check. A
/// design system's theme holds a [RawGlyphs] set; its parts draw each glyph
/// by role ([RawGlyphs.build]), so an app swaps the whole set, or a few
/// roles, without touching a part.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A glyph's role: what it says (back, close, a check), not how it looks.
///
/// Roles are open: the ones here are what parts share; a design system adds
/// its own (`static const lamp = RawGlyph('appliance.lamp')`). A role is one
/// const, equal only to itself, so const maps of roles compile.
///
/// ```dart
/// const RawGlyph('appliance.lamp')
/// ```
///
/// {@category Styles & themes}
@immutable
final class RawGlyph {
  /// A role named [name]; [directional] when it points along the reading
  /// direction, and so mirrors right to left.
  const RawGlyph(this.name, {this.directional = false});

  /// Its name, for diagnostics and a missing role's message.
  final String name;

  /// Whether it points along the reading direction (back, forward, a
  /// chevron to the start or end): [RawGlyphs.build] mirrors it right to
  /// left. Drawn as it reads left to right.
  final bool directional;

  /// Back: an arrow to the start.
  static const back = RawGlyph('back', directional: true);

  /// Forward: an arrow to the end.
  static const forward = RawGlyph('forward', directional: true);

  /// Close: a cross.
  static const close = RawGlyph('close');

  /// A menu: three lines.
  static const menu = RawGlyph('menu');

  /// More actions: an ellipsis.
  static const more = RawGlyph('more');

  /// Expand: a chevron down.
  static const expand = RawGlyph('expand');

  /// Collapse: a chevron up.
  static const collapse = RawGlyph('collapse');

  /// A dropdown's arrow.
  static const dropdown = RawGlyph('dropdown');

  /// A chevron to the start (a previous page, a month back).
  static const chevronStart = RawGlyph('chevronStart', directional: true);

  /// A chevron to the end (a row that opens, a month on).
  static const chevronEnd = RawGlyph('chevronEnd', directional: true);

  /// A check mark.
  static const check = RawGlyph('check');

  /// A checkbox's mixed state: a dash.
  static const indeterminate = RawGlyph('indeterminate');

  /// Search: a magnifier.
  static const search = RawGlyph('search');

  /// Clear a field.
  static const clear = RawGlyph('clear');

  /// A date's calendar.
  static const calendar = RawGlyph('calendar');

  /// A time's clock.
  static const clock = RawGlyph('clock');

  /// Show a hidden password.
  static const reveal = RawGlyph('reveal');

  /// Hide a shown password.
  static const conceal = RawGlyph('conceal');

  /// A column sorted up.
  static const sortAscending = RawGlyph('sortAscending');

  /// A column sorted down.
  static const sortDescending = RawGlyph('sortDescending');

  /// A column that sorts, not sorted yet.
  static const sortable = RawGlyph('sortable');

  /// A row's grip, to drag it.
  static const dragHandle = RawGlyph('dragHandle');

  /// Add: a plus.
  static const add = RawGlyph('add');

  /// Remove: a minus.
  static const remove = RawGlyph('remove');

  /// Upload a file.
  static const upload = RawGlyph('upload');

  /// Busy: work under way.
  static const busy = RawGlyph('busy');

  /// Information.
  static const info = RawGlyph('info');

  /// Success.
  static const success = RawGlyph('success');

  /// A warning.
  static const warning = RawGlyph('warning');

  /// An error.
  static const error = RawGlyph('error');

  /// The roles parts share, in the order above: what a design system's full
  /// set draws.
  static const List<RawGlyph> values = [
    back,
    forward,
    close,
    menu,
    more,
    expand,
    collapse,
    dropdown,
    chevronStart,
    chevronEnd,
    check,
    indeterminate,
    search,
    clear,
    calendar,
    clock,
    reveal,
    conceal,
    sortAscending,
    sortDescending,
    sortable,
    dragHandle,
    add,
    remove,
    upload,
    busy,
    info,
    success,
    warning,
    error,
  ];

  @override
  String toString() => 'RawGlyph($name)';
}

// A role drawn as characters ([RawGlyphs.text]).
@immutable
class _TextGlyph {
  const _TextGlyph(this.text, this.style);

  final String text;
  final TextStyle? style;

  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    var size = icon.size ?? 24;
    if (icon.applyTextScaling ?? false) {
      size = MediaQuery.textScalerOf(context).scale(size);
    }
    var color = icon.color ?? const Color(0xFF000000);
    final opacity = icon.opacity ?? 1;
    if (opacity != 1) color = color.withValues(alpha: color.a * opacity);
    final own = style ?? const TextStyle();
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          textScaler: TextScaler.noScaling,
          style: own.copyWith(
            color: own.color ?? color,
            fontSize: own.fontSize ?? size,
            height: own.height ?? 1,
          ),
        ),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _TextGlyph && other.text == text && other.style == style;

  @override
  int get hashCode => Object.hash(text, style);

  @override
  String toString() => "'$text'";
}

/// A design system's glyphs, by role: what its parts draw for back, close, a
/// chevron.
///
/// Each glyph is drawn in the [IconTheme]'s size and colour, as an [Icon]
/// is, and left out of the semantics tree: a part says what it does in a
/// label. A [RawGlyph.directional] role is drawn as it reads left to right
/// and mirrored right to left. A role the set lacks asserts in a debug build
/// and draws an empty box of the icon size in release.
///
/// A design system's theme holds its set; an app swaps roles with [merge]
/// (`theme.glyphs.merge(RawGlyphs.icons({RawGlyph.close: myClose}))`). A
/// design system's own set may extend this class and add roles of its own.
///
/// ```dart
/// RawGlyphs({RawGlyph.close: (context) => const Text('×')})
///     .merge(RawGlyphs.text(const {RawGlyph.check: '✓'}))
/// ```
///
/// {@category Styles & themes}
@immutable
class RawGlyphs with Diagnosticable {
  /// Glyphs drawn by [builders], one a role.
  const RawGlyphs([Map<RawGlyph, WidgetBuilder> builders = const {}])
    : _drawn = builders;

  /// Glyphs drawn from an icon font: each role an [Icon] of its [IconData].
  ///
  /// ```dart
  /// const RawGlyphs.icons({
  ///   RawGlyph.close: IconData(0xe16a, fontFamily: 'MaterialIcons'),
  /// })
  /// ```
  const RawGlyphs.icons(Map<RawGlyph, IconData> icons) : _drawn = icons;

  /// Glyphs drawn as characters (a terminal's `>` and `x`): each role its
  /// text, at the icon size in the icon colour, in [style] (its family and
  /// weight; a size or colour given there wins), centred in a square of the
  /// icon size. A directional role's text is laid out left to right and the
  /// set mirrors it, so a bracket the text engine would mirror flips once.
  ///
  /// ```dart
  /// RawGlyphs.text(const {
  ///   RawGlyph.close: 'x',
  ///   RawGlyph.chevronEnd: '>',
  /// }, style: const TextStyle(fontFamily: 'monospace'))
  /// ```
  factory RawGlyphs.text(Map<RawGlyph, String> glyphs, {TextStyle? style}) =>
      RawGlyphs._({
        for (final MapEntry(:key, :value) in glyphs.entries)
          key: _TextGlyph(value, style),
      });

  const RawGlyphs._(this._drawn);

  /// The empty set.
  static const RawGlyphs empty = RawGlyphs();

  // A role's builder (WidgetBuilder), icon (IconData) or characters
  // (_TextGlyph).
  final Map<RawGlyph, Object> _drawn;

  /// The roles it draws.
  Iterable<RawGlyph> get roles => _drawn.keys;

  /// Whether it draws [glyph].
  bool has(RawGlyph glyph) => _drawn.containsKey(glyph);

  /// [glyph], drawn in the [IconTheme]'s size and colour, left out of the
  /// semantics tree, and mirrored right to left when it is directional.
  ///
  /// The glyph is built where the returned widget is placed, under a
  /// [Builder] of its own, as an [Icon] reads its theme where it stands: an
  /// `IconTheme.merge` or a [Directionality] between [context] and the
  /// glyph reaches it, and a builder role is handed the [Builder]'s context.
  Widget build(BuildContext context, RawGlyph glyph) {
    final drawn = _drawn[glyph];
    assert(
      drawn != null,
      'This RawGlyphs has no ${glyph.name} glyph. Give the role a builder '
      '(RawGlyphs({RawGlyph.${glyph.name}: ...})) and merge it into the '
      "look's set.",
    );
    return Builder(
      builder: (context) {
        final rtl =
            glyph.directional &&
            Directionality.maybeOf(context) == TextDirection.rtl;
        Widget child = switch (drawn) {
          // The mirror is the set's: an icon that mirrors on its own is
          // drawn left to right here, so it flips once.
          final IconData icon when glyph.directional => Directionality(
            textDirection: TextDirection.ltr,
            child: Icon(icon),
          ),
          final IconData icon => Icon(icon),
          final _TextGlyph text => Directionality(
            textDirection: TextDirection.ltr,
            child: text.build(context),
          ),
          final WidgetBuilder builder => builder(context),
          _ => SizedBox.square(dimension: IconTheme.of(context).size ?? 24),
        };
        if (rtl) child = Transform.flip(flipX: true, child: child);
        return ExcludeSemantics(child: child);
      },
    );
  }

  /// This set with [other]'s roles over it: `theme.glyphs.merge(app's)`.
  RawGlyphs merge(RawGlyphs? other) {
    if (other == null || other._drawn.isEmpty) return this;
    if (_drawn.isEmpty) return other;
    return RawGlyphs._({..._drawn, ...other._drawn});
  }

  /// [a] before half way, [b] from there: a glyph does not blend.
  static RawGlyphs lerp(RawGlyphs a, RawGlyphs b, double t) => t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawGlyphs &&
          other.runtimeType == runtimeType &&
          mapEquals(other._drawn, _drawn);

  @override
  int get hashCode => Object.hashAllUnordered(
    _drawn.entries.map((e) => Object.hash(e.key, e.value)),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<String>('roles', _drawn.keys.map((g) => g.name)),
    );
  }
}
