// Comic's side sheet, popover and hover card. ui_core runs the route and the anchoring; each surface is a Comic
// panel with the shape scheme's corners.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'layout.dart';
import 'raised.dart';
import 'rows.dart';
import 'styled.dart';
import 'theme.dart';
import 'parts/style_guard.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';
import 'parts/lettered.dart';

/// Raises [builder]'s [ComicSheet] from the screen's side: the end edge unless [edge] says otherwise. A tap on the
/// scrim or a drag toward the edge closes it. Completes with what the sheet popped.
///
/// ```dart
/// showComicSheet<void>(context, builder: (_) => const ComicSheet(title: Text('Filters'), child: Text('Only unread')))
/// ```
Future<T?> showComicSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 384,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  String? closeLabel,
  String? label,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carry = comicCarryTo(context, navigator);
  return navigator.push<T>(
    // The page behind is screened with dots (law 1), as behind every raised layer of Comic's.
    RawSideSheetRoute<T>(
      barrierBuilder: (context, animation) => ComicScreenScrim(
        animation: animation,
        color: ComicTheme.of(context).colors.scrim,
      ),
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierLabel:
          closeLabel ?? RawWidgetsLocalizations.of(context).closeButtonLabel,
      semanticLabel: label,
      builder: (context, sheet) => carry(context, Builder(builder: builder)),
    ),
  );
}

/// The drawn panel a side sheet holds: a title and a close at its head, words that scroll, and actions along its foot.
/// It stands clear of the screen's edges so every corner of the shape family shows.
///
/// ```dart
/// ComicSheet(title: Text('Filters'), child: Text('Only unread'))
/// ```
class ComicSheet extends StatelessWidget {
  /// Creates a side sheet's surface.
  const ComicSheet({
    super.key,
    this.style,
    this.title,
    required this.child,
    this.actions = const [],
    this.onClose,
    this.closeLabel,
    this.showClose = true,
  });

  /// The sheet's name, read as the route's name.
  final Widget? title;

  /// What the sheet says; it scrolls past the screen.
  final Widget child;

  /// Buttons along the foot.
  final List<Widget> actions;

  /// What the close does; null pops the route.
  final VoidCallback? onClose;

  /// What a screen reader calls the close.
  final String? closeLabel;

  /// Whether the close shows when [onClose] is null.
  final bool showClose;

  /// Appearance above the component theme.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.sheetStyle], const {});
    final rim = comicBorderSide(t, look, t.colors.nightLine, 3);
    final shape = (comicPartShape(
      t,
      look,
      RawCorner.large,
    )).copyWith(side: rim);
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(ComicSpace.gap),
      child: child,
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ComicSpace.close),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? t.colors.card,
            shape: shape,
          ),
          child: Padding(
            padding: shape.dimensions.add(
              look.padding(Directionality.of(context)) ??
                  EdgeInsets.all(rim.width + 6),
            ),
            child: LayoutBuilder(
              builder: (context, box) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null || onClose != null || showClose)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        8,
                        8,
                        8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: title == null
                                ? const SizedBox.shrink()
                                : Semantics(
                                    header: true,
                                    namesRoute: true,
                                    child: comicText(
                                      title!,
                                      comicDisplayFor(
                                        (comicTextOf(title) ?? ''),
                                        t.type.panel,
                                        locale: Localizations.maybeLocaleOf(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          if (onClose != null || showClose)
                            ComicIconButton(
                              const ComicGlyph(RawGlyph.close),
                              semanticLabel:
                                  closeLabel ??
                                  RawWidgetsLocalizations.of(context)
                                      .closeButtonLabel,
                              onPressed:
                                  onClose ??
                                  () => Navigator.of(context).maybePop(),
                            ),
                        ],
                      ),
                    ),
                  if (box.hasBoundedHeight)
                    Flexible(
                      fit: box.hasTightHeight ? FlexFit.tight : FlexFit.loose,
                      child: body,
                    )
                  else
                    body,
                  if (actions.isNotEmpty)
                    ComicRuled(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          ComicSpace.gap,
                          ComicSpace.near,
                          ComicSpace.gap,
                          ComicSpace.gap,
                        ),
                        child: ComicColumn(
                          gap: 8,
                          skipEmpty: true,
                          children: actions,
                        ),
                      ),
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(StringProperty('closeLabel', closeLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'showClose',
          value: showClose,
          ifFalse: 'showClose: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

Widget _panel(
  RawPopoverInfo info,
  double width,
  EdgeInsetsGeometry padding,
  Widget child, {
  ComicStyle? style,
}) => ScaleTransition(
  // A short pop from its top, opaque from the first frame: nothing fades (law 6).
  scale: Tween<double>(begin: .92, end: 1).animate(info.animation),
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: info.maxSize.height,
      maxWidth: math.min(width, info.maxSize.width),
    ),
    child: Builder(
      builder: (context) {
        final layered = ComicStyle.layered([
          style,
          ComicTheme.of(context).components.popoverStyle,
        ]);
        return ComicRaisedFrame(
          style: layered,
          padding:
              comicStyleOf([
                layered,
              ], const {}).padding(Directionality.of(context)) ??
              padding,
          child: SingleChildScrollView(child: child),
        );
      },
    ),
  ),
);

/// A small raised panel that opens from whatever [anchorBuilder] draws, pressed: a filter, a colour, a few settings.
/// Press its anchor again, press away or Escape to close it. For a list of commands use a menu; for a modal question, a
/// dialog.
///
/// ```dart
/// ComicPopover(anchorBuilder: (context, a) => ComicButton(onPressed: a.toggle, child: Text('Filter')), builder: (context, close) => Text('Only unread'))
/// ```
class ComicPopover extends StatelessWidget {
  /// Creates a [ComicPopover].
  const ComicPopover({
    super.key,
    this.style,
    required this.anchorBuilder,
    required this.builder,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.width = 320,
    this.semanticLabel,
    this.controller,
    this.onOpenChanged,
  });

  /// This popover's style, over [ComicComponentThemes.popoverStyle]: the raised panel (fill, side, shape) and its padding.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// Draws what opens it: call the anchor's `toggle` when pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor)
  anchorBuilder;

  /// Draws what the panel holds; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  /// Which side of the anchor it opens on, space allowing.
  final RawPopoverSide side;

  /// How it lines up with the anchor.
  final RawPopoverAlign align;

  /// The panel's greatest width.
  final double width;

  /// What a screen reader calls the panel.
  final String? semanticLabel;

  /// Opens and closes it from elsewhere.
  final MenuController? controller;

  /// Told when it opens and closes.
  final ValueChanged<bool>? onOpenChanged;

  @override
  Widget build(BuildContext context) => RawPopover(
    controller: controller,
    onOpenChanged: onOpenChanged,
    semanticLabel: semanticLabel,
    // A panel of its own width ([width]), not a list: it does not take a wide anchor's width.
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: 8,
      matchAnchorWidth: false,
    ),
    anchorBuilder: anchorBuilder,
    overlayBuilder: (context, info) => comicOnPage(
      ComicLettered.pageOf(context),
      Builder(
        builder: (context) => _panel(
          info,
          width,
          const EdgeInsets.all(ComicSpace.gap),
          builder(context, info.close),
          style: style,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, VoidCallback close)
        >.has('builder', builder),
      )
      ..add(
        EnumProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.below,
        ),
      )
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: 320))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      );
  }
}

/// A card that comes up while the pointer rests on [child], or the keyboard is on it, and goes when it leaves: more
/// about a name, without a press. What it says must also be reachable some other way; touch gets it on a long press.
///
/// ```dart
/// ComicHoverCard(card: Text('Inker, issue 12 on'), child: ComicLink(Text('Ada'), onPressed: open))
/// ```
class ComicHoverCard extends StatelessWidget {
  /// Creates a [ComicHoverCard].
  const ComicHoverCard({
    super.key,
    this.style,
    required this.child,
    required this.card,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.width = 280,
    this.semanticLabel,
  });

  /// This hover card's style, over [ComicComponentThemes.popoverStyle]: the raised panel (fill, side, shape) and its padding.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// What the pointer rests on.
  final Widget child;

  /// What comes up.
  final Widget card;

  /// Which side of [child] it comes up on, space allowing.
  final RawPopoverSide side;

  /// How it lines up with [child].
  final RawPopoverAlign align;

  /// The card's greatest width.
  final double width;

  /// What a screen reader calls the card.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    semanticLabel: semanticLabel,
    // A panel of its own width ([width]), not a list: it does not take a wide anchor's width.
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: 8,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => comicOnPage(
      ComicLettered.pageOf(context),
      _panel(
        info,
        width,
        const EdgeInsets.all(ComicSpace.gap),
        card,
        style: style,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        EnumProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.below,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// One step of a [ComicTour]: the part it points at and what its card says.
@immutable
class ComicTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const ComicTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part the step points at; null: no part.
  final GlobalKey? target;

  /// What the step is about: its card's title, and the name a screen reader
  /// hears with the step's place ("Search, Step 1 of 3").
  final String title;

  /// What the card says.
  final String body;

  /// A picture over the title; null: none.
  final Widget? media;

  /// The side of the target the card stands on; it flips to the other side
  /// when that one lacks room.
  final RawPopoverSide side;

  /// Whether the target takes pointers through the spotlight.
  final bool targetInteractive;
}

/// A tour: walks a person through a screen a step at a time, each part it points at lifted out of the
/// screen in a spotlight inked round like a panel, and the popover's raised
/// panel beside it with the step's place, its title lettered and its words,
/// and Skip, Back and Next as Comic's text button, button and filled button.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [ComicTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// ComicTour(steps: [ComicTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class ComicTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const ComicTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<ComicTourStep> steps;

  /// The step shown; null: no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done ends the tour on its last step.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour early.
  final VoidCallback? onSkip;

  /// The screen the tour walks.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: ComicSpace.close,
              margin: ComicSpace.close,
            ),
            padding: const EdgeInsets.all(ComicSpace.close),
            radius: t.shapeScheme.corners.medium,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) => Stack(
        fit: StackFit.expand,
        children: [
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
          // The spotlight inked round, as a panel is.
          if (hole != null)
            Positioned.fromRect(
              rect: hole,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: c.outline, width: t.stroke),
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
            ),
        ],
      ),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// The widest a tour's card stands.
const double _tourWidth = 320;

// A step's card: the popover's raised panel, inked and dropped on its shadow,
// holding the step's place, its title lettered, its words and its buttons.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final ComicTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final words = RawWidgetsLocalizations.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In a short window the words scroll, the buttons stay in view.
        Flexible(
          child: SingleChildScrollView(
            // Each step starts at its top.
            key: ValueKey(tour.step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tour.stepLabel,
                  style: t.type.meta.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: ComicSpace.tight),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: ComicSpace.close),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: comicDisplayFor(
                      step.title,
                      t.type.item,
                      locale: Localizations.maybeLocaleOf(context),
                    ),
                  ),
                ),
                const SizedBox(height: ComicSpace.tight),
                Text(step.body, style: t.type.body),
              ],
            ),
          ),
        ),
        const SizedBox(height: ComicSpace.gap),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: ComicSpace.close,
          runSpacing: ComicSpace.close,
          children: [
            if (!tour.isLast)
              ComicButton.text(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              ComicButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            ComicButton.filled(
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: tour.next,
              child: Text(
                tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth < _tourWidth ? box.maxWidth : _tourWidth;
        return SizedBox(
          width: width,
          child: ComicRaisedFrame(
            style: ComicStyle.layered([t.components.popoverStyle]),
            padding: const EdgeInsets.all(ComicSpace.gap),
            child: content,
          ),
        );
      },
    );
  }
}
