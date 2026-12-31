import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import 'bar.dart' show barSegmentsHigh, glassBarText, inGlassBar;
import 'bar_flight.dart';
import 'change.dart' show lookOf;
import 'choice.dart';
import 'faint.dart';
import 'glass.dart';
import 'laws.dart' show GlassKind;
import 'line.dart';
import 'motion.dart' show segmentsTouch;
import 'reach.dart';
import 'ring.dart';
import 'sizes.dart';
import 'tones.dart';
import 'type.dart';
import 'whole.dart';

/// One of a few, side by side in a trough. The chosen one rises into a clear lens when it is touched, and can be pulled along; a touch on another
/// one brings it there. On a desktop a click brings it there without the lens; in a bar with a Mac's sizes ([GlassSizes]) the lens comes as
/// the mouse goes down.
///
/// All places are of one width, that of the widest one's words: it is as wide as its words want, or as wide as its parent makes it, in an
/// [Expanded] or a column that stretches its children. In such a column a [Center] around it keeps it as wide as its words want. Larger words
/// make it higher; they stay whole, and get smaller together where the longest one has no room. It is 32 high, and 28 with a Mac's sizes
/// ([GlassSizes]). Needs a [GlassScope] above it.
///
/// In a [GlassNavigationBar] or a [GlassToolbar] it is a pane of the bar's glass, 48 high, with a Mac's sizes 36: it has no trough, and the
/// chosen one lies on a grey mark. On an iPhone and an iPad its words keep their size there, as a tab bar's do.
///
/// One that changes what the page shows is a row of [tabs].
///
/// Its trough lets the page through. Over a photograph set [trackColor] and [color], or put it in a bar, so that its words can be read.
///
/// ```dart
/// GlassSegmentedControl(
///   value: span,
///   onChanged: (value) => setState(() => span = value),
///   children: const {Span.day: Text('Day'), Span.week: Text('Week'), Span.month: Text('Month')},
/// )
/// ```
class GlassSegmentedControl<T extends Object> extends StatefulWidget {
  /// Creates a segmented control.
  const GlassSegmentedControl({
    super.key,
    required this.value,
    required this.onChanged,
    required this.children,
    this.color,
    this.trackColor,
    this.brightness,
    this.semanticLabel,
    this.tabs = false,
    this.disabledChildren = const {},
  });

  /// The chosen one, a key of [children].
  final T value;

  /// Called when a finger, a key or a screen reader chooses another one. It is faint and doesn't answer when null. Unless [value] follows, the
  /// lens goes back.
  final ValueChanged<T>? onChanged;

  /// What there is to choose from, in this order, and how it looks: a word or a small icon. Each is built more than once, so that none may have a
  /// [GlobalKey].
  final Map<T, Widget> children;

  /// What the chosen one lies on. When null it is white on light and a light grey on dark; in a bar, and in a page with a Mac's sizes, a grey.
  final Color? color;

  /// The trough. When null it is a soft grey, and in a bar there is none.
  final Color? trackColor;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it changes what the page shows, such as its sections, rather than set a value. A screen reader then hears tabs instead of one
  /// question with its answers, and the keys work as in a [GlassTabBar]: the arrows along it move and choose.
  ///
  /// It looks the same but in a page with a Mac's sizes: there the chosen tab lies on a light mark inside the trough, and a chosen value on a
  /// darker grey up to its edge, with hairlines between the others.
  final bool tabs;

  /// The keys of the [children] nobody can choose now. They are grey, and a finger slides past them to the next. The [value] can still be one of
  /// them.
  final Set<T> disabledChildren;

  @override
  State<GlassSegmentedControl<T>> createState() =>
      _GlassSegmentedControlState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(IterableProperty('children', children.keys))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('trackColor', trackColor, defaultValue: null))
      ..add(FlagProperty('tabs', value: tabs, ifTrue: 'tabs'))
      ..add(
        IterableProperty<T>(
          'disabledChildren',
          disabledChildren,
          ifEmpty: null,
        ),
      );
  }
}

class _GlassSegmentedControlState<T extends Object>
    extends State<GlassSegmentedControl<T>> {
  final _words = WordGroup();
  bool _ringed = false;
  late final _focus = RawFocusShown((shown) => setState(() => _ringed = shown));

  // One that can't be chosen: Apple's words of 187 on a trough of 236, its tertiary label.
  static const _offShare = .25;

  // With more contrast the dark's stays as it is: any lighter and its white words read badly.
  static const _fill = Tones(
    Color(0xFFFFFFFF),
    Color(0x4DEBEBF5),
    Color(0xFFFFFFFF),
    Color(0x4DEBEBF5),
  );
  static const _trough = Tones(
    Color(0x1F767680),
    Color(0x3D767680),
    Color(0x33767680),
    Color(0x52767680),
  );

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  // A Mac's on a page: the chosen one's mark on the trough ([macTrough]), whose edge it reaches.
  static const _macFill = Tones(
    Color(0x1F000000),
    Color(0x21FFFFFF),
    Color(0x33000000),
    Color(0x38FFFFFF),
  );

  // In a Mac's bar: a wash on the glass, in the dark a lighter one.
  static const _macBarFill = Tones(
    Color(0x12000000),
    Color(0x18FFFFFF),
    Color(0x1F000000),
    Color(0x24FFFFFF),
  );

  _Look _lookOf(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context);
    return inGlassBar(context)
        ? (desk ? _Look.macBar : _Look.bar)
        : (desk && !widget.tabs ? _Look.mac : _Look.page);
  }

  Widget _place(BuildContext context, int i, bool chosen) {
    final kind = _lookOf(context);
    Widget look({required bool chosen}) => DefaultTextStyle.merge(
      style: TextStyle(fontWeight: chosen ? kind.chosen : kind.others),
      child: SystemLine(child: widget.children.values.elementAt(i)),
    );
    final off = widget.disabledChildren.contains(
      widget.children.keys.elementAt(i),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: kind.beside, vertical: 6),
      child: Center(
        child: Strength(
          strength: !off
              ? 1
              : MediaQuery.highContrastOf(context)
              ? .5
              : _offShare,
          child: WholeWords(
            group: _words,
            // Chosen, the words may be wider; there is room for that on every place.
            child: chosen || kind.chosen == kind.others
                ? look(chosen: chosen)
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      Visibility.maintain(
                        visible: false,
                        child: ExcludeSemantics(child: look(chosen: true)),
                      ),
                      look(chosen: false),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.children.keys.toList(),
        choose = widget.onChanged,
        sizes = Sizes.of(context),
        kind = _lookOf(context),
        desk = GlassSizes.isDesktopOf(context),
        bar = kind == _Look.bar || kind == _Look.macBar;
    assert(values.length > 1, 'There must be something to choose from.');
    assert(
      values.contains(widget.value),
      'The value must be a key of the children.',
    );
    Widget row = TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = (bar ? fullInk : pageInk(context)).at(dark, strong),
            mac = kind == _Look.mac,
            trough =
                widget.trackColor ??
                (bar ? null : (mac ? macTrough : _trough).at(dark, strong));
        final choice = DefaultTextStyle.merge(
          style: TextStyle(
            fontSize: kind.words,
            // Apple's letters stand closer here than anywhere else at this size.
            letterSpacing: kind.closer > 0 && !desk && inSystemFont(context)
                ? systemLetterSpacing(
                        kind == _Look.bar
                            ? kind.words
                            : MediaQuery.textScalerOf(context)
                                  .scale(kind.words),
                      ) -
                      kind.closer
                : null,
            color: ink,
            decoration: TextDecoration.none,
          ),
          textAlign: TextAlign.center,
          child: IconTheme.merge(
            data: IconThemeData(
              size: 17 / 13 * kind.words,
              color: ink,
              applyTextScaling: true,
            ),
            child: GlassChoice.segments(
              count: values.length,
              chosen: values.indexOf(widget.value),
              onChosen: choose == null ? null : (i) => choose(values[i]),
              // On an iPhone's and an iPad's bar the mark is the bar's glass, deeper, as a tab bar's.
              fill:
                  widget.color ??
                  switch (kind) {
                    _Look.page => _fill,
                    _Look.bar => null,
                    _Look.mac => _macFill,
                    _Look.macBar => _macBarFill,
                  }?.at(dark, strong),
              off: {
                for (final (i, value) in values.indexed)
                  if (widget.disabledChildren.contains(value)) i,
              },
              line: mac ? macLine.at(dark, strong) : null,
              brightness: widget.brightness,
              semanticLabel: widget.semanticLabel,
              inset: kind.inset,
              macBar: kind == _Look.macBar,
              asTabs: widget.tabs,
              itemBuilder: _place,
            ),
          ),
        );
        return trough == null
            ? choice
            : DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: trough,
                ),
                child: choice,
              );
      },
    );
    row = Faint(off: choose == null, child: row);
    // On an iPhone and an iPad the words keep their size in a bar; with a Mac's sizes they grow as far as a bar's words do.
    if (kind == _Look.bar) row = MediaQuery.withNoTextScaling(child: row);
    if (kind == _Look.macBar) row = glassBarText(context, row);
    if (bar) {
      row = Glass.internal(
        name: widget.key,
        brightness: widget.brightness,
        touch: choose == null ? null : segmentsTouch,
        child: BarSign(index: 0, child: row),
      );
      // Among the buttons of a page's bar its glass stays as another page comes in, as theirs does, and becomes that page's.
      if (kind == _Look.bar && BarSlot.of(context) != null) {
        row = BarPiece(
          look: lookOf(context, GlassKind.regular, widget.brightness),
          signs: {
            0: BarSignId(
              label: widget.children.values.first,
              name: (GlassSegmentedControl, widget.semanticLabel),
            ),
          },
          press: (_) {},
          child: row,
        );
      }
    }
    final whole = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focus.onFocusChange,
      child: Reach(
        child: WordRoom(
          group: _words,
          count: values.length,
          beside: 2 * kind.beside,
          height: switch (kind) {
            _Look.bar => barSegmentsHigh,
            _Look.macBar => sizes.key,
            _Look.page || _Look.mac => sizes.segments,
          },
          child: Ring(
            shown: _ringed,
            shape: const GlassShape.capsule(),
            child: row,
          ),
        ),
      ),
    );
    if (kind != _Look.bar) return whole;
    // As high in every bar, where the buttons are lower too: it reaches over their line by as much above as below. The bars leave it the
    // room, so that a finger finds all of it.
    return OverflowBox(
      minHeight: barSegmentsHigh,
      maxHeight: barSegmentsHigh,
      fit: OverflowBoxFit.deferToChild,
      child: whole,
    );
  }
}

// How it is drawn: in a page, on a bar's glass, in a page as a Mac's that sets a value, and on the glass of a Mac's bar.
enum _Look {
  page(beside: 9, inset: 2, words: 13, chosen: FontWeight.w600, closer: .22),
  bar(beside: 8.75, inset: 4, words: 15, closer: .16),
  mac(beside: 14, inset: 0, words: 13, others: FontWeight.w400),
  macBar(beside: 11.5, inset: 4, words: 13);

  const _Look({
    required this.beside,
    required this.inset,
    required this.words,
    FontWeight? chosen,
    this.others = FontWeight.w500,
    this.closer = 0,
  }) : chosen = chosen ?? others;

  // Room beside the words of a place, and how far inside its place the chosen one's mark stays.
  final double beside, inset;
  // How large the words are, and how strong: the chosen one's and the others'.
  final double words;
  final FontWeight chosen, others;
  // How much closer the letters stand than the system's font has them.
  final double closer;
}
