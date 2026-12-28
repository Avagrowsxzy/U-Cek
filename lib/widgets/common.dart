import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/models.dart';
import '../theme/palette.dart';
import '../theme/icons.dart';
import '../utils/format.dart';

/// Warna kategori tanpa '#'; penerangan.
Color catColor(String hex) => Color(int.parse('FF$hex', radix: 16));

extension Pal on BuildContext {
  Palette get p => Theme.of(this).extension<Palette>()!;
}

/// Kartu dengan border 1.5px brand, radius 16-20 (pola desain).
class OutlineCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final double border;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BoxFit? fit;

  const OutlineCard({
    super.key,
    required this.child,
    this.radius = 20,
    this.border = 1.5,
    this.padding = EdgeInsets.zero,
    this.color,
    this.fit,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.brand, width: border),
      ),
      child: child,
    );
  }
}

/// Tombol utama amber (tinggi 54, radius 16).
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final double height;
  final bool bordered;

  const PrimaryButton(
    this.label, {
    super.key,
    this.onTap,
    this.height = 54,
    this.bordered = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Material(
      color: p.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: bordered ? BorderSide(color: p.brand, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: p.onaccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kotak ikon kategori (40px, radius 12, tile tint warna kategori + SVG).
class CategoryBadge extends StatelessWidget {
  final String icon;
  final Color color;
  final double size;

  const CategoryBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: AppArt(icon, size: size * 0.74),
    );
  }
}

/// Baris transaksi (dipakai Beranda).
class TxRow extends StatelessWidget {
  final Tx tx;
  final bool showSep;

  const TxRow({super.key, required this.tx, this.showSep = false});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final state = context.watch<AppState>();
    final cat = state.category(tx.categoryId);
    final inc = tx.type == 'income';
    final meta =
        '${cat?.name ?? 'Lainnya'} · ${tx.date == isoDate(DateTime.now()) ? 'Hari ini' : labelTanggalForm(parseIsoDate(tx.date))}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          if (showSep) const SizedBox(width: 0),
          CategoryBadge(
            icon: cat?.icon ?? 'other',
            color: catColor(cat?.color ?? '5B6762'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.note?.isNotEmpty == true
                      ? tx.note!
                      : (cat?.name ?? 'Lainnya'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                Text(meta, style: TextStyle(fontSize: 12, color: p.mute)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            signedAmount(tx.type, tx.amount),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: inc ? p.cIn : p.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar bawah melayang 5 item (lebar 351 @390, tinggi 71, border 2px brand, radius 100).
class BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  const BottomNav({
    super.key,
    required this.index,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget item(int i, String label, String icon) {
      final active = index == i;
      return Expanded(
        child: InkResponse(
          onTap: () => onTap(i),
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: active ? 1.06 : 0.92,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: AnimatedOpacity(
                  opacity: active ? 1 : 0.55,
                  duration: const Duration(milliseconds: 180),
                  child: AppArt(icon, size: 24),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? p.brand : p.mute,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: 71,
        width: constraints.maxWidth > 351 ? 351 : constraints.maxWidth,
        child: Container(
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: p.brand, width: 2),
          ),
          child: Row(
            children: [
              item(0, 'Beranda', 'home'),
              item(1, 'Riwayat', 'clock'),
              Expanded(child: _AddButton(onTap: onAdd)),
              item(2, 'Statistik', 'chart'),
              item(3, 'Pengaturan', 'sliders'),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Center(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: p.accent,
            shape: BoxShape.circle,
            border: Border.all(color: p.brand, width: 2),
          ),
          alignment: Alignment.center,
          child: AppIcon('plus', size: 28, color: p.onaccent),
        ),
      ),
    );
  }
}

/// Animasi angka saldo bergulir (60-120fps via TweenAnimationBuilder).
class RollNumber extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String prefix;
  final bool signed;

  const RollNumber(
    this.value, {
    super.key,
    this.style,
    this.prefix = 'Rp',
    this.signed = false,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        final n = v.round();
        final text = signed
            ? (n >= 0 ? '+${ribuan(n)}' : '−${ribuan(n.abs())}')
            : '$prefix${ribuan(n)}';
        return Text(text, style: style, maxLines: 1);
      },
    );
  }
}

/// Persentase teks dengan font tabular.
TextStyle tabular(TextStyle s) =>
    s.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// Sheet bottom standar (radius 28, grabber 40x4 line).
Future<T?> showAppSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xCC2A464E),
    builder: (_) => child,
  );
}

class SheetGrabber extends StatelessWidget {
  const SheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: context.p.line,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
