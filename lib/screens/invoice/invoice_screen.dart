import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class InvoiceScreen extends StatefulWidget {
  final Function(Map<String, String>) onGoToDetail;
  const InvoiceScreen({super.key, required this.onGoToDetail});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  String _filter = 'semua';

  final _filters = [
    {'key': 'semua',       'label': 'Semua'},
    {'key': 'belum_lunas', 'label': 'Belum lunas'},
    {'key': 'lunas',       'label': 'Lunas'},
    {'key': 'jatuh_tempo', 'label': 'Jatuh tempo'},
  ];

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();

    final belumLunas = data.invoiceList.where((i) => i.status == 'belum_lunas').toList();
    final lunas      = data.invoiceList.where((i) => i.status == 'lunas').toList();
    final belumTotal = belumLunas.fold(0.0, (s, i) => s + i.totalAmount);

    final filtered = _filter == 'semua'
        ? data.invoiceList
        : data.invoiceList.where((i) => i.status == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Invoice'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => widget.onGoToDetail({'type': 'buatInvoice'}),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${belumLunas.length}',
                            style: const TextStyle(
                                color: AppColors.primaryRed,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                height: 1)),
                        const SizedBox(height: 2),
                        const Text('Belum lunas',
                            style: TextStyle(
                                color: AppColors.textPrimary, fontSize: 13)),
                        Text(
                            'Rp ${(belumTotal / 1000000).toStringAsFixed(0)} jt',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${lunas.length}',
                            style: const TextStyle(
                                color: Color(0xFF4CAF50),
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                height: 1)),
                        const SizedBox(height: 2),
                        const Text('Lunas',
                            style: TextStyle(
                                color: AppColors.textPrimary, fontSize: 13)),
                        const Text('bulan ini',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _filters.map((f) {
                final isActive = _filter == f['key'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f['key']!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primaryRed
                            : AppColors.bgCard,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(f['label']!,
                          style: TextStyle(
                            color: isActive
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.normal,
                          )),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // List
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: EmptyState(
                        icon: Icons.receipt_long_outlined,
                        message: 'Tidak ada invoice'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final inv = filtered[i];
                      final sc = invoiceStatusConfig(inv.status);
                      return GestureDetector(
                        onTap: () => widget.onGoToDetail(
                            {'type': 'invoiceDetail', 'id': inv.id}),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: AppColors.bgCard,
                              borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(inv.nomorInvoice,
                                        style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                    const SizedBox(height: 3),
                                    Text(inv.namaPerusahaan,
                                        style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(formatRupiah(inv.totalAmount),
                                      style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                  const SizedBox(height: 4),
                                  StatusBadge(
                                      label: sc['label'],
                                      color: sc['color'] as Color),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
