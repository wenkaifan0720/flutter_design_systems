/// Claymorphism's menu, context menu, popover, hover card, tooltip and tour.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/field_room.dart';
import 'shared/menu.dart';
import 'select.dart' show ClayMenuReveal;
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'button.dart';

/// An item of a [ClayMenu] or a [ClayContextMenu].
@immutable
class ClayMenuItem {
  /// An item with [label] that calls [onPressed]; null disables it.
  const ClayMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Whether it is checked, with a tick at its end; null for an action that is
  /// no choice.
  final bool? checked;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show at the end, such as "⌘D". The menu doesn't
  /// listen for it.
  final String? shortcut;

  /// Whether it destroys something. Its label is then red.
  final bool isDestructiveAction;

  @override
  String toString() => 'ClayMenuItem($label)';
}

/// The smallest and the largest width of a menu.
const double _menuMinWidth = 160;
const double _menuMaxWidth = 320;

/// A menu that opens from the button of [builder]. The arrow keys move through
/// it, and Escape closes it.
///
/// ```dart
/// ClayMenu(items: [ClayMenuItem(label: const Text('Edit'), onPressed: () {})], builder: (context, toggle, open) => ClayIconButton(onPressed: toggle, icon: const Icon(IconData(0x2026)), tooltip: 'More'))
/// ```
class ClayMenu extends StatelessWidget {
  /// A menu with [items] for the button of [builder].
  const ClayMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// The items, in order.
  final List<ClayMenuItem> items;

  /// Builds the button, with a function that opens and closes the menu and
  /// whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the menu is at the end of the button instead of its start.
  final bool alignEnd;

  /// The style; it overrides [ClayThemeData.menuStyle]. `backgroundColor` is
  /// for the panel.
  ///
  /// Doesn't use `foregroundColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    return RawPopover(
      motion: RawMotion.spring(
        dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
      ),
      closeMotion: clayListCloses(context),
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: ClaySpacing.small,
        margin: ClaySpacing.small,
        matchAnchorWidth: false,
      ),
      anchorBuilder: (context, anchor) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent ||
              event.logicalKey != LogicalKeyboardKey.arrowDown ||
              anchor.isOpen) {
            return KeyEventResult.ignored;
          }
          anchor.open();
          return KeyEventResult.handled;
        },
        child: _Opened(
          open: anchor.isOpen,
          child: builder(context, anchor.toggle, anchor.isOpen),
        ),
      ),
      overlayBuilder: (context, info) => ClayMenuReveal(
        info: info,
        // As wide as its widest row, within a menu's measures: a key's menu
        // is not as wide as the window.
        child: ConstrainedBox(
          constraints: RawStyleOf([style, theme.menuStyle], const {}).boxOf(
            const BoxConstraints(
              minWidth: _menuMinWidth,
              maxWidth: _menuMaxWidth,
            ),
          ),
          child: IntrinsicWidth(
            child: ClayMenuList<int>(
              entries: [
                for (final (i, item) in items.indexed)
                  ClayMenuEntry(
                    value: i,
                    label: item.label,
                    leading: item.icon,
                    enabled: item.onPressed != null,
                    checked: item.checked,
                    isDestructiveAction: item.isDestructiveAction,
                  ),
              ],
              rowHeight: theme.controlHeight,
              maxHeight: info.maxSize.height.clamp(120.0, 360.0),
              style: style,
              onChosen: (i) {
                info.close();
                items[i].onPressed?.call();
              },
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
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'end'));
  }
}

/// A menu for [child], opened at the pointer by a right click, a long press or
/// the menu key.
///
/// ```dart
/// ClayContextMenu(items: [ClayMenuItem(label: const Text('Pause'), onPressed: () {})], child: const Text('Drink water'))
/// ```
class ClayContextMenu extends StatelessWidget {
  /// A menu with [items] for [child].
  const ClayContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The items, in order.
  final List<ClayMenuItem> items;

  /// The widget the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.contextMenuStyle].
  /// `backgroundColor` is for the panel.
  ///
  /// Doesn't use `foregroundColor`.
  final ClayStyle? style;

  RawStyleOf _layers(BuildContext context) =>
      RawStyleOf([style, ClayTheme.of(context).contextMenuStyle], const {});

  @override
  Widget build(BuildContext context) {
    final layered = _layers(context);
    return RawContextMenu(
      motion: RawMotion.spring(
        dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
      ),
      closeMotion: clayListCloses(context),
      semanticLabel: semanticLabel,
      menuChildren: [
        for (final item in items)
          RawMenuEntry(
            label: clayTextOf(item.label) ?? '',
            onPressed: item.onPressed,
            shortcut: item.shortcut,
            checked: item.checked,
            isDestructiveAction: item.isDestructiveAction,
            data: item,
          ),
      ],
      itemBuilder: (context, entry, level, states) {
        final item = entry.data as ClayMenuItem?;
        return ClayMenuRow(
          label: item?.label ?? Text(entry.label),
          leading: item?.icon,
          isDestructiveAction: entry.isDestructiveAction,
          chosen: entry.checked ?? false,
          states: states,
          trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          style: layered,
        );
      },
      surfaceBuilder: (context, info, rows) => ClayMenuReveal(
        info: info,
        child: clayMenuPanel(
          context,
          rows,
          maxHeight: info.maxSize.height.clamp(120.0, 420.0),
          fill: layered.backgroundColor,
          style: layered,
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

/// The panel of a popover or a hover card, [width] wide, with [child].
class _Card extends StatelessWidget {
  const _Card({required this.width, required this.style, required this.child});

  final double width;
  final ClayStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.popoverStyle], const {});
    return ConstrainedBox(
      constraints: layered.boxOf(BoxConstraints.tightFor(width: width)),
      child: ClaySurface(
        decoration: clayStyledDecoration(
          clayMenuDecoration(theme).copyWith(
            color: layered.backgroundColor,
            radius: clayCornerRadius(theme, layered, RawCorner.large),
          ),
          theme,
          layered,
          RawCorner.large,
        ),
        child: RawScrollingBody(
          childMayScroll: true,
          minChildHeight: clayFieldRoom(context),
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(ClaySpacing.regular),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body
                .copyWith(color: layered.foregroundColor ?? c.text)
                .merge(layered.textStyle),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A small panel with [content] that opens beside the button of [builder]. A
/// press outside or Escape closes it.
///
/// ```dart
/// ClayPopover(builder: (context, toggle, open) => ClayButton(onPressed: toggle, child: const Text('Streak')), content: (context, close) => const Text('Twelve days running'))
/// ```
class ClayPopover extends StatelessWidget {
  /// A popover for the button of [builder].
  const ClayPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.alignEnd = false,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// Builds the button, with a function that opens and closes the panel.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// Builds the content, with a function that closes the panel.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The side of the button where it opens; the opposite one when there is no
  /// space.
  final RawPopoverSide side;

  /// Whether the panel is at the end of the button instead of its start.
  final bool alignEnd;

  /// The width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.popoverStyle]. It is for the panel.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
    ),
    closeMotion: clayListCloses(context),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      side: side,
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: ClaySpacing.small,
      margin: ClaySpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => _Opened(
      open: anchor.isOpen,
      child: builder(context, anchor.toggle, anchor.isOpen),
    ),
    overlayBuilder: (context, info) => ClayMenuReveal(
      info: info,
      child: _Card(
        width: width,
        style: style,
        child: Builder(builder: (context) => content(context, info.close)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawPopoverSide>('side', side))
      ..add(DoubleProperty('width', width));
  }
}

/// A small panel with [content] that opens while a mouse is over [child]. The
/// keyboard focus and a long press open it too. For a tap to open it, call
/// `open` of the [controller].
///
/// ```dart
/// ClayHoverCard(content: (context) => const Text('Mia, 41-day streak'), child: ClayLink(const Text('Mia'), onPressed: () {}))
/// ```
class ClayHoverCard extends StatelessWidget {
  /// A hover card for [child].
  const ClayHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 280,
    this.semanticLabel,
    this.controller,
    this.style,
  });

  /// The widget that opens it.
  final Widget child;

  /// The content of the panel.
  final WidgetBuilder content;

  /// The width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Opens and closes the card, as with a tap on a phone; null creates one.
  final MenuController? controller;

  /// The style; it overrides [ClayThemeData.popoverStyle]. It is for the panel.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
    ),
    closeMotion: clayListCloses(context),
    controller: controller,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    semanticLabel: semanticLabel,
    placement: const RawPopoverPlacement(
      gap: ClaySpacing.small,
      margin: ClaySpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ClayMenuReveal(
      info: info,
      child: _Card(
        width: width,
        style: style,
        child: Builder(builder: content),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('width', width));
  }
}

/// A tooltip: a short text above [child] while a mouse is over it, when it gets
/// the keyboard focus, or on a long press. A screen reader reads it too.
///
/// ```dart
/// ClayTooltip(message: 'Streak so far', child: const Text('12'))
/// ```
class ClayTooltip extends StatelessWidget {
  /// A tooltip for [child] with [message].
  const ClayTooltip({
    super.key,
    required this.message,
    required this.child,
    this.style,
  });

  /// The text.
  final String message;

  /// The widget it explains.
  final Widget child;

  /// The style; it overrides [ClayThemeData.tooltipStyle].
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    // Over the app's navigator (a toast's key) no overlay stands to show a
    // tip in: the words name the child for a screen reader alone.
    if (Overlay.maybeOf(context) == null) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: message, child: child),
      );
    }
    return _tip(context);
  }

  Widget _tip(BuildContext context) => RawTooltipPlacement(
    placement: const RawPopoverPlacement(
      side: RawPopoverSide.above,
      align: RawPopoverAlign.center,
      gap: 6,
      margin: ClaySpacing.small,
      matchAnchorWidth: false,
    ),
    builder: (context, positionDelegate) => RawTooltipSemantics(
      child: RawTooltip(
        semanticsTooltip: message,
        hoverDelay: const Duration(milliseconds: 500),
        dismissDelay: const Duration(milliseconds: 80),
        // The tip arrives and goes on a spring of its own (_TipPresence): the
        // tooltip's animation says only whether it shows, at once, and keeps
        // the tip up for as long as the spring takes it away (about 230 ms).
        animationStyle: const AnimationStyle(
          duration: Duration.zero,
          reverseDuration: Duration(milliseconds: 300),
        ),
        positionDelegate: positionDelegate,
        ignorePointer: true,
        // Down while the menu or popover its control opened is open: a
        // click on the web with its semantics on reaches the control as the
        // tree's tap, and the tip hears no pointer go down to hide it.
        tooltipBuilder: (context, shown) => ExcludeSemantics(
          child: _Opened.isOpen(context)
              ? const SizedBox.shrink()
              : RawTooltipContent(
                  animation: shown,
                  child: _TipPresence(
                    shown: shown,
                    builder: (context, presence) => _TipReveal(
                      presence: presence,
                      above:
                          (RawTooltipPlacement.sideOf(context) ??
                              RawPopoverSide.above) ==
                          RawPopoverSide.above,
                      child: _Tip(message: message, style: style),
                    ),
                  ),
                ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

/// Tells a tooltip whether the menu or the popover of its button is open, so
/// that it doesn't show over it.
class _Opened extends InheritedWidget {
  const _Opened({required this.open, required super.child});

  final bool open;

  static bool isOpen(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Opened>()?.open ?? false;

  @override
  bool updateShouldNotify(_Opened old) => open != old.open;
}

/// Shows and hides the tooltip as [shown] says.
class _TipPresence extends StatefulWidget {
  const _TipPresence({required this.shown, required this.builder});

  final Animation<double> shown;
  final Widget Function(BuildContext context, Animation<double> presence)
  builder;

  @override
  State<_TipPresence> createState() => _TipPresenceState();
}

class _TipPresenceState extends State<_TipPresence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _presence = AnimationController(vsync: this);
  bool? _showing;

  @override
  void initState() {
    super.initState();
    widget.shown.addStatusListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_showing == null) _follow(widget.shown.status);
  }

  @override
  void didUpdateWidget(_TipPresence old) {
    super.didUpdateWidget(old);
    if (old.shown != widget.shown) {
      old.shown.removeStatusListener(_follow);
      widget.shown.addStatusListener(_follow);
      _follow(widget.shown.status);
    }
  }

  void _follow(AnimationStatus status) {
    final showing = status.isForwardOrCompleted;
    if (showing == _showing) return;
    _showing = showing;
    _presence.springTo(
      showing ? 1 : 0,
      RawMotionPolicy.of(context).effects(dampingRatio: 1, stiffness: 1600),
    );
  }

  @override
  void dispose() {
    widget.shown.removeStatusListener(_follow);
    _presence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _presence);
}

/// Shows the tooltip with [presence]: it grows a little, from the side of its
/// button.
class _TipReveal extends StatelessWidget {
  const _TipReveal({
    required this.presence,
    required this.above,
    required this.child,
  });

  final Animation<double> presence;
  final bool above;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    child: ExcludeSemantics(child: child),
    builder: (context, child) {
      final t = presence.value.clamp(0.0, 1.0);
      return Transform.scale(
        scale: 0.96 + 0.04 * t,
        alignment: above
            ? AlignmentDirectional.bottomStart
            : AlignmentDirectional.topStart,
        child: child,
      );
    },
  );
}

class _Tip extends StatelessWidget {
  const _Tip({required this.message, required this.style});

  final String message;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    final fill = layered.backgroundColor ?? c.inverse;
    return ConstrainedBox(
      constraints: layered.boxOf(const BoxConstraints(maxWidth: 260)),
      child: ClaySurface(
        decoration: clayStyledDecoration(
          ClaySurfaceDecoration.raised(
            c,
            color: fill,
            radius: theme.shapeScheme.corners.small + 3,
          ).copyWith(elevation: 0.8),
          theme,
          layered,
          RawCorner.small,
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: ClaySpacing.medium,
                vertical: ClaySpacing.small - 2,
              ),
          child: Text(
            message,
            style: theme.textTheme.caption
                .copyWith(
                  color: layered.foregroundColor ?? c.onColor(fill),
                  fontWeight: FontWeight.w500,
                  fontVariations: clayWeight(FontWeight.w500),
                )
                .merge(layered.textStyle),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// A step of a [ClayTour].
@immutable
class ClayTourStep {
  /// A step that points at [target], or is in the middle of the screen without
  /// one, such as a welcome.
  const ClayTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget the step points at.
  final GlobalKey? target;

  /// The title. A screen reader reads it with the number of the step.
  final String title;

  /// The text below the title.
  final String body;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target where the step is; the opposite one when there is
  /// no space.
  final RawPopoverSide side;

  /// Whether the target can be pressed while the step shows.
  final bool targetInteractive;
}

/// A tour of a page: a small panel beside one widget after the other, while the
/// rest of the page is darker.
///
/// [step] says which step shows. The buttons for the next and the previous
/// step, Skip and Escape call [onStepChanged], where you change it. The page
/// scrolls to the target by itself.
///
/// ```dart
/// ClayTour(steps: [ClayTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class ClayTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const ClayTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<ClayTourStep> steps;

  /// The index of the step that shows; null shows no tour.
  final int? step;

  /// Called with the index of the step to show, or with null when the tour
  /// ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the tour ends with "Done" on the last step.
  final VoidCallback? onFinish;

  /// Called when the tour ends with "Skip" or Escape.
  final VoidCallback? onSkip;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: ClaySpacing.small,
              margin: ClaySpacing.small,
            ),
            padding: const EdgeInsets.all(ClaySpacing.small),
            radius: clayCornerRadius(
              theme,
              RawStyleOf([theme.popoverStyle], const {}),
              RawCorner.large,
            ),
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: theme.motion.panelSpring.dampingRatio,
        stiffness: theme.motion.panelSpring.stiffness,
      ),
      closeMotion: clayListCloses(context),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
      // Opaque from its first frame, growing toward the target, as a menu does.
      cardBuilder: (context, tour) => ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1).animate(tour.animation),
        alignment:
            (tour.side == RawPopoverSide.above
                    ? AlignmentDirectional.bottomStart
                    : AlignmentDirectional.topStart)
                .resolve(Directionality.of(context)),
        child: _TourCard(step: steps[tour.step], tour: tour),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ClayTourStep>('steps', steps))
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

// A step's card: the popover's slab of clay holding the step's place, its
// title and words, and its buttons.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final ClayTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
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
                  style: theme.textTheme.caption.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: ClaySpacing.tight),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: ClaySpacing.small),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: theme.textTheme.title.copyWith(color: c.text),
                  ),
                ),
                const SizedBox(height: ClaySpacing.tight),
                Text(
                  step.body,
                  style: theme.textTheme.body.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpacing.regular),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: ClaySpacing.small,
          runSpacing: ClaySpacing.small,
          children: [
            if (!tour.isLast)
              ClayButton.text(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              ClayButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            ClayButton.filled(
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
        return _Card(width: width, style: null, child: content);
      },
    );
  }
}
