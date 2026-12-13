import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import 'field.dart';

/// The menu over selected text (Cut, Copy, Paste, Select all): a row of
/// keys on a raised plate over a touch selection, a list at the pointer on
/// a desktop. [PolariscopeTextField] shows it; give [editable] to any
/// other `EditableText`'s `contextMenuBuilder`.
///
/// {@category Inputs}
class PolariscopeTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] placed by [anchors].
  const PolariscopeTextSelectionMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is.
  final TextSelectionToolbarAnchors anchors;

  /// The actions.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [editableTextState]'s selection: an
  /// `EditableTextContextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => PolariscopeTextSelectionMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: editableTextState.contextMenuButtonItems,
  );

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: (context, menu) {
      final rows = [
        for (final item in menu.items)
          _row(label: item.label, onPressed: item.onPressed),
      ];
      return PolariscopeMenuSurface(
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: switch (menu.layout) {
            RawTextSelectionMenuLayout.bar => RawTextSelectionMenuBar(
              previousBuilder: (context, onPressed) =>
                  _turn(context, onPressed, forward: false),
              nextBuilder: (context, onPressed) =>
                  _turn(context, onPressed, forward: true),
              children: [for (final r in rows) IntrinsicWidth(child: r)],
            ),
            RawTextSelectionMenuLayout.list => IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          },
        ),
      );
    },
  );

  Widget _row({
    required String label,
    required VoidCallback? onPressed,
    Widget? icon,
  }) => RawButton(
    onPressed: onPressed,
    // The pointer keeps its arrow over the menu, as over a platform's.
    mouseCursor: SystemMouseCursors.basic,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) => icon == null
        ? PolariscopeMenuItem(label: label, states: states)
        : PolariscopeMenuItem(label: '', icon: icon, states: states),
  );

  // A turn of the bar's page: a row as the menu's, a chevron toward the
  // page it shows.
  Widget _turn(
    BuildContext context,
    VoidCallback onPressed, {
    required bool forward,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    return IntrinsicWidth(
      child: _row(
        label: forward ? words.nextPageTooltip : words.previousPageTooltip,
        onPressed: onPressed,
        icon: PolariscopeIcon(
          forward ? PolariscopeIcons.chevronEnd : PolariscopeIcons.chevronStart,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('buttonItems', buttonItems.length));
  }
}
