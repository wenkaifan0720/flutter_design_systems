/// A panel at the side of the screen, and cards that open beside a control.
library;

import 'package:flutter/foundation.dart';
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

/// A panel at the side of the screen, as tall as the screen, for details,
/// filters or settings. Open it with [showMinimalSheet]. From the bottom use a
/// `MinimalBottomSheet`.
///
/// ```dart
/// showMinimalSheet<void>(context, title: Text('Filters'), builder: (context) => filters)
/// ```
class MinimalSheet extends StatelessWidget {
  /// A panel with [child].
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

  /// What it holds. It scrolls.
  final Widget child;

  /// The title.
  final Widget? title;

  /// A second text beside the title, such as the name of a project.
  final Widget? subtitle;

  /// The side it stands on: [MinimalSide.start] or [MinimalSide.end].
  final MinimalSide side;

  /// The second button at the bottom, such as one to cancel.
  final MinimalSheetAction? leading;

  /// The main button at the bottom.
  final MinimalSheetAction? trailing;

  /// Called by the close button; null closes the page or the sheet it is in.
  final VoidCallback? onClose;

  /// Its style, over [MinimalComponentThemes.sheet]. A `shape` only counts for
  /// the corners away from the edge of the screen; `padding` is around [child].
  ///
  /// Doesn't use `foregroundColor`, `textStyle`, `iconSize`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// [shape] without the corners at the edge of the screen.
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
      DefaultTextStyle(
        style: minimalMaterialBody(context.minimalTheme),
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

/// Opens a [MinimalSheet] at the [side] of the screen, over the app. A tap
/// outside, a drag, Escape or its button closes it. Returns what it was closed
/// with.
///
/// [width] is its width; on a phone it leaves a strip of the page free.
///
/// [subtitle] is a second text beside the title, such as the name of a project.
/// [trailing] is the main button at the bottom. [leading] is the second button,
/// such as one to cancel.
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
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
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
      builder: (context, sheet) => themes.wrap(
        MinimalSheet(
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
    ),
  );
}

/// The side of a control where a card opens, or the side of the screen for a
/// [MinimalSheet].
enum MinimalSide {
  /// Above it.
  top,

  /// Below it, or above it when there is no room.
  bottom,

  /// Before it: on the left in English.
  start,

  /// After it: on the right in English.
  end,
}

RawPopoverSide _side(MinimalSide side) => switch (side) {
  MinimalSide.bottom => RawPopoverSide.below,
  MinimalSide.top => RawPopoverSide.above,
  MinimalSide.start => RawPopoverSide.start,
  MinimalSide.end => RawPopoverSide.end,
};

/// A small card that a button opens beside itself, such as options or a short
/// form. Escape or a tap outside closes it.
///
/// ```dart
/// MinimalPopover(anchor: (context, toggle, open) => MinimalButton(variant: MinimalButtonVariant.secondary, onPressed: toggle, child: const Text('Filters')), content: (context, close) => filters)
/// ```
class MinimalPopover extends StatelessWidget {
  /// A card that opens from [anchor].
  const MinimalPopover({
    super.key,
    required this.anchor,
    required this.content,
    this.side = MinimalSide.bottom,
    this.align = RawPopoverAlign.start,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// Builds the button. Call `toggle` when it is pressed; `open` is whether the
  /// card is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  anchor;

  /// Builds what the card holds; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The side of the button where the card opens.
  final MinimalSide side;

  /// How the card lines up with the button. Use the end for a button at the end
  /// of a page.
  final RawPopoverAlign align;

  /// The width of the card.
  final double width;

  /// The name of the card for a screen reader.
  final String? semanticLabel;

  /// The style of the card, over [MinimalComponentThemes.menu].
  ///
  /// Doesn't use `foregroundColor`, `iconSize`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    // The card keeps its own [width], whatever opens it.
    placement: RawPopoverPlacement(
      side: _side(side),
      align: align,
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
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: 280))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A card that shows while the mouse rests on [child], such as a person's
/// details behind a name. On a phone a long press opens it.
///
/// Don't put anything in it that can't be found elsewhere.
///
/// ```dart
/// MinimalHoverCard(card: personCard, child: MinimalLink(Text('@ana'), onPressed: openProfile))
/// ```
class MinimalHoverCard extends StatelessWidget {
  /// A card for [child].
  const MinimalHoverCard({
    super.key,
    required this.child,
    required this.card,
    this.side = MinimalSide.bottom,
    this.width = 280,
    this.style,
  });

  /// What the card is about: a link, a name or an avatar.
  final Widget child;

  /// What the card holds.
  final Widget card;

  /// The side of [child] where the card opens.
  final MinimalSide side;

  /// The width of the card.
  final double width;

  /// The style of the card, over [MinimalComponentThemes.menu].
  ///
  /// Doesn't use `foregroundColor`, `iconSize`, `overlayColor` and
  /// `tapTargetSize`.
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
