/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';
import 'scroll_area.dart';
import 'select.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [HyperSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const HyperContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         HyperSectionHeader(title: Text('Install')),
///         Text('Add the package.'),
///         HyperSectionHeader(title: Text('Configure')),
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
/// HyperContents(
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
class HyperContents extends StatelessWidget {
  /// Shows the headings of [child].
  const HyperContents({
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
    final type = HyperTheme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 20, top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 18, bottom: 8),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: type.secondary,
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
    padding: onShown == null
        // Room for the line of the keyboard.
        ? EdgeInsets.fromLTRB(4, 4, 4, 4 + MediaQuery.paddingOf(context).bottom)
        : const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
    final theme = HyperTheme.of(context);
    final part = HyperPart(context, [
      hyperItemStyle(isInMenu ? theme.menuStyle : theme.navigationStyle),
    ], states);
    final c = part.colors;
    final isRead = states.contains(WidgetState.selected);
    return HyperSurface(
      states: part.states,
      feel: part.feel,
      hoverBy: hyperRowHover,
      face: HyperFace(
        fill: isRead && !isInMenu ? c.chosen : c.chosen.withValues(alpha: 0),
        // A pill around one line of text.
        radius: part.feel.corners == 0 ? 0 : (isInMenu ? 14 : 20),
        line: part.isFocused ? 1 : 0,
        lineGap: -2.5,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: part.height(isInMenu ? 44 : 40)),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(14 + depth * 14, 8, 14, 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text(
              entry.label,
              style: part.text(
                isInMenu || isRead
                    ? part.theme.textTheme.bodyStrong
                    : part.theme.textTheme.body,
                part.ink(
                  isInMenu
                      ? (isRead ? part.accent : c.ink)
                      : (isRead ? c.ink : c.inkMuted),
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
    pagePadding: 16,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => HyperMenuPanel(
      info: info,
      child: _List(contents: contents, onShown: (_) => info.close()),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final part = HyperPart(context, const [], states);
    final c = part.colors, type = part.theme.textTheme;
    return ColoredBox(
      color: hyperGroundColor(part),
      child: HyperSurface(
        states: part.states,
        feel: part.feel,
        sink: 0,
        face: HyperFace(
          fill: c.chosen.withValues(alpha: 0),
          radius: 0,
          line: part.isFocused ? 1 : 0,
          lineGap: -2.5,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height(48)),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: RawContentsTitle(
                    contents: contents,
                    style: type.secondary,
                    sectionStyle: type.bodyStrong,
                  ),
                ),
                HyperIcon(
                  isOpen ? HyperIcons.chevronUp : HyperIcons.chevronDown,
                  size: 18,
                  color: c.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
