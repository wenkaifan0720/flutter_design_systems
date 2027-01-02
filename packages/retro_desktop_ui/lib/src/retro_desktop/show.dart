import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'parts/face.dart';
import 'parts/hatch.dart';
import 'parts/layout.dart';
import 'parts/shape_clip.dart';
import 'glyphs.dart';
import 'pixels.dart';
import 'theme.dart';
import 'press.dart';
import 'rows.dart';
import 'tokens.dart';
import 'parts/words.dart';

/// A small picture of a person; without an image it shows the initials.
///
/// ```dart
/// RetroDesktopAvatar('AL', name: 'Alex Lee')
/// ```
class RetroDesktopAvatar extends StatelessWidget {
  /// A picture of a person with [initials].
  const RetroDesktopAvatar(
    this.initials, {
    super.key,
    this.image,
    this.size = 40,
    this.selected = false,
    this.name,
    this.style,
  }) : assert(size > 0);

  /// The initials, shown without an image or if it can't be loaded.
  final String initials;

  /// The image; null shows the [initials].
  final ImageProvider? image;

  /// Its width and height.
  final double size;

  /// Whether it is selected.
  final bool selected;

  /// The name for a screen reader; null reads the [initials].
  final String? name;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final states = <WidgetState>{if (selected) WidgetState.selected};
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) read) =>
        RetroDesktopStyle.first([style, t.avatarTheme], read, states);
    // [size] square, or a style's sizes (as a button's: at least, at most, fixed).
    final box = retroDesktopStyleBox(
      [style, t.avatarTheme],
      states,
      Size.square(size),
    );
    final width = box.width;
    final height = box.height;
    final shape = t.shapes.styled(
      RetroDesktopStyle.first([style, t.avatarTheme], (s) => s.shape, states),
      t.shapes.full,
      radius: RetroDesktopStyle.first(
        [style, t.avatarTheme],
        (s) => s.borderRadius,
        states,
      ),
      corners: RetroDesktopStyle.first(
        [style, t.avatarTheme],
        (s) => s.corners,
        states,
      ),
      textDirection: Directionality.of(context),
    );
    final fallback = Padding(
      padding: const EdgeInsets.all(RetroDesktopSpacing.s4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          initials,
          style: (slot((s) => s.textStyle) ?? t.textTheme.small).copyWith(
            color:
                slot((s) => s.foregroundColor) ??
                (selected ? t.colors.onHighlight : t.colors.text),
          ),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: name ?? initials,
      child: ExcludeSemantics(
        child: retroDesktopOwnSize(
          width: width,
          height: height,
          child: retroDesktopSurface(
            states: states,
            component: t.avatarTheme,
            scale: RetroDesktopSurfaceScale.mark,
            style: style,
            padding: EdgeInsets.zero,
            child: RetroDesktopShapeClip(
              shape: shape,
              child: image == null
                  ? fallback
                  : Image(
                      image: image!,
                      width: width,
                      height: height,
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stack) => fallback,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Small pictures of several people beside each other.
///
/// ```dart
/// RetroDesktopAvatarGroup(children: const [RetroDesktopAvatar('AL', name: 'Alex Lee'), RetroDesktopAvatar('JM', name: 'Jo Morgan')])
/// ```
class RetroDesktopAvatarGroup extends StatelessWidget {
  /// A row of [children].
  const RetroDesktopAvatarGroup({
    super.key,
    this.style,
    required this.children,
    this.spacing = 4,
  });

  /// The pictures.
  final List<RetroDesktopAvatar> children;

  /// The space between them.
  final double spacing;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).avatarTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) =>
      RawWrap(spacing: spacing, runSpacing: spacing, children: children);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<RetroDesktopAvatar>('children', children))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 4));
  }
}

/// A picture, or a widget in place of one, in a frame.
///
/// ```dart
/// RetroDesktopPicture(semanticLabel: 'Document preview', child: const Text('Preview'))
/// ```
class RetroDesktopPicture extends StatelessWidget {
  /// A frame around [image] or [child].
  const RetroDesktopPicture({
    super.key,
    required this.semanticLabel,
    this.image,
    this.child,
    this.aspectRatio = 16 / 9,
    this.alignment = Alignment.center,
    this.style,
  }) : assert(image == null || child == null),
       assert(aspectRatio > 0);

  /// The name for a screen reader.
  final String semanticLabel;

  /// The picture; without one, or if it can't be loaded, an icon is shown.
  final ImageProvider? image;

  /// A widget in place of [image].
  final Widget? child;

  /// The width divided by the height.
  final double aspectRatio;

  /// Which side of the picture stays visible where it is cut off.
  final AlignmentGeometry alignment;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final shape = t.shapes.styled(
      RetroDesktopStyle.first([style, t.cardTheme], (s) => s.shape, const {}),
      t.shapes.medium,
      radius: RetroDesktopStyle.first(
        [style, t.cardTheme],
        (s) => s.borderRadius,
        const {},
      ),
      corners: RetroDesktopStyle.first(
        [style, t.cardTheme],
        (s) => s.corners,
        const {},
      ),
      textDirection: Directionality.of(context),
    );
    Widget fallback() => Center(
      child: Icon(
        RetroDesktopGlyphs.fileText,
        size: 32,
        color: t.colors.textTertiary,
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: retroDesktopSurface(
            states: const {},
            component: t.cardTheme,
            scale: RetroDesktopSurfaceScale.surface,
            style: style,
            padding: EdgeInsets.zero,
            child: RetroDesktopShapeClip(
              shape: shape,
              child:
                  child ??
                  (image == null
                      ? fallback()
                      : Image(
                          image: image!,
                          fit: BoxFit.cover,
                          alignment: alignment,
                          errorBuilder: (_, error, stack) => fallback(),
                        )),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 16 / 9))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.center,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A raised panel, which can be pressed if [onPressed] is given.
///
/// For a panel with a title, use a [RetroDesktopCard].
///
/// ```dart
/// RetroDesktopSurface(child: const Text('A desktop plate'))
/// ```
class RetroDesktopSurface extends StatelessWidget {
  /// A panel around [child].
  const RetroDesktopSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(RetroDesktopSpacing.s12),
    this.selected = false,
    this.pressed = false,
    this.floating = false,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// What is in it.
  final Widget child;

  /// The space around [child].
  final EdgeInsetsGeometry padding;

  /// Whether it is selected.
  final bool selected;

  /// Whether it looks pressed.
  final bool pressed;

  /// Whether it has a shadow.
  final bool floating;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    Widget face(Set<WidgetState> states) => retroDesktopSurface(
      shadows: floating
          ? [
              BoxShadow(
                color: t.colors.shade.withValues(
                  alpha: t.colors.brightness == Brightness.dark ? .95 : .8,
                ),
                offset: const Offset(2, 2),
              ),
            ]
          : null,
      component: t.cardTheme,
      scale: RetroDesktopSurfaceScale.surface,
      style: style,
      padding: padding,
      states: {
        ...states,
        if (selected) WidgetState.selected,
        if (pressed) WidgetState.pressed,
      },
      child: child,
    );
    return onPressed == null
        ? face(const {})
        : RetroDesktopPressable(
            focusNode: focusNode,
            autofocus: autofocus,
            onPressed: onPressed,
            label: semanticLabel,
            selected: selected,
            builder: (context, states) => face(states),
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(RetroDesktopSpacing.s12),
        ),
      )
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A panel with an optional title, for what belongs together in a page.
///
/// ```dart
/// RetroDesktopCard(title: Text('Documents'), child: const Text('Three documents'))
/// ```
class RetroDesktopCard extends StatelessWidget {
  /// A panel around [child] or [children].
  const RetroDesktopCard({
    super.key,
    this.style,
    this.title,
    this.child,
    this.children,
  }) : assert(child == null || children == null);

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// The title.
  final Widget? title;

  /// What is in it.
  final Widget? child;

  /// Widgets below each other, in place of [child].
  final List<Widget>? children;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final body =
        child ?? RetroDesktopColumn(gap: 8, children: children ?? const []);
    return RetroDesktopSurface(
      style: style,
      child: RetroDesktopColumn(
        gap: 12,
        children: [
          if (title != null)
            Semantics(
              container: true,
              header: true,
              child: RetroDesktopSlotText(title!, style: t.textTheme.sub),
            ),
          body,
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<Widget>('children', children, defaultValue: null));
  }
}

/// Rows in a panel, with a title above and a text below it, such as in settings.
///
/// ```dart
/// RetroDesktopListSection(title: Text('Preferences'), children: [RetroDesktopListTile(title: Text('Appearance')), RetroDesktopListTile(title: Text('Notifications'))])
/// ```
class RetroDesktopListSection extends StatelessWidget {
  /// A panel with [children].
  const RetroDesktopListSection({
    super.key,
    this.title,
    this.footer,
    this.style,
    required this.children,
  });

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;

  /// The title above the panel.
  final Widget? title;

  /// The text below the panel.
  final Widget? footer;

  /// The rows.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          retroDesktopHeading(
            title!,
            Padding(
              padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.s8),
              child: Semantics(
                header: true,
                child: RetroDesktopSlotText(title!, style: t.textTheme.small),
              ),
            ),
          ),
        RetroDesktopSurface(
          style: style,
          padding: EdgeInsets.zero,
          child: _GroupedRows(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const RetroDesktopDivider(),
                RetroDesktopRowPlace(
                  key: children[i].key == null
                      ? null
                      : ValueKey<Key?>(children[i].key),
                  first: i == 0,
                  last: i == children.length - 1,
                  child: RetroDesktopList(children: [children[i]]),
                ),
              ],
            ],
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.only(top: RetroDesktopSpacing.s8),
            child: RetroDesktopSlotText(footer!, style: t.textTheme.note),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'footer',
          retroDesktopPlainText(footer),
          defaultValue: null,
        ),
      );
  }
}

// Measure rows before laying out their separators: a builder that returns an
// empty box must not leave a rule behind or change the next row's position.
class _GroupedRows extends RetroDesktopColumn {
  const _GroupedRows({required super.children});

  @override
  RenderRetroDesktopColumn createRenderObject(BuildContext context) =>
      _RenderGroupedRows(Directionality.of(context));
}

class _RenderGroupedRows extends RenderRetroDesktopColumn {
  _RenderGroupedRows(TextDirection direction) : super(0, null, null, direction);

  List<RenderBox> get _items => [
    for (var child = firstChild; child != null; child = childAfter(child))
      child,
  ];

  double _intrinsicHeight(double width, bool maximum) {
    final items = _items;
    double heightOf(RenderBox child) => maximum
        ? child.getMaxIntrinsicHeight(width)
        : child.getMinIntrinsicHeight(width);
    var height = 0.0;
    var hasRow = false;
    for (var i = 0; i < items.length; i += 2) {
      final rowHeight = heightOf(items[i]);
      if (rowHeight > 0 && hasRow) height += heightOf(items[i - 1]);
      height += rowHeight;
      hasRow = hasRow || rowHeight > 0;
    }
    return height;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, false);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, true);

  @override
  void performLayout() {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final natural = BoxConstraints(minWidth: width, maxWidth: width);
    final items = _items;
    for (var i = 0; i < items.length; i += 2) {
      items[i].layout(natural, parentUsesSize: true);
    }
    var y = 0.0;
    var hasRow = false;
    for (var i = 0; i < items.length; i += 2) {
      final row = items[i];
      if (i > 0) {
        final divider = items[i - 1];
        divider.layout(
          hasRow && row.size.height > 0
              ? natural
              : BoxConstraints.tightFor(width: width, height: 0),
          parentUsesSize: true,
        );
        (divider.parentData! as BoxParentData).offset = Offset(
          0,
          y.roundToDouble(),
        );
        y += divider.size.height;
      }
      (row.parentData! as BoxParentData).offset = Offset(0, y.roundToDouble());
      y += row.size.height;
      hasRow = hasRow || row.size.height > 0;
    }
    size = constraints.constrain(Size(width, y.roundToDouble()));
  }
}

/// A thin line between two things.
///
/// ```dart
/// RetroDesktopDivider(indent: 12, endIndent: 12)
/// ```
class RetroDesktopDivider extends StatelessWidget {
  /// A line.
  const RetroDesktopDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  }) : assert(indent >= 0),
       assert(endIndent >= 0),
       _etched = false;

  /// An engraved line: a dark one with a light one below it.
  const RetroDesktopDivider.etched({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  }) : _etched = true;

  final bool _etched;

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// {@macro retro_desktop.style}
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, t.dividerTheme], get, const {});
    // A style's sizes give the rule its box (its length across, the band it stands in down), the rule on its middle.
    final sizes = retroDesktopStyleSizes([style, t.dividerTheme], const {});
    final line = _etched ? _etch(t, slot) : _line(t, slot);
    if (sizes == const BoxConstraints()) return line;
    return ConstrainedBox(
      constraints: sizes,
      child: Align(
        child: SizedBox(width: double.infinity, child: line),
      ),
    );
  }

  Widget _line(
    RetroDesktopThemeData t,
    T? Function<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle)) slot,
  ) {
    final side = slot((s) => s.side);
    return Padding(
      padding:
          slot((s) => s.padding) ??
          EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: LimitedBox(
        maxWidth: 0,
        child: SizedBox(
          width: double.infinity,
          height: side?.width ?? t.strokes.hairline,
          child: ColoredBox(
            // A fifth of the ink, so the line reads on whatever it crosses: the paper's rule colour, drawn on the
            // machine's grey, was lighter than the grey in light mode and the grey itself in dark mode.
            color:
                side?.color ??
                slot((s) => s.sideColor) ??
                slot((s) => s.backgroundColor) ??
                t.colors.text.withValues(alpha: .2),
          ),
        ),
      ),
    );
  }

  Widget _etch(
    RetroDesktopThemeData t,
    T? Function<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle)) slot,
  ) {
    final side = slot((s) => s.side);
    final width = side?.width ?? t.strokes.hairline;
    return Padding(
      padding:
          slot((s) => s.padding) ??
          EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: LimitedBox(
        maxWidth: 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: width,
              child: ColoredBox(
                color:
                    side?.color ??
                    slot((s) => s.sideColor) ??
                    t.colors.bevelDark,
                child: const SizedBox(width: double.infinity),
              ),
            ),
            SizedBox(
              height: t.strokes.hairline,
              child: ColoredBox(
                color: slot((s) => s.backgroundColor) ?? t.colors.bevelLight,
                child: const SizedBox(width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The size of a [RetroDesktopAmount].
enum RetroDesktopAmountScale {
  /// The largest, for the main number of a page.
  display,

  /// That of a title.
  title,

  /// That of the text around it.
  inline,
}

/// A large number with its label and unit, such as a price. Give it as text, written as you want it.
///
/// ```dart
/// RetroDesktopAmount('42', label: Text('Storage used'), unit: Text('MB'))
/// ```
class RetroDesktopAmount extends StatelessWidget {
  /// The number [value].
  const RetroDesktopAmount(
    this.value, {
    super.key,
    this.style,
    this.label,
    this.unit,
    this.was,
    this.scale = RetroDesktopAmountScale.display,
  });

  /// The number, as text.
  final String value;

  /// The label above it.
  final Widget? label;

  /// The unit after it.
  final Widget? unit;

  /// The number before a change, such as an old price; it has a line through it.
  final String? was;

  /// Its size.
  final RetroDesktopAmountScale scale;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    return RawValueSemantics(
      label: retroDesktopPlainText(label),
      value:
          '$value${unit == null ? '' : ' ${retroDesktopPlainText(unit) ?? ''}'}${was == null ? '' : ', $was'}',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null)
              RetroDesktopSlotText(label!, style: t.textTheme.note),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: RetroDesktopSpacing.s6,
              children: [
                Text(
                  value,
                  style: switch (scale) {
                    RetroDesktopAmountScale.display => t.textTheme.big,
                    RetroDesktopAmountScale.title => t.textTheme.sub,
                    RetroDesktopAmountScale.inline => t.textTheme.figure,
                  },
                ),
                if (unit != null)
                  RetroDesktopSlotText(unit!, style: t.textTheme.body),
                if (was != null)
                  Text(
                    was!,
                    style: t.textTheme.note.copyWith(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('value', value))
      ..add(
        StringProperty(
          'label',
          retroDesktopPlainText(label),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty('unit', retroDesktopPlainText(unit), defaultValue: null),
      )
      ..add(StringProperty('was', was, defaultValue: null))
      ..add(
        EnumProperty<RetroDesktopAmountScale>(
          'scale',
          scale,
          defaultValue: RetroDesktopAmountScale.display,
        ),
      );
  }
}

/// A bar that shows how much of something is used, such as the space on a disk.
///
/// For work that goes on, use a [RetroDesktopLinearProgressIndicator].
///
/// ```dart
/// RetroDesktopMeter(label: Text('Storage used'), value: .65)
/// ```
class RetroDesktopMeter extends StatelessWidget {
  /// A bar that shows [value] between [min] and [max].
  const RetroDesktopMeter({
    super.key,
    this.style,
    required this.label,
    required this.value,
    this.min = 0,
    this.max = 1,
  }) : assert(max > min),
       assert(value >= min && value <= max),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null,
       valueText = null;

  /// A bar of several values, each with a colour and, below the bar, its name and its value.
  ///
  /// A press or the arrow keys choose one, and the others are paler.
  ///
  /// ```dart
  /// RetroDesktopMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB', valueText: const Text('145 GB of 256 GB'))
  /// ```
  const RetroDesktopMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1;

  /// The values of a [RetroDesktopMeter.parts].
  final List<RawMeterPart>? parts;

  /// What the values are a share of; null takes their sum.
  final double? total;

  /// The name for what is left of [total], such as "Free"; null doesn't name it.
  final String? freeLabel;

  /// Writes a value, such as "84.2 GB"; null writes the number.
  final String Function(double value)? formatValue;

  /// Whether the names and the values are shown below the bar.
  final bool legend;

  /// Called with the place in [parts] of the one that is chosen, with the length of [parts] for what is left, or with
  /// null.
  final ValueChanged<int?>? onActivePartChanged;

  /// A text at the end of the [label]'s line, such as "145 GB of 256 GB".
  final Widget? valueText;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `iconColor`, `alignment`, `iconSize`, `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// The label above it.
  final Widget label;

  /// The value.
  final double value;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;
  @override
  Widget build(BuildContext context) => parts != null
      ? _buildParts(context)
      : RetroDesktopLinearProgressIndicator(
          label: RetroDesktopSlotText(label),
          style: style,
          value: (value - min) / (max - min),
        );

  Widget _buildParts(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final c = t.colors;
    final given = style?.over(t.progressTheme) ?? t.progressTheme;
    final so = RawStyleOf([given], const {});
    final words = t.textTheme.caption
        .merge(so.textStyle)
        .copyWith(color: so.foregroundColor);
    return RawPartsMeter(
      parts: parts!,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: retroDesktopPlainText(label) ?? '',
      motion: t.motion.move,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The figure at the end of the label's line, or under it where the two
          // don't fit beside each other.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: RetroDesktopSpacing.s8,
            children: [
              RetroDesktopSlotText(label, style: t.textTheme.body),
              if (valueText case final said?)
                RetroDesktopSlotText(said, style: words),
            ],
          ),
          const SizedBox(height: RetroDesktopSpacing.s6),
          RawPartsMeterBar(
            child: retroDesktopSurface(
              states: {
                if (details.states.contains(WidgetState.focused))
                  WidgetState.focused,
              },
              sunken: true,
              style: RetroDesktopStyle(
                side: given.side,
                sideColor: given.sideColor,
                shape: given.shape,
                borderRadius: given.borderRadius,
                corners: given.corners,
              ),
              component: RetroDesktopStyle(
                backgroundColor: WidgetStatePropertyAll(
                  so.backgroundColor ?? c.paper,
                ),
              ),
              padding: const EdgeInsets.all(RetroDesktopSpacing.s2),
              child: SizedBox(
                height: 18,
                width: double.infinity,
                child: RetroDesktopPixelPaint(
                  painter: _PartsPainter(
                    details,
                    tones: _tones(c, details),
                    paper: so.backgroundColor ?? c.paper,
                    line: c.outline,
                  ),
                ),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: RetroDesktopSpacing.s4),
            _PartsLegend(details: details, words: words),
          ],
        ],
      ),
    );
  }

  // Each part's colour, its own or the charts'; while one is picked the others
  // are paler.
  static List<Color> _tones(
    RetroDesktopColors c,
    RawPartsMeterDetails details,
  ) => [
    for (final (i, part) in details.parts.indexed)
      Color.lerp(
        part.color ?? c.chartTones[i % c.chartTones.length],
        c.paper,
        details.active == null || details.active == i ? 0 : .6,
      )!,
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>('valueText', valueText, defaultValue: null),
      )
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1));
  }
}

// The parts one after the other, each hatched apart, a line at its end; what is
// free stays empty.
class _PartsPainter extends RetroDesktopPixelPainter {
  const _PartsPainter(
    this.details, {
    required this.tones,
    required this.paper,
    required this.line,
  });

  final RawPartsMeterDetails details;
  final List<Color> tones;
  final Color paper, line;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    if (size.isEmpty) return;
    final rtl = px.direction == TextDirection.rtl;
    double at(double share) => px.x(size.width * (rtl ? 1 - share : share));
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final from = at(part.start), to = at(part.start + part.share);
      final bar = Rect.fromLTRB(
        math.min(from, to),
        px.y(0),
        math.max(from, to),
        px.y(size.height),
      );
      if (bar.width <= 0) continue;
      retroDesktopPaintBar(px.canvas, bar, tones[i], paper, i);
      // The line between two neighbours, at the part's end.
      final x = rtl ? bar.left : bar.right - px.hairX;
      px.fillExact(x, bar.top, x + px.hairX, bar.bottom, line);
    }
  }

  @override
  bool shouldRepaint(_PartsPainter old) =>
      old.details != details ||
      !listEquals(old.tones, tones) ||
      old.paper != paper ||
      old.line != line;
}

// The parts in words: each one's hatch in a small box, its name and its amount.
// The picked one's row is lit.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({required this.details, required this.words});

  final RawPartsMeterDetails details;
  final TextStyle words;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(360);
        final width = two
            ? (box.maxWidth - RetroDesktopSpacing.s8) / 2
            : box.maxWidth;
        return Wrap(
          spacing: RetroDesktopSpacing.s8,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final t = retroDesktopThemeHere(context);
    final c = t.colors;
    final free = i == details.parts.length;
    final lit = details.active == i;
    final scaler = MediaQuery.textScalerOf(context);
    final style = lit ? words.copyWith(color: c.onHighlight) : words;
    return RawPartsMeterItem(
      index: i,
      child: ColoredBox(
        color: lit ? c.highlight : const Color(0x00000000),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(26, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: RetroDesktopSpacing.s6,
              vertical: RetroDesktopSpacing.s4,
            ),
            child: Row(
              spacing: RetroDesktopSpacing.s8,
              children: [
                SizedBox(
                  width: scaler.scale(22),
                  height: scaler.scale(12),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: Border.all(color: c.outline),
                    ),
                    child: free
                        ? ColoredBox(color: c.paper)
                        : CustomPaint(
                            painter: _SwatchPainter(
                              part.color ??
                                  c.chartTones[i % c.chartTones.length],
                              c.paper,
                              i,
                            ),
                          ),
                  ),
                ),
                // The amount goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: RetroDesktopSpacing.s8,
                    children: [
                      Text(part.label, style: style),
                      Text(part.valueText, style: style),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.tone, this.paper, this.index);

  final Color tone, paper;
  final int index;

  @override
  void paint(Canvas canvas, Size size) =>
      retroDesktopPaintBar(canvas, Offset.zero & size, tone, paper, index);

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.tone != tone || old.paper != paper || old.index != index;
}
