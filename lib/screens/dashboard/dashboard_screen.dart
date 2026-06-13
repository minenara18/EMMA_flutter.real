import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class DashboardScreen extends StatelessWidget {
  final Function(String) onGoToTab;
  final Function(Map<String, String>) onGoToDetail;
  const DashboardScreen(
      {super.key, required this.onGoToTab, 
      required this.onGoToDetail});

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 11) {
      return 'Selamat pagi, 🌅';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat siang, ☀️';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat sore, 🌤️';
    } else {
      return 'Selamat malam, 🌙';
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();
    final todayJadwal = data.jadwalByDate(DateTime.now());
    final dueInvoices = data.dueInvoices;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildStatGrid(data),
              const SizedBox(height: 24),
              const SectionTitle('AKTIVITAS HARI INI'),
              if (todayJadwal.isEmpty)
                const EmptyState(
                    icon: Icons.calendar_today_outlined,
                    message: 'Tidak ada aktivitas hari ini')
              else
                ...todayJadwal.take(2).map((j) {
                  final sc = jadwalStatusConfig(j.status);
                  return _JadwalCard(
                    nama: j.namaPerusahaan,
                    layanan: j.layanan,
                    jam: '${j.jamMulai} - ${j.jamSelesai}',
                    lokasi: j.lokasi,
                    statusLabel: sc['label'],
                    statusColor: sc['color'],
                    onTap: () =>
                        onGoToDetail({'type': 'jadwalDetail', 'id': j.id}),
                  );
                }),
              if (todayJadwal.length > 2)
                TextButton(
                  onPressed: () => onGoToTab('jadwal'),
                  child: Text('Lihat semua ${todayJadwal.length} aktivitas →',
                      style: const TextStyle(
                          color: AppColors.primaryRed, fontSize: 12)),
                ),
              const SizedBox(height: 8),
              const SectionTitle('INVOICE JATUH TEMPO'),
              if (dueInvoices.isEmpty)
                const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: 'Tidak ada invoice jatuh tempo')
              else
                ...dueInvoices.map((inv) {
                  final sc = invoiceStatusConfig(inv.status);
                  return _InvoiceDueCard(
                    nomor: inv.nomorInvoice,
                    nama: inv.namaPerusahaan,
                    amount: formatRupiah(inv.totalAmount),
                    statusLabel: sc['label'],
                    statusColor: sc['color'],
                    onTap: () =>
                        onGoToDetail({'type': 'invoiceDetail', 'id': inv.id}),
                  );
                }),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_getGreeting(),
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 2),
              const Text('Staf Admin',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  )),
            ],
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.primaryRed,
          radius: 22,
          child: const Text('SA',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
        ),
      ],
    );
  }

  Widget _buildStatGrid(AppProvider data) {
    final stats = [
      {
        'value': data.jadwalList.length,
        'label': 'Jadwal aktif',
        'color': AppColors.primaryRed
      },
      {
        'value': data.invoicePending,
        'label': 'Invoice pending',
        'color': const Color(0xFFFF9800)
      },
      {
        'value': data.jatuhTempo,
        'label': 'Jatuh tempo',
        'color': AppColors.primaryRed
      },
      {
        'value': data.arsipBulanIni,
        'label': 'Arsip bulan ini',
        'color': const Color(0xFF2196F3)
      },
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.1,
      children: stats.map((s) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
              color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(s['value'].toString(),
                  style: TextStyle(
                      color: s['color'] as Color,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      height: 1)),
              const SizedBox(height: 4),
              Text(s['label'] as String,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _JadwalCard extends StatelessWidget {
  final String nama, layanan, jam, lokasi, statusLabel;
  final Color statusColor;
  final VoidCallback onTap;
  const _JadwalCard(
      {required this.nama,
      required this.layanan,
      required this.jam,
      required this.lokasi,
      required this.statusLabel,
      required this.statusColor,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nama,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  const SizedBox(height: 3),
                  Text(layanan,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.access_time,
                        color: AppColors.textHint, size: 12),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text('$jam  •  $lokasi',
                          style: const TextStyle(
                              color: AppColors.textHint, fontSize: 11),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                ],
              ),
            ),
            StatusBadge(label: statusLabel, color: statusColor, bordered: true),
          ],
        ),
      ),
    );
  }
}

class _InvoiceDueCard extends StatelessWidget {
  final String nomor, nama, amount, statusLabel;
  final Color statusColor;
  final VoidCallback onTap;
  const _InvoiceDueCard(
      {required this.nomor,
      required this.nama,
      required this.amount,
      required this.statusLabel,
      required this.statusColor,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nomor,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(nama,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(amount,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
              const SizedBox(height: 4),
              StatusBadge(label: statusLabel, color: statusColor),
            ]),
          ],
        ),
      ),
    );
  }
}
