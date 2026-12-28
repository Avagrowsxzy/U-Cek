const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];
const _bulanPendek = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// 2475000 -> "2.475.000"
String ribuan(int n) {
  final neg = n < 0;
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${neg ? '-' : ''}$b';
}

/// 2475000 -> "Rp2.475.000"
String rupiah(int n) => 'Rp${ribuan(n)}';

/// Nominal transaksi dengan tanda: "−25.000", "+200.000"
String signedAmount(String type, int amount) =>
    '${type == 'income' ? '+' : '−'}${ribuan(amount)}';

String tanggalPanjang(DateTime d) => '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]}';

String hariSingkat(DateTime d) => _hariPendek[d.weekday - 1];

String tanggalPendek(DateTime d) => '${d.day} ${_bulanPendek[d.month - 1]}';

String bulanTahun(DateTime d) => '${_bulan[d.month - 1]} ${d.year}';

String bulanTahunPendek(DateTime d) => '${_bulanPendek[d.month - 1]} ${d.year}';

/// "Hari ini, 23 Des" / "Kemarin, 22 Des" / "21 Des"
String labelTanggalForm(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dd = DateTime(d.year, d.month, d.day);
  final diff = today.difference(dd).inDays;
  if (diff == 0) return 'Hari ini, ${tanggalPendek(d)}';
  if (diff == 1) return 'Kemarin, ${tanggalPendek(d)}';
  return tanggalPendek(d);
}

/// Header grup riwayat: "HARI INI · 23 DES"
String labelGrup(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dd = DateTime(d.year, d.month, d.day);
  final diff = today.difference(dd).inDays;
  final tgl = '${d.day} ${_bulanPendek[d.month - 1].toUpperCase()}';
  if (diff == 0) return 'HARI INI · $tgl';
  if (diff == 1) return 'KEMARIN · $tgl';
  return tgl;
}

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseIsoDate(String s) {
  final p = s.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// "25.000" -> 25000
int parseRibuan(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
