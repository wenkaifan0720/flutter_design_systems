import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/surface.dart';
import 'package:polariscope_ui_example/sheets/charts.dart';
import 'package:polariscope_ui_example/sheets/forms.dart';
import 'package:polariscope_ui_example/sheets/lists.dart';
import 'package:polariscope_ui_example/sheets/parts.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_polariscope/design/theme.dart';
import 'package:stint_polariscope/stint_polariscope.dart';

/// The study's page: Stint and the controls, with a switch for the direction,
/// the dose, the field and the device. `?page=today|tasks|time|controls|forms|lists|charts
/// &film=0..3&dose=1..3&theme=day|night&phone=1&bar=0&still=1`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await polariscopeLoadFonts();
  final q = Uri.base.queryParameters;
  FilmStudy.choice.value = (
    FilmKind.values[(int.tryParse(q['film'] ?? '') ?? 2).clamp(0, 5)],
    (int.tryParse(q['dose'] ?? '') ?? 2).clamp(1, 3),
  );
  FilmStudy.night2 = q['theme'] == 'night2';
  runApp(Study(q));
}

class Study extends StatefulWidget {
  const Study(this.q, {super.key});
  final Map<String, String> q;
  @override
  State<Study> createState() => _StudyState();
}

class _StudyState extends State<Study> {
  late String page = widget.q['page'] ?? 'today';
  late bool day = !(widget.q['theme'] ?? '').startsWith('night');
  late bool phone = widget.q['phone'] == '1';
  late final bool bar = widget.q['bar'] != '0';
  late final bool still = widget.q['still'] == '1';

  Widget _page() {
    final sheet = switch (page) {
      'controls' => const PartsSheet(),
      'forms' => const FormsSheet(),
      'lists' => const ListsSheet(),
      'charts' => const ChartsSheet(),
      'blank' => const _Blank(),
      _ => null,
    };
    final b = day ? Brightness.light : Brightness.dark;
    if (sheet != null) {
      return PolariscopeApp(
        key: ValueKey((page, day, phone, FilmStudy.on)),
        theme: siteTheme(null, null, Brightness.light),
        darkTheme: siteTheme(null, null, Brightness.dark),
        brightness: b,
        debugShowCheckedModeBanner: false,
        home: sheet,
      );
    }
    return StintPolariscope(
      key: ValueKey((page, day, phone, FilmStudy.on)),
      launch: StintLaunch(
        place: Place.values.asNameMap()[page] ?? Place.today,
        appearance: day ? Appearance.day : Appearance.night,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery.fromView(
        view: View.of(context),
        child: Builder(
          builder: (context) {
            var data = MediaQuery.of(context)
                .copyWith(disableAnimations: still);
            return ColoredBox(
              color: const Color(0xFF2B2E33),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final size = phone
                              ? Size(390, box.maxHeight.clamp(0, 844))
                              : box.biggest;
                          return ClipRect(
                            child: SizedBox.fromSize(
                              size: size,
                              child: MediaQuery(
                                data: data.copyWith(size: size),
                                child: _page(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  if (bar) _bar(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _bar() => ValueListenableBuilder(
    valueListenable: FilmStudy.choice,
    builder: (context, v, _) {
      final (kind, dose) = v;
      Widget chip(String label, bool on, VoidCallback tap) => GestureDetector(
        onTap: tap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFF2F2EF) : const Color(0xFF3B3F46),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'packages/polariscope_ui/Archivo',
              fontSize: 13,
              color: on ? const Color(0xFF15171A) : const Color(0xFFE6E8EA),
            ),
          ),
        ),
      );
      Widget gap() => const SizedBox(width: 14);
      void night(bool second) {
        FilmStudy.night2 = second;
        FilmView.instance.reset();
        setState(() => day = false);
      }

      void film(FilmKind k) {
        FilmView.instance.reset();
        FilmStudy.choice.value = (k, dose);
        setState(() {});
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final (k, l) in const [
              (FilmKind.none, 'Today’s 0.1.1'),
              (FilmKind.flow, 'A  Frozen flow'),
              (FilmKind.cast, 'A2  Each its own flow'),
              (FilmKind.film, 'B  One film'),
              (FilmKind.rim, 'C  Even rim'),
              (FilmKind.cards, 'D  Film in the cards'),
            ])
              chip(l, kind == k, () => film(k)),
            gap(),
            for (final (i, l) in const [
              (1, 'Less'),
              (2, 'Middle'),
              (3, 'More'),
            ])
              chip(l, dose == i, () => FilmStudy.choice.value = (kind, i)),
            gap(),
            chip('Day', day, () => setState(() => day = true)),
            chip('Night', !day && !FilmStudy.night2, () => night(false)),
            chip('Night 2', !day && FilmStudy.night2, () => night(true)),
            gap(),
            chip('Desktop', !phone, () => setState(() => phone = false)),
            chip('Phone', phone, () => setState(() => phone = true)),
            gap(),
            for (final (p, l) in const [
              ('today', 'Today'),
              ('tasks', 'Tasks'),
              ('time', 'Time'),
              ('controls', 'Controls'),
              ('forms', 'Forms'),
              ('lists', 'Lists'),
              ('charts', 'Charts'),
            ])
              chip(l, page == p, () => setState(() => page = p)),
          ],
        ),
      );
    },
  );
}

/// Every band with no words on it, for measuring: a plate and the page.
class _Blank extends StatelessWidget {
  const _Blank();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Row(
          children: [
            const Expanded(child: SizedBox.expand()),
            // A key's ground on the page, and a window's.
            for (final ground in [
              PolariscopeTheme.of(context).colors.stage,
              PolariscopeTheme.of(context).colors.raised,
            ])
              Expanded(
                child: PolariscopeSurface(
                  mould: Mould(ground: ground, radius: 16, plate: true),
                  optics: opticsOf(context),
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
      const Expanded(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(child: PolariscopeCard(child: SizedBox.expand())),
              SizedBox(width: 8),
              SizedBox(
                width: 300,
                child: PolariscopeCard(child: SizedBox.expand()),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
