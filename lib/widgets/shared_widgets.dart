import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

// ── Status Badge ─────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool bordered;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: bordered ? Border.all(color: color.withOpacity(0.5)) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Section Title ────────────────────────────────────
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ── Info Row ─────────────────────────────────────────
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? textColor;
  const InfoRow({super.key, required this.icon, required this.text, this.textColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor ?? AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Form Field Wrapper ───────────────────────────────
class EmmFormField extends StatelessWidget {
  final String label;
  final bool required;
  final bool hasError;
  final Widget child;

  const EmmFormField({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
            if (required)
              const Text(' *', style: TextStyle(color: AppColors.primaryRed, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        child,
        if (hasError)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('Field ini wajib diisi',
                style: TextStyle(color: AppColors.primaryRed, fontSize: 11)),
          ),
      ],
    );
  }
}

// ── Empty State ──────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textHint, size: 40),
          const SizedBox(height: 8),
          Text(message,
              style: const TextStyle(color: AppColors.textHint, fontSize: 13),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ── Primary Button ───────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? color;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.primaryRed,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
            ],
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

// ── Toast Overlay ────────────────────────────────────
class ToastOverlay extends StatelessWidget {
  final List<dynamic> toasts;
  const ToastOverlay({super.key, required this.toasts});

  @override
  Widget build(BuildContext context) {
    if (toasts.isEmpty) return const SizedBox.shrink();
    return Positioned(
      bottom: 90,
      left: 16,
      right: 16,
      child: Column(
        children: toasts.map((t) {
          Color bg;
          switch (t.type.toString()) {
            case 'ToastType.success':
              bg = const Color(0xFF4CAF50);
              break;
            case 'ToastType.error':
              bg = AppColors.primaryRed;
              break;
            default:
              bg = const Color(0xFF2196F3);
          }
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: bg.withOpacity(0.4), blurRadius: 12)],
            ),
            child: Text(t.message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          );
        }).toList(),
      ),
    );
  }
}

// ── Status helpers ───────────────────────────────────
Map<String, dynamic> jadwalStatusConfig(String status) {
  switch (status) {
    case 'berlangsung': return {'color': const Color(0xFF4CAF50), 'label': 'Berlangsung'};
    case 'terjadwal':   return {'color': const Color(0xFF2196F3), 'label': 'Terjadwal'};
    case 'menunggu':    return {'color': const Color(0xFFFF9800), 'label': 'Menunggu'};
    case 'terlambat':   return {'color': const Color(0xFFD32F2F), 'label': 'Terlambat'};
    case 'selesai':     return {'color': const Color(0xFF4CAF50), 'label': 'Selesai'};
    default:            return {'color': const Color(0xFFFF9800), 'label': status};
  }
}

Map<String, dynamic> invoiceStatusConfig(String status) {
  switch (status) {
    case 'lunas':       return {'color': const Color(0xFF4CAF50), 'label': 'Lunas'};
    case 'jatuh_tempo': return {'color': const Color(0xFFFF9800), 'label': 'Jatuh tempo'};
    default:            return {'color': const Color(0xFFD32F2F), 'label': 'Belum lunas'};
  }
}

Map<String, dynamic> dokumenTipeConfig(String tipe) {
  switch (tipe) {
    case 'berita_acara': return {
      'icon': Icons.description_outlined, 'color': const Color(0xFF2196F3), 'label': 'Berita Acara'
    };
    case 'surat_tugas': return {
      'icon': Icons.assignment_outlined, 'color': const Color(0xFFFF9800), 'label': 'Surat Tugas'
    };
    case 'invoice': return {
      'icon': Icons.receipt_long_outlined, 'color': const Color(0xFFD32F2F), 'label': 'Invoice'
    };
    case 'keuangan': return {
      'icon': Icons.account_balance_wallet_outlined, 'color': const Color(0xFF4CAF50), 'label': 'Keuangan'
    };
    default: return {
      'icon': Icons.folder_outlined, 'color': const Color(0xFF666666), 'label': tipe
    };
  }
}

String formatRupiah(double amount) {
  if (amount >= 1000000) {
    return 'Rp ${(amount / 1000000).toStringAsFixed(1)} jt';
  }
  final s = amount.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}.',
  );
  return 'Rp $s';
}

String formatRupiahFull(double amount) {
  final s = amount.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}.',
  );
  return 'Rp $s';
}
