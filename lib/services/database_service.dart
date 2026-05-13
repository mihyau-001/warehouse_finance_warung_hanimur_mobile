import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- MODUL FINANCE ---
  Stream<QuerySnapshot> getFinance() => 
      _db.collection('finance').orderBy('tanggal', descending: true).snapshots();

  Future<void> addFinanceTransaction(String tipe, double nominal, String keterangan) async {
    await _db.collection('finance').add({
      'tipe': tipe, // 'pendapatan' atau 'pengeluaran'
      'nominal': nominal,
      'keterangan': keterangan,
      'tanggal': Timestamp.now(),
    });
  }

  // Alias untuk addFinanceTransaction agar tidak error saat dipanggil sebagai addTransaction
  Future<void> addTransaction(String tipe, int nominal, String keterangan) async {
    await addFinanceTransaction(tipe, nominal.toDouble(), keterangan);
  }

  // --- MODUL PRODUCTS (GUDANG) ---
  Stream<QuerySnapshot> getProducts() => _db.collection('products').snapshots();

  Future<void> addProduct(String nama, int stok, double harga) async {
    await _db.collection('products').add({
      'namaBarang': nama,
      'jumlahStok': stok,
      'hargaSatuan': harga,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> updateProduct(String id, String nama, int stok, double harga) async {
    await _db.collection('products').doc(id).update({
      'namaBarang': nama,
      'jumlahStok': stok,
      'hargaSatuan': harga,
    });
  }

  Future<void> updateStock(String id, int newStock) async {
    await _db.collection('products').doc(id).update({
      'jumlahStok': newStock,
    });
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }

  // --- MODUL SISA LAUK (LEFTOVERS) ---
  Stream<QuerySnapshot> getLeftovers() => 
      _db.collection('leftovers').orderBy('tanggal', descending: true).snapshots();

  Future<void> addLeftover(String nama, String jumlah) async {
    await _db.collection('leftovers').add({
      'namaMakanan': nama,
      'jumlah': jumlah,
      'tanggal': Timestamp.now(),
    });
  }

  Future<void> deleteLeftover(String id) async {
    await _db.collection('leftovers').doc(id).delete();
  }

  // --- MODUL ANGGARAN HARIAN (BUDGETS) ---
  Stream<QuerySnapshot> getBudgets() => 
      _db.collection('budgets').orderBy('createdAt', descending: true).snapshots();

  Future<void> addBudget(String keterangan, int jumlah) async {
    await _db.collection('budgets').add({
      'keterangan': keterangan,
      'jumlah': jumlah,
      'createdAt': Timestamp.now(),
    });
    // Otomatis catat ke finance sebagai pengeluaran/beban
    await addFinanceTransaction('pengeluaran', jumlah.toDouble(), "Anggaran: $keterangan");
  }

  // --- MODUL RENCANA BELANJA (SHOPPING PLANS) ---
  Stream<QuerySnapshot> getShoppingPlans() => 
      _db.collection('shopping_plans').orderBy('createdAt', descending: true).snapshots();

  Future<void> addShoppingPlan(String nama, int qty) async {
    await _db.collection('shopping_plans').add({
      'namaBarang': nama,
      'estimasiQty': qty,
      'isRealized': false,
      'createdAt': Timestamp.now(),
    });
  }
}