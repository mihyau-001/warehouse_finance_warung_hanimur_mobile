import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';
import '../../models/leftover_model.dart';
import '../../shared/sidebar_drawer.dart';

class LeftoverScreen extends StatelessWidget {
  final DatabaseService _db = DatabaseService();
  final _namaController = TextEditingController();
  final _jumlahController = TextEditingController();

  LeftoverScreen({super.key});

  void _showAddDialog(BuildContext context, {String? docId, String? currentNama, String? currentJumlah}) {
    if (docId != null) {
      _namaController.text = currentNama!;
      _jumlahController.text = currentJumlah!;
    } else {
      _namaController.clear();
      _jumlahController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docId == null ? "Tambah Sisa Lauk" : "Edit Sisa Lauk"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaController, 
              decoration: const InputDecoration(labelText: "Nama Makanan (Contoh: Tempe Orek)")
            ),
            TextField(
              controller: _jumlahController, 
              decoration: const InputDecoration(labelText: "Jumlah (Contoh: 2 Porsi)")
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              try {
                if (docId == null) {
                  // Tambah Data Baru
                  await _db.addLeftover(_namaController.text, _jumlahController.text);
                } else {
                  // Update Data (Gunakan update di Firestore secara langsung)
                  await FirebaseFirestore.instance.collection('leftovers').doc(docId).update({
                    'namaMakanan': _namaController.text,
                    'jumlah': _jumlahController.text,
                  });
                }
                
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Berhasil menyimpan data"), backgroundColor: Colors.green),
                  );
                }
                _namaController.clear();
                _jumlahController.clear();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sisa Lauk Hanimur"), 
        backgroundColor: const Color(0xFF0D1B2A), 
        foregroundColor: Colors.white
      ),
      // Menambahkan Sidebar Drawer
      drawer: const SidebarDrawer(currentPage: "Sisa Lauk"),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.getLeftovers(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!.docs;

          if (data.isEmpty) {
            return const Center(child: Text("Tidak ada sisa lauk tercatat harian."));
          }

          return ListView.builder(
            itemCount: data.length,
            padding: const EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final model = LeftoverModel.fromMap(data[index].id, data[index].data() as Map<String, dynamic>);
              return Card(
                child: ListTile(
                  title: Text(model.namaMakanan, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Sisa: ${model.jumlah}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showAddDialog(
                          context, 
                          docId: model.id, 
                          currentNama: model.namaMakanan, 
                          currentJumlah: model.jumlah
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          try {
                            await _db.deleteLeftover(model.id);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Gagal menghapus: $e"), backgroundColor: Colors.red),
                            );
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
        onPressed: () => _showAddDialog(context),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
    );
  }
}