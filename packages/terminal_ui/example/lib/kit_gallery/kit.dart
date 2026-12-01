/// The host every Terminal gallery page and every slipway screen renders
/// in: a [TermApp], night or paper, its toasts hosted, a finger's floors
/// under 600 wide and a pointer's above.
///
/// Demos import only the Terminal barrel, this file (with slipway's data and
/// ui_core's radio group keyboard fix), kit_slipway.dart and Flutter.
library;

import 'package:terminal_ui/terminal_ui.dart';
import 'package:terminal_ui/terminal_parts.dart' show termInventory;

export 'package:terminal_ui/terminal_ui.dart' show RawRadioGroupTraversal;

export 'slipway_data.dart';

/// The direction every page is shown in; a link's `dir=rtl` shows them
/// right to left.
TextDirection kitShownDirection = TextDirection.ltr;

/// The text scale the example shows at (a link's `scale=2`); 1: the
/// platform's own.
double kitTextScale = 1;

/// What a gallery page's back key does (the example sets it while a part's
/// page shows); null: no back key.
VoidCallback? kitOnBack;

/// [home] in [theme], or else the preset the lab applied (theme.dart's
/// [kitPreset]) by [brightness], laid out [direction] (null:
/// [kitShownDirection]).
Widget kitApp({
  required Brightness brightness,
  required Widget home,
  TextDirection? direction,
  TermThemeData? theme,
}) {
  final data = theme ?? TermThemeData.of(brightness);
  final dir = direction ?? kitShownDirection;
  // The text scale stands above the app, where Terminal's theme reads it to
  // grow the grid.
  return Builder(
    builder: (context) => MediaQuery(
      data: kitTextScale == 1
          ? MediaQuery.of(context)
          : MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(kitTextScale)),
      child: TermApp(
        debugShowCheckedModeBanner: false,
        title: 'slipway',
        color: data.background,
        theme: data,
        darkTheme: data,
        brightness: data.brightness,
        builder: (context, child) => Directionality(
          textDirection: dir,
          child: Builder(
            builder: (context) {
              // A phone's width is reached by a finger, a desk's by a pointer.
              final narrow = MediaQuery.sizeOf(context).width < 600;
              return RawTapTargetScope(
                targets: RawTapTargets.of(
                  context,
                ).copyWith(input: narrow ? RawInput.touch : RawInput.pointer),
                child: child!,
              );
            },
          ),
        ),
        home: home,
      ),
    ),
  );
}

/// A gallery page: a title line and [sections] down a scroll, one page
/// margin (a cell) round them.
Widget kitScreen({
  required Brightness brightness,
  required String title,
  required List<Widget> sections,
}) => kitApp(
  brightness: brightness,
  home: _KitPage(title: title, sections: sections),
);

class _KitPage extends StatelessWidget {
  const _KitPage({required this.title, required this.sections});

  final String title;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TermTopBar(
            leading: kitOnBack == null
                ? null
                : TermIconButton(
                    glyph: Text(
                      Directionality.of(context) == TextDirection.rtl
                          ? '→'
                          : '←',
                    ),
                    semanticLabel: 'back to the overview',
                    onPressed: kitOnBack,
                  ),
            title: Text('terminal_ui'),
            subtitle: Text(title),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: grid.cellWidth,
                vertical: grid.lineHeight,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: grid.cols(96)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final section in sections) ...[
                        section,
                        SizedBox(height: grid.lineHeight),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A section of a gallery page: [title] over [children], a line between
/// each.
Widget kitSection(String title, {required List<Widget> children}) => Builder(
  builder: (context) {
    final grid = context.termGrid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TermSectionHeader(title: Text(title)),
        SizedBox(height: grid.lineHeight),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: grid.lineHeight),
          children[i],
        ],
      ],
    );
  },
);

/// [children] in a row, a cell between each, wrapping.
Widget kitRow(List<Widget> children) => Builder(
  builder: (context) {
    final grid = context.termGrid;
    return Wrap(
      spacing: grid.cellWidth,
      runSpacing: grid.lineHeight,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  },
);

/// A section per part in [parts], each its title over the part, live, as
/// the inventory builds it (one specimen per part, the gallery's and the
/// inventory's alike).
///
/// A part in [own] keeps its own width at the line's start (a button that
/// opens something, a link), where the others take the line's.
List<Widget> kitParts(
  List<(String, String)> parts, {
  Set<String> own = const {},
}) => [
  for (final (title, row) in parts)
    kitSection(
      title,
      children: [
        Builder(
          builder: (context) {
            final part = termInventory.entryFor(row)!.builder!(context);
            return own.contains(row)
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: part,
                  )
                : part;
          },
        ),
      ],
    ),
];
