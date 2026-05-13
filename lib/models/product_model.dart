class ProductModel {
  final String id;
  final String namaBarang;
  final int jumlahStok;
  final int hargaSatuan;

  ProductModel({required this.id, required this.namaBarang, required this.jumlahStok, required this.hargaSatuan});

  factory ProductModel.fromMap(String id, Map<String, dynamic> data) {
    return ProductModel(
      id: id,
      namaBarang: data['namaBarang'] ?? '',
      jumlahStok: data['jumlahStok'] ?? 0,
      hargaSatuan: data['hargaSatuan'] ?? 0,
    );
  }
}