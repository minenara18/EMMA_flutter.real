import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../models/seed_data.dart';

class AppProvider extends ChangeNotifier {
  static const _key = 'emma_app_data';

  List<JadwalModel>  _jadwalList  = [];
  List<InvoiceModel> _invoiceList = [];
  List<DokumenModel> _dokumenList = [];

  List<JadwalModel>  get jadwalList  => _jadwalList;
  List<InvoiceModel> get invoiceList => _invoiceList;
  List<DokumenModel> get dokumenList => _dokumenList;

  // Toast queue
  final List<_ToastItem> _toasts = [];
  List<_ToastItem> get toasts => _toasts;

  AppProvider() {
    _load();
  }

  // ── Persistence ──────────────────────────────────────
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _jadwalList  = (data['jadwal']  as List).map((e) => JadwalModel.fromJson(e)).toList();
        _invoiceList = (data['invoice'] as List).map((e) => InvoiceModel.fromJson(e)).toList();
        _dokumenList = (data['dokumen'] as List).map((e) => DokumenModel.fromJson(e)).toList();
      } catch (_) {
        _useSeeds();
      }
    } else {
      _useSeeds();
    }
    notifyListeners();
  }

  void _useSeeds() {
    _jadwalList  = List.from(seedJadwal);
    _invoiceList = List.from(seedInvoices);
    _dokumenList = List.from(seedDokumen);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({
      'jadwal':  _jadwalList.map((e) => e.toJson()).toList(),
      'invoice': _invoiceList.map((e) => e.toJson()).toList(),
      'dokumen': _dokumenList.map((e) => e.toJson()).toList(),
    }));
  }

  // ── Jadwal CRUD ──────────────────────────────────────
  void addJadwal(JadwalModel item) {
    _jadwalList = [item, ..._jadwalList];
    _save();
    notifyListeners();
    addToast('Jadwal berhasil ditambahkan', ToastType.success);
  }

  void updateJadwal(JadwalModel item) {
    final idx = _jadwalList.indexWhere((j) => j.id == item.id);
    if (idx == -1) return;
    _jadwalList = List.from(_jadwalList)..[idx] = item;
    _save();
    notifyListeners();
    addToast('Jadwal berhasil diperbarui', ToastType.success);
  }

  void deleteJadwal(String id) {
    _jadwalList = _jadwalList.where((j) => j.id != id).toList();
    _save();
    notifyListeners();
    addToast('Jadwal berhasil dihapus', ToastType.success);
  }

  // ── Invoice CRUD ─────────────────────────────────────
  void addInvoice(InvoiceModel item) {
    _invoiceList = [item, ..._invoiceList];
    _save();
    notifyListeners();
    addToast('Invoice berhasil dibuat', ToastType.success);
  }

  void updateInvoiceStatus(String id, String status) {
    final idx = _invoiceList.indexWhere((i) => i.id == id);
    if (idx == -1) return;
    _invoiceList = List.from(_invoiceList)
      ..[idx] = _invoiceList[idx].copyWith(status: status);
    _save();
    notifyListeners();
    addToast('Invoice ditandai sebagai lunas', ToastType.success);
  }

  // ── Dokumen CRUD ─────────────────────────────────────
  void addDokumen(DokumenModel item) {
    _dokumenList = [item, ..._dokumenList];
    _save();
    notifyListeners();
    addToast('Dokumen berhasil diupload', ToastType.success);
  }

  void deleteDokumen(String id) {
    _dokumenList = _dokumenList.where((d) => d.id != id).toList();
    _save();
    notifyListeners();
    addToast('Dokumen dihapus', ToastType.info);
  }

  // ── Computed ─────────────────────────────────────────
  int get jadwalAktif =>
      _jadwalList.where((j) => j.status == 'berlangsung').length;
  int get invoicePending =>
      _invoiceList.where((i) => i.status == 'belum_lunas').length;
  int get jatuhTempo =>
      _invoiceList.where((i) => i.status == 'jatuh_tempo').length;
  int get arsipBulanIni {
    final now = DateTime.now();
    return _dokumenList
        .where((d) =>
            d.tanggalUpload.month == now.month &&
            d.tanggalUpload.year == now.year)
        .length;
  }

  List<JadwalModel> jadwalByDate(DateTime date) => _jadwalList
      .where((j) =>
          j.tanggal.year == date.year &&
          j.tanggal.month == date.month &&
          j.tanggal.day == date.day)
      .toList();

  bool hasJadwalOnDate(DateTime date) => _jadwalList.any((j) =>
      j.tanggal.year == date.year &&
      j.tanggal.month == date.month &&
      j.tanggal.day == date.day);

  List<InvoiceModel> get dueInvoices => _invoiceList
      .where((i) => i.status == 'jatuh_tempo' || i.status == 'belum_lunas')
      .take(2)
      .toList();

  InvoiceModel? invoiceByJadwalId(String jadwalId) =>
      _invoiceList.cast<InvoiceModel?>().firstWhere(
            (i) => i?.relatedJadwalId == jadwalId,
            orElse: () => null,
          );

  // ── Toast ─────────────────────────────────────────────
  void addToast(String message, ToastType type) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _toasts.add(_ToastItem(id: id, message: message, type: type));
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      _toasts.removeWhere((t) => t.id == id);
      notifyListeners();
    });
  }
}

enum ToastType { success, error, info }

class _ToastItem {
  final String id;
  final String message;
  final ToastType type;
  _ToastItem({required this.id, required this.message, required this.type});
}
