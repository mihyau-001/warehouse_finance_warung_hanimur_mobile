import 'package:cloud_firestore/cloud_firestore.dart';

class LeftoverModel {
  final String id;
  final String namaMakanan;
  final String jumlah;
  final DateTime tanggal;

  LeftoverModel({required this.id, required this.namaMakanan, required this.jumlah, required this.tanggal});

  factory LeftoverModel.fromMap(String id, Map<String, dynamic> data) {
    return LeftoverModel(
      id: id,
      namaMakanan: data['namaMakanan'] ?? '',
      jumlah: data['jumlah'] ?? '',
      tanggal: (data['tanggal'] as Timestamp).toDate(),
    );
  }
}