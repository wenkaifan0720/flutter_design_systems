import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/cap.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/keys.dart';
import '../../parts/solid.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// One act of a [FrostedButtonGroup]: its [label] (spoken, and printed
/// unless it has only an [icon]), what a press does, and whether it is
/// [selected] (a group that toggles a view).
class FrostedButtonGroupItem {
  /// An act named [label].
  const FrostedButtonGroupItem({
    required this.label,
    this.icon,
    this.onPressed,
    this.selected,
    this.showLabel = true,
    this.key,
  });

  /// The act's words.
  final Widget label;

  /// Its glyph, before the text.
  final Widget? icon;

  /// What a press does; null makes this act inert.
  final VoidCallback? onPressed;

  /// Whether it stands chosen; null for a plain act.
  final bool? selected;

  /// Whether the text is printed (an icon-only act keeps them spoken).
  final bool showLabel;

  /// A key for its target.
  final Key? key;
}

/// Acts that belong together on one glass capsule (a toolbar's undo and
/// redo, a zoom out and in, bold, italic and underline): the brighter
/// glass with its rim of light and hairline edge round all of them, a
/// hairline between each two, each act its glyph and word in the text colour, 44
/// tall, the chosen one on the tint. Acts too wide for their row scroll
/// along the capsule.
///
/// It is a toolbar: one Tab stop, Tab entering on the act last used, else
/// the first, and the next Tab leaving. Left and Right move between the
/// acts, round the ends, mirrored right to left; Home and End go to the
/// first and the last; acts that are off are passed over. A screen reader
/// hears one toolbar named by [semanticLabel].
///
/// ```dart
/// FrostedButtonGroup(items: [FrostedButtonGroupItem(label: Text('Undo'), icon: Icon(FrostedGlyphs.back), showLabel: false, onPressed: undo), FrostedButtonGroupItem(label: Text('Redo'), icon: Icon(FrostedGlyphs.forward), showLabel: false, onPressed: redo)])
/// ```
class FrostedButtonGroup extends StatelessWidget {
  /// A group of [items].
  const FrostedButtonGroup({
    required this.items,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The acts, start to end.
  final List<FrostedButtonGroupItem> items;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// This part's style, over the theme's `components.buttonGroup`: its own
  /// surface's fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.buttonGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final side = t.controlHeights.atDensity(t.density).medium;
    // Taller as its words grow with the reader's text size.
    final h = frostedGrownHeight(context, side, t.textTheme.labelLarge);
    // An app's outline for the group: a chosen item's plate runs concentric
    // inside it, the group's side less (it pushes the items in); nothing
    // given, the look's pill.
    final group = FrostedStyleLayers(
      style,
      t.components.buttonGroup,
      const <WidgetState>{},
      t,
    );
    final plate = group.within(
      FrostedCorners.full,
      own: h / 2,
      by: frostedSideWidth(group.side),
      height: h,
    );
    final rule = ColoredBox(color: t.colorScheme.border);
    final children = <Widget>[];
    for (final (i, item) in items.indexed) {
      if (i > 0) {
        children.add(
          SizedBox(width: FrostedStrokes.hairline, height: h * .5, child: rule),
        );
      }
      final enabled = item.onPressed != null;
      final ink = t.colorScheme.textPrimary;
      Widget face = Container(
        height: h,
        constraints: BoxConstraints(minWidth: side),
        padding: EdgeInsets.symmetric(
          horizontal: item.showLabel ? FrostedSpacing.s14 : FrostedSpacing.s10,
        ),
        decoration: item.selected == true
            ? ShapeDecoration(
                shape: plate ?? FrostedCorners.full,
                color: t.glass.tint,
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: FrostedSpacing.s6,
          children: [
            if (item.icon case final icon?)
              IconTheme.merge(
                data: IconThemeData(
                  size: FrostedChromeMetrics.buttonGlyph,
                  color: ink,
                ),
                child: icon,
              ),
            if (item.showLabel || item.icon == null)
              frostedText(
                context,
                item.label,
                t.textTheme.labelLarge.c(ink),
                maxLines: 1,
              ),
          ],
        ),
      );
      face = FrostedDim(off: !enabled, child: face);
      children.add(
        FrostedPressable(
          key: item.key,
          onPressed: item.onPressed,
          semanticLabel: frostedPlainText(item.label),
          selected: item.selected,
          radius: FrostedStyleLayers.radiusOf(plate, h, h / 2),
          shape: plate,
          child: face,
        ),
      );
    }
    return RawToolbar(
      semanticLabel: semanticLabel,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(h / 2),
        color: frostedWash(context, t.glass.fillHigh),
        edge: t.glass.edge,
        sheen: t.glass.rim,
        // Acts too wide for their row (long words, large text) scroll along
        // the capsule, cut at its rounded ends, rather than spill out of it.
        child: ClipRRect(
          borderRadius: BorderRadius.circular(h / 2),
          // No scrollbar over the acts, as over a strip of tabs.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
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
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedButtonGroupItem>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A key of the keyboard, as a shortcut names it (⌘, K, Esc): a keycap of
/// the brighter glass in its hairline (no foot: light falls from above), the
/// key's [label] in the small mono type. [FrostedKbd.combo] sets several
/// keys pressed together with a quiet plus between. Read aloud as its
/// words ([semanticsLabel] for a glyph: "Command").
///
/// ```dart
/// FrostedKbd('Esc')
/// ```
///
/// ```dart
/// FrostedKbd.combo(['⌘', 'K'], semanticsLabel: 'Command K')
/// ```
class FrostedKbd extends StatelessWidget {
  /// One key.
  const FrostedKbd(String label, {this.semanticsLabel, this.style, super.key})
    : keys = const [],
      _label = label;

  /// Keys pressed together.
  const FrostedKbd.combo(
    this.keys, {
    this.semanticsLabel,
    this.style,
    super.key,
  }) : _label = null;

  final String? _label;

  /// The keys of a combination, in the order they are held.
  final List<String> keys;

  /// What a screen reader says; null says the keys.
  final String? semanticsLabel;

  /// This part's style, over the theme's `components.kbd`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.kbd],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Directionality(
    // Figures, codes and marks read left to right in any language.
    textDirection: TextDirection.ltr,
    child: Builder(builder: _ltrBuild),
  );

  Widget _ltrBuild(BuildContext context) {
    final t = context.frostedTheme;
    Widget cap(String key) {
      final r = t.corner(RawCorner.small, FrostedCorners.r10);
      return Container(
        constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
        padding: const EdgeInsets.symmetric(horizontal: FrostedSpacing.s6),
        decoration: BoxDecoration(
          color: frostedWash(context, t.glass.fillHigh),
          borderRadius: BorderRadius.circular(r.clamp(4, 8)),
          border: Border.all(
            color: t.glass.edge,
            width: FrostedStrokes.hairline,
          ),
        ),
        // As wide as its key: a lone keycap in a wrap or a column is
        // offered the whole width, and an aligned box would take it. Its
        // word stands on the cap's glass: the glass's ink where the page's
        // takes the backdrop's (FrostedPageForeground).
        child: FrostedPageForegroundScope.onFill(
          context,
          Center(
            widthFactor: 1,
            heightFactor: 1,
            child: FrostedKeys(
              key,
              style: t.textTheme.monoSmall.c(t.colorScheme.textPrimary),
            ),
          ),
        ),
      );
    }

    final label = _label;
    final words = [
      for (final key in label == null ? keys : [label])
        frostedKeysSpoken(key, RawWidgetsLocalizations.of(context)),
    ].join(' ');
    return Semantics(
      label: semanticsLabel ?? words,
      excludeSemantics: true,
      child: label != null
          ? cap(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedSpacing.s4,
              children: [
                for (final (i, k) in keys.indexed) ...[
                  if (i > 0)
                    Text(
                      '+',
                      style: FrostedTheme.pageOf(context).textTheme.monoSmall.c(
                        FrostedTheme.pageOf(context).colorScheme.textTertiary,
                      ),
                    ),
                  cap(k),
                ],
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        StringProperty('semanticsLabel', semanticsLabel, defaultValue: null),
      );
  }
}
