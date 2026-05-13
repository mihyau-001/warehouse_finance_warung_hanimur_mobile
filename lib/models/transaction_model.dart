import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  String id;
  String tipe; // pendapatan atau pengeluaran
  double nominal;
  String keterangan;
  DateTime tanggal;

  TransactionModel({
    required this.id,
    required this.tipe,
    required this.nominal,
    required this.keterangan,
    required this.tanggal,
  });

  factory TransactionModel.fromMap(String id, Map<String, dynamic> data) {
    // PROTEKSI TANGGAL: 
    // Mengambil data sebagai Timestamp, jika null (saat proses sync server)
    // maka akan menggunakan waktu sekarang agar aplikasi tidak crash.
    DateTime parsedDate;
    if (data['tanggal'] != null && data['tanggal'] is Timestamp) {
      parsedDate = (data['tanggal'] as Timestamp).toDate();
    } else {
      parsedDate = DateTime.now();
    }

    return TransactionModel(
      id: id,
      tipe: data['tipe'] ?? '',
      nominal: (data['nominal'] ?? 0).toDouble(),
      keterangan: data['keterangan'] ?? '',
      tanggal: parsedDate,
    );
  }
}