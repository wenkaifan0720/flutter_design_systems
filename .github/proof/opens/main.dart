// One button that opens one thing: READER_PAGE is opens_<what>_<size>. What VoiceOver says as it opens, by VoiceOver's own press and by Return,
// and where the keyboard is then. Where the file READER_ASK appears, the app's own semantics go to the file named in it.
import 'dart:async';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() {
  final [_, what, size] =
      (Platform.environment['READER_PAGE'] ?? 'opens_sheet_desktop').split('_');
  final ask = Platform.environment['READER_ASK'];
  runApp(
    GlassApp(
      device: GlassDevice.values.byName(size),
      home: Center(child: Opens(what)),
    ),
  );
  if (ask == null) return;
  Timer.periodic(const Duration(milliseconds: 40), (_) {
    final question = File(ask);
    if (!question.existsSync()) return;
    File(question.readAsStringSync().split('\n').first)
        .writeAsStringSync(ownTree());
    question.deleteSync();
  });
  WidgetsBinding.instance.addPostFrameCallback(
    (_) =>
        File('$ask.log')
            .writeAsStringSync('READY\n', mode: FileMode.append, flush: true),
  );
}

/// Each part's words, and whether it is a page or has the keyboard.
String ownTree() {
  final lines = <String>[];
  void visit(SemanticsNode node, int deep) {
    final data = node.getSemanticsData(), flags = data.flagsCollection;
    if (!node.isMergedIntoParent) {
      lines.add(
        '${'  ' * deep}${[data.label, data.value, if (flags.isButton) 'button', if (flags.scopesRoute) 'page', if (flags.isFocused.toBoolOrNull() ?? false) 'HAS THE KEYBOARD'].where((word) => word.isNotEmpty).join(', ')}',
      );
    }
    node.visitChildren((child) {
      visit(child, deep + 1);
      return true;
    });
  }

  for (final view in RendererBinding.instance.renderViews) {
    if (view.owner?.semanticsOwner?.rootSemanticsNode case final root?) {
      visit(root, 0);
    }
  }
  return lines.join('\n');
}

/// The button, and what it opens: [what].
class Opens extends StatefulWidget {
  /// Opens [what].
  const Opens(this.what, {super.key});

  /// A sheet, one with a button for Return, a popover, an unfolding button, a choice or an alert.
  final String what;

  @override
  State<Opens> createState() => _OpensState();
}

class _OpensState extends State<Opens> {
  bool _open = false;

  void _set(bool open) => setState(() => _open = open);

  Widget _note({bool takesReturn = false}) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        const Text('Three crates, left at the door'),
        GlassButton(
          isDefaultAction: takesReturn,
          onPressed: () => _set(false),
          child: const Text('Done'),
        ),
      ],
    ),
  );

  List<GlassAlertAction> get _answers => [
    GlassAlertAction(
      label: 'Delete',
      isDestructiveAction: true,
      onPressed: () {},
    ),
    GlassAlertAction(label: 'Archive', onPressed: () {}),
    GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
  ];

  @override
  Widget build(BuildContext context) {
    final button = GlassButton(
      onPressed: () => widget.what == 'alert'
          ? unawaited(
              showGlassAlert(
                context,
                title: 'Delete this note?',
                message: 'It stays in the bin for 30 days.',
                actions: _answers,
              ),
            )
          : _set(!_open),
      child: const Text('Open'),
    );
    return switch (widget.what) {
      'popover' => GlassPopover(
        open: _open,
        onOpenChanged: _set,
        semanticLabel: 'Delivery note',
        content: (_) => _note(),
        child: button,
      ),
      'unfold' => GlassUnfold(
        open: _open,
        onOpenChanged: _set,
        semanticLabel: 'Delivery note',
        content: (_) => _note(),
        child: const Text('Open'),
      ),
      'choice' => GlassConfirmationDialog(
        open: _open,
        onOpenChanged: _set,
        title: 'Delete this note?',
        actions: _answers,
        child: button,
      ),
      'alert' => button,
      _ => GlassSheet(
        open: _open,
        onOpenChanged: _set,
        semanticLabel: 'Delivery note',
        content: (_) => _note(takesReturn: widget.what == 'answered'),
        child: button,
      ),
    };
  }
}
