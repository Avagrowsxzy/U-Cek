/// Parser teks struk belanja Indonesia (hasil OCR -> toko, total, tanggal, kategori).
class ReceiptData {
  final String? store;
  final int? total;
  final DateTime? date;
  final String category; // nama kategori bawaan: Makan / Lainnya

  const ReceiptData({this.store, this.total, this.date, this.category = 'Lainnya'});
}

const _foodWords = [
  'nasi', 'ayam', 'kopi', 'teh', 'es ', 'makan', 'warung', 'resto', 'bakso', 'mie', 'sate',
  'roti', 'kue', 'geprek', 'cafe', 'kafe', 'soto', 'bubur', 'minum', 'jajan', 'snack',
  'indomie', 'pizza', 'burger', 'martabak', 'martabak', 'donat', 'lemon', 'juice', 'jus',
];

final _dateRe = RegExp(r'(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})');
final _timeRe = RegExp(r'\b\d{1,2}[:.]\d{2}\b');
final _amountRe = RegExp(r'\d[\d.,]*\d|\d');

/// "25.000" / "25,000" / "25000" / "25.000,00" -> 25000
int? parseAmount(String raw) {
  var s = raw.trim().replaceAll(RegExp(r'[^0-9.,]'), '');
  if (s.isEmpty) return null;
  // Buang desimal ",00" / ".00" di akhir.
  s = s.replaceFirst(RegExp(r'[.,]\d{2}$'), '');
  s = s.replaceAll(RegExp(r'[.,]'), '');
  final v = int.tryParse(s);
  return v == null || v <= 0 ? null : v;
}

/// Cari total pada baris-baris struk. Prioritas baris TOTAL/JUMLAH BAYAR, bukan SUBTOTAL.
int? parseTotal(List<String> lines) {
  int? subtotal;
  for (var i = lines.length - 1; i >= 0; i--) {
    final up = lines[i].toUpperCase();
    final isTotal = up.contains('GRAND TOTAL') ||
        up.contains('TOTAL BAYAR') ||
        up.contains('TOTAL BELANJA') ||
        up.contains('TOTAL HARGA') ||
        RegExp(r'\bTOTAL\b').hasMatch(up) ||
        up.contains('JUMLAH BAYAR');
    if (up.contains('SUBTOTAL') || up.contains('SUB TOTAL')) {
      final nums = _amountRe.allMatches(lines[i]).map((m) => parseAmount(m.group(0)!)).whereType<int>();
      if (nums.isNotEmpty) subtotal ??= nums.last;
      continue;
    }
    if (isTotal) {
      final nums = _amountRe.allMatches(lines[i]).map((m) => parseAmount(m.group(0)!)).whereType<int>().toList();
      if (nums.isNotEmpty) return nums.last;
      // Total di baris berikutnya.
      if (i + 1 < lines.length) {
        final next = _amountRe.allMatches(lines[i + 1]).map((m) => parseAmount(m.group(0)!)).whereType<int>();
        if (next.isNotEmpty) return next.last;
      }
    }
  }
  return subtotal;
}

DateTime? parseDate(List<String> lines, {DateTime? now}) {
  for (final line in lines) {
    final m = _dateRe.firstMatch(line);
    if (m == null) continue;
    var d = int.parse(m.group(1)!);
    var mo = int.parse(m.group(2)!);
    var y = int.parse(m.group(3)!);
    if (y < 100) y += 2000;
    if (m.group(1)!.length == 4) {
      // yyyy-mm-dd
      y = int.parse(m.group(1)!);
      mo = int.parse(m.group(2)!);
      d = int.parse(m.group(3)!);
    }
    if (d >= 1 && d <= 31 && mo >= 1 && mo <= 12 && y >= 2000 && y <= 2100) {
      return DateTime(y, mo, d);
    }
  }
  return null;
}

String? parseStore(List<String> lines) {
  final skip = RegExp(r'^(jl\.?|jalan|telp|tlp|telpon|phone|wa|npwp|no\.?|tanggal|tgl|kasir|struk|nota|receipt)\b', caseSensitive: false);
  for (final raw in lines) {
    final l = raw.trim();
    if (l.length < 3) continue;
    final letters = RegExp(r'[A-Za-z]').allMatches(l).length;
    if (letters < 3) continue;
    if (_dateRe.hasMatch(l) || _timeRe.hasMatch(l)) continue;
    if (skip.hasMatch(l)) continue;
    if (RegExp(r'^(total|subtotal|tunai|cash|kembali|kembalian|bayar|diskon|ppn|pajak)\b', caseSensitive: false).hasMatch(l)) {
      continue;
    }
    return l;
  }
  return null;
}

String guessCategory(List<String> lines) {
  final text = lines.join(' ').toLowerCase();
  for (final w in _foodWords) {
    if (text.contains(w)) return 'Makan';
  }
  return 'Lainnya';
}

ReceiptData parseReceipt(String raw, {DateTime? now}) {
  final lines = raw
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  return ReceiptData(
    store: parseStore(lines),
    total: parseTotal(lines),
    date: parseDate(lines, now: now),
    category: guessCategory(lines),
  );
}
