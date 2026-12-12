import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Makes an inherited widget's dependents build again when the system's fonts
/// change: what Flutter's [RelayoutWhenSystemFontsChangeMixin] does for a
/// render object, for a theme.
///
/// A part that measures its words as it builds (a [TextPainter] that sizes a
/// tab to its label) takes their width in the font it has then. On the web,
/// the font for a script the app doesn't bundle (Arabic, Japanese) arrives
/// after the first frame; a [Text] lays out again by itself, and the part
/// keeps the old width until something rebuilds it. Mix this into the
/// design system's theme scope and every part that reads the theme measures
/// again as the font arrives, and everything under the theme lays out and
/// paints again: once for each change of the fonts, and nothing in between.
///
/// ```dart
/// class BrandTheme extends InheritedTheme
///     with RawRebuildWhenSystemFontsChangeMixin {
///   const BrandTheme({super.key, required this.label, required super.child});
///
///   final TextStyle label;
///
///   static BrandTheme of(BuildContext context) =>
///       context.dependOnInheritedWidgetOfExactType<BrandTheme>()!;
///
///   @override
///   Widget wrap(BuildContext context, Widget child) =>
///       BrandTheme(label: label, child: child);
///
///   @override
///   bool updateShouldNotify(BrandTheme oldWidget) => label != oldWidget.label;
/// }
/// ```
///
/// What keeps a [TextPainter] it has laid out (a render object, a cache of
/// glyphs) still clears it itself: a render object of your own mixes in
/// [RelayoutWhenSystemFontsChangeMixin].
///
/// Not for an [InheritedNotifier] or an [InheritedModel], which bring elements
/// of their own.
///
/// {@category Styles & themes}
mixin RawRebuildWhenSystemFontsChangeMixin on InheritedWidget {
  @override
  InheritedElement createElement() => _SystemFontsElement(this);
}

class _SystemFontsElement extends InheritedElement {
  _SystemFontsElement(super.widget);

  bool _fontsChanged = false;

  void _handleFontsChange() {
    _fontsChanged = true;
    markNeedsBuild();
  }

  @override
  void mount(Element? parent, Object? newSlot) {
    PaintingBinding.instance.systemFonts.addListener(_handleFontsChange);
    super.mount(parent, newSlot);
  }

  @override
  Widget build() {
    if (_fontsChanged) {
      _fontsChanged = false;
      notifyClients(widget as InheritedWidget);
      final child = renderObject;
      if (child != null && !_isUnderAnother) _layOutAgain(child);
    }
    return super.build();
  }

  /// Whether a theme above, which builds first, has marked this one's child.
  bool get _isUnderAnother {
    var found = false;
    visitAncestorElements((element) {
      found = element is _SystemFontsElement;
      return !found;
    });
    return found;
  }

  @override
  void unmount() {
    PaintingBinding.instance.systemFonts.removeListener(_handleFontsChange);
    super.unmount();
  }
}

// Text lays out again by itself, but its new size goes no further up than the
// first box it can't change: a row that measures its children, then holds them
// to the tallest, keeps the old height. So all of it lays out and paints again,
// as a hot reload has it do.
void _layOutAgain(RenderObject object) {
  object.markNeedsLayout();
  // A text under an IntrinsicWidth or an IntrinsicHeight: flutter/flutter#195134,
  // fixed by https://github.com/flutter/flutter/pull/195139. It answers how wide
  // and how tall it would be from a second TextPainter, and a change of the
  // fonts leaves that one's layout as it was, so the box round the text keeps
  // the old font's size. That painter lays out again when the text's direction
  // changes: this asks for a width in the other direction and puts the
  // direction back. Text with widgets in it is left as Flutter has it, since
  // asking its widgets for a width throws where one has none to give (a
  // LayoutBuilder).
  //
  // Goes when ui_core's Flutter floor is a stable release with that fix.
  switch (object) {
    case RenderParagraph(firstChild: null, :final textDirection):
      object
        ..textDirection = _other(textDirection)
        ..getMinIntrinsicWidth(double.infinity)
        ..textDirection = textDirection;
    case RenderEditable(firstChild: null, :final textDirection):
      object
        ..textDirection = _other(textDirection)
        ..getMinIntrinsicWidth(double.infinity)
        ..textDirection = textDirection;
  }
  object.visitChildren(_layOutAgain);
}

TextDirection _other(TextDirection direction) => switch (direction) {
  TextDirection.ltr => TextDirection.rtl,
  TextDirection.rtl => TextDirection.ltr,
};
