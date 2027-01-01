// A date, a time and a date with a time, for dates.py. What they hold and every error go to the file in PROOF_LOG.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

final _log = File(Platform.environment['PROOF_LOG'] ?? 'proof_log.txt');
void _say(String line) => _log.writeAsStringSync('$line\n', mode: FileMode.append, flush: true);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) => _say('ERROR ${details.exception}');
  PlatformDispatcher.instance.onError = (error, _) {
    _say('ERROR $error');
    return true;
  };
  runApp(const DatesPage());
  WidgetsBinding.instance.addPostFrameCallback((_) => _say('READY'));
}

class DatesPage extends StatefulWidget {
  const DatesPage({super.key, this.onSaid});

  final ValueChanged<String>? onSaid;

  @override
  State<DatesPage> createState() => _DatesPageState();
}

class _DatesPageState extends State<DatesPage> {
  DateTime? date, both;
  RawTimeOfDay? time;

  void said(String line) => (widget.onSaid ?? _say)(line);

  Widget segment(BuildContext context, RawDateSegmentDetails details) => Container(
    width: 60,
    height: 40,
    alignment: Alignment.center,
    color: details.states.contains(WidgetState.focused) ? const Color(0xFF9EC5FF) : const Color(0xFFE6E6E6),
    child: Text(details.text, style: const TextStyle(fontSize: 16, color: Color(0xFF000000))),
  );

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) =>
        PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
    home: ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 20,
            child: RawDateField(
              value: date,
              onChanged: (to) {
                setState(() => date = to);
                said('date ${to?.toIso8601String().substring(0, 10)}');
              },
              segmentBuilder: segment,
            ),
          ),
          Positioned(
            left: 20,
            top: 100,
            child: RawTimeField(
              value: time,
              alwaysUse24HourFormat: false,
              onChanged: (to) {
                setState(() => time = to);
                said('time ${to == null ? null : '${to.hour}:${to.minute}'}');
              },
              segmentBuilder: segment,
            ),
          ),
          Positioned(
            left: 20,
            top: 180,
            child: RawDateTimeField(
              value: both,
              alwaysUse24HourFormat: false,
              onChanged: (to) {
                setState(() => both = to);
                said('both ${to?.toIso8601String().substring(0, 16)}');
              },
              segmentBuilder: segment,
            ),
          ),
        ],
      ),
    ),
  );
}
