// ─── Jadwal ───────────────────────────────────────────
class JadwalModel {
  final String id;
  final String namaPerusahaan;
  final String layanan;
  final String status; // berlangsung|terjadwal|menunggu|terlambat|selesai
  final String jamMulai;
  final String jamSelesai;
  final String lokasi;
  final DateTime tanggal;
  final String staffAdmin;
  final List<String> dokumenTerkait;
  final DateTime createdAt;

  JadwalModel({
    required this.id,
    required this.namaPerusahaan,
    required this.layanan,
    required this.status,
    required this.jamMulai,
    required this.jamSelesai,
    required this.lokasi,
    required this.tanggal,
    required this.staffAdmin,
    this.dokumenTerkait = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  JadwalModel copyWith({
    String? id,
    String? namaPerusahaan,
    String? layanan,
    String? status,
    String? jamMulai,
    String? jamSelesai,
    String? lokasi,
    DateTime? tanggal,
    String? staffAdmin,
    List<String>? dokumenTerkait,
    DateTime? createdAt,
  }) {
    return JadwalModel(
      id: id ?? this.id,
      namaPerusahaan: namaPerusahaan ?? this.namaPerusahaan,
      layanan: layanan ?? this.layanan,
      status: status ?? this.status,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      lokasi: lokasi ?? this.lokasi,
      tanggal: tanggal ?? this.tanggal,
      staffAdmin: staffAdmin ?? this.staffAdmin,
      dokumenTerkait: dokumenTerkait ?? this.dokumenTerkait,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'namaPerusahaan': namaPerusahaan,
    'layanan': layanan,
    'status': status,
    'jamMulai': jamMulai,
    'jamSelesai': jamSelesai,
    'lokasi': lokasi,
    'tanggal': tanggal.toIso8601String(),
    'staffAdmin': staffAdmin,
    'dokumenTerkait': dokumenTerkait,
    'createdAt': createdAt.toIso8601String(),
  };

  factory JadwalModel.fromJson(Map<String, dynamic> j) => JadwalModel(
    id: j['id'],
    namaPerusahaan: j['namaPerusahaan'],
    layanan: j['layanan'],
    status: j['status'],
    jamMulai: j['jamMulai'],
    jamSelesai: j['jamSelesai'],
    lokasi: j['lokasi'],
    tanggal: DateTime.parse(j['tanggal']),
    staffAdmin: j['staffAdmin'],
    dokumenTerkait: List<String>.from(j['dokumenTerkait'] ?? []),
    createdAt: DateTime.parse(j['createdAt']),
  );
}

// ─── Invoice ──────────────────────────────────────────
class InvoiceItemModel {
  final String nama;
  final double harga;

  InvoiceItemModel({required this.nama, required this.harga});

  Map<String, dynamic> toJson() => {'nama': nama, 'harga': harga};
  factory InvoiceItemModel.fromJson(Map<String, dynamic> j) =>
      InvoiceItemModel(nama: j['nama'], harga: (j['harga'] as num).toDouble());
}

class InvoiceModel {
  final String id;
  final String nomorInvoice;
  final String namaPerusahaan;
  final double totalAmount;
  final String status; // lunas|belum_lunas|jatuh_tempo
  final DateTime tanggalTerbit;
  final DateTime tanggalJatuhTempo;
  final String nomorResi;
  final String layanan;
  final String? relatedJadwalId;
  final List<InvoiceItemModel> items;

  InvoiceModel({
    required this.id,
    required this.nomorInvoice,
    required this.namaPerusahaan,
    required this.totalAmount,
    required this.status,
    required this.tanggalTerbit,
    required this.tanggalJatuhTempo,
    required this.nomorResi,
    required this.layanan,
    this.relatedJadwalId,
    required this.items,
  });

  InvoiceModel copyWith({String? status}) => InvoiceModel(
    id: id,
    nomorInvoice: nomorInvoice,
    namaPerusahaan: namaPerusahaan,
    totalAmount: totalAmount,
    status: status ?? this.status,
    tanggalTerbit: tanggalTerbit,
    tanggalJatuhTempo: tanggalJatuhTempo,
    nomorResi: nomorResi,
    layanan: layanan,
    relatedJadwalId: relatedJadwalId,
    items: items,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nomorInvoice': nomorInvoice,
    'namaPerusahaan': namaPerusahaan,
    'totalAmount': totalAmount,
    'status': status,
    'tanggalTerbit': tanggalTerbit.toIso8601String(),
    'tanggalJatuhTempo': tanggalJatuhTempo.toIso8601String(),
    'nomorResi': nomorResi,
    'layanan': layanan,
    'relatedJadwalId': relatedJadwalId,
    'items': items.map((e) => e.toJson()).toList(),
  };

  factory InvoiceModel.fromJson(Map<String, dynamic> j) => InvoiceModel(
    id: j['id'],
    nomorInvoice: j['nomorInvoice'],
    namaPerusahaan: j['namaPerusahaan'],
    totalAmount: (j['totalAmount'] as num).toDouble(),
    status: j['status'],
    tanggalTerbit: DateTime.parse(j['tanggalTerbit']),
    tanggalJatuhTempo: DateTime.parse(j['tanggalJatuhTempo']),
    nomorResi: j['nomorResi'],
    layanan: j['layanan'],
    relatedJadwalId: j['relatedJadwalId'],
    items: (j['items'] as List).map((e) => InvoiceItemModel.fromJson(e)).toList(),
  );
}

// ─── Dokumen ──────────────────────────────────────────
class DokumenModel {
  final String id;
  final String nama;
  final String tipe; // berita_acara|surat_tugas|invoice|keuangan
  final double ukuranKb;
  final DateTime tanggalUpload;
  final String fileName;
  final String mimeType;

  DokumenModel({
    required this.id,
    required this.nama,
    required this.tipe,
    required this.ukuranKb,
    required this.tanggalUpload,
    required this.fileName,
    required this.mimeType,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'tipe': tipe,
    'ukuranKb': ukuranKb,
    'tanggalUpload': tanggalUpload.toIso8601String(),
    'fileName': fileName,
    'mimeType': mimeType,
  };

  factory DokumenModel.fromJson(Map<String, dynamic> j) => DokumenModel(
    id: j['id'],
    nama: j['nama'],
    tipe: j['tipe'],
    ukuranKb: (j['ukuranKb'] as num).toDouble(),
    tanggalUpload: DateTime.parse(j['tanggalUpload']),
    fileName: j['fileName'],
    mimeType: j['mimeType'],
  );
}
