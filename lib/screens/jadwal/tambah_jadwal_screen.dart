import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class TambahJadwalScreen extends StatefulWidget {
  final String? editId;
  final VoidCallback onBack;

  const TambahJadwalScreen({super.key, this.editId, required this.onBack});

  @override
  State<TambahJadwalScreen> createState() => _TambahJadwalScreenState();
}

class _TambahJadwalScreenState extends State<TambahJadwalScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaCtrl;
  late TextEditingController _layananCtrl;
  late TextEditingController _lokasiCtrl;
  late TextEditingController _staffCtrl;
  late TextEditingController _jamMulaiCtrl;
  late TextEditingController _jamSelesaiCtrl;

  String _status = 'terjadwal';
  DateTime _tanggal = DateTime.now();
  bool _showStatusDropdown = false;

  final _statusOptions = [
    {'value': 'berlangsung', 'label': 'Berlangsung', 'color': const Color(0xFF4CAF50)},
    {'value': 'terjadwal',   'label': 'Terjadwal',   'color': const Color(0xFF2196F3)},
    {'value': 'menunggu',    'label': 'Menunggu',     'color': const Color(0xFFFF9800)},
    {'value': 'terlambat',   'label': 'Terlambat',    'color': const Color(0xFFD32F2F)},
    {'value': 'selesai',     'label': 'Selesai',      'color': const Color(0xFF4CAF50)},
  ];

  @override
  void initState() {
    super.initState();
    final data = context.read<AppProvider>();
    final existing = widget.editId != null
        ? data.jadwalList.cast().firstWhere(
            (j) => j.id == widget.editId,
            orElse: () => null)
        : null;

    _namaCtrl    = TextEditingController(text: existing?.namaPerusahaan ?? '');
    _layananCtrl = TextEditingController(text: existing?.layanan ?? '');
    _lokasiCtrl  = TextEditingController(text: existing?.lokasi ?? '');
    _staffCtrl   = TextEditingController(text: existing?.staffAdmin ?? 'Staf Admin');
    _jamMulaiCtrl= TextEditingController(text: existing?.jamMulai ?? '08.00');
    _jamSelesaiCtrl= TextEditingController(text: existing?.jamSelesai ?? '10.00');
    _status      = existing?.status ?? 'terjadwal';
    _tanggal     = existing?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    for (final c in [_namaCtrl, _layananCtrl, _lokasiCtrl, _staffCtrl, _jamMulaiCtrl, _jamSelesaiCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      context.read<AppProvider>().addToast('Harap isi semua field yang wajib', ToastType.error);
      return;
    }
    final data = context.read<AppProvider>();
    final existing = widget.editId != null
        ? data.jadwalList.cast().firstWhere((j) => j.id == widget.editId, orElse: () => null)
        : null;

    final item = JadwalModel(
      id: existing?.id ?? const Uuid().v4(),
      namaPerusahaan: _namaCtrl.text.trim(),
      layanan: _layananCtrl.text.trim(),
      status: _status,
      jamMulai: _jamMulaiCtrl.text,
      jamSelesai: _jamSelesaiCtrl.text,
      lokasi: _lokasiCtrl.text.trim(),
      tanggal: _tanggal,
      staffAdmin: _staffCtrl.text.trim(),
      dokumenTerkait: existing?.dokumenTerkait ?? [],
      createdAt: existing?.createdAt,
    );

    if (existing != null) {
      data.updateJadwal(item);
    } else {
      data.addJadwal(item);
    }
    widget.onBack();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.primaryRed),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editId != null;
    final selectedStatus = _statusOptions.firstWhere((s) => s['value'] == _status);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBack),
        title: Text(isEdit ? 'Edit Jadwal' : 'Tambah Jadwal'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            EmmFormField(
              label: 'Nama Perusahaan', required: true,
              child: TextFormField(
                controller: _namaCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'PT. Nusantara Shipping'),
                validator: (v) => v!.trim().isEmpty ? '' : null,
              ),
            ),
            const SizedBox(height: 14),
            EmmFormField(
              label: 'Layanan', required: true,
              child: TextFormField(
                controller: _layananCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Service automasi navigasi'),
                validator: (v) => v!.trim().isEmpty ? '' : null,
              ),
            ),
            const SizedBox(height: 14),
            EmmFormField(
              label: 'Status',
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _showStatusDropdown = !_showStatusDropdown),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10, height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selectedStatus['color'] as Color,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(selectedStatus['label'] as String,
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                          ),
                          const Icon(Icons.keyboard_arrow_down, color: AppColors.textHint),
                        ],
                      ),
                    ),
                  ),
                  if (_showStatusDropdown)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: AppColors.bgDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Column(
                        children: _statusOptions.map((opt) => InkWell(
                          onTap: () => setState(() {
                            _status = opt['value'] as String;
                            _showStatusDropdown = false;
                          }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 10, height: 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: opt['color'] as Color,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(opt['label'] as String,
                                    style: const TextStyle(color: AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: EmmFormField(
                    label: 'Jam Mulai',
                    child: TextFormField(
                      controller: _jamMulaiCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(hintText: '08.00'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: EmmFormField(
                    label: 'Jam Selesai',
                    child: TextFormField(
                      controller: _jamSelesaiCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(hintText: '10.00'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            EmmFormField(
              label: 'Lokasi', required: true,
              child: TextFormField(
                controller: _lokasiCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Tanjung Perak, Surabaya'),
                validator: (v) => v!.trim().isEmpty ? '' : null,
              ),
            ),
            const SizedBox(height: 14),
            EmmFormField(
              label: 'Tanggal',
              child: GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppColors.textHint, size: 16),
                      const SizedBox(width: 10),
                      Text(
                        '${_tanggal.day}/${_tanggal.month}/${_tanggal.year}',
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            EmmFormField(
              label: 'Staff Admin',
              child: TextFormField(
                controller: _staffCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Staf Admin'),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: isEdit ? 'Perbarui' : 'Simpan',
              onTap: _submit,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
