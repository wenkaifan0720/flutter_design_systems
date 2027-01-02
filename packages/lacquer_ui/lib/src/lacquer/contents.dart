/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'focus_lines.dart';
import 'menu_frame.dart';
import 'plate.dart';
import 'text_field.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [LacquerSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const LacquerContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         LacquerSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         LacquerSectionHeader(Text('Configure')),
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
/// LacquerContents(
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
class LacquerContents extends StatelessWidget {
  /// Shows the headings of [child].
  const LacquerContents({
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
    final theme = LacquerTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: LacquerSpacing.regular,
        top: LacquerSpacing.large,
        end: LacquerSpacing.regular,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 14,
                bottom: LacquerSpacing.small,
              ),
              child: lacquerText(
                Text(RawWidgetsLocalizations.of(context).contentsLabel),
                style: theme.textTheme.label.copyWith(
                  color: theme.colors.textMuted,
                ),
                caps: true,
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

    // A baton of brass on the line.
    markBuilder: onShown != null
        ? null
        : (context) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 2,
              height: double.infinity,
              child: ColoredBox(color: LacquerTheme.of(context).colors.accent),
            ),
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
    final theme = LacquerTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    final isFocused = states.contains(WidgetState.focused);
    final isHovered = states.contains(WidgetState.hovered);
    if (isInMenu) {
      return LacquerMenuRow(
        label: Padding(
          padding: EdgeInsetsDirectional.only(
            start: depth * LacquerSpacing.regular,
          ),
          child: Text(entry.label),
        ),
        chosen: isRead,
        highlighted: isFocused || states.contains(WidgetState.pressed),
        hovered: isHovered,
      );
    }
    return LacquerFocusLines(
      focused: isFocused,
      inset: 4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: isRead ? c.accent : c.line, width: 2),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              14 + depth * LacquerSpacing.medium,
              LacquerSpacing.tight,
              LacquerSpacing.medium,
              LacquerSpacing.tight,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: Text(
                entry.label,
                style: theme.textTheme.body.copyWith(
                  color: isRead || isHovered ? c.text : c.textMuted,
                  fontWeight: isRead ? FontWeight.w500 : FontWeight.w400,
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
    pagePadding: LacquerSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => LacquerMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: lacquerMenuFrame(
        context,
        style: null,
        inside: (padding) => Padding(
          padding: padding,
          child: _List(contents: contents, onShown: (_) => info.close()),
        ),
      ),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = LacquerTheme.of(context), c = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(
          bottom: BorderSide(color: c.line, width: theme.stroke),
        ),
      ),
      child: LacquerFocusLines(
        focused: states.contains(WidgetState.focused),
        inset: 6,
        reach: .5,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: margin,
              vertical: LacquerSpacing.small,
            ),
            child: Row(
              spacing: LacquerSpacing.small,
              children: [
                Expanded(
                  child: RawContentsTitle(
                    contents: contents,
                    style: theme.textTheme.secondary,
                    sectionStyle: theme.textTheme.body.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                LacquerListArrow(
                  open: isOpen,
                  child: lacquerGlyph(
                    context,
                    RawGlyph.dropdown,
                    size: 18,
                    color: c.textMuted,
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
