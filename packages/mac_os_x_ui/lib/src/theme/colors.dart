import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../parts/card.dart';
import '../parts/disclosure.dart';
import '../parts/tooltip.dart';

/// The colours that aren't part of a gel.
///
/// {@category Theme}
@immutable
class MacOsXColors with Diagnosticable {
  /// Colours with every value given.
  const MacOsXColors({
    required this.brightness,
    required this.text,
    required this.secondaryText,
    required this.ground,
    required this.page,
    required this.bar,
    required this.barLine,
    required this.toolbar,
    required this.toolbarLine,
    required this.menu,
    required this.field,
    required this.selection,
    required this.highlight,
    required this.onHighlight,
    required this.separator,
    required this.disclosure,
    required this.disclosurePressed,
    required this.tooltip,
    required this.onTooltip,
    required this.focus,
    required this.error,
    required this.done,
    required this.link,
    required this.rowLine,
  });

  /// This package's own colours in light mode.
  const MacOsXColors.light()
    : this(
        brightness: Brightness.light,
        text: const Color(0xFF000000),
        secondaryText: const Color(0xFF4F4F4F),
        ground: const [
          Color(0xFFFFFFFF),
          Color(0xFFEFEFEF),
          Color(0xFFE7E7E7),
          Color(0xFFEFEFEF),
        ],
        page: const [
          Color(0xFFF1F1F1),
          Color(0xFFFFFFFF),
          Color(0xFFF2F2F2),
          Color(0xFFEAEAEA),
        ],
        bar: const [
          Color(0xFFEAEAEA),
          Color(0xFFFAFAFA),
          Color(0xFFFFFFFF),
          Color(0xFFFAFAFA),
        ],
        barLine: const Color(0xFF767676),
        toolbar: const [
          Color(0xFFFBFBFB),
          Color(0xFFE8E8E8),
          Color(0xFFFAFAFA),
          Color(0xFFFFFFFF),
        ],
        toolbarLine: const Color(0xFFA2A2A2),
        menu: const [
          Color(0xE3FFFFFF),
          Color(0xE3F9F9F9),
          Color(0xE3EAEAEA),
          Color(0xE3F9F9F9),
        ],
        field: const Color(0xFFFFFFFF),
        selection: const Color(0xFF87B9E8),
        highlight: const [
          Color(0xFF2C62BA),
          Color(0xFF346DBF),
          Color(0xFF3973C2),
          Color(0xFF326CBD),
        ],
        onHighlight: const Color(0xFFFFFFFF),
        separator: const Color(0xFF838383),
        disclosure: const Color(0xFF737373),
        disclosurePressed: const Color(0xFF424242),
        tooltip: const Color(0xEBFFFFCC),
        onTooltip: const Color(0xFF000000),
        focus: const [Color(0xFF8CB5D8), Color(0xFFBDD6EF), Color(0x80AEC8DA)],
        error: const Color(0xFFB3140C),
        done: const Color(0xFF14760F),
        link: const Color(0xFF1A4FB0),
        rowLine: const Color(0xFFDADADA),
      );

  /// This package's own colours in dark mode.
  const MacOsXColors.dark()
    : this(
        brightness: Brightness.dark,
        text: const Color(0xFFF2F2F4),
        secondaryText: const Color(0xFFB9BABF),
        ground: const [
          Color(0xFF2D2E31),
          Color(0xFF292A2D),
          Color(0xFF26272A),
          Color(0xFF292A2D),
        ],
        page: const [
          Color(0xFF303134),
          Color(0xFF343538),
          Color(0xFF303134),
          Color(0xFF2D2E31),
        ],
        bar: const [
          Color(0xFF252528),
          Color(0xFF2D2D30),
          Color(0xFF303033),
          Color(0xFF2D2D30),
        ],
        barLine: const Color(0xFF08080A),
        toolbar: const [
          Color(0xFF2E2F32),
          Color(0xFF2B2C2F),
          Color(0xFF2E2F32),
          Color(0xFF313235),
        ],
        toolbarLine: const Color(0xFF141416),
        menu: const [
          Color(0xF2303136),
          Color(0xF22C2D32),
          Color(0xF2292A2F),
          Color(0xF22C2D32),
        ],
        field: const Color(0xFF1B1C1F),
        selection: const Color(0xFF2B5CAC),
        highlight: const [
          Color(0xFF2C62BA),
          Color(0xFF346DBF),
          Color(0xFF3973C2),
          Color(0xFF326CBD),
        ],
        onHighlight: const Color(0xFFFFFFFF),
        separator: const Color(0xFF5A5C62),
        disclosure: const Color(0xFFA9ABB1),
        disclosurePressed: const Color(0xFFD6D7DB),
        tooltip: const Color(0xF03B3A24),
        onTooltip: const Color(0xFFFFF8CF),
        focus: const [Color(0xFF4A7FC0), Color(0xFF31517A), Color(0xFF27364A)],
        error: const Color(0xFFFF8D84),
        done: const Color(0xFF62D862),
        link: const Color(0xFF8FBCFF),
        rowLine: const Color(0xFF34363B),
      );

  /// Whether they are for light or for dark mode.
  final Brightness brightness;

  /// Whether they are for dark mode.
  bool get isDark => brightness == Brightness.dark;

  /// Text, and the marks on controls.
  final Color text;

  /// Notes and everything that explains.
  final Color secondaryText;

  /// The stripes of a window, from the top, a pixel each.
  final List<Color> ground;

  /// The stripes of a page under tabs.
  final List<Color> page;

  /// The stripes of a menu bar.
  final List<Color> bar;

  /// The line under a menu bar.
  final Color barLine;

  /// The stripes of a tool bar.
  final List<Color> toolbar;

  /// The line under a tool bar.
  final Color toolbarLine;

  /// The stripes of a menu, a little see-through.
  final List<Color> menu;

  /// The triangle of a [MacOsXDisclosure].
  final Color disclosure;

  /// The same while the pointer holds it.
  final Color disclosurePressed;

  /// The background of a [MacOsXTooltip].
  final Color tooltip;

  /// The text on it.
  final Color onTooltip;

  /// The background of text fields and lists.
  final Color field;

  /// The background of text that is selected, and of a chosen row in a list.
  final Color selection;

  /// The stripes of the chosen row in a menu, from the top, a pixel each.
  final List<Color> highlight;

  /// Text on [highlight].
  final Color onHighlight;

  /// A line between two groups.
  final Color separator;

  /// The lines round what has the keyboard, from the inside out.
  final List<Color> focus;

  /// The text of what is wrong.
  final Color error;

  /// The tick of what is done.
  final Color done;

  /// Words that open something.
  final Color link;

  /// The line between two rows of a [MacOsXCard].
  final Color rowLine;

  /// A copy with the given colours replaced.
  MacOsXColors copyWith({
    Brightness? brightness,
    Color? text,
    Color? secondaryText,
    List<Color>? ground,
    List<Color>? page,
    List<Color>? bar,
    Color? barLine,
    List<Color>? toolbar,
    Color? toolbarLine,
    List<Color>? menu,
    Color? field,
    Color? selection,
    List<Color>? highlight,
    Color? onHighlight,
    Color? separator,
    Color? disclosure,
    Color? disclosurePressed,
    Color? tooltip,
    Color? onTooltip,
    List<Color>? focus,
    Color? error,
    Color? done,
    Color? link,
    Color? rowLine,
  }) => MacOsXColors(
    brightness: brightness ?? this.brightness,
    text: text ?? this.text,
    secondaryText: secondaryText ?? this.secondaryText,
    ground: ground ?? this.ground,
    page: page ?? this.page,
    bar: bar ?? this.bar,
    barLine: barLine ?? this.barLine,
    toolbar: toolbar ?? this.toolbar,
    toolbarLine: toolbarLine ?? this.toolbarLine,
    menu: menu ?? this.menu,
    field: field ?? this.field,
    selection: selection ?? this.selection,
    highlight: highlight ?? this.highlight,
    onHighlight: onHighlight ?? this.onHighlight,
    separator: separator ?? this.separator,
    disclosure: disclosure ?? this.disclosure,
    disclosurePressed: disclosurePressed ?? this.disclosurePressed,
    tooltip: tooltip ?? this.tooltip,
    onTooltip: onTooltip ?? this.onTooltip,
    focus: focus ?? this.focus,
    error: error ?? this.error,
    done: done ?? this.done,
    link: link ?? this.link,
    rowLine: rowLine ?? this.rowLine,
  );

  List<Color> get _all => [
    text,
    secondaryText,
    ...ground,
    ...page,
    ...bar,
    barLine,
    ...toolbar,
    toolbarLine,
    ...menu,
    field,
    selection,
    ...highlight,
    onHighlight,
    separator,
    disclosure,
    disclosurePressed,
    tooltip,
    onTooltip,
    ...focus,
    error,
    done,
    link,
    rowLine,
  ];

  @override
  bool operator ==(Object other) =>
      other is MacOsXColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('secondaryText', secondaryText))
      ..add(IterableProperty<Color>('ground', ground))
      ..add(IterableProperty<Color>('page', page))
      ..add(IterableProperty<Color>('bar', bar))
      ..add(ColorProperty('barLine', barLine))
      ..add(IterableProperty<Color>('toolbar', toolbar))
      ..add(ColorProperty('toolbarLine', toolbarLine))
      ..add(IterableProperty<Color>('menu', menu))
      ..add(ColorProperty('field', field))
      ..add(ColorProperty('selection', selection))
      ..add(IterableProperty<Color>('highlight', highlight))
      ..add(ColorProperty('onHighlight', onHighlight))
      ..add(ColorProperty('separator', separator))
      ..add(ColorProperty('disclosure', disclosure))
      ..add(ColorProperty('disclosurePressed', disclosurePressed))
      ..add(ColorProperty('tooltip', tooltip))
      ..add(ColorProperty('onTooltip', onTooltip))
      ..add(IterableProperty<Color>('focus', focus))
      ..add(ColorProperty('error', error))
      ..add(ColorProperty('done', done))
      ..add(ColorProperty('link', link))
      ..add(ColorProperty('rowLine', rowLine));
  }
}
