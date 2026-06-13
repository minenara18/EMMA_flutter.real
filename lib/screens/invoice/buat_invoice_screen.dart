import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class BuatInvoiceScreen extends StatefulWidget {
  final String? jadwalId;
  final VoidCallback onBack;

  const BuatInvoiceScreen({super.key, this.jadwalId, required this.onBack});

  @override
  State<BuatInvoiceScreen> createState() => _BuatInvoiceScreenState();
}

class _BuatInvoiceScreenState extends State<BuatInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomorCtrl;
  late TextEditingController _namaCtrl;
  late TextEditingController _layananCtrl;
  late TextEditingController _resiCtrl;
  DateTime _tanggalTerbit = DateTime.now();
  late DateTime _tanggalJatuhTempo;

  List<Map<String, dynamic>> _items = [
    {'nama': TextEditingController(), 'harga': TextEditingController()}
  ];

  String _generateInvoiceNumber() {
    final year = DateTime.now().year;
    final seq = 100 + DateTime.now().millisecond % 900;
    return 'INV-$year-$seq';
  }

  String _generateResi() {
    final year = DateTime.now().year;
    final seq = 1000 + DateTime.now().millisecond % 9000;
    return 'INV-$year-$seq';
  }

  @override
  void initState() {
    super.initState();
    _tanggalJatuhTempo = DateTime.now().add(const Duration(days: 14));

    final data = context.read<AppProvider>();
    final jadwal = widget.jadwalId != null
        ? data.jadwalList.cast().firstWhere(
            (j) => j.id == widget.jadwalId, orElse: () => null)
        : null;

    _nomorCtrl   = TextEditingController(text: _generateInvoiceNumber());
    _namaCtrl    = TextEditingController(text: jadwal?.namaPerusahaan ?? '');
    _layananCtrl = TextEditingController(text: jadwal?.layanan ?? '');
    _resiCtrl    = TextEditingController(text: _generateResi());
  }

  @override
  void dispose() {
    _nomorCtrl.dispose(); _namaCtrl.dispose();
    _layananCtrl.dispose(); _resiCtrl.dispose();
    for (final item in _items) {
      (item['nama'] as TextEditingController).dispose();
      (item['harga'] as TextEditingController).dispose();
    }
    super.dispose();
  }

  double get _total => _items.fold(0, (sum, item) {
    final v = double.tryParse((item['harga'] as TextEditingController).text) ?? 0;
    return sum + v;
  });

  void _addItem() => setState(() => _items.add(
      {'nama': TextEditingController(), 'harga': TextEditingController()}));

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    final item = _items.removeAt(index);
    (item['nama'] as TextEditingController).dispose();
    (item['harga'] as TextEditingController).dispose();
    setState(() {});
  }

  Future<void> _pickDate(bool isJatuhTempo) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isJatuhTempo ? _tanggalJatuhTempo : _tanggalTerbit,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.primaryRed),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isJatuhTempo) _tanggalJatuhTempo = picked;
        else _tanggalTerbit = picked;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final validItems = _items.where((item) {
      final nama  = (item['nama'] as TextEditingController).text.trim();
      final harga = double.tryParse((item['harga'] as TextEditingController).text) ?? 0;
      return nama.isNotEmpty && harga > 0;
    }).toList();

    if (validItems.isEmpty) {
      context.read<AppProvider>().addToast('Harap isi minimal 1 item', ToastType.error);
      return;
    }

    final invoice = InvoiceModel(
      id: const Uuid().v4(),
      nomorInvoice: _nomorCtrl.text,
      namaPerusahaan: _namaCtrl.text.trim(),
      totalAmount: _total,
      status: 'belum_lunas',
      tanggalTerbit: _tanggalTerbit,
      tanggalJatuhTempo: _tanggalJatuhTempo,
      nomorResi: _resiCtrl.text,
      layanan: _layananCtrl.text.trim(),
      relatedJadwalId: widget.jadwalId,
      items: validItems.map((item) => InvoiceItemModel(
        nama:  (item['nama'] as TextEditingController).text.trim(),
        harga: double.parse((item['harga'] as TextEditingController).text),
      )).toList(),
    );

    context.read<AppProvider>().addInvoice(invoice);
    widget.onBack();
  }

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBack),
        title: const Text('Buat Invoice'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  EmmFormField(label: 'Nomor Invoice', required: true,
                    child: TextFormField(controller: _nomorCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      validator: (v) => v!.trim().isEmpty ? '' : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  EmmFormField(label: 'Nama Perusahaan', required: true,
                    child: TextFormField(controller: _namaCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(hintText: 'PT. Nama Perusahaan'),
                      validator: (v) => v!.trim().isEmpty ? '' : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  EmmFormField(label: 'Layanan',
                    child: TextFormField(controller: _layananCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(hintText: 'Jenis layanan'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: EmmFormField(label: 'Tanggal Terbit',
                        child: GestureDetector(
                          onTap: () => _pickDate(false),
                          child: _dateBox(_fmtDate(_tanggalTerbit)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: EmmFormField(label: 'Jatuh Tempo',
                        child: GestureDetector(
                          onTap: () => _pickDate(true),
                          child: _dateBox(_fmtDate(_tanggalJatuhTempo)),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  EmmFormField(label: 'No. Resi',
                    child: TextFormField(controller: _resiCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionTitle('ITEMS'),
                  ..._items.asMap().entries.map((entry) {
                    final i = entry.key;
                    final item = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(children: [
                        Expanded(child: Column(children: [
                          TextField(
                            controller: item['nama'] as TextEditingController,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Item ${i + 1}',
                              hintStyle: const TextStyle(color: AppColors.textHint),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: item['harga'] as TextEditingController,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Harga',
                              hintStyle: TextStyle(color: AppColors.textHint),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                            ),
                          ),
                        ])),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.primaryRed),
                          onPressed: () => _removeItem(i),
                        ),
                      ]),
                    );
                  }),
                  TextButton.icon(
                    onPressed: _addItem,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.bgCard,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.add, color: AppColors.textSecondary),
                    label: const Text('Tambah Item',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      const Expanded(child: Text('Total',
                          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold))),
                      Text(formatRupiahFull(_total),
                          style: const TextStyle(
                              color: AppColors.primaryRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ]),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: PrimaryButton(label: 'Simpan Invoice', onTap: _submit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.calendar_today_outlined, color: AppColors.textHint, size: 14),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
      ]),
    );
  }
}
