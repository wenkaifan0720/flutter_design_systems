import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';

/// The menu over a selection in a Hologram field: Cut, Copy, Paste, Select
/// All and what else the platform offers, as menu rows ([HologramMenuRow])
/// in a panel of light ([HologramPanel]). On a phone it stands as one row
/// over the selection (under it where there is no room above), further
/// entries on pages turned by a chevron at its ends; on a desktop it is a
/// column at the pointer. ui_core's `RawTextSelectionMenu` places it and
/// words its entries.
///
/// [HologramTextField] shows it by default, and iOS's own edit menu where
/// the field can show that, as `TextField` does.
///
/// {@category Inputs}
class HologramTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const HologramTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
    this.style,
  });

  /// Where the selection is.
  final TextSelectionToolbarAnchors anchors;

  /// The entries.
  final List<ContextMenuButtonItem> buttonItems;

  /// The panel's and its rows' style over
  /// [HologramThemeData.textContextMenuStyle], as [HologramMenu.style].
  final RawStyle? style;

  /// The menu for [editableTextState]'s selection: an
  /// `EditableTextContextMenuBuilder`. iOS's own edit menu where the field
  /// can show it; Hologram's elsewhere.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    if (SystemContextMenu.isSupportedByField(editableTextState)) {
      return SystemContextMenu.editableText(
        editableTextState: editableTextState,
        items: RawTextSelectionMenu.systemItems(context, editableTextState),
      );
    }
    return HologramTextContextMenu(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: editableTextState.contextMenuButtonItems,
    );
  }

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _menu,
  );

  Widget _menu(BuildContext context, RawTextSelectionMenuDetails menu) {
    final theme = HologramTheme.of(context);
    final look = style ?? theme.textContextMenuStyle;
    final Widget items = switch (menu.layout) {
      // A phone's: keys side by side, as wide as their words.
      RawTextSelectionMenuLayout.bar => Padding(
        padding: const EdgeInsets.all(4),
        child: RawTextSelectionMenuBar(
          previousBuilder: (context, onPressed) =>
              _turn(context, onPressed, forward: false),
          nextBuilder: (context, onPressed) =>
              _turn(context, onPressed, forward: true),
          children: [
            for (final item in menu.items)
              _key(
                label: item.label,
                onPressed: item.onPressed,
                child: Text(item.label, maxLines: 1),
              ),
          ],
        ),
      ),
      RawTextSelectionMenuLayout.list => ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 160, maxWidth: 280),
        child: IntrinsicWidth(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in menu.items)
                  _row(
                    label: item.label,
                    onPressed: item.onPressed,
                    style: look,
                  ),
              ],
            ),
          ),
        ),
      ),
    };
    return HologramPanel(style: look, child: items);
  }

  static Widget _row({
    required String label,
    required VoidCallback? onPressed,
    RawStyle? style,
  }) => RawButton(
    onPressed: onPressed,
    mouseCursor: SystemMouseCursors.basic,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) =>
        HologramMenuRow(label: Text(label), states: states, style: style),
  );

  // A key of the phone's bar: lit under a press, as wide as [child].
  static Widget _key({
    required String label,
    required VoidCallback? onPressed,
    required Widget child,
  }) => RawButton(
    onPressed: onPressed,
    mouseCursor: SystemMouseCursors.basic,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final theme = HologramTheme.of(context);
      return HologramSurface(
        kind: HologramSurfaceKind.quiet,
        states: states,
        radius: theme.controlRadius - 2,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: DefaultTextStyle(
                style: theme.textTheme.label.copyWith(color: theme.colors.ink),
                child: IconTheme.merge(
                  data: IconThemeData(color: theme.colors.inkMuted),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  static Widget _turn(
    BuildContext context,
    VoidCallback onPressed, {
    required bool forward,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    return IntrinsicWidth(
      child: _key(
        label: forward ? words.nextPageTooltip : words.previousPageTooltip,
        onPressed: onPressed,
        child: IconTheme.merge(
          data: IconThemeData(size: hologramGlyphSize(context, 18)),
          child: HologramTheme.glyph(
            context,
            forward ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
          ),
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
