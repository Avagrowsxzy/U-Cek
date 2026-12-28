import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucek/models/models.dart';

/// Setiap nama ikon yang dipakai kategori harus punya file SVG di assets/icons/.
/// Menangkap salah ketik nama ikon sebelum dirilis (ikon fallback diam-diam).
void main() {
  test('semua ikon kategori ada di assets/icons', () {
    final names = <String>{
      ...kCategoryIcons,
      for (final c in kDefaultCategories) c.icon,
    };
    final missing = <String>[];
    for (final n in names) {
      if (!File('assets/icons/$n.svg').existsSync()) missing.add(n);
    }
    expect(missing, isEmpty, reason: 'SVG hilang: $missing');
  });
}
