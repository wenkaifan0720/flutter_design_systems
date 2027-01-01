/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/menu.dart';
import '../theme.dart';
import 'pane.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [TermSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const TermContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         TermSectionHeader(title: Text('Install')),
///         Text('Add the package.'),
///         TermSectionHeader(title: Text('Configure')),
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
/// TermContents(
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
class TermContents extends StatelessWidget {
  /// Shows the headings of [child].
  const TermContents({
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
    // 28 cells, so that a row is one line; with large text as many as there is
    // room for.
    sideWidth:
        16 +
        context.termGrid.cols(math.min(28, 344 ~/ context.termGrid.cellWidth)),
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
    final theme = TermTheme.of(context), grid = context.termGrid;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                grid.cellWidth,
                0,
                grid.cellWidth,
                grid.lineHeight / 2,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: theme.dimStyle,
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
    final cell = context.termGrid.cellWidth;
    return RawTapTargetPadding(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: TermMenuRow(
        states: states,
        label: depth == 0
            ? Text(entry.label)
            : Padding(
                padding: EdgeInsetsDirectional.only(start: 2 * depth * cell),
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
    pagePadding: context.termGrid.cellWidth,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => TermMenuReveal(
      info: info,
      child: TermPane(
        raised: true,
        focused: true,
        padding: EdgeInsets.zero,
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
    final theme = TermTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.background,
        border: Border(bottom: BorderSide(color: theme.rule)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: math.max(0, margin - context.termGrid.cellWidth),
        ),
        child: RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: TermMenuRow(
            states: states,
            label: RawContentsTitle(
              contents: contents,
              sectionStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: context.termGlyphs.dropdown,
          ),
        ),
      ),
    );
  }
}
