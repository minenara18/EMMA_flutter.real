import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class DetailInvoiceScreen extends StatelessWidget {
  final String invoiceId;
  final VoidCallback onBack;

  const DetailInvoiceScreen(
      {super.key, required this.invoiceId, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();
    final invoice = data.invoiceList.cast().firstWhere(
          (i) => i.id == invoiceId,
          orElse: () => null,
        );

    if (invoice == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Invoice')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Invoice tidak ditemukan',
                style: TextStyle(color: AppColors.textHint)),
            TextButton(
                onPressed: onBack,
                child: const Text('Kembali',
                    style: TextStyle(color: AppColors.primaryRed))),
          ]),
        ),
      );
    }

    final sc = invoiceStatusConfig(invoice.status);
    final dateFmt = DateFormat('d MMMM yyyy', 'id');
    final isOverdue = invoice.status == 'jatuh_tempo';

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        leading: BackButton(onPressed: onBack),
        title: const Text('Detail Invoice'),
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
                      Text(invoice.nomorInvoice,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(width: 8),
                      StatusBadge(
                          label: sc['label'], color: sc['color'] as Color),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiahFull(invoice.totalAmount),
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(invoice.namaPerusahaan,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const Divider(color: AppColors.divider, height: 24),
                  _infoRow('Tanggal terbit',
                      dateFmt.format(invoice.tanggalTerbit)),
                  _infoRow(
                    'Jatuh tempo',
                    dateFmt.format(invoice.tanggalJatuhTempo),
                    valueColor: isOverdue ? const Color(0xFFFF9800) : null,
                    bold: isOverdue,
                  ),
                  _infoRow('No. resi', invoice.nomorResi),
                  _infoRow('Layanan', invoice.layanan),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionTitle('RINCIAN'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  ...invoice.items.asMap().entries.map((entry) {
                    final item = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(
                          top: entry.key > 0 ? 12 : 0, bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(item.nama,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13)),
                          ),
                          Text(formatRupiahFull(item.harga),
                              style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                        ],
                      ),
                    );
                  }),
                  const Divider(color: AppColors.divider),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Total',
                            style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold)),
                      ),
                      Text(formatRupiahFull(invoice.totalAmount),
                          style: const TextStyle(
                              color: AppColors.primaryRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),
            if (invoice.status != 'lunas') ...[
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Tandai Lunas',
                icon: Icons.check_circle_outline,
                color: const Color(0xFF4CAF50),
                onTap: () => _confirmLunas(context, data),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value,
      {Color? valueColor, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    color: valueColor ?? AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight:
                        bold ? FontWeight.bold : FontWeight.normal)),
          ),
        ],
      ),
    );
  }

  void _confirmLunas(BuildContext context, AppProvider data) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('Tandai Lunas',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Tandai invoice ini sebagai lunas?',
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
              data.updateInvoiceStatus(invoiceId, 'lunas');
              onBack();
            },
            child: const Text('Tandai Lunas',
                style: TextStyle(color: Color(0xFF4CAF50))),
          ),
        ],
      ),
    );
  }
}
