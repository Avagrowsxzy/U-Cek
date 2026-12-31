import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

/// Kotak ikon kategori: latar warna tile + SVG di tengah.
class CategoryBadge extends StatelessWidget {
  final String icon;
  final double size;
  final double iconSize;
  final double radius;
  final bool outlined;

  const CategoryBadge({
    super.key,
    required this.icon,
    this.size = 40,
    this.iconSize = 26,
    this.radius = 14,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: p.tile,
        borderRadius: BorderRadius.circular(radius),
        border: outlined ? Border.all(color: p.brand, width: 1.5) : null,
      ),
      alignment: Alignment.center,
      child: AppArt(icon, size: iconSize),
    );
  }
}

/// Logo dompet: logo brand dari assets/wallet_logos, ikon cash, atau badge huruf.
class WalletBadge extends StatelessWidget {
  final String logo;
  final String label;
  final double width;
  final double height;

  const WalletBadge({
    super.key,
    required this.logo,
    this.label = '',
    this.width = 46,
    this.height = 34,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget child;
    if (logo == 'cash') {
      child = AppArt('cash', size: height * 0.8);
    } else if (logo.isEmpty) {
      child = Text(
        label.trim().isEmpty ? '?' : label.trim()[0].toUpperCase(),
        style: TextStyle(fontSize: height * 0.45, fontWeight: FontWeight.w800, color: p.ink),
      );
    } else {
      child = SvgPicture.asset(
        'assets/wallet_logos/$logo.svg',
        width: width - 10,
        height: height - 8,
        fit: BoxFit.contain,
      );
    }
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.tile,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.brand.withValues(alpha: 0.35), width: 1),
      ),
      child: child,
    );
  }
}

/// Chip pilih dompet (form transaksi & pindah saldo).
class WalletChip extends StatelessWidget {
  final Wallet wallet;
  final bool selected;
  final VoidCallback onTap;

  const WalletChip({
    super.key,
    required this.wallet,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? p.brand : Colors.transparent, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            WalletBadge(logo: wallet.logo, label: wallet.name, width: 34, height: 26),
            const SizedBox(width: 6),
            Text(wallet.name,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.ink)),
          ],
        ),
      ),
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
          CategoryBadge(icon: cat?.icon ?? 'other', outlined: true),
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
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 38,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? p.tile : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AppArt(icon, size: 24),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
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

/// Header halaman: ikon launcher 60x60 + judul + balon chat.
class PageHeader extends StatelessWidget {
  final String title;
  final String message;

  const PageHeader({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.brand, width: 2),
          ),
          child: Image.asset('assets/icons/app.png', fit: BoxFit.cover),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.ink)),
              const SizedBox(height: 6),
              ChatBubble(message: message),
            ],
          ),
        ),
      ],
    );
  }
}

/// Balon chat: card outline brand, sudut kiri-atas 4, animasi pop saat pesan ganti.
class ChatBubble extends StatelessWidget {
  final String message;
  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final reduce = MediaQuery.of(context).disableAnimations;
    return Align(
      alignment: Alignment.centerLeft,
      child: AnimatedSwitcher(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween(begin: 0.8, end: 1.0).animate(anim),
            child: child,
          ),
        ),
        child: Container(
          key: ValueKey(message),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            border: Border.all(color: p.brand, width: 2),
          ),
          child: Text(message,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.ink)),
        ),
      ),
    );
  }
}
