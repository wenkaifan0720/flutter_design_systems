/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../parts/content.dart';
import '../parts/corners.dart';
import '../parts/end_glyph.dart';
import '../parts/option_paper.dart';
import '../parts/presence.dart';
import '../parts/state_face.dart';
import '../style.dart';
import '../theme.dart';
import 'pressable/pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [LedgerHead] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const LedgerContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         LedgerHead(Text('Install')),
///         Text('Add the package.'),
///         LedgerHead(Text('Configure')),
///         Text('Choose a theme.'),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// A long article that is built as it is read names its headings by their row:
///
/// ```dart
/// LedgerContents(
///   child: CustomScrollView(
///     slivers: [
///       RawSliverList.builder(
///         headings: const {
///           0: RawContentsEntry('Install'),
///           40: RawContentsEntry('Configure'),
///         },
///         itemCount: 90,
///         itemBuilder: (context, index) => Text('Paragraph $index'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Navigation}
class LedgerContents extends StatelessWidget {
  /// Shows the headings of [child].
  const LedgerContents({
    super.key,
    this.controller,
    this.onChanged,
    this.maxPageWidth = 720,
    required this.child,
  });

  /// Goes to a heading by its id, such as for a link, and knows which one is
  /// read.
  final RawContentsController? controller;

  /// Called with the heading that is read when people rest at another one, such
  /// as to put it in the address of the page.
  final ValueChanged<RawContentsEntry>? onChanged;

  /// How wide the page is at most. In more room it stands in the middle, together
  /// with its list, and a wheel beside them scrolls it too.
  final double maxPageWidth;

  /// The page, with its scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawContents(
    controller: controller,
    onChanged: onChanged,
    sideWidth: math.min(300, MediaQuery.textScalerOf(context).scale(200)),
    minPageWidth: 640,
    maxPageWidth: maxPageWidth,
    sideBuilder: (context, contents) => _Side(contents: contents),
    topBuilder: (context, contents) => _Top(contents: contents),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawContentsController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty.has('onChanged', onChanged))
      ..add(DoubleProperty('maxPageWidth', maxPageWidth, defaultValue: 720));
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: LedgerSpacing.s16,
        top: LedgerSpacing.s24,
        end: LedgerSpacing.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: LedgerChromeMetrics.navPad,
                bottom: LedgerSpacing.s8,
              ),
              child: ledgerText(
                Text(RawWidgetsLocalizations.of(context).contentsLabel),
                upper: true,
                style: t.label,
              ),
            ),
          ),
          Flexible(child: _List(contents: contents)),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.contents, this.onShown});

  final RawContentsDetails contents;
  // Null beside the page.
  final ValueChanged<RawContentsEntry>? onShown;

  @override
  Widget build(BuildContext context) => RawContentsList(
    contents: contents,
    padding: EdgeInsets.fromLTRB(
      // Room for the line around the one that is read.
      onShown == null ? 1 : 0,
      onShown == null ? 1 : 0,
      onShown == null ? 1 : 0,
      onShown == null ? 8 + MediaQuery.paddingOf(context).bottom : 0,
    ),
    onShown: onShown,
    entryBuilder: (context, entry, states) => _Entry(
      entry: entry,
      depth: contents.depthOf(entry),
      states: states,
      isInMenu: onShown != null,
    ),
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
    required this.isInMenu,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;
  final bool isInMenu;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final isRead = states.contains(WidgetState.selected);
    if (isInMenu) {
      return LedgerOptionRow(
        states: states,
        // The row leaves 12 after it.
        leading: depth == 0
            ? null
            : SizedBox(width: depth * LedgerSpacing.s16 - LedgerSpacing.s12),
        label: Text(entry.label),
      );
    }
    final corners = ledgerRadius(
      t,
      LedgerStyleOf([t.components.navBar], states),
      RawCorner.medium,
    );
    return LedgerStateSurface(
      states: states,
      borderRadius: corners,
      child: DecoratedBox(
        decoration: RawBoxDecoration(
          color: isRead ? t.selectedFill : null,
          borderRadius: corners,
          boxShadow: isRead
              ? [BoxShadow(color: t.selectedRing, spreadRadius: 1)]
              : null,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              LedgerChromeMetrics.navPad + depth * LedgerSpacing.s12,
              LedgerSpacing.s6,
              LedgerChromeMetrics.navPad,
              LedgerSpacing.s6,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: Text(
                entry.label,
                style: t.navLink.copyWith(
                  // For a title of two lines.
                  height: 1.3,
                  color: isRead ? t.textPrimary : t.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: MediaQuery.widthOf(context) < 600
        ? LedgerChromeMetrics.gutter
        : LedgerChromeMetrics.gutterWide,
    buttonBuilder: _button,
    overlayBuilder: (context, info) => FadeTransition(
      opacity: info.animation.drive(ledgerPresence),
      child: ledgerOptionPaper(
        context,
        _List(contents: contents, onShown: (_) => info.close()),
      ),
    ),
  );

  Widget _button(BuildContext context, RawOverlayAnchor anchor, double margin) {
    final t = context.ledgerTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.background,
        border: Border(bottom: BorderSide(color: t.hairline)),
      ),
      child: LedgerPressable(
        onTap: anchor.toggle,
        expanded: anchor.isOpen,
        excludeChild: false,
        ringInsets: EdgeInsets.symmetric(horizontal: margin, vertical: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: margin,
              vertical: LedgerSpacing.s8,
            ),
            child: Row(
              spacing: LedgerSpacing.s8,
              children: [
                Expanded(
                  child: RawContentsTitle(
                    contents: contents,
                    style: t.bodySmall.copyWith(color: t.textSecondary),
                    sectionStyle: t.rowTitle,
                  ),
                ),
                LedgerRoleGlyph(
                  anchor.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                  anchor.isOpen
                      ? LucideIcons.chevronUp
                      : LucideIcons.chevronDown,
                  size: 18,
                  color: t.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
