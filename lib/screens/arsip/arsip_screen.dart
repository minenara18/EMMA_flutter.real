import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/shared_widgets.dart';

class ArsipScreen extends StatefulWidget {
  const ArsipScreen({super.key});

  @override
  State<ArsipScreen> createState() => _ArsipScreenState();
}

class _ArsipScreenState extends State<ArsipScreen> {
  String _filter = 'semua';
  String _query = '';

  final _filters = [
    {'key': 'semua',       'label': 'Semua'},
    {'key': 'berita_acara','label': 'Berita Acara'},
    {'key': 'surat_tugas', 'label': 'Surat Tugas'},
    {'key': 'invoice',     'label': 'Invoice'},
    {'key': 'keuangan',    'label': 'Keuangan'},
  ];

  Future<void> _uploadFile(AppProvider data) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xlsx', 'jpg', 'png'],
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;

    // Ask tipe
    final tipe = await _askTipe();
    if (tipe == null) return;

    final doc = DokumenModel(
      id: const Uuid().v4(),
      nama: file.name.replaceAll(RegExp(r'\.[^\.]+$'), ''),
      tipe: tipe,
      ukuranKb: file.size / 1024,
      tanggalUpload: DateTime.now(),
      fileName: file.name,
      mimeType: _mimeFromExt(file.extension ?? ''),
    );
    data.addDokumen(doc);
  }

  Future<String?> _askTipe() async {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          const Text('Pilih Tipe Dokumen',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
          const SizedBox(height: 8),
          ...['berita_acara', 'surat_tugas', 'invoice', 'keuangan']
              .map((t) {
            final cfg = dokumenTipeConfig(t);
            return ListTile(
              leading: Icon(cfg['icon'] as IconData, color: cfg['color'] as Color),
              title: Text(cfg['label'] as String,
                  style: const TextStyle(color: AppColors.textPrimary)),
              onTap: () => Navigator.pop(context, t),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _mimeFromExt(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf': return 'application/pdf';
      case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default: return 'application/octet-stream';
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppProvider>();

    var docs = data.dokumenList;
    if (_filter != 'semua') docs = docs.where((d) => d.tipe == _filter).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      docs = docs.where((d) => d.nama.toLowerCase().contains(q)).toList();
    }

    // Group by month
    final Map<String, List<DokumenModel>> grouped = {};
    for (final doc in docs) {
      final key = DateFormat('MMMM yyyy', 'id').format(doc.tanggalUpload).toUpperCase();
      grouped.putIfAbsent(key, () => []).add(doc);
    }

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Arsip Dokumen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () => _uploadFile(data),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              style: const TextStyle(color: AppColors.textPrimary),
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari dokumen...',
                prefixIcon: Icon(Icons.search, color: AppColors.textHint),
              ),
            ),
          ),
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
                          )),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // List
          Expanded(
            child: grouped.isEmpty
                ? Center(
                    child: EmptyState(
                      icon: Icons.folder_outlined,
                      message: _query.isNotEmpty
                          ? 'Tidak ada dokumen yang cocok'
                          : 'Belum ada dokumen',
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    children: grouped.entries.map((entry) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(entry.key,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                )),
                          ),
                          ...entry.value.map((doc) => _buildDocCard(doc, data)),
                        ],
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryRed,
        onPressed: () => _uploadFile(data),
        child: const Icon(Icons.upload_file, color: Colors.white),
      ),
    );
  }

  Widget _buildDocCard(DokumenModel doc, AppProvider data) {
    final cfg = dokumenTipeConfig(doc.tipe);
    final dateStr = DateFormat('d MMM yyyy', 'id').format(doc.tanggalUpload);
    final sizeStr = doc.ukuranKb >= 1024
        ? '${(doc.ukuranKb / 1024).toStringAsFixed(1)} mb'
        : '${doc.ukuranKb.toStringAsFixed(0)} kb';

    return Dismissible(
      key: Key(doc.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryRed.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.primaryRed),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.bgCard,
            title: const Text('Hapus Dokumen',
                style: TextStyle(color: AppColors.textPrimary)),
            content: Text('Hapus "${doc.nama}"?',
                style: const TextStyle(color: AppColors.textSecondary)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal')),
              TextButton(onPressed: () => Navigator.pop(context, true),
                  child: const Text('Hapus',
                      style: TextStyle(color: AppColors.primaryRed))),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) => data.deleteDokumen(doc.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (cfg['color'] as Color).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(cfg['icon'] as IconData,
                  color: cfg['color'] as Color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doc.nama,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                  const SizedBox(height: 3),
                  Text('${cfg['label']}  •  $dateStr',
                      style: const TextStyle(
                          color: AppColors.textHint, fontSize: 11)),
                ],
              ),
            ),
            Text(sizeStr,
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
