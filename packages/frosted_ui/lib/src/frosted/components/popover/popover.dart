import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/field_room.dart';
import '../../parts/panel.dart';
import '../../theme.dart';
import '../../parts/styled.dart';
import '../button/button.dart';

/// A panel that opens beside a control, for a short form, a filter or details.
/// [builder] builds the control, which calls `open` or `close` of the
/// [MenuController].
///
/// The panel is on the side of [placement], or on the other where there is more
/// space. Tab stays inside it. Escape or a press outside closes it, and the
/// focus goes back to the control.
///
/// ```dart
/// FrostedPopover(semanticLabel: 'Filter', builder: (context, controller, _) => FrostedButton.glass(onPressed: () => controller.isOpen ? controller.close() : controller.open(), child: Text('Filter')), content: Column(mainAxisSize: MainAxisSize.min, children: [FrostedSwitchRow(label: Text('Only unread'), value: unread, onChanged: setUnread)]))
/// ```
class FrostedPopover extends StatelessWidget {
  /// A panel with [content] for the control of [builder].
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

  /// Builds the control.
  final Widget Function(
    BuildContext context,
    MenuController controller,
    Widget? child,
  )
  builder;

  /// A widget for [builder] that isn't built again with the control.
  final Widget? child;

  /// What is in the panel.
  final Widget content;

  /// The width of the panel.
  final double width;

  /// The side of the control and the distance from it.
  final RawPopoverPlacement placement;

  /// The name of the panel for a screen reader.
  final String? semanticLabel;

  /// Opens and closes the panel from outside; null uses its own.
  final MenuController? controller;

  /// Called with whether the panel is open.
  final ValueChanged<bool>? onOpenChanged;

  /// Its style, over [FrostedComponentThemes.popover], for the surface round
  /// it, its text and its icons.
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
      anchorBuilder: (context, anchor) => RawOpener(
        isOpen: anchor.isOpen,
        child: Builder(
          builder: (context) => builder(context, anchor.controller, child),
        ),
      ),
      overlayBuilder: (context, info) => FrostedPanel(
        width: width,
        presence: info.animation,
        padding: const EdgeInsets.all(FrostedSpacing.s16),
        child: RawScrollingBody(
          childMayScroll: true,
          minChildHeight: frostedFieldRoom(context),
          child: DefaultTextStyle.merge(
            style: t.textTheme.titleMedium.c(t.colorScheme.textPrimary),
            child: content,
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

/// A card with details that opens while the pointer is over [child], as on a
/// name. It opens after 0.7 seconds and closes 0.3 seconds after the pointer
/// has left both.
///
/// It also opens when the [child] has the keyboard focus. On a phone a long
/// press opens it, or a press that opens the [controller].
///
/// ```dart
/// FrostedHoverCard(content: Text('Maya Chen · Design lead'), child: FrostedLink('@maya', link: '@maya', onPressed: openProfile))
/// ```
class FrostedHoverCard extends StatelessWidget {
  /// A card with [content] for [child].
  const FrostedHoverCard({
    required this.child,
    required this.content,
    this.width = 300,
    // A panel of its own width, whatever the control it opens from.
    this.placement = const RawPopoverPlacement(gap: 8, matchAnchorWidth: false),
    this.semanticLabel,
    this.controller,
    this.style,
    super.key,
  });

  /// What the pointer has to be over.
  final Widget child;

  /// What is in the card.
  final Widget content;

  /// The width of the card.
  final double width;

  /// The side of the [child] and the distance from it.
  final RawPopoverPlacement placement;

  /// The name of the card for a screen reader.
  final String? semanticLabel;

  /// Opens and closes the card from outside, as by a press on a phone; null
  /// uses its own.
  final MenuController? controller;

  /// Its style, over [FrostedComponentThemes.hoverCard], for the surface round
  /// it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.hoverCard],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    return RawPopover(
      controller: controller,
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: placement,
      semanticLabel: semanticLabel,
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) => FrostedPanel(
        width: width,
        presence: info.animation,
        padding: const EdgeInsets.all(FrostedSpacing.s16),
        child: RawScrollingBody(
          childMayScroll: true,
          minChildHeight: frostedFieldRoom(context),
          child: DefaultTextStyle.merge(
            style: t.textTheme.titleMedium.c(t.colorScheme.textPrimary),
            child: content,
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
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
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

/// A step of a [FrostedTour].
@immutable
class FrostedTourStep {
  /// A step for a [target], or without one in the middle of the window, as for
  /// a welcome.
  const FrostedTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step explains; null for none.
  final GlobalKey? target;

  /// The title, which a screen reader reads with the number of the step.
  final String title;

  /// The text.
  final String body;

  /// The picture above the title; null for none.
  final Widget? media;

  /// The side of the target on which the card is, or the other where there is
  /// more space.
  final RawPopoverSide side;

  /// Whether the target can be pressed during the step.
  final bool targetInteractive;
}

/// A tour of a page in steps: the page is dark except for the target of the
/// step, with a card beside it that has the title, the text, and the buttons
/// Skip, Back and Next.
///
/// Your app keeps the [step] and changes it in [onStepChanged]; null is no
/// tour.
///
/// The page scrolls to the target. The focus stays in the card and goes back at
/// the end, and Escape ends the tour. A screen reader reads every step and not
/// the page behind it.
///
/// ```dart
/// FrostedTour(steps: [FrostedTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class FrostedTour extends StatelessWidget {
  /// A tour of [child] with [steps].
  const FrostedTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps.
  final List<FrostedTourStep> steps;

  /// The index of the current step; null for no tour.
  final int? step;

  /// Called with the index of the next step, or null at the end.
  final ValueChanged<int?> onStepChanged;

  /// Called when the last step is finished.
  final VoidCallback? onFinish;

  /// Called when the tour is ended early by Skip or Escape.
  final VoidCallback? onSkip;

  /// The page.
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
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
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
          // The glass comes in as a popover's does, its blur with it.
          presence: tour.animation,
          padding: const EdgeInsets.all(FrostedSpacing.s16),
          child: content,
        );
      },
    );
  }
}
