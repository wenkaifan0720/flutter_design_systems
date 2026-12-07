/// A sheet from the side of the screen, a popover under its button and a
/// card shown while a pointer rests on a link, painted on ui_core's side
/// sheet and anchored overlay.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/kit_paint.dart';
import '../helpers/sheet_header.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'icon_button.dart';
import 'sheet.dart';

/// A panel the full height of the screen, from its start or end edge: a
/// record's details beside a list, filters, settings, a phone's navigation.
/// The surface with a border on its inner edge and the large shadow, square:
/// it runs from the screen's top edge to its bottom, where a round corner
/// would expose the shadow behind it. A
/// style's shape rounds its inner corners alone. A header prints [title] (and [subtitle]
/// as its pill) with a close button; [child] scrolls under it, and the
/// footer holds [leading] and [trailing] over a hairline.
///
/// Shown by [showMinimalSheet]; composed in a page it is a static panel.
/// [style] dresses it, over `components.sheet`.
///
/// ```dart
/// showMinimalSheet<void>(context, title: Text('Filters'), builder: (context) => filters)
/// ```
class MinimalSheet extends StatelessWidget {
  /// A side panel holding [child].
  const MinimalSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.side = MinimalSide.end,
    this.leading,
    this.trailing,
    this.onClose,
    this.style,
  }) : assert(
         side == MinimalSide.start || side == MinimalSide.end,
         'a side sheet stands on the start or the end',
       );

  /// The content, scrolling under the header.
  final Widget child;

  /// What the sheet is.
  final Widget? title;

  /// What it acts in (a project, a team), the header's pill.
  final Widget? subtitle;

  /// The edge it stands on: [MinimalSide.start] or [MinimalSide.end].
  final MinimalSide side;

  /// The footer's secondary action.
  final MinimalSheetAction? leading;

  /// The footer's confirming action.
  final MinimalSheetAction? trailing;

  /// The close button's press; null pops the route it stands in.
  final VoidCallback? onClose;

  /// Its style, over `components.sheet`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final MinimalStyle? style;

  /// [shape] with only the corners on the [onLeft] panel's inner edge.
  static OutlinedBorder _inner(OutlinedBorder shape, {required bool onLeft}) {
    BorderRadius keep(BorderRadiusGeometry r) {
      final c = r.resolve(TextDirection.ltr);
      return onLeft
          ? BorderRadius.only(topRight: c.topRight, bottomRight: c.bottomRight)
          : BorderRadius.only(topLeft: c.topLeft, bottomLeft: c.bottomLeft);
    }

    return switch (shape) {
      final RoundedRectangleBorder s => s.copyWith(
        borderRadius: keep(s.borderRadius),
      ),
      final BeveledRectangleBorder s => s.copyWith(
        borderRadius: keep(s.borderRadius),
      ),
      final ContinuousRectangleBorder s => s.copyWith(
        borderRadius: keep(s.borderRadius),
      ),
      final RoundedSuperellipseBorder s => s.copyWith(
        borderRadius: keep(s.borderRadius),
      ),
      _ => const RoundedRectangleBorder(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.sheet], const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final onLeft = (side == MinimalSide.start) != rtl;
    final own = so.shape ?? so.radiusOutline(t);
    // A style's own corners (its `shape`, `borderRadius` or `corners`)
    // round the inner edge alone; the outer edge stands square on the
    // screen's.
    final held = so.heldCorners(t, RawCorner.none);
    final OutlinedBorder shape = own != null
        ? _inner(own, onLeft: onLeft)
        : held == null
        ? const RoundedRectangleBorder()
        : t.shapeScheme.corners.borderOf(
            side == MinimalSide.start
                ? RawCorners(topEnd: held.topEnd, bottomEnd: held.bottomEnd)
                : RawCorners(
                    topStart: held.topStart,
                    bottomStart: held.bottomStart,
                  ),
          );
    final leading = this.leading;
    final trailing = this.trailing;
    // A style's `minimumSize`, `fixedSize` and `maximumSize` hold the
    // panel composed in a page (the route's width already holds them).
    return so.sized(
      Material(
        type: MaterialType.transparency,
        textStyle: minimalMaterialBody(context.minimalTheme),
        child: DecoratedBox(
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? t.card,
            side: so.borderSide(t.border, t.borderWidth),
            shadows: so.lift(t, t.shadowLg),
          ),
          child: minimalClip(
            shape,
            child: SafeArea(
              left: onLeft,
              right: !onLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox.square(dimension: MinimalSpacing.s4),
                  MinimalSheetHeader(
                    title: title,
                    scope: subtitle,
                    close: MinimalIconButton(
                      const MinimalGlyph(RawGlyph.close),
                      semanticLabel: MinimalLocalizations.of(context).close,
                      variant: MinimalIconButtonVariant.ghost,
                      onPressed:
                          onClose ?? () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding:
                          so.paddingIn(context) ??
                          const EdgeInsets.symmetric(
                            horizontal: MinimalChromeMetrics.sheetPad,
                          ),
                      child: child,
                    ),
                  ),
                  if (leading != null || trailing != null)
                    Container(
                      margin: const EdgeInsets.fromLTRB(
                        MinimalChromeMetrics.sheetPad,
                        MinimalSpacing.s12,
                        MinimalChromeMetrics.sheetPad,
                        MinimalSpacing.s12,
                      ),
                      padding: const EdgeInsets.only(top: MinimalSpacing.s12),
                      decoration: BoxDecoration(border: Border(top: t.rule)),
                      child: MinimalSheetFooter(
                        leading: leading,
                        trailing: trailing,
                      ),
                    )
                  else
                    const SizedBox.square(
                      dimension: MinimalChromeMetrics.sheetPad,
                    ),
                ],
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
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(
        EnumProperty<MinimalSide>('side', side, defaultValue: MinimalSide.end),
      )
      ..add(
        DiagnosticsProperty<MinimalSheetAction>(
          'leading',
          leading,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalSheetAction>(
          'trailing',
          trailing,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows a [MinimalSheet] from [side] over the whole app, on a dimmed page:
/// it slides in on a spring with no overshoot, settling in about 180 ms
/// (fades, under Reduce Motion), focus moves into it and back
/// to the opener when it closes; Escape, a tap on the scrim, a drag toward
/// its edge or its close button closes it. [width] is its width, at most
/// the screen less 56 px. The behaviour is ui_core's
/// ([RawSideSheetRoute]); Minimal paints it.
/// Its style reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
///
/// ```dart
/// await showMinimalSheet<void>(context, title: Text('Order #1042'), builder: (context) => details, trailing: MinimalSheetAction(Text('Refund'), onPressed: refund));
/// ```
Future<T?> showMinimalSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Widget? title,
  Widget? subtitle,
  MinimalSide side = MinimalSide.end,
  double width = 380,
  MinimalSheetAction? leading,
  MinimalSheetAction? trailing,
  MinimalStyle? style,
}) {
  assert(
    side == MinimalSide.start || side == MinimalSide.end,
    'a side sheet comes from the start or the end',
  );
  final t = context.minimalTheme;
  final words = MinimalLocalizations.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: const RawMotion.spring(
        dampingRatio: MinimalChromeMetrics.routeDamping,
        stiffness: MinimalChromeMetrics.sheetStiffness,
      ),
      edge: side == MinimalSide.start ? RawSheetEdge.start : RawSheetEdge.end,
      // A style's `minimumSize`, `fixedSize` and `maximumSize` hold
      // [width].
      width: RawStyleOf([
        style,
        t.components.sheet,
      ], const {}).boxSize(Size(width, 0)).width,
      barrierColor: t.overlay,
      barrierLabel: words.close,
      semanticLabel: minimalSlotText(title),
      builder: (context, sheet) => MinimalSheet(
        title: title,
        subtitle: subtitle,
        side: side,
        leading: leading,
        trailing: trailing,
        onClose: sheet.close,
        style: style,
        child: Builder(builder: builder),
      ),
    ),
  );
}

/// The edge of an anchor where a popover or hover card opens.
/// Side sheets use the start or end edge of the screen.
enum MinimalSide {
  /// Over it.
  top,

  /// Under it (over it when there is no space).
  bottom,

  /// Before it in reading order (left in English).
  start,

  /// After it in reading order.
  end,
}

RawPopoverSide _side(MinimalSide side) => switch (side) {
  MinimalSide.bottom => RawPopoverSide.below,
  MinimalSide.top => RawPopoverSide.above,
  MinimalSide.start => RawPopoverSide.start,
  MinimalSide.end => RawPopoverSide.end,
};

/// A small card a button opens beside itself: a filter's options, a date
/// and its note, a share link, a short form. Minimal's floating panel (the
/// surface on `components.menu`'s shape, else `shapes.medium`, with the
/// border and the menu's shadow), [width] wide, padded 12 px; it fades in and
/// slides 4 px from its anchor.
///
/// [anchor] paints the button: give its press `toggle`, and `open` to
/// whatever shows it open. Focus moves into the card and Tab stays there;
/// Escape or a tap outside closes it and focus goes back to the button.
/// [content] gets a `close` for a Done or Apply inside. The behaviour is
/// ui_core's ([RawPopover]); Minimal paints it.
///
/// ```dart
/// MinimalPopover(anchor: (context, toggle, open) => MinimalButton(variant: MinimalButtonVariant.secondary, onPressed: toggle, child: const Text('Filters')), content: (context, close) => filters)
/// ```
class MinimalPopover extends StatelessWidget {
  /// A popover opened from [anchor].
  const MinimalPopover({
    super.key,
    required this.anchor,
    required this.content,
    this.side = MinimalSide.bottom,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// Paints the button that opens it.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  anchor;

  /// Paints the card's content; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Where it opens.
  final MinimalSide side;

  /// The card's width.
  final double width;

  /// What a screen reader calls the card.
  final String? semanticLabel;

  /// The card's style, over `components.menu`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    // The card keeps its own [width], whatever opens it.
    placement: RawPopoverPlacement(
      side: _side(side),
      gap: 6,
      matchAnchorWidth: false,
    ),
    semanticLabel: semanticLabel,
    anchorBuilder: (context, a) => anchor(context, a.toggle, a.isOpen),
    overlayBuilder: (context, info) => minimalKitPresence(
      context,
      info,
      MinimalKitPanel(
        style: style,
        width: width,
        maxHeight: info.maxSize.height,
        padding: const EdgeInsets.all(MinimalSpacing.s12),
        child: SingleChildScrollView(child: content(context, info.close)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, VoidCallback close)
        >.has('content', content),
      )
      ..add(
        EnumProperty<MinimalSide>(
          'side',
          side,
          defaultValue: MinimalSide.bottom,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: 280))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A preview shown while a pointer rests on [child], or the keyboard is on
/// it: a person's card behind a name, a link's page, an issue's summary.
/// The same floating panel as [MinimalPopover], [width] wide, padded
/// 12 px; it opens after 0.7 s and stays while the pointer travels into
/// it. A long press opens it on touch.
///
/// It only previews: what it says must be reachable some other way (the
/// link's own page), and focus stays on [child]. The behaviour is ui_core's
/// ([RawPopover], hover); Minimal paints it.
///
/// ```dart
/// MinimalHoverCard(card: personCard, child: MinimalLink(Text('@ana'), onPressed: openProfile))
/// ```
class MinimalHoverCard extends StatelessWidget {
  /// A hover card over [child].
  const MinimalHoverCard({
    super.key,
    required this.child,
    required this.card,
    this.side = MinimalSide.bottom,
    this.width = 280,
    this.style,
  });

  /// What it previews: a link, a name, an avatar.
  final Widget child;

  /// The preview.
  final Widget card;

  /// Where it opens.
  final MinimalSide side;

  /// Its width.
  final double width;

  /// Its style, over `components.menu`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    // The card keeps its own [width], whatever opens it.
    placement: RawPopoverPlacement(
      side: _side(side),
      gap: 6,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, a) => child,
    overlayBuilder: (context, info) => minimalKitPresence(
      context,
      info,
      MinimalKitPanel(
        style: style,
        width: width,
        maxHeight: info.maxSize.height,
        padding: const EdgeInsets.all(MinimalSpacing.s12),
        child: card,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<MinimalSide>(
          'side',
          side,
          defaultValue: MinimalSide.bottom,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: 280))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
