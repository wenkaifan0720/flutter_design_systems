import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/panel.dart';
import '../../theme.dart';
import '../../parts/styled.dart';
import '../button/button.dart';

/// A panel of the look's glass that a control opens beside itself
/// (`showPopover`, shadcn's Popover): [builder] paints the control and
/// calls the [MenuController]'s `open`, `close` or `toggle`; [content] is
/// what the panel holds (a short form, a filter, details). The panel takes
/// the side with space ([placement], below by default), grows in on a
/// spring, holds Tab inside it, and closes on Escape or a tap outside,
/// focus going back to the control. ui_core's [RawPopover] is
/// the behaviour; this paints it.
///
/// ```dart
/// FrostedPopover(semanticLabel: 'Filter', builder: (context, controller, _) => FrostedButton.glass(onPressed: () => controller.isOpen ? controller.close() : controller.open(), child: Text('Filter')), content: Column(mainAxisSize: MainAxisSize.min, children: [FrostedSwitchRow(label: Text('Only unread'), value: unread, onChanged: setUnread)]))
/// ```
class FrostedPopover extends StatelessWidget {
  /// A popover opened by [builder]'s control, holding [content].
  const FrostedPopover({
    required this.builder,
    required this.content,
    this.child,
    this.width = 288,
    // A panel of its own width, whatever the control it opens from.
    this.placement = const RawPopoverPlacement(gap: 8, matchAnchorWidth: false),
    this.semanticLabel,
    this.controller,
    this.onOpenChanged,
    this.style,
    super.key,
  });

  /// Paints the control that opens the popover.
  final Widget Function(
    BuildContext context,
    MenuController controller,
    Widget? child,
  )
  builder;

  /// Handed to [builder] as it is, so it is not rebuilt with the control.
  final Widget? child;

  /// What the panel holds.
  final Widget content;

  /// The panel's width.
  final double width;

  /// Which side of the control the panel prefers, and how far off.
  final RawPopoverPlacement placement;

  /// What a screen reader calls the panel.
  final String? semanticLabel;

  /// Opens and closes it from outside; null makes its own.
  final MenuController? controller;

  /// Called as the panel opens (true) and closes (false).
  final ValueChanged<bool>? onOpenChanged;

  /// This part's style, over the theme's `components.popover`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.popover],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    return RawPopover(
      controller: controller,
      placement: placement,
      semanticLabel: semanticLabel,
      onOpenChanged: onOpenChanged,
      anchorBuilder: (context, anchor) =>
          builder(context, anchor.controller, child),
      overlayBuilder: (context, info) => FrostedPanel(
        width: width,
        presence: info.animation,
        padding: const EdgeInsets.all(FrostedSpacing.s16),
        child: DefaultTextStyle.merge(
          style: t.textTheme.titleMedium.c(t.colorScheme.textPrimary),
          child: content,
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
      ..add(DoubleProperty('width', width, defaultValue: 288))
      ..add(
        DiagnosticsProperty<RawPopoverPlacement>(
          'placement',
          placement,
          defaultValue: const RawPopoverPlacement(
            gap: 8,
            matchAnchorWidth: false,
          ),
        ),
      )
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

/// A card of details that stands beside [child] while a pointer rests on
/// it (shadcn's HoverCard): a person's name, a link's page. It opens after
/// the pointer has rested 0.7 s and closes 0.3 s after it leaves both the
/// child and the card, so a pointer can travel onto the card; a keyboard
/// reaches it the same way. Pointers only: on a phone it stays shut, so
/// what it says must also be reachable by a tap. ui_core's
/// [RawPopover] (`trigger: hover`) is the behaviour.
///
/// ```dart
/// FrostedHoverCard(content: Text('Maya Chen · Design lead'), child: FrostedLink('@maya', link: '@maya', onPressed: openProfile))
/// ```
class FrostedHoverCard extends StatelessWidget {
  /// A hover card over [child], holding [content].
  const FrostedHoverCard({
    required this.child,
    required this.content,
    this.width = 300,
    // A panel of its own width, whatever the control it opens from.
    this.placement = const RawPopoverPlacement(gap: 8, matchAnchorWidth: false),
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// What the pointer rests on.
  final Widget child;

  /// What the card holds.
  final Widget content;

  /// The card's width.
  final double width;

  /// Which side of [child] the card prefers, and how far off.
  final RawPopoverPlacement placement;

  /// What a screen reader calls the card.
  final String? semanticLabel;

  /// This part's style, over the theme's `components.hoverCard`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.hoverCard],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    return RawPopover(
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: placement,
      semanticLabel: semanticLabel,
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) => FrostedPanel(
        width: width,
        presence: info.animation,
        padding: const EdgeInsets.all(FrostedSpacing.s16),
        child: DefaultTextStyle.merge(
          style: t.textTheme.titleMedium.c(t.colorScheme.textPrimary),
          child: content,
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
      ..add(DoubleProperty('width', width, defaultValue: 300))
      ..add(
        DiagnosticsProperty<RawPopoverPlacement>(
          'placement',
          placement,
          defaultValue: const RawPopoverPlacement(
            gap: 8,
            matchAnchorWidth: false,
          ),
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// One step of a [FrostedTour]: the part it points at and what its card says.
@immutable
class FrostedTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const FrostedTourStep({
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

/// A tour: walks a person through a screen a step at a time, each part it points at lit in a hole in the
/// dialog's scrim, and the look's floating glass panel beside it with the
/// step's place, its title and words, and Skip, Back and Next as the quiet,
/// glass and ink acts.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [FrostedTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// FrostedTour(steps: [FrostedTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class FrostedTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const FrostedTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<FrostedTourStep> steps;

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
    final t = context.frostedTheme;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: FrostedSpacing.s8,
              margin: FrostedSpacing.s8,
            ),
            padding: const EdgeInsets.all(FrostedSpacing.s4),
            radius: t.corner(RawCorner.medium, FrostedCorners.r12),
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: t.materials.scrim),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<FrostedTourStep>('steps', steps))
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

// A step's card: the look's floating glass panel, as a popover stands,
// holding the step's place, its title and words, and its acts.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final FrostedTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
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
                  style: t.textTheme.labelMedium.c(t.colorScheme.textSecondary),
                ),
                const SizedBox(height: FrostedSpacing.s4),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: FrostedSpacing.s8),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: t.textTheme.titleMedium.c(t.colorScheme.textPrimary),
                  ),
                ),
                const SizedBox(height: FrostedSpacing.s4),
                Text(
                  step.body,
                  style: t.textTheme.bodyMedium.c(t.colorScheme.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: FrostedSpacing.s16),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: FrostedSpacing.s8,
          runSpacing: FrostedSpacing.s8,
          children: [
            if (!tour.isLast)
              FrostedButton.quiet(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              FrostedButton.glass(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            FrostedButton(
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
        return FrostedPanel(
          width: width,
          padding: const EdgeInsets.all(FrostedSpacing.s16),
          child: content,
        );
      },
    );
  }
}
