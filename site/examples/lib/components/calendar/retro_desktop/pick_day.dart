import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  final schedule = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 11, 12),
  );
  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopCalendar(controller: schedule),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: schedule,
              builder: (context, _) {
                final day = schedule.selectedDate;
                return Text(
                  day == null
                      ? 'Choose a day'
                      : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
