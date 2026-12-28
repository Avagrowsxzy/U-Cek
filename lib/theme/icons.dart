import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Ikon garis Lucide untuk elemen "chrome" kecil (monokrom, bisa diwarnai).
const _icons = <String, IconData>{
  'plus': LucideIcons.plus,
  'camera': LucideIcons.camera,
  'scan': LucideIcons.scanLine,
  'search': LucideIcons.search,
  'check': LucideIcons.check,
  'chevronLeft': LucideIcons.chevronLeft,
  'chevronRight': LucideIcons.chevronRight,
  'arrowLeft': LucideIcons.arrowLeft,
  'close': LucideIcons.x,
  'trash': LucideIcons.trash2,
  'bolt': LucideIcons.zap,
};

IconData iconData(String name) => _icons[name] ?? LucideIcons.ellipsis;

class AppIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const AppIcon(this.name, {super.key, this.size = 22, required this.color});

  @override
  Widget build(BuildContext context) => Icon(iconData(name), size: size, color: color);
}

/// Ikon ilustrasi custom (SVG penuh warna) di assets/icons/ — nav + kategori.
/// Tidak bisa diwarnai ulang; bedakan state aktif lewat opacity + skala.
const _art = <String>{
  'home', 'clock', 'chart', 'sliders',
  'food', 'ride', 'cup', 'cash', 'wallet', 'shop', 'bill', 'health', 'gift', 'other',
};

class AppArt extends StatelessWidget {
  final String name;
  final double size;

  const AppArt(this.name, {super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final n = _art.contains(name) ? name : 'other';
    return SvgPicture.asset('assets/icons/$n.svg', width: size, height: size, fit: BoxFit.contain);
  }
}
