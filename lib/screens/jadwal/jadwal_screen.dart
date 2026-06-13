import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class JadwalScreen extends StatefulWidget {
  final Function(Map<String, String>) onGoToDetail;
  const JadwalScreen({super.key, required this.onGoToDetail});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  DateTime _selectedDay = DateTime.now();
  int _weekOffset = 0;

  DateTime get _weekStart {
    final now = DateTime.now().add(Duration(days: _weekOffset * 7));
    return now.subtract(Duration(days: now.weekday % 7));
  }

  List<DateTime> get _weekDays =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();
    final filtered = data.jadwalByDate(_selectedDay);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Jadwal Layanan'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          _buildWeekCalendar(data),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.calendar_today_outlined,
                            color: AppColors.textHint, size: 48),
                        SizedBox(height: 12),
                        Text('Tidak ada jadwal untuk hari ini',
                            style: TextStyle(
                                color: AppColors.textHint, fontSize: 13)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final j = filtered[i];
                      final sc = jadwalStatusConfig(j.status);
                      return GestureDetector(
                        onTap: () => widget
                            .onGoToDetail({'type': 'jadwalDetail', 'id': j.id}),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border(
                              left: BorderSide(
                                  color: sc['color'] as Color, width: 3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(j.namaPerusahaan,
                                        style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                  ),
                                  StatusBadge(
                                      label: sc['label'],
                                      color: sc['color'] as Color),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(j.layanan,
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12)),
                              const SizedBox(height: 8),
                              Row(children: [
                                const Icon(Icons.access_time,
                                    color: AppColors.textHint, size: 12),
                                const SizedBox(width: 4),
                                Text('${j.jamMulai} - ${j.jamSelesai}',
                                    style: const TextStyle(
                                        color: AppColors.textHint,
                                        fontSize: 11)),
                                const SizedBox(width: 12),
                                const Icon(Icons.location_on_outlined,
                                    color: AppColors.textHint, size: 12),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(j.lokasi,
                                      style: const TextStyle(
                                          color: AppColors.textHint,
                                          fontSize: 11),
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ]),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryRed,
        onPressed: () =>
            widget.onGoToDetail({'type': 'tambahJadwal'}),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildWeekCalendar(AppProvider data) {
    const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    final today = DateTime.now();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Month + nav
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left,
                    color: AppColors.textSecondary),
                onPressed: () => setState(() => _weekOffset--),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy', 'id').format(_weekStart),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary),
                onPressed: () => setState(() => _weekOffset++),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Day buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (i) {
              final day = _weekDays[i];
              final isSelected = day.year == _selectedDay.year &&
                  day.month == _selectedDay.month &&
                  day.day == _selectedDay.day;
              final isToday = day.year == today.year &&
                  day.month == today.month &&
                  day.day == today.day;
              final hasEvent = data.hasJadwalOnDate(day);

              return GestureDetector(
                onTap: () => setState(() => _selectedDay = day),
                child: Column(
                  children: [
                    Text(days[i],
                        style: const TextStyle(
                            color: AppColors.textHint, fontSize: 10)),
                    const SizedBox(height: 4),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? AppColors.primaryRed
                            : isToday
                                ? AppColors.primaryRed.withOpacity(0.25)
                                : Colors.transparent,
                      ),
                      child: Center(
                        child: Text(
                          '${day.day}',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasEvent
                            ? const Color(0xFF4CAF50)
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
