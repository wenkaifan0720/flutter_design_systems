import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/menu_row.dart';
import '../../parts/paint.dart';
import '../../theme.dart';

/// Civic's menu over a selection: Cut, Copy, Paste, Select all and what else
/// the platform offers, in the app's language. On a phone or a tablet a row of menu
/// rows above the selection, on a desktop a column of them at the pointer,
/// both on Civic's menu panel.
///
/// ```dart
/// RawTextField(contextMenuBuilder: CivicTextSelectionMenu.editable)
/// ```
class CivicTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const CivicTextSelectionMenu({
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
  ) => CivicTextSelectionMenu(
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
            final row = CivicMenuRow(label: item.label, states: states);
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
    return CivicMenuPanel(
      minWidth: bar ? 0 : 200,
      maxWidth: double.infinity,
      child: rows,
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

/// Civic's selection handles: a disc in the action colour, ringed in
/// the text colour, on a stem under each end of the selection. On a desktop there are none, as a
/// pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: CivicTextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class CivicTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(24.0, 26.0),
    handleBuilder: (context, type, lineHeight) {
      final t = context.civicTheme;
      return CustomPaint(painter: _HandlePainter(t.action, t.textPrimary));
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
  const _HandlePainter(this.fill, this.ring);

  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const radius = 7.0;
    final head = Offset(x, size.height - radius - 3);
    canvas
      ..drawRect(Rect.fromLTRB(x - 1, 0, x + 1, head.dy), Paint()..color = ring)
      ..drawCircle(head, radius + 2, Paint()..color = ring)
      ..drawCircle(head, radius, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.ring != ring;
}

/// Civic's lens over the text under a drag on Android and iOS: the menu panel's corners, hairline and
/// shadow,
/// placed and moved as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: CivicTextMagnifier.configuration)
/// ```
class CivicTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const CivicTextMagnifier({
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
    TargetPlatform.android || TargetPlatform.iOS => CivicTextMagnifier(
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
    final t = context.civicTheme;
    final panel = civicFloating(
      color: t.background,
      hairline: t.floatingEdge,
      dark: t.isDark,
      shape: civicShape(
        t,
        RawStyleOf([t.menuStyle], const {}),
        RawCorner.small,
      ),
    );
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: panel.shape,
        shadows: panel.shadows,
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
