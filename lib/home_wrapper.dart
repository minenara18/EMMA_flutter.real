import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'providers/app_provider.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/jadwal/jadwal_screen.dart';
import 'screens/jadwal/detail_jadwal_screen.dart';
import 'screens/jadwal/tambah_jadwal_screen.dart';
import 'screens/invoice/invoice_screen.dart';
import 'screens/invoice/detail_invoice_screen.dart';
import 'screens/invoice/buat_invoice_screen.dart';
import 'screens/arsip/arsip_screen.dart';
import 'screens/laporan/laporan_screen.dart';
import 'widgets/shared_widgets.dart';

class HomeWrapper extends StatefulWidget {
  const HomeWrapper({super.key});

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  int _tabIndex = 0;

  // Detail view state
  // type: jadwalDetail, invoiceDetail, buatInvoice, tambahJadwal
  Map<String, String>? _detailView;

  void _goToTab(String tab) {
    final tabMap = {
      'dashboard': 0, 'jadwal': 1, 'invoice': 2, 'arsip': 3, 'laporan': 4
    };
    setState(() {
      _tabIndex = tabMap[tab] ?? 0;
      _detailView = null;
    });
  }

  void _goToDetail(Map<String, String> detail) {
    setState(() => _detailView = detail);
  }

  void _closeDetail() {
    setState(() => _detailView = null);
  }

  Widget _buildCurrentScreen() {
    // Detail/sub-screens
    if (_detailView != null) {
      final type = _detailView!['type']!;
      switch (type) {
        case 'jadwalDetail':
          return DetailJadwalScreen(
            jadwalId: _detailView!['id']!,
            onGoToDetail: _goToDetail,
            onBack: _closeDetail,
          );
        case 'tambahJadwal':
          return TambahJadwalScreen(
            editId: _detailView!['editId'],
            onBack: _closeDetail,
          );
        case 'invoiceDetail':
          return DetailInvoiceScreen(
            invoiceId: _detailView!['id']!,
            onBack: _closeDetail,
          );
        case 'buatInvoice':
          return BuatInvoiceScreen(
            jadwalId: _detailView!['jadwalId'],
            onBack: _closeDetail,
          );
      }
    }

    // Main tab screens
    switch (_tabIndex) {
      case 0:
        return DashboardScreen(
          onGoToTab: _goToTab,
          onGoToDetail: _goToDetail,
        );
      case 1:
        return JadwalScreen(onGoToDetail: _goToDetail);
      case 2:
        return InvoiceScreen(onGoToDetail: _goToDetail);
      case 3:
        return const ArsipScreen();
      case 4:
        return const LaporanScreen();
      default:
        return DashboardScreen(
          onGoToTab: _goToTab,
          onGoToDetail: _goToDetail,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();
    final showNav = _detailView == null;

    return Scaffold(
      body: Stack(
        children: [
          _buildCurrentScreen(),
          ToastOverlay(toasts: data.toasts),
        ],
      ),
      bottomNavigationBar: showNav
          ? Container(
              decoration: const BoxDecoration(
                color: AppColors.bgCard,
                border: Border(
                    top: BorderSide(color: AppColors.divider, width: 0.5)),
              ),
              child: BottomNavigationBar(
                currentIndex: _tabIndex,
                onTap: (i) => setState(() {
                  _tabIndex = i;
                  _detailView = null;
                }),
                backgroundColor: Colors.transparent,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_outlined),
                    activeIcon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_today_outlined),
                    activeIcon: Icon(Icons.calendar_today),
                    label: 'Jadwal',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.receipt_long_outlined),
                    activeIcon: Icon(Icons.receipt_long),
                    label: 'Invoice',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.folder_outlined),
                    activeIcon: Icon(Icons.folder),
                    label: 'Arsip',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.bar_chart_outlined),
                    activeIcon: Icon(Icons.bar_chart),
                    label: 'Laporan',
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
