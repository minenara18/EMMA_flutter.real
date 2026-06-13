import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  int _selectedMonth = DateTime.now().month - 1; // 0-indexed

  final _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                   'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();
    final year = DateTime.now().year;

    // Revenue for selected month (lunas only)
    final monthInvoices = data.invoiceList.where((inv) {
      if (inv.status != 'lunas') return false;
      return inv.tanggalTerbit.month - 1 == _selectedMonth &&
             inv.tanggalTerbit.year == year;
    }).toList();

    final totalRevenue =
        monthInvoices.fold(0.0, (s, i) => s + i.totalAmount);

    // Previous month
    final prevMonth = _selectedMonth == 0 ? 11 : _selectedMonth - 1;
    final prevRevenue = data.invoiceList
        .where((inv) =>
            inv.status == 'lunas' &&
            inv.tanggalTerbit.month - 1 == prevMonth &&
            inv.tanggalTerbit.year == year)
        .fold(0.0, (s, i) => s + i.totalAmount);

    final percentChange = prevRevenue > 0
        ? ((totalRevenue - prevRevenue) / prevRevenue) * 100
        : 0.0;
    final isPositive = percentChange >= 0;

    // Chart data — group by day
    final daysInMonth =
        DateTime(year, _selectedMonth + 2, 0).day;
    final Map<int, double> dayMap = {};
    for (final inv in monthInvoices) {
      final day = inv.tanggalTerbit.day;
      dayMap[day] = (dayMap[day] ?? 0) + inv.totalAmount;
    }
    final chartBars = <BarChartGroupData>[];
    for (int d = 1; d <= daysInMonth; d += 3) {
      chartBars.add(BarChartGroupData(
        x: d,
        barRods: [
          BarChartRodData(
            toY: (dayMap[d] ?? 0) / 1000000,
            color: (dayMap[d] ?? 0) > 0
                ? AppColors.primaryRed
                : AppColors.bgCardLight,
            width: 10,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      ));
    }

    // Top clients
    final Map<String, double> clientMap = {};
    for (final inv in monthInvoices) {
      clientMap[inv.namaPerusahaan] =
          (clientMap[inv.namaPerusahaan] ?? 0) + inv.totalAmount;
    }
    final topClients = clientMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Laporan Revenue',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Revenue summary card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Revenue Bulan Ini',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text(formatRupiahFull(totalRevenue),
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Icon(
                        isPositive
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: isPositive
                            ? const Color(0xFF4CAF50)
                            : AppColors.primaryRed,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${isPositive ? '+' : ''}${percentChange.toStringAsFixed(1)}% vs bulan lalu',
                        style: TextStyle(
                          color: isPositive
                              ? const Color(0xFF4CAF50)
                              : AppColors.primaryRed,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Month selector
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(12, (i) {
                    final isActive = i == _selectedMonth;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedMonth = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.primaryRed
                                : AppColors.bgCard,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(_months[i],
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
                  }),
                ),
              ),
              const SizedBox(height: 16),

              // Bar chart
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Revenue ${_months[_selectedMonth]} $year',
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 150,
                      child: chartBars.isEmpty
                          ? const Center(
                              child: Text('Tidak ada data',
                                  style: TextStyle(
                                      color: AppColors.textHint)),
                            )
                          : BarChart(
                              BarChartData(
                                barGroups: chartBars,
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  leftTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (val, meta) =>
                                          Text('${val.toInt()}',
                                              style: const TextStyle(
                                                  color: AppColors.textHint,
                                                  fontSize: 10)),
                                      reservedSize: 22,
                                    ),
                                  ),
                                ),
                                barTouchData: BarTouchData(
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipItem: (g, gi, rod, ri) =>
                                        BarTooltipItem(
                                            'Rp ${rod.toY.toStringAsFixed(1)} jt',
                                            const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11)),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stats row
              Row(children: [
                _statMini('${monthInvoices.length}', 'Invoice lunas',
                    const Color(0xFF4CAF50)),
                const SizedBox(width: 12),
                _statMini(
                    '${data.invoiceList.where((i) => i.status == 'belum_lunas' && i.tanggalTerbit.month - 1 == _selectedMonth).length}',
                    'Belum lunas',
                    AppColors.primaryRed),
              ]),
              const SizedBox(height: 16),

              // Top clients
              if (topClients.isNotEmpty) ...[
                const SectionTitle('KLIEN TERBAIK'),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: topClients.take(5).map((entry) {
                      final pct = totalRevenue > 0
                          ? entry.value / totalRevenue
                          : 0.0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                child: Text(entry.key,
                                    style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13)),
                              ),
                              Text(formatRupiah(entry.value),
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12)),
                            ]),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct,
                                backgroundColor: AppColors.bgCardLight,
                                color: AppColors.primaryRed,
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statMini(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11)),
        ]),
      ),
    );
  }
}
