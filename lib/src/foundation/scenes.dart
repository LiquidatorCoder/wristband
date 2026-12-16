import 'dart:math' as math;
import 'dart:typed_data';

import 'js_math.dart';

/// Returns the light at a dot, from 0 (dark) to 1 (cream).
typedef SceneLight = double Function(int x, int y);

double _hypot(double a, double b) => math.sqrt(a * a + b * b);

/// Whether [v], rounded down, is odd.
bool _odd(double v) => v.floor().isOdd;

class _Head {
  _Head(this.x, this.y, this.r, this.arm);
  final double x, y, r, arm;
}

class _Beam {
  _Beam(this.x, this.slant, this.spread);
  final double x, slant, spread;
}

/// Paints the scene called [name] on [w] by [h] dots.
///
/// The same [seed] always gives the same picture. This follows the web version
/// line by line, because every dot has to match.
SceneLight sceneLight(String name, int w, int h, int seed) {
  final next = seededRandom(seed);
  final heads = <_Head>[
    for (var i = 0; i < w / 9 + 2; i++)
      _Head(
        i * 9 + next() * 5 - 4,
        h * 0.86 + next() * h * 0.08,
        5 + next() * 3,
        next() > 0.72 ? 10 + next() * 14 : 0,
      ),
  ];
  final beams = [
    for (var i = 0; i < 5; i++)
      _Beam(w * (0.1 + 0.2 * i), (next() - 0.5) * 1.3, 0.07 + next() * 0.07),
  ];
  final stars = {
    for (var i = 0; i < 40; i++)
      ((next() * w).truncate(), (next() * h * 0.5).truncate()),
  };

  bool crowd(double x, double y) {
    for (final q in heads) {
      final dx = x - q.x, dy = y - q.y;
      if (dx * dx + dy * dy < q.r * q.r) return true;
      if (dy > 0 && dx.abs() < q.r + 2 + dy * 0.3) return true;
      if (q.arm != 0 &&
          (dx - 5 - dy * -0.12).abs() < 1.4 &&
          dy < 2 &&
          dy > -q.arm) {
        return true;
      }
    }
    return false;
  }

  bool person(int x, int y, double middle, double base, double scale) {
    final dx = (x - middle) / scale, dy = (base - y) / scale;
    if (dy < 0 || dy > 34) return false;
    if (_hypot(dx, dy - 30) < 3.6) return true;
    if (dy > 12 && dy < 26 && dx.abs() < 4.6 - (dy - 12) * 0.06) return true;
    if (dy <= 12 && (dx.abs() - 2 - (12 - dy) * 0.12).abs() < 1.7) return true;
    return dy > 19 &&
        dy < 24 &&
        dx > 0 &&
        dx < 8 &&
        (dy - 24 + dx * 0.4).abs() < 1.6;
  }

  bool brick(int x, int y) {
    final row = y ~/ 7;
    return y % 7 == 0 || (x + (row % 2) * 8) % 16 == 0;
  }

  switch (name) {
    case 'booth':
      return (x, y) {
        if (crowd(x.toDouble(), y.toDouble())) return 0;
        final middle = w / 2, dx = (x - middle).abs();
        if (y > h * 0.64 && y < h * 0.9 && dx < w * 0.27) {
          if (y < h * 0.64 + 3) return 0.95;
          return x % 6 < 2 && y % 5 < 2
              ? (((x ~/ 6) * 7 + (y ~/ 5) * 3 + seed) % 4 != 0 ? 0.55 : 1)
              : 0.04;
        }
        if (y > h * 0.57 && y <= h * 0.64 && (dx - w * 0.15).abs() < 11) {
          return (dx - w * 0.15).abs() < 8 && y < h * 0.6 ? 0.9 : 0;
        }
        if (person(x, y, middle, h * 0.82, 1.5)) return 0;
        final d = _hypot(x - middle, y - h * 0.4), r = h * 0.6;
        if (d < r) return _odd(d / 6) ? 0.9 - d / r * 0.35 : 0.5 - d / r * 0.2;
        return 0.12 +
            (_odd(math.atan2(y - h * 0.4, x - middle) * 5 + 40) ? 1 : 0) * 0.2;
      };
    case 'amps':
      return (x, y) {
        final floor = h * 0.84, gx = w * 0.3, gy = h * 0.72;
        final light = math.max(
          0.1,
          1 -
              _hypot((x - w * 0.55) / (w * 0.5), (y - h * 0.45) / (h * 0.6)) *
                  0.75,
        );
        final neck = gx + (gy - y) * 0.22;
        if (y < gy && y > h * 0.2 && (x - neck).abs() < 1.6) return 0;
        if (y <= h * 0.2 && y > h * 0.12 && (x - neck).abs() < 4) return 0;
        final b1 = _hypot(x - gx, (y - gy) * 1.1);
        final b2 = _hypot(x - gx - 4, (y - gy + 12) * 1.2);
        if (b1 < 11 || b2 < 8) {
          return _hypot(x - gx - 1, y - gy + 5) < 3.4
              ? 0
              : (b1 < 10 || b2 < 7)
              ? 0.97
              : 0;
        }
        if (y > floor) return 0.5 * light;
        final cw = w / 4, u = x % cw, top = h * 0.14;
        if (y < top) return 0.1;
        final rh = (floor - top) / 2, v = (y - top) % rh;
        if (u < 2 || v < 2) return 0;
        if (v < 9) return v > 3 && v < 7 && u % 6 < 3 && u > 5 ? 1 : 0.12;
        final dd = _hypot(u - cw / 2 - 1, v - 9 - (rh - 9) / 2);
        final r = math.min(cw, rh - 9) * 0.42;
        if (dd < r * 0.3) return 0.1;
        if (dd < r) return (0.35 + (dd / r) * 0.35) * light;
        return dd < r + 1.5 ? 0.02 : ((x + y).isOdd ? 0.62 : 0.36) * light;
      };
    case 'hands':
      final paper = [
        for (var i = 0; i < w * h / 320; i++)
          (next() * w, next() * h * 0.62, next()),
      ];
      return (x, y) {
        if (crowd(x / 1.7, h * 0.86 + (y - h * 0.74) / 1.7)) return 0;
        for (final (px, py, tone) in paper) {
          if (x >= px && x < px + 3 && y >= py && y < py + 2) {
            return tone > 0.4 ? 1 : 0;
          }
        }
        final a = math.atan2(y + h * 0.15, x - w / 2);
        final d = _hypot((x - w / 2) / w, (y + h * 0.1) / h);
        return (_odd(a * 9 + 30) ? 0.78 : 0.5) - d * 0.28;
      };
    case 'stool':
      return (x, y) {
        final middle = w * 0.52, floor = h * 0.82;
        final dx = x - middle, seat = floor - 30;
        if (y >= seat && y < seat + 3 && dx.abs() < 11) return 0;
        if (y >= seat + 3 && y < floor + 3) {
          final k = (y - seat) * 0.14;
          if ((dx.abs() - 6 - k).abs() < 1.1) return 0;
          if ((y - seat - 18).abs() < 1 && dx.abs() < 9) return 0;
        }
        if (dx > -6 && dx < 0 && y >= seat - 9 && y < seat) {
          return y > seat - 6 ? 1 : (dx < -4.6 || dx > -1.4 ? 1 : 0.4);
        }
        final m = x - middle - 26;
        if (m.abs() < 1.2 && y > h * 0.3 && y < floor) return 0;
        if (_hypot(m + 2, (y - h * 0.28) * 0.8) < 4) return 0;
        if (y >= floor - 1 && y < floor + 2 && m.abs() < 9) return 0;
        final e = _hypot(
          (x - middle - 8) / (w * 0.3),
          (y - floor) / (h * 0.12),
        );
        if (e < 1 && y > floor - h * 0.1) return 0.97;
        if (y > floor) return 0.14;
        if ((x - middle - 8 + (floor - y) * 0.25).abs() < 5 + y * w * 0.0019) {
          return 0.66 - y / h * 0.16;
        }
        return brick(x, y) ? 0.04 : 0.17;
      };
    case 'tables':
      return (x, y) {
        final stage = h * 0.5;
        if (person(x, y, w * 0.5, stage, 0.95)) return 0;
        var glow = 0.0;
        for (var k = 0; k < 5; k++) {
          final tx = w * (0.08 + k * 0.21), ty = h * (k.isOdd ? 0.9 : 0.74);
          final d = _hypot(x - tx, y - ty + 8);
          if ((x - tx).abs() < 2.5 && y > ty - 9 && y < ty - 2) return 1;
          if (_hypot((x - tx) / 15, (y - ty) / 3.4) < 1) return 0.85;
          if ((x - tx).abs() < 1.2 && y > ty && y < ty + 16) return 0;
          for (var q = -1; q < 2; q += 2) {
            if (_hypot(x - tx - q * 17, y - ty + 5) < 4.4 ||
                ((x - tx - q * 17).abs() < 6 && y > ty && y < ty + 15)) {
              return 0;
            }
          }
          glow = math.max(glow, 0.6 - d / 34);
        }
        if (y > stage && y < stage + 3) return 0.95;
        if (y > stage) return 0.08 + math.max(0, glow);
        if ((x - w / 2).abs() < 7 + y * 0.5) return 0.8;
        return 0.08 + (0.5 + 0.5 * math.sin(x / 2.6)) * 0.26;
      };
    case 'wheel':
      return (x, y) {
        if (crowd(x.toDouble(), y.toDouble())) return 0;
        final cx = w * 0.36, cy = h * 0.44, r = h * 0.36;
        final dx = x - cx, dy = y - cy;
        final d = _hypot(dx, dy), a = math.atan2(dy, dx);
        for (var k = 0; k < 10; k++) {
          final t = k * math.pi / 5 + 0.2;
          final px = cx + math.cos(t) * r, py = cy + math.sin(t) * r;
          if ((x - px).abs() < 4 && y > py && y < py + 7) {
            return y < py + 2
                ? 0
                : k.isOdd
                ? 1
                : 0.02;
          }
          if (d < r && math.sin(a - t).abs() * d < 0.8 && math.cos(a - t) > 0) {
            return 0;
          }
        }
        if ((d - r).abs() < 1.2 || (d - r * 0.82).abs() < 0.7 || d < 3) {
          return 0;
        }
        if (dy > 0 && (dx.abs() - dy * 0.42).abs() < 1.4 && y < h * 0.9) {
          return 0;
        }
        for (var k = 0; k < 3; k++) {
          final bx = w * (0.68 + k * 0.12), top = h * (0.6 - (k % 2) * 0.1);
          final side = (x - bx).abs();
          if (y > top && y < top + 10 && side < (y - top) * 0.9 + 1) {
            return _odd((x - bx + 60) / 3) ? 1 : 0.1;
          }
          if (y >= top + 10 && y < h * 0.86 && side < 9) return 0.06;
        }
        if (stars.contains((x, y))) return 1;
        return 0.14 + math.pow(y / h, 1.4) * 0.8;
      };
    case 'mainstage':
      return (x, y) {
        if (crowd(x.toDouble(), y.toDouble())) return 0;
        final middle = w / 2, dx = (x - middle).abs();
        final stage = h * 0.7, half = w * 0.28;
        final arch = h * 0.16 + (dx / half) * (dx / half) * h * 0.16;
        if (dx < half && y > arch && y < stage) {
          if (y < arch + 4) return x % 4 < 2 ? 0.95 : 0;
          if (person(x, y, middle, stage, 0.8) ||
              person(x, y, middle - 18, stage, 0.7) ||
              person(x, y, middle + 18, stage, 0.7)) {
            return 0;
          }
          return dx < half * 0.55 && y < stage - 8
              ? (((x >> 2) + (y >> 2)).isOdd ? 1 : 0.72)
              : 0.36;
        }
        if ((dx - half - 6).abs() < 5 && y > h * 0.2 && y < h * 0.8) {
          return ((x + y) % 6 < 1 || (x - y + 600) % 6 < 1) ? 0.9 : 0.02;
        }
        if (y >= stage && y < h * 0.8 && dx < half + 2) return 0.04;
        if (y >= h * 0.8) return 0.2;
        final a = math.atan2(h * 0.25 - y, x - middle);
        if (y < h * 0.5 && (a * 7 + 30).floor() % 3 == 0) return 0.8;
        return 0.2 + y / h * 0.4;
      };
    case 'masks':
      double mask(int x, int y, double mx, double my, bool happy) {
        final u = (x - mx) / (h * 0.21), v = (y - my) / (h * 0.27);
        final down = math.max(0, v);
        if (v < -0.9 || u.abs() > 1 - down * down * 0.55 || v > 1) return -1;
        final ex = u.abs() - 0.42;
        if (_hypot(ex * 1.1, (v + 0.22) * 1.7) < 0.25) return 0;
        if ((v + 0.62 - (happy ? -0.1 : 0.12) * math.cos(u * 4)).abs() < 0.05 &&
            ex.abs() < 0.26) {
          return 0;
        }
        final mouth = happy ? 0.52 - u * u * 0.7 : 0.36 + u * u * 0.7;
        if (u.abs() < 0.55 && (v - mouth).abs() < 0.13 - u.abs() * 0.1) {
          return 0;
        }
        return u > 0.45 ? 0.6 : 0.98;
      }

      return (x, y) {
        final sad = mask(x, y, w / 2 + h * 0.2, h * 0.56, false);
        final happy = mask(x, y, w / 2 - h * 0.2, h * 0.42, true);
        if (happy >= 0) return happy;
        if (sad >= 0) return sad * 0.75;
        final fold = 0.5 + 0.5 * math.sin(x / 3.4 + math.sin(y / 24) * 0.7);
        final d = _hypot((x - w / 2) / (w * 0.5), (y - h / 2) / (h * 0.7));
        return math.max(0.02, (0.16 + fold * 0.5) * (1.1 - d * 0.6));
      };
    case 'seats':
      return (x, y) {
        for (var k = 4; k >= 0; k--) {
          final t = (x - w / 2) / w;
          final y0 = h * (0.54 + k * 0.1) + t * t * h * -0.14;
          final sw = 8 + k * 3, u = (x - w / 2) % sw;
          final top = y0 + ((u - sw / 2).abs() > sw * 0.36 ? 2.5 : 0);
          final taken =
              k > 1 && (((x - w / 2) / sw).floor() * 7 + k * 5 + seed) % 5 == 0;
          if (y >= top) {
            if (taken && y < top + 9) return 0;
            return u < 1.2
                ? 0.02
                : y < top + 2
                ? 0.8 - k * 0.08
                : 0.38 - k * 0.05;
          }
          if (taken && _hypot(u - sw / 2, y - top + 3) < sw * 0.3) return 0;
        }
        final dx = (x - w / 2).abs(), pw = w * 0.24;
        if (dx < pw && y > h * 0.12 && y < h * 0.5) {
          if (y < h * 0.17) return x % 6 < 3 ? 0.9 : 0.5;
          if (y > h * 0.45) return 1;
          return dx > pw * 0.6
              ? 0.3 + 0.35 * (0.5 + 0.5 * math.sin(x / 1.9))
              : 0.9;
        }
        if (dx < pw + 4 && y > h * 0.07 && y < h * 0.52) return 0.5;
        return 0.07 + (dx > w * 0.34 && y % 16 < 3 ? 0.28 : 0);
      };
    case 'mic':
      return (x, y) {
        final middle = w * 0.5;
        final d = _hypot(
          (x - middle) / (w * 0.34),
          (y - h * 0.44) / (h * 0.52),
        );
        var b = d < 1 ? 0.78 - d * 0.28 : math.max(0.06, 0.3 - (d - 1) * 0.5);
        if (brick(x, y)) b *= 0.55;
        final dx = x - middle;
        if (y > h * 0.34 && y < h * 0.9 && dx.abs() < 1.3) return 0;
        if (y >= h * 0.88 && y < h * 0.91 && dx.abs() < 15) return 0;
        final my = h * 0.28;
        if (_hypot(dx * 1.15, y - my) < 10) {
          return _hypot(dx + 3, y - my + 3) < 3.5
              ? 1
              : ((x + y) % 3 == 0 ? 0.35 : 0.04);
        }
        if (y > my + 8 && y < my + 20 && dx.abs() < 4) return 0.02;
        return y > h * 0.9 ? b * 0.35 : b;
      };
    case 'field':
      return (x, y) {
        if (crowd(x.toDouble(), y.toDouble())) return 0;
        final d = _hypot(x - w * 0.68, y - h * 0.5);
        final hill = h * 0.66 + math.sin(x / 23) * 5 + math.sin(x / 9) * 1.5;
        for (var t = 0; t < 3; t++) {
          final tx = w * (0.16 + t * 0.2), th = h * (0.26 + (t % 2) * 0.08);
          final top = h * 0.74 - th, dx = (x - tx).abs();
          if (y > top && y < h * 0.76 && dx < (y - top) * 0.62 + 1) {
            return _odd((x - tx + 100) / 5) ? 0.96 : 0.42;
          }
          if (y > top - 8 && y <= top && dx < 1) return 0;
        }
        if (y > hill) return 0.2;
        if (d < h * 0.27) return 1;
        return 0.3 + (y / h) * 0.55;
      };
    case 'curtain':
      return (x, y) {
        if (crowd(x.toDouble(), y.toDouble()) && y > h * 0.82) return 0;
        if (person(x, y, w * 0.44, h * 0.76, 1.15) ||
            person(x, y, w * 0.58, h * 0.76, 1.15)) {
          return 0;
        }
        final pool = _hypot(
          (x - w / 2) / (w * 0.36),
          (y - h * 0.76) / (h * 0.09),
        );
        if (y > h * 0.7) return pool < 1 ? 1 : 0.16;
        final side = (x - w / 2).abs() / (w / 2);
        final fold = 0.5 + 0.5 * math.sin(x / 3.1 + math.sin(y / 20) * 0.6);
        if (side > 0.42 + 0.1 * math.sin(y / h * 3)) return 0.12 + fold * 0.55;
        final spot = _hypot(
          (x - w / 2) / (w * 0.24),
          (y - h * 0.5) / (h * 0.42),
        );
        return spot < 1 ? 0.75 - spot * 0.2 : 0.14;
      };
    default:
      return (x, y) {
        if (crowd(x.toDouble(), y.toDouble())) return 0;
        final stage = h * 0.68;
        if (y > stage && y < stage + 3) return 0.95;
        if (y <= stage) {
          if (person(x, y, w * 0.5, stage, 1.2) ||
              person(x, y, w * 0.3, stage, 1) ||
              person(x, y, w * 0.72, stage, 1)) {
            return 0;
          }
          if ((x > w * 0.04 && x < w * 0.17 || x > w * 0.84 && x < w * 0.97) &&
              y > stage - 34) {
            return _hypot(x % 13 - 6, (y - stage + 34) % 12 - 6) < 4
                ? 0.3
                : 0.03;
          }
        }
        if (y < 5) return x % 10 < 5 ? 0.9 : 0;
        var b = 0.08 + (y / h) * 0.12;
        for (final q in beams) {
          final d = (x - q.x - q.slant * y).abs() / (2 + y * q.spread * 2.2);
          if (d < 1) b += (1 - d * 0.4) * (0.62 - y / h * 0.35);
        }
        return y > stage ? b * 0.5 : b;
      };
  }
}

const List<int> _bayer = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];

/// Reduces [light] to three inks in a fixed 4 by 4 dither: 0 is dark, 1 is
/// the colour and 2 is cream.
Uint8List ditherScene(SceneLight light, int w, int h) {
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final g = light(x, y).clamp(0, 0.999) * 2;
      final low = g.floor();
      final up = g - low > (_bayer[(y & 3) * 4 + (x & 3)] + 0.5) / 16;
      out[y * w + x] = up ? low + 1 : low;
    }
  }
  return out;
}
