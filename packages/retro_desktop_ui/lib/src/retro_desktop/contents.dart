/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'glyphs.dart';
import 'parts/common.dart';
import 'parts/face.dart';
import 'parts/glyph.dart';
import 'parts/presence.dart';
import 'theme.dart';
import 'tokens.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [RetroDesktopSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const RetroDesktopContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         RetroDesktopSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         RetroDesktopSectionHeader(Text('Configure')),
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
/// RetroDesktopContents(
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
class RetroDesktopContents extends StatelessWidget {
  /// Shows the headings of [child].
  const RetroDesktopContents({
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
    final t = retroDesktopThemeHere(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: RetroDesktopSpacing.s16,
        top: RetroDesktopSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              // As much as the entries have on their sides.
              padding: t.density
                  .apply(
                    const EdgeInsets.symmetric(horizontal: 10),
                    Directionality.of(context),
                  )
                  .copyWith(bottom: 8),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: t.textTheme.meta.copyWith(color: t.colors.textSecondary),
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
    padding: EdgeInsets.only(
      bottom: onShown == null ? MediaQuery.paddingOf(context).bottom : 0,
    ),
    onShown: onShown,
    entryBuilder: (context, entry, states) =>
        _Entry(entry: entry, depth: contents.depthOf(entry), states: states),
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context), c = t.colors;
    return retroDesktopSurface(
      states: states,
      bevel: false,
      ringInside: true,
      component: RetroDesktopStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.highlight
              : states.contains(WidgetState.pressed)
              ? c.platinumDark
              : c.platinum.withValues(alpha: 0),
        ),
        side: const WidgetStatePropertyAll(BorderSide.none),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(10 + depth * 14, 8, 10, 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(
            20,
            RawTapTargets.of(context).sizeOn().height - 16,
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Text(entry.label),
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
    pagePadding: RetroDesktopSpacing.s16,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => RetroDesktopPresence(
      animation: info.animation,
      child: retroDesktopPanel(
        context,
        child: _List(contents: contents, onShown: (_) => info.close()),
      ),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final t = RetroDesktopTheme.of(context), c = t.colors;
    // A Container counts the line below as part of its edge: the words stand in
    // the middle above it.
    return Container(
      decoration: BoxDecoration(
        color: c.platinum,
        border: Border(bottom: BorderSide(color: c.outline)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: math.max(0, margin - 10),
        vertical: 4,
      ),
      child: retroDesktopSurface(
        states: states,
        bevel: false,
        ringInside: true,
        component: RetroDesktopStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.pressed)
                ? c.platinumDark
                : c.platinum.withValues(alpha: 0),
          ),
          side: const WidgetStatePropertyAll(BorderSide.none),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: math.min(margin, 10),
          vertical: 8,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: RawContentsTitle(
                  contents: contents,
                  style: t.textTheme.meta.copyWith(color: c.textSecondary),
                  sectionStyle: t.textTheme.chrome,
                ),
              ),
              retroDesktopGlyph(
                Icon(
                  isOpen
                      ? RetroDesktopGlyphs.chevronUp
                      : RetroDesktopGlyphs.chevronDown,
                ),
                size: 16,
                color: c.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
