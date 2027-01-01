/// What opens beside a component: [AppliancePopover], [ApplianceHoverCard], [ApplianceTooltip], [ApplianceMenu],
/// [ApplianceContextMenu] and [ApplianceTour]; and [ApplianceBanner].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'material.dart';
import 'menus.dart';
import 'select.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/menu_paint.dart';
import 'shared/slot.dart';
import 'shared/window.dart';
import 'theme.dart';
import 'button.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawOverlayAnchor;

/// A raised panel with [child], for popovers.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.child,
    required this.style,
    this.maxHeight,
    this.scrolls = true,
  });

  final Widget child;
  final ApplianceStyle? style;
  final double? maxHeight;

  /// Whether the panel scrolls all of [child]; false when a part of [child] scrolls itself.
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.popoverStyle], const {});
    final padding =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ApplianceSpacing.regular);
    final content = DefaultTextStyle.merge(
      style: layered.text(theme.textTheme.body.copyWith(color: c.text)),
      child: child,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: ApplianceSpacing.tight),
      child: ApplianceSurface(
        decoration: layered.on(
          ApplianceSurfaceDecoration(
            top: c.keyTop,
            bottom: c.surface,
            lift: 1.4,
            radius: BorderRadius.circular(theme.radiusTrough),
            foreground: c.text,
          ),
        ),
        child: ConstrainedBox(
          constraints: layered.boxOf(
            BoxConstraints(maxHeight: maxHeight ?? double.infinity),
          ),
          child: scrolls
              ? SingleChildScrollView(padding: padding, child: content)
              : Padding(padding: padding, child: content),
        ),
      ),
    );
  }
}

/// A panel that opens beside a button, for a note or a short form. Escape or a press outside closes it.
///
/// ```dart
/// AppliancePopover(semanticLabel: 'Delivery note', builder: (context, anchor) => ApplianceButton(onPressed: anchor.toggle, child: const Text('Note')), content: (context, close) => const Text('Leave by the back door.'))
/// ```
class AppliancePopover extends StatelessWidget {
  /// A popover for the widget of [builder].
  const AppliancePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 300,
    this.alignEnd = false,
    this.style,
  });

  /// Builds the button; `anchor.toggle` opens and closes the popover.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds the content; `close` closes the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The width.
  final double width;

  /// Whether it lines up with the end of the button instead of its start, as for a button at the end of a page.
  final bool alignEnd;

  /// Its style, over [ApplianceThemeData.popoverStyle].
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
    closeMotion: applianceListCloses(ApplianceTheme.of(context).motion),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: ApplianceSpacing.small,
      margin: ApplianceSpacing.small,
      matchAnchorWidth: false,
      maxWidth: width,
      preferredExtent: 240,
    ),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ApplianceMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: SizedBox(
        width: width,
        child: _Plate(
          style: style,
          maxHeight: info.maxSize.height,
          child: content(context, info.close),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'));
  }
}

/// A panel with more about [child]. It opens when the pointer stays on [child], when [child] has the keyboard focus and
/// after a long press.
///
/// ```dart
/// ApplianceHoverCard(card: (context) => const Text('Ships in two days'), child: const Text('Kettle'))
/// ```
class ApplianceHoverCard extends StatelessWidget {
  /// A card for [child].
  const ApplianceHoverCard({
    super.key,
    required this.child,
    required this.card,
    this.width = 280,
    this.style,
    this.controller,
  });

  /// The widget that it is about.
  final Widget child;

  /// Builds the content of the card.
  final WidgetBuilder card;

  /// The width of the card.
  final double width;

  /// Its style, over [ApplianceThemeData.popoverStyle].
  final ApplianceStyle? style;

  /// Opens and closes the card, as with a tap on a phone; null creates one.
  final MenuController? controller;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
    closeMotion: applianceListCloses(ApplianceTheme.of(context).motion),
    controller: controller,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: RawPopoverPlacement(
      gap: ApplianceSpacing.small,
      margin: ApplianceSpacing.small,
      matchAnchorWidth: false,
      maxWidth: width,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ApplianceMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: SizedBox(
        width: width,
        child: _Plate(
          style: style,
          child: Builder(builder: card),
        ),
      ),
    ),
  );
}

/// A short text over [child], shown when the pointer stays on it, when it has the keyboard focus and after a long
/// press. Escape hides it. A screen reader reads it as the tooltip of [child].
///
/// ```dart
/// const ApplianceTooltip(message: 'Keeps warm for 30 minutes', child: Text('Keep warm'))
/// ```
class ApplianceTooltip extends StatelessWidget {
  /// [message] over [child].
  const ApplianceTooltip({
    super.key,
    required this.message,
    required this.child,
    this.style,
  });

  /// The text.
  final String message;

  /// The widget that it is about.
  final Widget child;

  /// Its style, over [ApplianceThemeData.tooltipStyle].
  ///
  /// Doesn't use `sideColor` and `depth`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    return RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: ApplianceSpacing.tight + ApplianceSpacing.nudge,
        matchAnchorWidth: false,
        maxWidth: 260,
        preferredExtent: 48,
      ),
      builder: (context, positionDelegate) => RawTooltipSemantics(
        child: RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          ignorePointer: true,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: ExcludeSemantics(
              child: FadeTransition(
                opacity: animation,
                // The window's widest; the placement keeps it on the screen.
                child: ConstrainedBox(
                  constraints: layered.boxOf(
                    const BoxConstraints(maxWidth: 260),
                  ),
                  child: Container(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ApplianceSpacing.small + 2,
                          vertical: ApplianceSpacing.tight + 2,
                        ),
                    decoration: _tooltipGlass(
                      c,
                      layered.backgroundColor ?? c.display,
                      theme.radiusSmallKey - 2,
                      applianceOuterCorners(
                        theme,
                        layered,
                        theme.radiusSmallKey - 2,
                        Directionality.of(context),
                      ),
                      side: layered.side,
                      shadows: layered.shadows,
                    ),
                    child: applianceWindowFigures(
                      theme,
                      Text(
                        message,
                        style: layered.text(
                          theme.textTheme.secondary.copyWith(
                            color: layered.foregroundColor ?? c.onDisplay,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

// A tooltip's glass: in dark mode smoked glass in a metal bezel; in light mode
// a pale LCD in a dark bezel, standing off the panel on a soft shadow. A
// tooltip's glass: its corner two under a small key's ([radius]), or the
// corners a style gives it ([radii]), its bezel drawn round them.
Decoration _tooltipGlass(
  ApplianceColors c,
  Color glass,
  double radius,
  BorderRadiusGeometry? radii, {
  BorderSide? side,
  List<BoxShadow>? shadows,
}) {
  final lcd = glass.computeLuminance() > 0.4;
  // A style's side and shadows over the glass's own bezel and shade.
  final bezel =
      side ??
      BorderSide(
        color: lcd ? Color.lerp(glass, c.onDisplay, 0.55)! : c.metalDark,
        width: 1.5,
      );
  shadows ??= lcd
      ? [
          BoxShadow(
            color: c.shade.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ]
      : null;
  if (radii != null) {
    return RawShapeDecoration(
      color: glass,
      shape: ApplianceCornerShape(radii, side: bezel),
      shadows: shadows,
    );
  }
  return RawBoxDecoration(
    color: glass,
    borderRadius: BorderRadius.circular(radius),
    border: Border.fromBorderSide(bezel),
    boxShadow: shadows,
  );
}

/// The rows of a menu, each of which closes it and runs its action.
class _MenuRows extends StatelessWidget {
  const _MenuRows({required this.entries, required this.info, this.style});

  final List<RawMenuEntry> entries;
  final RawPopoverInfo info;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    return ApplianceMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200),
        child: ApplianceMenuPlate(
          maxHeight: info.maxSize.height,
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in entries)
                  if (entry.divider)
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        vertical: ApplianceSpacing.tight,
                        horizontal: ApplianceSpacing.small,
                      ),
                      color: c.seamShade,
                    )
                  else
                    RawButton(
                      onPressed: entry.onPressed == null
                          ? null
                          : () {
                              info.close();
                              entry.onPressed!();
                            },
                      checked: entry.checked,
                      semanticLabel: entry.label,
                      excludeSemantics: true,
                      builder: (context, states, _) => ApplianceMenuRow(
                        style: style,
                        label: entry.labelWidget ?? Text(entry.label),
                        leading: applianceIconColumn(entry.leading, [
                          for (final other in entries) other.leading,
                        ]),
                        states: states,
                        enabled: entry.onPressed != null,
                        selected: entry.checked,
                        isDestructiveAction: entry.isDestructiveAction,
                        trailing: entry.shortcut == null
                            ? null
                            : Text(entry.shortcut!),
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

/// A button with a menu of [entries]: actions, options with a light and lines between them. The arrow keys move between
/// the rows, Enter runs one, and Escape closes the menu.
///
/// ```dart
/// ApplianceMenu(entries: [RawMenuEntry(label: 'Rename', onPressed: () {})], builder: (context, anchor) => ApplianceIconButton(icon: const Icon(IconData(0x2026)), semanticLabel: 'More', onPressed: anchor.toggle))
/// ```
class ApplianceMenu extends StatelessWidget {
  /// A menu with [entries] for the button of [builder].
  const ApplianceMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<RawMenuEntry> entries;

  /// Builds the button; `anchor.toggle` opens and closes the menu.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.menuStyle].
  ///
  /// Also uses `iconSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
    closeMotion: applianceListCloses(ApplianceTheme.of(context).motion),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: const RawPopoverPlacement(
      gap: ApplianceSpacing.tight + 2,
      margin: ApplianceSpacing.small,
      matchAnchorWidth: false,
      maxWidth: 320,
    ),
    anchorBuilder: builder,
    overlayBuilder: (context, info) =>
        _MenuRows(entries: entries, info: info, style: style),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A menu for [child] that opens with a right click, a long press, the menu key or Shift+F10. A screen reader has a
/// "Show menu" action for it. On the web the browser's own menu doesn't open there.
///
/// ```dart
/// ApplianceContextMenu(entries: [RawMenuEntry(label: 'Remove', onPressed: () {})], child: const Text('Kettle'))
/// ```
class ApplianceContextMenu extends StatelessWidget {
  /// [child] with a menu of [entries].
  const ApplianceContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<RawMenuEntry> entries;

  /// The widget that the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.menuStyle].
  ///
  /// Also uses `iconSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
    closeMotion: applianceListCloses(ApplianceTheme.of(context).motion),
    menuChildren: entries,
    semanticLabel: semanticLabel,
    itemBuilder: (context, entry, level, states) =>
        applianceMenuEntryRow(context, entry, entries, states, style: style),
    surfaceBuilder: (context, info, items) =>
        applianceMenuPanel(info, items, minWidth: 200),
    dividerBuilder: applianceMenuSeam,
    // The whole child is its target (a row's bezel inset too), and the
    // pointer says a menu is there.
    child: MouseRegion(
      cursor: SystemMouseCursors.contextMenu,
      hitTestBehavior: HitTestBehavior.opaque,
      child: child,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// What an [ApplianceBanner] says, which sets its light.
enum ApplianceBannerTone {
  /// Something to know, with a light in the accent colour.
  info,

  /// Something good, with a green light.
  ready,

  /// Something wrong, with a red light.
  danger,
}

/// A message across a page, with a light, a title, a text, and a button to act on it or to close it.
///
/// ```dart
/// ApplianceBanner(title: const Text('Card expiring'), message: const Text('Your card on file runs out this month.'), action: ApplianceButton.text(onPressed: () {}, child: const Text('Update')))
/// ```
class ApplianceBanner extends StatelessWidget {
  /// A banner with [title].
  const ApplianceBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = ApplianceBannerTone.info,
    this.action,
    this.onClose,
    this.closeLabel,
    this.style,
  });

  /// The title: a [Text] or any widget.
  final Widget title;

  /// A text below the title.
  final Widget? message;

  /// What it says, which sets its light.
  final ApplianceBannerTone tone;

  /// A button to act on it.
  final Widget? action;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onClose;

  /// The name of the close button for a screen reader; null says "Close" in the user's language.
  final String? closeLabel;

  /// Its style, over [ApplianceThemeData.bannerStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    final lamp = switch (tone) {
      ApplianceBannerTone.info => c.signal,
      ApplianceBannerTone.ready => c.ready,
      ApplianceBannerTone.danger => c.danger,
    };
    final close = onClose;
    const keyInset = ApplianceSpacing.small;
    final verticalInset = close == null ? ApplianceSpacing.medium : keyInset;
    final singleLine = close != null && message == null && action == null;
    return Semantics(
      container: true,
      liveRegion: tone == ApplianceBannerTone.danger,
      child: layered.constrain(
        ApplianceSurface(
          decoration: layered.on(
            ApplianceSurfaceDecoration.well(
              c,
              radius: theme.radiusTrough,
              fill: c.trough,
            ).copyWith(
              edge: tone == ApplianceBannerTone.danger ? c.danger : null,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                EdgeInsetsDirectional.fromSTEB(
                  ApplianceSpacing.regular,
                  verticalInset,
                  keyInset,
                  verticalInset,
                ),
            child: Row(
              crossAxisAlignment: singleLine
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: singleLine ? 0 : ApplianceSpacing.tight,
                  ),
                  child: ApplianceLamp(lit: true, color: lamp, size: 10),
                ),
                const SizedBox(width: ApplianceSpacing.medium),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      applianceSlot(
                        title,
                        layered.text(
                          t.body.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        (words, style) => Text(words, style: style),
                      ),
                      if (message case final message?)
                        applianceSlot(
                          message,
                          t.secondary.copyWith(color: c.textMuted),
                          (words, style) => Text(words, style: style),
                        ),
                      if (action != null) ...[
                        const SizedBox(height: ApplianceSpacing.small),
                        action!,
                      ],
                    ],
                  ),
                ),
                if (close != null)
                  RawButton(
                    onPressed: close,
                    semanticLabel:
                        closeLabel ??
                        RawWidgetsLocalizations.of(context).closeButtonLabel,
                    excludeSemantics: true,
                    builder: (context, states, _) {
                      final pressed = states.contains(WidgetState.pressed);
                      return AnimatedApplianceSurface(
                        decoration: ApplianceSurfaceDecoration(
                          top: pressed
                              ? c.keyDownTop
                              : c.keyDownTop.withValues(alpha: 0),
                          bottom: pressed
                              ? c.keyDownBottom
                              : c.keyDownBottom.withValues(alpha: 0),
                          radius: BorderRadius.circular(
                            theme.radiusTrough - keyInset,
                          ),
                          lift: pressed ? -.6 : 0,
                          focus: states.contains(WidgetState.focused)
                              ? c.focus
                              : c.focus.withValues(alpha: 0),
                        ),
                        child: applianceTapTarget(
                          context,
                          layered,
                          child: SizedBox.square(
                            dimension: 32,
                            child: Center(
                              child: applianceGlyph(
                                context,
                                RawGlyph.clear,
                                size: 16,
                                color: states.contains(WidgetState.pressed)
                                    ? c.text
                                    : c.textMuted,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(EnumProperty<ApplianceBannerTone>('tone', tone));
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// A step of an [ApplianceTour].
@immutable
class ApplianceTourStep {
  /// A step for [target], or in the middle of the screen without one, as to welcome the user.
  const ApplianceTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about; null for none.
  final GlobalKey? target;

  /// The title, which a screen reader reads with the place of the step.
  final String title;

  /// The text below the title.
  final String body;

  /// A picture above the title; null for none.
  final Widget? media;

  /// The side of the widget where the step stands; it takes the other side when there is no room.
  final RawPopoverSide side;

  /// Whether the widget can be used during the step.
  final bool targetInteractive;
}

/// Shows a new user a page in [steps]: the page is darker except for one widget at a time, with a title, a text and
/// buttons to skip, go back and go on beside it.
///
/// Your page keeps the [step], and [onStepChanged] tells the next one, or null when the tour ends. The widget is
/// scrolled into view. The focus stays in the step until the tour ends, and Escape skips it.
///
/// ```dart
/// ApplianceTour(steps: [ApplianceTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class ApplianceTour extends StatelessWidget {
  /// A tour of [child] with [steps], which shows [step].
  const ApplianceTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<ApplianceTourStep> steps;

  /// The index of the current step; null shows no tour.
  final int? step;

  /// Called with the index of the step to show, or null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the user ends the tour at its last step.
  final VoidCallback? onFinish;

  /// Called when the user ends the tour early.
  final VoidCallback? onSkip;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: ApplianceSpacing.small,
              margin: ApplianceSpacing.small,
            ),
            padding: const EdgeInsets.all(ApplianceSpacing.small),
            radius: theme.radiusTrough,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(theme.motion.lid).dampingRatio,
        stiffness: applianceSpringOf(theme.motion.lid).stiffness,
      ),
      closeMotion: applianceListCloses(theme.motion),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
      cardBuilder: (context, tour) => ApplianceMenuReveal(
        animation: tour.animation,
        below: tour.side != RawPopoverSide.above,
        child: _TourCard(step: steps[tour.step], tour: tour),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ApplianceTourStep>('steps', steps))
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

// A step's card: the popover's raised plate holding the step's place, its title
// and words, and its keys.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final ApplianceTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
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
                  style: theme.textTheme.legend.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: ApplianceSpacing.tight),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: ApplianceSpacing.small),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: theme.textTheme.heading.copyWith(color: c.text),
                  ),
                ),
                const SizedBox(height: ApplianceSpacing.tight),
                Text(
                  step.body,
                  style: theme.textTheme.body.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ApplianceSpacing.regular),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: ApplianceSpacing.small,
          runSpacing: ApplianceSpacing.small,
          children: [
            if (!tour.isLast)
              ApplianceButton.text(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              ApplianceButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            ApplianceButton.filled(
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
          child: _Plate(style: null, scrolls: false, child: content),
        );
      },
    );
  }
}
