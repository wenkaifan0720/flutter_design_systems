/// Cyberdeck's wayfinding controls: [CyberdeckBreadcrumb],
/// [CyberdeckPagination], [CyberdeckStepProgress], [CyberdeckPageDots],
/// [CyberdeckMenuBar], and [CyberdeckCommandPalette].
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'actions.dart' show CyberdeckKbd;
import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'overlays.dart' show showCyberdeckDialog;
import 'text_field.dart';
import 'theme.dart';

/// One step in a [CyberdeckBreadcrumb].
@immutable
class CyberdeckBreadcrumbItem {
  /// A breadcrumb item labeled [label]. Omit [onPressed] for the current page.
  const CyberdeckBreadcrumbItem({required this.label, this.onPressed});

  /// Segment label.
  final String label;

  /// Callback for navigating back to this ancestor; null for the current page.
  final VoidCallback? onPressed;
}

/// Condensed-capital hierarchical breadcrumb trail with keyboard focus pips.
///
/// ```dart
/// CyberdeckBreadcrumb(items: [CyberdeckBreadcrumbItem(label: 'Shelf', onPressed: () {}), const CyberdeckBreadcrumbItem(label: 'Books')])
/// ```
class CyberdeckBreadcrumb extends StatelessWidget {
  /// A breadcrumb trail for [items].
  const CyberdeckBreadcrumb({super.key, required this.items});

  /// Ordered trail from root to current location.
  final List<CyberdeckBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(theme, RawCorner.extraSmall);
    return Wrap(
      spacing: CyberdeckSpacing.tight,
      runSpacing: CyberdeckSpacing.tight,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0)
            ExcludeSemantics(
              child: Icon(
                dir == TextDirection.rtl
                    ? LucideIcons.chevronLeft
                    : LucideIcons.chevronRight,
                size: 14,
                color: c.inkFaint,
              ),
            ),
          if (item.onPressed == null || i == items.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.tight,
                vertical: CyberdeckSpacing.tight,
              ),
              child: DefaultTextStyle(
                style: cyberdeckLabelStyle(
                  context,
                  theme.textTheme.caption.copyWith(color: c.ink),
                ),
                child: cyberdeckCaps(context, Text(item.label)),
              ),
            )
          else
            RawButton(
              onPressed: item.onPressed,
              semanticLabel: item.label,
              builder: (context, states, _) {
                final focused = states.contains(WidgetState.focused);
                final hovered = states.contains(WidgetState.hovered);
                return RawTapTargetPadding(
                  child: CyberdeckPips(
                    shown: focused,
                    color: c.focus,
                    border: border,
                    spec: const CyberdeckPipSpec.cut(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CyberdeckSpacing.tight,
                        vertical: CyberdeckSpacing.tight,
                      ),
                      child: DefaultTextStyle(
                        style: cyberdeckLabelStyle(
                          context,
                          theme.textTheme.caption.copyWith(
                            color: hovered ? c.ink : c.lineInk,
                          ),
                        ),
                        child: cyberdeckCaps(context, Text(item.label)),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ],
    );
  }
}

/// Cut mono page-number pagination bar with inverted fill-ink active page and
/// previous/next controls.
///
/// ```dart
/// CyberdeckPagination(page: 2, pageCount: 6, onPageChanged: (_) {})
/// ```
class CyberdeckPagination extends StatelessWidget {
  /// A pagination bar on 1-based [page] of [pageCount].
  const CyberdeckPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
  }) : assert(pageCount >= 1);

  /// Current 1-based page number.
  final int page;

  /// Total number of pages.
  final int pageCount;

  /// Called with the newly selected 1-based page.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(theme, RawCorner.small);
    final start = (page - 2).clamp(1, pageCount);
    final end = (start + 4).clamp(1, pageCount);
    final pages = [for (var p = start; p <= end; p++) p];
    final words = RawWidgetsLocalizations.of(context);
    return Wrap(
      spacing: CyberdeckSpacing.tight,
      runSpacing: CyberdeckSpacing.tight,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CyberdeckIconButton(
          icon: Icon(
            dir == TextDirection.rtl
                ? LucideIcons.chevronRight
                : LucideIcons.chevronLeft,
          ),
          semanticLabel: words.previousPageTooltip,
          onPressed: onPageChanged != null && page > 1
              ? () => onPageChanged!(page - 1)
              : null,
        ),
        for (final p in pages)
          RawButton(
            selected: p == page,
            semanticSelected: p == page,
            semanticLabel: words.positionLabel(p, pageCount),
            onPressed: onPageChanged == null ? null : () => onPageChanged!(p),
            builder: (context, states, _) {
              final active = p == page;
              final focused = states.contains(WidgetState.focused);
              final hovered = states.contains(WidgetState.hovered);
              return RawTapTargetPadding(
                child: CyberdeckPips(
                  shown: focused,
                  color: c.focus,
                  border: border,
                  spec: const CyberdeckPipSpec.cut(6),
                  child: CyberdeckFace(
                    fill: active
                        ? c.fill
                        : hovered
                        ? c.ink.withValues(alpha: 0.10)
                        : c.surface,
                    edge: active ? c.fillEdge : c.edge,
                    width: theme.stroke * (active ? 1.5 : 1),
                    foreground: active ? c.onFill : c.ink,
                    border: border,
                    builder: (context, fg) => SizedBox(
                      width: 36,
                      height: 36,
                      child: Center(
                        child: Text(
                          p.toString().padLeft(2, '0'),
                          style: theme.textTheme.mono.copyWith(
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        CyberdeckIconButton(
          icon: Icon(
            dir == TextDirection.rtl
                ? LucideIcons.chevronLeft
                : LucideIcons.chevronRight,
          ),
          semanticLabel: words.nextPageTooltip,
          onPressed: onPageChanged != null && page < pageCount
              ? () => onPageChanged!(page + 1)
              : null,
        ),
      ],
    );
  }
}

/// One step in a [CyberdeckStepProgress] wizard.
@immutable
class CyberdeckStep {
  /// A step labeled [label].
  const CyberdeckStep({required this.label, this.subtitle});

  /// Step heading.
  final String label;

  /// Optional supporting detail.
  final String? subtitle;
}

/// An indexed chamfered step progress / wizard indicator connected by ruled
/// traces.
///
/// ```dart
/// const CyberdeckStepProgress(currentStep: 1, steps: [CyberdeckStep(label: 'Details'), CyberdeckStep(label: 'Confirm')])
/// ```
class CyberdeckStepProgress extends StatelessWidget {
  /// A step progress bar highlighting zero-based [currentStep].
  const CyberdeckStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
  });

  /// Ordered steps.
  final List<CyberdeckStep> steps;

  /// Zero-based active step index.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final border = cyberdeckBorder(theme, RawCorner.extraSmall);
    return Wrap(
      spacing: CyberdeckSpacing.medium,
      runSpacing: CyberdeckSpacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, step) in steps.indexed) ...[
          if (i > 0)
            SizedBox(
              width: 24,
              height: 2,
              child: ColoredBox(color: i <= currentStep ? c.fillEdge : c.rule),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: i <= currentStep ? c.fill : c.surface,
                  shape: border.copyWith(
                    side: BorderSide(
                      color: i <= currentStep ? c.fillEdge : c.edge,
                      width: theme.stroke * 1.5,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: Center(
                    child: i < currentStep
                        ? Icon(LucideIcons.check, size: 15, color: c.onFill)
                        : Text(
                            '${i + 1}'.padLeft(2, '0'),
                            style: theme.textTheme.mono.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: i == currentStep ? c.onFill : c.inkMuted,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: CyberdeckSpacing.small),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DefaultTextStyle(
                    style: cyberdeckLabelStyle(
                      context,
                      theme.textTheme.caption.copyWith(
                        color: i <= currentStep ? c.ink : c.inkMuted,
                      ),
                    ),
                    child: cyberdeckCaps(context, Text(step.label)),
                  ),
                  if (step.subtitle != null)
                    Text(step.subtitle!, style: theme.textTheme.secondary),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Cut bar / diamond page indicator dots for carousels and paged flows.
///
/// ```dart
/// CyberdeckPageDots(count: 4, selectedIndex: 1, onChanged: (_) {})
/// ```
class CyberdeckPageDots extends StatelessWidget {
  /// [count] indicators with zero-based [selectedIndex] active.
  const CyberdeckPageDots({
    super.key,
    required this.count,
    required this.selectedIndex,
    this.onChanged,
  });

  /// Total page count.
  final int count;

  /// Active zero-based index.
  final int selectedIndex;

  /// Optional tap callback to jump directly to a page.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final activeInk = c.brightness == Brightness.dark ? c.fill : c.fillEdge;
    final words = RawWidgetsLocalizations.of(context);
    return Semantics(
      label: words.positionLabel(selectedIndex + 1, count),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            RawButton(
              onPressed: onChanged == null ? null : () => onChanged!(i),
              semanticLabel: words.positionLabel(i + 1, count),
              semanticSelected: i == selectedIndex,
              builder: (context, states, _) => RawTapTargetPadding(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.tight,
                  ),
                  child: AnimatedContainer(
                    duration: CyberdeckMotion.state,
                    width: i == selectedIndex ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == selectedIndex ? activeInk : c.rule,
                      border: Border.all(
                        color: i == selectedIndex ? c.fillEdge : c.edge,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A desktop application menu bar built on ui_core's [RawMenuBar].
///
/// ```dart
/// CyberdeckMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', onPressed: () {})])])
/// ```
class CyberdeckMenuBar extends StatelessWidget {
  /// A menu bar listing top-level [menus].
  const CyberdeckMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// Top-level menu definitions.
  final List<RawMenuEntry> menus;

  /// Semantic label for the bar.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.menuStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(theme, RawCorner.small);
    final panelBorder = cyberdeckBorder(theme, RawCorner.medium);
    return RawMenuBar(
      menus: menus,
      semanticLabel: semanticLabel,
      barBuilder: (context, items) => DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(bottom: BorderSide(color: c.rule)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.small,
            vertical: CyberdeckSpacing.tight,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: items),
        ),
      ),
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
        child: SizedBox(height: 1, child: ColoredBox(color: c.rule)),
      ),
      surfaceBuilder: (context, info, items) => CyberdeckTheme(
        data: theme,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 180,
            maxWidth: info.maxSize.width.clamp(180, 280),
            maxHeight: info.maxSize.height,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.raised,
              shape: panelBorder.copyWith(
                side: BorderSide(color: c.fillEdge, width: theme.stroke * 1.5),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: panelBorder,
                textDirection: dir,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: CyberdeckSpacing.tight,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        final off = states.contains(WidgetState.disabled);
        final active =
            !off &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.selected) ||
                states.contains(WidgetState.pressed));
        final top = level == RawMenuLevel.bar;
        final fill = active ? c.fill : (top ? c.surface : c.raised);
        final ink = off
            ? c.inkFaint
            : active
            ? c.onFill
            : c.ink;
        if (top) {
          return RawTapTargetPadding(
            child: CyberdeckFace(
              fill: fill,
              edge: active ? c.fillEdge : c.surface,
              foreground: ink,
              border: border,
              builder: (context, fg) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CyberdeckSpacing.medium,
                  vertical: CyberdeckSpacing.small,
                ),
                child: DefaultTextStyle(
                  style: cyberdeckLabelStyle(
                    context,
                    theme.textTheme.caption.copyWith(color: fg),
                  ),
                  child: cyberdeckCaps(context, Text(entry.label)),
                ),
              ),
            ),
          );
        }
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.label,
                      style: theme.textTheme.body.copyWith(color: ink),
                    ),
                  ),
                  if (entry.shortcut != null)
                    Text(
                      entry.shortcut!,
                      style: theme.textTheme.mono.copyWith(
                        fontSize: 11,
                        color: active ? ink : c.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A keyboard-driven command palette built on ui_core's [RawCommandPalette].
///
/// ```dart
/// CyberdeckCommandPalette(commands: [RawCommand(label: 'Add book', onPressed: () {})])
/// ```
class CyberdeckCommandPalette extends StatelessWidget {
  /// A command palette searching [commands].
  const CyberdeckCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.maxHeight = 320,
    this.autofocus = false,
  });

  /// Searchable commands.
  final List<RawCommand> commands;

  /// Called when a command is selected.
  final ValueChanged<RawCommand>? onSelected;

  /// The search field's placeholder.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.searchFieldLabel]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? hintText;

  /// Maximum list height.
  final double maxHeight;

  /// Whether the search box takes focus immediately.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(theme, RawCorner.large);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.raised,
        shape: border.copyWith(
          side: BorderSide(color: c.fillEdge, width: theme.stroke * 1.5),
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: border, textDirection: dir),
        child: Padding(
          padding: const EdgeInsets.all(CyberdeckSpacing.regular),
          child: RawCommandPalette(
            commands: commands,
            onSelected: onSelected,
            maxHeight: maxHeight,
            autofocus: autofocus,
            fieldBuilder: (context, field) => CyberdeckTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText:
                  hintText ??
                  RawWidgetsLocalizations.of(context).searchFieldLabel,
              leading: Icon(LucideIcons.search, size: 18, color: c.inkMuted),
              onSubmitted: (_) => field.submit(),
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsets.fromLTRB(
                CyberdeckSpacing.small,
                CyberdeckSpacing.medium,
                CyberdeckSpacing.small,
                CyberdeckSpacing.tight,
              ),
              child: DefaultTextStyle(
                style: cyberdeckLabelStyle(
                  context,
                  theme.textTheme.caption.copyWith(color: c.inkMuted),
                ),
                child: cyberdeckCaps(context, Text(group)),
              ),
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.all(CyberdeckSpacing.large),
              child: Text(
                'No matching commands.',
                style: theme.textTheme.secondary,
              ),
            ),
            itemBuilder: (context, command, states) {
              final active =
                  states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed);
              final fill = active ? c.fill : c.raised;
              final ink = active ? c.onFill : c.ink;
              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: ColoredBox(
                  color: fill,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CyberdeckSpacing.medium,
                      vertical: CyberdeckSpacing.small,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            command.label,
                            style: theme.textTheme.body.copyWith(color: ink),
                          ),
                        ),
                        if (command.shortcut != null)
                          CyberdeckKbd(keys: command.shortcut!.split('+')),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Opens a modal [CyberdeckCommandPalette] inside a [showCyberdeckDialog] route.
///
/// [hintText] is the palette's placeholder: null for the reader's word for
/// search ([CyberdeckCommandPalette.hintText]).
///
/// ```dart
/// showCyberdeckCommandPalette(context: context, commands: [RawCommand(label: 'Settings', onPressed: () {})])
/// ```
Future<RawCommand?> showCyberdeckCommandPalette({
  required BuildContext context,
  required List<RawCommand> commands,
  String? hintText,
}) => showCyberdeckDialog<RawCommand>(
  context: context,
  builder: (dialogContext) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: CyberdeckCommandPalette(
      commands: commands,
      hintText: hintText,
      autofocus: true,
      onSelected: (cmd) {
        Navigator.of(dialogContext).pop(cmd);
        cmd.onPressed?.call();
      },
    ),
  ),
);
