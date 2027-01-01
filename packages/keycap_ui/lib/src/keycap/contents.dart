/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'navigation.dart';
import 'select.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [KeycapSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const KeycapContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         KeycapSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         KeycapSectionHeader(Text('Configure')),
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
/// KeycapContents(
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
class KeycapContents extends StatelessWidget {
  /// Shows the headings of [child].
  const KeycapContents({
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
    final theme = KeycapTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: KeycapSpacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              // Beside the legends, which have the key's wall before them.
              padding: const EdgeInsets.fromLTRB(
                KeycapSpacing.large + KeycapSpacing.small,
                0,
                KeycapSpacing.large + KeycapSpacing.small,
                KeycapSpacing.tight,
              ),
              child: keycapText(
                keycapCaps(
                  Text(RawWidgetsLocalizations.of(context).contentsLabel),
                  locale: Localizations.maybeLocaleOf(context),
                ),
                style: theme.textTheme.legend,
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
        // Room for the key of the one that is read.
        ? EdgeInsets.fromLTRB(
            KeycapSpacing.regular,
            KeycapSpacing.tight,
            KeycapSpacing.regular,
            KeycapSpacing.regular + MediaQuery.paddingOf(context).bottom,
          )
        : EdgeInsets.zero,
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
    final theme = KeycapTheme.of(context);
    final isRead = states.contains(WidgetState.selected);
    final face = keycapPlaceFace(theme, states, isRead, theme.strength);
    final height = math.max(40.0, RawTapTargets.of(context).sizeOn().height);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: AnimatedKeycapCap(
        decoration: face,
        walls: keycapWalls(theme, height),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            KeycapSpacing.medium + depth * KeycapSpacing.medium,
            KeycapSpacing.tight,
            KeycapSpacing.medium,
            KeycapSpacing.tight,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text(
              entry.label,
              style: theme.textTheme.label.copyWith(
                color: isRead ? face.legend : theme.colors.text,
                fontWeight: isRead ? FontWeight.w600 : FontWeight.w500,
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
    pagePadding: KeycapSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => KeycapMenuReveal(
      animation: info.animation,
      below: info.side != RawPopoverSide.above,
      child: KeycapMenuPanel(
        scroll: false,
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
    final theme = KeycapTheme.of(context), c = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: margin,
            vertical: KeycapSpacing.small,
          ),
          child: Row(
            spacing: KeycapSpacing.small,
            children: [
              Expanded(
                child: RawContentsTitle(
                  contents: contents,
                  style: theme.textTheme.secondary,
                  sectionStyle: theme.textTheme.label,
                ),
              ),
              KeycapListArrow(
                open: isOpen,
                child: keycapGlyph(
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
    );
  }
}
