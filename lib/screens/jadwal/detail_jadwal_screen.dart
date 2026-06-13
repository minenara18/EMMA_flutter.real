import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class DetailJadwalScreen extends StatelessWidget {
  final String jadwalId;
  final Function(Map<String, String>) onGoToDetail;
  final VoidCallback onBack;

  const DetailJadwalScreen({
    super.key,
    required this.jadwalId,
    required this.onGoToDetail,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();
    final jadwal = data.jadwalList.cast().firstWhere(
          (j) => j.id == jadwalId,
          orElse: () => null,
        );

    if (jadwal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Jadwal')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Jadwal tidak ditemukan',
                style: TextStyle(color: AppColors.textHint)),
            const SizedBox(height: 8),
            TextButton(
                onPressed: onBack,
                child: const Text('Kembali',
                    style: TextStyle(color: AppColors.primaryRed))),
          ]),
        ),
      );
    }

    final sc = jadwalStatusConfig(jadwal.status);
    final dateStr =
        DateFormat('EEEE, d MMMM yyyy', 'id').format(jadwal.tanggal);
    final canCreateInvoice =
        jadwal.status == 'berlangsung' || jadwal.status == 'selesai';
    final existingInvoice = data.invoiceByJadwalId(jadwal.id);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        leading: BackButton(onPressed: onBack),
        title: const Text('Detail Jadwal'),
        actions: [
          TextButton(
            onPressed: () =>
                onGoToDetail({'type': 'tambahJadwal', 'editId': jadwal.id}),
            child: const Text('Edit',
                style:
                    TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(jadwal.namaPerusahaan,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                      ),
                      StatusBadge(
                          label: sc['label'],
                          color: sc['color'] as Color,
                          bordered: true),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.divider, height: 1),
                  const SizedBox(height: 16),
                  InfoRow(icon: Icons.build_outlined, text: jadwal.layanan),
                  InfoRow(
                      icon: Icons.location_on_outlined, text: jadwal.lokasi),
                  InfoRow(
                      icon: Icons.access_time,
                      text: '${jadwal.jamMulai} - ${jadwal.jamSelesai}'),
                  InfoRow(
                      icon: Icons.calendar_today_outlined, text: dateStr),
                  InfoRow(
                      icon: Icons.person_outline, text: jadwal.staffAdmin),
                ],
              ),
            ),

            // Dokumen terkait
            if (jadwal.dokumenTerkait.isNotEmpty) ...[
              const SizedBox(height: 20),
              const SectionTitle('DOKUMEN TERKAIT'),
              ...jadwal.dokumenTerkait.map((doc) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primaryRed.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.description_outlined,
                              color: AppColors.primaryRed, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(doc,
                              style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13)),
                        ),
                        const Icon(Icons.chevron_right,
                            color: AppColors.textHint),
                      ],
                    ),
                  )),
            ],

            const SizedBox(height: 24),

            // Actions
            if (canCreateInvoice && existingInvoice == null)
              PrimaryButton(
                label: 'Buat Invoice',
                icon: Icons.receipt_long_outlined,
                onTap: () => onGoToDetail(
                    {'type': 'buatInvoice', 'jadwalId': jadwal.id}),
              ),

            if (existingInvoice != null) ...[
              PrimaryButton(
                label: 'Lihat Invoice (${existingInvoice.nomorInvoice})',
                icon: Icons.receipt_long_outlined,
                color: const Color(0xFF2196F3),
                onTap: () => onGoToDetail(
                    {'type': 'invoiceDetail', 'id': existingInvoice.id}),
              ),
            ],

            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _confirmDelete(context, data),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: AppColors.primaryRed, width: 1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: const Text('Hapus Jadwal',
                    style: TextStyle(
                        color: AppColors.primaryRed,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppProvider data) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('Hapus Jadwal',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Yakin ingin menghapus jadwal ini?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              data.deleteJadwal(jadwalId);
              onBack();
            },
            child: const Text('Hapus',
                style: TextStyle(color: AppColors.primaryRed)),
          ),
        ],
      ),
    );
  }
}
