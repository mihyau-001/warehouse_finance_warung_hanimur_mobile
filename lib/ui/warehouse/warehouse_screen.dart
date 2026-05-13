import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';
import '../../shared/sidebar_drawer.dart';
import '../../core/utils/formatters.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> {
  final DatabaseService _db = DatabaseService();
  final _namaController = TextEditingController();
  final _stokController = TextEditingController();
  final _hargaController = TextEditingController();
  bool _isSaving = false;

  // Dialog untuk Tambah / Edit Barang
  void _showProductDialog({String? docId, String? nama, int? stok, int? harga}) {
    if (docId != null) {
      _namaController.text = nama!;
      _stokController.text = stok.toString();
      _hargaController.text = harga.toString();
    } else {
      _namaController.clear();
      _stokController.clear();
      _hargaController.clear();
    }

    showDialog(
      context: context,
      barrierDismissible: !_isSaving,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(docId == null ? "Tambah Barang Baru" : "Edit Barang"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _namaController, 
                decoration: const InputDecoration(labelText: "Nama Barang", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _stokController, 
                decoration: const InputDecoration(labelText: "Jumlah Stok", border: OutlineInputBorder()), 
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _hargaController, 
                decoration: const InputDecoration(labelText: "Harga Satuan (Rp)", border: OutlineInputBorder()), 
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context), 
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D1B2A)),
            onPressed: _isSaving ? null : () async {
              if (_namaController.text.isEmpty || _stokController.text.isEmpty || _hargaController.text.isEmpty) {
                return;
              }

              setState(() => _isSaving = true);
              try {
                String namaVal = _namaController.text;
                int stokVal = int.parse(_stokController.text);
                double hargaVal = double.parse(_hargaController.text);

                if (docId == null) {
                  await _db.addProduct(namaVal, stokVal, hargaVal);
                } else {
                  await _db.updateProduct(docId, namaVal, stokVal, hargaVal);
                }
                
                if (mounted) Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
              } finally {
                if (mounted) setState(() => _isSaving = false);
              }
            },
            child: _isSaving 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Background cerah agar kartu terlihat
      appBar: AppBar(
        title: const Text("Stok Bahan (Gudang)"),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      // Memastikan SidebarDrawer dipanggil dengan currentPage yang benar
      drawer: const SidebarDrawer(currentPage: "Stok Bahan"),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.getProducts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Terjadi kesalahan koneksi"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Belum ada data barang di gudang."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String id = docs[index].id;
              String nama = data['namaBarang'] ?? '';
              int stok = data['jumlahStok'] ?? 0;
              num harga = data['hargaSatuan'] ?? 0;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: stok < 5 ? Colors.red : const Color(0xFF1B263B), 
                    child: Icon(Icons.inventory_2, color: Colors.white, size: 20),
                  ),
                  title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Stok: $stok | ${AppFormatters.toRupiah(harga.toDouble())}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showProductDialog(
                          docId: id, 
                          nama: nama, 
                          stok: stok, 
                          harga: harga.toInt()
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () async {
                          bool confirm = await showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Hapus Barang?"),
                              content: Text("Yakin ingin menghapus $nama dari stok?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Batal")),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
                              ],
                            )
                          ) ?? false;
                          if (confirm) {
                            await _db.deleteProduct(id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _stokController.dispose();
    _hargaController.dispose();
    super.dispose();
  }
}