/// Appliance's anchored surfaces: [AppliancePopover] and [ApplianceHoverCard]
/// (a small plate lifted beside what opened it), [ApplianceTooltip] (a
/// word lit in a smoked window), [ApplianceMenu] and [ApplianceContextMenu]
/// (a plate of rows), and [ApplianceBanner] (a highlighted strip across a page).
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

/// A plate lifted off the panel, holding [child] with space round it.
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

  /// Whether the plate scrolls [child] as a whole; false where [child]
  /// scrolls a part of itself.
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

/// A popover: a small plate lifted beside what opened it, holding more
/// (a note, a short form). [builder] makes the opener from the anchor
/// (press it to toggle); Escape or a press outside closes it.
///
/// ```dart
/// AppliancePopover(semanticLabel: 'Delivery note', builder: (context, anchor) => ApplianceButton(onPressed: anchor.toggle, child: const Text('Note')), content: (context, close) => const Text('Leave by the back door.'))
/// ```
class AppliancePopover extends StatelessWidget {
  /// A popover opened from [builder]'s widget.
  const AppliancePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 300,
    this.style,
  });

  /// Builds the opener; `anchor.toggle` opens and closes it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds what it holds; `close` shuts it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// The plate's width.
  final double width;

  /// The plate's style, over [ApplianceThemeData.popoverStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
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
    properties.add(DoubleProperty('width', width));
  }
}

/// A hover card: the popover's plate, opened by resting the pointer on
/// [child] (or the keyboard's focus, or a long press), with more about it.
///
/// ```dart
/// ApplianceHoverCard(card: (context) => const Text('Ships in two days'), child: const Text('Kettle'))
/// ```
class ApplianceHoverCard extends StatelessWidget {
  /// A hover card over [child].
  const ApplianceHoverCard({
    super.key,
    required this.child,
    required this.card,
    this.width = 280,
    this.style,
  });

  /// What it is about.
  final Widget child;

  /// Builds what it says.
  final WidgetBuilder card;

  /// The plate's width.
  final double width;

  /// The plate's style, over [ApplianceThemeData.popoverStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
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

/// A tooltip: [message] lit in a small smoked window over [child] while
/// the pointer rests on it, while the keyboard is on it, or after a long
/// press. The pointer may move onto it; Escape hides it; one shows at a
/// time. A screen reader hears [message] as [child]'s tooltip.
///
/// Built on Flutter's RawTooltip, with ui_core's RawTooltipFocusTrigger (it
/// shows on the keyboard's focus) and RawTooltipPlacement (above [child],
/// below where there is no space); Appliance paints the window, fading it
/// in and out with the tooltip.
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

  /// What it says.
  final String message;

  /// What it is about.
  final Widget child;

  /// Its style, over [ApplianceThemeData.tooltipStyle].
  ///
  /// `depth` doesn't apply: a tooltip's glass is flat.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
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
      builder: (context, positionDelegate) => MergeSemantics(
        // One node for the control and its tip: a screen reader hears the
        // tip with the control. RawTooltip's own tooltip semantics do not
        // merge, and would land on the node above.
        child: RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, animation) => FadeTransition(
            opacity: animation,
            // The window's widest; the placement keeps it on the screen.
            child: ConstrainedBox(
              constraints: layered.boxOf(const BoxConstraints(maxWidth: 260)),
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

// A tooltip's glass: by night smoked glass in a metal bezel; by day a pale
// LCD in a dark bezel, standing off the panel on a soft shadow.
// A tooltip's glass: its corner two under a small key's ([radius]), or the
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
    return ShapeDecoration(
      color: glass,
      shape: ApplianceCornerShape(radii, side: bezel),
      shadows: shadows,
    );
  }
  return BoxDecoration(
    color: glass,
    borderRadius: BorderRadius.circular(radius),
    border: Border.fromBorderSide(bezel),
    boxShadow: shadows,
  );
}

/// A menu's rows on a plate, each closing it and running its entry.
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
                        label: Text(entry.label),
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

/// A menu: a plate of rows opened from [builder]'s key (press it, or Down
/// on it); the arrows walk the rows, Enter runs one, Escape closes it.
/// Entries are [RawMenuEntry]s: a command, a check (its lamp), or a
/// divider.
///
/// ```dart
/// ApplianceMenu(entries: [RawMenuEntry(label: 'Rename', onPressed: () {})], builder: (context, anchor) => ApplianceIconButton(icon: const Icon(IconData(0x2026)), semanticLabel: 'More', onPressed: anchor.toggle))
/// ```
class ApplianceMenu extends StatelessWidget {
  /// A menu of [entries] opened from [builder]'s key.
  const ApplianceMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.style,
  });

  /// The rows.
  final List<RawMenuEntry> entries;

  /// Builds the key that opens it; `anchor.toggle` opens and closes it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.menuStyle]: fill, foreground, textStyle (the rows).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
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

/// A context menu: [child], whose menu of [entries] opens at the pointer on
/// a secondary click or a long press (with its haptic), and at the focused
/// widget on Shift+F10 or the menu key. The rows are a menu bar's (a
/// submenu's chevron, a shortcut's key caps, a check's lamp); a screen
/// reader finds "Show menu" among [child]'s actions. On the web the
/// browser's own menu stays shut over [child].
///
/// ```dart
/// ApplianceContextMenu(entries: [RawMenuEntry(label: 'Remove', onPressed: () {})], child: const Text('Kettle'))
/// ```
class ApplianceContextMenu extends StatelessWidget {
  /// [child] with a context menu of [entries].
  const ApplianceContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The rows.
  final List<RawMenuEntry> entries;

  /// What it is the menu of.
  final Widget child;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.menuStyle]: fill, foreground, textStyle (the rows).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
    menuChildren: entries,
    semanticLabel: semanticLabel,
    itemBuilder: (context, entry, level, states) =>
        applianceMenuEntryRow(context, entry, states, style: style),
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

/// What an [ApplianceBanner] reports.
enum ApplianceBannerTone {
  /// Something to know: the signal's lamp.
  info,

  /// All done: the ready lamp.
  ready,

  /// Something wrong: the danger lamp, its strip edged red.
  danger,
}

/// A banner: a strip sunk across the page with its lamp lit, a heading,
/// what it is about, a key to act on it and a key to close it.
///
/// ```dart
/// ApplianceBanner(title: const Text('Card expiring'), message: const Text('Your card on file runs out this month.'), action: ApplianceButton.text(onPressed: () {}, child: const Text('Update')))
/// ```
class ApplianceBanner extends StatelessWidget {
  /// A banner headed [title].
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

  /// The heading: a [Text] in the banner's print, or any widget as given.
  final Widget title;

  /// What it is about.
  final Widget? message;

  /// What it reports.
  final ApplianceBannerTone tone;

  /// A key to act on it.
  final Widget? action;

  /// Closes it; null: no close key.
  final VoidCallback? onClose;

  /// The close key's name for a screen reader; null reads the reader's word
  /// ("Close").
  final String? closeLabel;

  /// Its style, over [ApplianceThemeData.bannerStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `tapTargetSize`.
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

/// One step of a [ApplianceTour]: the part it points at and what its card says.
@immutable
class ApplianceTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const ApplianceTourStep({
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

/// A tour: walks a person through a screen a step at a time, each part it points at lifted out of the dim
/// in a spotlight with a trough's corners and the popover's plate beside it,
/// with the step's place, its title and words, and Skip, Back and Next as
/// Appliance's text key, key and signal key.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [ApplianceTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// ApplianceTour(steps: [ApplianceTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class ApplianceTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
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
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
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
