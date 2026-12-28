import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Ikon garis Lucide (gaya mawhub.de): viewBox 24, tanpa fill, round cap/join.
const _icons = <String, IconData>{
  // navigasi
  'home': LucideIcons.house,
  'clock': LucideIcons.history,
  'plus': LucideIcons.plus,
  'chart': LucideIcons.chartColumn,
  'sliders': LucideIcons.slidersHorizontal,
  // kategori
  'food': LucideIcons.utensils,
  'ride': LucideIcons.car,
  'cup': LucideIcons.coffee,
  'cash': LucideIcons.banknote,
  'wallet': LucideIcons.wallet,
  'other': LucideIcons.ellipsis,
  'shop': LucideIcons.store,
  'bill': LucideIcons.receiptText,
  'health': LucideIcons.heartPulse,
  'gift': LucideIcons.gift,
  // lain
  'bolt': LucideIcons.zap,
  'camera': LucideIcons.camera,
  'scan': LucideIcons.scanLine,
  'search': LucideIcons.search,
  'check': LucideIcons.check,
  'chevronLeft': LucideIcons.chevronLeft,
  'chevronRight': LucideIcons.chevronRight,
  'arrowLeft': LucideIcons.arrowLeft,
  'close': LucideIcons.x,
  'trash': LucideIcons.trash2,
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
