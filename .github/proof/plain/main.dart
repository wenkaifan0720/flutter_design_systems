// Ordinary text fields and nothing else, built twice: with ui_core as it was published and as it is here. What VoiceOver says of both is laid
// side by side. The page "plain_secret" has a password at its end.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'mac_window.dart';

void main() {
  final page = Platform.environment['READER_PAGE'] ?? 'plain';
  final ask = Platform.environment['READER_ASK'];
  runApp(_Plain(hasSecret: page == 'plain_secret'));
  if (ask == null) return;
  void say(String what) =>
      File('$ask.log')
          .writeAsStringSync('$what\n', mode: FileMode.append, flush: true);
  void semantics() =>
      say('SEMANTICS ${SemanticsBinding.instance.semanticsEnabled}');
  SemanticsBinding.instance.addSemanticsEnabledListener(semantics);
  // How long the app stood still: a reader waits for it.
  var last = DateTime.now();
  Timer.periodic(const Duration(milliseconds: 20), (_) {
    final now = DateTime.now();
    final still = now.difference(last).inMilliseconds;
    if (still > 300) say('${now.millisecondsSinceEpoch} STOOD STILL $still ms');
    last = now;
  });
  var window = '';
  Timer.periodic(const Duration(milliseconds: 50), (_) {
    final now = '${windowWithKeys()}; ${menuWithKeys()}';
    if (now == window) return;
    window = now;
    say('${DateTime.now().millisecondsSinceEpoch} KEY WINDOW $now');
  });
  // The app's own text of each field, asked in a file and answered in another.
  Timer.periodic(const Duration(milliseconds: 40), (_) {
    final question = File(ask);
    if (!question.existsSync()) return;
    final [to, ...what] = question.readAsStringSync().trim().split('\n');
    if (to.isEmpty) return;
    File(to).writeAsStringSync(
      what.firstOrNull == 'where' ? _whereIsPassword() : jsonEncode(ownTexts()),
    );
    question.deleteSync();
  });
  WidgetsBinding.instance.addPostFrameCallback((_) {
    semantics();
    say('READY');
  });
}

// Its middle in logical pixels, and how high all is.
String _whereIsPassword() {
  final view = RendererBinding.instance.renderViews.first;
  Rect? found;
  void visit(Element element) {
    if (element.widget case RawTextField(obscureText: true)) {
      final box = element.renderObject! as RenderBox;
      found = box.localToGlobal(Offset.zero) & box.size;
    }
    element.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement!.visitChildren(visit);
  final height =
      view.flutterView.physicalSize.height / view.flutterView.devicePixelRatio;
  return found == null
      ? 'NOT FOUND'
      : '${found!.center.dx} ${found!.center.dy} $height';
}

/// What each text field on the screen is called, and its text.
List<List<String>> ownTexts() {
  final texts = <List<String>>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent && data.flagsCollection.isTextField) {
      texts.add([data.label, data.value]);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in RendererBinding.instance.renderViews) {
    if (view.owner?.semanticsOwner?.rootSemanticsNode case final root?) {
      visit(root);
    }
  }
  return texts;
}

class _Plain extends StatelessWidget {
  const _Plain({required this.hasSecret});

  final bool hasSecret;

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: const Color(0xFF000000),
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: DefaultTextStyle(
        style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
        child: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 24,
              children: [
                Semantics(label: 'Name', child: const RawTextField()),
                const RawTextField(hintText: 'City'),
                Semantics(
                  label: 'Note',
                  child: const RawTextField(minLines: 3, maxLines: 3),
                ),
                const _Save(),
                if (hasSecret)
                  Semantics(
                    label: 'Password',
                    child: const RawTextField(obscureText: true),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Save extends StatelessWidget {
  const _Save();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: FocusableActionDetector(
      child: GestureDetector(onTap: () {}, child: const Text('Save')),
    ),
  );
}
