import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'popovers.dart';
import 'theme.dart';

/// Gloss's menu over a selection: Cut, Copy, Paste, Select all and what else
/// the platform offers, in the app's language. On a phone or a tablet a row of menu
/// rows above the selection, on a desktop a column of them at the pointer,
/// both on Gloss's menu panel.
///
/// ```dart
/// RawTextField(contextMenuBuilder: GlossTextSelectionMenu.editable)
/// ```
class GlossTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const GlossTextSelectionMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is ([EditableTextState.contextMenuAnchors]).
  final TextSelectionToolbarAnchors anchors;

  /// The entries ([EditableTextState.contextMenuButtonItems]).
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [editableTextState]'s selection, for a field's
  /// `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => GlossTextSelectionMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: editableTextState.contextMenuButtonItems,
  );

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _card,
  );

  static Widget _card(BuildContext context, RawTextSelectionMenuDetails menu) {
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    final entries = [
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          enabled: item.onPressed != null,
          semanticLabel: item.label,
          excludeSemantics: true,
          builder: (context, states, _) {
            final row = GlossMenuRow(label: Text(item.label), states: states);
            return bar ? IntrinsicWidth(child: row) : row;
          },
        ),
    ];
    final rows = bar
        ? Wrap(children: entries)
        : IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: entries,
            ),
          );
    return GlossMenuPanel(
      minWidth: bar ? 0 : 200,
      children: bar ? [rows] : entries,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextSelectionToolbarAnchors>('anchors', anchors),
      )
      ..add(
        IterableProperty<ContextMenuButtonItem>('buttonItems', buttonItems),
      );
  }
}

/// Gloss's selection handles: a glazed jade bead, lit at its top, on a
/// stem under each end of the selection. On a desktop there are none, as a
/// pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: GlossTextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class GlossTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(24.0, 26.0),
    handleBuilder: (context, type, lineHeight) {
      final c = GlossTheme.of(context).colors;
      return CustomPaint(
        painter: _HandlePainter(c.jade, c.jadeText, const Color(0x8CFFFFFF)),
      );
    },
  );

  /// The handles for [platform]: [touch] on Android, iOS and Fuchsia, none on
  /// macOS, Windows and Linux.
  static TextSelectionControls forPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android ||
        TargetPlatform.fuchsia ||
        TargetPlatform.iOS => touch,
        _ => RawTextSelectionControls.platform(platform),
      };
}

class _HandlePainter extends CustomPainter {
  const _HandlePainter(this.fill, this.stem, this.glint);

  final Color fill;
  final Color stem;
  final Color glint;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const radius = 8.0;
    final head = Offset(x, size.height - radius - 2);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 1, 0, x + 1, head.dy),
          const Radius.circular(1),
        ),
        Paint()..color = stem,
      )
      ..drawCircle(head, radius, Paint()..color = stem)
      ..drawCircle(head, radius - 1, Paint()..color = fill)
      ..drawOval(
        Rect.fromCenter(
          center: head.translate(0, -radius / 2),
          width: radius * 1.3,
          height: radius * 0.75,
        ),
        Paint()..color = glint,
      );
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.fill != fill ||
      oldDelegate.stem != stem ||
      oldDelegate.glint != glint;
}

/// Gloss's lens over the text under a drag on Android and iOS: the menu panel's corners on a soft shadow,
/// placed and moved as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: GlossTextMagnifier.configuration)
/// ```
class GlossTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const GlossTextMagnifier({
    super.key,
    required this.magnifierInfo,
    this.controller,
  });

  /// The lens on Android and iOS, none elsewhere: a field's
  /// `magnifierConfiguration`.
  static const TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(magnifierBuilder: _build);

  static Widget? _build(
    BuildContext context,
    MagnifierController controller,
    ValueNotifier<MagnifierInfo> magnifierInfo,
  ) => switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS => GlossTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
    ),
    _ => null,
  };

  /// Where the drag is, from the configuration's builder.
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  /// Shows and hides the lens, from the configuration's builder.
  final MagnifierController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            glossCorner(theme, RawCorner.medium),
          ),
        ),
        shadows: [
          BoxShadow(
            color: theme.colors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ValueNotifier<MagnifierInfo>>(
          'magnifierInfo',
          magnifierInfo,
        ),
      )
      ..add(
        DiagnosticsProperty<MagnifierController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}
