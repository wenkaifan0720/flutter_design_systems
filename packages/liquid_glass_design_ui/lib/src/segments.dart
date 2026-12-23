import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import 'bar.dart' show inGlassBar;
import 'choice.dart';
import 'faint.dart';
import 'glass.dart';
import 'reach.dart';
import 'ring.dart';
import 'sizes.dart';
import 'tones.dart';
import 'whole.dart';

/// One of a few, side by side in a trough. The chosen one rises into a clear lens when it is touched, and can be pulled along; a touch on another
/// one brings it there. On a desktop a click brings it there without the lens; in a bar with a Mac's sizes ([GlassSizes]) the lens comes as
/// the mouse goes down.
///
/// All places are of one width, that of the widest one's words: it is as wide as its words want, or as wide as its parent makes it, in an
/// [Expanded] or a column that stretches its children. In such a column a [Center] around it keeps it as wide as its words want. Larger words
/// make it higher; they stay whole, and get smaller together where the longest one has no room. It is 32 high; with a Mac's sizes
/// ([GlassSizes]) 28, and 36 in a bar. Needs a [GlassScope] above it.
///
/// Its trough lets the page through. Over a photograph set [trackColor] and [color], or put it on glass, so that its words can be read.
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
  });

  /// The chosen one, a key of [children].
  final T value;

  /// Called when a finger, a key or a screen reader chooses another one. It is faint and doesn't answer when null. Unless [value] follows, the
  /// lens goes back.
  final ValueChanged<T>? onChanged;

  /// What there is to choose from, in this order, and how it looks: a word or a small icon. Each is built more than once, so that none may have a
  /// [GlobalKey].
  final Map<T, Widget> children;

  /// What the chosen one lies on; white on light, a light grey on dark when null.
  final Color? color;

  /// The trough; a soft grey when null.
  final Color? trackColor;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls it.
  final String? semanticLabel;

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
      ..add(ColorProperty('trackColor', trackColor, defaultValue: null));
  }
}

class _GlassSegmentedControlState<T extends Object>
    extends State<GlassSegmentedControl<T>> {
  final _words = WordGroup();
  bool _ringed = false;
  late final _focus = RawFocusShown((shown) => setState(() => _ringed = shown));

  // With more contrast the dark's stays as it is: any lighter and its white words fall under 4.5:1.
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

  // What a place keeps free round its words. In a Mac's bar, where they fill less of the height, 14 beside them on the chosen one's mark, which
  // ends 2 before its place: ours.
  static EdgeInsets _room({required bool bar}) =>
      EdgeInsets.symmetric(horizontal: bar ? 16 : 8, vertical: 6);

  static bool _macBar(BuildContext context) =>
      GlassSizes.isDesktopOf(context) && inGlassBar(context);

  Widget _place(BuildContext context, int i, bool chosen) {
    Widget look({required bool chosen}) => DefaultTextStyle.merge(
      style: TextStyle(fontWeight: chosen ? FontWeight.w600 : FontWeight.w500),
      child: widget.children.values.elementAt(i),
    );
    return Padding(
      padding: _room(bar: _macBar(context)),
      child: Center(
        child: WholeWords(
          group: _words,
          // Chosen, the words are wider; there is room for that on every place.
          child: chosen
              ? look(chosen: true)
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.children.keys.toList(),
        choose = widget.onChanged,
        sizes = Sizes.of(context),
        bar = _macBar(context);
    assert(values.length > 1, 'There must be something to choose from.');
    assert(
      values.contains(widget.value),
      'The value must be a key of the children.',
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focus.onFocusChange,
      child: Reach(
        child: Faint(
          off: choose == null,
          child: WordRoom(
            group: _words,
            count: values.length,
            beside: _room(bar: bar).horizontal,
            // In a Mac's bar as high as the keys beside it.
            height: bar ? sizes.key : sizes.segments,
            child: Ring(
              shown: _ringed,
              shape: const GlassShape.capsule(),
              child: TonesChange(
                brightness: widget.brightness,
                builder: (context, dark, strong) {
                  final ink = Color.lerp(
                    const Color(0xFF000000),
                    const Color(0xFFFFFFFF),
                    dark,
                  );
                  return DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: widget.trackColor ?? _trough.at(dark, strong),
                    ),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: 13,
                        color: ink,
                        decoration: TextDecoration.none,
                      ),
                      textAlign: TextAlign.center,
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: 17,
                          color: ink,
                          applyTextScaling: true,
                        ),
                        child: GlassChoice.segments(
                          count: values.length,
                          chosen: values.indexOf(widget.value),
                          onChosen: choose == null
                              ? null
                              : (i) => choose(values[i]),
                          fill: widget.color ?? _fill.at(dark, strong),
                          brightness: widget.brightness,
                          semanticLabel: widget.semanticLabel,
                          atOnce: bar,
                          itemBuilder: _place,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
