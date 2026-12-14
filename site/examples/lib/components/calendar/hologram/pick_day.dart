import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class PickDay extends StatefulWidget {
  const PickDay({super.key});

  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  DateTime? day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) {
    final day = this.day;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HologramCalendar(
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              currentDate: DateTime(2026, 11, 12),
              selectedDate: day,
              onDateChanged: (next) => setState(() => this.day = next),
            ),
            const SizedBox(height: 12),
            Text(
              day == null
                  ? 'Choose a day'
                  : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
            ),
          ],
        ),
      ),
    );
  }
}
