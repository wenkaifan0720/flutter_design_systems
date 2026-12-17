import 'dart:math' as math;
import 'dart:typed_data';

/// The retardation the colour table spans, in nanometres (about six orders).
const double kPolariscopeMaxRetardation = 3300;

/// Columns of the colour table: retardation steps from 0 to
/// [kPolariscopeMaxRetardation].
const int kPolariscopeLutWidth = 1024;

/// Rows of the colour table: row j averages a window of 2^j columns, so dense
/// fringes fade to their mean colour instead of aliasing.
const int kPolariscopeLutRows = 8;

/// The rows of the table as uploaded, a power of two: its own, then the
/// resting colours', then none.
const int kPolariscopeLutTable = 16;

/// The Michel-Levy interference colours seen through crossed polarisers.
///
/// For each retardation G the transmitted spectrum is the lamp's times
/// sin²(πG/λ); the colour is that spectrum through the CIE 1931 observer (a
/// multi-lobe Gaussian fit), in linear sRGB, normalised to the lamp's white.
/// The lamp is a 6504 K black body.
class MichelLevyTable {
  MichelLevyTable._(this._linear);

  /// The table, computed once.
  static final MichelLevyTable instance = MichelLevyTable._(_build());

  final Float32List _linear;

  /// The dark-field colour of retardation [g] nanometres, linear RGB 0..1.
  ///
  /// The light-field colour is its complement, 1 - each channel.
  (double, double, double) darkField(double g) {
    final i = (g / kPolariscopeMaxRetardation * (kPolariscopeLutWidth - 1))
        .round()
        .clamp(0, kPolariscopeLutWidth - 1);
    return (_linear[i * 3], _linear[i * 3 + 1], _linear[i * 3 + 2]);
  }

  /// The table as RGBA bytes, [kPolariscopeLutWidth] by [kPolariscopeLutRows],
  /// sRGB encoded: row 0 exact, row j a box average over 2^j columns.
  Uint8List rgba() {
    const n = kPolariscopeLutWidth;
    final out = Uint8List(n * 4 * kPolariscopeLutRows);
    // Running sums of the columns, held at the ends past them, so each box
    // is two lookups: a box of 2^j columns round column i takes half of each
    // end column and all of those between.
    const reach = 1 << (kPolariscopeLutRows - 2);
    final sums = Float64List((n + 2 * reach + 1) * 3);
    for (var t = -reach; t < n + reach; t++) {
      final c = t.clamp(0, n - 1) * 3;
      final o = (t + reach + 1) * 3;
      for (var k = 0; k < 3; k++) {
        sums[o + k] = sums[o - 3 + k] + _linear[c + k];
      }
    }
    for (var j = 0; j < kPolariscopeLutRows; j++) {
      final h = j == 0 ? 0 : 1 << (j - 1);
      for (var i = 0; i < n; i++) {
        final o = (j * n + i) * 4;
        for (var k = 0; k < 3; k++) {
          double v;
          if (j == 0) {
            v = _linear[i * 3 + k];
          } else {
            final lo = i - h;
            final hi = i + h;
            final inner =
                sums[(hi + reach) * 3 + k] - sums[(lo + reach + 1) * 3 + k];
            final ends =
                _linear[lo.clamp(0, n - 1) * 3 + k] +
                _linear[hi.clamp(0, n - 1) * 3 + k];
            v = (inner + 0.5 * ends) / (2 * h);
          }
          out[o + k] = _encode(v);
        }
        out[o + 3] = 255;
      }
    }
    return out;
  }

  static int _encode(double v) =>
      (255 * math.pow(v.clamp(0.0, 1.0), 1 / 2.2)).round();

  static Float32List _build() {
    double lobe(double x, double m, double s1, double s2) {
      final t = (x - m) / (x < m ? s1 : s2);
      return math.exp(-0.5 * t * t);
    }

    List<double> cmf(double l) => [
      1.056 * lobe(l, 599.8, 37.9, 31.0) +
          0.362 * lobe(l, 442.0, 16.0, 26.7) -
          0.065 * lobe(l, 501.1, 20.4, 26.2),
      0.821 * lobe(l, 568.8, 46.9, 40.5) + 0.286 * lobe(l, 530.9, 16.3, 31.1),
      1.217 * lobe(l, 437.0, 11.8, 36.0) + 0.681 * lobe(l, 459.0, 26.0, 13.8),
    ];
    double planck(double l) {
      final m = l * 1e-9;
      return 1 / (math.pow(m, 5) * (math.exp(1.4388e-2 / (m * 6504)) - 1));
    }

    List<double> rgb(List<double> c) => [
      3.2406 * c[0] - 1.5372 * c[1] - 0.4986 * c[2],
      -0.9689 * c[0] + 1.8758 * c[1] + 0.0415 * c[2],
      0.0557 * c[0] - 0.2040 * c[1] + 1.0570 * c[2],
    ];

    final lams = [for (var l = 380.0; l <= 780; l += 2) l];
    final weights = [
      for (final l in lams) [for (final v in cmf(l)) v * planck(l)],
    ];
    final white = [0.0, 0.0, 0.0];
    for (final w in weights) {
      for (var k = 0; k < 3; k++) {
        white[k] += w[k];
      }
    }
    final wr = rgb(white);
    const n = kPolariscopeLutWidth;
    // sin(πg/λ) at evenly spaced g, by the recurrence of the sines of an
    // arithmetic series: no sine per column.
    final xyz = Float64List(n * 3);
    for (var j = 0; j < lams.length; j++) {
      final step = math.pi * kPolariscopeMaxRetardation / (n - 1) / lams[j];
      final twice = 2 * math.cos(step);
      final w = weights[j];
      var before = -math.sin(step);
      var now = 0.0;
      for (var i = 0; i < n; i++) {
        final t = now * now;
        for (var k = 0; k < 3; k++) {
          xyz[i * 3 + k] += w[k] * t;
        }
        final next = twice * now - before;
        before = now;
        now = next;
      }
    }
    final lin = Float32List(n * 3);
    for (var i = 0; i < n; i++) {
      final c = rgb([xyz[i * 3], xyz[i * 3 + 1], xyz[i * 3 + 2]]);
      for (var k = 0; k < 3; k++) {
        lin[i * 3 + k] = (c[k] / wr[k]).clamp(0.0, 1.0);
      }
    }
    return lin;
  }
}
