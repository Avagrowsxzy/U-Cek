import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Ikon garis stroke 2, round cap/join — mengikuti SVG di desain.
const kIcons = <String, String>{
  // navigasi
  'home': 'M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10',
  'clock': 'M12 7v5l3 2M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18',
  'plus': 'M12 5v14M5 12h14',
  'chart': 'M5 20V11M12 20V4M19 20v-6',
  'sliders': 'M4 7h9M17 7h3M4 17h3M11 17h9M15 5v4M9 15v4',
  // kategori
  'food': 'M7 3v8M5 3v5a2 2 0 0 0 4 0V3M7 11v10M17 3c-2 2-3 4-3 8h3v10',
  'ride': 'M5 17h14M6 17v2M18 17v2M5 17v-5l2-5h10l2 5v5M5 12h14',
  'cup': 'M5 8h12v5a6 6 0 0 1-12 0zM17 10h2a2 2 0 0 1 0 4h-2M5 21h12',
  'cash': 'M3 7h18v10H3zM12 10a2 2 0 1 0 0 4a2 2 0 1 0 0-4',
  'wallet': 'M3 7h18v12H3zM3 7l3-3h10l2 3M16 13h3',
  'other': 'M5 12h.01M12 12h.01M19 12h.01',
  'shop': 'M4 8h4l2-3h4l2 3h4v11H4zM12 10a3 3 0 1 0 0 6a3 3 0 1 0 0-6',
  'bill': 'M6 3h12v18l-3-2-3 2-3-2-3 2zM9 8h6M9 12h6',
  'health': 'M12 21s-7-4.5-7-10a4 4 0 0 1 7-2a4 4 0 0 1 7 2c0 5.5-7 10-7 10z',
  'gift': 'M4 11h16v9H4zM3 7h18v4H3zM12 7v13M12 7c-2-4-6-3-6-1s4 1 6 1zM12 7c2-4 6-3 6-1s-4 1-6 1z',
  // lain
  'bolt': 'M13 2L5 14h6l-1 8 8-12h-6z',
  'camera': 'M4 8h4l2-3h4l2 3h4v11H4zM12 10a3 3 0 1 0 0 6a3 3 0 1 0 0-6',
  'scan': 'M4 8V4h4M20 8V4h-4M4 16v4h4M20 16v4h-4M4 12h16',
  'search': 'M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14M16 16l4 4',
  'chevronLeft': 'M15 5l-7 7l7 7',
  'chevronRight': 'M9 5l7 7l-7 7',
  'close': 'M6 6l12 12M18 6L6 18',
  'trash': 'M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13',
};

Path iconPath(String name) => _svgPath(kIcons[name] ?? kIcons['other']!);

class AppIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;
  final double stroke;

  const AppIcon(this.name, {super.key, this.size = 22, required this.color, this.stroke = 2});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _IconPainter(iconPath(name), color, stroke)),
    );
  }
}

class _IconPainter extends CustomPainter {
  final Path path;
  final Color color;
  final double stroke;
  _IconPainter(this.path, this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    canvas.drawPath(path, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.path != path || old.color != color || old.stroke != stroke;
}

/// Parser path SVG sederhana: M, L, H, V, C, A, Z (cukup untuk ikon di atas).
Path _svgPath(String d) {
  final path = Path();
  final re = RegExp(r'([MLHVCAZmlhvcaz])|(-?\d*\.?\d+)');
  final tokens = re.allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  double num_() => double.parse(tokens[i++]);
  String? cmd;
  double cx = 0, cy = 0, sx = 0, sy = 0;

  while (i < tokens.length) {
    final t = tokens[i];
    if (RegExp(r'^[A-Za-z]$').hasMatch(t)) {
      cmd = t;
      i++;
      if (cmd == 'Z' || cmd == 'z') {
        path.close();
        cx = sx;
        cy = sy;
        continue;
      }
    }
    switch (cmd) {
      case 'M':
        cx = num_();
        cy = num_();
        sx = cx;
        sy = cy;
        path.moveTo(cx, cy);
        cmd = 'L';
      case 'm':
        cx += num_();
        cy += num_();
        sx = cx;
        sy = cy;
        path.moveTo(cx, cy);
        cmd = 'l';
      case 'L':
        cx = num_();
        cy = num_();
        path.lineTo(cx, cy);
      case 'l':
        cx += num_();
        cy += num_();
        path.lineTo(cx, cy);
      case 'H':
        cx = num_();
        path.lineTo(cx, cy);
      case 'h':
        cx += num_();
        path.lineTo(cx, cy);
      case 'V':
        cy = num_();
        path.lineTo(cx, cy);
      case 'v':
        cy += num_();
        path.lineTo(cx, cy);
      case 'C':
        final x1 = num_(), y1 = num_(), x2 = num_(), y2 = num_(), x = num_(), y = num_();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x;
        cy = y;
      case 'c':
        final x1 = cx + num_(), y1 = cy + num_(), x2 = cx + num_(), y2 = cy + num_();
        final x = cx + num_(), y = cy + num_();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x;
        cy = y;
      case 'A':
      case 'a':
        // rx ry rot large sweep x y
        final rx = num_(), ry = num_();
        num_(); // rot
        num_(); // large
        final sweep = (tokens[i++]) == '1';
        double x, y;
        if (cmd == 'A') {
          x = num_();
          y = num_();
        } else {
          x = cx + num_();
          y = cy + num_();
        }
        _arc(path, cx, cy, rx, ry, sweep, x, y);
        cx = x;
        cy = y;
      default:
        i++;
    }
  }
  return path;
}

/// Busur elips untuk perintah A/a (rot = 0, seperti di semua ikon).
void _arc(Path path, double x1, double y1, double rx, double ry, bool sweep, double x2, double y2) {
  if (rx == 0 || ry == 0) {
    path.lineTo(x2, y2);
    return;
  }
  final dx2 = (x1 - x2) / 2, dy2 = (y1 - y2) / 2;
  final lambda = (dx2 * dx2) / (rx * rx) + (dy2 * dy2) / (ry * ry);
  if (lambda > 1) {
    final s = math.sqrt(lambda);
    rx *= s;
    ry *= s;
  }
  // Lingkaran setengah/penuh (contoh: "a9 9 0 1 0 0 18").
  final half = (x1 == x2 && y1 == y2) || (dx2 == 0 && dy2 == 0);
  if (half) {
    final c = Offset((x1 + x2) / 2, (y1 + y2) / 2);
    final rect = Rect.fromCircle(center: c, radius: rx);
    path.arcTo(rect, 0, sweep ? math.pi * 2 : -math.pi * 2, false);
    return;
  }
  final sign = sweep ? 1.0 : -1.0;
  var num = rx * rx * ry * ry - rx * rx * dy2 * dy2 - ry * ry * dx2 * dx2;
  if (num < 0) num = 0;
  final coef = sign * math.sqrt(num / (rx * rx * dy2 * dy2 + ry * ry * dx2 * dx2));
  final cxp = coef * (rx * dy2 / ry);
  final cyp = coef * -(ry * dx2 / rx);
  final cx = cxp + (x1 + x2) / 2;
  final cy = cyp + (y1 + y2) / 2;
  final a1 = math.atan2((y1 - cy) / ry, (x1 - cx) / rx);
  final a2 = math.atan2((y2 - cy) / ry, (x2 - cx) / rx);
  var delta = a2 - a1;
  if (sweep && delta < 0) delta += 2 * math.pi;
  if (!sweep && delta > 0) delta -= 2 * math.pi;
  path.arcToPoint(
    Offset(x2, y2),
    radius: Radius.elliptical(rx, ry),
    largeArc: delta.abs() > math.pi,
    clockwise: sweep,
  );
}
