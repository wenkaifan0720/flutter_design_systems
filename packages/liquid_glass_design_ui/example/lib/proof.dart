// What ui_core hears of Windows' settings, and Control Y in a field. It writes to the file PROOF_LOG.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart';

void say(String what) =>
    File(Platform.environment['PROOF_LOG']!)
        .writeAsStringSync('app: $what\n', mode: FileMode.append, flush: true);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) =>
      say('ERROR ${details.exceptionAsString()}');
  runApp(const GlassApp(home: Proof()));
}

class Proof extends StatefulWidget {
  const Proof({super.key});

  @override
  State<Proof> createState() => _ProofState();
}

class _ProofState extends State<Proof> {
  final _words = TextEditingController();

  @override
  void initState() {
    super.initState();
    _words.addListener(() => say('field "${_words.text}"'));
    unawaited(
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
        (_) => say('READY'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    say(
      'motion reduced ${rawReduceMotionOf(context)}, ${RawSystemSettings.of(context)}, '
      'MediaQuery ${MediaQuery.disableAnimationsOf(context)}, keys '
      '${rawShortcutLabel(context, const SingleActivator(LogicalKeyboardKey.keyN, control: true, alt: true, shift: true))}',
    );
    return Center(
      child: SizedBox(
        width: 400,
        child: GlassTextField(controller: _words, autofocus: true),
      ),
    );
  }

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }
}
